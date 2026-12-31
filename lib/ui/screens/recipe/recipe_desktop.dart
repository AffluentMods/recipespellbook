// © 2026 Affluent Labs LLC. All rights reserved.

part of 'recipe_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// DESKTOP RECIPE - Kitchen Table full-page layout
// Breadcrumb bar, sticky independently scrollable Ingredients panel,
// bidirectional step <-> ingredient hover/focus match, and a 3-column
// layout at >= 1800px window width with photo, notes, and cookbook
// neighbors in the right aside.
// ═══════════════════════════════════════════════════════════════════

class _DesktopRecipeView extends ConsumerStatefulWidget {
  final Recipe recipe;
  final Recipe displayRecipe;
  final List<Ingredient> ingredients;
  final List<Ingredient> displayIngredients;
  final Map<String, String> originalIngredientNames;
  final List<Step> displaySteps;
  final NutritionData? nutrition;
  final Map<String, List<RecipeLinkInfo>> ingredientLinksMap;
  final double scaleFactor;
  final UnitConversion unitConversion;
  final List<String> ingredientNamesForScaling;
  final bool actionsEnabled;
  final ResolvedRecipePair? pair;
  final PairRole? swappingToRole;
  final String appLanguageCode;
  final bool languageMismatch;
  final bool isTranslating;
  final TranslatedRecipe? activeTranslation;
  final bool readOnlyShared;
  final String defaultUnitSummary;
  final Widget moreMenu;
  final VoidCallback onEdit;
  final VoidCallback onPrint;
  final VoidCallback onShare;
  final VoidCallback onCook;
  final VoidCallback onCooked;
  final VoidCallback onAddToMealPlan;
  final VoidCallback onAddToShopping;
  final VoidCallback onToggleFavorite;
  final void Function(Step step, int seconds) onTimeTap;
  final ValueChanged<double> onScaleChanged;
  final VoidCallback onOpenScaleSheet;
  final ValueChanged<UnitConversion> onConversionChanged;
  final VoidCallback onOpenUnitSettings;
  final void Function(String partnerId, PairRole nextRole) onSwitchVersion;
  final VoidCallback onTranslateToAppLanguage;
  final VoidCallback onChooseLanguage;
  final VoidCallback onShowOriginal;
  final VoidCallback onSaveTranslation;
  final VoidCallback onRestoredOriginal;
  final VoidCallback onReload;
  final VoidCallback? onEmptyNutritionTap;

  const _DesktopRecipeView({
    required this.recipe,
    required this.displayRecipe,
    required this.ingredients,
    required this.displayIngredients,
    required this.originalIngredientNames,
    required this.displaySteps,
    required this.nutrition,
    required this.ingredientLinksMap,
    required this.scaleFactor,
    required this.unitConversion,
    required this.ingredientNamesForScaling,
    required this.actionsEnabled,
    required this.pair,
    required this.swappingToRole,
    required this.appLanguageCode,
    required this.languageMismatch,
    required this.isTranslating,
    required this.activeTranslation,
    required this.readOnlyShared,
    required this.defaultUnitSummary,
    required this.moreMenu,
    required this.onEdit,
    required this.onPrint,
    required this.onShare,
    required this.onCook,
    required this.onCooked,
    required this.onAddToMealPlan,
    required this.onAddToShopping,
    required this.onToggleFavorite,
    required this.onTimeTap,
    required this.onScaleChanged,
    required this.onOpenScaleSheet,
    required this.onConversionChanged,
    required this.onOpenUnitSettings,
    required this.onSwitchVersion,
    required this.onTranslateToAppLanguage,
    required this.onChooseLanguage,
    required this.onShowOriginal,
    required this.onSaveTranslation,
    required this.onRestoredOriginal,
    required this.onReload,
    required this.onEmptyNutritionTap,
  });

  @override
  ConsumerState<_DesktopRecipeView> createState() => _DesktopRecipeViewState();
}

class _DesktopRecipeViewState extends ConsumerState<_DesktopRecipeView> {
  final ScrollController _ingredientsScroll = ScrollController();
  final ScrollController _methodScroll = ScrollController();
  final ScrollController _asideScroll = ScrollController();
  GlobalKey _myNotesKey = GlobalKey();

  late StepIngredientMatches _matches;
  String? _hoveredStepId;
  String? _focusedStepId;
  String? _hoveredIngredientId;
  String? _focusedIngredientId;

  @override
  void initState() {
    super.initState();
    _recomputeMatches();
  }

  @override
  void didUpdateWidget(covariant _DesktopRecipeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipe.id != widget.recipe.id ||
        oldWidget.displayIngredients != widget.displayIngredients ||
        oldWidget.displaySteps != widget.displaySteps) {
      _recomputeMatches();
      if (oldWidget.recipe.id != widget.recipe.id) {
        _myNotesKey = GlobalKey();
        _hoveredStepId = null;
        _focusedStepId = null;
        _hoveredIngredientId = null;
        _focusedIngredientId = null;
        if (_ingredientsScroll.hasClients) _ingredientsScroll.jumpTo(0);
        if (_methodScroll.hasClients) _methodScroll.jumpTo(0);
        if (_asideScroll.hasClients) _asideScroll.jumpTo(0);
      }
    }
  }

  void _recomputeMatches() {
    _matches = matchStepsAndIngredients(
      ingredients: widget.displayIngredients,
      steps: widget.displaySteps,
    );
  }

  @override
  void dispose() {
    _ingredientsScroll.dispose();
    _methodScroll.dispose();
    _asideScroll.dispose();
    super.dispose();
  }

  void _setStepHover(String stepId, bool hovered) {
    if (hovered) {
      if (_hoveredStepId != stepId) setState(() => _hoveredStepId = stepId);
    } else if (_hoveredStepId == stepId) {
      setState(() => _hoveredStepId = null);
    }
  }

  void _setStepFocus(String stepId, bool focused) {
    if (focused) {
      if (_focusedStepId != stepId) setState(() => _focusedStepId = stepId);
    } else if (_focusedStepId == stepId) {
      setState(() => _focusedStepId = null);
    }
  }

  void _setIngredientHover(String ingId, bool hovered) {
    if (hovered) {
      if (_hoveredIngredientId != ingId) {
        setState(() => _hoveredIngredientId = ingId);
      }
    } else if (_hoveredIngredientId == ingId) {
      setState(() => _hoveredIngredientId = null);
    }
  }

  void _setIngredientFocus(String ingId, bool focused) {
    if (focused) {
      if (_focusedIngredientId != ingId) {
        setState(() => _focusedIngredientId = ingId);
      }
    } else if (_focusedIngredientId == ingId) {
      setState(() => _focusedIngredientId = null);
    }
  }

  Set<String> get _highlightedIngredientIds {
    final activeStep = _hoveredStepId ?? _focusedStepId;
    if (activeStep != null) return _matches.ingredientsForStep(activeStep);
    final activeIng = _hoveredIngredientId ?? _focusedIngredientId;
    if (activeIng != null) return {activeIng};
    return const <String>{};
  }

  Set<String> get _highlightedStepIds {
    final activeIng = _hoveredIngredientId ?? _focusedIngredientId;
    if (activeIng != null) return _matches.stepsForIngredient(activeIng);
    final activeStep = _hoveredStepId ?? _focusedStepId;
    if (activeStep != null) return {activeStep};
    return const <String>{};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final c = context.appColors;
    final cookbooks = ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[];
    final cookbook =
        cookbooks.where((b) => b.id == widget.recipe.cookbookId).firstOrNull;
    final cookbookName = cookbook?.name ?? l10n.recipesTitle;
    final windowWidth = MediaQuery.sizeOf(context).width;

    return ColoredBox(
      color: c.desktopPage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBreadcrumbBar(context, l10n, cookbookName),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth;
                final isThreeCol = windowWidth >= 1800 && maxW >= 1360;
                final isNarrowDesktop = windowWidth < 1180 || maxW < 940;
                final ingWidth = (isThreeCol
                        ? 440.0
                        : (isNarrowDesktop ? 300.0 : 352.0))
                    .clamp(240.0, maxW * 0.42);
                final asideWidth = isThreeCol
                    ? 440.0.clamp(280.0, maxW * 0.28)
                    : 0.0;
                final outerPad = isThreeCol
                    ? const EdgeInsets.fromLTRB(28, 12, 28, 0)
                    : const EdgeInsets.fromLTRB(20, 8, 8, 0);
                final colGap = isThreeCol ? 24.0 : 8.0;

                return Padding(
                  padding: outerPad,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        key: const Key('desktop_recipe_ingredients_column'),
                        width: ingWidth,
                        child: _buildIngredientsColumn(
                          context,
                          theme,
                          l10n,
                          isThreeCol: isThreeCol,
                        ),
                      ),
                      SizedBox(width: colGap),
                      Expanded(
                        key: const Key('desktop_recipe_method_column'),
                        child: _buildMethodColumn(
                          context,
                          theme,
                          l10n,
                          isThreeCol: isThreeCol,
                          isNarrowDesktop: isNarrowDesktop,
                        ),
                      ),
                      if (isThreeCol) ...[
                        SizedBox(width: colGap),
                        SizedBox(
                          key: const Key('desktop_recipe_aside_column'),
                          width: asideWidth,
                          child: _buildAsideColumn(
                            context,
                            theme,
                            l10n,
                            cookbookName: cookbookName,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbBar(
    BuildContext context,
    AppLocalizations l10n,
    String cookbookName,
  ) {
    final c = context.appColors;
    final labels = MaterialLocalizations.of(context);
    final plainStyle = TextButton.styleFrom(
      foregroundColor: c.accentText,
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );

    void openCookbook() {
      unawaited(selectCookbook(ref.read, widget.recipe.cookbookId));
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.go('/recipes');
      } else {
        Navigator.of(context).maybePop();
      }
    }

    return Padding(
      key: const Key('desktop_recipe_breadcrumb'),
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 2),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_rounded, size: 20, color: c.textSecondary),
            tooltip: labels.backButtonTooltip,
            visualDensity: VisualDensity.compact,
            onPressed: () => popOrGo(context, '/'),
          ),
          TextButton(
            onPressed: openCookbook,
            style: plainStyle,
            child: Text(cookbookName),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: c.textTertiary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              normalizeTitle(widget.displayRecipe.title).title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: c.textSecondary),
            ),
          ),
          const SizedBox(width: Space.sm),
          if (!widget.readOnlyShared)
            TextButton.icon(
              onPressed: widget.actionsEnabled ? widget.onEdit : null,
              style: plainStyle,
              icon: const Icon(Icons.edit_outlined, size: 17),
              label: Text(l10n.actionEdit),
            ),
          TextButton.icon(
            onPressed: widget.actionsEnabled ? widget.onPrint : null,
            style: plainStyle,
            icon: const Icon(Icons.print_outlined, size: 17),
            label: Text(l10n.printRecipe),
          ),
          TextButton.icon(
            onPressed: widget.actionsEnabled ? widget.onShare : null,
            style: plainStyle,
            icon: const Icon(Icons.ios_share_rounded, size: 17),
            label: Text(l10n.actionShare),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsColumn(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n, {
    required bool isThreeCol,
  }) {
    final c = context.appColors;
    final highlightedIngs = _highlightedIngredientIds;
    final ingFontSize = isThreeCol ? 17.0 : 15.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.desktopWell,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.xl)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        child: Scrollbar(
          controller: _ingredientsScroll,
          child: SingleChildScrollView(
            controller: _ingredientsScroll,
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 32),
            child: SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionContainer.disabled(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 0, 2, Space.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.ingredientsTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontFamily: 'Fraunces',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          _DesktopAmountsControls(
                            servings: widget.recipe.servings,
                            scale: widget.scaleFactor,
                            onScaleChanged: widget.onScaleChanged,
                            onOpenScaleSheet: widget.onOpenScaleSheet,
                            unitConversion: widget.unitConversion,
                            onConversionChanged: widget.onConversionChanged,
                            defaultUnitSummary: widget.defaultUnitSummary,
                            onOpenUnitSettings: widget.onOpenUnitSettings,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.displayIngredients.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 20,
                      ),
                      child: Text(
                        l10n.ingredientsEmpty,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: c.textTertiary,
                        ),
                      ),
                    )
                  else
                    _CollapsibleIngredientList(
                      ingredients: widget.displayIngredients,
                      originalIngredientNames: widget.originalIngredientNames,
                      recipeId: widget.recipe.id,
                      scaleFactor: widget.scaleFactor,
                      unitConversion: widget.unitConversion,
                      ingredientLinksMap: widget.ingredientLinksMap,
                      highlightedIds: highlightedIngs,
                      fontSize: ingFontSize,
                      onIngredientHover: _setIngredientHover,
                      onIngredientFocus: _setIngredientFocus,
                    ),
                  const SizedBox(height: Space.md),
                  SelectionContainer.disabled(
                    child: _LargeAddToShoppingButton(
                      onTap: widget.actionsEnabled ? widget.onAddToShopping : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodColumn(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n, {
    required bool isThreeCol,
    required bool isNarrowDesktop,
  }) {
    final c = context.appColors;
    final display = widget.displayRecipe;
    final extras = RecipeExtras.parse(widget.recipe.extrasJson);
    final hasPhoto = _RecipePhoto.of(display);
    final hasNotes = display.notes != null && display.notes!.isNotEmpty;
    final titleSize = isThreeCol ? 46.0 : (isNarrowDesktop ? 28.0 : 34.0);
    final stepFontSize = isThreeCol ? 20.0 : 17.5;
    final photoWidth = isNarrowDesktop ? 150.0 : 212.0;
    final highlightedSteps = _highlightedStepIds;
    final video = videoLinkOf(extras.videoUrl);
    final hasSource = widget.recipe.sourceUrl?.trim().isNotEmpty ?? false;
    final loadedId = widget.recipe.id;

    final headerDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tooltip(
          message: display.title,
          child: Text(
            normalizeTitle(display.title).title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: 'Fraunces',
              fontSize: titleSize,
              height: 1.15,
              letterSpacing: -0.4,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (widget.pair != null) ...[
          const SizedBox(height: Space.md),
          SelectionContainer.disabled(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: VersionSwitch(
                role: widget.swappingToRole ?? widget.pair!.role,
                enabled: widget.actionsEnabled,
                onChanged: (nextRole) {
                  if (nextRole == widget.pair!.role) return;
                  widget.onSwitchVersion(widget.pair!.partnerId, nextRole);
                },
              ),
            ),
          ),
        ],
        _RecipeMetaLine(recipe: widget.recipe),
        RecipeTagsDisplay(
          recipeId: loadedId,
          padding: const EdgeInsets.only(top: Space.sm),
        ),
        if (display.description != null && display.description!.isNotEmpty) ...[
          const SizedBox(height: Space.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              display.description!,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: isThreeCol ? 16.0 : 15.5,
                height: 1.5,
                color: c.textSecondary,
              ),
            ),
          ),
        ],
        if (hasSource || video != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Wrap(
              spacing: Space.xl,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasSource) RecipeSourceLine(source: widget.recipe.sourceUrl!),
                if (video != null) RecipeVideoLine(url: video),
              ],
            ),
          ),
        CookedLine(recipeId: loadedId, entries: extras.cookLog),
        const SizedBox(height: Space.lg),
        SelectionContainer.disabled(
          child: _DesktopActionRow(
            isFavorite: widget.recipe.isFavorite,
            moreMenu: widget.moreMenu,
            onCook: widget.actionsEnabled ? widget.onCook : null,
            onAddToMealPlan:
                widget.actionsEnabled ? widget.onAddToMealPlan : null,
            onAddToShopping:
                widget.actionsEnabled ? widget.onAddToShopping : null,
            onCooked: widget.actionsEnabled ? widget.onCooked : null,
            onToggleFavorite:
                widget.actionsEnabled ? widget.onToggleFavorite : null,
          ),
        ),
      ],
    );

    final sections = <({Step? header, List<Step> items})>[];
    var cur = <Step>[];
    Step? curHeader;
    void flush() {
      if (curHeader != null || cur.isNotEmpty) {
        sections.add((header: curHeader, items: cur));
      }
    }

    for (final s in widget.displaySteps) {
      if (s.notes == '__header__') {
        flush();
        curHeader = s;
        cur = [];
      } else {
        cur.add(s);
      }
    }
    flush();

    return Scrollbar(
      controller: _methodScroll,
      child: SingleChildScrollView(
        controller: _methodScroll,
        padding: EdgeInsets.fromLTRB(
          isThreeCol ? 24 : 20,
          isThreeCol ? 12 : 4,
          isThreeCol ? 24 : 20,
          isThreeCol ? 60 : 40,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isThreeCol ? 980 : 1040),
            child: SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isThreeCol && hasPhoto)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          key: const Key('desktop_recipe_header_photo'),
                          borderRadius: Radii.xlAll,
                          child: SizedBox(
                            width: photoWidth,
                            child: AspectRatio(
                              aspectRatio: 1.12,
                              child: _RecipePhoto(recipe: display),
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(child: headerDetails),
                      ],
                    )
                  else
                    headerDetails,
                  if (widget.languageMismatch ||
                      widget.isTranslating ||
                      widget.activeTranslation != null) ...[
                    const SizedBox(height: Space.md),
                    SelectionContainer.disabled(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 740),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TranslateBanner(
                              appLanguageCode: widget.appLanguageCode,
                              languageMismatch: widget.languageMismatch,
                              isTranslating: widget.isTranslating,
                              activeTranslation: widget.activeTranslation,
                              canSave: !widget.readOnlyShared,
                              onTranslateToAppLanguage:
                                  widget.onTranslateToAppLanguage,
                              onChooseLanguage: widget.onChooseLanguage,
                              onShowOriginal: widget.onShowOriginal,
                              onSaveTranslation: widget.onSaveTranslation,
                            ),
                            if (!widget.isTranslating &&
                                widget.activeTranslation == null)
                              const TranslateNotice(),
                          ],
                        ),
                      ),
                    ),
                  ],
                  SelectionContainer.disabled(
                    child: SavedTranslationBar(
                      recipe: widget.recipe,
                      canEdit: !widget.readOnlyShared,
                      onRestored: widget.onRestoredOriginal,
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  SelectionContainer.disabled(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 740),
                      child: AllergyBanner(
                        key: ValueKey('allergy-$loadedId'),
                        recipeId: loadedId,
                        lines: [
                          for (final i in widget.ingredients)
                            (name: i.name, notes: i.notes),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: Space.xs),
                    child: Text(
                      l10n.instructionsTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontFamily: 'Fraunces',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isThreeCol ? 820 : 740,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.displaySteps.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                            child: Text(
                              l10n.instructionsEmpty,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: c.textTertiary,
                              ),
                            ),
                          )
                        else
                          for (final sec in sections)
                            if (sec.header != null)
                              _InstructionSectionBox(
                                header: sec.header!,
                                steps: sec.items,
                                recipeId: loadedId,
                                scaleFactor: widget.scaleFactor,
                                ingredientNames:
                                    widget.ingredientNamesForScaling,
                                onTimeTap: widget.onTimeTap,
                                highlightedStepIds: highlightedSteps,
                                bodyFontSize: stepFontSize,
                                onStepHover: _setStepHover,
                                onStepFocus: _setStepFocus,
                              )
                            else
                              for (var i = 0; i < sec.items.length; i++)
                                _InstructionStep(
                                  stepNumber: i + 1,
                                  step: sec.items[i],
                                  recipeId: loadedId,
                                  scaleFactor: widget.scaleFactor,
                                  ingredientNames:
                                      widget.ingredientNamesForScaling,
                                  onTimeTap: widget.onTimeTap,
                                  highlighted: highlightedSteps
                                      .contains(sec.items[i].id),
                                  bodyFontSize: stepFontSize,
                                  onHoverChanged: (h) =>
                                      _setStepHover(sec.items[i].id, h),
                                  onFocusChanged: (f) =>
                                      _setStepFocus(sec.items[i].id, f),
                                ),
                        if (!isThreeCol && hasNotes) ...[
                          const SizedBox(height: Space.lg),
                          _DesktopNotesBox(
                            title: l10n.recipeFieldNotes,
                            notes: display.notes!,
                          ),
                        ],
                        if (!isThreeCol) ...[
                          const SizedBox(height: Space.lg),
                          SelectionContainer.disabled(
                            child: MyNotesCard(
                              key: _myNotesKey,
                              recipeId: loadedId,
                              initialNotes: extras.myNotes,
                              enabled: widget.actionsEnabled,
                              onSaved: widget.onReload,
                            ),
                          ),
                        ],
                        const SizedBox(height: Space.xxl),
                        SelectionContainer.disabled(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeader(title: l10n.nutritionTitle),
                              const SizedBox(height: Space.md),
                              NutritionWidget(
                                nutrition: widget.nutrition,
                                scaleFactor: widget.scaleFactor,
                                servings: widget.recipe.servings,
                                chartStyle: ref
                                    .watch(settingsProvider)
                                    .nutritionChartStyle,
                                palette: ref
                                    .watch(settingsProvider)
                                    .nutritionPalette,
                                enabledNutrients: ref
                                    .watch(settingsProvider)
                                    .enabledNutrients,
                                onEmptyTap: (widget.readOnlyShared || !widget.actionsEnabled)
                                    ? null
                                    : widget.onEmptyNutritionTap,
                              ),
                            ],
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
      ),
    );
  }

  Widget _buildAsideColumn(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n, {
    required String cookbookName,
  }) {
    final display = widget.displayRecipe;
    final extras = RecipeExtras.parse(widget.recipe.extrasJson);
    final hasNotes = display.notes != null && display.notes!.isNotEmpty;
    final cookbookRecipes =
        ref.watch(recipesInCookbookProvider(widget.recipe.cookbookId)).valueOrNull ??
            const <Recipe>[];
    final neighbors = _neighborRecipes(cookbookRecipes, widget.recipe.id);

    return Scrollbar(
      controller: _asideScroll,
      child: SingleChildScrollView(
        controller: _asideScroll,
        padding: const EdgeInsets.only(bottom: 32),
        child: SelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                key: const Key('desktop_recipe_aside_photo'),
                borderRadius: Radii.xlAll,
                child: AspectRatio(
                  aspectRatio: 1.1,
                  child: _RecipePhoto(recipe: display),
                ),
              ),
              if (hasNotes) ...[
                const SizedBox(height: Space.lg),
                _DesktopNotesBox(
                  title: l10n.recipeFieldNotes,
                  notes: display.notes!,
                ),
              ],
              const SizedBox(height: Space.lg),
              SelectionContainer.disabled(
                child: MyNotesCard(
                  key: _myNotesKey,
                  recipeId: widget.recipe.id,
                  initialNotes: extras.myNotes,
                  enabled: widget.actionsEnabled,
                  onSaved: widget.onReload,
                ),
              ),
              if (neighbors.isNotEmpty) ...[
                const SizedBox(height: Space.xxl),
                SelectionContainer.disabled(
                  child: Column(
                    key: const Key('desktop_recipe_aside_neighbors'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        cookbookName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontFamily: 'Fraunces',
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: context.appColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: Space.sm),
                      for (final other in neighbors) ...[
                        _DesktopNeighborCard(
                          recipe: other,
                          onTap: () {
                            final router = GoRouter.maybeOf(context);
                            if (router != null) {
                              router.push('/recipe/${other.id}');
                            }
                          },
                        ),
                        const SizedBox(height: Space.sm),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static List<Recipe> _neighborRecipes(List<Recipe> all, String currentId) {
    final live = all.where((r) => r.deletedAt == null).toList();
    if (live.length <= 1) return const [];
    final idx = live.indexWhere((r) => r.id == currentId);
    final start = idx < 0 ? 0 : idx;
    final out = <Recipe>[];
    for (var k = 1; k <= 3 && out.length < 3; k++) {
      final candidate = live[(start + k) % live.length];
      if (candidate.id != currentId && !out.any((r) => r.id == candidate.id)) {
        out.add(candidate);
      }
    }
    return out;
  }
}

class _DesktopActionRow extends StatelessWidget {
  final bool isFavorite;
  final Widget moreMenu;
  final VoidCallback? onCook;
  final VoidCallback? onAddToMealPlan;
  final VoidCallback? onAddToShopping;
  final VoidCallback? onCooked;
  final VoidCallback? onToggleFavorite;

  const _DesktopActionRow({
    required this.isFavorite,
    required this.moreMenu,
    required this.onCook,
    required this.onAddToMealPlan,
    required this.onAddToShopping,
    required this.onCooked,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    Widget secondary(IconData icon, String label, VoidCallback? onTap) =>
        FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: c.desktopWell,
            foregroundColor: c.textPrimary,
            elevation: 0,
            minimumSize: const Size(0, 38),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            textStyle:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            shape: const StadiumBorder(),
          ),
          icon: Icon(icon, size: 18),
          label: Text(label),
        );

    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: onCook,
          style: FilledButton.styleFrom(
            backgroundColor: c.accent,
            foregroundColor: c.onAccent,
            elevation: 0,
            minimumSize: const Size(0, 38),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            textStyle:
                const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 19),
          label: Text(l10n.startCooking),
        ),
        secondary(
          Icons.calendar_today_outlined,
          l10n.mealPlanButton,
          onAddToMealPlan,
        ),
        secondary(
          Icons.shopping_basket_outlined,
          l10n.groceriesButton,
          onAddToShopping,
        ),
        secondary(
          Icons.restaurant_rounded,
          l10n.communityICookedThis,
          onCooked,
        ),
        _FavoriteButton(
          isFavorite: isFavorite,
          onToggle: onToggleFavorite,
        ),
        moreMenu,
      ],
    );
  }
}

class _DesktopAmountsControls extends StatelessWidget {
  final String? servings;
  final double scale;
  final ValueChanged<double> onScaleChanged;
  final VoidCallback onOpenScaleSheet;
  final UnitConversion unitConversion;
  final ValueChanged<UnitConversion> onConversionChanged;
  final String defaultUnitSummary;
  final VoidCallback onOpenUnitSettings;

  const _DesktopAmountsControls({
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
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final base = _base;
    final hasServings = servings != null && servings!.trim().isNotEmpty;
    final label =
        hasServings ? scaleServingsLabel(servings!, scale) : '${_trim(scale)}x';
    final scaled = (scale - 1.0).abs() > 0.001;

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

    Widget roundBtn(IconData icon, String tooltip, VoidCallback? onTap) =>
        IconButton.filled(
          onPressed: onTap,
          tooltip: tooltip,
          icon: Icon(icon, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: c.desktopPage,
            foregroundColor: c.textPrimary,
            disabledBackgroundColor: c.desktopPage.withValues(alpha: 0.5),
            minimumSize: const Size(36, 36),
            fixedSize: const Size(36, 36),
            padding: EdgeInsets.zero,
          ),
        );

    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            roundBtn(
              Icons.remove_rounded,
              l10n.servingsFewer,
              canDecrease ? () => step(-1) : null,
            ),
            Flexible(
              child: InkWell(
                onTap: onOpenScaleSheet,
                borderRadius: Radii.mdAll,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 72, minHeight: 36),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.sm,
                      vertical: 4,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: scaled ? c.accentText : c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            roundBtn(
              Icons.add_rounded,
              l10n.servingsMore,
              () => step(1),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: () => _AmountsBar.showConvertSheet(
            context,
            unitConversion: unitConversion,
            onConversionChanged: onConversionChanged,
            defaultUnitSummary: defaultUnitSummary,
            onOpenUnitSettings: onOpenUnitSettings,
          ),
          style: TextButton.styleFrom(
            backgroundColor:
                unitConversion == UnitConversion.none ? null : c.selectedFill,
            foregroundColor: c.accentText,
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
          label: Text(l10n.convertUnitsButton),
        ),
      ],
    );
  }
}

class _DesktopNotesBox extends StatelessWidget {
  final String title;
  final String notes;
  const _DesktopNotesBox({required this.title, required this.notes});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.desktopWell,
        borderRadius: Radii.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: 'Fraunces',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            notes,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14.5,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopNeighborCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const _DesktopNeighborCard({
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final totalMinutes =
        (recipe.prepTimeMinutes ?? 0) + (recipe.cookTimeMinutes ?? 0);
    final duration = totalMinutes > 0
        ? formatDurationMinutes(l10n, totalMinutes)
        : null;

    return Material(
      color: c.desktopWell,
      borderRadius: Radii.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: c.selectedFill,
        child: SizedBox(
          height: 84,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: Radii.mdAll,
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: RecipeImage.thumbnail(
                      imagePath: recipe.imagePath,
                      recipeId: recipe.id,
                      recipeName: recipe.title,
                      course: recipe.courseId,
                      category: recipe.categoryId,
                      width: 68,
                      height: 68,
                    ),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        normalizeTitle(recipe.title).title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                          color: c.textPrimary,
                        ),
                      ),
                      if (duration != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          duration,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ],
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
