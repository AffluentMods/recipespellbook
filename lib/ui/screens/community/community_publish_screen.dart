import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../database/database.dart';
import '../../../database/daos/tags_dao.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../services/community_photo_uploader.dart';
import '../../../services/community_publish_pipeline.dart';
import '../../../services/community_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../../utils/platform_utils.dart' show supportsFirebaseMessaging;
import '../../../utils/responsive_utils.dart';
import '../../widgets/community_tag_picker.dart';
import '../../widgets/sub_recipe_selection_sheet.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/native_file_image.dart';
import '../../../utils/friendly_error.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_image.dart' show FileExistsCache;

// ════════════════════════════════════════════
//  PUBLISH SCREEN — Select cookbook → Configure → Publish
// ════════════════════════════════════════════

class CommunityPublishScreen extends ConsumerStatefulWidget {
  /// When non-null, the publish flow runs in single-recipe mode: the
  /// cookbook picker is skipped, the recipe is loaded by ID, and the
  /// resulting publication is created with kind='recipe'.
  final String? singleRecipeId;

  /// When non-null, the flow runs in *republish* mode: the user picks
  /// a cookbook (or had a single recipe selected) and on submit we
  /// call PUT /community/:id/recipes instead of POST /community.
  /// Stats stay intact; only recipe content changes.
  final String? republishPublicationId;

  /// When republishing a *cookbook* whose source is known, the cookbook
  /// to pre-select (skips the picker). Ignored unless
  /// [republishPublicationId] is also set.
  final String? republishCookbookId;

  /// A cookbook to start a new publish on (skips the picker), as when
  /// publishing from the cookbook's own menu.
  final String? cookbookId;

  const CommunityPublishScreen({
    super.key,
    this.singleRecipeId,
    this.republishPublicationId,
    this.republishCookbookId,
    this.cookbookId,
  });

  @override
  ConsumerState<CommunityPublishScreen> createState() => _CommunityPublishScreenState();
}

class _CommunityPublishScreenState extends ConsumerState<CommunityPublishScreen> {
  // Step 1: selected cookbook, Step 2: configure, Step 3: publishing.
  // Single-recipe mode skips Step 1.
  int _step = 1;
  Cookbook? _selectedCookbook;
  int _recipeCount = 0;
  // Set when widget.singleRecipeId is provided. Loaded in initState.
  Recipe? _singleRecipe;

  // Step 2 fields
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  List<String> _selectedTags = [];
  bool _includeImages = true;
  // The person's own notes on each recipe stay private unless they say so.
  bool _includeNotes = false;

  // Step 3 state
  bool _isPublishing = false;
  // The publish that is running. Cancel marks only this token, and every
  // run checks its own, so an older run can never publish after a cancel.
  PublishRunToken? _run;
  // What the last run was publishing, kept for "Retry failed photos".
  PreparedPublish? _prepared;
  // With an update: the title, description and tags to save with it (null
  // when the person left them as they were).
  PublicationDetails? _details;

  // Republish mode: the publication as it is now. Its title, description
  // and tags fill the form; edits to them are saved with the update.
  MyPublication? _publication;
  bool _publicationFailed = false;

  bool get _isSingleRecipeMode => widget.singleRecipeId != null;
  bool get _isRepublish => widget.republishPublicationId != null;

  /// In republish mode the title, description and tags can only be edited
  /// once the publication's own are known.
  bool get _detailsEditable => !_isRepublish || _publication != null;

  @override
  void initState() {
    super.initState();
    if (_isRepublish) _loadPublication();
    if (_isSingleRecipeMode) {
      // Load the recipe and jump straight to step 2.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final recipe = await ref.read(recipeDaoProvider).getRecipeById(widget.singleRecipeId!);
        if (!mounted) return;
        if (recipe == null) {
          AppSnackbar.error(context, AppLocalizations.of(context)!.errorGeneric);
          Navigator.pop(context);
          return;
        }
        setState(() {
          _singleRecipe = recipe;
          _recipeCount = 1; // single-recipe mode — summary would show 0 otherwise
          _titleController.text = recipe.title;
          _descController.text = recipe.description ?? '';
          _applyPublication();
          _step = 2;
        });
      });
    } else if ((widget.cookbookId ?? widget.republishCookbookId) != null) {
      // Republishing a cookbook with a known source — pre-select it so
      // the user doesn't re-pick (and can't pick the wrong one). If the
      // cookbook was deleted since publishing, silently fall back to the
      // picker (we just stay on step 1).
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final cb = await ref.read(cookbookDaoProvider).getCookbookById((widget.cookbookId ?? widget.republishCookbookId)!);
        if (!mounted || cb == null) return;
        _selectCookbook(cb);
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  /// Republish mode: the publication's title, description and tags, and
  /// the photos and notes choices it was last published with.
  Future<void> _loadPublication() async {
    final id = widget.republishPublicationId!;
    final snapshot = await PublishSnapshot.lookup(id);
    final pubs = await CommunityService.instance.fetchMyPublications();
    if (!mounted) return;
    final pub = pubs?.where((p) => p.id == id).firstOrNull;
    setState(() {
      _publication = pub;
      _publicationFailed = pub == null;
      // One from before snapshots has photos only if the server counts some.
      _includeImages = snapshot?.includeImages ?? (pub == null ? _includeImages : pub.imageCount > 0);
      _includeNotes = snapshot?.includeNotes ?? false;
      _applyPublication();
    });
  }

  /// Puts the publication's own title, description and tags in the form
  /// (they are what the update keeps unless the person edits them).
  void _applyPublication() {
    final pub = _publication;
    if (pub == null) return;
    _titleController.text = pub.title;
    _descController.text = pub.description ?? '';
    _selectedTags = _tagList(pub.tags);
  }

  static List<String> _tagList(String? tags) =>
      tags?.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList() ?? <String>[];

  /// What the person changed about the publication's title, description
  /// and tags, or null when nothing (or when they could not be loaded).
  PublicationDetails? _editedDetails() {
    final pub = _publication;
    if (pub == null) return null;
    final title = _titleController.text.trim();
    final description = _descController.text.trim();
    final tags = _selectedTags.join(',');
    final unchanged = title == pub.title.trim() &&
        description == (pub.description ?? '').trim() &&
        tags == _tagList(pub.tags).join(',');
    if (unchanged || title.isEmpty) return null;
    return PublicationDetails(title: title, description: description, tags: tags);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);

    if (!auth.isSignedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.communityPublishCookbook)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.login, size: 48, color: theme.colorScheme.outline),
                const SizedBox(height: 16),
                Text(l10n.communitySignInToPublish, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(l10n.communitySignInToPublishMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.outline)),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.push('/settings'),
                  child: Text(l10n.communityGoToSettings),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: true,
      child: Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        centerTitle: false,
        titleSpacing: 0,
        title: TouchPageTitle(_isSingleRecipeMode ? l10n.publishSingleRecipeTitle : l10n.communityPublishCookbook),
        // Back: only show if we can return to step 1 (NOT in single-recipe mode).
        leading: _step > 1 && !_isPublishing && !_isSingleRecipeMode
            ? IconButton(icon: const Icon(Icons.arrow_back), tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => setState(() => _step = 1))
            : null,
      ),
      body: Responsive.constrainWidth(context, maxWidth: Responsive.isDesktopLayout(context) ? Responsive.kReadingMaxWidth : null, child: _step == 1
          // A single recipe skips this step; it is only here while it loads.
          ? (_isSingleRecipeMode
              ? const Center(child: CircularProgressIndicator())
              : _buildStep1CookbookSelection(theme, l10n))
          : _step == 2
          ? _buildStep2Configure(theme, l10n)
          : _buildStep3Publishing(theme, l10n)),
    ));
  }

  /// Where you are and what to do, in one line: "Step 1 of 3. Pick a
  /// cookbook to share." A single recipe has no cookbook step, so it is two.
  Widget _stepLine(AppLocalizations l10n, String what) {
    final total = _isSingleRecipeMode ? 2 : 3;
    final current = _isSingleRecipeMode ? (_step - 1).clamp(1, 2) : _step;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Text(
        '${l10n.communityPublishStep(current, total)} $what',
        style: TextStyle(fontSize: 16, height: 1.4, color: context.appColors.textSecondary),
      ),
    );
  }

  // ── Step 1: Select cookbook ──

  Widget _buildStep1CookbookSelection(ThemeData theme, AppLocalizations l10n) {
    final cookbooksAsync = ref.watch(cookbooksProvider);

    return cookbooksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(friendlyError(l10n, e, what: l10n.errorLoadFailed))),
      data: (cookbooks) {
        if (cookbooks.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_outlined, size: 48, color: theme.colorScheme.outline),
                const SizedBox(height: 16),
                Text(l10n.communityNoCookbooksToPublish, style: theme.textTheme.titleMedium),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xxxl),
          children: [
            _stepLine(l10n, l10n.communityPublishPick),

            // Active upload warning
            ValueListenableBuilder<PublishProgress?>(
              valueListenable: publishProgressNotifier,
              builder: (ctx, progress, _) {
                if (progress != null && (progress.status == 'uploading' || progress.status == 'publishing')) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(
                          l10n.communityPublishUploadInProgress(progress.uploadedImages, progress.totalImages),
                          style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
                        )),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            _CookbookChoices(
              cookbooks: cookbooks,
              onSelect: _selectCookbook,
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectCookbook(Cookbook cookbook) async {
    final l10n = AppLocalizations.of(context)!;
    final count = await ref.read(recipeDaoProvider).getRecipeCountForCookbook(cookbook.id);

    if (count < kMinPublishRecipes) {
      if (mounted) AppSnackbar.error(context, l10n.communityNeedMinRecipes(count));
      return;
    }

    _titleController.text = cookbook.name;
    _descController.text = cookbook.description ?? '';
    // An update keeps the publication's own title, description and tags.
    _applyPublication();

    setState(() {
      _selectedCookbook = cookbook;
      _recipeCount = count;
      _step = 2;
    });
  }

  // ── Step 2: Configure ──

  Widget _buildStep2Configure(ThemeData theme, AppLocalizations l10n) {
    final editable = _detailsEditable;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xxxl),
      children: [
        _stepLine(l10n, l10n.communityPublishCheck),

        // An update whose publication could not be loaded keeps its title,
        // description and tags as they are.
        if (_isRepublish && _publicationFailed) ...[
          Text(
            l10n.communityRepublishDetailsUnavailable,
            style: TextStyle(fontSize: 13, color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 12),
        ],

        // Title
        LabeledField(
          label: l10n.communityPublishTitle,
          child: TextField(
            controller: _titleController,
            enabled: editable,
            decoration: InputDecoration(hintText: l10n.communityPublishTitleHint),
          ),
        ),

        const SizedBox(height: 16),

        // Description
        LabeledField(
          label: l10n.communityPublishDescription,
          child: TextField(
            controller: _descController,
            enabled: editable,
            minLines: 3,
            maxLines: 6,
            maxLength: 2000,
            decoration: InputDecoration(hintText: l10n.communityPublishDescriptionHint),
          ),
        ),

        const SizedBox(height: 16),

        // Tags
        Text(
          l10n.communityPublishTags,
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: context.appColors.textSecondary),
        ),
        const SizedBox(height: 8),
        IgnorePointer(
          ignoring: !editable,
          child: Opacity(
            opacity: editable ? 1 : 0.5,
            child: CommunityTagPicker(
              selectedTags: _selectedTags,
              onChanged: (tags) => setState(() => _selectedTags = tags),
            ),
          ),
        ),

        const SizedBox(height: 16),

        TouchGroup(
          margin: EdgeInsets.zero,
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg),
              title: Text(l10n.communityPublishIncludeImages, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              subtitle: Text(
                l10n.communityPublishIncludeImagesSubtitle,
                style: TextStyle(fontSize: 14, color: context.appColors.textTertiary),
              ),
              value: _includeImages,
              onChanged: (v) => setState(() => _includeImages = v),
            ),
            // Off unless the person turns it on.
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg),
              title: Text(l10n.communityPublishIncludeNotes, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              subtitle: Text(
                l10n.communityPublishIncludeNotesSubtitle,
                style: TextStyle(fontSize: 14, color: context.appColors.textTertiary),
              ),
              value: _includeNotes,
              onChanged: (v) => setState(() => _includeNotes = v),
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        Text(
          '${l10n.countRecipes(_recipeCount)}. ${l10n.communityPublishSnapshot}',
          style: TextStyle(fontSize: 15, height: 1.45, color: context.appColors.textSecondary),
        ),
        const SizedBox(height: Space.xl),
        FilledButton(
          onPressed: _isPublishing ? null : _startPublish,
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            maximumSize: Size.infinite,
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          child: Text(l10n.communityPublish),
        ),
      ],
    );
  }

  // ── Step 3: Publishing (progress) ──

  Widget _buildStep3Publishing(ThemeData theme, AppLocalizations l10n) {
    // Once it is out, offer download notifications (push is mobile only).
    final offerNotifications = supportsFirebaseMessaging &&
        !ref.watch(notificationPrefsProvider).communityUpdates;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ValueListenableBuilder<PublishProgress?>(
          valueListenable: publishProgressNotifier,
          builder: (ctx, progress, _) {
            final status = progress?.status ?? 'preparing';
            final rejected = progress?.rejectedRecipes ?? const <String>[];
            final unsupported = progress?.unsupportedRecipes ?? const <String>[];
            final failed = progress?.failedRecipes ?? const <String>[];
            final waitSeconds = progress?.waitSeconds ?? 0;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status == 'done') ...[
                  // Held for a look first: "Published!" would not be true.
                  Icon(progress!.underReview ? Icons.hourglass_top_rounded : Icons.check_circle,
                      size: 64, color: theme.accentText),
                  const SizedBox(height: 16),
                  Text(
                    progress.underReview ? l10n.communityStatusUnderReview : l10n.communityPublishDone,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  if (progress.underReview) ...[
                    const SizedBox(height: 8),
                    Text(
                      _isRepublish ? l10n.communityUpdateUnderReview : l10n.communityPublishUnderReview,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (rejected.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.communityPublishPhotosRejected(progress.skippedImages),
                      style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    _RecipeTitleList(titles: rejected),
                  ],
                  if (unsupported.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.communityPublishPhotosUnsupported,
                      style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    _RecipeTitleList(titles: unsupported),
                  ],
                  if (progress.droppedPhotos > 0) ...[
                    // Photos the server did not keep: sent again with the
                    // next update.
                    const SizedBox(height: 12),
                    Text(
                      l10n.communityPublishPhotosDropped(progress.droppedPhotos),
                      style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    _RecipeTitleList(titles: progress.droppedRecipes),
                  ],
                  if (offerNotifications) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _turnOnDownloadNotifications,
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: Text(l10n.notifDownloadsOffer),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(onPressed: () => context.pop(), child: Text(l10n.actionDone)),
                ] else if (status == 'error' && failed.isNotEmpty) ...[
                  // Photos that did not upload: nothing was published, and
                  // a retry only sends what is not on the server yet.
                  Icon(Icons.cloud_off_outlined, size: 64, color: theme.colorScheme.error),
                  const SizedBox(height: 16),
                  Text(l10n.communityPublishPhotosFailedTitle,
                      style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(l10n.communityPublishPhotosFailedBody,
                      style: TextStyle(color: theme.colorScheme.outline), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  _RecipeTitleList(titles: failed),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _prepared == null ? null : () => _runPublish(_prepared!),
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.communityRetryFailedPhotos),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: () => setState(() { _step = 2; _isPublishing = false; }), child: Text(l10n.communityPublishTryAgain)),
                ] else if (status == 'error') ...[
                  Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                  const SizedBox(height: 16),
                  Text(l10n.communityPublishFailed, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(progress?.errorMessage ?? l10n.communityUnknownError,
                      style: TextStyle(color: theme.colorScheme.error), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: () => setState(() { _step = 2; _isPublishing = false; }), child: Text(l10n.communityPublishTryAgain)),
                ] else ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Text(
                    status == 'preparing'
                        ? l10n.communityPublishPreparing
                        : status == 'uploading'
                        ? l10n.communityPublishUploading(progress?.uploadedImages ?? 0, progress?.totalImages ?? 0)
                        : l10n.communityPublishPublishing,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (status == 'uploading' && (progress?.totalImages ?? 0) > 0) ...[
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: (progress?.uploadedImages ?? 0) / (progress?.totalImages ?? 1),
                    ),
                    const SizedBox(height: 8),
                    if (waitSeconds > 0)
                      Text(
                        l10n.communityPublishRateLimitWait(waitSeconds),
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.outline),
                        textAlign: TextAlign.center,
                      ),
                    if ((progress?.skippedImages ?? 0) > 0)
                      Text(
                        l10n.communityPublishRejected(progress!.skippedImages),
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.error),
                      ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    l10n.communityPublishBackground,
                    style: TextStyle(fontSize: 12, color: theme.colorScheme.outline),
                    textAlign: TextAlign.center,
                  ),
                  if (status == 'uploading' && _run != null) ...[
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: () {
                        _run?.cancel();
                        setState(() {
                          _run = null;
                          _isPublishing = false;
                        });
                        publishProgressNotifier.value = PublishProgress(
                          status: 'error',
                          errorMessage: l10n.communityUploadCancelled,
                        );
                        AppSnackbar.info(context, l10n.communityUploadCancelled);
                      },
                      icon: const Icon(Icons.cancel_outlined),
                      label: Text(l10n.communityCancelUpload),
                      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                    ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  /// Asked only when the user taps the offer: the system prompt (Android 13+,
  /// iOS) then registers this device for download notifications.
  Future<void> _turnOnDownloadNotifications() async {
    final l10n = AppLocalizations.of(context)!;
    var result = NotificationSwitch.unavailable;
    try {
      result = await ref.read(notificationPrefsProvider.notifier).setCommunityUpdates(true);
    } catch (e) {
      debugPrint('[Publish] Could not turn on notifications: $e');
    }
    if (!mounted) return;
    final message = notificationSwitchMessage(l10n, result);
    if (message == null) {
      AppSnackbar.success(context, l10n.notifDownloadsOn);
    } else {
      AppSnackbar.info(context, message);
    }
  }

  CommunityPublishPipeline _pipeline() => CommunityPublishPipeline(
        recipeDao: ref.read(recipeDaoProvider),
        tagsDao: TagsDao(ref.read(databaseProvider)),
      );

  Future<void> _startPublish() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    publishProgressNotifier.value = const PublishProgress(status: 'preparing');

    final recipeDao = ref.read(recipeDaoProvider);
    final pipeline = _pipeline();
    var recipes = _isSingleRecipeMode
        ? <Recipe>[_singleRecipe!]
        : await recipeDao.getRecipesForCookbook(_selectedCookbook!.id);

    // ── Cross-cookbook sub-recipe detection ──
    // Find any sub-recipes that live in OTHER cookbooks. Without including
    // them, those links will break in the published version.
    // (Skipped in single-recipe mode — sub-recipe handling there is too
    // confusing for the streamlined UX. The recipe gets published with
    // any cross-cookbook links broken; user can re-publish as a cookbook
    // if they need full link integrity.)
    final externalSubRecipeIds = _isSingleRecipeMode
        ? <String>{}
        : await pipeline.externalSubRecipeIds(recipes);
    // The ones the person kept, remembered for later updates.
    final includedExternalIds = <String>[];

    // If there are cross-cookbook sub-recipes, ask the user which to include
    if (externalSubRecipeIds.isNotEmpty && mounted) {
      final selection = await showSubRecipeSelectionSheetMulti(
        context: context,
        ref: ref,
        // Use the cookbook's recipes as the "parents" — the sheet will surface
        // their cross-cookbook sub-recipes as the unchecked-by-default extras.
        parentRecipeIds: recipes.map((r) => r.id).toList(),
        action: SubRecipeAction.publish,
      );
      if (selection == null || !selection.confirmed) {
        // User cancelled — abort publish
        return;
      }

      // Add any external sub-recipes the user kept selected to the publish list.
      // Recipes already in the cookbook are always included regardless.
      final extrasToInclude = <Recipe>[];
      for (final extId in externalSubRecipeIds) {
        if (selection.selectedIds.contains(extId)) {
          final extRecipe = await recipeDao.getRecipeById(extId);
          if (extRecipe != null) {
            extrasToInclude.add(extRecipe);
            includedExternalIds.add(extId);
          }
        }
      }
      if (extrasToInclude.isNotEmpty) {
        recipes = [...recipes, ...extrasToInclude];
      }
    }

    if (!mounted) return;
    setState(() { _isPublishing = true; _step = 3; });

    // An update saves what the person changed of the title, description and
    // tags; the rest of the form only shapes a new publication.
    _details = _isRepublish ? _editedDetails() : null;

    final PreparedPublish job;
    try {
      job = await pipeline.prepare(
        recipes: recipes,
        title: title,
        description: _descController.text.trim(),
        tags: _selectedTags,
        includeImages: _includeImages,
        includeNotes: _includeNotes,
        kind: _isSingleRecipeMode ? 'recipe' : 'cookbook',
        sourceId: _isSingleRecipeMode ? _singleRecipe!.id : _selectedCookbook!.id,
        // For cookbook mode use the cookbook cover; for single-recipe mode
        // the recipe's own image.
        coverPath: _isSingleRecipeMode ? _singleRecipe!.imagePath : _selectedCookbook!.imagePath,
        coverCloudPath: _isSingleRecipeMode ? null : _selectedCookbook!.imageServerPath,
        sourceName: _isSingleRecipeMode ? null : _selectedCookbook!.name,
        externalRecipeIds: externalSubRecipeIds.toList(),
        includedExternalIds: includedExternalIds,
      );
      // Auto-suggested (or trimmed to 5) tags show if the person goes back.
      // An update keeps the publication's own tags in the form.
      if (!_isRepublish) _selectedTags = job.tagList;
    } catch (e) {
      publishProgressNotifier.value = PublishProgress(status: 'error', errorMessage: friendlyError(l10n, e));
      return;
    }

    _prepared = job;
    await _runPublish(job);
  }

  /// Uploads [job]'s photos (skipping ones already on the server) and
  /// publishes. Runs again as-is for "Retry failed photos".
  Future<void> _runPublish(PreparedPublish job) async {
    final l10n = AppLocalizations.of(context)!;
    _run?.cancel();
    final run = PublishRunToken();
    _run = run;

    if (mounted) setState(() { _isPublishing = true; _step = 3; });

    final result = await _pipeline().run(
      job,
      token: run,
      l10n: l10n,
      republishPublicationId: widget.republishPublicationId,
      details: _details,
      publishedTitle: _publication?.title,
      onProgress: (p) {
        if (identical(_run, run)) publishProgressNotifier.value = p;
      },
    );
    if (!result.success || !mounted) return;

    if (_isRepublish && !result.detailsSaved) {
      AppSnackbar.warning(context, l10n.communityRepublishDetailsNotSaved);
    } else if (_isRepublish && result.status != 'pending_review') {
      AppSnackbar.success(context, l10n.communityRepublishSuccess);
    }
    // One that is under review says so on the page itself.
  }
}

/// A short scrollable list of recipe titles on the result screen.
class _RecipeTitleList extends StatelessWidget {
  final List<String> titles;
  const _RecipeTitleList({required this.titles});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 180),
      child: SingleChildScrollView(
        child: Column(
          children: [
            for (final t in titles)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(t, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  SUB-WIDGETS
// ════════════════════════════════════════════

/// The cookbooks that can be shared, then the ones that still need recipes
/// with the way to add them.
class _CookbookChoices extends ConsumerStatefulWidget {
  final List<Cookbook> cookbooks;
  final ValueChanged<Cookbook> onSelect;

  const _CookbookChoices({required this.cookbooks, required this.onSelect});

  @override
  ConsumerState<_CookbookChoices> createState() => _CookbookChoicesState();
}

class _CookbookChoicesState extends ConsumerState<_CookbookChoices> {
  Map<String, int>? _counts;

  @override
  void initState() {
    super.initState();
    _count();
  }

  @override
  void didUpdateWidget(covariant _CookbookChoices oldWidget) {
    super.didUpdateWidget(oldWidget);
    _count();
  }

  Future<void> _count() async {
    final dao = ref.read(recipeDaoProvider);
    final counts = {
      for (final cb in widget.cookbooks) cb.id: await dao.getRecipeCountForCookbook(cb.id),
    };
    if (mounted) setState(() => _counts = counts);
  }

  @override
  Widget build(BuildContext context) {
    final counts = _counts;
    if (counts == null) {
      return const Padding(
        padding: EdgeInsets.all(Space.xxxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    int countOf(Cookbook cb) => counts[cb.id] ?? 0;
    final ready = [for (final cb in widget.cookbooks) if (countOf(cb) >= kMinPublishRecipes) cb];
    final short = [for (final cb in widget.cookbooks) if (countOf(cb) < kMinPublishRecipes) cb];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ready.isNotEmpty)
          TouchGroup(
            margin: EdgeInsets.zero,
            children: [
              for (final cb in ready)
                _CookbookRow(
                  cookbook: cb,
                  subtitle: l10n.communityReadyToPublish(l10n.countRecipes(countOf(cb))),
                  onTap: () => widget.onSelect(cb),
                  trailing: Icon(Icons.chevron_right_rounded, size: 20, color: c.textTertiary),
                ),
            ],
          ),
        if (short.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(top: ready.isEmpty ? 0 : Space.xxl),
            child: Text(
              l10n.communityNeedsMore,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: Space.md),
            child: Text(
              l10n.communityNeedsMoreHint(kMinPublishRecipes),
              style: TextStyle(fontSize: 15, color: c.textTertiary),
            ),
          ),
          TouchGroup(
            margin: EdgeInsets.zero,
            children: [
              for (final cb in short)
                _CookbookRow(
                  cookbook: cb,
                  subtitle: l10n.countRecipes(countOf(cb)),
                  trailing: TextButton(
                    onPressed: () async {
                      await context.push('/cookbook/${cb.id}/new-recipe');
                      if (mounted) await _count();
                    },
                    child: Text(l10n.communityAddMore(kMinPublishRecipes - countOf(cb))),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: Space.lg),
        Text(
          l10n.communityPublishSnapshot,
          style: TextStyle(fontSize: 15, height: 1.45, color: c.textTertiary),
        ),
      ],
    );
  }
}

class _CookbookRow extends StatelessWidget {
  final Cookbook cookbook;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _CookbookRow({required this.cookbook, required this.subtitle, required this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final path = cookbook.imagePath;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: Radii.lgAll,
              child: SizedBox(
                width: 56,
                height: 56,
                child: path != null && path.isNotEmpty && FileExistsCache.exists(path)
                    ? buildFileImage(path, fit: BoxFit.cover, cacheHeight: 170)
                    : const CookbookPlaceholderImage(width: 56, height: 56),
              ),
            ),
            const SizedBox(width: Space.md + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cookbook.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w600, color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 14, height: 1.3, color: c.textTertiary)),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            trailing,
          ],
        ),
      ),
    );
  }
}
