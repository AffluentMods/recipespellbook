import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/ingredient_images.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_blocks.dart';
import '../../../services/community_service.dart';
import '../../../services/allergy_check_service.dart' show AllergyLine;
import '../../../services/community_recipe_saver.dart';
import '../../../services/recipe_translation_service.dart';
import '../../../utils/duration_format.dart';
import '../../../data/localized_units.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/native_file_image.dart';
import '../../widgets/allergy_banner.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/community/author_row.dart';
import '../../widgets/community/block_person.dart';
import '../../widgets/community/community_recipe_save.dart';
import '../../widgets/community/report_sheet.dart';
import '../../widgets/community_image.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_image.dart';
import '../../widgets/sheet_chrome.dart';
import '../../widgets/sign_in_prompt.dart';
import '../../widgets/translate_widgets.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';

// ════════════════════════════════════════════
//  FULL READ-ONLY RECIPE PREVIEW
// ════════════════════════════════════════════
//
// Shown from the quick-glance dialog's "expand" action.
// Displays the complete recipe in read-only mode:
//   hero image, title, description, stats, ingredients, steps, notes.

/// What a push to the Community recipe page carries to show at once: the
/// recipe, and whether it is whole (taken from the publication) or only the
/// feed's preview of it, which leaves out nutrition, notes, the source and
/// more, so the page fetches the rest.
class CommunityRecipeRouteExtra {
  final CommunityRecipe recipe;
  final bool complete;
  const CommunityRecipeRouteExtra(this.recipe, {this.complete = true});
}

/// The page of [recipe], number [index] of publication [publicationId]. By
/// the recipe's id when it has one, so the page shows the same recipe after
/// a reload or from a shared link; by its position otherwise.
String communityRecipeLocation(String publicationId, CommunityRecipe recipe, int index) =>
    '/community/$publicationId/recipe/${Uri.encodeComponent(recipe.id ?? '$index')}';

/// Loads a community recipe by publication id and recipe id (or, for older
/// links, its position), then renders [CommunityRecipeFullScreen]. Used
/// when the route is entered by URL only (deep link, a reload, the detail
/// screen's single-recipe redirect) or with only the feed's [preview] of
/// the recipe, which shows while the whole of it loads.
class CommunityRecipeLoaderScreen extends StatefulWidget {
  final String publicationId;
  final String? recipeId;
  final int recipeIndex;
  final CommunityRecipe? preview;

  const CommunityRecipeLoaderScreen({
    super.key,
    required this.publicationId,
    this.recipeId,
    this.recipeIndex = 0,
    this.preview,
  });

  @override
  State<CommunityRecipeLoaderScreen> createState() => _CommunityRecipeLoaderScreenState();
}

class _CommunityRecipeLoaderScreenState extends State<CommunityRecipeLoaderScreen> {
  CommunityRecipe? _recipe;
  CommunityPublisher? _publisher;
  bool _single = false;
  bool _loading = true;
  bool _notFound = false;

  /// The recipes this one links to; null when they are not known.
  List<CommunityRecipe>? _linked;

  @override
  void initState() {
    super.initState();
    _recipe = widget.preview;
    _load();
  }

  Future<void> _load() async {
    if (!_loading) setState(() => _loading = true);
    await CommunityBlocks.instance.ensureLoaded();
    final fetched = await CommunityService.instance.fetchPublication(widget.publicationId);
    if (!mounted) return;
    final recipes = fetched.detail?.recipes;
    CommunityRecipe? found;
    List<CommunityRecipe>? linked;
    if (recipes != null) {
      final index = widget.recipeId != null
          ? indexOfCommunityRecipe(recipes, recipeId: widget.recipeId, title: widget.preview?.title)
          : (widget.recipeIndex >= 0 && widget.recipeIndex < recipes.length ? widget.recipeIndex : null);
      if (index != null) {
        found = recipes[index];
        linked = linkedCommunityRecipes(recipes, index);
      }
    }
    setState(() {
      _loading = false;
      // A preview stays on screen when the rest does not load.
      if (found != null) {
        _recipe = found;
        _linked = linked;
      }
      _publisher = fetched.detail?.publisher ?? _publisher;
      _single = fetched.detail?.isSingleRecipe ?? _single;
      _notFound = found == null && (fetched.notFound || recipes != null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    final publisher = _publisher;
    if (publisher != null && CommunityBlocks.instance.isBlocked(publisher.id)) {
      return Scaffold(
        appBar: AppBar(),
        body: BlockedPersonPanel(
          userId: publisher.id,
          name: publisher.displayName,
          onUnblocked: () => setState(() {}),
        ),
      );
    }
    if (recipe != null) {
      return CommunityRecipeFullScreen(
        publicationId: widget.publicationId,
        recipe: recipe,
        linked: _linked != null
            ? AsyncData(_linked!)
            : _loading
                ? const AsyncLoading()
                : const AsyncError('linked recipes unknown', StackTrace.empty),
        publisher: publisher,
        singleRecipe: _single,
      );
    }
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_notFound ? Icons.search_off_rounded : Icons.cloud_off_rounded,
                  size: 48, color: theme.colorScheme.outline),
              const SizedBox(height: 16),
              Text(
                _notFound ? l10n.communityRecipeNoLongerAvailable : l10n.communityLoadFailed,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (!_notFound) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.actionRetry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class CommunityRecipeFullScreen extends ConsumerStatefulWidget {
  final CommunityRecipe recipe;
  final String publicationId;

  /// The recipes its ingredients link to, for the allergy warning. An error
  /// when they are not known: then it does not say that nothing was found.
  final AsyncValue<List<CommunityRecipe>> linked;

  /// Who shared it; known once the publication has loaded.
  final CommunityPublisher? publisher;

  /// Published on its own, not as part of a cookbook.
  final bool singleRecipe;

  const CommunityRecipeFullScreen({
    super.key,
    required this.recipe,
    required this.publicationId,
    required this.linked,
    this.publisher,
    this.singleRecipe = false,
  });

  @override
  ConsumerState<CommunityRecipeFullScreen> createState() =>
      _CommunityRecipeFullScreenState();
}

class _CommunityRecipeFullScreenState
    extends ConsumerState<CommunityRecipeFullScreen> {
  String? _detectedLanguage;
  CommunityRecipe? _translated;
  String? _translatedLang;
  bool _showTranslated = false;
  bool _isTranslating = false;
  bool _showSteps = false;
  bool _userChoseOriginal = false;
  String? _lastAutoTranslateTarget;

  @override
  void initState() {
    super.initState();
    _detectedLanguage =
        RecipeTranslationService.detectCommunityRecipeLanguage(widget.recipe);
  }

  @override
  void didUpdateWidget(covariant CommunityRecipeFullScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipe.id != widget.recipe.id ||
        oldWidget.publicationId != widget.publicationId ||
        RecipeTranslationService.fingerprintForCommunity(oldWidget.recipe) !=
            RecipeTranslationService.fingerprintForCommunity(widget.recipe)) {
      _detectedLanguage =
          RecipeTranslationService.detectCommunityRecipeLanguage(widget.recipe);
      _translated = null;
      _translatedLang = null;
      _showTranslated = false;
      _isTranslating = false;
      _userChoseOriginal = false;
      _lastAutoTranslateTarget = null;
    }
  }

  static List<AllergyLine> _allergyLines(CommunityRecipe recipe) => [
        for (final i in recipe.ingredients)
          if (i.notes != '__header__') (name: i.name, notes: i.notes),
      ];

  String _effectiveAppLanguage(BuildContext context) {
    final setting = ref.watch(settingsProvider.select((s) => s.languageCode));
    final norm = normalizeLanguageCode(setting);
    if (norm != null) return norm;
    return normalizeLanguageCode(Localizations.localeOf(context).languageCode) ?? 'en';
  }

  void _maybeAutoTranslate(String appLang) {
    if (_lastAutoTranslateTarget != null && _lastAutoTranslateTarget != appLang) {
      _userChoseOriginal = false;
      _lastAutoTranslateTarget = null;
    }
    if (_userChoseOriginal || _isTranslating) return;
    if (_detectedLanguage == null || _detectedLanguage == appLang) return;
    if (_showTranslated && _translatedLang == appLang) return;
    if (_lastAutoTranslateTarget == appLang) return;
    _lastAutoTranslateTarget = appLang;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _userChoseOriginal || _isTranslating) return;
      _translateTo(appLang, silent: true);
    });
  }

  Future<void> _translateTo(String targetLangCode, {bool silent = false}) async {
    if (_isTranslating) return;
    final l10n = AppLocalizations.of(context)!;
    final normTarget = normalizeLanguageCode(targetLangCode) ?? targetLangCode;
    final currentRecipe = widget.recipe;
    final currentPubId = widget.publicationId;
    final currentFp =
        RecipeTranslationService.fingerprintForCommunity(currentRecipe);
    if (!silent) _userChoseOriginal = false;

    if (_translated != null && _translatedLang == normTarget) {
      setState(() => _showTranslated = true);
      return;
    }

    setState(() => _isTranslating = true);
    try {
      final result = await RecipeTranslationService.instance.translateCommunityRecipe(
        recipe: currentRecipe,
        publicationId: currentPubId,
        targetLang: normTarget,
        sourceLang: _detectedLanguage,
      );
      if (!mounted ||
          widget.recipe.id != currentRecipe.id ||
          widget.publicationId != currentPubId ||
          RecipeTranslationService.fingerprintForCommunity(widget.recipe) !=
              currentFp) {
        return;
      }
      if (silent && (_userChoseOriginal || _effectiveAppLanguage(context) != normTarget)) {
        setState(() => _isTranslating = false);
        return;
      }
      setState(() {
        _translated = result;
        _translatedLang = normTarget;
        _showTranslated = true;
        _isTranslating = false;
      });
    } catch (e) {
      debugPrint('[CommunityRecipeFullScreen] Translation failed: $e');
      if (!mounted ||
          widget.recipe.id != currentRecipe.id ||
          widget.publicationId != currentPubId ||
          RecipeTranslationService.fingerprintForCommunity(widget.recipe) !=
              currentFp) {
        return;
      }
      setState(() => _isTranslating = false);
      if (!silent) AppSnackbar.info(context, l10n.translationFailed);
    }
  }

  Future<void> _onMenu(String value) async {
    if (value == 'translate') {
      _showTranslateLanguageSheet();
      return;
    }
    final publisher = widget.publisher;
    if (publisher == null) return;
    final blocked = value == 'report'
        ? await reportPublication(
            context,
            publicationId: widget.publicationId,
            publisherId: publisher.id,
            publisherName: publisher.displayName,
            publisherAvatarUrl: publisher.avatarUrl,
            singleRecipe: widget.singleRecipe,
          )
        : await confirmBlockPerson(
            context,
            userId: publisher.id,
            name: publisher.displayName,
            avatarUrl: publisher.avatarUrl,
          );
    if (blocked && mounted && context.canPop()) context.pop();
  }

  void _showOriginal() {
    _userChoseOriginal = true;
    if (!_showTranslated) return;
    setState(() => _showTranslated = false);
  }

  void _showTranslateLanguageSheet() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final appLang = normalizeLanguageCode(ref.read(settingsProvider).languageCode) ??
        normalizeLanguageCode(Localizations.localeOf(context).languageCode) ??
        'en';
    final activeLang = _showTranslated ? _translatedLang : null;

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
              const TranslateSheetOptions(),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final publicationId = widget.publicationId;
    final recipe = (_showTranslated && _translated != null) ? _translated! : widget.recipe;
    final appLang = _effectiveAppLanguage(context);
    _maybeAutoTranslate(appLang);
    final languageMismatch =
        _detectedLanguage != null && _detectedLanguage != appLang;
    final hasImage = recipe.imagePath != null && recipe.imagePath!.isNotEmpty;
    final c = context.appColors;
    final desktop = Responsive.isDesktopLayout(context);

    final ingredientsSection = <Widget>[
      for (var i = 0; i < recipe.ingredients.length; i++) ...[
        if (i > 0 &&
            recipe.ingredients[i].notes != '__header__' &&
            recipe.ingredients[i - 1].notes != '__header__')
          Divider(height: 1, thickness: 1, color: c.hairline),
        _IngredientRow(
          ingredient: recipe.ingredients[i],
          emojiIngredient: i < widget.recipe.ingredients.length
              ? widget.recipe.ingredients[i]
              : recipe.ingredients[i],
        ),
      ],
    ];
    final stepsSection = <Widget>[];
    var stepNumber = 0;
    for (final step in recipe.steps) {
      if (step.notes == '__header__') {
        stepsSection.add(_SectionTitle(step.instruction));
      } else {
        stepNumber += 1;
        stepsSection.add(_StepCard(step: step, stepNumber: stepNumber, publicationId: publicationId));
      }
    }
    final both = recipe.ingredients.isNotEmpty && recipe.steps.isNotEmpty;
    final twoColumns = desktop && both;
    final servings = int.tryParse(recipe.servings ?? '') ?? 0;
    final publisher = widget.publisher;
    final own = publisher != null && AuthService.instance.currentUser?.id == publisher.id;
    final meta = [
      formatTotalDuration(l10n, recipe.prepTimeMinutes, recipe.cookTimeMinutes),
      if (servings > 0) l10n.countServings(servings),
    ].whereType<String>().join(', ');

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.moreLabel,
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: _onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'translate', enabled: !_isTranslating, child: Text(l10n.translateRecipe)),
              if (publisher != null && !own) ...[
                PopupMenuItem(value: 'report', child: Text(l10n.communityReport)),
                PopupMenuItem(value: 'block', child: Text(l10n.communityBlockPerson(publisher.displayName))),
              ],
            ],
          ),
          const SizedBox(width: Space.sm),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        label: l10n.communitySaveToMine,
        onPressed: () => _showSavePicker(context, ref, widget.recipe, publicationId),
      ),
      body: Responsive.constrainWidth(context, maxWidth: 860, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: Radii.cardAll,
              child: SizedBox(
                height: Responsive.useNavRail(context) ? 320 : 220,
                child: hasImage
                    ? CommunityImage(
                        publicationId: publicationId,
                        imagePath: recipe.imagePath,
                        fit: BoxFit.cover,
                      )
                    : Image.asset('assets/images/recipe_placeholder_normal.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: Space.lg),
            Text(
              recipe.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 28,
                height: 1.15,
                letterSpacing: -0.4,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            if (publisher != null) ...[
              const SizedBox(height: Space.xs),
              CommunityAuthorRow(publisher: publisher),
            ],
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(meta, style: TextStyle(fontSize: 15, height: 1.4, color: c.textTertiary)),
            ],
            if (recipe.description != null && recipe.description!.isNotEmpty) ...[
              const SizedBox(height: Space.md),
              Text(
                recipe.description!,
                style: TextStyle(fontSize: 16, color: c.textSecondary, height: 1.5),
              ),
            ],

            // "I cooked this" (only when we have an id from the server): one
            // tap, updated at once.
            if (recipe.id != null) ...[
              const SizedBox(height: Space.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _CookedToggle(recipeId: recipe.id!, initialCount: recipe.cookCount),
              ),
            ],

            // Only when there is something to say; otherwise it is in the menu.
            if (languageMismatch || _isTranslating || _showTranslated) ...[
              const SizedBox(height: Space.md),
              _CommunityTranslateBar(
                appLanguageCode: appLang,
                languageMismatch: languageMismatch,
                isTranslating: _isTranslating,
                activeTargetLang: _showTranslated ? _translatedLang : null,
                onTranslateToAppLanguage: () => _translateTo(appLang),
                onChooseLanguage: _showTranslateLanguageSheet,
                onShowOriginal: _showOriginal,
              ),
              if (!_isTranslating && !_showTranslated) const TranslateNotice(),
            ],
            const SizedBox(height: Space.lg),
            AllergyBanner(
              recipeId: widget.recipe.id ?? publicationId,
              lines: _allergyLines(widget.recipe),
              linked: widget.linked.whenData((recipes) => [for (final r in recipes) _allergyLines(r)]),
              canTurnOff: false,
            ),
            const SizedBox(height: Space.sm),

            // Desktop: ingredients beside the steps, as on a recipe's own
            // page, instead of one narrow list down a wide window.
            if (twoColumns)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_SectionTitle(l10n.ingredientsTitle), ...ingredientsSection],
                    ),
                  ),
                  const SizedBox(width: Space.xxxl),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_SectionTitle(l10n.instructionsTitle), ...stepsSection],
                    ),
                  ),
                ],
              )
            else ...[
              if (both) ...[
                TouchTabs<bool>(
                  selected: _showSteps,
                  onChanged: (v) => setState(() => _showSteps = v),
                  segments: [
                    TouchSegment(value: false, label: l10n.ingredientsTitle),
                    TouchSegment(value: true, label: l10n.instructionsTitle),
                  ],
                ),
                const SizedBox(height: Space.md),
              ],
              if (!both || !_showSteps) ...ingredientsSection,
              if (!both || _showSteps) ...stepsSection,
            ],

            if (recipe.notes != null && recipe.notes!.isNotEmpty) ...[
              const SizedBox(height: Space.md),
              _SectionTitle(l10n.communityNotes),
              Text(
                recipe.notes!,
                style: TextStyle(fontSize: 16, color: c.textSecondary, height: 1.5),
              ),
            ],
            if (recipe.sourceUrl != null && recipe.sourceUrl!.isNotEmpty) ...[
              const SizedBox(height: Space.lg),
              Text(
                recipe.sourceUrl!,
                style: TextStyle(fontSize: 14, color: c.textTertiary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      )),
    );
  }

  static void _showSavePicker(BuildContext context, WidgetRef ref, CommunityRecipe recipe, String publicationId) {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];

    Responsive.showAdaptiveSheet(
      context,
      isScrollControlled: false,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return SafeArea(child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SheetTitle(l10n.communitySaveRecipeTo(recipe.title)),
            if (cookbooks.isEmpty)
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.communityNoCookbooksYetCreate),
                subtitle: Text(l10n.communityCreateCookbookFirst),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: cookbooks.map((c) => ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 40, height: 40,
                        child: c.imagePath != null && c.imagePath!.isNotEmpty && FileExistsCache.exists(c.imagePath!)
                            ? buildFileImage(c.imagePath!, fit: BoxFit.cover, cacheHeight: 80)
                            : const CookbookPlaceholderImage(width: 40, height: 40),
                      ),
                    ),
                    title: Text(c.name),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await _saveRecipe(context, ref, recipe, c.id, publicationId);
                    },
                  )).toList(),
                ),
              ),
            const SizedBox(height: 16),
          ]),
        ));
      },
    );
  }

  /// Saves the whole recipe through the same writer as a cookbook download:
  /// photos, tags, nutrition, notes, source and its sub-recipes with links.
  static Future<void> _saveRecipe(BuildContext context, WidgetRef ref, CommunityRecipe recipe, String cookbookId, String publicationId) async {
    await saveCommunityRecipeWithFeedback(
      context,
      ref,
      publicationId: publicationId,
      recipeId: recipe.id,
      title: recipe.title,
      cookbookId: cookbookId,
    );
  }
}

/// A heading inside the recipe: a section of the ingredients or steps, or the
/// notes.
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm + 2),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: context.appColors.textPrimary,
              ),
        ),
      );
}

class _IngredientRow extends StatelessWidget {
  final CommunityIngredient ingredient;
  final CommunityIngredient? emojiIngredient;
  const _IngredientRow({required this.ingredient, this.emojiIngredient});

  @override
  Widget build(BuildContext context) {
    // Section header (display-only divider stored with notes == '__header__').
    if (ingredient.notes == '__header__') return _SectionTitle(ingredient.name);

    final c = context.appColors;
    final emojiSource = emojiIngredient ?? ingredient;
    final localizedUnit = (ingredient.unit != null && ingredient.unit!.isNotEmpty)
        ? LocalizedUnits.of(context).localizeUnit(ingredient.unit!)
        : null;
    final amount = [ingredient.amount, localizedUnit]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(' ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(
              IngredientImages.getEmoji(emojiSource.name, unit: emojiSource.unit),
              style: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 17, height: 1.35, color: c.textPrimary),
                children: [
                  if (amount.isNotEmpty)
                    TextSpan(text: '$amount ', style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: ingredient.name),
                  if (ingredient.notes != null && ingredient.notes!.isNotEmpty)
                    TextSpan(text: ', ${ingredient.notes!}', style: TextStyle(color: c.textTertiary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final CommunityStep step;
  final int stepNumber;
  final String publicationId;

  const _StepCard({required this.step, required this.stepNumber, required this.publicationId});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final hasImage = step.imagePath != null && step.imagePath!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            child: Text(
              '$stepNumber',
              style: TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: c.accentText,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step.instruction, style: TextStyle(fontSize: 17, color: c.textPrimary, height: 1.5)),
                if (step.durationMinutes != null) ...[
                  const SizedBox(height: Space.xs),
                  Text(
                    AppLocalizations.of(context)!.communityStepDuration(step.durationMinutes!),
                    style: TextStyle(fontSize: 14, color: c.textTertiary),
                  ),
                ],
                if (hasImage) ...[
                  const SizedBox(height: Space.sm + 2),
                  ClipRRect(
                    borderRadius: Radii.lgAll,
                    child: CommunityImage(
                      publicationId: publicationId,
                      imagePath: step.imagePath,
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════
//  "I COOKED THIS" TOGGLE
// ════════════════════════════════════════════

/// Compact pill-style button that lets the signed-in user mark a
/// community recipe as "cooked", with an optimistic count update so
/// the tap feels instant. Refetches state on mount so the count is
/// fresh even when navigating from a stale list payload. Marking needs
/// an account: signed out, or with a sign-in the server no longer
/// accepts, a tap opens the sign-in sheet and finishes afterwards.
class _CookedToggle extends ConsumerStatefulWidget {
  final String recipeId;
  final int initialCount;

  const _CookedToggle({required this.recipeId, required this.initialCount});

  @override
  ConsumerState<_CookedToggle> createState() => _CookedToggleState();
}

class _CookedToggleState extends ConsumerState<_CookedToggle> {
  late int _count = widget.initialCount;
  bool _cooked = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final state = await CommunityService.instance.getRecipeCookedState(widget.recipeId);
    if (state != null && mounted) {
      setState(() {
        _cooked = state.cooked;
        _count = state.cookCount;
      });
    }
  }

  Future<void> _toggle() async {
    if (_busy) return;
    final desired = !_cooked;

    // The server only counts taps from an account. Signed out, ask to
    // sign in first, then finish the tap.
    await waitForAuthReady(ref);
    if (!mounted) return;
    if (!AuthService.instance.isSignedIn && !await _signIn()) return;

    await _send(desired, retryAfterSignIn: true);
  }

  /// Sends [desired] to the server with an optimistic update. A 401 means
  /// this device's sign-in is no longer accepted: ask to sign in again
  /// and, when [retryAfterSignIn], send the tap once more.
  Future<void> _send(bool desired, {required bool retryAfterSignIn}) async {
    // After a sign-in the reload may show the tap is already done (marked
    // from another device): nothing left to send.
    if (!mounted || _cooked == desired) return;

    // Optimistic update — feels instant, server is just confirming.
    setState(() {
      _busy = true;
      _cooked = desired;
      _count = (desired ? _count + 1 : _count - 1).clamp(0, 1 << 30);
    });

    final result = await CommunityService.instance.setRecipeCooked(widget.recipeId, desired);
    if (!mounted) return;
    final state = result.state;
    if (state != null) {
      setState(() {
        _cooked = state.cooked;
        _count = state.cookCount;
        _busy = false;
      });
      return;
    }

    // Failed — revert.
    setState(() {
      _cooked = !desired;
      _count = (desired ? _count - 1 : _count + 1).clamp(0, 1 << 30);
      _busy = false;
    });
    if (result.sessionExpired && retryAfterSignIn) {
      if (await _signIn(sessionExpired: true)) {
        await _send(desired, retryAfterSignIn: false);
      }
      return;
    }
    AppSnackbar.error(context, AppLocalizations.of(context)!.errorGeneric);
  }

  /// Opens the sign-in sheet. After a sign-in, reloads this account's
  /// state so the button and count are right before the tap goes on.
  /// Resolves to whether the user is signed in and still on this page.
  Future<bool> _signIn({bool sessionExpired = false}) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      // The server already rejected this sign-in; clear it so the sheet
      // starts clean instead of reporting the user as signed in.
      if (sessionExpired) await ref.read(authProvider.notifier).signOut();
      if (!mounted) return false;
      final ok = await promptSignIn(context, ref,
          message: l10n.communitySignInToMarkCooked, icon: Icons.local_fire_department);
      if (!ok || !mounted) return false;
      await _loadState();
      return mounted;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final fg = _cooked ? c.accentText : c.textPrimary;
    return Semantics(
      button: true,
      selected: _cooked,
      child: Material(
        color: _cooked ? c.selectedFill : c.fill,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: _toggle,
          customBorder: const StadiumBorder(),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _cooked ? Icons.local_fire_department : Icons.local_fire_department_outlined,
                  size: 18,
                  color: fg,
                ),
                const SizedBox(width: Space.sm),
                Flexible(
                  child: Text(
                    _cooked ? l10n.communityICookedThisActive : l10n.communityICookedThis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: fg),
                  ),
                ),
                if (_count > 0) ...[
                  const SizedBox(width: Space.sm),
                  Text(MaterialLocalizations.of(context).formatDecimal(_count), style: TextStyle(fontSize: 14, color: c.textTertiary)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline translate bar on read-only Community recipe previews.
class _CommunityTranslateBar extends StatelessWidget {
  final String appLanguageCode;
  final bool languageMismatch;
  final bool isTranslating;
  final String? activeTargetLang;
  final VoidCallback onTranslateToAppLanguage;
  final VoidCallback onChooseLanguage;
  final VoidCallback onShowOriginal;

  const _CommunityTranslateBar({
    required this.appLanguageCode,
    required this.languageMismatch,
    required this.isTranslating,
    required this.activeTargetLang,
    required this.onTranslateToAppLanguage,
    required this.onChooseLanguage,
    required this.onShowOriginal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final appLangName =
        translationLanguageForCode(appLanguageCode)?.nativeName ??
            appLanguageCode.toUpperCase();
    final highlighted =
        isTranslating || activeTargetLang != null || languageMismatch;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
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
          : activeTargetLang != null
              ? Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LanguageFlag(activeTargetLang, width: 22),
                        const SizedBox(width: 8),
                        Text(
                          l10n.translatedToLanguage(
                            translationLanguageForCode(activeTargetLang)
                                    ?.nativeName ??
                                activeTargetLang!.toUpperCase(),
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
