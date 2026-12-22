import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:recipespellbook/data/food_synonyms.dart';
import 'package:recipespellbook/data/nutrition_data.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/pantry_cooking_provider.dart' show cookHistoryProvider;
import 'package:recipespellbook/services/cook_history_service.dart';
import 'package:recipespellbook/services/cooking_timer_alerts.dart';
import 'package:recipespellbook/services/recipe_translation_service.dart';

import '../../../ui/widgets/nutrition_widgets.dart';
import '../../ui/widgets/font_size_control.dart';
import '../../utils/duration_format.dart' show formatTimerLength;
import '../../utils/platform_utils.dart' show isMobile, supportsSpeechRecognition;
import '../../utils/step_durations.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/ingredient_utils.dart'
    show scaleInstructionText, scaledIngredientLabel;
import '../../theme/app_colors.dart';
// TODO: Kitchen Buddy hidden for now
// import 'kitchen_buddy/kitchen_buddy_integration.dart';

/// Launches cooking mode for a recipe
void launchCookingMode(
  BuildContext context,
  String recipeId, {
  double scaleFactor = 1.0,
  TranslatedRecipe? translatedRecipe,
  String? startAtStepId,
  int? startTimerSeconds,
}) {
  Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => CookingModeScreen(
        recipeId: recipeId,
        scaleFactor: scaleFactor,
        translatedRecipe: translatedRecipe,
        startAtStepId: startAtStepId,
        startTimerSeconds: startTimerSeconds,
      ),
    ),
  );
}

class CookingModeScreen extends ConsumerStatefulWidget {
  final String recipeId;

  /// Recipe scale carried over from the recipe screen, so embedded amounts in
  /// the steps and the ingredient list match what the user scaled to. 1.0 = off.
  final double scaleFactor;

  /// Optional view-only translation carried over from [RecipeScreen] so
  /// cooking mode shows the translated title, ingredients, and steps.
  final TranslatedRecipe? translatedRecipe;

  const CookingModeScreen({
    super.key,
    required this.recipeId,
    this.scaleFactor = 1.0,
    this.translatedRecipe,
    this.startAtStepId,
    this.startTimerSeconds,
  });

  /// Open on this step instead of the first (a time tapped on the recipe
  /// page), with a timer of [startTimerSeconds] already running.
  final String? startAtStepId;
  final int? startTimerSeconds;

  @override
  ConsumerState<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends ConsumerState<CookingModeScreen>
    with WidgetsBindingObserver {
  Recipe? _recipe;
  List<Ingredient> _ingredients = [];
  List<Step> _steps = [];

  /// The section each step belongs to ("Sauce"), by step id.
  final Map<String, String> _sections = {};
  NutritionData? _nutrition;
  int _currentStepIndex = 0;
  bool _isLoading = true;
  bool _showIngredients = false;
  bool _showNutrition = false;

  // Timers. Several can run at once (the pasta and the sauce). Each keeps
  // the moment it ends, so time in the background (a locked phone, another
  // app) counts; the ticker only redraws them and rings the finished ones.
  // A notification is scheduled for each end, for when the app is away.
  final List<_CookTimer> _timers = [];
  Timer? _ticker;
  int _timerSerial = 0;

  /// Notification ids of cooking timers: this number up, one per timer.
  static const _timerNotificationBase = 7300000;

  // Checked ingredients
  final Set<String> _checkedIngredients = {};

  // Page controller for swipeable steps
  PageController _pageController = PageController();

  // ── Voice control ──
  // Hands-free step navigation while cooking. The mic stays open until
  // the user toggles it off; we restart listening after each result so
  // commands keep working without re-tapping. Disabled on web (no
  // permissions plumbing) and on platforms where init fails.
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _voiceAvailable = false;
  bool _voiceListening = false;
  String _lastVoiceText = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadRecipe();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Keep the screen on while cooking — nothing worse than your phone locking
    // mid-recipe with messy hands.
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    // Leaving cooking mode ends its timers, the scheduled alerts too.
    for (final t in _timers) {
      CookingTimerAlerts.cancel(t.id);
    }
    _pageController.dispose();
    if (_voiceListening) _speech.stop();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable();
    super.dispose();
  }

  /// Back on screen: catch up at once with what ran out meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  // ── Voice control ────────────────────────────────────────────────

  Future<void> _toggleVoice() async {
    if (!supportsSpeechRecognition) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.cookModeVoiceUnavailable)),
      );
      return;
    }
    if (_voiceListening) {
      await _speech.stop();
      if (mounted) setState(() => _voiceListening = false);
      return;
    }
    if (!_voiceAvailable) {
      // Lazy init — avoids the mic-permission prompt on screen open.
      try {
        _voiceAvailable = await _speech.initialize(
          onStatus: (s) {
            // Auto-restart after a "done" result so the user doesn't
            // have to tap again between commands.
            if (s == 'done' && _voiceListening && mounted) {
              _speech.listen(
                onResult: _handleVoiceResult,
                listenFor: const Duration(seconds: 30),
                partialResults: false,
                cancelOnError: false,
              );
            }
            if (s == 'notListening' && mounted) {
              setState(() {});
            }
          },
          onError: (e) {
            // Don't tear down on transient "no_match" — that fires
            // whenever the user just doesn't say anything in time.
            debugPrint('[Voice] error: ${e.errorMsg}');
          },
        );
      } catch (e) {
        _voiceAvailable = false;
      }
      if (!_voiceAvailable) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.cookModeVoiceUnavailable)),
      );
        }
        return;
      }
    }
    await _speech.listen(
      onResult: _handleVoiceResult,
      listenFor: const Duration(seconds: 30),
      partialResults: false,
      cancelOnError: false,
    );
    if (mounted) setState(() => _voiceListening = true);
  }

  void _handleVoiceResult(dynamic result) {
    final text = (result.recognizedWords as String? ?? '').toLowerCase().trim();
    if (text.isEmpty || !mounted) return;
    setState(() => _lastVoiceText = text);

    // Match coarse commands. Short circuit on first hit so "set timer
    // for the next ten minutes" doesn't also trigger "next".
    if (_matches(text, const ['next', 'forward', 'continue'])) {
      _nextStep();
      return;
    }
    if (_matches(text, const ['back', 'previous', 'go back'])) {
      _previousStep();
      return;
    }
    if (_matches(text, const ['pause', 'stop', 'stop timer', 'cancel timer'])) {
      if (_timers.isNotEmpty) _stopTimer(_timers.last);
      return;
    }
    // "set timer for 5 minutes" / "timer 90 seconds"
    final mTimer = RegExp(r'(?:set\s+)?timer\s+(?:for\s+)?(\d+)\s*(minute|minutes|min|second|seconds|sec)?')
        .firstMatch(text);
    if (mTimer != null) {
      final n = int.tryParse(mTimer.group(1)!) ?? 0;
      final unit = mTimer.group(2) ?? 'minute';
      final seconds = unit.startsWith('sec') ? n : n * 60;
      if (seconds > 0) _startTimer(seconds);
      return;
    }
  }

  bool _matches(String text, List<String> phrases) {
    for (final p in phrases) {
      if (text == p || text.contains(' $p ') || text.startsWith('$p ') || text.endsWith(' $p')) {
        return true;
      }
    }
    return false;
  }

  Future<void> _loadRecipe() async {
    final dao = ref.read(recipeDaoProvider);
    final recipe = await dao.getRecipeById(widget.recipeId);
    if (recipe == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final ingredients = await dao.getIngredientsForRecipe(widget.recipeId);
    // Section headers are display-only dividers, not steps to cook through.
    final allSteps = await dao.getStepsForRecipe(widget.recipeId);
    final steps = allSteps.where((s) => s.notes != '__header__').toList();

    // Load nutrition if available: one serving, as the recipe page shows it
    NutritionData? nutrition;
    if (recipe.nutritionJson != null) {
      try {
        nutrition = NutritionData.fromJson(jsonDecode(recipe.nutritionJson!))
            .perServingOf(servingsCountOf(recipe.servings));
      } catch (_) {}
    }

    final translated = widget.translatedRecipe;
    final useTranslation = translated != null && translated.recipeId == recipe.id;
    final displayRecipe = useTranslation ? translated.applyToRecipe(recipe) : recipe;
    final displayIngredients = useTranslation ? translated.ingredients : ingredients;
    final displaySteps = useTranslation
        ? translated.steps.where((s) => s.notes != '__header__').toList()
        : steps;

    var section = '';
    for (final s in useTranslation ? translated.steps : allSteps) {
      if (s.notes == '__header__') {
        section = s.instruction.trim();
      } else if (section.isNotEmpty) {
        _sections[s.id] = section;
      }
    }

    if (!mounted) return;
    final start = displaySteps.indexWhere((s) => s.id == widget.startAtStepId);
    if (start > 0) {
      _pageController.dispose();
      _pageController = PageController(initialPage: start);
      _currentStepIndex = start;
    }
    setState(() {
      _recipe = displayRecipe;
      _ingredients = displayIngredients;
      _steps = displaySteps;
      _nutrition = nutrition;
      _isLoading = false;
    });
    final seconds = widget.startTimerSeconds;
    if (seconds != null && start >= 0) _startStepTimer(start, seconds);
  }

  void _nextStep() {
    if (_currentStepIndex < _steps.length - 1 && _pageController.hasClients) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      HapticFeedback.lightImpact();
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0 && _pageController.hasClients) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      HapticFeedback.lightImpact();
    }
  }

  /// Start a timer of [seconds], called [label] (its length by default),
  /// beside any already running.
  void _startTimer(int seconds, {String? label}) {
    if (seconds <= 0) return;
    final l10n = AppLocalizations.of(context)!;
    final timer = _CookTimer(
      id: _timerNotificationBase + (_timerSerial++ % 1000),
      label: label ?? formatTimerLength(l10n, seconds),
      totalSeconds: seconds,
      endsAt: DateTime.now().add(Duration(seconds: seconds)),
    );
    setState(() => _timers.add(timer));
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    CookingTimerAlerts.schedule(
      id: timer.id,
      at: timer.endsAt,
      title: l10n.cookingTimerDone,
      body: [?_recipe?.title, timer.label].join(' · '),
    );
  }

  /// Redraw the timers and ring the ones that ran out. A phone that is not
  /// showing the app leaves that to the scheduled notification, and rings
  /// them here once it is back (see didChangeAppLifecycleState).
  void _tick() {
    if (!mounted || _timers.isEmpty) return;
    final now = DateTime.now();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final away = isMobile && lifecycle != null && lifecycle != AppLifecycleState.resumed;
    final done = <_CookTimer>[];
    for (final t in _timers) {
      final left = t.secondsLeft(now);
      if (left <= 0) {
        if (!away) done.add(t);
      } else if (left <= 10 && !t.warned) {
        t.warned = true;
        HapticFeedback.mediumImpact();
      }
    }
    setState(() => _timers.removeWhere(done.contains));
    if (_timers.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
    }
    if (done.isEmpty) return;
    for (final t in done) {
      // Rung here, on screen: take its notification back (also from the
      // notification shade, when it was shown while the app was away).
      CookingTimerAlerts.cancel(t.id);
    }
    HapticFeedback.heavyImpact();
    _showTimerDoneDialog(done);
  }

  void _stopTimer(_CookTimer timer) {
    CookingTimerAlerts.cancel(timer.id);
    setState(() => _timers.remove(timer));
    if (_timers.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  void _showTimerDoneDialog(List<_CookTimer> done) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('⏰ ${l10n.cookingTimerDone}'),
        content: Text([for (final t in done) t.label, l10n.cookingTimerFinished].join('\n')),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionOk))],
      ),
    );
  }

  /// A timer started from step [stepIndex]'s text: "Step 3 · 10 min".
  void _startStepTimer(int stepIndex, int seconds) {
    final l10n = AppLocalizations.of(context)!;
    _startTimer(
      seconds,
      label: '${l10n.stepNumber(stepIndex + 1)} · ${formatTimerLength(l10n, seconds)}',
    );
  }

  void _showTimerPicker() {
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.cookingSetTimer, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _TimerChip(label: '1 ${l10n.minutesAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(60); }),
                _TimerChip(label: '5 ${l10n.minutesAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(300); }),
                _TimerChip(label: '10 ${l10n.minutesAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(600); }),
                _TimerChip(label: '15 ${l10n.minutesAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(900); }),
                _TimerChip(label: '30 ${l10n.minutesAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(1800); }),
                _TimerChip(label: '45 ${l10n.minutesAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(2700); }),
                _TimerChip(label: '1 ${l10n.hoursAbbrev}', onTap: () { Navigator.pop(ctx); _startTimer(3600); }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _finishCooking() {
    // TODO: Kitchen Buddy hidden for now
    // KitchenBuddyIntegration.onRecipeCooked(ref);
    // Remember it was made today, so dinner suggestions can bring a
    // favourite back once it has not been made for a while.
    final container = ProviderScope.containerOf(context, listen: false);
    CookHistoryService.recordCooked(widget.recipeId)
        .then((_) => container.invalidate(cookHistoryProvider))
        .catchError((_) {});
    Navigator.pop(context);
  }

  void _confirmExit() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading || _recipe == null) {
      return Scaffold(
        backgroundColor: context.appColors.surface,
        body: Center(child: CircularProgressIndicator(color: context.appColors.accent)),
      );
    }

    // Keyboards (desktop, a tablet's): arrows and Space for the steps, Esc
    // to leave.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): _nextStep,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previousStep,
        const SingleActivator(LogicalKeyboardKey.space): _nextStep,
        const SingleActivator(LogicalKeyboardKey.escape): _confirmExit,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
      backgroundColor: context.appColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _TopBar(
              recipeName: _recipe!.title,
              voiceListening: _voiceListening,
              onToggleVoice: supportsSpeechRecognition ? _toggleVoice : null,
              showIngredients: _showIngredients,
              hasNutrition: _nutrition?.hasAnyData ?? false,
              showNutrition: _showNutrition,
              onToggleIngredients: () => setState(() {
                _showIngredients = !_showIngredients;
                if (_showIngredients) _showNutrition = false;
              }),
              onToggleNutrition: () => setState(() {
                _showNutrition = !_showNutrition;
                if (_showNutrition) _showIngredients = false;
              }),
              onFontSize: () => showFontSizeSheet(context),
              onExit: _confirmExit,
            ),

            if (_steps.isNotEmpty)
              _StepProgress(current: _currentStepIndex, total: _steps.length),

            // Voice control "listening" hint banner
            if (_voiceListening)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: context.appColors.accent.withValues(alpha: 0.18),
                child: Row(
                  children: [
                    Icon(Icons.graphic_eq, size: 14, color: context.appColors.accentText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _lastVoiceText.isNotEmpty
                            ? '"$_lastVoiceText"'
                            : l10n.cookModeVoiceListening,
                        style: TextStyle(color: context.appColors.textSecondary, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            // Nutrition banner (when toggled on)
            if (_showNutrition && _nutrition != null && _nutrition!.hasAnyData)
              NutritionBanner(nutrition: _nutrition!),

            // Running timers, one row each.
            for (final t in _timers)
              _TimerBar(timer: t, onStop: () => _stopTimer(t)),

            // Main content. The steps stay mounted under the ingredient list,
            // so closing the list comes back to the step the arrows are on
            // (they used to show step 1 while the arrows were on step 5).
            Expanded(
              child: IndexedStack(
                index: _showIngredients ? 1 : 0,
                sizing: StackFit.expand,
                children: [
                  _steps.isEmpty
                      ? Center(child: Text(l10n.instructionsEmpty, style: TextStyle(color: context.appColors.textPrimary)))
                      : PageView.builder(
                          controller: _pageController,
                          itemCount: _steps.length,
                          onPageChanged: (index) {
                            setState(() => _currentStepIndex = index);
                            HapticFeedback.selectionClick();
                          },
                          itemBuilder: (context, index) => _StepView(
                            step: _steps[index],
                            section: _sections[_steps[index].id],
                            stepNumber: index + 1,
                            totalSteps: _steps.length,
                            allIngredients: _ingredients,
                            allSteps: _steps,
                            stepIndex: index,
                            scaleFactor: widget.scaleFactor,
                            onStartTimer: (seconds) => _startStepTimer(index, seconds),
                          ),
                        ),
                  _IngredientsView(
                    ingredients: _ingredients,
                    scaleFactor: widget.scaleFactor,
                    checkedIds: _checkedIngredients,
                    onToggle: (id) => setState(() {
                      if (_checkedIngredients.contains(id)) {
                        _checkedIngredients.remove(id);
                      } else {
                        _checkedIngredients.add(id);
                      }
                    }),
                  ),
                ],
              ),
            ),

            // Bottom navigation
            _BottomBar(
              currentStep: _currentStepIndex,
              totalSteps: _steps.length,
              onPrevious: _currentStepIndex > 0 ? _previousStep : null,
              onNext: _currentStepIndex < _steps.length - 1 ? _nextStep : null,
              onTimer: _showTimerPicker,
              onFinish: _currentStepIndex == _steps.length - 1 ? _finishCooking : null,
            ),
          ],
        ),
      ),
        ),
      ),
    );
  }
}

/// One running timer: what it is called, how long it was set for and the
/// moment it ends.
class _CookTimer {
  final int id;
  final String label;
  final int totalSeconds;
  final DateTime endsAt;

  /// Whether the "ten seconds left" buzz was given.
  bool warned = false;

  _CookTimer({
    required this.id,
    required this.label,
    required this.totalSeconds,
    required this.endsAt,
  });

  int secondsLeft(DateTime now) {
    final ms = endsAt.difference(now).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }
}

class _TopBar extends StatelessWidget {
  final String recipeName;
  final bool showIngredients;
  final bool hasNutrition;
  final bool showNutrition;
  final VoidCallback onToggleIngredients;
  final VoidCallback onToggleNutrition;
  final VoidCallback onFontSize;
  final VoidCallback onExit;

  /// Voice control toggle in the bar; null where speech is not supported.
  final VoidCallback? onToggleVoice;
  final bool voiceListening;

  const _TopBar({
    required this.recipeName,
    this.onToggleVoice,
    this.voiceListening = false,
    required this.showIngredients,
    required this.hasNutrition,
    required this.showNutrition,
    required this.onToggleIngredients,
    required this.onToggleNutrition,
    required this.onFontSize,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close, color: context.appColors.textPrimary),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onExit,
          ),
          Expanded(
            child: Text(
              recipeName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: context.appColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Nutrition toggle (if available)
          if (hasNutrition)
            IconButton(
              icon: Icon(
                Icons.local_fire_department,
                color: showNutrition ? context.appColors.accentText : context.appColors.textSecondary,
              ),
              tooltip: l10n.nutritionTitle,
              isSelected: showNutrition,
              onPressed: onToggleNutrition,
            ),
          if (onToggleVoice != null)
            IconButton(
              icon: Icon(
                voiceListening ? Icons.mic : Icons.mic_none,
                color: voiceListening ? context.appColors.accentText : context.appColors.textSecondary,
              ),
              tooltip: l10n.cookModeVoiceTitle,
              onPressed: onToggleVoice,
            ),
          // Font size
          IconButton(
            icon: Icon(Icons.text_fields, color: context.appColors.textPrimary, size: 20),
            tooltip: l10n.fontSizeTitle,
            onPressed: onFontSize,
          ),
          // Ingredients toggle: the list, or back to the steps.
          IconButton(
            icon: Icon(
              showIngredients ? Icons.format_list_numbered : Icons.list,
              color: showIngredients ? context.appColors.accentText : context.appColors.textSecondary,
            ),
            tooltip: showIngredients ? l10n.instructionsTitle : l10n.ingredientsTitle,
            onPressed: onToggleIngredients,
          ),
        ],
      ),
    );
  }
}

/// One bar per step, filled up to the step on screen.
class _StepProgress extends StatelessWidget {
  final int current;
  final int total;
  const _StepProgress({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
        child: Row(
          children: [
            for (var i = 0; i < total; i++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 5,
                  margin: EdgeInsetsDirectional.only(
                    end: i == total - 1 ? 0 : (total > 14 ? 2 : 6),
                  ),
                  decoration: BoxDecoration(
                    color: i <= current ? c.accent : c.textPrimary.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimerBar extends StatelessWidget {
  final _CookTimer timer;
  final VoidCallback onStop;

  const _TimerBar({required this.timer, required this.onStop});

  @override
  Widget build(BuildContext context) {
    final seconds = timer.secondsLeft(DateTime.now());
    final totalSeconds = timer.totalSeconds;
    final progress = totalSeconds > 0 ? seconds / totalSeconds : 0.0;
    final isLow = seconds <= 10;
    final color = isLow ? context.appColors.destructive : context.appColors.textPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: isLow ? context.appColors.destructive.withValues(alpha: 0.3) : context.appColors.surfaceRaised,
      child: Row(
        children: [
          Icon(Icons.timer, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(_formatTime(seconds), style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold, fontFeatures: const [FontFeature.tabularFigures()])),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        timer.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.appColors.textSecondary, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                LinearProgressIndicator(value: progress, backgroundColor: context.appColors.outline, valueColor: AlwaysStoppedAnimation(isLow ? context.appColors.destructive : context.appColors.accent)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.stop, color: context.appColors.textPrimary),
            tooltip: AppLocalizations.of(context)!.cookingStopTimer,
            onPressed: onStop,
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    final mmss = '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    return hours > 0 ? '$hours:$mmss' : mmss;
  }
}

class _StepView extends ConsumerWidget {
  final Step step;
  final String? section;
  final int stepNumber;
  final int totalSteps;
  final List<Ingredient> allIngredients;
  final List<Step> allSteps;
  final int stepIndex;
  final double scaleFactor;

  /// Start a timer of so many seconds (a time the step names).
  final ValueChanged<int> onStartTimer;

  const _StepView({required this.step, this.section, required this.stepNumber, required this.totalSteps, required this.allIngredients, required this.allSteps, required this.stepIndex, this.scaleFactor = 1.0, required this.onStartTimer});

  /// The times this step names, in seconds: its own duration, if it has one,
  /// then those in its text ("simmer for 10 minutes").
  List<int> _timerLengths() {
    final own = step.durationMinutes;
    final lengths = [
      if (own != null && own > 0) own * 60,
      ...stepDurations(step.instruction),
    ];
    return [
      for (final (i, s) in lengths.indexed)
        if (lengths.indexOf(s) == i) s,
    ];
  }

  /// Returns the ingredients to show for THIS step. Two-tier logic:
  ///   1. Direct match (NOT exclusive) — if the step's text names the
  ///      ingredient, it shows here, even if other steps name it too. An
  ///      ingredient genuinely used across several steps (water, salt, lime)
  ///      should appear in all of them.
  ///   2. Header grouping (exclusive) — an ingredient never named in ANY
  ///      step is attached to the single first step that references ITS
  ///      section header (e.g. "make the sauce" pulls in the unnamed sauce
  ///      items), so a whole section isn't dumped onto every step.
  /// Ingredients matched by neither stay off the per-step view (they're still
  /// in the full ingredient list).
  List<Ingredient> _matchIngredients() {
    final nonHeaders =
        allIngredients.where((i) => i.notes != '__header__').toList();
    if (nonHeaders.isEmpty || allSteps.isEmpty) return const [];

    // ingredientId → its section header name ('' if none).
    final sectionOf = <String, String>{};
    String currentSection = '';
    for (final ing in allIngredients) {
      if (ing.notes == '__header__') {
        currentSection = ing.name;
      } else {
        sectionOf[ing.id] = currentSection;
      }
    }

    final sections = _buildHeaderSections();

    // Header name → its stemmed keyword set (built once).
    final sectionKeywords = <String, Set<String>>{};
    for (final name in sections.keys) {
      final kws = name
          .toLowerCase()
          .replaceAll(
              RegExp(r'^(for\s+the\s+|para\s+(el|la|los|las)\s+|für\s+(den|die|das)\s+)',
                  caseSensitive: false),
              '')
          .split(RegExp(r'[\s,]+'))
          .where((w) => w.length > 2)
          .map(_stem)
          .toSet();
      if (kws.isNotEmpty) sectionKeywords[name] = kws;
    }

    // Stemmed token set per step (reused below).
    final stepTokens = allSteps.map((s) {
      final instr = s.instruction.toLowerCase();
      final toks = instr
          .split(RegExp(r'[\s,.\-—–;:!?()]+'))
          .where((t) => t.length > 2)
          .map(_stem)
          .toSet();
      return (instr, toks);
    }).toList();

    bool stepNamesSection(int si, Set<String> kws) {
      final (instr, toks) = stepTokens[si];
      return kws.any((kw) => toks.contains(kw) || instr.contains(kw));
    }

    // section → earliest step that names it (tier-2 fallback anchor).
    final sectionStep = <String, int>{};
    for (final entry in sectionKeywords.entries) {
      for (var si = 0; si < allSteps.length; si++) {
        if (stepNamesSection(si, entry.value)) {
          sectionStep[entry.key] = si;
          break;
        }
      }
    }

    // step → its component section, carried forward from the last step that
    // named one ("Make the pâte sucrée" tags that step and the ones after it,
    // until another component is named).
    final stepSection = List<String>.filled(allSteps.length, '');
    var current = '';
    for (var si = 0; si < allSteps.length; si++) {
      for (final entry in sectionKeywords.entries) {
        if (stepNamesSection(si, entry.value)) {
          current = entry.key;
          break;
        }
      }
      stepSection[si] = current;
    }
    final curSection = stepSection[stepIndex];

    final result = <Ingredient>[];
    for (final ing in nonHeaders) {
      // Tier 1 (non-exclusive): the ingredient is named in THIS step's text.
      if (_scoreIngredientForStep(ing, allSteps[stepIndex]) > 0) {
        // Cross-component guard: in a recipe with sections, don't pull in an
        // ingredient from a DIFFERENT component just because this step used a
        // generic word (sugar/butter/flour) that several components share.
        final ingSec = sectionOf[ing.id] ?? '';
        if (curSection.isNotEmpty && ingSec.isNotEmpty && ingSec != curSection) {
          continue;
        }
        result.add(ing);
        continue;
      }
      // Tier 2 (exclusive): only ingredients never named in ANY step fall
      // back to their section's single anchor step.
      final sec = sectionOf[ing.id] ?? '';
      if (sec.isEmpty || sectionStep[sec] != stepIndex) continue;
      final namedAnywhere =
          allSteps.any((s) => _scoreIngredientForStep(ing, s) > 0);
      if (!namedAnywhere) result.add(ing);
    }
    return result;
  }

  /// Score how well an ingredient matches a step (0 = no match). Matching is
  /// WHOLE-WORD (via the tokenized step text), not substring — that's what
  /// keeps "oil" from matching "boil", "ice" from matching "slice", etc.
  static int _scoreIngredientForStep(Ingredient ing, Step step) {
    // Collapse synonyms (green onion ↔ scallion, courgette ↔ zucchini, …) on
    // both sides so either name matches. canonicalizeFoodText also accent-folds
    // and lowercases.
    final instruction = canonicalizeFoodText(step.instruction);
    final name = canonicalizeFoodText(ing.name).trim();
    if (name.isEmpty) return 0;

    // Whole-word, stemmed token set of the step text.
    final instructionTokens = instruction
        .split(RegExp(r'[\s,.\-—–;:!?()/]+'))
        .where((t) => t.length > 2)
        .map(_stem)
        .toSet();

    // A multi-word ingredient appearing verbatim ("lime juice") is a strong,
    // low-false-positive signal. (A single short word as a substring is NOT —
    // hence no bare instruction.contains(name) for one-word names.)
    if (name.contains(' ') && instruction.contains(name)) return 10;

    // Meaningful name tokens (drop filler/common words), stemmed.
    final nameTokens = name
        .split(RegExp(r'[\s,/()]+'))
        .where((t) => t.length > 2 && !_commonWords.contains(t))
        .map(_stem)
        .where((t) => t.length > 2)
        .toList();
    if (nameTokens.isEmpty) return 0;

    // Whole-word matches only.
    final matched = nameTokens.where(instructionTokens.contains).length;
    if (matched == 0) return 0;

    // 1–2 token names: any whole-word match counts. 3+: need at least half.
    if (nameTokens.length <= 2) return matched * 3;
    return (matched / nameTokens.length) >= 0.5 ? matched * 3 : 0;
  }

  /// Build a map of header name → ingredients in that section.
  Map<String, List<Ingredient>> _buildHeaderSections() {
    final sections = <String, List<Ingredient>>{};
    String? currentHeader;

    for (final ing in allIngredients) {
      if (ing.notes == '__header__') {
        currentHeader = ing.name;
        sections[currentHeader] = [];
      } else if (currentHeader != null) {
        sections[currentHeader]!.add(ing);
      }
    }

    return sections;
  }

  /// Basic English/multilingual stemmer — strips common suffixes to normalize
  /// "tomatoes" → "tomato", "sliced" → "slic", "cooking" → "cook", etc.
  static String _stem(String word) {
    var w = word.toLowerCase().trim();
    if (w.length <= 3) return w;

    // Irregular plurals
    const irregulars = {
      'potatoes': 'potato', 'tomatoes': 'tomato', 'mangoes': 'mango',
      'halves': 'half', 'leaves': 'leaf', 'loaves': 'loaf',
      'knives': 'knife', 'selves': 'self', 'calves': 'calf',
    };
    if (irregulars.containsKey(w)) return irregulars[w]!;

    // -ies → -y (berries → berry, cherries → cherry)
    if (w.endsWith('ies') && w.length > 4) return '${w.substring(0, w.length - 3)}y';
    // -ves → -f (halves → half -- catch any not in irregulars)
    if (w.endsWith('ves') && w.length > 4) return '${w.substring(0, w.length - 3)}f';
    // -es (tomatoes → tomato, potatoes → potato, sauces → sauc)
    if (w.endsWith('es') && w.length > 4) {
      // Keep words ending in -ss (e.g., "bless") or -us
      if (!w.endsWith('ss') && !w.endsWith('us')) {
        final without = w.substring(0, w.length - 2);
        // If removing -es leaves a word ending in a consonant + 'o', keep it
        if (without.endsWith('o') || without.endsWith('c') ||
            without.endsWith('sh') || without.endsWith('ch') ||
            without.endsWith('x') || without.endsWith('z')) {
          return without;
        }
        // Otherwise just remove the -s
        return w.substring(0, w.length - 1);
      }
    }
    // -s (onions → onion, cloves → clove)
    if (w.endsWith('s') && !w.endsWith('ss') && w.length > 3) {
      return w.substring(0, w.length - 1);
    }

    return w;
  }

  static const _commonWords = {
    // English - articles/prepositions
    'the', 'and', 'for', 'with', 'cut', 'all', 'into', 'from', 'some',
    // English - sizes/amounts
    'large', 'small', 'medium', 'whole', 'half', 'cup', 'cups',
    'tablespoon', 'tablespoons', 'teaspoon', 'teaspoons',
    'pound', 'pounds', 'ounce', 'ounces', 'piece', 'pieces',
    // English - prep descriptors (these describe HOW the ingredient is prepped, not WHAT it is)
    'fresh', 'dried', 'frozen', 'canned', 'raw', 'cooked',
    'sliced', 'diced', 'chopped', 'minced', 'grated', 'shredded',
    'crushed', 'ground', 'peeled', 'seeded', 'deveined', 'trimmed',
    'boneless', 'skinless', 'optional', 'taste', 'needed',
    'purpose', 'divided', 'packed', 'lightly', 'finely', 'roughly',
    'thinly', 'thickly', 'softened', 'melted', 'room', 'temperature',
    // German
    'und', 'mit', 'für', 'alle', 'frisch', 'getrocknet',
    'groß', 'große', 'klein', 'kleine', 'mittel', 'ganz', 'halb',
    'tasse', 'tassen', 'stück', 'stücke', 'geschnitten', 'gewürfelt',
    'gehackt', 'fein', 'nach', 'geschmack', 'bedarf',
    // Spanish
    'con', 'para', 'todo', 'toda', 'fresco', 'fresca', 'seco', 'seca',
    'grande', 'pequeño', 'pequeña', 'mediano', 'mediana', 'entero', 'entera', 'medio', 'media',
    'taza', 'tazas', 'trozo', 'trozos', 'cortado', 'cortada', 'picado', 'picada',
    'opcional', 'gusto', 'necesario',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fontScale = ref.watch(recipeFontScaleProvider);
    final matched = _matchIngredients();
    final timers = _timerLengths();
    // Ingredient names anchor bare-count scaling in the step text ("3 jalapeños").
    final ingredientNames = allIngredients
        .where((i) => i.notes != '__header__')
        .map((i) => i.name)
        .toList();
    final instruction = scaleFactor == 1.0
        ? step.instruction
        : scaleInstructionText(step.instruction, scaleFactor, ingredientNames);

    final c = context.appColors;
    final next = stepIndex + 1 < allSteps.length ? allSteps[stepIndex + 1].instruction : null;
    final where = [
      if (section != null) section!,
      '${l10n.stepNumber(stepNumber)} / $totalSteps',
      if (scaleFactor != 1.0) '${scaleFactor}x',
    ].join(' · ');
    // A paragraph-long step is set smaller, so it still fits the screen.
    final size = instruction.length > 260 ? 22.0 : instruction.length > 140 ? 26.0 : 30.0;

    return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(where, style: TextStyle(color: c.textTertiary, fontSize: 16)),
                const SizedBox(height: 10),
                Text(
                  instruction,
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    color: c.textPrimary,
                    fontSize: size * fontScale,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 22),
                // What this step uses, with the amounts.
                if (matched.isNotEmpty) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, ing) in matched.indexed) ...[
                          if (i > 0) Divider(height: 1, thickness: 1, color: c.textPrimary.withValues(alpha: 0.09)),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Text(
                              scaledIngredientLabel(ing.amount, ing.unit, ing.name, scaleFactor),
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 17 * fontScale,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                // A one-tap timer for each time the step names.
                for (final seconds in timers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilledButton.icon(
                      onPressed: () => onStartTimer(seconds),
                      style: FilledButton.styleFrom(
                        backgroundColor: c.fill,
                        foregroundColor: c.textPrimary,
                        minimumSize: const Size(double.infinity, 52),
                        maximumSize: const Size(double.infinity, double.infinity),
                      ),
                      icon: const Icon(Icons.timer_outlined, size: 20),
                      label: Text(l10n.cookingStartTimerFor(formatTimerLength(l10n, seconds))),
                    ),
                  ),
                if (next != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.cookingUpNext(next),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.textTertiary, fontSize: 16, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
        ),
    );
  }
}

class _IngredientsView extends ConsumerWidget {
  final List<Ingredient> ingredients;
  final double scaleFactor;
  final Set<String> checkedIds;
  final Function(String) onToggle;

  const _IngredientsView({required this.ingredients, this.scaleFactor = 1.0, required this.checkedIds, required this.onToggle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fontScale = ref.watch(recipeFontScaleProvider);
    return Responsive.constrainWidth(
      context,
      maxWidth: 700,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: ingredients.length,
        itemBuilder: (context, index) {
          final ing = ingredients[index];
          final isChecked = checkedIds.contains(ing.id);
          final isHeader = ing.notes == '__header__';

          // One node for a screen reader: the line, ticked or not.
          return MergeSemantics(
            child: Semantics(
              checked: isHeader ? null : isChecked,
              header: isHeader,
              child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isHeader ? null : () => onToggle(ing.id),
            child: Container(
              color: Colors.transparent,
              padding: EdgeInsets.fromLTRB(4, isHeader ? 20 : 12, 4, 12),
              child: Row(
                children: [
                  if (!isHeader) ...[
                    Icon(isChecked ? Icons.check_circle : Icons.circle_outlined, color: isChecked ? context.appColors.positive : context.appColors.outline),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Text(
                      ing.notes == '__header__'
                          ? ing.name
                          : scaledIngredientLabel(ing.amount, ing.unit, ing.name, scaleFactor),
                      style: TextStyle(fontFamily: isHeader ? 'Fraunces' : null, fontWeight: isHeader ? FontWeight.w600 : null, color: isChecked ? context.appColors.textTertiary : context.appColors.textPrimary, fontSize: (isHeader ? 21 : 18) * fontScale, decoration: isChecked ? TextDecoration.lineThrough : null),
                    ),
                  ),
                ],
              ),
            ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onTimer;
  final VoidCallback? onFinish;

  const _BottomBar({required this.currentStep, required this.totalSteps, this.onPrevious, this.onNext, required this.onTimer, this.onFinish});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    const height = 64.0;
    final quiet = IconButton.styleFrom(
      backgroundColor: c.fill,
      foregroundColor: c.textPrimary,
      disabledBackgroundColor: c.fill.withValues(alpha: 0.45),
      minimumSize: const Size(height, height),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
    // Big enough for messy hands: the way on takes most of the bar.
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.textPrimary.withValues(alpha: 0.09))),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 26),
                  tooltip: l10n.cookingModePrevious,
                  style: quiet,
                  onPressed: onPrevious,
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.timer_outlined, size: 26),
                  tooltip: l10n.cookingSetTimer,
                  style: quiet,
                  onPressed: onTimer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Tooltip(
                    message: onFinish != null ? l10n.cookingFinish : l10n.cookingModeNext,
                    child: FilledButton(
                      onPressed: onFinish ?? onNext,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, height),
                        maximumSize: const Size(double.infinity, height),
                        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text(
                        onFinish != null ? l10n.cookingFinish : l10n.cookingNextStep,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TimerChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(label: Text(label), onPressed: onTap);
  }
}