import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../services/ai_assistant_service.dart';
import '../../../services/ai_import_service.dart';
import '../../widgets/ai_assist_panel.dart';
import '../../widgets/app_snackbar.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/duration_format.dart' show formatDurationMinutes;
import '../../../utils/friendly_error.dart';
import '../../../ui/screens/import/ai_import_screen.dart';
import '../../widgets/app_controls.dart';

/// "Enhance with AI": the built-in AI tidies the recipe or changes it as asked,
/// or, in the part that folds open, the user copies a prompt with the recipe
/// into any other AI and pastes the JSON it returns. Either way the changes are
/// previewed first, then applied onto the existing recipe.
class RecipeEnhanceScreen extends ConsumerStatefulWidget {
  final String recipeId;
  const RecipeEnhanceScreen({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeEnhanceScreen> createState() => _RecipeEnhanceScreenState();
}

class _RecipeEnhanceScreenState extends ConsumerState<RecipeEnhanceScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  final _pasteController = TextEditingController();
  final _wishController = TextEditingController();

  /// The recipe the changes are shown against, and put onto when they are
  /// accepted.
  EnhanceSource? _source;
  bool _loading = true;
  bool _applying = false;
  String? _error;

  /// The answer in the preview, and what the recipe becomes with it.
  Map<String, dynamic>? _enhanced;
  EnhancementPlan? _plan;

  /// The recipe was changed after the preview was opened: accepting now
  /// replaces those changes too.
  bool _changedMeanwhile = false;
  bool _deletedMeanwhile = false;

  /// What the built-in AI made last, and the wish it was asked with. Kept, so
  /// that going back from the preview costs no second try.
  ({String wish, Map<String, dynamic> answer})? _aiAnswer;
  String _askedWish = '';
  bool _ownAiOpen = false;
  bool _compare = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final source = await EnhanceSource.load(ref.read(databaseProvider), widget.recipeId);
      if (!mounted) return;
      setState(() {
        _source = source;
        _loading = false;
      });
    } catch (e) {
      // DB read failed: drop the spinner; build() shows the error body since
      // _source stays null.
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _pasteController.dispose();
    _wishController.dispose();
    super.dispose();
  }

  void _copyBlob() {
    final source = _source;
    if (source == null) return;
    final blob = AiImportService.buildEnhanceBlob(source.recipe, source.ingredients, source.steps);
    Clipboard.setData(ClipboardData(text: blob));
    AppSnackbar.success(context, _l10n.enhanceCopied);
  }

  void _show(Map<String, dynamic> answer) {
    final plan = EnhancementPlan(_source!, answer);
    setState(() {
      _enhanced = answer;
      _plan = plan;
      _error = null;
    });
  }

  void _closePreview() => setState(() {
        _enhanced = null;
        _plan = null;
        _changedMeanwhile = false;
      });

  void _preview() {
    final text = _pasteController.text.trim();
    if (text.isEmpty) return;
    try {
      _show(AiImportService.parseSingleEnhancedRecipe(text));
      FocusScope.of(context).unfocus();
    } catch (e) {
      logError('Enhance', e);
      setState(() => _error = aiImportErrorMessage(AiImportService.checkEnhanced(text), _l10n));
    }
  }

  /// The answer of the built-in AI. Returns what is wrong with it, or null.
  String? _onAiAnswer(String recipes) {
    try {
      final answer = AiImportService.parseSingleEnhancedRecipe(recipes);
      setState(() => _aiAnswer = (wish: _askedWish, answer: answer));
      // The page has another wish by now: this is not its answer.
      if (_askedWish == _wishController.text.trim()) _show(answer);
      return null;
    } catch (e) {
      logError('Enhance', e);
      return _l10n.aiErrBusy;
    }
  }

  Future<void> _accept() async {
    final source = _source;
    final enhanced = _enhanced;
    if (source == null || enhanced == null || _applying) return;
    setState(() => _applying = true);
    final db = ref.read(databaseProvider);
    try {
      await AiImportService.applyEnhancement(shown: source, enhanced: enhanced, db: db);
      if (mounted) {
        AppSnackbar.success(context, _l10n.enhanceRecipeUpdated);
        Navigator.of(context).pop(true);
      }
    } on EnhanceConflict {
      await _startOver(db, enhanced);
    } catch (e) {
      _acceptFailed(e);
    }
  }

  void _acceptFailed(Object e) {
    if (!mounted) return;
    setState(() => _applying = false);
    AppSnackbar.error(context, _l10n.enhanceUpdateFailed(friendlyReason(_l10n, e)));
  }

  /// The recipe is not the one the changes were shown against any more.
  /// Shows them against the one that is stored now. The answer is kept: it
  /// may have cost a try, and the user can still want it.
  Future<void> _startOver(AppDatabase db, Map<String, dynamic> enhanced) async {
    try {
      final source = await EnhanceSource.load(db, widget.recipeId);
      if (!mounted) return;
      setState(() {
        _applying = false;
        _source = source;
        _plan = source == null ? null : EnhancementPlan(source, enhanced);
        _enhanced = source == null ? null : enhanced;
        _changedMeanwhile = source != null;
        _deletedMeanwhile = source == null;
      });
    } catch (e) {
      _acceptFailed(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = _plan;
    // Back leaves the preview first, the way the arrow does.
    return PopScope(
      canPop: plan == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_applying) _closePreview();
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: TouchPageTitle(_l10n.recipeEnhanceWithAi),
          leading: plan != null
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: _l10n.enhanceBackToEdit,
                  onPressed: _applying ? null : _closePreview,
                )
              : null,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _source == null
                ? _buildNotFound(theme)
                : plan != null
                    ? _buildPreview(theme, plan)
                    : _buildInput(theme),
      ),
    );
  }

  Widget _buildNotFound(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(_deletedMeanwhile ? _l10n.enhanceRecipeDeleted : _l10n.enhanceLoadFailed,
                style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(_l10n.shortcutGoBack),
            ),
          ],
        ),
      ),
    );
  }

  // ── Input phase ──────────────────────────────────────────────
  Widget _buildInput(ThemeData theme) {
    // Another wish is another request: the last answer is not its.
    final wish = _wishController.text.trim();
    final answer = _aiAnswer?.wish == wish ? _aiAnswer?.answer : null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          _l10n.aiFixTitle,
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          _l10n.enhanceIntroBody,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        AiAssistPanel(
          actionLabel: _l10n.aiFixAction,
          ask: (ai, cancel) {
            final source = _source!;
            final wish = _askedWish = _wishController.text.trim();
            return ai.enhance(
              AiImportService.serializeRecipeForEnhance(source.recipe, source.ingredients, source.steps),
              instruction: wish,
              cancel: cancel,
            );
          },
          onAnswer: _onAiAnswer,
          onUnavailable: () => setState(() => _ownAiOpen = true),
          reviewLabel: _l10n.enhancePreviewChanges,
          onReview: answer == null ? null : () => _show(answer),
          input: (locked) => [
            TextField(
              controller: _wishController,
              enabled: !locked,
              onChanged: (_) => setState(() {}),
              minLines: 1,
              maxLines: 4,
              maxLength: AiAssistantService.maxInstructionLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _l10n.aiFixLabel,
                hintText: _l10n.aiFixExample,
                hintMaxLines: 2,
                // The limit is far off: no count under an empty box.
                counterText: '',
                border: const OutlineInputBorder(borderRadius: Radii.lgAll),
              ),
            ),
            const SizedBox(height: Space.md),
          ],
        ),
        const SizedBox(height: Space.lg),
        OwnAiSection(
          open: _ownAiOpen,
          onToggle: () => setState(() => _ownAiOpen = !_ownAiOpen),
          child: _ownAi(theme),
        ),
      ],
    );
  }

  /// The prompt to copy, and the box its answer goes in.
  Widget _ownAi(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepCard(theme,
            n: '1',
            title: _l10n.enhanceStep1Title,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _copyBlob,
                icon: const Icon(Icons.copy_rounded),
                label: Text(_l10n.enhanceCopyButton),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            )),
        const SizedBox(height: 12),
        _stepCard(theme,
            n: '2',
            title: _l10n.enhanceStep2Title,
            child: Text(
              _l10n.enhanceStep2Body,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )),
        const SizedBox(height: 12),
        _stepCard(theme,
            n: '3',
            title: _l10n.enhanceStep3Title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _pasteController,
                  maxLines: 8,
                  minLines: 5,
                  style: theme.textTheme.bodySmall,
                  decoration: InputDecoration(
                    hintText: '{ "title": ... }',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline, size: 16, color: theme.colorScheme.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(_error!,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: _preview,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(_l10n.enhancePreviewChanges),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            )),
      ],
    );
  }

  Widget _stepCard(ThemeData theme, {required String n, required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(n,
                    style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700, color: theme.colorScheme.onPrimaryContainer)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ── Preview phase ────────────────────────────────────────────
  Widget _buildPreview(ThemeData theme, EnhancementPlan plan) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _changeSummary(theme, plan),
              const SizedBox(height: 14),
              _viewToggle(theme),
              const SizedBox(height: 16),
              if (_compare)
                ..._buildCompare(theme, plan)
              else ...[
                Text(plan.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                if ((plan.description ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(plan.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
                const SizedBox(height: 20),
                _previewSectionTitle(theme, _l10n.ingredientsTitle),
                const SizedBox(height: 8),
                ..._buildIngredientPreview(theme, plan.ingredients),
                const SizedBox(height: 20),
                _previewSectionTitle(theme, _l10n.instructionsTitle),
                const SizedBox(height: 8),
                ..._buildStepPreview(theme, plan.steps),
                if ((plan.notes ?? '').isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _previewSectionTitle(theme, _l10n.notesTitle),
                  const SizedBox(height: 8),
                  Text(plan.notes!, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                ],
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Next to the button it is about, in sight wherever the list
                // is scrolled to. In very large letters it scrolls itself.
                if (_changedMeanwhile) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.3),
                    child: SingleChildScrollView(
                      child: Semantics(liveRegion: true, child: _warning(theme, _l10n.enhanceRecipeChanged)),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _applying ? null : _closePreview,
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        child: Text(_l10n.actionDiscard),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: _applying ? null : _accept,
                        icon: _applying
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.check_rounded),
                        label: Text(_l10n.enhanceAccept),
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Everything that will be another way than it is now. What only the
  /// Compare view can show in full (long texts, the lists) is at least named.
  Widget _changeSummary(ThemeData theme, EnhancementPlan plan) {
    final EnhanceSource(:recipe, :ingredients, :steps) = plan.source;
    final oldIngHeaders = ingredients.where((i) => i.notes == '__header__').length;
    final oldStepHeaders = steps.where((s) => s.notes == '__header__').length;
    final newIngHeaders = plan.ingredients.where((i) => i.isHeader).length;
    final newStepHeaders = plan.steps.where((s) => s.isHeader).length;

    final oldRealIng = ingredients.length - oldIngHeaders;
    final newRealIng = plan.ingredients.length - newIngHeaders;
    final oldRealStep = steps.length - oldStepHeaders;
    final newRealStep = plan.steps.length - newStepHeaders;
    final addedSections = ((newIngHeaders - oldIngHeaders) + (newStepHeaders - oldStepHeaders)).clamp(0, 999);

    final values = [
      (_l10n.recipeFieldTitle, recipe.title, plan.title),
      (_l10n.recipeFieldServings, recipe.servings, plan.servings),
      (_l10n.prepMin, recipe.prepTimeMinutes?.toString(), plan.prepTimeMinutes?.toString()),
      (_l10n.cookMin, recipe.cookTimeMinutes?.toString(), plan.cookTimeMinutes?.toString()),
    ].where((v) => !EnhancementPlan.same(v.$2, v.$3)).toList();

    final color = theme.accentText;
    final chips = [
      if (addedSections > 0) _summaryChip(theme, Icons.segment, _l10n.enhanceSectionsAdded(addedSections), color),
      if (newRealIng != oldRealIng)
        _summaryChip(theme, Icons.warning_amber_rounded, _l10n.enhanceIngredientCount(oldRealIng, newRealIng),
            theme.colorScheme.error),
      if (plan.changedIngredients > 0)
        _summaryChip(theme, Icons.scale_outlined, _l10n.enhanceIngredientsChanged(plan.changedIngredients), color),
      if (newRealStep != oldRealStep)
        _summaryChip(theme, Icons.list_alt, _l10n.enhanceStepCount(oldRealStep, newRealStep), color),
      if (plan.stepsReordered) _summaryChip(theme, Icons.swap_vert_rounded, _l10n.enhanceStepsReordered, color),
      if (plan.rewordedSteps > 0)
        _summaryChip(theme, Icons.edit_note_rounded, _l10n.enhanceStepsReworded(plan.rewordedSteps), color),
      if (plan.changedStepTimes > 0)
        _summaryChip(theme, Icons.timer_outlined, _l10n.enhanceStepTimesChanged(plan.changedStepTimes), color),
      for (final (label, before, after) in [
        (_l10n.recipeFieldDescription, recipe.description, plan.description),
        (_l10n.notesTitle, recipe.notes, plan.notes),
      ])
        if (!EnhancementPlan.same(before, after))
          _summaryChip(theme, Icons.notes_rounded, _l10n.enhanceFieldChanged(label), color),
      if ((recipe.courseId ?? '') != (plan.courseId ?? ''))
        _summaryChip(theme, Icons.restaurant_menu, _l10n.enhanceCourseAdded, color),
      if ((recipe.categoryId ?? '') != (plan.categoryId ?? ''))
        _summaryChip(theme, Icons.category_outlined, _l10n.enhanceCategoryAdded, color),
    ];
    if (chips.isEmpty && values.isEmpty) {
      chips.add(_summaryChip(
        theme,
        Icons.check_circle_outline,
        plan.listsChanged ? _l10n.enhanceFormattingRefined : _l10n.enhanceNoChanges,
        color,
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_l10n.enhanceWhatChanged, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline)),
        for (final (label, before, after) in values) ...[
          const SizedBox(height: 8),
          _valueChange(theme, label, before, after),
        ],
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
        if (newRealIng != oldRealIng) ...[
          const SizedBox(height: 8),
          Text(_l10n.enhanceIngredientCountWarning,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
        ],
        for (final recipe in plan.lostLinks) ...[
          const SizedBox(height: 8),
          _warning(theme, _l10n.enhanceLinkLost(recipe)),
        ],
        for (final (:recipe, :ingredient) in plan.movedLinks) ...[
          const SizedBox(height: 8),
          Text(_l10n.enhanceLinkMoved(recipe, ingredient),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ],
    );
  }

  /// "Servings  4 → 2".
  Widget _valueChange(ThemeData theme, String label, String? before, String? after) {
    String shown(String? value) => (value ?? '').trim().isEmpty ? _l10n.none : value!.trim();
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '$label  ', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
        TextSpan(text: '${shown(before)} → '),
        TextSpan(text: shown(after), style: TextStyle(fontWeight: FontWeight.w700, color: theme.accentText)),
      ]),
      style: theme.textTheme.bodyMedium,
    );
  }

  Widget _warning(ThemeData theme, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.warning_amber_rounded, size: 18, color: theme.colorScheme.error),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error, height: 1.35)),
        ),
      ],
    );
  }

  Widget _summaryChip(ThemeData theme, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Widget _viewToggle(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: _toggleSeg(theme, _l10n.enhanceResult, !_compare, () => setState(() => _compare = false))),
          Expanded(child: _toggleSeg(theme, _l10n.enhanceCompare, _compare, () => setState(() => _compare = true))),
        ],
      ),
    );
  }

  Widget _toggleSeg(ThemeData theme, String label, bool selected, VoidCallback onTap) {
    return Clickable(
      onTap: onTap,
      selected: selected,
      focusRadius: BorderRadius.circular(9),
      builder: (context, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
            )),
      ),
    );
  }

  List<Widget> _buildCompare(ThemeData theme, EnhancementPlan plan) {
    final EnhanceSource(:recipe, :ingredients, :steps) = plan.source;
    ({String text, bool header}) ingredient(bool header, String name, String? amount, String? unit, String? notes) {
      if (header) return (text: name, header: true);
      final line = [amount, unit, name].map((s) => (s ?? '').trim()).where((s) => s.isNotEmpty).join(' ');
      final note = (notes ?? '').trim();
      return (text: note.isEmpty ? line : '$line, $note', header: false);
    }

    ({String text, bool header}) step(bool header, String instruction, int? minutes, String? notes) {
      if (header) return (text: instruction.trim(), header: true);
      final time = formatDurationMinutes(_l10n, minutes);
      final note = (notes ?? '').trim();
      return (
        text: '${instruction.trim()}${time == null ? '' : ' ($time)'}${note.isEmpty ? '' : '\n$note'}',
        header: false,
      );
    }

    List<({String text, bool header})> about(
        String title, String? description, String? servings, int? prep, int? cook) {
      return [
        (text: title.trim(), header: true),
        if ((description ?? '').trim().isNotEmpty) (text: description!.trim(), header: false),
        for (final (label, value) in [
          (_l10n.recipeFieldServings, servings),
          (_l10n.prepMin, prep?.toString()),
          (_l10n.cookMin, cook?.toString()),
        ])
          if ((value ?? '').trim().isNotEmpty) (text: '$label  ${value!.trim()}', header: false),
      ];
    }

    List<({String text, bool header})> lines(String? text) => [
          for (final line in (text ?? '').trim().split('\n'))
            if (line.trim().isNotEmpty) (text: line.trim(), header: false),
        ];

    final aboutDiff = _lineDiff(
      about(recipe.title, recipe.description, recipe.servings, recipe.prepTimeMinutes, recipe.cookTimeMinutes),
      about(plan.title, plan.description, plan.servings, plan.prepTimeMinutes, plan.cookTimeMinutes),
    );
    final ingDiff = _lineDiff(
      [for (final i in ingredients) ingredient(i.notes == '__header__', i.name, i.amount, i.unit, i.notes)],
      [for (final i in plan.ingredients) ingredient(i.isHeader, i.name, i.amount, i.unit, i.notes)],
    );
    final stepDiff = _lineDiff(
      [for (final s in steps) step(s.notes == '__header__', s.instruction, s.durationMinutes, s.notes)],
      [for (final s in plan.steps) step(s.isHeader, s.instruction, s.durationMinutes, s.notes)],
    );
    final notesDiff = _lineDiff(lines(recipe.notes), lines(plan.notes));

    return [
      Row(children: [
        _legendDot(theme, Colors.green, _l10n.enhanceAdded),
        const SizedBox(width: 14),
        _legendDot(theme, Colors.red, _l10n.enhanceRemoved),
      ]),
      const SizedBox(height: 12),
      ...aboutDiff.map((op) => _diffRow(theme, op)),
      const SizedBox(height: 20),
      _previewSectionTitle(theme, _l10n.ingredientsTitle),
      const SizedBox(height: 8),
      ...ingDiff.map((op) => _diffRow(theme, op)),
      const SizedBox(height: 20),
      _previewSectionTitle(theme, _l10n.instructionsTitle),
      const SizedBox(height: 8),
      ...stepDiff.map((op) => _diffRow(theme, op)),
      if (notesDiff.isNotEmpty) ...[
        const SizedBox(height: 20),
        _previewSectionTitle(theme, _l10n.notesTitle),
        const SizedBox(height: 8),
        ...notesDiff.map((op) => _diffRow(theme, op)),
      ],
    ];
  }

  Widget _legendDot(ThemeData theme, Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 5),
      Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
    ]);
  }

  Widget _diffRow(ThemeData theme, _DiffOp op) {
    final isDark = theme.brightness == Brightness.dark;
    Color? bg;
    Color marker;
    switch (op.kind) {
      case _DiffKind.add:
        bg = Colors.green.withValues(alpha: isDark ? 0.20 : 0.12);
        marker = theme.readable(Colors.green);
        break;
      case _DiffKind.remove:
        bg = Colors.red.withValues(alpha: isDark ? 0.18 : 0.10);
        marker = theme.colorScheme.error;
        break;
      case _DiffKind.same:
        bg = null;
        marker = Colors.transparent;
        break;
    }
    final removed = op.kind == _DiffKind.remove;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 14,
          child: Text(
            op.kind == _DiffKind.add
                ? '+'
                : op.kind == _DiffKind.remove
                    ? '−'
                    : '',
            style: theme.textTheme.bodyMedium?.copyWith(color: marker, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            op.text,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: op.header ? FontWeight.w700 : FontWeight.normal,
              color: removed ? theme.colorScheme.outline : (op.header ? theme.accentText : null),
              decoration: removed ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _previewSectionTitle(ThemeData theme, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Divider(height: 1, color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ],
    );
  }

  Widget _sectionHeader(ThemeData theme, String title, {required double top}) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 4),
        child: Text(title,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: theme.accentText)),
      );

  List<Widget> _buildIngredientPreview(ThemeData theme, List<PlannedIngredient> ingredients) {
    return [
      for (final ing in ingredients)
        if (ing.isHeader)
          _sectionHeader(theme, ing.name, top: 12)
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 70,
                child: Text([ing.amount, ing.unit].nonNulls.join(' '),
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ing.name, style: theme.textTheme.bodyMedium),
                    if ((ing.notes ?? '').trim().isNotEmpty) _smallNote(theme, ing.notes!.trim()),
                  ],
                ),
              ),
            ]),
          ),
    ];
  }

  Widget _smallNote(ThemeData theme, String text) =>
      Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant));

  List<Widget> _buildStepPreview(ThemeData theme, List<PlannedStep> steps) {
    final rows = <Widget>[];
    var n = 0;
    for (final step in steps) {
      if (step.isHeader) {
        n = 0;
        rows.add(_sectionHeader(theme, step.instruction, top: 14));
        continue;
      }
      n += 1;
      final time = formatDurationMinutes(_l10n, step.durationMinutes);
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colorScheme.primaryContainer),
            child: Text('$n',
                style: theme.textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.onPrimaryContainer)),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.instruction, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                if (step.timeChanged)
                  Text(
                    '${formatDurationMinutes(_l10n, step.before!.durationMinutes) ?? _l10n.none} → ${time ?? _l10n.none}',
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: theme.accentText),
                  )
                else if (time != null)
                  _smallNote(theme, time),
                if ((step.notes ?? '').isNotEmpty) _smallNote(theme, step.notes!),
              ],
            ),
          )),
        ]),
      ));
    }
    return rows;
  }
}

enum _DiffKind { same, add, remove }

class _DiffOp {
  final String text;
  final bool header;
  final _DiffKind kind;
  const _DiffOp(this.text, this.header, this.kind);
}

/// Classic LCS line diff: returns the merged old→new sequence tagged
/// same / added / removed.
List<_DiffOp> _lineDiff(
  List<({String text, bool header})> a,
  List<({String text, bool header})> b,
) {
  final n = a.length, m = b.length;
  final dp = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = a[i].text == b[j].text
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }
  final ops = <_DiffOp>[];
  var i = 0, j = 0;
  while (i < n && j < m) {
    if (a[i].text == b[j].text) {
      ops.add(_DiffOp(b[j].text, b[j].header, _DiffKind.same));
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      ops.add(_DiffOp(a[i].text, a[i].header, _DiffKind.remove));
      i++;
    } else {
      ops.add(_DiffOp(b[j].text, b[j].header, _DiffKind.add));
      j++;
    }
  }
  while (i < n) {
    ops.add(_DiffOp(a[i].text, a[i].header, _DiffKind.remove));
    i++;
  }
  while (j < m) {
    ops.add(_DiffOp(b[j].text, b[j].header, _DiffKind.add));
    j++;
  }
  return ops;
}
