import 'package:drift/drift.dart' as drift;
import '../../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../../../utils/native_file_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utils/platform_utils.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

import '../../../database/database.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/navigation_guard_provider.dart';
import '../../../services/bulk_nutrition_service.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/friendly_error.dart';
import '../../shell/shell_navigation.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/bulk_nutrition_sheet.dart';
import '../../widgets/cookbook_pdf_sheet.dart';
import '../../widgets/leave_cookbook_dialog.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
// TODO: Kitchen Buddy hidden for now
// import '../../widgets/kitchen_buddy/kitchen_buddy_integration.dart';

class CookbookEditScreen extends ConsumerStatefulWidget {
  final String? cookbookId; // null for new cookbook

  const CookbookEditScreen({super.key, this.cookbookId});

  @override
  ConsumerState<CookbookEditScreen> createState() => _CookbookEditScreenState();
}

class _CookbookEditScreenState extends ConsumerState<CookbookEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _imagePath;
  bool _isLoading = true;
  bool _isSaving = false;
  Cookbook? _cookbook;
  // Set once a new cookbook is stored, so another Save updates it instead of
  // creating a duplicate.
  String? _createdId;

  bool get _isEditing => widget.cookbookId != null && widget.cookbookId != 'new';

  /// The form as it was opened, to tell whether anything has changed.
  (String, String, String?) _opened = ('', '', null);
  bool _leaving = false;

  /// Our published discard guard (see initState).
  DiscardGuard? _registeredGuard;

  (String, String, String?) get _form =>
      (_nameController.text.trim(), _descriptionController.text.trim(), _imagePath);

  @override
  void initState() {
    super.initState();
    _loadCookbook();
    // The sidebar, the rail and shortcuts replace this page without popping
    // it, so they ask through this guard. The recipe editor does the same.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _registeredGuard = _confirmDiscardIfNeeded;
      ref.read(unsavedEditorGuardProvider.notifier).state = _registeredGuard;
    });
  }

  /// True when it is safe to leave: nothing changed, or the user chose Discard.
  Future<bool> _confirmDiscardIfNeeded() async {
    if (!mounted || _isLoading || _isSaving || _form == _opened) return true;
    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.unsavedKeepEditing),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.unsavedDiscard),
          ),
        ],
      ),
    );
    return discard == true;
  }

  @override
  void dispose() {
    // A provider cannot be written while the router builds. A guard left behind
    // is harmless: it answers true once this page is gone.
    if (_registeredGuard != null) {
      final phase = SchedulerBinding.instance.schedulerPhase;
      if (phase == SchedulerPhase.idle || phase == SchedulerPhase.postFrameCallbacks) {
        final notifier = ref.read(unsavedEditorGuardProvider.notifier);
        if (notifier.state == _registeredGuard) notifier.state = null;
      }
    }
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCookbook() async {
    if (_isEditing) {
      final dao = ref.read(cookbookDaoProvider);
      _cookbook = await dao.getCookbookById(widget.cookbookId!);
      if (!mounted) return;

      if (_cookbook != null) {
        _nameController.text = _cookbook!.name;
        _descriptionController.text = _cookbook!.description ?? '';
        _imagePath = _cookbook!.imagePath;
      }
    }

    _opened = _form;
    setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context)!;
    final source = await Responsive.showAdaptiveSheet<ImageSource>(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (supportsCamera)
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(l10n.takePhoto),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            if (_imagePath != null)
              ListTile(
                leading: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                title: Text(l10n.removeImage, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _imagePath = null);
                },
              ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picker = ImagePicker();
    final image = await picker.pickImage(source: source, maxWidth: 1200, maxHeight: 1200);
    if (image == null) return;

    // Copy to app directory
    final dir = await getApplicationDocumentsDirectory();
    final filename = 'cookbook_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final newPath = p.join(dir.path, 'images', filename);

    await Directory(p.dirname(newPath)).create(recursive: true);
    await File(image.path).copy(newPath);

    if (!mounted) return;
    setState(() => _imagePath = newPath);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final dao = ref.read(cookbookDaoProvider);
      final existingId = _isEditing ? widget.cookbookId! : _createdId;

      if (existingId != null) {
        await dao.updateCookbook(
          existingId,
          _nameController.text.trim(),
          _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          _imagePath,
        );
      } else {
        final id = 'cookbook_${DateTime.now().millisecondsSinceEpoch}';
        await dao.insertCookbook(CookbooksCompanion.insert(
          id: id,
          name: _nameController.text.trim(),
          description: drift.Value(_descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim()),
          imagePath: drift.Value(_imagePath),
        ));
        _createdId = id;
        // TODO: Kitchen Buddy hidden for now
        // KitchenBuddyIntegration.onCookbookPublished(ref);
      }

      // Return true to indicate success. Opened with `go` (the sidebar's New
      // cookbook) there is nothing to pop: show the cookbooks instead. Save
      // stays disabled while the page leaves.
      if (mounted) popOrGo(context, '/cookbooks', true);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        AppSnackbar.error(context, friendlyError(AppLocalizations.of(context)!, e, what: AppLocalizations.of(context)!.errorSaveFailed));
      }
    }
  }

  Future<void> _delete() async {
    if (!_isEditing) return;
    // Someone else's cookbook is left, never deleted.
    final cookbook = _cookbook;
    if (cookbook != null && isSharedInCookbook(cookbook)) {
      if (await confirmLeaveCookbook(context, ref, cookbook) && mounted) popOrGo(context, '/cookbooks', true);
      return;
    }
    // Check if this is the only cookbook
    final dao = ref.read(cookbookDaoProvider);
    final cookbooks = await dao.getAllCookbooks();

    if (cookbooks.length <= 1) {
      AppSnackbar.warning(context, AppLocalizations.of(context)!.cookbookCannotDelete);
      return;
    }

    // Check if cookbook has recipes
    final recipeCount = await ref.read(recipeDaoProvider).getRecipeCountForCookbook(widget.cookbookId!);

    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.warning, color: Theme.of(context).colorScheme.error),
        title: Text(l10n.cookbookDelete),
        content: Text(
          recipeCount > 0
              ? l10n.cookbookDeleteWithRecipes(recipeCount, _cookbook?.name ?? '')
              : l10n.cookbookDeleteConfirmNamed(_cookbook?.name ?? ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Selects (and remembers) another cookbook when this one was the
      // selected one; new recipes went into the deleted one before.
      await deleteCookbookAndMoveOn(ref.read, widget.cookbookId!);
      if (mounted) {
        popOrGo(context, '/cookbooks', true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEditing ? l10n.editCookbook : l10n.newCookbook)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final c = context.appColors;
    return PopScope(
      // Always asked at press time: typing in a field does not rebuild the page.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _leaving) return;
        _leaving = true;
        final leave = await _confirmDiscardIfNeeded();
        _leaving = false;
        if (leave && context.mounted) popOrGo(context, '/cookbooks');
      },
      child: Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        centerTitle: false,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        title: TouchPageTitle(_isEditing ? l10n.editCookbook : l10n.newCookbook),
        actions: [
          FilledButton(
            onPressed: _isSaving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 28),
              shape: const StadiumBorder(),
            ),
            child: _isSaving
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: c.onAccent),
                  )
                : Text(l10n.actionSave),
          ),
          const SizedBox(width: Space.xl),
        ],
      ),
      body: Form(
        key: _formKey,
        // A form-width column on desktop instead of fields across the window.
        child: Responsive.constrainScrollable(
          maxWidth: Responsive.desktopCap(context, Responsive.settingsListMaxWidth),
          minHorizontal: 0,
          builder: (_, pad) => ListView(
            padding: pad + const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xxxl),
            children: [
              // Cover image
              Material(
                color: c.fill,
                borderRadius: Radii.cardAll,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _pickImage,
                  child: SizedBox(
                    height: 200,
                    child: _imagePath == null
                        ? _imagePlaceholder(theme, l10n)
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              buildFileImage(
                                _imagePath!,
                                fit: BoxFit.cover,
                                errorWidget: _imagePlaceholder(theme, l10n),
                              ),
                              PositionedDirectional(
                                start: Space.md,
                                bottom: Space.md,
                                child: QuietPill(
                                  icon: Icons.photo_camera_outlined,
                                  label: l10n.editChangeCover,
                                  onPressed: _pickImage,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: Space.xl),
              LabeledField(
                label: l10n.cookbookNameLabel,
                child: TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(hintText: l10n.cookbookNameHint),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? l10n.cookbookNameRequired : null,
                ),
              ),
              const SizedBox(height: Space.lg),
              LabeledField(
                label: l10n.cookbookDescriptionLabel,
                child: TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(hintText: l10n.cookbookDescriptionHint),
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: Space.xl),
                TouchGroup(
                  margin: EdgeInsets.zero,
                  children: [
                    FutureBuilder<int>(
                      future: ref.read(recipeDaoProvider).getRecipeCountForCookbook(widget.cookbookId!),
                      builder: (context, snapshot) => TouchRow(
                        icon: Icons.restaurant_menu_rounded,
                        title: l10n.recipeCount(snapshot.data ?? 0),
                      ),
                    ),
                    if (_cookbook != null && canCalculateNutritionIn(_cookbook!))
                      TouchRow(
                        icon: Icons.calculate_outlined,
                        title: l10n.bulkNutritionAction,
                        subtitle: l10n.bulkNutritionCookbookSubtitle,
                        onTap: () => showBulkNutritionSheet(context, ref, cookbook: _cookbook),
                      ),
                    if (_cookbook != null)
                      TouchRow(
                        icon: Icons.picture_as_pdf_outlined,
                        title: l10n.cookbookPdfAction,
                        subtitle: l10n.cookbookPdfSubtitle,
                        onTap: () => showCookbookPdfSheet(context, ref, cookbook: _cookbook!),
                      ),
                  ],
                ),
                const SizedBox(height: Space.xl),
                Center(
                  child: TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: c.destructive,
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(l10n.cookbookDelete),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _imagePlaceholder(ThemeData theme, AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 48,
          color: theme.colorScheme.outline,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.addCover,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}