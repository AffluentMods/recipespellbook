import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import '../../../utils/native_file_image.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart' hide Step;
import '../../../utils/step_durations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

import '../../../data/app_enums.dart';
import '../../../data/ingredient_images.dart';
import '../../../data/localized_units.dart';
import '../../../data/nutrition_data.dart';
import '../../../utils/duration_format.dart' show formatDurationMinutes;
import '../../../utils/ingredient_utils.dart' show scaleInstructionText;
import '../../../utils/planned_servings.dart'
    show plannedServingsScale, recipeServingsCount;
import '../../../utils/servings_label.dart';
import '../../../utils/unit_conversion.dart';
import '../../../utils/video_link.dart';
import '../../../models/recipe_extras.dart';
import '../../../models/recipe_pair.dart';
import '../../../providers/recipe_pairs_provider.dart';
import '../../../services/cooking_log_service.dart' show cookingLogRevisionProvider;
import '../../../services/my_notes_service.dart' show myNotesRevisionProvider;
import '../../../utils/responsive_utils.dart';
import '../../../database/database.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../services/image_service.dart';
import '../../../services/recipe_print_service.dart';
import '../../../services/recipe_translation_service.dart';
import '../../../services/translation_original.dart';
import '../../../services/shopping_list_generator.dart';
import '../../../services/allergen_detector.dart';
import '../../../services/collab_service.dart';
import '../../../services/sync_service.dart';
import '../../../providers/collab_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../ui/widgets/cooking_mode_screen.dart';
import '../../../utils/default_recipe_images.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/recipe_view_timer.dart';
import '../../../utils/friendly_error.dart';
import '../../shell/shell_navigation.dart';
import '../../widgets/add_to_meal_plan_dialogue.dart';
import '../../widgets/allergy_banner.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/cooking_log.dart';
import '../../widgets/nutrition_calculation_sheet.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_photo_gallery.dart';
import '../../widgets/recipe_print_sheet.dart';
import '../../widgets/recipe_share_sheet.dart';
import '../../widgets/recipe_image.dart';
import '../../widgets/recipe_source_line.dart';
import '../../widgets/recipe_tags_display.dart';
import '../../widgets/sub_recipe_selection_sheet.dart';
import '../../widgets/translate_widgets.dart';
import '../settings/ingredient_substitutions_screen.dart' show showIngredientSubsSheet;
import '../settings/nutrition_settings_screen.dart';
import '../community/community_publish_screen.dart';
import 'recipe_enhance_screen.dart';
import '../../widgets/sheet_chrome.dart';
import '../../../theme/calm_page_transitions.dart';
import '../../../utils/step_ingredient_matcher.dart';
import '../../widgets/my_notes_card.dart';
import '../../widgets/tap_area.dart';
import '../../widgets/version_switch.dart';
import 'pair_versions_sheet.dart';

part 'recipe_desktop.dart';


// ============ MAIN SCREEN ============

class _PreloadedRecipeBundle {
  final Recipe recipe;
  final List<Ingredient> ingredients;
  final List<Step> steps;
  final NutritionData? nutrition;
  final Map<String, List<RecipeLinkInfo>> ingredientLinksMap;
  final int? preservedPeople;

  const _PreloadedRecipeBundle({
    required this.recipe,
    required this.ingredients,
    required this.steps,
    required this.nutrition,
    required this.ingredientLinksMap,
    this.preservedPeople,
  });
}

class RecipeScreen extends ConsumerStatefulWidget {
  final String recipeId;
  /// When true, the back button is hidden (used inside MasterDetailLayout).
  final bool isDetailPane;
  /// Called when the user closes the detail pane (X button in master-detail mode).
  final VoidCallback? onClose;
  /// Called in detail-pane mode when switching to another recipe (for example
  /// via the At home | Chef version switch) so the parent list updates its
  /// selected row, highlight, and keyboard target.
  final ValueChanged<String>? onSelectRecipe;
  /// Opened from a planned meal: the number of people it is planned for. The
  /// servings scaler starts there; the stored recipe is not changed.
  final int? plannedServings;

  /// Go straight into cooking mode once the recipe is loaded ("Start cooking"
  /// on Home). Closing it leaves the recipe open.
  final bool startCooking;

  const RecipeScreen({
    super.key,
    required this.recipeId,
    this.isDetailPane = false,
    this.onClose,
    this.onSelectRecipe,
    this.plannedServings,
    this.startCooking = false,
  });

  @override
  ConsumerState<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends ConsumerState<RecipeScreen> with SingleTickerProviderStateMixin {
  /// Short-lived handoff cache so swapping between paired versions via
  /// `context.replace` or `onSelectRecipe` renders the partner on frame 1
  /// without flashing a loading spinner.
  static final Map<String, _PreloadedRecipeBundle> _pendingSwaps = {};

  Recipe? _recipe;
  List<Ingredient> _ingredients = [];
  List<Step> _steps = [];
  NutritionData? _nutrition;
  Map<String, List<RecipeLinkInfo>> _ingredientLinksMap = {};
  bool _isLoading = true;
  bool _isSwapping = false;
  PairRole? _swappingToRole;
  int _swapGen = 0;
  double _scaleFactor = 1.0;
  bool _servingsTouched = false;
  bool _plannedScaleApplied = false;
  late bool _cookOnLoad = widget.startCooking;
  UnitConversion _unitConversion = UnitConversion.none;

  bool get _actionsEnabled =>
      !_isSwapping && _recipe != null && _recipe!.id == widget.recipeId;

  // On-demand recipe translation state
  String? _detectedLanguage;
  TranslatedRecipe? _translation;
  bool _showTranslated = false;
  bool _isTranslating = false;
  bool _translateNotes = true;
  bool _userChoseOriginal = false;
  String? _lastAutoTranslateTarget;

  Map<String, String> get _originalIngredientNames {
    final recipe = _recipe;
    final saved = recipe == null
        ? const <String, String>{}
        : TranslationOriginal.ingredientNames(recipe);
    return {
      for (final i in _ingredients) i.id: saved[i.id] ?? i.name,
    };
  }

  Recipe get _displayRecipe =>
      (_showTranslated && _translation != null) ? _translation!.applyToRecipe(_recipe!) : _recipe!;
  List<Ingredient> get _displayIngredients =>
      (_showTranslated && _translation != null) ? _translation!.ingredients : _ingredients;
  List<Step> get _displaySteps =>
      (_showTranslated && _translation != null) ? _translation!.steps : _steps;

  String _effectiveAppLanguage(BuildContext context) {
    final setting = ref.watch(settingsProvider.select((s) => s.languageCode));
    final norm = normalizeLanguageCode(setting);
    if (norm != null) return norm;
    return normalizeLanguageCode(Localizations.localeOf(context).languageCode) ?? 'en';
  }

  late TabController _tabController;

  /// The recipe counts as viewed ("Jump back in", recently viewed) only once
  /// it has been open for [recipeViewedAfter], not on a quick look.
  late final RecipeViewTimer _viewTimer = RecipeViewTimer(
    (id) => ref.read(recipeDaoProvider).updateLastViewed(id),
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);

    // Apply measurement system preference as default conversion (unless auto-convert is off)
    _unitConversion = _defaultConversionFor(ref.read(settingsProvider));

    final preloaded = _pendingSwaps.remove(widget.recipeId);
    if (preloaded != null) {
      _applyPreloadedBundle(preloaded);
    } else {
      _loadRecipe();
    }
    _viewTimer.start(widget.recipeId);
  }

  void _applyPreloadedBundle(_PreloadedRecipeBundle bundle) {
    _recipe = bundle.recipe;
    _ingredients = bundle.ingredients;
    _steps = bundle.steps;
    _nutrition = bundle.nutrition;
    _ingredientLinksMap = bundle.ingredientLinksMap;
    _isLoading = false;
    _isSwapping = false;
    _swappingToRole = null;
    _translation = null;
    _showTranslated = false;
    _isTranslating = false;
    _userChoseOriginal = false;
    _lastAutoTranslateTarget = null;
    _plannedScaleApplied = true;

    final targetPeople = bundle.preservedPeople ?? widget.plannedServings;
    if (targetPeople != null && targetPeople > 0) {
      final scale = plannedServingsScale(targetPeople, bundle.recipe.servings);
      _scaleFactor =
          scale != 1.0 ? double.parse(scale.toStringAsFixed(4)) : 1.0;
      _servingsTouched = true;
    } else {
      _scaleFactor = 1.0;
      _servingsTouched = false;
    }

    _detectedLanguage = RecipeTranslationService.detectRecipeLanguage(
      title: bundle.recipe.title,
      description: bundle.recipe.description,
      ingredients: bundle.ingredients,
      steps: bundle.steps,
      notes: bundle.recipe.notes,
    );
  }

  int? _preservedPeopleForSwap() {
    if (!_servingsTouched && widget.plannedServings == null) return null;
    final base = recipeServingsCount(_recipe?.servings);
    if (base != null && base > 0) {
      final people = (base * _scaleFactor).round();
      return people > 0 ? people : 1;
    }
    return widget.plannedServings;
  }

  Future<_PreloadedRecipeBundle?> _fetchRecipeBundle(
    String id, {
    int? preservedPeople,
  }) async {
    final dao = ref.read(recipeDaoProvider);
    final recipe = await dao.getRecipeById(id);
    if (recipe == null || recipe.deletedAt != null) return null;

    final ingredients = await dao.getIngredientsForRecipe(id);
    final steps = await dao.getStepsForRecipe(id);
    final ingredientLinksMap = await dao.getIngredientLinksMap(id);

    NutritionData? nutrition;
    if (recipe.nutritionJson != null && recipe.nutritionJson!.isNotEmpty) {
      try {
        final json = jsonDecode(recipe.nutritionJson!) as Map<String, dynamic>;
        nutrition = NutritionData.fromJson(json);
      } catch (e) {
        debugPrint('Failed to parse nutrition JSON: $e');
      }
    }

    return _PreloadedRecipeBundle(
      recipe: recipe,
      ingredients: ingredients,
      steps: steps,
      nutrition: nutrition,
      ingredientLinksMap: ingredientLinksMap,
      preservedPeople: preservedPeople,
    );
  }

  Future<void> _switchToVersion(String partnerId, PairRole targetRole) async {
    if (_isSwapping || _recipe == null || partnerId == _recipe!.id) return;
    final myGen = ++_swapGen;
    final fromRecipeId = _recipe!.id;
    final preservedPeople = _preservedPeopleForSwap();

    setState(() {
      _isSwapping = true;
      _swappingToRole = targetRole;
    });

    _PreloadedRecipeBundle? bundle;
    try {
      bundle = await _fetchRecipeBundle(
        partnerId,
        preservedPeople: preservedPeople,
      );
    } catch (e) {
      debugPrint('[RecipeScreen] Failed to load paired version $partnerId: $e');
      bundle = null;
    }

    if (!mounted || myGen != _swapGen || widget.recipeId != fromRecipeId) {
      return;
    }

    if (bundle == null) {
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _isSwapping = false;
        _swappingToRole = null;
      });
      ref.invalidate(recipePairsProvider);
      AppSnackbar.info(context, l10n.versionPartnerUnavailable);
      return;
    }

    if (widget.isDetailPane && widget.onSelectRecipe != null) {
      _pendingSwaps[partnerId] = bundle;
      widget.onSelectRecipe!(partnerId);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || myGen != _swapGen) return;
        if (_isSwapping && widget.recipeId != partnerId) {
          _pendingSwaps.remove(partnerId);
          setState(() {
            _isSwapping = false;
            _swappingToRole = null;
          });
        }
      });
      return;
    }

    final router = GoRouter.maybeOf(context);
    if (router != null) {
      _pendingSwaps[partnerId] = bundle;
      final url = preservedPeople != null
          ? '/recipe/$partnerId?servings=$preservedPeople'
          : '/recipe/$partnerId';
      router.replace(url);
      return;
    }

    setState(() => _applyPreloadedBundle(bundle!));
  }

  UnitConversion _defaultConversionFor(AppSettings settings) {
    if (!settings.autoConvertUnits) return UnitConversion.none;
    return settings.measurementSystem == MeasurementSystem.metric
        ? UnitConversion.toMetric
        : UnitConversion.toImperial;
  }

  Future<void> _openUnitSettings() async {
    final before = ref.read(settingsProvider);
    await context.push('/settings');
    if (!mounted) return;
    final after = ref.read(settingsProvider);
    if (after.autoConvertUnits != before.autoConvertUnits ||
        after.measurementSystem != before.measurementSystem) {
      setState(() => _unitConversion = _defaultConversionFor(after));
    }
  }

  String _defaultUnitSummary(AppSettings settings) {
    final l10n = AppLocalizations.of(context)!;
    if (!settings.autoConvertUnits) return l10n.unitsDefaultOriginal;
    return l10n.unitsDefaultIs(switch (settings.measurementSystem) {
      MeasurementSystem.us => l10n.settingsMeasurementsUS,
      MeasurementSystem.metric => l10n.settingsMeasurementsMetric,
    });
  }

  @override
  void didUpdateWidget(covariant RecipeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipeId != widget.recipeId) {
      _swapGen++;
      final preloaded = _pendingSwaps.remove(widget.recipeId);
      if (preloaded != null) {
        _applyPreloadedBundle(preloaded);
        _viewTimer.start(widget.recipeId);
        return;
      }
      _isLoading = true;
      _isSwapping = false;
      _swappingToRole = null;
      _scaleFactor = 1.0;
      _servingsTouched = false;
      _plannedScaleApplied = false;
      _translation = null;
      _showTranslated = false;
      _isTranslating = false;
      _userChoseOriginal = false;
      _lastAutoTranslateTarget = null;
      _viewTimer.start(widget.recipeId);
      _loadRecipe();
    }
  }

  @override
  void dispose() {
    _viewTimer.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRecipe() async {
    // Also called once something else is done, when the page may be gone.
    if (!mounted) return;
    final id = widget.recipeId;
    // A list's detail pane may show another recipe by the time this is read.
    final dao = ref.read(recipeDaoProvider);
    final recipe = await dao.getRecipeById(id);
    if (!mounted || id != widget.recipeId) return;
    if (recipe == null) {
      // In a list's detail pane, close the pane rather than the list page.
      if (widget.isDetailPane) {
        widget.onClose?.call();
      } else {
        popOrGo(context, '/');
      }
      return;
    }

    final ingredients = await dao.getIngredientsForRecipe(id);
    final steps = await dao.getStepsForRecipe(id);
    final ingredientLinksMap = await dao.getIngredientLinksMap(id);

    // Parse nutrition from nutritionJson field
    NutritionData? nutrition;
    if (recipe.nutritionJson != null && recipe.nutritionJson!.isNotEmpty) {
      try {
        final json = jsonDecode(recipe.nutritionJson!) as Map<String, dynamic>;
        nutrition = NutritionData.fromJson(json);
      } catch (e) {
        debugPrint('Failed to parse nutrition JSON: $e');
      }
    }

    if (!mounted || id != widget.recipeId) return;
    setState(() {
      // Opened from the planner: start the scaler at the planned number of
      // people, once (a reload after an edit keeps whatever the user set).
      if (!_plannedScaleApplied) {
        _plannedScaleApplied = true;
        final planned = widget.plannedServings;
        if (planned != null) {
          _servingsTouched = true;
          final scale = plannedServingsScale(planned, recipe.servings);
          if (scale != 1.0) _scaleFactor = double.parse(scale.toStringAsFixed(4));
        }
      }
      _recipe = recipe;
      _ingredients = ingredients;
      _steps = steps;
      _nutrition = nutrition;
      _ingredientLinksMap = ingredientLinksMap;
      _detectedLanguage = RecipeTranslationService.detectRecipeLanguage(
        title: recipe.title,
        description: recipe.description,
        ingredients: ingredients,
        steps: steps,
        notes: recipe.notes,
      );
      if (_translation != null) {
        if (_translation!.recipeId != recipe.id ||
            _translation!.fingerprint !=
                RecipeTranslationService.fingerprintFor(recipe, ingredients, steps)) {
          _translation = null;
          _showTranslated = false;
        } else {
          _translation = RecipeTranslationService.rehydrateOnCurrent(
            _translation!,
            ingredients,
            steps,
          );
        }
      }
      _isLoading = false;
    });

    if (_cookOnLoad) {
      _cookOnLoad = false;
      if (steps.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _cook();
        });
      }
    }
  }

  void _maybeAutoTranslate(String appLang) {
    if (_recipe == null || _recipe!.id != widget.recipeId || _isLoading) return;
    if (_lastAutoTranslateTarget != null && _lastAutoTranslateTarget != appLang) {
      _userChoseOriginal = false;
      _lastAutoTranslateTarget = null;
    }
    if (_userChoseOriginal || _isTranslating) return;
    if (_detectedLanguage == null || _detectedLanguage == appLang) return;
    if (_showTranslated && _translation?.targetLang == appLang) return;
    if (_lastAutoTranslateTarget == appLang) return;
    _lastAutoTranslateTarget = appLang;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _userChoseOriginal || _isTranslating) return;
      _translateTo(appLang, silent: true);
    });
  }

  Future<void> _translateTo(String targetLangCode, {bool silent = false}) async {
    final recipe = _recipe;
    if (recipe == null || _isTranslating) return;
    final l10n = AppLocalizations.of(context)!;
    final normTarget = normalizeLanguageCode(targetLangCode) ?? targetLangCode;
    if (!silent) _userChoseOriginal = false;

    // If we already hold this exact translation in state, just toggle it on.
    if (_translation != null &&
        _translation!.recipeId == recipe.id &&
        _translation!.targetLang == normTarget &&
        _translation!.notesIncluded == _translateNotes) {
      setState(() => _showTranslated = true);
      return;
    }

    setState(() => _isTranslating = true);
    try {
      final result = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: _ingredients,
        steps: _steps,
        targetLang: normTarget,
        sourceLang: _detectedLanguage,
        includeNotes: _translateNotes,
      );
      if (!mounted || widget.recipeId != recipe.id || _recipe == null) return;
      final currentFp = RecipeTranslationService.fingerprintFor(_recipe!, _ingredients, _steps);
      if (currentFp != result.fingerprint) {
        setState(() => _isTranslating = false);
        return;
      }
      if (silent && (_userChoseOriginal || _effectiveAppLanguage(context) != normTarget)) {
        setState(() => _isTranslating = false);
        return;
      }
      setState(() {
        _translation = RecipeTranslationService.rehydrateOnCurrent(
          result,
          _ingredients,
          _steps,
        );
        _showTranslated = true;
        _isTranslating = false;
      });
    } catch (e) {
      debugPrint('[RecipeScreen] Translation failed: $e');
      if (!mounted || widget.recipeId != recipe.id) return;
      setState(() => _isTranslating = false);
      if (!silent) AppSnackbar.info(context, l10n.translationFailed);
    }
  }

  void _showOriginal() {
    _userChoseOriginal = true;
    if (!_showTranslated) return;
    setState(() => _showTranslated = false);
  }

  Future<void> _confirmSaveTranslation() async {
    if (_recipe == null || _translation == null) return;
    final l10n = AppLocalizations.of(context)!;
    final langLabel =
        translationLanguageForCode(_translation!.targetLang)?.nativeName ??
            _translation!.targetLang.toUpperCase();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.saveTranslationConfirmTitle),
        content: Text(l10n.saveTranslationConfirmMessage(langLabel)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _recipe == null || _translation == null) return;

    final saved = await RecipeTranslationService.instance.saveTranslationToDatabase(
      ref.read(databaseProvider),
      _recipe!,
      _translation!,
    );
    if (!mounted) return;
    setState(() {
      _translation = null;
      _showTranslated = false;
    });
    await _loadRecipe();
    if (mounted) {
      if (saved) {
        AppSnackbar.success(context, l10n.translationSaved);
      } else {
        AppSnackbar.info(context, l10n.translationFailed);
      }
    }
  }

  void _showTranslateLanguageSheet() {
    if (_recipe == null) return;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final appLang = normalizeLanguageCode(ref.read(settingsProvider).languageCode) ??
        normalizeLanguageCode(Localizations.localeOf(context).languageCode) ??
        'en';
    final activeLang = _showTranslated ? _translation?.targetLang : null;

    // Put the user's app language first, followed by the rest in order.
    final ordered = [
      ...kTranslationLanguages.where((l) => l.code == appLang),
      ...kTranslationLanguages.where((l) => l.code != appLang),
    ];

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetTitle(l10n.chooseLanguage),
              TranslateSheetOptions(
                hasNotes: (_recipe!.notes ?? '').trim().isNotEmpty,
                includeNotes: _translateNotes,
                onIncludeNotes: (value) => _translateNotes = value,
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (_showTranslated) ...[
                      ListTile(
                        leading: const Icon(Icons.undo_rounded),
                        title: Text(l10n.showOriginal),
                        onTap: () {
                          Navigator.pop(ctx);
                          _showOriginal();
                        },
                      ),
                      const Divider(height: 1),
                    ],
                    for (final lang in ordered)
                      ListTile(
                        leading: LanguageFlag(lang.code),
                        title: Text(lang.nativeName),
                        subtitle: lang.nativeName == lang.englishName
                            ? null
                            : Text(lang.englishName),
                        trailing: activeLang == lang.code
                            ? Icon(Icons.check_rounded, color: theme.accentText)
                            : null,
                        onTap: () {
                          Navigator.pop(ctx);
                          _translateTo(lang.code);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToEdit() async {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    await context.push('/recipe/${recipe.id}/edit');
    if (mounted) {
      _loadRecipe();
    }
  }

  void _openScaleSheet() {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => _ScaleSheet(
        initialScale: _scaleFactor,
        servings: recipe.servings,
        onScaleChanged: (scale) => setState(() {
          _scaleFactor = scale;
          _servingsTouched = true;
        }),
      ),
    );
  }

  void _showAddToMealPlanSheet() {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    showAddToMealPlanSheet(context, ref, recipe.id, recipe.title,
        courseId: recipe.courseId, recipeServings: recipe.servings);
  }

  void _showAddToShoppingSheet() {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    launchShoppingListGenerator(
      context,
      ref,
      recipeId: recipe.id,
      recipeName: recipe.title,
      scale: _scaleFactor,
    );
  }

  void _showShareSheet() {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    showRecipeShareSheet(context, ref, recipe);
  }

  Future<void> _toggleFavorite() async {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    await ref.read(recipeDaoProvider).toggleFavorite(recipe.id, !recipe.isFavorite);
    await _loadRecipe();
  }

  bool _canEditRecipe(Recipe recipe) =>
      !CollabService.instance.isCollabCookbook(recipe.cookbookId) ||
      CollabService.instance.canEditCookbook(recipe.cookbookId);

  Future<void> _showNutritionCalculation() async {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null || _ingredients.isEmpty || !_canEditRecipe(recipe)) return;

    // Filter out header rows - they are display-only dividers, not real ingredients
    final realIngredients = _ingredients
        .where((i) => i.notes != '__header__')
        .toList();
    if (realIngredients.isEmpty) return;

    final result = await NutritionCalculationSheet.show(
      context: context,
      ingredients: realIngredients,
      servings: recipe.servings ?? '1',
      existingNutrition: _nutrition,
      recipeId: recipe.id,
    );

    if (result != null && mounted) {
      if (!_canEditRecipe(recipe)) return;
      // Save nutrition directly to database
      final nutritionJson = jsonEncode(result.toJson());
      final id = recipe.id;
      final dao = ref.read(recipeDaoProvider);
      await dao.updateRecipeFields(id, RecipesCompanion(
        nutritionJson: drift.Value(nutritionJson),
      ));
      if (mounted && _recipe?.id == id) setState(() => _nutrition = result);
    }
  }

  /// Ingredient names (excluding section headers) used to anchor bare counts
  /// when scaling amounts embedded in the instruction steps.
  List<String> get _ingredientNamesForScaling => _displayIngredients
      .where((i) => i.notes != '__header__')
      .map((i) => i.name)
      .toList();

  Future<void> _printRecipe() async {
    if (!_actionsEnabled || _recipe == null) return;
    final options = await showRecipePrintOptionsSheet(
      context,
      recipeTitle: _displayRecipe.title,
    );
    if (options == null || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    await RecipePrintService.printRecipe(
      recipe: _displayRecipe,
      ingredients: _displayIngredients,
      steps: _displaySteps,
      scale: _scaleFactor,
      conversion: _unitConversion,
      units: LocalizedUnits.of(context),
      formatTime: (minutes) => formatDurationMinutes(l10n, minutes) ?? '',
      formatServes: l10n.printLabelServes,
      includeImage: options.includePhoto,
      pageFormat: options.paper.pageFormat,
      columnarLayout: settings.ingredientLayout == IngredientLayout.columnar,
      languageCode: l10n.localeName,
      labels: {
        'ingredients': l10n.printLabelIngredients,
        'instructions': l10n.printLabelInstructions,
        'notes': l10n.printLabelNotes,
        'prep': l10n.printLabelPrep,
        'cook': l10n.printLabelCook,
        'footer': l10n.printLabelFooter,
        'page': l10n.printLabelPage,
        'of': l10n.printLabelOf,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Rebuild the app bar's edit/menu gating when my collab permission changes
    // (e.g. a background sync upgrades me from view-only to editor).
    ref.watch(collabRevisionProvider);
    // Cooked, or the cooking log was edited.
    ref.listen(cookingLogRevisionProvider, (_, _) => _loadRecipe());
    // Personal notes saved or cleared.
    ref.listen(myNotesRevisionProvider, (_, _) => _loadRecipe());

    if (_isLoading || _recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Phone / tablet: cooking and servings stay within thumb reach.
    final desktopFullPage =
        Responsive.isDesktopLayout(context) && !widget.isDetailPane;
    final touchBar = !Responsive.isDesktopLayout(context) && !widget.isDetailPane;

    if (desktopFullPage) {
      final appLang = _effectiveAppLanguage(context);
      _maybeAutoTranslate(appLang);
      final languageMismatch =
          _detectedLanguage != null && _detectedLanguage != appLang;
      final readOnlyShared =
          CollabService.instance.isCollabCookbook(_recipe!.cookbookId) &&
              !CollabService.instance.canEditCookbook(_recipe!.cookbookId);
      final loadedId = _recipe!.id;
      final pair = ref.watch(recipePairsProvider).valueOrNull?[loadedId];
      final appBar = _RecipeAppBar(
        recipe: _displayRecipe,
        ref: ref,
        pair: pair,
        actionsEnabled: _actionsEnabled,
        onEdit: _navigateToEdit,
        onReload: _loadRecipe,
        onPrint: _printRecipe,
        onShare: _showShareSheet,
        onTranslate: _showTranslateLanguageSheet,
        onCook: _cook,
        isDetailPane: false,
        plain: true,
      );
      return Scaffold(
        backgroundColor: context.appColors.desktopPage,
        body: _DesktopRecipeView(
          recipe: _recipe!,
          displayRecipe: _displayRecipe,
          ingredients: _ingredients,
          displayIngredients: _displayIngredients,
          originalIngredientNames: _originalIngredientNames,
          displaySteps: _displaySteps,
          nutrition: _nutrition,
          ingredientLinksMap: _ingredientLinksMap,
          scaleFactor: _scaleFactor,
          unitConversion: _unitConversion,
          ingredientNamesForScaling: _ingredientNamesForScaling,
          actionsEnabled: _actionsEnabled,
          pair: pair,
          swappingToRole: _swappingToRole,
          appLanguageCode: appLang,
          languageMismatch: languageMismatch,
          isTranslating: _isTranslating,
          activeTranslation: _showTranslated ? _translation : null,
          readOnlyShared: readOnlyShared,
          defaultUnitSummary: _defaultUnitSummary(ref.watch(settingsProvider)),
          moreMenu: appBar.buildMoreMenuButton(context),
          onEdit: _navigateToEdit,
          onPrint: _printRecipe,
          onShare: _showShareSheet,
          onCook: _cook,
          onCooked: () => addCookEntry(context, ref, loadedId),
          onAddToMealPlan: _showAddToMealPlanSheet,
          onAddToShopping: _showAddToShoppingSheet,
          onToggleFavorite: _toggleFavorite,
          onTimeTap: _cookFromStep,
          onScaleChanged: (s) => setState(() {
            _scaleFactor = s;
            _servingsTouched = true;
          }),
          onOpenScaleSheet: _openScaleSheet,
          onConversionChanged: (mode) => setState(() => _unitConversion = mode),
          onOpenUnitSettings: _openUnitSettings,
          onSwitchVersion: _switchToVersion,
          onTranslateToAppLanguage: () => _translateTo(appLang),
          onChooseLanguage: _showTranslateLanguageSheet,
          onShowOriginal: _showOriginal,
          onSaveTranslation: _confirmSaveTranslation,
          onRestoredOriginal: () {
            _userChoseOriginal = true;
            _loadRecipe();
          },
          onReload: _loadRecipe,
          onEmptyNutritionTap: readOnlyShared ? null : _showNutritionCalculation,
        ),
      );
    }

    return Scaffold(
      bottomNavigationBar: touchBar
          ? _CookBar(
              onCook: _actionsEnabled ? _cook : null,
            )
          : null,
      // Decide by the ACTUAL width this screen is given, not the whole window:
      // RecipeScreen also renders inside the master-detail right pane (much
      // narrower than the window), so gating on window width would cram two
      // columns into a sub-phone pane. LayoutBuilder reads the real slot; two
      // columns only once there's genuinely room (>=1000). Below that (phone,
      // tablet, narrow detail pane) the tabs are used, unchanged.
      body: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >=
                (Responsive.isDesktopLayout(context) ? 640 : 1000)
            ? _buildTwoColumnLayout(theme, l10n, constraints.maxWidth)
            : _buildTabbedLayout(theme, l10n),
      ),
    );
  }

  /// Title + rating + tags + description + meta + actions + allergy — shared by
  /// the tabbed (mobile/medium) header and the expanded two-column header.
  Widget _recipeInfoBlock(ThemeData theme, AppLocalizations l10n, {double titleSize = 28}) {
    final desktop = Responsive.isDesktopLayout(context);
    final c = context.appColors;
    final display = _displayRecipe;
    final appLang = _effectiveAppLanguage(context);
    _maybeAutoTranslate(appLang);
    final languageMismatch =
        _detectedLanguage != null && _detectedLanguage != appLang;
    final readOnlyShared =
        CollabService.instance.isCollabCookbook(_recipe!.cookbookId) &&
            !CollabService.instance.canEditCookbook(_recipe!.cookbookId);
    final extras = RecipeExtras.parse(_recipe!.extrasJson);
    final pair = ref.watch(recipePairsProvider).valueOrNull?[_recipe!.id];
    final video = videoLinkOf(extras.videoUrl);
    final hasSource = _recipe!.sourceUrl?.trim().isNotEmpty ?? false;
    final loadedId = _recipe!.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pair != null) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: VersionSwitch(
              role: _swappingToRole ?? pair.role,
              enabled: _actionsEnabled,
              onChanged: (nextRole) {
                if (nextRole == pair.role) return;
                _switchToVersion(pair.partnerId, nextRole);
              },
            ),
          ),
          const SizedBox(height: Space.md),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Tooltip(
                message: display.title,
                child: Text(
                  normalizeTitle(display.title).title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: titleSize,
                    height: 1.15,
                    letterSpacing: -0.4,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                  maxLines: desktop ? 3 : 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            _FavoriteButton(
              isFavorite: _recipe!.isFavorite,
              onToggle: _actionsEnabled ? _toggleFavorite : null,
            ),
            if (desktop)
              IconButton(
                icon: const Icon(Icons.ios_share_rounded),
                tooltip: l10n.actionShare,
                color: theme.colorScheme.onSurfaceVariant,
                onPressed: _actionsEnabled ? _showShareSheet : null,
              ),
          ],
        ),
        _RecipeMetaLine(recipe: _recipe!),
        RecipeTagsDisplay(recipeId: loadedId, padding: const EdgeInsets.only(top: Space.md)),
        if (display.description != null && display.description!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            display.description!,
            style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15.5, height: 1.5, color: c.textSecondary),
          ),
        ],
        // Where it came from and its video share a line, and wrap when a
        // cookbook's name is long.
        if (hasSource || video != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Wrap(
              spacing: Space.xl,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasSource) RecipeSourceLine(source: _recipe!.sourceUrl!),
                if (video != null) RecipeVideoLine(url: video),
              ],
            ),
          ),
        CookedLine(recipeId: loadedId, entries: extras.cookLog),
        const SizedBox(height: 16),
        _RecipeActions(
          // A phone has it in the bar at the foot of the page.
          onCook: (desktop || widget.isDetailPane)
              ? (_actionsEnabled ? _cook : null)
              : null,
          showCookPill: desktop || widget.isDetailPane,
          onCooked: _actionsEnabled ? () => addCookEntry(context, ref, loadedId) : null,
          onAddToMealPlan: _actionsEnabled ? _showAddToMealPlanSheet : null,
          onAddToShopping: _actionsEnabled ? _showAddToShoppingSheet : null,
          onShare: desktop ? null : (_actionsEnabled ? _showShareSheet : null),
          showShare: !desktop,
        ),
        // Only when there is something to say: the recipe is in another
        // language, or it is showing a translation. Otherwise it is in the menu.
        if (languageMismatch || _isTranslating || (_showTranslated && _translation != null)) ...[
        const SizedBox(height: 12),
        _TranslateBanner(
          appLanguageCode: appLang,
          languageMismatch: languageMismatch,
          isTranslating: _isTranslating,
          activeTranslation: _showTranslated ? _translation : null,
          canSave: !readOnlyShared,
          onTranslateToAppLanguage: () => _translateTo(appLang),
          onChooseLanguage: _showTranslateLanguageSheet,
          onShowOriginal: _showOriginal,
          onSaveTranslation: _confirmSaveTranslation,
        ),
        if (!_isTranslating && !_showTranslated) const TranslateNotice(),
        ],
        SavedTranslationBar(
          recipe: _recipe!,
          canEdit: !readOnlyShared,
          onRestored: () {
            _userChoseOriginal = true;
            _loadRecipe();
          },
        ),
        const SizedBox(height: 12),
        AllergyBanner(
          key: ValueKey('allergy-$loadedId'),
          recipeId: loadedId,
          lines: [for (final i in _ingredients) (name: i.name, notes: i.notes)],
        ),
      ],
    );
  }

  /// Servings and units, right above the amounts they change.
  Widget _amountsBar() => _AmountsBar(
        servings: _recipe!.servings,
        scale: _scaleFactor,
        onScaleChanged: (s) => setState(() {
          _scaleFactor = s;
          _servingsTouched = true;
        }),
        onOpenScaleSheet: _openScaleSheet,
        unitConversion: _unitConversion,
        onConversionChanged: (mode) => setState(() => _unitConversion = mode),
        defaultUnitSummary: _defaultUnitSummary(ref.watch(settingsProvider)),
        onOpenUnitSettings: _openUnitSettings,
      );

  /// Cook it the way it is shown: scaled, in these units and this language.
  void _cook({String? startAtStepId, int? startTimerSeconds}) {
    final recipe = _recipe;
    if (!_actionsEnabled || recipe == null) return;
    launchCookingMode(
      context,
      recipe.id,
      scaleFactor: _scaleFactor,
      conversion: _unitConversion,
      translatedRecipe: _showTranslated ? _translation : null,
      startAtStepId: startAtStepId,
      startTimerSeconds: startTimerSeconds,
    );
  }

  /// A time named in a step was tapped: cook from that step, timer running.
  void _cookFromStep(Step step, int seconds) =>
      _cook(startAtStepId: step.id, startTimerSeconds: seconds);

  /// The wide layout: photo, amounts and ingredients on the left, the title
  /// and the steps on the right, under a plain toolbar with every action. Both
  /// panels run in `sliverless` mode and share the page scroll; the content is
  /// width-capped so it never sprawls on a very wide monitor.
  Widget _buildTwoColumnLayout(ThemeData theme, AppLocalizations l10n, double width) {
    final side = width < 900 ? Space.xl : Space.xxxl;
    final gap = width < 900 ? Space.xxl : 40.0;
    final left = (width * 0.36).clamp(240.0, 380.0);
    final hasPhoto = _RecipePhoto.of(_displayRecipe);
    final nutritionFooter = Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: l10n.nutritionTitle),
          const SizedBox(height: 12),
          NutritionWidget(
            nutrition: _nutrition,
            scaleFactor: _scaleFactor,
            servings: _recipe!.servings,
            chartStyle: ref.watch(settingsProvider).nutritionChartStyle,
            palette: ref.watch(settingsProvider).nutritionPalette,
            enabledNutrients: ref.watch(settingsProvider).enabledNutrients,
            onEmptyTap: (_canEditRecipe(_recipe!) && _actionsEnabled)
                ? _showNutritionCalculation
                : null,
          ),
        ],
      ),
    );
    final loadedId = _recipe!.id;
    final extras = RecipeExtras.parse(_recipe!.extrasJson);
    final pair = ref.watch(recipePairsProvider).valueOrNull?[loadedId];
    return CustomScrollView(
      slivers: [
        _RecipeAppBar(
          recipe: _displayRecipe,
          ref: ref,
          pair: pair,
          actionsEnabled: _actionsEnabled,
          onEdit: _navigateToEdit,
          onReload: _loadRecipe,
          onPrint: _printRecipe,
          onShare: _showShareSheet,
          onTranslate: _showTranslateLanguageSheet,
          onCook: _cook,
          isDetailPane: widget.isDetailPane,
          onClose: widget.onClose,
          plain: true,
        ),
        SliverToBoxAdapter(
          child: Responsive.constrainWidth(
            context,
            maxWidth: 1240,
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, Space.xs, side, 40),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: left,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasPhoto) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: SizedBox(
                              height: left * 0.77,
                              child: _RecipePhoto(recipe: _displayRecipe),
                            ),
                          ),
                          const SizedBox(height: Space.lg),
                        ],
                        _IngredientsTab(
                          ingredients: _displayIngredients,
                          originalIngredientNames: _originalIngredientNames,
                          recipeId: loadedId,
                          scaleFactor: _scaleFactor,
                          l10n: l10n,
                          onAddToShopping: _actionsEnabled ? _showAddToShoppingSheet : null,
                          unitConversion: _unitConversion,
                          ingredientLinksMap: _ingredientLinksMap,
                          header: _amountsBar(),
                          footer: nutritionFooter,
                          sliverless: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _recipeInfoBlock(theme, l10n, titleSize: width < 900 ? 28 : 38),
                        const SizedBox(height: Space.md),
                        ConstrainedBox(
                          // Lines stay a readable length.
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: _InstructionsTab(
                            steps: _displaySteps,
                            recipeId: loadedId,
                            notes: _displayRecipe.notes,
                            myNotes: extras.myNotes,
                            myNotesEnabled: _actionsEnabled,
                            onMyNotesSaved: _loadRecipe,
                            l10n: l10n,
                            scaleFactor: _scaleFactor,
                            ingredientNames: _ingredientNamesForScaling,
                            onTimeTap: _cookFromStep,
                            sliverless: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabbedLayout(ThemeData theme, AppLocalizations l10n) {
    final desktop = Responsive.isDesktopLayout(context);
    final c = context.appColors;
    final loadedId = _recipe!.id;
    final extras = RecipeExtras.parse(_recipe!.extrasJson);
    final pair = ref.watch(recipePairsProvider).valueOrNull?[loadedId];
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        _RecipeAppBar(
          recipe: _displayRecipe,
          ref: ref,
          pair: pair,
          actionsEnabled: _actionsEnabled,
          onEdit: _navigateToEdit,
          onReload: _loadRecipe,
          onPrint: _printRecipe,
          onShare: _showShareSheet,
          onTranslate: _showTranslateLanguageSheet,
          onCook: _cook,
          isDetailPane: widget.isDetailPane,
          onClose: widget.onClose,
        ),
        SliverToBoxAdapter(
          child: Responsive.constrainWidth(context, maxWidth: 900, child: Padding(
            padding: EdgeInsets.fromLTRB(20, desktop ? 16 : 2, 20, 8),
            child: _recipeInfoBlock(theme, l10n),
          )),
        ),
        // Absorbs the pinned TabBar's overlap so each tab's CustomScrollView
        // (via SliverOverlapInjector) keeps its OWN scroll position — this is
        // what stops the Ingredients and Instructions tabs from sharing a
        // scroll offset.
        SliverOverlapAbsorber(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          sliver: SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _tabController,
                indicatorWeight: 3,
                dividerColor: Colors.transparent,
                tabs: [
                  // Large text shrinks to the tab instead of fading out.
                  for (final title in [l10n.ingredientsTitle, l10n.instructionsTitle])
                    Tab(child: FittedBox(fit: BoxFit.scaleDown, child: Text(title, softWrap: false))),
                ],
              ),
              c.surface,
            ),
          ),
        ),
      ],
      body: TabBarView(
        controller: _tabController,
        children: [
          // Ingredients tab (starts here) — nutrition now lives at the bottom.
          _IngredientsTab(
            ingredients: _displayIngredients,
            originalIngredientNames: _originalIngredientNames,
            recipeId: loadedId,
            scaleFactor: _scaleFactor,
            l10n: l10n,
            onAddToShopping: _actionsEnabled ? _showAddToShoppingSheet : null,
            unitConversion: _unitConversion,
            ingredientLinksMap: _ingredientLinksMap,
            header: _amountsBar(),
            footer: Padding(
              padding: const EdgeInsets.only(top: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(title: l10n.nutritionTitle),
                  const SizedBox(height: 12),
                  NutritionWidget(
                    nutrition: _nutrition,
                    scaleFactor: _scaleFactor,
                    servings: _recipe!.servings,
                    chartStyle: ref.watch(settingsProvider).nutritionChartStyle,
                    palette: ref.watch(settingsProvider).nutritionPalette,
                    enabledNutrients: ref.watch(settingsProvider).enabledNutrients,
                    onEmptyTap: (_canEditRecipe(_recipe!) && _actionsEnabled)
                        ? _showNutritionCalculation
                        : null,
                  ),
                ],
              ),
            ),
          ),
          // Instructions tab
          _InstructionsTab(
            steps: _displaySteps,
            recipeId: loadedId,
            notes: _displayRecipe.notes,
            myNotes: extras.myNotes,
            myNotesEnabled: _actionsEnabled,
            onMyNotesSaved: _loadRecipe,
            l10n: l10n,
            scaleFactor: _scaleFactor,
            ingredientNames: _ingredientNamesForScaling,
            onTimeTap: _cookFromStep,
          ),
        ],
      ),
    );
  }
}

// ============ TIMES, ACTIONS, AMOUNTS ============

/// One quiet line under the title: prep, cook, rating.
class _RecipeMetaLine extends StatelessWidget {
  final Recipe recipe;
  const _RecipeMetaLine({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final prep = recipe.prepTimeMinutes ?? 0;
    final cook = recipe.cookTimeMinutes ?? 0;
    final rating = recipe.rating ?? 0;
    final times = [
      if (prep > 0) l10n.recipeTimePrep(formatDurationMinutes(l10n, prep)!),
      if (cook > 0) l10n.recipeTimeCook(formatDurationMinutes(l10n, cook)!),
    ].join(', ');
    if (times.isEmpty && rating <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: Space.md,
        runSpacing: Space.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (times.isNotEmpty)
            Text(times, style: TextStyle(fontSize: 15, color: c.textTertiary)),
          if (rating > 0) RecipeRating(rating: rating),
        ],
      ),
    );
  }
}

/// Plan it, buy for it, share it: a row of equal buttons on a phone, quiet
/// pills beside "Start cooking" where there is room.
class _RecipeActions extends StatelessWidget {
  final VoidCallback? onAddToMealPlan;
  final VoidCallback? onAddToShopping;

  /// Null when disabled or when [showShare] is false.
  final VoidCallback? onShare;
  final bool showShare;

  /// Null when disabled or when [showCookPill] is false.
  final VoidCallback? onCook;
  final bool showCookPill;
  final VoidCallback? onCooked;

  const _RecipeActions({
    required this.onCooked,
    required this.onAddToMealPlan,
    required this.onAddToShopping,
    required this.onShare,
    this.showShare = true,
    this.onCook,
    this.showCookPill = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    Widget pill(IconData icon, String label, VoidCallback? onTap) => FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: c.fill,
            foregroundColor: c.textPrimary,
            minimumSize: const Size(0, 44),
            visualDensity: VisualDensity.standard,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            shape: const StadiumBorder(),
          ),
          icon: Icon(icon, size: 18),
          label: Text(label),
        );
    final actions = <(IconData, String, VoidCallback?)>[
      (Icons.calendar_today_outlined, l10n.mealPlanButton, onAddToMealPlan),
      (Icons.shopping_basket_outlined, l10n.groceriesButton, onAddToShopping),
      (Icons.restaurant_rounded, l10n.communityICookedThis, onCooked),
      if (showShare) (Icons.ios_share_rounded, l10n.actionShare, onShare),
    ];

    // Large text needs the width of a pill; four across would break words.
    final tiles = !showCookPill && MediaQuery.textScalerOf(context).scale(12) <= 15;
    if (!tiles) {
      return Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          if (showCookPill) HeaderPill(label: l10n.startCooking, onPressed: onCook),
          for (final (icon, label, onTap) in actions) pill(icon, label, onTap),
        ],
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (icon, label, onTap)) in actions.indexed) ...[
              if (i > 0) const SizedBox(width: Space.sm),
              Expanded(child: _ActionTile(icon: icon, label: label, onTap: onTap)),
            ],
          ],
        ),
      ),
    );
  }
}

/// One of the four buttons under a recipe's title: its picture over its name.
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.45,
        duration: Motion.fast,
        child: Material(
          color: c.fill,
          borderRadius: Radii.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 10),
                child: Column(
                  children: [
                    Icon(icon, size: 21, color: c.textPrimary),
                    const SizedBox(height: 5),
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, height: 1.2, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The row above the ingredients: a servings stepper (tap the number for the
/// full scale sheet) and the unit switch, next to the amounts they change.
class _AmountsBar extends StatelessWidget {
  final String? servings;
  final double scale;
  final ValueChanged<double> onScaleChanged;
  final VoidCallback onOpenScaleSheet;
  final UnitConversion unitConversion;
  final ValueChanged<UnitConversion> onConversionChanged;
  final String defaultUnitSummary;
  final VoidCallback onOpenUnitSettings;

  const _AmountsBar({
    required this.servings,
    required this.scale,
    required this.onScaleChanged,
    required this.onOpenScaleSheet,
    required this.unitConversion,
    required this.onConversionChanged,
    required this.defaultUnitSummary,
    required this.onOpenUnitSettings,
  });

  double? get _base {
    final m = RegExp(r'(\d+\.?\d*)').firstMatch(servings ?? '');
    final v = m == null ? null : double.tryParse(m.group(1)!);
    return (v != null && v > 0) ? v : null;
  }

  String _trim(double v) {
    var s = v.toStringAsFixed(2);
    if (s.contains('.')) s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final base = _base;
    final hasServings = servings != null && servings!.trim().isNotEmpty;
    final label = hasServings ? scaleServingsLabel(servings!, scale) : '${_trim(scale)}×';
    final scaled = (scale - 1.0).abs() > 0.001;

    // One serving at a time when the recipe says how many it makes, half
    // steps of the whole recipe otherwise.
    void step(int dir) {
      HapticFeedback.selectionClick();
      if (base != null) {
        final next = (base * scale + dir).clamp(1.0, 999.0);
        onScaleChanged(double.parse((next / base).toStringAsFixed(4)));
      } else {
        onScaleChanged((scale + dir * 0.5).clamp(0.5, 8.0));
      }
    }

    final canDecrease = base != null ? base * scale > 1.0001 : scale > 0.5001;

    Widget round(IconData icon, String tooltip, VoidCallback? onTap) => IconButton.filled(
          onPressed: onTap,
          tooltip: tooltip,
          icon: Icon(icon, size: 20),
          style: IconButton.styleFrom(
            backgroundColor: c.fill,
            foregroundColor: c.textPrimary,
            disabledBackgroundColor: c.fill.withValues(alpha: 0.5),
            minimumSize: const Size(44, 44),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                round(Icons.remove_rounded, l10n.servingsFewer, canDecrease ? () => step(-1) : null),
                Flexible(
                  child: InkWell(
                    onTap: onOpenScaleSheet,
                    borderRadius: Radii.mdAll,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              color: scaled ? c.accentText : c.textPrimary,
                            ),
                          ),
                          Text(
                            l10n.recipeFieldServings,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, height: 1.2, color: c.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                round(Icons.add_rounded, l10n.servingsMore, () => step(1)),
              ],
            ),
            TextButton.icon(
              onPressed: () => _showConvertDialog(context),
              style: unitConversion == UnitConversion.none
                  ? null
                  : TextButton.styleFrom(backgroundColor: c.selectedFill),
              icon: const Icon(Icons.swap_horiz_rounded, size: 20),
              label: Text(l10n.convertUnitsButton),
            ),
          ],
        ),
      ),
    );
  }

  void _showConvertDialog(BuildContext context) => showConvertSheet(
        context,
        unitConversion: unitConversion,
        onConversionChanged: onConversionChanged,
        defaultUnitSummary: defaultUnitSummary,
        onOpenUnitSettings: onOpenUnitSettings,
      );

  static void showConvertSheet(
    BuildContext context, {
    required UnitConversion unitConversion,
    required ValueChanged<UnitConversion> onConversionChanged,
    required String defaultUnitSummary,
    required VoidCallback onOpenUnitSettings,
  }) {
    final theme = Theme.of(context);
    final units = LocalizedUnits.of(context);
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: SheetPresentation.surfaceRadius(ctx),
        ),
        child: Material(type: MaterialType.transparency, child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(units.convertUnitsTitle),
            ListTile(
              leading: Icon(Icons.straighten, color: unitConversion == UnitConversion.toImperial ? theme.accentText : null),
              title: Text(units.convertMetricToImperial),
              subtitle: Text(units.convertMetricToImperialDesc),
              trailing: unitConversion == UnitConversion.toImperial ? Icon(Icons.check_circle, color: theme.accentText) : null,
              onTap: () {
                Navigator.pop(ctx);
                onConversionChanged(unitConversion == UnitConversion.toImperial ? UnitConversion.none : UnitConversion.toImperial);
              },
            ),
            ListTile(
              leading: Icon(Icons.square_foot, color: unitConversion == UnitConversion.toMetric ? theme.accentText : null),
              title: Text(units.convertImperialToMetric),
              subtitle: Text(units.convertImperialToMetricDesc),
              trailing: unitConversion == UnitConversion.toMetric ? Icon(Icons.check_circle, color: theme.accentText) : null,
              onTap: () {
                Navigator.pop(ctx);
                onConversionChanged(unitConversion == UnitConversion.toMetric ? UnitConversion.none : UnitConversion.toMetric);
              },
            ),
            if (unitConversion != UnitConversion.none)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    onConversionChanged(UnitConversion.none);
                  },
                  child: Text(units.convertResetToOriginal),
                ),
              ),
            const Divider(height: 24),
            ListTile(
              leading: Icon(Icons.settings_outlined, color: theme.colorScheme.onSurfaceVariant),
              title: Text(AppLocalizations.of(context)!.unitsChangeDefault),
              subtitle: Text(defaultUnitSummary),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                onOpenUnitSettings();
              },
            ),
            const SizedBox(height: 12),
          ],
        )),
      ),
    );
  }
}


/// Bottom sheet for scaling a recipe. A slider on top gives fine control;
/// quick-multiplier chips beneath (0.5×, 1×, 1.5×, 2×, 3×, Custom) jump to a
/// preset. Applies live as the user drags, so the recipe rescales underneath.
class _ScaleSheet extends StatefulWidget {
  final double initialScale;
  final String? servings;
  final ValueChanged<double> onScaleChanged;

  const _ScaleSheet({
    required this.initialScale,
    required this.servings,
    required this.onScaleChanged,
  });

  @override
  State<_ScaleSheet> createState() => _ScaleSheetState();
}

class _ScaleSheetState extends State<_ScaleSheet> {
  static const double _min = 0.25;
  static const double _max = 8.0;
  static const _quick = [0.5, 1.0, 1.5, 2.0, 3.0];

  late double _scale;

  @override
  void initState() {
    super.initState();
    _scale = widget.initialScale > 0 ? widget.initialScale : 1.0;
  }

  double? _baseServings() {
    if (widget.servings == null) return null;
    final m = RegExp(r'(\d+\.?\d*)').firstMatch(widget.servings!);
    if (m == null) return null;
    final v = double.tryParse(m.group(1)!);
    return (v != null && v > 0) ? v : null;
  }

  /// Trim trailing zeros: 1.50 → "1.5", 2.00 → "2", 1.25 → "1.25".
  String _trim(double v) {
    var s = v.toStringAsFixed(2);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  String _fmtScale(double s) => '${_trim(s)}×';

  void _apply(double s) {
    final clamped = double.parse(s.clamp(_min, 100.0).toStringAsFixed(2));
    setState(() => _scale = clamped);
    widget.onScaleChanged(clamped);
  }

  Future<void> _promptCustom() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: _trim(_scale));
    double? parse(String v) {
      final s = double.tryParse(v.trim().replaceAll(',', '.'));
      return (s != null && s > 0 && s <= 100) ? s : null;
    }

    final result = await showDialog<double>(
      context: context,
      builder: (dctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.scaleCustom),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: l10n.scaleHint,
            suffixText: '×',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (v) => Navigator.pop(dctx, parse(v)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dctx), child: Text(l10n.actionCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, parse(controller.text)),
            child: Text(l10n.actionDone),
          ),
        ],
      ),
    );
    controller.dispose();
    if (mounted && result != null) _apply(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final base = _baseServings();
    final scaled = _scale != 1.0;
    final accent = context.appColors.accent;

    String readout;
    if (base != null) {
      readout = '${scaledServingsNumber(base * _scale)} ${l10n.servingsUnit}';
    } else {
      readout = scaled ? _fmtScale(_scale) : l10n.scaleOriginalLabel;
    }

    final isCustom = !_quick.any((q) => (_scale - q).abs() < 0.001);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: SheetPresentation.surfaceRadius(context),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Material(type: MaterialType.transparency, child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(top: 0, bottom: Space.sm),
          SheetTitle(
            l10n.scaleRecipe,
            subtitle: base != null
                ? '${_fmtScale(_scale)}, ${l10n.scaleOriginal(widget.servings!)}'
                : l10n.scaleAdjustQuantities,
            inset: false,
            trailing: Text(
              readout,
              style: theme.textTheme.titleLarge?.copyWith(color: scaled ? theme.accentText : theme.colorScheme.onSurface),
            ),
          ),
          const SizedBox(height: 8),
          // Slider (fine control). The max grows to fit an out-of-range custom
          // value so the thumb, label and state never disagree.
          Builder(builder: (context) {
            final sliderMax = _scale > _max ? _scale : _max;
            return SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: accent,
                thumbColor: accent,
                overlayColor: accent.withValues(alpha: 0.15),
                inactiveTrackColor: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Slider(
                value: _scale.clamp(_min, sliderMax),
                min: _min,
                max: sliderMax,
                divisions: ((sliderMax - _min) / 0.25).round().clamp(1, 400),
                label: _fmtScale(_scale),
                onChanged: _apply,
              ),
            );
          }),
          const SizedBox(height: 4),
          // Quick presets + custom
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in _quick)
                _ScaleChip(
                  label: q == 1.0 ? l10n.scaleOriginalLabel : _fmtScale(q),
                  isSelected: (_scale - q).abs() < 0.001,
                  onTap: () => _apply(q),
                ),
              _ScaleChip(
                label: l10n.scaleCustom,
                isSelected: isCustom,
                onTap: _promptCustom,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.actionDone),
            ),
          ),
        ],
      )),
    );
  }
}

class _ScaleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ScaleChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Clickable(
      onTap: onTap,
      selected: isSelected,
      focusRadius: BorderRadius.circular(20),
      builder: (context, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? context.appColors.accent : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? context.appColors.onAccent : theme.colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// ============ LARGE ADD TO SHOPPING BUTTON ============

class _LargeAddToShoppingButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _LargeAddToShoppingButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.shopping_basket_outlined, size: 20),
        label: Text(
          AppLocalizations.of(context)!.recipeAddToShoppingList,
          textAlign: TextAlign.center,
        ),
        style: FilledButton.styleFrom(
          backgroundColor: c.fill,
          foregroundColor: c.textPrimary,
          minimumSize: const Size(0, 50),
        ),
      ),
    );
  }
}

// ============ SESSION CHECK / COLLAPSE STATE ============

/// Session-only collapse state for section headers, keyed by recipeId → set of
/// collapsed header ids. Held in memory (a plain Riverpod provider, no
/// persistence) so it survives leaving and re-opening a recipe but is
/// forgotten when the app is closed.
class _CollapsedSectionsNotifier extends StateNotifier<Map<String, Set<String>>> {
  _CollapsedSectionsNotifier() : super(const {});

  void toggle(String recipeId, String headerId) {
    final next = {...state};
    final set = {...?next[recipeId]};
    if (!set.remove(headerId)) set.add(headerId);
    if (set.isEmpty) {
      next.remove(recipeId);
    } else {
      next[recipeId] = set;
    }
    state = next;
  }

  /// Collapse a section without toggling — used to auto-close a section once all
  /// of its ingredients have been checked off. No-op if already collapsed.
  void ensureCollapsed(String recipeId, String headerId) {
    final set = {...?state[recipeId]};
    if (!set.add(headerId)) return;
    state = {...state, recipeId: set};
  }
}

final _collapsedSectionsProvider =
    StateNotifierProvider<_CollapsedSectionsNotifier, Map<String, Set<String>>>(
        (ref) => _CollapsedSectionsNotifier());

/// Session-only "checked off" state for ingredient and step rows, keyed by
/// recipeId → set of item ids. Same lifetime as the collapse state: persists
/// while you leave and re-open the recipe, cleared when the app closes.
class _CheckedItemsNotifier extends StateNotifier<Map<String, Set<String>>> {
  _CheckedItemsNotifier() : super(const {});

  void toggle(String recipeId, String itemId) {
    final next = {...state};
    final set = {...?next[recipeId]};
    if (!set.remove(itemId)) set.add(itemId);
    if (set.isEmpty) {
      next.remove(recipeId);
    } else {
      next[recipeId] = set;
    }
    state = next;
  }
}

final _checkedItemsProvider =
    StateNotifierProvider<_CheckedItemsNotifier, Map<String, Set<String>>>(
        (ref) => _CheckedItemsNotifier());

/// Renders ingredients grouped into boxed sections by their `__header__`
/// dividers. Each titled section can be collapsed; each ingredient row can be
/// checked off (strike-through). Ingredients before the first header form a
/// leading untitled box.
class _CollapsibleIngredientList extends ConsumerWidget {
  final List<Ingredient> ingredients;
  final Map<String, String> originalIngredientNames;
  final String recipeId;
  final double scaleFactor;
  final UnitConversion unitConversion;
  final Map<String, List<RecipeLinkInfo>> ingredientLinksMap;
  final Set<String> highlightedIds;
  final double? fontSize;
  final void Function(String ingredientId, bool hovered)? onIngredientHover;
  final void Function(String ingredientId, bool focused)? onIngredientFocus;

  const _CollapsibleIngredientList({
    required this.ingredients,
    this.originalIngredientNames = const {},
    required this.recipeId,
    required this.scaleFactor,
    this.unitConversion = UnitConversion.none,
    this.ingredientLinksMap = const {},
    this.highlightedIds = const {},
    this.fontSize,
    this.onIngredientHover,
    this.onIngredientFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = <({Ingredient? header, List<Ingredient> items})>[];
    var current = <Ingredient>[];
    Ingredient? currentHeader;
    void flush() {
      if (currentHeader != null || current.isNotEmpty) {
        sections.add((header: currentHeader, items: current));
      }
    }

    for (final ing in ingredients) {
      if (ing.notes == '__header__') {
        flush();
        currentHeader = ing;
        current = [];
      } else {
        current.add(ing);
      }
    }
    flush();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in sections)
          _IngredientSectionBox(
            header: s.header,
            items: s.items,
            originalIngredientNames: originalIngredientNames,
            recipeId: recipeId,
            scaleFactor: scaleFactor,
            unitConversion: unitConversion,
            ingredientLinksMap: ingredientLinksMap,
            highlightedIds: highlightedIds,
            fontSize: fontSize,
            onIngredientHover: onIngredientHover,
            onIngredientFocus: onIngredientFocus,
          ),
      ],
    );
  }
}

/// One boxed ingredient section - a titled, collapsible card (or an untitled
/// card for ingredients that precede the first header).
class _IngredientSectionBox extends ConsumerWidget {
  final Ingredient? header;
  final List<Ingredient> items;
  final Map<String, String> originalIngredientNames;
  final String recipeId;
  final double scaleFactor;
  final UnitConversion unitConversion;
  final Map<String, List<RecipeLinkInfo>> ingredientLinksMap;
  final Set<String> highlightedIds;
  final double? fontSize;
  final void Function(String ingredientId, bool hovered)? onIngredientHover;
  final void Function(String ingredientId, bool focused)? onIngredientFocus;

  const _IngredientSectionBox({
    required this.header,
    required this.items,
    this.originalIngredientNames = const {},
    required this.recipeId,
    required this.scaleFactor,
    required this.unitConversion,
    required this.ingredientLinksMap,
    this.highlightedIds = const {},
    this.fontSize,
    this.onIngredientHover,
    this.onIngredientFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collapsedSet =
        ref.watch(_collapsedSectionsProvider)[recipeId] ?? const <String>{};
    final collapsed = header != null && collapsedSet.contains(header!.id);

    // Section is "done" when every ingredient under it is checked off.
    final checkedSet =
        ref.watch(_checkedItemsProvider)[recipeId] ?? const <String>{};
    final itemIds = [for (final i in items) i.id];
    final allChecked =
        header != null && itemIds.isNotEmpty && itemIds.every(checkedSet.contains);
    return _TouchSection(
      title: header?.name,
      done: allChecked,
      collapsed: collapsed,
      count: items.length,
      onToggle: header == null
          ? null
          : () => ref.read(_collapsedSectionsProvider.notifier).toggle(recipeId, header!.id),
      children: [
        for (final ing in items)
          _CheckableIngredientRow(
            ingredient: ing,
            emojiSourceName: originalIngredientNames[ing.id],
            recipeId: recipeId,
            scaleFactor: scaleFactor,
            unitConversion: unitConversion,
            sectionItemIds: itemIds,
            headerId: header?.id,
            linkedRecipes: (ingredientLinksMap[ing.id] ?? []).map((info) => info.recipe).toList(),
            highlighted: highlightedIds.contains(ing.id),
            fontSize: fontSize,
            onHoverChanged: onIngredientHover == null ? null : (h) => onIngredientHover!(ing.id, h),
            onFocusChanged: onIngredientFocus == null ? null : (f) => onIngredientFocus!(ing.id, f),
          ),
      ],
    );
  }
}

// ============ NUTRITION CARD WITH BUG FIX ============

class _IngredientsTab extends ConsumerWidget {
  final List<Ingredient> ingredients;
  final Map<String, String> originalIngredientNames;
  final String recipeId;
  final double scaleFactor;
  final AppLocalizations l10n;
  final VoidCallback? onAddToShopping;
  final UnitConversion unitConversion;
  final Map<String, List<RecipeLinkInfo>> ingredientLinksMap;
  /// Above the list: servings and units.
  final Widget? header;
  final Widget? footer;
  // When true, returns just the content column (no CustomScrollView / overlap
  // injector / 900-cap) so it can live inside the expanded two-column layout's
  // shared page scroll.
  final bool sliverless;

  const _IngredientsTab({
    required this.ingredients,
    this.originalIngredientNames = const {},
    required this.recipeId,
    required this.scaleFactor,
    required this.l10n,
    required this.onAddToShopping,
    this.unitConversion = UnitConversion.none,
    this.ingredientLinksMap = const {},
    this.header,
    this.footer,
    this.sliverless = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (ingredients.isEmpty) {
      final empty = Text(l10n.ingredientsEmpty, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.outline));
      return sliverless
          ? Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: empty)
          : Center(child: empty);
    }
    // NOTE: SingleChildScrollView + Column (not a lazy ListView) on purpose.
    // SelectionArea over a lazy ListView crashes with "Null check operator
    // used on a null value" on select-all, because the framework asks
    // off-screen, not-yet-laid-out children for selection geometry. An
    // eager Column lays them all out, so select-all/copy works.
    final content = SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) SelectionContainer.disabled(child: header!),
          _CollapsibleIngredientList(ingredients: ingredients, originalIngredientNames: originalIngredientNames, recipeId: recipeId, scaleFactor: scaleFactor, unitConversion: unitConversion, ingredientLinksMap: ingredientLinksMap),
          const SizedBox(height: 16),
          _LargeAddToShoppingButton(onTap: onAddToShopping),
          if (footer != null) footer!,
          const SizedBox(height: 32),
        ],
      ),
    );
    if (sliverless) return content;
    return CustomScrollView(
      key: const PageStorageKey('ingredients_tab'),
      slivers: [
        SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Responsive.constrainWidth(
              context,
              maxWidth: 900,
              child: content,
            ),
          ),
        ),
      ],
    );
  }
}

class _InstructionsTab extends StatelessWidget {
  final List<Step> steps;
  final String recipeId;
  final String? notes;
  final String? myNotes;
  final bool myNotesEnabled;
  final VoidCallback? onMyNotesSaved;
  final AppLocalizations l10n;
  final double scaleFactor;
  final List<String> ingredientNames;
  final void Function(Step step, int seconds)? onTimeTap;
  // See _IngredientsTab.sliverless — returns just the content column for the
  // expanded two-column layout's shared page scroll.
  final bool sliverless;
  const _InstructionsTab({
    required this.steps,
    required this.recipeId,
    this.notes,
    this.myNotes,
    this.myNotesEnabled = true,
    this.onMyNotesSaved,
    required this.l10n,
    this.scaleFactor = 1.0,
    this.ingredientNames = const [],
    this.onTimeTap,
    this.sliverless = false,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasNotes = notes != null && notes!.isNotEmpty;

    // Group steps into sections at `__header__` markers (mirrors ingredients).
    // Steps before the first header — or a recipe with no headers — render as a
    // flat numbered list; titled sections become collapsible boxes.
    final sections = <({Step? header, List<Step> items})>[];
    var cur = <Step>[];
    Step? curHeader;
    void flush() {
      if (curHeader != null || cur.isNotEmpty) {
        sections.add((header: curHeader, items: cur));
      }
    }

    for (final s in steps) {
      if (s.notes == '__header__') {
        flush();
        curHeader = s;
        cur = [];
      } else {
        cur.add(s);
      }
    }
    flush();

    final children = <Widget>[];
    for (final sec in sections) {
      if (sec.header != null) {
        children.add(_InstructionSectionBox(
          header: sec.header!,
          steps: sec.items,
          recipeId: recipeId,
          scaleFactor: scaleFactor,
          ingredientNames: ingredientNames,
          onTimeTap: onTimeTap,
        ));
      } else {
        for (var i = 0; i < sec.items.length; i++) {
          children.add(_InstructionStep(
            stepNumber: i + 1,
            step: sec.items[i],
            recipeId: recipeId,
            scaleFactor: scaleFactor,
            ingredientNames: ingredientNames,
            onTimeTap: onTimeTap,
          ));
        }
      }
    }

    // Eager Column (not lazy ListView) so SelectionArea select-all doesn't
    // crash on off-screen children — see note in _IngredientsTab.
    final content = SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (steps.isEmpty && !hasNotes)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                l10n.instructionsEmpty,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.outline),
              ),
            )
          else
            ...children,
          if (hasNotes) ...[
            if (steps.isNotEmpty) const SizedBox(height: 24),
            _SectionHeader(title: l10n.recipeFieldNotes),
            const SizedBox(height: 12),
            Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: context.appColors.card, borderRadius: Radii.cardAll), child: Text(notes!, style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.5))),
          ],
          if (steps.isNotEmpty || hasNotes) const SizedBox(height: 20),
          MyNotesCard(
            recipeId: recipeId,
            initialNotes: myNotes,
            enabled: myNotesEnabled,
            onSaved: onMyNotesSaved,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
    if (sliverless) return content;
    return CustomScrollView(
      key: const PageStorageKey('instructions_tab'),
      slivers: [
        SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Responsive.constrainWidth(
              context,
              maxWidth: 900,
              child: content,
            ),
          ),
        ),
      ],
    );
  }
}

/// One boxed instruction section — a titled, collapsible card whose steps are
/// numbered from 1 (natural for multi-component / sub-recipe methods).
class _InstructionSectionBox extends ConsumerWidget {
  final Step header;
  final List<Step> steps;
  final String recipeId;
  final double scaleFactor;
  final List<String> ingredientNames;
  final void Function(Step step, int seconds)? onTimeTap;
  final Set<String> highlightedStepIds;
  final double? bodyFontSize;
  final void Function(String stepId, bool hovered)? onStepHover;
  final void Function(String stepId, bool focused)? onStepFocus;

  const _InstructionSectionBox({
    this.onTimeTap,
    required this.header,
    required this.steps,
    required this.recipeId,
    required this.scaleFactor,
    required this.ingredientNames,
    this.highlightedStepIds = const {},
    this.bodyFontSize,
    this.onStepHover,
    this.onStepFocus,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collapsedSet =
        ref.watch(_collapsedSectionsProvider)[recipeId] ?? const <String>{};
    final collapsed = collapsedSet.contains(header.id);

    return _TouchSection(
      title: header.instruction,
      collapsed: collapsed,
      count: steps.length,
      onToggle: () => ref.read(_collapsedSectionsProvider.notifier).toggle(recipeId, header.id),
      dividers: false,
      children: [
        for (var i = 0; i < steps.length; i++)
          _InstructionStep(
            stepNumber: i + 1,
            step: steps[i],
            recipeId: recipeId,
            scaleFactor: scaleFactor,
            ingredientNames: ingredientNames,
            onTimeTap: onTimeTap,
            highlighted: highlightedStepIds.contains(steps[i].id),
            bodyFontSize: bodyFontSize,
            onHoverChanged: onStepHover == null ? null : (h) => onStepHover!(steps[i].id, h),
            onFocusChanged: onStepFocus == null ? null : (f) => onStepFocus!(steps[i].id, f),
          ),
      ],
    );
  }
}

// ============ APP BAR WITH RPG RARITY GLOW BORDER ============

class _RecipeAppBar extends StatelessWidget {
  final Recipe recipe;
  final WidgetRef ref;
  final ResolvedRecipePair? pair;
  final bool actionsEnabled;
  final VoidCallback onEdit;
  final VoidCallback onReload;
  final VoidCallback? onPrint;
  final VoidCallback? onShare;
  final VoidCallback? onTranslate;
  final VoidCallback onCook;
  final bool isDetailPane;
  final VoidCallback? onClose;

  /// A paper toolbar without the photo, for the wide layout that shows the
  /// photo beside the steps.
  final bool plain;

  const _RecipeAppBar({
    required this.recipe,
    required this.ref,
    this.pair,
    this.actionsEnabled = true,
    required this.onEdit,
    required this.onReload,
    this.onPrint,
    this.onShare,
    this.onTranslate,
    required this.onCook,
    this.isDetailPane = false,
    this.onClose,
    this.plain = false,
  });

  /// Close the recipe. A list's detail pane closes itself; a full page pops,
  /// or goes home when it is the only page in the shell (opened with `go`).
  void _leave(BuildContext context) {
    if (isDetailPane) {
      onClose?.call();
    } else {
      popOrGo(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A recipe in a shared cookbook where I only have view access: hide the
    // edit + mutating menu actions (the server would reject the edit anyway).
    final readOnlyShared = CollabService.instance.isCollabCookbook(recipe.cookbookId) &&
        !CollabService.instance.canEditCookbook(recipe.cookbookId);

    if (plain) return _buildPlain(context, l10n, readOnlyShared: readOnlyShared);

    // Phone / tablet: a photo that folds into a paper toolbar (see
    // [_buildTouch]). The desktop reading view keeps its compact header.
    if (!Responsive.isDesktopLayout(context) && !isDetailPane) {
      return _buildTouch(context, l10n, readOnlyShared: readOnlyShared);
    }

    // Smaller hero image on desktop to avoid taking up half the screen
    final expandedHeight = Responsive.isDesktopLayout(context) ? 220.0 : 300.0;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      leading: isDetailPane
          ? IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => _leave(context),
            )
          : Responsive.isDesktopLayout(context)
              ? IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => _leave(context),
                )
              : Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.3), shape: BoxShape.circle),
                  child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => _leave(context)),
                ),
      flexibleSpace: LayoutBuilder(builder: (context, constraints) {
        // Collapse progress: 0 = fully expanded, 1 = fully collapsed. Fade the
        // recipe title into the header only once it's mostly collapsed (the
        // in-body title has scrolled up under the bar), and back out on the way
        // up.
        final minH = kToolbarHeight + MediaQuery.of(context).padding.top;
        final t = ((expandedHeight - constraints.maxHeight) /
                (expandedHeight - minH))
            .clamp(0.0, 1.0);
        final titleOpacity = ((t - 0.5) / 0.4).clamp(0.0, 1.0);
        return FlexibleSpaceBar(
        centerTitle: false,
        titlePadding:
            const EdgeInsetsDirectional.only(start: 54, bottom: 16, end: 96),
        title: Opacity(
          opacity: titleOpacity,
          child: Text(
            normalizeTitle(recipe.title).title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
        ),
        background: _heroBackground(),
        );
      }),
      actions: [
        if (!readOnlyShared)
          Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.3), shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              onPressed: actionsEnabled ? onEdit : null,
              tooltip: l10n.actionEdit,
            ),
          ),
        Container(
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.3), shape: BoxShape.circle),
          child: PopupMenuButton<String>(
            enabled: actionsEnabled,
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => _menuItems(context, l10n, readOnlyShared),
          ),
        ),
      ],
    );
  }

  /// The photo under a soft scrim so the toolbar buttons stay legible on it.
  Widget _heroBackground({double overlap = 0}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _RecipePhoto(recipe: recipe, overlap: overlap),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.5),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.5),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The wide layout's toolbar. The recipe title joins it once the big one
  /// has scrolled away.
  Widget _buildPlain(BuildContext context, AppLocalizations l10n, {required bool readOnlyShared}) {
    final c = context.appColors;
    final labels = MaterialLocalizations.of(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverAppBar(
        pinned: true,
        automaticallyImplyLeading: false,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(isDetailPane ? Icons.close_rounded : Icons.arrow_back_rounded, color: c.textPrimary),
          tooltip: isDetailPane ? labels.closeButtonTooltip : labels.backButtonTooltip,
          onPressed: () => _leave(context),
        ),
        titleSpacing: Space.xs,
        title: AnimatedOpacity(
          duration: Motion.fast,
          opacity: constraints.scrollOffset > 72 ? 1 : 0,
          child: ExcludeSemantics(
            child: Text(
              normalizeTitle(recipe.title).title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
            ),
          ),
        ),
        actions: [
          if (!readOnlyShared)
            IconButton(
              icon: Icon(Icons.edit_outlined, color: c.textSecondary),
              tooltip: l10n.actionEdit,
              onPressed: actionsEnabled ? onEdit : null,
            ),
          PopupMenuButton<String>(
            enabled: actionsEnabled,
            tooltip: l10n.moreLabel,
            icon: Icon(Icons.more_horiz_rounded, color: c.textSecondary),
            onSelected: (value) => _handleMenuAction(context, value),
            itemBuilder: (context) => _menuItems(context, l10n, readOnlyShared),
          ),
          const SizedBox(width: Space.md),
        ],
      ),
    );
  }

  /// Overflow menu button reused by the desktop full-page layout so all menu
  /// actions (edit, pair, move, copy, delete, publish) stay in one place.
  Widget buildMoreMenuButton(BuildContext context, {Color? iconColor}) {
    final l10n = AppLocalizations.of(context)!;
    final readOnlyShared = CollabService.instance.isCollabCookbook(recipe.cookbookId) &&
        !CollabService.instance.canEditCookbook(recipe.cookbookId);
    return PopupMenuButton<String>(
      enabled: actionsEnabled,
      tooltip: l10n.moreLabel,
      icon: Icon(Icons.more_horiz_rounded, color: iconColor ?? context.appColors.textSecondary),
      onSelected: (value) => _handleMenuAction(context, value),
      itemBuilder: (context) => _menuItems(context, l10n, readOnlyShared),
    );
  }

  List<PopupMenuEntry<String>> _menuItems(BuildContext context, AppLocalizations l10n, bool readOnlyShared) => [
              PopupMenuItem(value: 'cook', child: Row(children: [const Icon(Icons.local_fire_department_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.cookingMode))])),
              if (!readOnlyShared)
                PopupMenuItem(value: 'enhance', child: Row(children: [const Icon(Icons.auto_awesome_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.recipeEnhanceWithAi))])),
              PopupMenuItem(value: 'translate', child: Row(children: [const Icon(Icons.translate_rounded), const SizedBox(width: 12), Flexible(child: Text(l10n.translateRecipe))])),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'share', child: Row(children: [const Icon(Icons.share_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.actionShare))])),
              PopupMenuItem(value: 'print', child: Row(children: [const Icon(Icons.print_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.printRecipe))])),
              PopupMenuItem(value: 'pin', child: Row(children: [Icon(recipe.isPinned ? Icons.push_pin : Icons.push_pin_outlined), const SizedBox(width: 12), Flexible(child: Text(recipe.isPinned ? l10n.recipeUnpin : l10n.recipePin))])),
              if (!readOnlyShared)
                PopupMenuItem(value: 'duplicate', child: Row(children: [const Icon(Icons.copy), const SizedBox(width: 12), Flexible(child: Text(l10n.recipeDuplicate))])),
              if (!readOnlyShared && pair == null)
                PopupMenuItem(value: 'pair', child: Row(children: [const Icon(Icons.compare_arrows_rounded), const SizedBox(width: 12), Flexible(child: Text(l10n.versionAddAnother))])),
              if (!readOnlyShared && pair != null)
                PopupMenuItem(value: 'unpair', child: Row(children: [const Icon(Icons.link_off_rounded), const SizedBox(width: 12), Flexible(child: Text(l10n.versionUnpair))])),
              PopupMenuItem(value: 'copy_to', child: Row(children: [const Icon(Icons.book_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.copyToCookbook))])),
              if (!readOnlyShared)
                PopupMenuItem(value: 'move_to', child: Row(children: [const Icon(Icons.drive_file_move_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.moveToCookbook))])),
              PopupMenuItem(value: 'publish', child: Row(children: [const Icon(Icons.public_outlined), const SizedBox(width: 12), Flexible(child: Text(l10n.publishToCommunity))])),
              if (!readOnlyShared) const PopupMenuDivider(),
              if (!readOnlyShared)
                PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: context.appColors.destructive), const SizedBox(width: 12), Flexible(child: Text(l10n.actionDelete, style: TextStyle(color: context.appColors.destructive)))])),
      ];

  /// Touch hero: the photo fills the top of the page with round, frosted
  /// buttons; as it scrolls away it folds into a plain paper toolbar with the
  /// recipe title, and the buttons settle onto the page tone.
  Widget _buildTouch(
    BuildContext context,
    AppLocalizations l10n, {
    required bool readOnlyShared,
  }) {
    final c = context.appColors;
    final width = MediaQuery.sizeOf(context).width;
    final expandedHeight = (width * 0.66).clamp(220.0, 360.0);
    final topPad = MediaQuery.paddingOf(context).top;
    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: LayoutBuilder(builder: (context, constraints) {
        final minH = kToolbarHeight + topPad;
        final t = ((expandedHeight + topPad - constraints.maxHeight) / (expandedHeight + topPad - minH))
            .clamp(0.0, 1.0);
        // The paper overlay and title arrive over the last third of the fold.
        final fold = ((t - 0.6) / 0.4).clamp(0.0, 1.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            _heroBackground(overlap: 25),
            if (fold < 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: -1,
                height: 25,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                  ),
                ),
              ),
            IgnorePointer(child: ColoredBox(color: c.surface.withValues(alpha: fold))),
            if (fold > 0.98)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Divider(height: 1, thickness: 1, color: c.hairline),
              ),
            Positioned(
              top: topPad,
              left: Space.sm,
              right: Space.sm,
              height: kToolbarHeight,
              child: Row(
                children: [
                  _HeroButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    fold: fold,
                    onPressed: () => _leave(context),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Opacity(
                      opacity: fold,
                      child: Text(
                        normalizeTitle(recipe.title).title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                      ),
                    ),
                  ),
                  if (!readOnlyShared) ...[
                    _HeroButton(
                      icon: Icons.edit_outlined,
                      tooltip: l10n.actionEdit,
                      fold: fold,
                      onPressed: actionsEnabled ? onEdit : null,
                    ),
                    const SizedBox(width: Space.sm),
                  ],
                  PopupMenuButton<String>(
                    enabled: actionsEnabled,
                    tooltip: l10n.moreLabel,
                    onSelected: (value) => _handleMenuAction(context, value),
                    itemBuilder: (context) => _menuItems(context, l10n, readOnlyShared),
                    child: _HeroButton(icon: Icons.more_horiz_rounded, fold: fold),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  void _handleMenuAction(BuildContext context, String action) async {
    final l10n = AppLocalizations.of(context)!;
    switch (action) {
      case 'cook':
        onCook();
        break;
      case 'enhance':
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => RecipeEnhanceScreen(recipeId: recipe.id)),
        );
        if (changed == true) onReload();
        break;
      case 'translate':
        onTranslate?.call();
        break;
      case 'share':
        onShare?.call();
        break;
      case 'print':
        onPrint?.call();
        break;
      case 'pin':
        await ref.read(recipeDaoProvider).togglePin(recipe.id, !recipe.isPinned);
        onReload();
        if (context.mounted) AppSnackbar.info(context, recipe.isPinned ? l10n.recipeUnpin : l10n.recipePin);
        break;
      case 'duplicate':
        _duplicateRecipe(context);
        break;
      case 'pair':
        showPairVersionsSheet(context, ref, recipe: recipe, onPaired: onReload);
        break;
      case 'unpair':
        await ref.read(recipeDaoProvider).unpairRecipe(recipe.id);
        ref.invalidate(recipePairsProvider);
        onReload();
        if (context.mounted) {
          AppSnackbar.info(context, l10n.versionUnpaired);
        }
        break;
      case 'copy_to':
        _showCookbookPicker(context, move: false);
        break;
      case 'move_to':
        _showCookbookPicker(context, move: true);
        break;
      case 'publish':
        _showSingleRecipePublish(context);
        break;
      case 'delete':
        _confirmDelete(context);
        break;
    }
  }

  void _showSingleRecipePublish(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => CommunityPublishScreen(singleRecipeId: recipe.id),
      ),
    );
  }

  void _duplicateRecipe(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final recipeDao = ref.read(recipeDaoProvider);
    final newId = 'recipe_${DateTime.now().millisecondsSinceEpoch}';

    try {
      await recipeDao.duplicateRecipe(recipe.id, newId: newId);
      if (context.mounted) {
        AppSnackbar.info(context, l10n.recipeDuplicated);
        context.push('/recipe/$newId');
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.info(context, friendlyError(AppLocalizations.of(context)!, e));
      }
    }
  }

  void _showCookbookPicker(BuildContext context, {required bool move}) {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider);

    cookbooks.whenData((list) {
      // Filter out current cookbook
      final others = list.where((c) => c.id != recipe.cookbookId).toList();

      final newNameCtrl = TextEditingController();
      Responsive.showAdaptiveSheet(
        context,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheetState) => SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SheetTitle(move ? l10n.moveToCookbook : l10n.copyToCookbook),
                    const SizedBox(height: 12),
                    // ── Create new cookbook inline ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: newNameCtrl,
                              decoration: InputDecoration(
                                hintText: l10n.newCookbook,
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              textInputAction: TextInputAction.done,
                              onSubmitted: (val) async {
                                final name = val.trim();
                                if (name.isEmpty) return;
                                Navigator.pop(ctx);
                                await _createCookbookAndPerformAction(context, name, move: move);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            icon: const Icon(Icons.add),
                            tooltip: AppLocalizations.of(context)!.newCookbook,
                            onPressed: () async {
                              final name = newNameCtrl.text.trim();
                              if (name.isEmpty) return;
                              Navigator.pop(ctx);
                              await _createCookbookAndPerformAction(context, name, move: move);
                            },
                          ),
                        ],
                      ),
                    ),
                    if (others.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          children: others.map((cookbook) => ListTile(
                            leading: const Icon(Icons.book_outlined),
                            title: Text(cookbook.name),
                            onTap: () async {
                              Navigator.pop(ctx);
                              await _performCookbookAction(context, cookbook, move: move);
                            },
                          )).toList(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          );
        },
      ).whenComplete(newNameCtrl.dispose);
    });
  }

  Future<void> _performCookbookAction(BuildContext context, Cookbook targetCookbook, {required bool move}) async {
    final recipeDao = ref.read(recipeDaoProvider);

    // Ask the user whether to include sub-recipes (only shows the sheet if there are any)
    final selection = await showSubRecipeSelectionSheet(
      context: context,
      ref: ref,
      parentRecipeId: recipe.id,
      action: move ? SubRecipeAction.move : SubRecipeAction.copy,
    );
    if (selection == null || !selection.confirmed) return;

    final ids = selection.selectedIds;
    final count = ids.length;

    try {
      if (move) {
        for (final id in ids) {
          await recipeDao.updateRecipeFields(id, RecipesCompanion(
            cookbookId: drift.Value(targetCookbook.id),
          ));
        }
        onReload();
        if (context.mounted) {
          AppSnackbar.success(context, AppLocalizations.of(context)!.recipesMovedTo(count, targetCookbook.name));
        }
      } else {
        for (final id in ids) {
          await recipeDao.duplicateRecipe(id, targetCookbookId: targetCookbook.id);
        }
        if (context.mounted) {
          AppSnackbar.success(context, AppLocalizations.of(context)!.recipesCopiedTo(count, targetCookbook.name));
        }
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.error(context, friendlyError(AppLocalizations.of(context)!, e));
      }
    }
  }

  Future<void> _createCookbookAndPerformAction(BuildContext context, String name, {required bool move}) async {
    try {
      final cookbookDao = ref.read(cookbookDaoProvider);
      final newId = 'cb_${DateTime.now().millisecondsSinceEpoch}';
      await cookbookDao.insertCookbook(CookbooksCompanion.insert(
        id: newId,
        name: name,
      ));
      if (!context.mounted) return;
      // Refresh cookbooks provider so UI updates
      ref.invalidate(cookbooksProvider);
      final newCookbook = Cookbook(id: newId, name: name, createdAt: DateTime.now());
      if (context.mounted) {
        await _performCookbookAction(context, newCookbook, move: move);
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.error(context, friendlyError(AppLocalizations.of(context)!, e));
      }
    }
  }

  /// When a recipe in a shared cookbook I can edit is soft-deleted or restored,
  /// flag it for the collab push and kick a sync so the change reaches the owner
  /// and other members (otherwise the deletion is local-only and gets resurrected
  /// on the next pull).
  void _propagateShared(String recipeId, String cookbookId) {
    if (!CollabService.instance.canEditCookbook(cookbookId)) return;
    CollabService.instance.markRecipeDirty(recipeId);
    unawaited(SyncService.instance.sync());
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);

    // Check if the recipe has linked sub-recipes — if so, show the selection sheet
    // so the user can decide which to delete (with usage counts).
    final linked = await dao.getLinkedRecipes(recipe.id);
    if (!context.mounted) return;

    if (linked.isEmpty) {
      final deleteMessage = pair == null
          ? l10n.deleteRecipeConfirm
          : '${l10n.deleteRecipeConfirm}\n\n${l10n.versionDeleteOtherStays(versionRoleLabel(l10n, pair!.role), versionRoleLabel(l10n, pair!.role.opposite))}';
      // No sub-recipes — simple confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.deleteRecipeTitle),
          content: Text(deleteMessage),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: context.appColors.destructive),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      await dao.moveToTrash(recipe.id);
      _propagateShared(recipe.id, recipe.cookbookId);
      if (context.mounted) {
        // Leave before the snackbar: a plain pop threw "nothing to pop" on a
        // recipe opened with `go`, so the Undo snackbar never showed.
        _leave(context);
        // Soft-delete + 5s undo. moveToTrash sets `deletedAt` rather
        // than dropping the row, so restoreRecipe is a one-liner.
        AppSnackbar.successWithAction(
          context,
          l10n.recipeDeleted,
          actionLabel: l10n.actionUndo,
          onAction: () async {
            await dao.restoreRecipe(recipe.id);
            _propagateShared(recipe.id, recipe.cookbookId);
          },
        );
      }
      return;
    }

    // Has sub-recipes — show the selection sheet with usage counts
    final selection = await showSubRecipeSelectionSheet(
      context: context,
      ref: ref,
      parentRecipeId: recipe.id,
      action: SubRecipeAction.delete,
    );
    if (selection == null || !selection.confirmed) return;

    final deletedIds = selection.selectedIds.toList();
    for (final id in deletedIds) {
      await dao.moveToTrash(id);
      // Sub-recipes live in the same cookbook as their parent.
      _propagateShared(id, recipe.cookbookId);
    }
    if (context.mounted) {
      _leave(context);
      AppSnackbar.successWithAction(
        context,
        deletedIds.length == 1
            ? l10n.recipeDeleted
            : l10n.countRecipesMovedToTrash(deletedIds.length),
        actionLabel: l10n.actionUndo,
        onAction: () async {
          for (final id in deletedIds) {
            await dao.restoreRecipe(id);
            _propagateShared(id, recipe.cookbookId);
          }
        },
      );
    }
  }
}

// ============ HELPER WIDGETS ============

/// A titled, collapsible run of ingredients or steps on touch layouts: a
/// quiet header with a hairline under it instead of a boxed card, so the
/// recipe reads like a page. Untitled runs render just their rows.
class _TouchSection extends StatelessWidget {
  final String? title;
  final bool done;
  final bool collapsed;
  final int count;
  final VoidCallback? onToggle;
  final bool dividers;
  final List<Widget> children;

  const _TouchSection({
    required this.title,
    required this.collapsed,
    required this.count,
    required this.onToggle,
    required this.children,
    this.done = false,
    this.dividers = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final rows = <Widget>[
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0 && dividers) Divider(height: 1, thickness: 1, color: c.hairline),
        children[i],
      ],
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            InkWell(
              onTap: onToggle,
              borderRadius: Radii.mdAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.sm + 2),
                child: Row(
                  children: [
                    if (done) ...[
                      Icon(Icons.check_circle_rounded, size: 18, color: c.positive),
                      const SizedBox(width: Space.sm),
                    ],
                    Expanded(
                      child: Text(
                        title!,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: done ? c.textTertiary : c.textPrimary,
                              decoration: done ? TextDecoration.lineThrough : null,
                            ),
                      ),
                    ),
                    if (collapsed)
                      Padding(
                        padding: const EdgeInsets.only(right: Space.xs),
                        child: RowCount(count),
                      ),
                    AnimatedRotation(
                      turns: collapsed ? -0.25 : 0,
                      duration: Motion.fast,
                      child: Semantics(
                        expanded: !collapsed,
                        child: Icon(Icons.keyboard_arrow_down_rounded, color: c.textTertiary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (!collapsed) ...rows,
        ],
      ),
    );
  }
}

/// The sticky bar at the foot of a recipe on phones and tablets.
class _CookBar extends StatelessWidget {
  final VoidCallback? onCook;
  const _CookBar({required this.onCook});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.md),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: FilledButton(
                onPressed: onCook,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  maximumSize: Size.infinite,
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                child: Text(AppLocalizations.of(context)!.startCooking),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round toolbar button over the recipe photo: frosted dark over the image,
/// melting into a plain page-tone icon button as the hero folds ([fold] 0→1).
class _HeroButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final double fold;
  final VoidCallback? onPressed;
  const _HeroButton({required this.icon, required this.fold, this.tooltip, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    // Fixed black/white only while sitting on the photo (legible on any
    // image); the folded state uses the palette.
    final bg = Color.lerp(const Color(0xB31A0F06), c.surface.withValues(alpha: 0), fold)!;
    final fg = Color.lerp(Colors.white, c.textPrimary, fold)!;
    final button = Material(
      color: bg,
      shape: const CircleBorder(),
      child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 22, color: fg)),
    );
    if (onPressed == null) return button;
    return TapArea(
      child: Tooltip(
        message: tooltip ?? '',
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          child: InkWell(customBorder: const CircleBorder(), onTap: onPressed, child: button),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onToggle;
  const _FavoriteButton({required this.isFavorite, required this.onToggle});
  @override Widget build(BuildContext context) => IconButton(icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? context.appColors.favorite : null), tooltip: isFavorite ? AppLocalizations.of(context)!.recipeUnfavorite : AppLocalizations.of(context)!.recipeFavorite, onPressed: onToggle);
}

class RecipeRating extends StatelessWidget {
  final int rating;
  const RecipeRating({super.key, required this.rating});
  @override Widget build(BuildContext context) {
    return Semantics(label: AppLocalizations.of(context)!.ratingOutOfFive(rating), child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (index) => ExcludeSemantics(child: Icon(index < rating ? Icons.star_rounded : Icons.star_outline_rounded, color: context.appColors.accent, size: 18)))));
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold));
  }
}

class _CheckableIngredientRow extends ConsumerWidget {
  final Ingredient ingredient;
  final String? emojiSourceName;
  final String recipeId;
  final double scaleFactor;
  final UnitConversion unitConversion;
  final List<Recipe> linkedRecipes;
  /// Ids of every ingredient in this row's section + the section's header id,
  /// so checking the last one auto-collapses the header.
  final List<String> sectionItemIds;
  final String? headerId;
  final bool highlighted;
  final double? fontSize;
  final ValueChanged<bool>? onHoverChanged;
  final ValueChanged<bool>? onFocusChanged;
  const _CheckableIngredientRow({
    required this.ingredient,
    this.emojiSourceName,
    required this.recipeId,
    required this.scaleFactor,
    this.unitConversion = UnitConversion.none,
    this.linkedRecipes = const [],
    this.sectionItemIds = const [],
    this.headerId,
    this.highlighted = false,
    this.fontSize,
    this.onHoverChanged,
    this.onFocusChanged,
  });

  /// Toggle this ingredient's checked state; if that completes the section,
  /// auto-collapse its header.
  void _toggleChecked(WidgetRef ref) {
    ref.read(_checkedItemsProvider.notifier).toggle(recipeId, ingredient.id);
    final h = headerId;
    if (h == null) return;
    final checked = ref.read(_checkedItemsProvider)[recipeId] ?? const <String>{};
    final allChecked =
        sectionItemIds.isNotEmpty && sectionItemIds.every(checked.contains);
    if (allChecked) {
      ref.read(_collapsedSectionsProvider.notifier).ensureCollapsed(recipeId, h);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final userAllergies = settings.allergens;

    final checkedSet =
        ref.watch(_checkedItemsProvider)[recipeId] ?? const <String>{};
    final isChecked = checkedSet.contains(ingredient.id);

    final (:amount, :unit) = shownQuantity(
      ingredient.amount,
      ingredient.unit,
      scale: scaleFactor,
      conversion: unitConversion,
      units: LocalizedUnits.of(context),
    );
    final note = ingredientNote(ingredient);

    final localeLang = Localizations.localeOf(context).languageCode;
    final matchingAllergens = {
      ...AllergenDetector.allergensIn(
        ingredient.name,
        notes: ingredient.notes,
        among: userAllergies,
        language: localeLang,
      ),
      if (emojiSourceName != null && emojiSourceName != ingredient.name)
        ...AllergenDetector.allergensIn(
          emojiSourceName!,
          notes: ingredient.notes,
          among: userAllergies,
        ),
    }.toList();

    final touch = !Responsive.isDesktopLayout(context);
    final c = context.appColors;
    final baseStyle = theme.textTheme.bodyLarge?.copyWith(
      decoration: isChecked ? TextDecoration.lineThrough : null,
      color: isChecked ? theme.colorScheme.outline : (touch ? c.textPrimary : null),
      fontSize: fontSize ?? (touch ? 17 : null),
      height: touch ? 1.35 : 1.45,
    );

    // The name, and after it the note ("softened"), a little quieter.
    final nameSpans = [
      TextSpan(text: ingredient.name),
      if (note != null)
        TextSpan(text: ' ($note)', style: isChecked ? null : TextStyle(color: c.textSecondary)),
    ];
    void showSubstitutes() => showIngredientSubsSheet(context, ingredient.name);

    // The whole line ticks the ingredient off; held, it offers substitutes.
    final row = Material(
      type: MaterialType.transparency,
      child: TapArea(
        child: Semantics(
          checked: isChecked,
          child: InkWell(
            borderRadius: Radii.mdAll,
            onTap: () => _toggleChecked(ref),
            onLongPress: showSubstitutes,
            onFocusChange: onFocusChanged,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: touch ? 10 : 5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isChecked ? c.positive : Colors.transparent,
                    border: Border.all(
                      color: isChecked ? c.positive : c.outline,
                      width: 2,
                    ),
                  ),
                  child: isChecked
                      ? Icon(Icons.check,
                          size: 15, color: c.card)
                      : null,
                ),
              ),
            ExcludeSemantics(
              child: Opacity(
                opacity: isChecked ? 0.5 : 1,
                child: Text(IngredientImages.getEmoji(emojiSourceName ?? ingredient.name), style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 10),
            if (settings.ingredientLayout == IngredientLayout.columnar) ...[
              SizedBox(
                width: 72,
                child: Text.rich(
                  TextSpan(
                    style: baseStyle,
                    children: [
                      if (amount.isNotEmpty)
                        TextSpan(
                            text: amount,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (unit.isNotEmpty) TextSpan(text: ' $unit', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text.rich(TextSpan(style: baseStyle, children: nameSpans))),
            ] else
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: baseStyle,
                    children: [
                      if (amount.isNotEmpty)
                        TextSpan(
                            text: '$amount ',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (unit.isNotEmpty) TextSpan(text: '$unit ', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ...nameSpans,
                    ],
                  ),
                ),
              ),
            if (matchingAllergens.isNotEmpty)
              Tooltip(
                message:
                    '${l10n.allergenContains}: ${matchingAllergens.map((a) => a.getLocalizedName(l10n)).join(', ')}',
                child: Icon(Icons.warning_amber_rounded,
                    size: 18, color: theme.colorScheme.error),
              ),
              ]),
            ),
          ),
        ),
      ),
    );

    Widget interactiveRow = row;
    if (onHoverChanged != null || onFocusChanged != null || highlighted) {
      interactiveRow = MouseRegion(
        onEnter: onHoverChanged == null ? null : (_) => onHoverChanged!(true),
        onExit: onHoverChanged == null ? null : (_) => onHoverChanged!(false),
        child: AnimatedContainer(
          key: ValueKey('ingredient_row_${ingredient.id}'),
          duration: Motion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: highlighted ? c.selectedFill : Colors.transparent,
            borderRadius: Radii.mdAll,
          ),
          child: row,
        ),
      );
    }

    return Padding(
      padding: linkedRecipes.isEmpty ? EdgeInsets.zero : EdgeInsets.only(bottom: touch ? 9 : 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (touch)
            interactiveRow
          else
            _HoverAction(
              icon: Icons.swap_horiz_rounded,
              tooltip: l10n.ingredientSubstitutesFor(ingredient.name),
              onPressed: showSubstitutes,
              child: interactiveRow,
            ),
          ...linkedRecipes.map((linkedRecipe) {
            return Padding(
              padding: const EdgeInsets.only(left: 42, top: 4),
              child: Clickable(
                onTap: () => context.push('/recipe/${linkedRecipe.id}'),
                builder: (context, _) => Row(
                  children: [
                    Icon(Icons.subdirectory_arrow_right,
                        size: 14, color: theme.accentText),
                    const SizedBox(width: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: RecipeImage.thumbnail(
                          imagePath: linkedRecipe.imagePath,
                          recipeId: linkedRecipe.id,
                          recipeName: linkedRecipe.title,
                          course: linkedRecipe.courseId,
                          category: linkedRecipe.categoryId,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Tooltip(
                        message: linkedRecipe.title,
                        child: Text(
                          normalizeTitle(linkedRecipe.title).title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.accentText,
                            decoration: TextDecoration.underline,
                            decorationColor: theme.colorScheme.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.open_in_new,
                        size: 12, color: theme.accentText),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// A row with a small button at its end that shows while the mouse is over the
/// row or the button has the keyboard focus.
class _HoverAction extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;
  const _HoverAction({required this.icon, required this.tooltip, required this.onPressed, required this.child});

  @override
  State<_HoverAction> createState() => _HoverActionState();
}

class _HoverActionState extends State<_HoverAction> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Row(
          children: [
            Expanded(child: widget.child),
            Opacity(
              opacity: _hovered || _focused ? 1 : 0,
              alwaysIncludeSemantics: true,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onFocusChange: (focused) => setState(() => _focused = focused),
                child: IconButton(
                  icon: Icon(widget.icon, size: 18, color: context.appColors.textTertiary),
                  tooltip: widget.tooltip,
                  constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                  padding: EdgeInsets.zero,
                  onPressed: widget.onPressed,
                ),
              ),
            ),
          ],
        ),
      );
}

/// Step text whose times ("8 minutes") are underlined and start a timer.
class _StepText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final ValueChanged<int>? onTimeTap;
  const _StepText({required this.text, required this.style, this.onTimeTap});

  @override
  State<_StepText> createState() => _StepTextState();
}

class _StepTextState extends State<_StepText> {
  final List<TapGestureRecognizer> _taps = [];

  void _clear() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final text = widget.text;
    final onTap = widget.onTimeTap;
    final spans = <InlineSpan>[];
    var at = 0;
    if (onTap != null) {
      for (final d in stepDurationSpans(text)) {
        if (d.start > at) spans.add(TextSpan(text: text.substring(at, d.start)));
        final tap = TapGestureRecognizer()..onTap = () => onTap(d.seconds);
        _taps.add(tap);
        spans.add(TextSpan(
          text: text.substring(d.start, d.end),
          recognizer: tap,
          mouseCursor: SystemMouseCursors.click,
          semanticsLabel: l10n.cookingStartTimerFor(text.substring(d.start, d.end)),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: c.accent,
            decorationThickness: 2,
          ),
        ));
        at = d.end;
      }
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(children: spans), style: widget.style);
  }
}

class _InstructionStep extends ConsumerWidget {
  final int stepNumber;
  final Step step;
  final String recipeId;
  final double scaleFactor;
  final List<String> ingredientNames;
  final void Function(Step step, int seconds)? onTimeTap;
  final bool highlighted;
  final double? bodyFontSize;
  final ValueChanged<bool>? onHoverChanged;
  final ValueChanged<bool>? onFocusChanged;
  const _InstructionStep({
    this.onTimeTap,
    required this.stepNumber,
    required this.step,
    required this.recipeId,
    this.scaleFactor = 1.0,
    this.ingredientNames = const [],
    this.highlighted = false,
    this.bodyFontSize,
    this.onHoverChanged,
    this.onFocusChanged,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final checkedSet =
        ref.watch(_checkedItemsProvider)[recipeId] ?? const <String>{};
    final isChecked = checkedSet.contains(step.id);
    // Scale any ingredient amounts the AI inlined into the step text so they
    // stay consistent with the (scaled) ingredient list. Times/temps/sizes are
    // left untouched. No-op at 1x.
    final instruction = scaleFactor == 1.0
        ? step.instruction
        : scaleInstructionText(step.instruction, scaleFactor, ingredientNames);
    // Local file OR a cloud copy pulled from another device (server path).
    final stepImgIsServer = ImageService.isServerPath(step.imagePath);
    final hasImage = step.imagePath != null &&
        step.imagePath!.isNotEmpty &&
        (stepImgIsServer || FileExistsCache.exists(step.imagePath!));
    final touch = !Responsive.isDesktopLayout(context);
    final c = context.appColors;
    final resolvedBodySize = bodyFontSize ?? (touch ? 17.0 : 16.0);
    final resolvedNumberSize = bodyFontSize != null ? bodyFontSize! * 1.25 : (touch ? 22.0 : 20.0);
    final interactiveStep = onHoverChanged != null || onFocusChanged != null || highlighted;
    void toggle() => ref.read(_checkedItemsProvider.notifier).toggle(recipeId, step.id);

    Widget stepRow = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: toggle,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          container: true,
          checked: isChecked,
          label: AppLocalizations.of(context)!.stepNumber(stepNumber),
          onTap: toggle,
          excludeSemantics: true,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: Radii.mdAll,
              onTap: toggle,
              onFocusChange: onFocusChanged,
              child: SizedBox(
                width: 36,
                child: isChecked
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Icon(Icons.check_circle_rounded, size: 24, color: c.positive),
                      )
                    : Text(
                        '$stepNumber',
                        style: TextStyle(
                          fontFamily: 'Fraunces',
                          fontSize: resolvedNumberSize,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: c.accentText,
                        ),
                      ),
              ),
            ),
          ),
        ),
        Expanded(
          child: _StepText(
            text: instruction,
            style: theme.textTheme.bodyLarge!.copyWith(
              fontSize: resolvedBodySize,
              height: bodyFontSize != null ? 1.6 : 1.5,
              decoration: isChecked ? TextDecoration.lineThrough : null,
              color: isChecked ? c.textTertiary : c.textPrimary,
            ),
            onTimeTap: isChecked || onTimeTap == null ? null : (s) => onTimeTap!(step, s),
          ),
        ),
      ]),
    );

    if (interactiveStep) {
      stepRow = MouseRegion(
        onEnter: onHoverChanged == null ? null : (_) => onHoverChanged!(true),
        onExit: onHoverChanged == null ? null : (_) => onHoverChanged!(false),
        child: AnimatedContainer(
          key: ValueKey('step_row_${step.id}'),
          duration: Motion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: highlighted ? c.selectedFill : Colors.transparent,
            borderRadius: Radii.mdAll,
          ),
          child: stepRow,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: interactiveStep ? 4 : (touch ? 22 : 16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          stepRow,
          if (hasImage) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 36),
              child: stepImgIsServer
                  // Cloud copy (no local file on this device): RecipeImage
                  // resolves the signed URL and renders it. No full-screen
                  // tap — the raw path isn't a loadable URL.
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: RecipeImage(
                        imagePath: step.imagePath,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        memCacheHeight: 600,
                      ),
                    )
                  : Clickable(
                      semanticLabel: AppLocalizations.of(context)!.viewPhoto,
                      onTap: () => _FullScreenImageViewer.show(
                        context,
                        imageProvider: buildFileImageProvider(step.imagePath!),
                        heroTag: 'step_image_${step.imagePath}',
                      ),
                      builder: (context, _) => Hero(
                        tag: 'step_image_${step.imagePath}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: buildFileImage(
                            step.imagePath!,
                            width: double.infinity,
                            height: 180,
                            fit: BoxFit.cover,
                            cacheHeight: 600,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

// ============ SLIVER TAB BAR ============

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  final Color _backgroundColor;
  _SliverTabBarDelegate(this._tabBar, this._backgroundColor);
  @override double get minExtent => _tabBar.preferredSize.height + 1;
  @override double get maxExtent => _tabBar.preferredSize.height + 1;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(
        decoration: BoxDecoration(
          color: _backgroundColor,
          border: Border(bottom: BorderSide(color: context.appColors.hairline)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _tabBar,
      );
  @override bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => oldDelegate._backgroundColor != _backgroundColor;
}

// ============ RECIPE LINK PICKER ============

// ============ FULL-SCREEN IMAGE VIEWER ============

class _FullScreenImageViewer extends StatelessWidget {
  final ImageProvider imageProvider;
  final String? heroTag;

  const _FullScreenImageViewer({required this.imageProvider, this.heroTag});

  static void show(BuildContext context, {required ImageProvider imageProvider, String? heroTag}) {
    // No photo flying across the screen where less movement is asked for.
    if (calmMotion(context)) heroTag = null;
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        barrierDismissible: true,
        pageBuilder: (context, animation, secondaryAnimation) {
          return _FullScreenImageViewer(imageProvider: imageProvider, heroTag: heroTag);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageWidget = InteractiveViewer(
      minScale: 0.5,
      maxScale: 4.0,
      child: Center(
        child: Image(image: imageProvider, fit: BoxFit.contain),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Stack(
          children: [
            // Image
            heroTag != null
                ? Hero(tag: heroTag!, child: imageWidget)
                : imageWidget,
            // Close button
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: AppLocalizations.of(context)!.actionClose,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The recipe's photo (local file, cloud copy or bundled default), filling the
/// space it is given. A tap opens it full screen.
class _RecipePhoto extends StatelessWidget {
  final Recipe recipe;

  /// Room the page takes from the foot of the photo.
  final double overlap;
  const _RecipePhoto({required this.recipe, this.overlap = 0});

  static bool _hasOwn(Recipe recipe) {
    final path = recipe.imagePath;
    return path != null && (ImageService.isServerPath(path) || FileExistsCache.exists(path));
  }

  /// Whether there is a photo to show at all, not just the placeholder.
  static bool of(Recipe recipe) => recipePhotoSources(recipe).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    const placeholder = RecipePlaceholderImage(height: 300, width: double.infinity);
    final photos = recipePhotoSources(recipe);
    if (photos.length > 1) return RecipePhotoPager(sources: photos, dotsBottom: Space.md + overlap);
    if (photos.length == 1 && !_hasOwn(recipe) && defaultRecipeImageAsset(recipe.id) == null) {
      return RecipePhotoPager(sources: photos);
    }
    final heroTag = 'recipe_image_${recipe.id}';
    if (_hasOwn(recipe)) {
      final path = recipe.imagePath!;
      // Server images resolve their presigned URL first; the tap handler lives
      // inside _ServerImage so the full-screen viewer gets that URL (the path
      // itself is a storage path like "userId/hash.jpg").
      if (ImageService.isServerPath(path)) return _ServerImage(path: path, heroTag: heroTag);
      return Clickable(
        semanticLabel: AppLocalizations.of(context)!.viewPhoto,
        focusRadius: BorderRadius.zero,
        onTap: () => _FullScreenImageViewer.show(
          context,
          imageProvider: buildFileImageProvider(path),
          heroTag: heroTag,
        ),
        builder: (context, _) => Hero(
          tag: heroTag,
          child: buildFileImage(path, fit: BoxFit.cover,
              cacheHeight: (800 * MediaQuery.of(context).devicePixelRatio).toInt()),
        ),
      );
    }
    final asset = defaultRecipeImageAsset(recipe.id);
    if (asset == null) return placeholder;
    return Image.asset(asset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => placeholder);
  }
}

class _ServerImage extends StatefulWidget {
  final String path;
  final String? heroTag;
  const _ServerImage({required this.path, this.heroTag});

  @override
  State<_ServerImage> createState() => _ServerImageState();
}

class _ServerImageState extends State<_ServerImage> {
  String? _url;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUrl();
  }

  @override
  void didUpdateWidget(covariant _ServerImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      setState(() {
        _url = null;
        _loading = true;
      });
      _loadUrl();
    }
  }

  Future<void> _loadUrl() async {
    final path = widget.path;
    final url = await ImageService.instance.getImageUrl(path);
    if (mounted && widget.path == path) {
      setState(() {
        _url = url;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final url = _url;
    if (url == null) {
      return const Center(child: Icon(Icons.broken_image));
    }
    // buildFileImage routes http URLs through CachedNetworkImage, so the hero
    // survives offline once it has loaded at least once.
    final image = buildFileImage(
      url,
      fit: BoxFit.cover,
      errorWidget: const Center(child: Icon(Icons.broken_image)),
    );
    final heroTag = widget.heroTag;
    if (heroTag != null) {
      return Clickable(
        semanticLabel: AppLocalizations.of(context)!.viewPhoto,
        focusRadius: BorderRadius.zero,
        onTap: () => _FullScreenImageViewer.show(
          context,
          imageProvider: buildFileImageProvider(url),
          heroTag: heroTag,
        ),
        builder: (context, _) => Hero(tag: heroTag, child: image),
      );
    }
    return image;
  }
}

/// Inline banner on the recipe screen for 1-tap translation to the app's
/// language, picking a specific target language, toggling back to the
/// original, or saving the translation over the recipe.
class _TranslateBanner extends StatelessWidget {
  final String appLanguageCode;
  final bool languageMismatch;
  final bool isTranslating;
  final TranslatedRecipe? activeTranslation;
  final bool canSave;
  final VoidCallback onTranslateToAppLanguage;
  final VoidCallback onChooseLanguage;
  final VoidCallback onShowOriginal;
  final VoidCallback onSaveTranslation;

  const _TranslateBanner({
    required this.appLanguageCode,
    required this.languageMismatch,
    required this.isTranslating,
    required this.activeTranslation,
    required this.canSave,
    required this.onTranslateToAppLanguage,
    required this.onChooseLanguage,
    required this.onShowOriginal,
    required this.onSaveTranslation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;

    final appLangName =
        translationLanguageForCode(appLanguageCode)?.nativeName ??
            appLanguageCode.toUpperCase();
    final highlighted = isTranslating || activeTranslation != null || languageMismatch;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.hairline),
      ),
      child: isTranslating
          ? Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  l10n.translatingRecipe,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : activeTranslation != null
              ? Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LanguageFlag(activeTranslation!.targetLang, width: 22),
                        const SizedBox(width: 8),
                        Text(
                          l10n.translatedToLanguage(
                            translationLanguageForCode(activeTranslation!.targetLang)
                                    ?.nativeName ??
                                activeTranslation!.targetLang.toUpperCase(),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: onShowOriginal,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                      child: Text(l10n.showOriginal),
                    ),
                    TextButton.icon(
                      onPressed: onChooseLanguage,
                      icon: const Icon(Icons.language_rounded, size: 16),
                      label: Text(l10n.chooseLanguage),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      ),
                    ),
                    if (canSave)
                      FilledButton.tonal(
                        onPressed: onSaveTranslation,
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        ),
                        child: Text(l10n.saveTranslation),
                      ),
                  ],
                )
              : Row(
                  children: [
                    if (languageMismatch)
                      LanguageFlag(appLanguageCode, width: 22)
                    else
                      Icon(
                        Icons.translate_rounded,
                        size: 18,
                        color: highlighted
                            ? theme.accentText
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: languageMismatch
                            ? onTranslateToAppLanguage
                            : onChooseLanguage,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            languageMismatch
                                ? l10n.translateToLanguage(appLangName)
                                : l10n.translateRecipe,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: highlighted
                                  ? theme.accentText
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.language_rounded, size: 20),
                      tooltip: l10n.chooseLanguage,
                      visualDensity: VisualDensity.compact,
                      onPressed: onChooseLanguage,
                    ),
                  ],
                ),
    );
  }
}