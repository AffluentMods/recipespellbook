import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import '../../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../../../utils/native_file_image.dart';
import 'package:image/image.dart' as img;
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show compute, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/gestures.dart' show PointerSignalEvent, PointerScrollEvent;
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utils/platform_utils.dart';
import '../../../utils/step_image_files.dart';
import 'package:drift/drift.dart' as drift;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../../database/database.dart';
import '../../../models/recipe_extras.dart';
import '../../../utils/ingredient_line.dart';
import '../../../utils/video_link.dart';
import '../../../providers/database_provider.dart';
import '../../../utils/default_recipe_images.dart';
import '../../../data/nutrition_data.dart';
import '../../widgets/taxonomy_picker.dart';
import '../../widgets/tag_picker.dart';
import '../../widgets/nutrition_calculation_sheet.dart';
// TODO: Kitchen Buddy hidden for now
// import '../../widgets/kitchen_buddy/kitchen_buddy_integration.dart';
import '../../widgets/recipe_edit_instructions.dart';
import '../../widgets/recipe_extra_photos_editor.dart';
import '../../../services/image_service.dart';
import '../../../services/my_notes_service.dart' show myNotesRevisionProvider;
import '../../../services/sub_recipe_autolinker.dart';
import '../../../services/auth_service.dart';
import '../../../services/collab_service.dart';
import '../../../services/sync_service.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/friendly_error.dart';
import '../../../utils/duration_format.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/navigation_guard_provider.dart';
import '../../shell/shell_navigation.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/recipe_image.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';

// ============ IMAGE PREVIEW/CONFIRM HELPER ============

/// Shows a full-screen preview of a picked image with crop support.
/// The user can pinch-to-zoom and pan to frame the photo.
/// Returns the cropped image path if accepted, or null if rejected.
Future<String?> showImagePreviewDialog(BuildContext context, String imagePath) async {
  return showDialog<String?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _ImageCropDialog(imagePath: imagePath),
  );
}

class _ImageCropDialog extends StatefulWidget {
  final String imagePath;
  const _ImageCropDialog({required this.imagePath});

  @override
  State<_ImageCropDialog> createState() => _ImageCropDialogState();
}

class _ImageCropDialogState extends State<_ImageCropDialog> {
  final _viewportKey = GlobalKey();
  final _transformController = TransformationController();
  bool _isSaving = false;
  bool _hasZoomed = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(() {
      if (!_hasZoomed && _transformController.value != Matrix4.identity()) {
        setState(() => _hasZoomed = true);
      }
    });
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  /// Crop the *source* image at full resolution to match what the user
  /// sees inside the InteractiveViewer's clipped viewport.
  ///
  /// Approach:
  ///  1. Read the InteractiveViewer's transform (uniform scale + translate)
  ///  2. Map the four viewport corners back through the transform AND
  ///     through the BoxFit.contain layout to get image-pixel coords
  ///  3. Intersect with the image bounds and crop the original PNG/JPG
  ///
  /// This avoids two problems the old `boundary.toImage` approach had:
  ///  - Letterbox black from BoxFit.contain ending up baked into the file
  ///  - Quality loss from rasterizing at screen pixel ratio + recompressing
  Future<String?> _captureAndCrop() async {
    if (!_hasZoomed) {
      // No zoom/pan applied — return original image as-is
      return widget.imagePath;
    }

    setState(() => _isSaving = true);
    try {
      // 1. Viewport box (logical pixels)
      final viewportBox = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
      if (viewportBox == null) return widget.imagePath;
      final vw = viewportBox.size.width;
      final vh = viewportBox.size.height;
      if (vw <= 0 || vh <= 0) return widget.imagePath;

      // 2. Decode source file with the image package (full resolution).
      //    Done off the UI thread so we don't jank.
      final src = await File(widget.imagePath).readAsBytes();
      final decoded = await compute(_decodeImage, src);
      if (decoded == null) return widget.imagePath;
      final iw = decoded.width.toDouble();
      final ih = decoded.height.toDouble();

      // 3. BoxFit.contain placement of source inside viewport (pre-zoom).
      final fitScale = math.min(vw / iw, vh / ih);
      final fittedW = iw * fitScale;
      final fittedH = ih * fitScale;
      final offX = (vw - fittedW) / 2;
      final offY = (vh - fittedH) / 2;

      // 4. InteractiveViewer transform: uniform scale s + translation (tx,ty).
      //    Matrix4 in vector_math is column-major.
      final m = _transformController.value.storage;
      final s = m[0];           // sx (== sy for uniform scale)
      final tx = m[12];
      final ty = m[13];
      if (s.abs() < 1e-6) return widget.imagePath;

      // 5. Inverse map the viewport rect (0,0)-(vw,vh) → pre-transform child
      //    space → image-pixel space. With only translate+scale this stays
      //    axis-aligned, so just transform two corners.
      double toImgX(double vx) => (((vx - tx) / s) - offX) / fitScale;
      double toImgY(double vy) => (((vy - ty) / s) - offY) / fitScale;

      var x0 = toImgX(0);
      var y0 = toImgY(0);
      var x1 = toImgX(vw);
      var y1 = toImgY(vh);

      // Clamp to image bounds — user may have zoomed out enough that
      // viewport corners land off-image.
      x0 = x0.clamp(0.0, iw);
      y0 = y0.clamp(0.0, ih);
      x1 = x1.clamp(0.0, iw);
      y1 = y1.clamp(0.0, ih);

      final cropX = x0.round();
      final cropY = y0.round();
      final cropW = (x1 - x0).round();
      final cropH = (y1 - y0).round();

      if (cropW < 8 || cropH < 8) {
        // Degenerate crop — fall back to original
        return widget.imagePath;
      }

      // 6. Crop + JPEG-encode on a background isolate.
      final outBytes = await compute(_cropAndEncodeJpeg, _CropArgs(
        bytes: src,
        x: cropX, y: cropY, w: cropW, h: cropH,
        quality: 90,
      ));
      if (outBytes == null) return widget.imagePath;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(outBytes);
      return file.path;
    } catch (e) {
      debugPrint('Crop capture failed: $e');
      return widget.imagePath; // Fallback to original
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    // Escape says no here as well, unless the crop is being written.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (!_isSaving) Navigator.pop(context, null);
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(l10n.previewPhoto),
            leading: IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.actionClose,
              onPressed: () => Navigator.pop(context, null),
            ),
          ),
          body: Column(
            children: [
              // Crop area constrained to 4:3 (close to recipe-card display
              // aspect). User pinch-zooms within this frame; everything
              // outside is the dimmed scaffold background, making the crop
              // area visually obvious.
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: ClipRect(
                      key: _viewportKey,
                      child: InteractiveViewer(
                        transformationController: _transformController,
                        minScale: 0.5,
                        maxScale: 4.0,
                        child: Center(
                          child: buildFileImage(
                            widget.imagePath,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  _hasZoomed
                      ? l10n.pinchToZoomCropped
                      : l10n.pinchToZoomOrUseAsIs,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isSaving ? null : () => Navigator.pop(context, null),
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.retake),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : () async {
                            final cropped = await _captureAndCrop();
                            if (mounted) Navigator.pop(context, cropped);
                          },
                          icon: _isSaving
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.check),
                          label: Text(_isSaving ? l10n.savingLabel : l10n.usePhoto),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Isolate workers for crop dialog ──────────────────────────────────

class _CropArgs {
  final Uint8List bytes;
  final int x, y, w, h;
  final int quality;
  const _CropArgs({
    required this.bytes,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.quality,
  });
}

/// Decode an image (just to get dimensions) on a background isolate.
img.Image? _decodeImage(Uint8List bytes) {
  return img.decodeImage(bytes);
}

/// Decode → copyCrop → encodeJpg, all on a background isolate.
Uint8List? _cropAndEncodeJpeg(_CropArgs args) {
  final decoded = img.decodeImage(args.bytes);
  if (decoded == null) return null;
  final cropped = img.copyCrop(
    decoded,
    x: args.x,
    y: args.y,
    width: args.w,
    height: args.h,
  );
  return Uint8List.fromList(img.encodeJpg(cropped, quality: args.quality));
}

/// Advances the ambient [DefaultTabController] when the user keeps scrolling
/// past a tab body's edge (mouse wheel / trackpad): down past the bottom → next
/// tab, up past the top → previous. Observes pointer-scroll signals without
/// consuming them, so normal scrolling is unaffected.
class _ScrollToSwitchTab extends StatefulWidget {
  final Widget child;
  final ScrollController controller;
  const _ScrollToSwitchTab({required this.child, required this.controller});

  @override
  State<_ScrollToSwitchTab> createState() => _ScrollToSwitchTabState();
}

class _ScrollToSwitchTabState extends State<_ScrollToSwitchTab> {
  double _accum = 0;
  bool _cooldown = false;
  static const double _threshold = 130;

  void _onSignal(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || _cooldown) return;
    final dy = e.scrollDelta.dy;
    if (dy == 0) return;
    final ctrl = widget.controller;
    if (!ctrl.hasClients) return;
    final pos = ctrl.position;
    final atBottom = pos.pixels >= pos.maxScrollExtent - 1;
    final atTop = pos.pixels <= pos.minScrollExtent + 1;
    if (dy > 0 && atBottom) {
      _accum = _accum < 0 ? dy : _accum + dy;
      if (_accum > _threshold) _advance(1);
    } else if (dy < 0 && atTop) {
      _accum = _accum > 0 ? dy : _accum + dy;
      if (_accum < -_threshold) _advance(-1);
    } else {
      _accum = 0;
    }
  }

  void _advance(int dir) {
    final c = DefaultTabController.maybeOf(context);
    _accum = 0;
    if (c == null) return;
    final target = (c.index + dir).clamp(0, c.length - 1);
    if (target == c.index) return;
    _cooldown = true;
    c.animateTo(target);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _cooldown = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(onPointerSignal: _onSignal, child: widget.child);
  }
}

class RecipeEditScreen extends ConsumerStatefulWidget {
  final String? recipeId;
  final String? cookbookId;
  final Map<String, dynamic>? importedData;

  const RecipeEditScreen({
    super.key,
    this.recipeId,
    this.cookbookId,
    this.importedData,
  });

  @override
  ConsumerState<RecipeEditScreen> createState() => _RecipeEditScreenState();
}

class _RecipeEditScreenState extends ConsumerState<RecipeEditScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  // Per-tab scroll controllers so scrolling past a tab's end advances to the
  // next tab (see _ScrollToSwitchTab).
  final ScrollController _detailsScroll = ScrollController();
  final ScrollController _ingredientsScroll = ScrollController();
  final ScrollController _instructionsScroll = ScrollController();
  // Anchors used to scroll just-added rows into view, so we don't
  // overshoot past the rest of the form (e.g. all the way to the
  // Instructions / Notes sections).
  final _stepsKey = GlobalKey<InstructionsEditorState>();

  /// Sits under the tab controller, to reach it from outside the tabs.
  final _tabAnchor = GlobalKey();
  final _titleFocus = FocusNode();
  final _videoFocus = FocusNode();

  /// Set when saving was held back by them, until they are typed in again.
  bool _titleMissing = false;
  bool _videoInvalid = false;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _servingsController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _cookTimeController = TextEditingController();
  final _sourceUrlController = TextEditingController();
  final _notesController = TextEditingController();
  final _myNotesController = TextEditingController();
  final _videoController = TextEditingController();
  final _quickAddIngredientController = TextEditingController();
  final _quickAddIngredientFocus = FocusNode();
  final _quickAddKey = GlobalKey();
  final ValueNotifier<bool> _dirtyNotifier = ValueNotifier<bool>(false);
  bool _wasDesktop = false;

  String? _imagePath;
  /// The recipe's image path as loaded — used to detect whether the user
  /// actually changed the image on save (editing other fields must never
  /// re-copy or re-upload an existing, working image).
  String? _originalImagePath;

  /// Known cloud copies of step images, keyed by their LOCAL path (loaded from
  /// the DB, extended after each upload). Lets a save reuse the existing cloud
  /// copy for unchanged step images instead of re-uploading every one.
  final Map<String, String> _stepServerPaths = {};
  String? _imageUrl;
  String? _defaultAssetPath; // For default recipes: asset image shown as preview only
  String? _selectedCourseId;
  String? _selectedCategoryId;
  int _rating = 0;
  List<String> _selectedTagIds = [];

  // Nutrition state
  NutritionData? _nutrition;
  bool _isCalculatingNutrition = false;

  bool _isLoading = true;
  bool _isSaving = false;

  final List<_SimpleIngredient> _ingredients = [];

  /// Lines taken out of the list. Their controllers may still be on screen
  /// for a frame, so they go with the page.
  final List<_SimpleIngredient> _removedLines = [];
  final List<EditableStep> _steps = [];

  /// The recipe as it was loaded, for what this page does not show and must
  /// not lose.
  Recipe? _loadedRecipe;
  String? _initialMyNotes;
  NutritionData? _loadedNutrition;
  final Map<String, Step> _loadedSteps = {};
  List<RecipePhoto> _photos = const [];
  Map<String, List<RecipeLinkInfo>> _ingredientLinksMap = {};

  bool get _isEditing => widget.recipeId != null;

  // ── Unsaved-changes tracking ──
  // A snapshot of all editable fields captured once the recipe finishes
  // loading; compared on back-navigation to prompt before discarding.
  String _initialSnapshot = '';
  bool _initialCaptured = false;

  String _editSnapshot() => [
        _titleController.text,
        _descriptionController.text,
        _servingsController.text,
        _prepTimeController.text,
        _cookTimeController.text,
        _sourceUrlController.text,
        _notesController.text,
        _myNotesController.text,
        _videoController.text,
        _photos.map((p) => p.id).join(','),
        _selectedCourseId ?? '',
        _selectedCategoryId ?? '',
        _rating.toString(),
        _imagePath ?? '',
        _selectedTagIds.join(','),
        _ingredients.map((i) => '${i.isHeader ? "H" : "I"}:${i.text}').join('|'),
        _quickAddIngredientController.text.trim(),
        _steps.map((s) => '${s.isHeader ? "H:" : ""}${s.instruction}~${s.imagePath ?? ""}').join('|'),
        _nutrition?.toJson().toString() ?? '',
      ].join('');

  bool get _hasUnsavedChanges =>
      _initialCaptured && _editSnapshot() != _initialSnapshot;

  void _syncDirty() {
    if (!_initialCaptured) return;
    final dirty = _hasUnsavedChanges;
    if (_dirtyNotifier.value != dirty) {
      _dirtyNotifier.value = dirty;
    }
  }

  /// Our published discard guard (see initState).
  DiscardGuard? _registeredGuard;

  /// Returns true when it's safe to leave this editor: nothing changed, or the
  /// user confirmed Discard. Shared by PopScope (phone back / desktop route pop)
  /// and by [unsavedEditorGuardProvider] (sidebar / rail / palette / shortcut
  /// nav that would replace the editor without popping it).
  Future<bool> _confirmDiscardIfNeeded() async {
    if (!mounted) return true; // stale guard after dispose → let nav proceed.
    if (!_hasUnsavedChanges) return true;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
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
            style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.unsavedDiscard),
          ),
        ],
      ),
    );
    return discard == true;
  }

  @override
  void initState() {
    super.initState();
    for (final c in [
      _titleController,
      _descriptionController,
      _servingsController,
      _prepTimeController,
      _cookTimeController,
      _sourceUrlController,
      _notesController,
      _myNotesController,
      _videoController,
      _quickAddIngredientController,
    ]) {
      c.addListener(_syncDirty);
    }
    _loadRecipe();
    // Wherever the shell shows its navigation beside the editor (the desktop
    // sidebar and the tablet rail, chosen by window width, so iPads and
    // Android tablets too), a sidebar / rail / command-palette / shortcut
    // `context.go()` can unmount it WITHOUT firing PopScope. Publish a guard
    // those paths await. Always: whether there is a sidebar depends on the
    // width, which can change while the editor is open, not on the platform.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _registeredGuard = _confirmDiscardIfNeeded;
      ref.read(unsavedEditorGuardProvider.notifier).state = _registeredGuard;
    });
  }

  @override
  void dispose() {
    // Retract our guard if we still own it. Writing a provider during the
    // router's build phase (an in-shell go() disposes us mid-build) throws, so
    // only clear when idle; a leftover guard is harmless because
    // _confirmDiscardIfNeeded returns true once !mounted.
    if (_registeredGuard != null) {
      final phase = SchedulerBinding.instance.schedulerPhase;
      if (phase == SchedulerPhase.idle ||
          phase == SchedulerPhase.postFrameCallbacks) {
        final notifier = ref.read(unsavedEditorGuardProvider.notifier);
        if (notifier.state == _registeredGuard) notifier.state = null;
      }
    }
    _scrollController.dispose();
    _detailsScroll.dispose();
    _ingredientsScroll.dispose();
    _instructionsScroll.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _servingsController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();
    _sourceUrlController.dispose();
    _notesController.dispose();
    _myNotesController.dispose();
    _videoController.dispose();
    _quickAddIngredientController.dispose();
    _quickAddIngredientFocus.dispose();
    _dirtyNotifier.dispose();
    _titleFocus.dispose();
    _videoFocus.dispose();
    for (final line in [..._ingredients, ..._removedLines]) {
      line.dispose();
    }
    super.dispose();
  }

  static String? _normalizeMyNotes(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _loadRecipe() async {
    if (widget.importedData != null) {
      _prefillFromImport(widget.importedData!);
      setState(() => _isLoading = false);
      return;
    }

    if (!_isEditing) {
      // Add one empty step for new recipes
      _steps.add(EditableStep(id: 'step_${DateTime.now().millisecondsSinceEpoch}', instruction: ''));
      setState(() => _isLoading = false);
      return;
    }

    final recipeDao = ref.read(recipeDaoProvider);
    final tagsDao = ref.read(tagsDaoProvider);
    final recipe = await recipeDao.getRecipeById(widget.recipeId!);
    if (!mounted) return;

    if (recipe == null) {
      setState(() => _isLoading = false);
      return;
    }

    _loadedRecipe = recipe;
    final extras = RecipeExtras.parse(recipe.extrasJson);
    _videoController.text = extras.videoUrl ?? '';
    _initialMyNotes = _normalizeMyNotes(extras.myNotes);
    _myNotesController.text = _initialMyNotes ?? '';
    _photos = extras.photos;
    _titleController.text = recipe.title;
    _descriptionController.text = recipe.description ?? '';
    _servingsController.text = recipe.servings ?? '';
    _prepTimeController.text = recipe.prepTimeMinutes?.toString() ?? '';
    _cookTimeController.text = recipe.cookTimeMinutes?.toString() ?? '';
    _sourceUrlController.text = recipe.sourceUrl ?? '';
    _imagePath = recipe.imagePath;
    _originalImagePath = recipe.imagePath;
    // For default recipes with bundled asset images (no user-set imagePath)
    if (_imagePath == null) {
      _defaultAssetPath = defaultRecipeImageAsset(recipe.id);
    }
    _rating = recipe.rating ?? 0;
    _selectedCourseId = recipe.courseId;
    _selectedCategoryId = recipe.categoryId;
    _notesController.text = recipe.notes ?? '';

    // Load existing nutrition
    if (recipe.nutritionJson != null && recipe.nutritionJson!.isNotEmpty) {
      try {
        final json = jsonDecode(recipe.nutritionJson!) as Map<String, dynamic>;
        _loadedNutrition = _nutrition = NutritionData.fromJson(json);
      } catch (e) {
        // Ignore parse errors
      }
    }

    // Load existing tags
    final tags = await tagsDao.getTagsForRecipe(widget.recipeId!);
    if (!mounted) return;
    _selectedTagIds = tags.map((t) => t.id).toList();

    // Load ingredients
    final ingredients = await recipeDao.getIngredientsForRecipe(widget.recipeId!);
    if (!mounted) return;
    for (final ing in ingredients) {
      _ingredients.add(_SimpleIngredient.of(ing));
    }

    // Load steps with images
    final steps = await recipeDao.getStepsForRecipe(widget.recipeId!);
    if (!mounted) return;
    for (final step in steps) {
      _loadedSteps[step.id] = step;
      _steps.add(EditableStep(
        id: step.id,
        instruction: step.instruction,
        imagePath: step.imagePath,
        isHeader: step.notes == '__header__',
      ));
      // Remember each step image's cloud copy so an unchanged image is not
      // re-uploaded on save.
      if (step.imagePath != null && step.imageServerPath != null) {
        _stepServerPaths[step.imagePath!] = step.imageServerPath!;
      }
    }

    // Add empty step if none exist
    if (_steps.isEmpty) {
      _steps.add(EditableStep(id: 'step_${DateTime.now().millisecondsSinceEpoch}', instruction: ''));
    }

    // Load linked recipes (per-ingredient)
    final linksMap = await recipeDao.getIngredientLinksMap(widget.recipeId!);
    if (!mounted) return;
    _ingredientLinksMap = linksMap;

    setState(() => _isLoading = false);
  }

  void _prefillFromImport(Map<String, dynamic> data) {
    _titleController.text = data['title'] ?? '';
    _descriptionController.text = data['description'] ?? '';
    _servingsController.text = data['servings']?.toString() ?? '';
    _prepTimeController.text = data['prepTime']?.toString() ?? '';
    _cookTimeController.text = data['cookTime']?.toString() ?? '';
    _sourceUrlController.text = data['sourceUrl'] ?? '';
    _imageUrl = data['imageUrl'];

    if (data['ingredients'] is List) {
      for (final ing in data['ingredients']) {
        _ingredients.add(_SimpleIngredient(
          id: DateTime.now().millisecondsSinceEpoch.toString() + _ingredients.length.toString(),
          text: ing.toString(),
        ));
      }
    }

    if (data['instructions'] is List) {
      for (var i = 0; i < (data['instructions'] as List).length; i++) {
        final instruction = data['instructions'][i];
        _steps.add(EditableStep(
          id: 'step_${DateTime.now().millisecondsSinceEpoch}_$i',
          instruction: instruction.toString(),
        ));
      }
    } else if (data['instructions'] is String) {
      // Split by double newlines
      final instructionList = (data['instructions'] as String).split(RegExp(r'\n\n+'));
      for (var i = 0; i < instructionList.length; i++) {
        if (instructionList[i].trim().isNotEmpty) {
          _steps.add(EditableStep(
            id: 'step_${DateTime.now().millisecondsSinceEpoch}_$i',
            instruction: instructionList[i].trim(),
          ));
        }
      }
    }

    // Add empty step if none parsed
    if (_steps.isEmpty) {
      _steps.add(EditableStep(id: 'step_${DateTime.now().millisecondsSinceEpoch}', instruction: ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEditing ? l10n.recipeEdit : l10n.recipeAdd)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Capture the baseline once, on the first build after loading — all
    // fields are populated by now (we're past the _isLoading guard).
    if (!_initialCaptured) {
      _initialCaptured = true;
      _initialSnapshot = _editSnapshot();
    }

    return PopScope(
      // Always intercept and decide at press-time. We can't use
      // `canPop: !_hasUnsavedChanges` because canPop is only re-read when the
      // screen rebuilds, and typing in a TextField (title/description) does
      // NOT rebuild this widget — so a title-only edit would slip past the
      // guard. Evaluating _hasUnsavedChanges here reads the live controller
      // text every time. The save button uses a direct context.pop() which
      // bypasses PopScope, so saving never triggers the discard prompt.
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmDiscardIfNeeded() && mounted) nav.pop(result);
      },
      child: LayoutBuilder(builder: (context, constraints) {
        final windowWidth = MediaQuery.sizeOf(context).width;
        final isDesktop = windowWidth >= 900 && constraints.maxWidth >= 900;
        if (_wasDesktop && !isDesktop && _quickAddIngredientController.text.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _commitQuickAddIngredient();
          });
        }
        _wasDesktop = isDesktop;
        final colors = context.appColors;

        if (isDesktop) {
          return _wrapSaveShortcut(
            _buildDesktopScaffold(
              context,
              theme,
              l10n,
              colors,
              windowWidth: windowWidth,
              paneWidth: constraints.maxWidth,
            ),
          );
        }

        // Phone / tablet (< 900px): original tabbed editor layout untouched.
        final wide = constraints.maxWidth >= 1000;
        final tabBar = TabBar(
          indicator: UnderlineTabIndicator(borderSide: BorderSide(color: colors.accent, width: 3)),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: colors.hairline,
          labelColor: colors.textPrimary,
          unselectedLabelColor: colors.textTertiary,
          labelPadding: const EdgeInsets.symmetric(horizontal: Space.xs),
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15.5),
          tabs: wide
              ? [
                  Tab(text: l10n.tabDetails),
                  Tab(text: l10n.recipeEditIngredientsSteps),
                ]
              : [
                  Tab(text: l10n.tabDetails),
                  Tab(text: l10n.ingredientsTitle),
                  Tab(text: l10n.instructionsTitle),
                ],
        );
        return DefaultTabController(
          // 2 tabs when wide (Details | Ingredients & instructions), else 3.
          length: wide ? 2 : 3,
          // Rebuild the controller cleanly when crossing the threshold.
          key: ValueKey(wide),
          child: _wrapSaveShortcut(Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        backgroundColor: colors.surface,
        centerTitle: false,
        titleSpacing: 0,
        title: TouchPageTitle(_isEditing ? l10n.recipeEdit : l10n.recipeAdd),
        actions: [
          // Prominent Save (the desktop density otherwise shrinks it). The
          // toolbar centres it; padding around it would only take height
          // from the button, and a squeezed button cuts off its label.
          FilledButton(
            onPressed: _isSaving ? null : _saveRecipe,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              shape: const StadiumBorder(),
            ),
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(l10n.actionSave),
          ),
          SizedBox(key: _tabAnchor, width: Space.xl),
        ],
        // The tabs, capped so it doesn't span the whole window.
        // The bar is as tall as the toolbar and this strip say they are. A
        // strip taller than it says takes the difference from the toolbar,
        // and the Save button in it was squeezed until its label was cut.
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(tabBar.preferredSize.height + _tabStripGap),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, _tabStripGap),
            child: tabBar,
          ),
            ),
          ),
        ),
      ),
      body: _buildTabbedLayout(theme, l10n, wide: wide),
      )),
        );
      }),
    );
  }

  /// The space under the tab strip, at the foot of the app bar.
  static const double _tabStripGap = 8;

  /// Wraps [child] so Ctrl/Cmd+S saves without leaving the keyboard. Desktop /
  /// web only - mobile has no hardware keyboard shortcut layer.
  Widget _wrapSaveShortcut(Widget child) {
    if (isMobile) return child;
    final useMeta = defaultTargetPlatform == TargetPlatform.macOS;
    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyS, meta: useMeta, control: !useMeta):
            () {
          final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
          if (!_isSaving && isCurrent) _saveRecipe();
        },
      },
      child: child,
    );
  }

  Widget _buildDesktopScaffold(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    AppColors colors, {
    required double windowWidth,
    required double paneWidth,
  }) {
    final isWide = windowWidth >= 1800 && paneWidth >= 1400;
    final isNarrowDesktop = paneWidth < 1180;
    final rawDetailsWidth = isWide ? 460.0 : (isNarrowDesktop ? 350.0 : 410.0);
    final detailsWidth = rawDetailsWidth.clamp(280.0, paneWidth * 0.42);
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: colors.desktopPage,
      appBar: AppBar(
        backgroundColor: colors.desktopPage,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: canPop ? 0 : Space.xl,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _isEditing ? l10n.recipeEdit : l10n.recipeAdd,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontFamily: 'Fraunces',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _dirtyNotifier,
              builder: (context, dirty, _) {
                if (!dirty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(left: Space.sm),
                  child: Tooltip(
                    message: l10n.unsavedChangesTitle,
                    child: Semantics(
                      label: l10n.unsavedChangesTitle,
                      child: Container(
                        key: const Key('recipe_edit_unsaved_dot'),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: _isSaving ? null : _saveRecipe,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              shape: const StadiumBorder(),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(l10n.actionSave),
          ),
          SizedBox(key: _tabAnchor, width: Space.xl),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: colors.hairline),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              key: const Key('desktop_edit_details_column'),
              width: detailsWidth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.desktopWell,
                  border: Border(right: BorderSide(color: colors.hairline)),
                ),
                child: FocusTraversalGroup(
                  child: Scrollbar(
                    controller: _detailsScroll,
                    child: SingleChildScrollView(
                      controller: _detailsScroll,
                      padding: const EdgeInsets.fromLTRB(
                        Space.xl,
                        Space.lg,
                        Space.xl,
                        Space.xxl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _detailsFormChildren(
                          theme,
                          l10n,
                          compactStats: detailsWidth < 400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              key: const Key('desktop_edit_content_column'),
              child: isWide
                  ? _buildDesktopWideContent(theme, l10n, colors)
                  : _buildDesktopLaptopContent(theme, l10n, colors),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopSectionHeader(
    ThemeData theme,
    AppColors colors, {
    required String title,
    required List<Widget> actions,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.md,
        runSpacing: Space.sm,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontFamily: 'Fraunces',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: actions,
          ),
        ],
      ),
    );
  }

  Widget _desktopSectionPill({
    required AppColors colors,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        backgroundColor: colors.desktopWell,
        foregroundColor: colors.textPrimary,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildDesktopQuickAddRow(AppLocalizations l10n, AppColors colors) {
    return Container(
      key: _quickAddKey,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.hairline)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Space.sm),
            child: Icon(
              Icons.add_rounded,
              size: 18,
              color: colors.textTertiary,
            ),
          ),
          Expanded(
            child: TextField(
              key: const Key('desktop_ingredient_quick_add'),
              controller: _quickAddIngredientController,
              focusNode: _quickAddIngredientFocus,
              minLines: 1,
              maxLines: 4,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              onEditingComplete: () {},
              onSubmitted: (_) => _commitQuickAddIngredient(keepFocus: true),
              onChanged: _onQuickAddChanged,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(fontSize: 16, height: 1.35, color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.ingredientPlaceholder,
                hintStyle: TextStyle(
                  fontSize: 16,
                  height: 1.35,
                  color: colors.textTertiary,
                  fontWeight: FontWeight.w400,
                ),
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _quickAddIngredientController,
            builder: (context, value, _) {
              if (value.text.trim().isEmpty) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => _commitQuickAddIngredient(keepFocus: true),
                tooltip: l10n.addBarIngredient,
                icon: Icon(
                  Icons.subdirectory_arrow_left_rounded,
                  size: 19,
                  color: colors.accentText,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Laptop desktop (900-1799px): Details on left, Ingredients + Instructions
  /// in one calm scrollable reading column on right so Details and Ingredients
  /// stay visible side by side.
  Widget _buildDesktopLaptopContent(
    ThemeData theme,
    AppLocalizations l10n,
    AppColors colors,
  ) {
    final stepsEditor = InstructionsEditor(
      key: _stepsKey,
      steps: _steps,
      showAddButtons: false,
      onStepsChanged: (steps) {
        setState(() {
          _steps.clear();
          _steps.addAll(steps);
        });
        _syncDirty();
      },
    );

    return FocusTraversalGroup(
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.maxWidth > 780 + 56
              ? (box.maxWidth - 780) / 2
              : 28.0;
          return Scrollbar(
            controller: _ingredientsScroll,
            child: CustomScrollView(
              controller: _ingredientsScroll,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, Space.lg, side, Space.sm),
                  sliver: SliverToBoxAdapter(
                    child: KeyedSubtree(
                      key: const Key('desktop_edit_ingredients_section'),
                      child: _buildDesktopSectionHeader(
                        theme,
                        colors,
                        title: l10n.ingredientsTitle,
                        actions: [
                          _desktopSectionPill(
                            colors: colors,
                            icon: Icons.add_rounded,
                            label: l10n.addBarIngredient,
                            onPressed: _addIngredient,
                          ),
                          _desktopSectionPill(
                            colors: colors,
                            icon: Icons.title_rounded,
                            label: l10n.sectionLabel,
                            onPressed: _addHeader,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  sliver: _ingredientList(),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, Space.xl),
                  sliver: SliverToBoxAdapter(
                    child: _buildDesktopQuickAddRow(l10n, colors),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  sliver: SliverToBoxAdapter(
                    child: Divider(height: 1, thickness: 1, color: colors.hairline),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, Space.xl, side, Space.md),
                  sliver: SliverToBoxAdapter(
                    child: KeyedSubtree(
                      key: const Key('desktop_edit_instructions_section'),
                      child: _buildDesktopSectionHeader(
                        theme,
                        colors,
                        title: l10n.instructionsTitle,
                        actions: [
                          _desktopSectionPill(
                            colors: colors,
                            icon: Icons.add_rounded,
                            label: l10n.addBarStep,
                            onPressed: () => _stepsKey.currentState?.addStep(),
                          ),
                          _desktopSectionPill(
                            colors: colors,
                            icon: Icons.title_rounded,
                            label: l10n.sectionLabel,
                            onPressed: () => _stepsKey.currentState?.addSection(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, 72),
                  sliver: SliverToBoxAdapter(child: stepsEditor),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Big desktop windows (>= 1800px): Ingredients and Instructions each get
  /// their own independently scrollable column alongside Details.
  Widget _buildDesktopWideContent(
    ThemeData theme,
    AppLocalizations l10n,
    AppColors colors,
  ) {
    final stepsEditor = InstructionsEditor(
      key: _stepsKey,
      steps: _steps,
      showAddButtons: false,
      onStepsChanged: (steps) {
        setState(() {
          _steps.clear();
          _steps.addAll(steps);
        });
        _syncDirty();
      },
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: FocusTraversalGroup(
            child: KeyedSubtree(
              key: const Key('desktop_edit_ingredients_section'),
              child: Scrollbar(
                controller: _ingredientsScroll,
                child: CustomScrollView(
                  controller: _ingredientsScroll,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(28, Space.lg, 28, Space.sm),
                      sliver: SliverToBoxAdapter(
                        child: _buildDesktopSectionHeader(
                          theme,
                          colors,
                          title: l10n.ingredientsTitle,
                          actions: [
                            _desktopSectionPill(
                              colors: colors,
                              icon: Icons.add_rounded,
                              label: l10n.addBarIngredient,
                              onPressed: _addIngredient,
                            ),
                            _desktopSectionPill(
                              colors: colors,
                              icon: Icons.title_rounded,
                              label: l10n.sectionLabel,
                              onPressed: _addHeader,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      sliver: _ingredientList(),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(28, 0, 28, 72),
                      sliver: SliverToBoxAdapter(
                        child: _buildDesktopQuickAddRow(l10n, colors),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        VerticalDivider(width: 1, thickness: 1, color: colors.hairline),
        Expanded(
          flex: 6,
          child: FocusTraversalGroup(
            child: KeyedSubtree(
              key: const Key('desktop_edit_instructions_section'),
              child: Scrollbar(
                controller: _instructionsScroll,
                child: SingleChildScrollView(
                  controller: _instructionsScroll,
                  padding: const EdgeInsets.fromLTRB(28, Space.lg, 28, 72),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildDesktopSectionHeader(
                        theme,
                        colors,
                        title: l10n.instructionsTitle,
                        actions: [
                          _desktopSectionPill(
                            colors: colors,
                            icon: Icons.add_rounded,
                            label: l10n.addBarStep,
                            onPressed: () => _stepsKey.currentState?.addStep(),
                          ),
                          _desktopSectionPill(
                            colors: colors,
                            icon: Icons.title_rounded,
                            label: l10n.sectionLabel,
                            onPressed: () => _stepsKey.currentState?.addSection(),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      stepsEditor,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _detailsFormChildren(
    ThemeData theme,
    AppLocalizations l10n, {
    bool compactStats = false,
  }) {
    final prepField = LabeledField(
      label: l10n.prepMin,
      child: TextFormField(
        controller: _prepTimeController,
        keyboardType: TextInputType.number,
      ),
    );
    final cookField = LabeledField(
      label: l10n.cookMin,
      child: TextFormField(
        controller: _cookTimeController,
        keyboardType: TextInputType.number,
      ),
    );
    final servingsField = LabeledField(
      label: l10n.recipeFieldServings,
      child: TextFormField(
        controller: _servingsController,
        decoration: InputDecoration(hintText: l10n.hintServingsExample),
      ),
    );

    return [
      _PhotoPicker(
        imagePath: _imagePath,
        defaultAssetPath: _defaultAssetPath,
        onImageSelected: (path) {
          setState(() {
            _imagePath = path;
            if (path != null) _defaultAssetPath = null;
          });
          _syncDirty();
        },
      ),
      const SizedBox(height: Space.lg),
      RecipeExtraPhotosEditor(
        photos: _photos,
        onChanged: (photos) {
          setState(() => _photos = photos);
          _syncDirty();
        },
      ),
      const SizedBox(height: 24),
      LabeledField(
        label: l10n.recipeFieldTitle,
        child: TextFormField(
          key: const Key('recipeTitleField'),
          controller: _titleController,
          focusNode: _titleFocus,
          decoration: InputDecoration(
            hintText: l10n.hintTitleExample,
            errorText: _titleMissing ? l10n.recipeTitleMissing : null,
          ),
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (_titleMissing) setState(() => _titleMissing = false);
          },
        ),
      ),
      const SizedBox(height: Space.lg),
      LabeledField(
        label: l10n.recipeFieldDescription,
        child: TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(hintText: l10n.hintDescription),
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      const SizedBox(height: Space.lg),
      if (compactStats) ...[
        Row(
          spacing: Space.md - 2,
          children: [
            Expanded(child: prepField),
            Expanded(child: cookField),
          ],
        ),
        const SizedBox(height: Space.md),
        servingsField,
      ] else
        Row(
          spacing: Space.md - 2,
          children: [
            Expanded(child: prepField),
            Expanded(child: cookField),
            Expanded(child: servingsField),
          ],
        ),
      const SizedBox(height: Space.lg),
      CoursePicker(
        selectedCourseId: _selectedCourseId,
        onChanged: (id) {
          setState(() => _selectedCourseId = id);
          _syncDirty();
        },
      ),
      const SizedBox(height: Space.lg),
      CategoryPicker(
        selectedCategoryId: _selectedCategoryId,
        onChanged: (id) {
          setState(() => _selectedCategoryId = id);
          _syncDirty();
        },
      ),
      const SizedBox(height: Space.xl),
      TagPicker(
        recipeId: widget.recipeId ?? '',
        initialTagIds: _selectedTagIds,
        onTagsChanged: (tagIds) {
          setState(() => _selectedTagIds = tagIds);
          _syncDirty();
        },
      ),
      const SizedBox(height: Space.xl),
      _RatingSelector(
        rating: _rating,
        onChanged: (r) {
          setState(() => _rating = r);
          _syncDirty();
        },
      ),
      const SizedBox(height: Space.xl),
      LabeledField(
        label: l10n.recipeFieldSource,
        child: TextFormField(
          controller: _sourceUrlController,
          decoration: const InputDecoration(hintText: 'https://...', prefixIcon: Icon(Icons.link)),
          keyboardType: TextInputType.url,
        ),
      ),
      const SizedBox(height: Space.lg),
      LabeledField(
        label: l10n.videoLinkLabel,
        child: TextFormField(
          key: const Key('recipeVideoField'),
          controller: _videoController,
          focusNode: _videoFocus,
          decoration: InputDecoration(
            hintText: 'https://...',
            prefixIcon: const Icon(Icons.play_circle_outline_rounded),
            errorText: _videoInvalid ? l10n.videoLinkInvalid : null,
          ),
          keyboardType: TextInputType.url,
          autocorrect: false,
          onChanged: (_) {
            if (_videoInvalid) setState(() => _videoInvalid = false);
          },
        ),
      ),
      const SizedBox(height: Space.lg),
      LabeledField(
        label: l10n.recipeFieldNotes,
        child: TextFormField(
          controller: _notesController,
          decoration: InputDecoration(hintText: l10n.hintNotes),
          maxLines: 5,
          minLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      const SizedBox(height: Space.lg),
      LabeledField(
        label: l10n.myNotesTitle,
        child: TextFormField(
          key: const Key('recipeEditMyNotesField'),
          controller: _myNotesController,
          decoration: InputDecoration(
            hintText: l10n.myNotesHint,
            helperText: l10n.myNotesHelper,
            helperMaxLines: 2,
          ),
          maxLines: 5,
          minLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      const SizedBox(height: 32),
      _SectionTitle(title: l10n.nutritionTitle),
      const SizedBox(height: 12),
      _NutritionSection(
        nutrition: _nutrition,
        isCalculating: _isCalculatingNutrition,
        onCalculate: _calculateNutrition,
        onClear: () {
          setState(() => _nutrition = null);
          _syncDirty();
        },
      ),
      const SizedBox(height: 100),
    ];
  }

  Widget _detailsTabBody(ThemeData theme, AppLocalizations l10n) {
    return _ScrollToSwitchTab(
      controller: _detailsScroll,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _detailsScroll,
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.lg),
          child: Responsive.constrainWidth(
            context,
            maxWidth: 820,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _detailsFormChildren(theme, l10n),
            ),
          ),
        ),
      ),
    );
  }

  /// Ingredients editor body: the list, with the ways to add a line under it.
  /// [capped] applies the 820px reading cap on the single-column tabbed path;
  /// the expanded two-pane layout passes false so it fills its column.
  Widget _ingredientsTabBody(AppLocalizations l10n, {bool capped = true}) {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final side = capped && box.maxWidth > 820 + 2 * Space.xl ? (box.maxWidth - 820) / 2 : Space.xl;
              return _ScrollToSwitchTab(
                controller: _ingredientsScroll,
                // One scroll view for the list, so dragging a line to the
                // edge of the screen scrolls it.
                child: CustomScrollView(
                  controller: _ingredientsScroll,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(side, Space.sm, side, Space.xxl),
                      sliver: _ingredientList(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        _addBar([
          QuietPill(icon: Icons.add_rounded, label: l10n.addBarIngredient, onPressed: _addIngredient),
          QuietPill(icon: Icons.title_rounded, label: l10n.sectionLabel, onPressed: _addHeader),
        ]),
      ],
    );
  }

  /// Instructions editor body. See [_ingredientsTabBody] for [capped].
  Widget _instructionsTabBody(AppLocalizations l10n, {bool capped = true}) {
    final editor = InstructionsEditor(
      key: _stepsKey,
      steps: _steps,
      showAddButtons: false,
      onStepsChanged: (steps) {
        setState(() {
          _steps.clear();
          _steps.addAll(steps);
        });
        _syncDirty();
      },
    );
    return Column(
      children: [
        Expanded(
          child: _ScrollToSwitchTab(
            controller: _instructionsScroll,
            child: SingleChildScrollView(
              controller: _instructionsScroll,
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xxl),
              child: capped ? Responsive.constrainWidth(context, maxWidth: 820, child: editor) : editor,
            ),
          ),
        ),
        _addBar([
          QuietPill(
            icon: Icons.add_rounded,
            label: l10n.addBarStep,
            onPressed: () => _stepsKey.currentState?.addStep(),
          ),
          QuietPill(
            icon: Icons.title_rounded,
            label: l10n.sectionLabel,
            onPressed: () => _stepsKey.currentState?.addSection(),
          ),
        ]),
      ],
    );
  }

  /// The buttons that add a line, always in reach at the foot of a tab.
  Widget _addBar(List<Widget> buttons) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.md - 2),
              child: Row(
                spacing: Space.md - 2,
                children: [for (final b in buttons) Expanded(child: b)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [wide] (expanded editor) collapses to 2 tabs — Details, then ingredients +
  /// instructions edited side by side (each uncapped, independently scrollable).
  /// Below that, the original 3 tabs. Uses the ambient DefaultTabController.
  Widget _buildTabbedLayout(ThemeData theme, AppLocalizations l10n, {required bool wide}) {
    if (wide) {
      return TabBarView(
        children: [
          _detailsTabBody(theme, l10n),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Tab goes down one column, then the other.
              Expanded(child: FocusTraversalGroup(child: _ingredientsTabBody(l10n, capped: false))),
              VerticalDivider(width: 1, color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
              Expanded(child: FocusTraversalGroup(child: _instructionsTabBody(l10n, capped: false))),
            ],
          ),
        ],
      );
    }
    return TabBarView(
      children: [
        _detailsTabBody(theme, l10n),
        _ingredientsTabBody(l10n),
        _instructionsTabBody(l10n),
      ],
    );
  }

  void _addIngredient() => _addLine(isHeader: false);

  void _addHeader() => _addLine(isHeader: true);

  _SimpleIngredient _newLine({String text = '', bool isHeader = false}) => _SimpleIngredient(
        id: '${isHeader ? 'hdr_' : ''}${const Uuid().v4()}',
        text: text,
        isHeader: isHeader,
      );

  /// Enter: on to the line below, a new one unless that is still empty. On an
  /// empty line the typing is done.
  void _submitLine(_SimpleIngredient line) {
    if (line.text.trim().isEmpty) {
      line.focus.unfocus();
      return;
    }
    final at = _ingredients.indexOf(line) + 1;
    if (at < _ingredients.length && !_ingredients[at].isHeader && _ingredients[at].text.trim().isEmpty) {
      _ingredients[at].focus.requestFocus();
      return;
    }
    final next = _newLine();
    setState(() => _ingredients.insert(at, next));
    _syncDirty();
    next.focus.requestFocus();
  }

  /// Typing in a line. A pasted list becomes a line each.
  void _lineChanged(_SimpleIngredient line, String text) {
    if (!text.contains(RegExp(r'[\r\n]'))) {
      setState(() {});
      _syncDirty();
      return;
    }
    final lines = pastedIngredientLines(text);
    final first = lines.isEmpty ? '' : lines.first;
    line.controller.value = TextEditingValue(
      text: first,
      selection: TextSelection.collapsed(offset: first.length),
    );
    // A line break alone is Enter, as some keyboards send it.
    if (lines.length < 2) {
      setState(() {});
      _syncDirty();
      _submitLine(line);
      return;
    }
    final added = [for (final l in lines.skip(1)) _newLine(text: l)];
    setState(() => _ingredients.insertAll(_ingredients.indexOf(line) + 1, added));
    _syncDirty();
    added.last.focus.requestFocus();
  }

  void _onQuickAddChanged(String text) {
    if (text.contains(RegExp(r'[\r\n]'))) {
      _commitQuickAddIngredient(keepFocus: true);
    }
  }

  void _commitQuickAddIngredient({bool keepFocus = false}) {
    final raw = _quickAddIngredientController.text;
    final lines = pastedIngredientLines(raw);
    if (lines.isEmpty) {
      if (raw.isNotEmpty) {
        _quickAddIngredientController.clear();
        _syncDirty();
      }
      return;
    }
    final added = [for (final l in lines) _newLine(text: l)];
    setState(() {
      _ingredients.addAll(added);
      _quickAddIngredientController.clear();
    });
    _syncDirty();
    if (keepFocus) {
      _quickAddIngredientFocus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = _quickAddKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: Motion.base,
            curve: Motion.standard,
            alignment: 0.85,
          );
        }
      });
    }
  }

  /// Adds an empty line at the end, brings it into view and starts typing.
  void _addLine({required bool isHeader}) {
    final line = _newLine(isHeader: isHeader);
    setState(() => _ingredients.add(line));
    _syncDirty();
    // Asked of the line itself: a field only takes the cursor on its own
    // when no other one has it.
    line.focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final quickCtx = _quickAddKey.currentContext;
      if (quickCtx != null) {
        Scrollable.ensureVisible(
          quickCtx,
          duration: Motion.base,
          curve: Motion.standard,
          alignment: 0.85,
        );
        return;
      }
      if (!_ingredientsScroll.hasClients) return;
      _ingredientsScroll.animateTo(
        _ingredientsScroll.position.maxScrollExtent,
        duration: Motion.base,
        curve: Motion.standard,
      );
    });
  }

  Widget _ingredientList() {
    final c = context.appColors;
    return SliverReorderableList(
      itemCount: _ingredients.length,
      proxyDecorator: (child, index, animation) => Material(
        elevation: 4,
        color: c.card,
        borderRadius: Radii.lgAll,
        child: child,
      ),
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (oldIndex < newIndex) newIndex -= 1;
          _ingredients.insert(newIndex, _ingredients.removeAt(oldIndex));
        });
        _syncDirty();
      },
      itemBuilder: (context, index) {
        final line = _ingredients[index];
        return _IngredientLine(
          key: ValueKey(line.id),
          index: index,
          line: line,
          linkedRecipes: [for (final info in _ingredientLinksMap[line.id] ?? const []) info.recipe],
          onChanged: (text) => _lineChanged(line, text),
          onSubmitted: () => _submitLine(line),
          onDelete: () {
            setState(() {
              _ingredients.remove(line);
              _removedLines.add(line);
            });
            _syncDirty();
          },
          onLinkRecipe: _isEditing && !line.isHeader ? () => _showLinkRecipePicker(line.id, line.text) : null,
          onToggleHeader: () {
            setState(() => line.isHeader = !line.isHeader);
            _syncDirty();
          },
        );
      },
    );
  }

  Future<void> _calculateNutrition() async {
    final l10n = AppLocalizations.of(context)!;
    _commitQuickAddIngredient();

    final activeIngredients = _ingredients.where((i) => i.text.trim().isNotEmpty && !i.isHeader).toList();

    if (activeIngredients.isEmpty) {
      AppSnackbar.info(context, l10n.ingredientsEmpty);
      return;
    }

    // Proceed directly - user can cancel via the save button if they don't want changes
    setState(() => _isCalculatingNutrition = true);

    try {
      final ingredients = activeIngredients.map((ing) {
        final parsed = ing.fields;
        return Ingredient(id: ing.id, recipeId: widget.recipeId ?? 'new', sortOrder: 0, name: parsed.name, amount: parsed.amount, unit: parsed.unit, notes: parsed.notes);
      }).toList();

      final result = await NutritionCalculationSheet.show(
          context: context,
          ingredients: ingredients,
          servings: _servingsController.text.isNotEmpty ? _servingsController.text : '1',
          existingNutrition: null,
          recipeId: widget.recipeId
      );

      if (result != null && mounted) {
        setState(() => _nutrition = result);
        _syncDirty();
        AppSnackbar.info(context, l10n.nutritionCalculated);
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, friendlyError(l10n, e, what: l10n.nutritionCalculationFailed));
    } finally {
      if (mounted) setState(() => _isCalculatingNutrition = false);
    }
  }

  // ============ LINKED RECIPE MANAGEMENT ============

  Future<void> _showLinkRecipePicker(String ingredientId, String ingredientName) async {
    if (widget.recipeId == null) return;
    final recipeDao = ref.read(recipeDaoProvider);
    final allRecipes = await recipeDao.getAllRecipes();
    final currentRecipe = await recipeDao.getRecipeById(widget.recipeId!);
    final cookbookId = currentRecipe?.cookbookId ?? '';
    final currentLinkInfos = _ingredientLinksMap[ingredientId] ?? [];
    final currentLinks = currentLinkInfos.map((info) => info.recipe).toList();
    final linkedIds = currentLinks.map((r) => r.id).toSet();

    // Split into same cookbook and other cookbooks
    final sameCookbook = allRecipes
        .where((r) => r.id != widget.recipeId && !linkedIds.contains(r.id) && r.cookbookId == cookbookId)
        .toList();
    final otherCookbooks = allRecipes
        .where((r) => r.id != widget.recipeId && !linkedIds.contains(r.id) && r.cookbookId != cookbookId)
        .toList();

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _RecipeLinkScreen(
          available: sameCookbook,
          otherCookbookRecipes: otherCookbooks,
          currentlyLinked: currentLinks,
          ingredientName: ingredientName,
          cookbookId: cookbookId,
          onLink: (recipe) async {
            await _linkRecipeToIngredient(ingredientId, recipe);
          },
          onLinkFromOtherCookbook: (recipe) async {
            // Duplicate the recipe into this cookbook first, then link
            final newId = 'recipe_${DateTime.now().millisecondsSinceEpoch}';
            await recipeDao.duplicateRecipe(recipe.id, newId: newId, targetCookbookId: cookbookId);
            final copied = await recipeDao.getRecipeById(newId);
            if (copied != null) {
              await _linkRecipeToIngredient(ingredientId, copied);
            }
          },
          onUnlink: (id) async {
            await _unlinkRecipeFromIngredient(ingredientId, id);
          },
        ),
      ),
    );

    // Refresh links when returning
    if (mounted && widget.recipeId != null) {
      final linksMap = await recipeDao.getIngredientLinksMap(widget.recipeId!);
      setState(() {
        _ingredientLinksMap = linksMap;
      });
    }
  }

  Future<void> _linkRecipeToIngredient(String ingredientId, Recipe recipe) async {
    if (widget.recipeId == null) return;
    final recipeDao = ref.read(recipeDaoProvider);
    try {
      await recipeDao.addIngredientRecipeLink(widget.recipeId!, ingredientId, recipe.id);
      final linksMap = await recipeDao.getIngredientLinksMap(widget.recipeId!);
      setState(() {
        _ingredientLinksMap = linksMap;
      });
    } catch (e) {
      if (mounted) AppSnackbar.error(context, friendlyError(AppLocalizations.of(context)!, e));
    }
  }

  Future<void> _unlinkRecipeFromIngredient(String ingredientId, String linkedId) async {
    if (widget.recipeId == null) return;
    final recipeDao = ref.read(recipeDaoProvider);
    await recipeDao.removeIngredientRecipeLink(widget.recipeId!, ingredientId, linkedId);
    final linksMap = await recipeDao.getIngredientLinksMap(widget.recipeId!);
    setState(() {
      _ingredientLinksMap = linksMap;
    });
  }

  /// Shows the details tab with the cursor in the field of [focus].
  void _goToDetail(FocusNode focus) {
    final anchor = _tabAnchor.currentContext;
    final tabController = anchor != null ? DefaultTabController.maybeOf(anchor) : null;
    if (tabController != null) {
      tabController.animateTo(0);
      focus.requestFocus();
      return;
    }
    focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = focus.context;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: Motion.base,
          curve: Motion.standard,
          alignment: 0.2,
        );
      }
    });
  }

  bool _canWriteCookbook(String cookbookId) =>
      !CollabService.instance.isCollabCookbook(cookbookId) ||
      CollabService.instance.canEditCookbook(cookbookId);

  Future<void> _saveRecipe() async {
    final l10n = AppLocalizations.of(context)!;
    _commitQuickAddIngredient();
    if (_titleController.text.trim().isEmpty) {
      setState(() => _titleMissing = true);
      AppSnackbar.info(context, l10n.recipeTitleMissing);
      _goToDetail(_titleFocus);
      return;
    }
    final loadedExtras = RecipeExtras.parse(_loadedRecipe?.extrasJson);
    final videoText = _videoController.text.trim();
    final String? videoUrl;
    if (videoText == (loadedExtras.videoUrl ?? '')) {
      videoUrl = loadedExtras.videoUrl;
    } else {
      videoUrl = videoText.isEmpty ? null : videoLinkOf(videoText)?.toString();
      if (videoText.isNotEmpty && videoUrl == null) {
        setState(() => _videoInvalid = true);
        AppSnackbar.info(context, l10n.videoLinkInvalid);
        _goToDetail(_videoFocus);
        return;
      }
    }
    // Nothing changed: leave the recipe exactly as it is, its date too.
    if (_loadedRecipe != null && !_hasUnsavedChanges) {
      AppSnackbar.success(context, l10n.recipeUpdated);
      popOrGo(context, '/recipe/${widget.recipeId}', true);
      return;
    }

    // Fail fast before copying/uploading photos if shared cookbook access was
    // revoked or downgraded to read-only while the editor was open.
    final preCheckCookbooks = <String>{
      if (_isEditing && _loadedRecipe != null) _loadedRecipe!.cookbookId,
      if (widget.cookbookId != null) widget.cookbookId!,
      if (!_isEditing) widget.cookbookId ?? 'starter',
    };
    if (preCheckCookbooks.any((cid) => !_canWriteCookbook(cid))) {
      AppSnackbar.error(context, l10n.bookScanReadOnly);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final recipeDao = ref.read(recipeDaoProvider);
      final tagsDao = ref.read(tagsDaoProvider);
      final prepTime = int.tryParse(_prepTimeController.text.trim());
      final cookTime = int.tryParse(_cookTimeController.text.trim());

      // Stable recipe id up-front so the main image can be persisted (and named
      // by recipe) before the create/edit branches below run.
      final recipeId = _isEditing
          ? widget.recipeId!
          : 'recipe_${DateTime.now().millisecondsSinceEpoch}';

      if (_isEditing && await recipeDao.getRecipeById(recipeId) == null) {
        if (mounted) AppSnackbar.error(context, l10n.enhanceRecipeDeleted);
        return;
      }

      String? finalImagePath = _imagePath;
      // Whether the user actually changed the image this session. If not, we
      // must NOT touch it — re-copying/re-uploading an unchanged image is what
      // broke long-standing photos on an unrelated edit (a self-copy can
      // truncate the file to 0 bytes).
      bool imageChanged = !_isEditing || _imagePath != _originalImagePath;

      if (_imageUrl != null && _imagePath == null) {
        finalImagePath = await _downloadImage(_imageUrl!, recipeId);
        imageChanged = true;
      }
      // Persist a picked/cropped main image out of the OS temp/cache dir into
      // permanent app storage (mirrors step images). Without this the DB kept a
      // temp path that the OS later evicts — cards fell back to the placeholder
      // and the detail hero went black. Only runs when the image changed.
      if (imageChanged &&
          finalImagePath != null &&
          !finalImagePath.startsWith('http') &&
          !ImageService.isServerPath(finalImagePath)) {
        finalImagePath = await _copyMainImage(finalImagePath, recipeId) ?? finalImagePath;
        RecipeImage.invalidatePath(finalImagePath);
      }

      // LOCAL-FIRST: the local file stays in imagePath — this device never
      // depends on the backend to show its own photo. The cloud copy goes to
      // imageServerPath (sync-only; other devices pull it from there).
      String? serverImagePath;
      if (imageChanged &&
          finalImagePath != null &&
          !ImageService.isServerPath(finalImagePath) &&
          AuthService.instance.isSignedIn &&
          ref.read(subscriptionProvider).tier.hasCloudSync) {
        final uploadResult = await ImageService.instance.uploadFile(File(finalImagePath));
        if (uploadResult != null) {
          serverImagePath = uploadResult.path;
        }
        // Upload failed → imageServerPath is cleared below: better no cloud
        // copy than a stale one showing the OLD photo on other devices.
      }
      // A server-shaped imagePath (pulled recipe, no local copy) is its own
      // cloud reference — carry it over.
      if (imageChanged &&
          finalImagePath != null &&
          ImageService.isServerPath(finalImagePath)) {
        serverImagePath = finalImagePath;
      }

      final nutritionJson = _nutrition != null && identical(_nutrition, _loadedNutrition)
          ? _loadedRecipe?.nutritionJson
          : _nutrition != null && _nutrition!.isNotEmpty
              ? jsonEncode(_nutrition!.toJson())
              : null;

      // The further photos are kept the way the main one is.
      final photos = <RecipePhoto>[];
      for (final (i, photo) in _photos.indexed) {
        final path = photo.path;
        if (path == null || ImageService.isServerPath(path) || path.startsWith('http')) {
          photos.add(photo);
          continue;
        }
        photos.add(RecipePhoto(
          id: photo.id,
          path: await _copyMainImage(path, '${recipeId}_photo$i') ?? path,
          serverPath: photo.serverPath,
        ));
      }

      // Ingredients. Reuse each row's STABLE id (loaded from the DB, or
      // minted when the row was added) rather than a position-derived one, so
      // recipe_links keyed on the ingredient id survive edits, reorders and
      // header insert/remove. A position id (recipeId_ing_$i) silently broke
      // every linked ingredient whenever the list shifted. Fall back to a
      // collision-proof id only for empty/duplicate carried ids.
      final ingredientRows = <IngredientsCompanion>[];
      final usedIngIds = <String>{};
      for (var i = 0; i < _ingredients.length; i++) {
        if (_ingredients[i].text.trim().isNotEmpty) {
          var ingId = _ingredients[i].id;
          if (ingId.isEmpty || usedIngIds.contains(ingId)) {
            ingId = '${recipeId}_ing_${i}_${DateTime.now().microsecondsSinceEpoch}';
          }
          usedIngIds.add(ingId);
          if (_ingredients[i].isHeader) {
            // Save header as ingredient with __header__ marker
            ingredientRows.add(IngredientsCompanion.insert(id: ingId, recipeId: recipeId, sortOrder: i, name: _ingredients[i].text.trim(), amount: const drift.Value(null), unit: const drift.Value(null), notes: const drift.Value('__header__')));
          } else {
            final parsed = _ingredients[i].fields;
            ingredientRows.add(IngredientsCompanion.insert(id: ingId, recipeId: recipeId, sortOrder: i, name: parsed.name, amount: drift.Value(parsed.amount), unit: drift.Value(parsed.unit), notes: drift.Value(parsed.notes)));
          }
        }
      }

      // Steps with images. Their photos are copied into the app's folder and
      // uploaded BEFORE anything is written: the old steps used to be deleted
      // first, so a slow or failed upload left the recipe without them.
      final stepRows = <StepsCompanion>[];
      final documentsDir = _steps.any((s) => s.imagePath != null)
          ? (await getApplicationDocumentsDirectory()).path
          : '';
      for (var i = 0; i < _steps.length; i++) {
        final step = _steps[i];
        if (step.instruction.trim().isNotEmpty) {
          // A picked photo (a temp file) is copied into the step photo folder
          // under a name of its own; one already kept there stays as it is.
          String? stepImagePath = step.imagePath;
          if (stepImagePath != null &&
              !ImageService.isServerPath(stepImagePath) &&
              !stepImagePath.startsWith('http')) {
            stepImagePath = await keepStepImage(
              stepImagePath,
              documentsDir: documentsDir,
              recipeId: recipeId,
              copyKept: !_isEditing,
            );
          }
          final stepServerPath = await _stepServerPathFor(stepImagePath);
          // What this page does not show stays, as long as the step does.
          final loaded = _loadedSteps[step.id];
          final kept = loaded != null && loaded.instruction.trim() == step.instruction.trim() ? loaded : null;
          stepRows.add(StepsCompanion.insert(
            id: '${recipeId}_step_$i',
            recipeId: recipeId,
            sortOrder: i,
            instruction: step.instruction.trim(),
            durationMinutes: drift.Value(kept?.durationMinutes),
            imagePath: drift.Value(stepImagePath),
            imageServerPath: drift.Value(stepServerPath),
            notes: drift.Value(step.isHeader ? '__header__' : (kept?.notes == '__header__' ? null : kept?.notes)),
          ));
        }
      }

      final editedMyNotes = _normalizeMyNotes(_myNotesController.text);
      final myNotesChanged = !_isEditing || editedMyNotes != _initialMyNotes;

      // The recipe and everything under it go in together or not at all.
      var permissionDenied = false;
      var recipeMissing = false;
      await recipeDao.transaction(() async {
        if (_isEditing) {
          final liveRow = await recipeDao.getRecipeById(recipeId);
          if (liveRow == null) {
            recipeMissing = true;
            return;
          }
          final checkCookbooks = <String>{
            liveRow.cookbookId,
            if (_loadedRecipe != null) _loadedRecipe!.cookbookId,
            if (widget.cookbookId != null) widget.cookbookId!,
          };
          if (checkCookbooks.any((cid) => !_canWriteCookbook(cid))) {
            permissionDenied = true;
            return;
          }
          // The row's own extras, not the loaded ones: the cooking log, a
          // photo's cloud copy, or personal myNotes may have been written
          // meanwhile. Only overwrite myNotes when the user actually changed
          // the My notes field during this edit session.
          final extras = RecipeExtras.parse(liveRow.extrasJson);
          final uploaded = {for (final p in extras.photos) (p.id, p.path): p.serverPath};
          final recipe = RecipesCompanion(
            extrasJson: drift.Value(extras.copyWith(
              videoUrl: () => videoUrl,
              myNotes: myNotesChanged ? () => editedMyNotes : null,
              photos: [
                for (final p in photos)
                  RecipePhoto(id: p.id, path: p.path, serverPath: uploaded[(p.id, p.path)] ?? p.serverPath),
              ],
            ).encode()),
            title: drift.Value(_titleController.text.trim()),
            description: drift.Value(_descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim()),
            servings: drift.Value(_servingsController.text.trim().isEmpty ? null : _servingsController.text.trim()),
            prepTimeMinutes: drift.Value(prepTime),
            cookTimeMinutes: drift.Value(cookTime),
            sourceUrl: drift.Value(_sourceUrlController.text.trim().isEmpty ? null : _sourceUrlController.text.trim()),
            imagePath: drift.Value(finalImagePath),
            // Only touch the cloud copy when the image actually changed;
            // otherwise keep whatever imageServerPath the row already has.
            imageServerPath: imageChanged
                ? drift.Value(serverImagePath)
                : const drift.Value.absent(),
            courseId: drift.Value(_selectedCourseId),
            categoryId: drift.Value(_selectedCategoryId),
            // Never rated is not the same as no stars.
            rating: drift.Value(_rating == 0 ? (_loadedRecipe?.rating == null ? null : 0) : _rating),
            notes: drift.Value(_notesController.text.trim().isEmpty ? null : _notesController.text.trim()),
            nutritionJson: drift.Value(nutritionJson),
            updatedAt: drift.Value(DateTime.now()),
          );
          await recipeDao.updateRecipeFields(recipeId, recipe);
          await recipeDao.deleteIngredientsForRecipe(recipeId);
          await recipeDao.deleteStepsForRecipe(recipeId);
        } else {
          final targetCookbookId = widget.cookbookId ?? 'starter';
          if (!_canWriteCookbook(targetCookbookId)) {
            permissionDenied = true;
            return;
          }
          await recipeDao.insertRecipe(RecipesCompanion.insert(
            id: recipeId,
            cookbookId: targetCookbookId,
            title: _titleController.text.trim(),
            description: drift.Value(_descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim()),
            servings: drift.Value(_servingsController.text.trim().isEmpty ? null : _servingsController.text.trim()),
            prepTimeMinutes: drift.Value(prepTime),
            cookTimeMinutes: drift.Value(cookTime),
            sourceUrl: drift.Value(_sourceUrlController.text.trim().isEmpty ? null : _sourceUrlController.text.trim()),
            imagePath: drift.Value(finalImagePath),
            imageServerPath: drift.Value(serverImagePath),
            courseId: drift.Value(_selectedCourseId),
            categoryId: drift.Value(_selectedCategoryId),
            rating: drift.Value(_rating),
            notes: drift.Value(_notesController.text.trim().isEmpty ? null : _notesController.text.trim()),
            nutritionJson: drift.Value(nutritionJson),
            extrasJson: drift.Value(
              RecipeExtras(
                videoUrl: videoUrl,
                photos: photos,
                myNotes: editedMyNotes,
              ).encode(),
            ),
            lastViewedAt: drift.Value(DateTime.now()),
          ));
        }
        for (final row in ingredientRows) {
          await recipeDao.insertIngredient(row);
        }
        for (final row in stepRows) {
          await recipeDao.insertStep(row);
        }
        await tagsDao.setTagsForRecipe(recipeId, _selectedTagIds);
      });
      if (recipeMissing) {
        if (mounted) AppSnackbar.error(context, l10n.enhanceRecipeDeleted);
        return;
      }
      if (permissionDenied) {
        if (mounted) AppSnackbar.error(context, l10n.bookScanReadOnly);
        return;
      }
      if (myNotesChanged) {
        ref.read(myNotesRevisionProvider.notifier).state++;
      }

      // If this recipe lives in a shared cookbook I can edit, flag it so the
      // next sync pushes the change to the owner + other members, then kick a
      // sync so the write-back happens promptly.
      final savedRecipe = await recipeDao.getRecipeById(recipeId);
      if (savedRecipe != null && CollabService.instance.canEditCookbook(savedRecipe.cookbookId)) {
        await CollabService.instance.markRecipeDirty(recipeId);
        unawaited(SyncService.instance.sync());
      }

      // ── Auto-link sub-recipe references ──
      // Scan ingredient names for [[Recipe Name]] / "see X recipe" patterns
      // and create links to matching recipes in the same cookbook.
      AutoLinkResult? autoLinkResult;
      if (widget.cookbookId != null) {
        try {
          final db = ref.read(databaseProvider);
          final savedIngredients = await recipeDao.getIngredientsForRecipe(recipeId);
          autoLinkResult = await SubRecipeAutoLinker.autoLinkIngredients(
            db: db,
            recipeId: recipeId,
            cookbookId: widget.cookbookId!,
            ingredients: savedIngredients,
          );
        } catch (e) {
          debugPrint('[AutoLink] Failed: $e');
        }
      }

      if (mounted) {
        // Capture router before popping so the View callback works
        final router = GoRouter.of(context);
        var message = _isEditing ? l10n.recipeUpdated : l10n.successSaved;
        // Append auto-link summary if anything got linked
        if (autoLinkResult != null && autoLinkResult.linkedTitles.isNotEmpty) {
          message = '$message. ${l10n.autoLinkedSubRecipes(autoLinkResult.linkedTitles.length)}';
        }
        final savedRecipeId = recipeId;

        // Show the snackbar BEFORE popping, on this screen's context (which has
        // a valid Overlay ancestor). rootOverlay:true inserts it into the
        // app-level overlay, so it stays visible on the screen revealed by the
        // pop. Showing it afterwards via rootNavigatorKey.currentContext threw
        // "No Overlay found" — that context's overlay is a descendant.
        //
        // View pushes, so back from the recipe returns to the page under the
        // editor. A `go` left the recipe as the only page in the shell, and its
        // back button then emptied it (a blank window on desktop). Skip it when
        // that recipe is already showing (it was edited from its own page).
        AppSnackbar.successWithAction(
          context,
          message,
          actionLabel: l10n.actionView,
          onAction: () {
            if (router.state.uri.path != '/recipe/$savedRecipeId') {
              router.push('/recipe/$savedRecipeId');
            }
          },
        );

        // Opened where there is nothing under it (a web refresh), show the
        // recipe instead: a throwing pop read as a failed save, and saving
        // again made a second copy.
        popOrGo(context, '/recipe/$savedRecipeId', true);

        // TODO: Kitchen Buddy hidden for now
        // if (!_isEditing) {
        //   final isImported = widget.importedData != null;
        //   if (isImported) {
        //     KitchenBuddyIntegration.onRecipeImported(ref);
        //   } else {
        //     KitchenBuddyIntegration.onRecipeSaved(ref);
        //   }
        // }
      }
    } catch (e) {
      if (mounted) AppSnackbar.error(context, l10n.errorSavingRecipe(friendlyReason(l10n, e)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<String?> _downloadImage(String url, String recipeId) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) return null;
      final dir = await getApplicationDocumentsDirectory();
      final ext = p.extension(url).split('?').first;
      final filename = 'recipe_$recipeId${ext.isEmpty ? '.jpg' : ext}';
      final file = File(p.join(dir.path, 'images', filename));
      await file.parent.create(recursive: true);
      await file.writeAsBytes(response.bodyBytes);
      return file.path;
    } catch (e) { return null; }
  }

  /// Copy a picked/cropped main recipe image out of the OS temp/cache dir into
  /// permanent app-documents storage so it survives after the picker's temp
  /// file is evicted. Returns the new permanent path, or null on failure.
  /// No-ops (returns the source) if the file is already under the images dir.
  /// Resolve the cloud copy for a step image (LOCAL-FIRST: the local path
  /// stays in Steps.imagePath; this only feeds Steps.imageServerPath so other
  /// devices can pull the picture). Reuses a known cloud copy for unchanged
  /// images; uploads once for new ones; null when signed out / no cloud sync
  /// / upload failed.
  Future<String?> _stepServerPathFor(String? localPath) async {
    if (localPath == null || localPath.isEmpty) return null;
    // A pulled recipe with no local copy: the path IS the cloud reference.
    if (ImageService.isServerPath(localPath)) return localPath;
    final known = _stepServerPaths[localPath];
    if (known != null) return known;
    if (!AuthService.instance.isSignedIn ||
        !ref.read(subscriptionProvider).tier.hasCloudSync) {
      return null;
    }
    final file = File(localPath);
    if (!file.existsSync()) return null;
    final up = await ImageService.instance.uploadFile(file);
    if (up != null) _stepServerPaths[localPath] = up.path;
    return up?.path;
  }

  Future<String?> _copyMainImage(String sourcePath, String recipeId) async {
    try {
      final src = File(sourcePath);
      if (!src.existsSync()) return null; // source already gone — nothing to save
      final dir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(dir.path, 'images'));
      // Already a persisted app image? Keep it as-is — never re-copy it (a
      // copy onto the same file truncates it to 0 bytes).
      if (p.equals(src.parent.path, imagesDir.path)) return sourcePath;
      await imagesDir.create(recursive: true);
      final ext = p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
      // Unique filename per save: a NEW path means replacing a photo dodges
      // Flutter's image cache (a reused path would keep showing the OLD photo),
      // and it guarantees src != dest so the copy can never truncate the source.
      final destPath = p.join(imagesDir.path,
          'recipe_${recipeId}_${DateTime.now().millisecondsSinceEpoch}$ext');
      if (p.equals(sourcePath, destPath)) return sourcePath; // paranoia
      await src.copy(destPath);
      return destPath;
    } catch (e) {
      debugPrint('[Recipe] main image copy failed: $e');
      return null;
    }
  }

}

// ============ DATA MODELS ============

/// A line of the ingredient list while it is edited.
class _SimpleIngredient {
  _SimpleIngredient({required this.id, String text = '', this.isHeader = false, this.original})
      : controller = TextEditingController(text: text);

  /// The line of a stored ingredient (a section header is stored as one too).
  factory _SimpleIngredient.of(Ingredient ingredient) {
    final header = ingredient.notes == '__header__';
    return _SimpleIngredient(
      id: ingredient.id,
      text: header ? ingredient.name : ingredientLineText(ingredient),
      isHeader: header,
      original: header ? null : ingredient,
    );
  }

  final String id;
  final TextEditingController controller;
  final FocusNode focus = FocusNode();
  bool isHeader; // Section header/divider (not a real ingredient)

  /// The ingredient as it was loaded.
  final Ingredient? original;

  String get text => controller.text;

  /// What the line is stored as. One nobody changed is stored as it was: an
  /// import may have split it better than its one line can be split again.
  IngredientFields get fields {
    final o = original;
    if (o != null && text == ingredientLineText(o)) {
      return (amount: o.amount, unit: o.unit, name: o.name, notes: o.notes);
    }
    return splitIngredientLine(text);
  }

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

// ============ HELPER WIDGETS ============

class ImprovedNutritionSection extends StatefulWidget {
  final NutritionData? nutrition;
  final int servingsCount;
  final bool isCalculating;
  final VoidCallback onCalculate;
  final VoidCallback onClear;
  final bool showExpandedByDefault;

  const ImprovedNutritionSection({
    super.key,
    required this.nutrition,
    required this.servingsCount,
    required this.isCalculating,
    required this.onCalculate,
    required this.onClear,
    this.showExpandedByDefault = false,
  });

  @override
  State<ImprovedNutritionSection> createState() => _ImprovedNutritionSectionState();
}

class _ImprovedNutritionSectionState extends State<ImprovedNutritionSection> {
  bool _showPerServing = true;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.showExpandedByDefault;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (widget.nutrition == null || widget.nutrition!.isEmpty) {
      return _CalculateNutritionCard(
        isCalculating: widget.isCalculating,
        onCalculate: widget.onCalculate,
      );
    }

    final servings = widget.servingsCount > 0 ? widget.servingsCount : 1;
    // Stored as the recipe's total or, entered by hand before 2.1.1, as one
    // serving: read both ways the recipe page reads them.
    final perServing = widget.nutrition!.perServingOf(servings);
    final total = widget.nutrition!.totalOf(servings);
    final shown = _showPerServing ? perServing : total;

    // Calculate display values based on toggle
    final displayCalories = shown.calories ?? (_showPerServing ? null : 0);
    final displayProtein = shown.protein ?? (_showPerServing ? null : 0);
    final displayCarbs = shown.carbohydrates ?? (_showPerServing ? null : 0);
    final displayFat = shown.fat ?? (_showPerServing ? null : 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with all 3 values summary
          _NutritionSummaryHeader(
            servingsCount: servings,
            totalCalories: total.calories ?? 0,
            caloriesPerServing: perServing.calories ?? 0,
            theme: theme,
          ),

          const SizedBox(height: 12),

          // Toggle: Per Serving / Total
          _ViewToggle(
            showPerServing: _showPerServing,
            onChanged: (value) => setState(() => _showPerServing = value),
            theme: theme,
            l10n: l10n,
          ),

          const SizedBox(height: 16),

          // Macro donut chart
          _MacroDonutChart(
            calories: displayCalories ?? 0,
            protein: displayProtein ?? 0,
            carbs: displayCarbs ?? 0,
            fat: displayFat ?? 0,
            theme: theme,
          ),

          const SizedBox(height: 16),

          // Macro chips row
          Row(
            children: [
              Expanded(child: _MacroChip(
                label: l10n.nutritionProtein,
                value: displayProtein,
                unit: 'g',
                color: const Color(0xFF4CAF50),
                theme: theme,
              )),
              const SizedBox(width: 8),
              Expanded(child: _MacroChip(
                label: l10n.nutritionCarbs,
                value: displayCarbs,
                unit: 'g',
                color: const Color(0xFF2196F3),
                theme: theme,
              )),
              const SizedBox(width: 8),
              Expanded(child: _MacroChip(
                label: l10n.nutritionFat,
                value: displayFat,
                unit: 'g',
                color: const Color(0xFFFF9800),
                theme: theme,
              )),
            ],
          ),

          // Expanded nutrition info (optional)
          if (_isExpanded) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _ExpandedNutritionInfo(
              nutrition: shown,
              multiplier: 1.0,
              theme: theme,
              l10n: l10n,
            ),
          ],

          const SizedBox(height: 16),

          // Action buttons row
          Row(
            children: [
              // Expand/collapse button
              TextButton.icon(
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                icon: Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                ),
                label: Text(_isExpanded ? l10n.nutritionLessInfo : l10n.nutritionMoreInfo),
              ),
              const Spacer(),
              // Recalculate button (no confirmation needed)
              OutlinedButton.icon(
                onPressed: widget.isCalculating ? null : widget.onCalculate,
                icon: widget.isCalculating
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.refresh, size: 18),
                label: Text(l10n.nutritionRecalculate),
              ),
              const SizedBox(width: 8),
              // Clear button
              IconButton(
                onPressed: widget.onClear,
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.actionDelete,
                style: IconButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============ SUMMARY HEADER ============

class _NutritionSummaryHeader extends StatelessWidget {
  final int servingsCount;
  final double totalCalories;
  final double caloriesPerServing;
  final ThemeData theme;

  const _NutritionSummaryHeader({
    required this.servingsCount,
    required this.totalCalories,
    required this.caloriesPerServing,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryItem(
            value: servingsCount.toString(),
            label: AppLocalizations.of(context)!.recipeFieldServings,
            icon: Icons.restaurant,
            theme: theme,
          ),
          Container(
            width: 1,
            height: 40,
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
          _SummaryItem(
            value: '${totalCalories.round()}',
            label: AppLocalizations.of(context)!.totalCalories,
            icon: Icons.local_fire_department,
            theme: theme,
          ),
          Container(
            width: 1,
            height: 40,
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
          _SummaryItem(
            value: '${caloriesPerServing.round()}',
            label: AppLocalizations.of(context)!.caloriesPerServing,
            icon: Icons.person,
            theme: theme,
            isPrimary: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final ThemeData theme;
  final bool isPrimary;

  const _SummaryItem({
    required this.value,
    required this.label,
    required this.icon,
    required this.theme,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isPrimary
                  ? theme.accentText
                  : theme.colorScheme.outline,
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isPrimary ? theme.accentText : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

// ============ VIEW TOGGLE ============

class _ViewToggle extends StatelessWidget {
  final bool showPerServing;
  final ValueChanged<bool> onChanged;
  final ThemeData theme;
  final AppLocalizations l10n;

  const _ViewToggle({
    required this.showPerServing,
    required this.onChanged,
    required this.theme,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleOption(
              label: l10n.nutritionPerServing,
              isSelected: showPerServing,
              onTap: () => onChanged(true),
              theme: theme,
            ),
          ),
          Expanded(
            child: _ToggleOption(
              label: l10n.nutritionTotal,
              isSelected: !showPerServing,
              onTap: () => onChanged(false),
              theme: theme,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;

  const _ToggleOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Clickable(
      onTap: onTap,
      selected: isSelected,
      focusRadius: BorderRadius.circular(20),
      builder: (context, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ============ MACRO DONUT CHART ============

class _MacroDonutChart extends StatelessWidget {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final ThemeData theme;

  const _MacroDonutChart({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate percentages (protein=4cal/g, carbs=4cal/g, fat=9cal/g)
    final proteinCal = protein * 4;
    final carbsCal = carbs * 4;
    final fatCal = fat * 9;
    final total = proteinCal + carbsCal + fatCal;

    if (total == 0) {
      return const SizedBox(height: 80);
    }

    final proteinPct = proteinCal / total;
    final carbsPct = carbsCal / total;
    final fatPct = fatCal / total;

    return SizedBox(
      height: 100,
      child: Row(
        children: [
          // Donut chart
          SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: _DonutPainter(
                proteinPct: proteinPct,
                carbsPct: carbsPct,
                fatPct: fatPct,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${calories.round()}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.calAbbrev,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          // Legend
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(
                  color: const Color(0xFF4CAF50),
                  label: AppLocalizations.of(context)!.nutritionProtein,
                  percentage: (proteinPct * 100).round(),
                  theme: theme,
                ),
                const SizedBox(height: 8),
                _LegendItem(
                  color: const Color(0xFF2196F3),
                  label: AppLocalizations.of(context)!.nutritionCarbs,
                  percentage: (carbsPct * 100).round(),
                  theme: theme,
                ),
                const SizedBox(height: 8),
                _LegendItem(
                  color: const Color(0xFFFF9800),
                  label: AppLocalizations.of(context)!.nutritionFat,
                  percentage: (fatPct * 100).round(),
                  theme: theme,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double proteinPct;
  final double carbsPct;
  final double fatPct;

  _DonutPainter({
    required this.proteinPct,
    required this.carbsPct,
    required this.fatPct,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 12.0;
    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw background
    paint.color = Colors.grey.withValues(alpha: 0.2);
    canvas.drawCircle(center, radius - strokeWidth / 2, paint);

    // Draw segments
    var startAngle = -math.pi / 2; // Start from top

    // Protein (green)
    if (proteinPct > 0) {
      paint.color = const Color(0xFF4CAF50);
      final sweepAngle = 2 * math.pi * proteinPct;
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }

    // Carbs (blue)
    if (carbsPct > 0) {
      paint.color = const Color(0xFF2196F3);
      final sweepAngle = 2 * math.pi * carbsPct;
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }

    // Fat (orange)
    if (fatPct > 0) {
      paint.color = const Color(0xFFFF9800);
      final sweepAngle = 2 * math.pi * fatPct;
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int percentage;
  final ThemeData theme;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.percentage,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: theme.textTheme.bodySmall),
        const Spacer(),
        Text(
          '$percentage%',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ============ MACRO CHIP ============

class _MacroChip extends StatelessWidget {
  final String label;
  final double? value;
  final String unit;
  final Color color;
  final ThemeData theme;

  const _MacroChip({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = value == null
        ? '-'
        : value! < 1
        ? value!.toStringAsFixed(1)
        : value!.round().toString();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$displayValue$unit',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.readable(color),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ============ EXPANDED NUTRITION INFO ============

class _ExpandedNutritionInfo extends StatelessWidget {
  final NutritionData nutrition;
  final double multiplier;
  final ThemeData theme;
  final AppLocalizations l10n;

  const _ExpandedNutritionInfo({
    required this.nutrition,
    required this.multiplier,
    required this.theme,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.recipeEditDetailedNutrition,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _NutritionRow(label: l10n.nutritionSaturatedFat, value: nutrition.saturatedFat, unit: 'g', multiplier: multiplier, theme: theme),
        _NutritionRow(label: l10n.nutritionFiber, value: nutrition.fiber, unit: 'g', multiplier: multiplier, theme: theme),
        _NutritionRow(label: l10n.nutritionSugar, value: nutrition.sugar, unit: 'g', multiplier: multiplier, theme: theme),
        _NutritionRow(label: l10n.nutritionSodium, value: nutrition.sodium, unit: 'mg', multiplier: multiplier, theme: theme),
        _NutritionRow(label: l10n.nutritionCholesterol, value: nutrition.cholesterol, unit: 'mg', multiplier: multiplier, theme: theme),
      ],
    );
  }
}

class _NutritionRow extends StatelessWidget {
  final String label;
  final double? value;
  final String unit;
  final double multiplier;
  final ThemeData theme;

  const _NutritionRow({
    required this.label,
    required this.value,
    required this.unit,
    required this.multiplier,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = value == null
        ? '-'
        : ((value! * multiplier) < 1
        ? (value! * multiplier).toStringAsFixed(1)
        : (value! * multiplier).round().toString());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value == null ? '-' : '$displayValue$unit',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ============ CALCULATE NUTRITION CARD ============

class _CalculateNutritionCard extends StatelessWidget {
  final bool isCalculating;
  final VoidCallback onCalculate;

  const _CalculateNutritionCard({
    required this.isCalculating,
    required this.onCalculate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: isCalculating ? null : onCalculate,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: isCalculating
                  ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              )
                  : Icon(
                Icons.calculate_outlined,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.nutritionCalculate,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.accentText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.nutritionMatchingIngredients,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.accentText),
          ],
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  final String? imagePath;
  final String? defaultAssetPath;
  final ValueChanged<String?> onImageSelected;
  const _PhotoPicker({required this.imagePath, this.defaultAssetPath, required this.onImageSelected});
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final hasImage = imagePath != null;
    final hasAsset = defaultAssetPath != null;
    final showImage = hasImage || hasAsset;

    // Build the appropriate DecorationImage
    DecorationImage? decorationImage;
    if (hasImage) {
      if (ImageService.isServerPath(imagePath!)) {
        // Server-hosted image — we'll show it via a FutureBuilder below
        decorationImage = null; // handled separately
      } else {
        decorationImage = DecorationImage(image: buildFileImageProvider(imagePath!), fit: BoxFit.cover);
      }
    } else if (hasAsset) {
      decorationImage = DecorationImage(image: AssetImage(defaultAssetPath!), fit: BoxFit.cover);
    }

    return Clickable(
      onTap: () => _showImageOptions(context),
      focusRadius: Radii.cardAll,
      builder: (context, _) => Container(
        height: showImage ? 200 : null,
        constraints: showImage ? null : const BoxConstraints(minHeight: 200),
        width: double.infinity,
        padding: showImage ? null : const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.lg),
        decoration: BoxDecoration(color: context.appColors.fill, borderRadius: Radii.cardAll, image: decorationImage),
        child: !showImage
            ? Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 64, height: 64, decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(Icons.add_photo_alternate_outlined, size: 32, color: theme.accentText)),
          const SizedBox(height: 12),
          Text(l10n.addPhoto, textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(color: theme.accentText)),
          const SizedBox(height: 4),
          Text(l10n.tapToSelectPhoto, textAlign: TextAlign.center, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
        ])
            : Stack(children: [
          if (hasImage && ImageService.isServerPath(imagePath!))
            Positioned.fill(
              child: ClipRRect(
                borderRadius: Radii.cardAll,
                child: RecipeImage.large(
                  imagePath: imagePath,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          // Show "Default" badge for asset images
          if (hasAsset && !hasImage)
            Positioned(top: 8, left: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
              child: Text(l10n.defaultLabel, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            )),
          Positioned(
            top: Space.sm,
            right: Space.sm,
            child: _ImageActionButton(icon: Icons.close, tooltip: l10n.removePhoto, onTap: () => onImageSelected(null)),
          ),
          PositionedDirectional(
            start: Space.md,
            end: Space.md,
            bottom: Space.md,
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: QuietPill(
                icon: Icons.photo_camera_outlined,
                label: l10n.editChangePhoto,
                onPressed: () => _showImageOptions(context),
              ),
            ),
          ),
        ]),
      ),
    );
  }
  void _showImageOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet(context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: const Icon(Icons.photo_library), title: Text(l10n.chooseFromGallery), onTap: () { Navigator.pop(ctx); _pickImageWithPreview(context, ImageSource.gallery); }),
      if (supportsCamera) ListTile(leading: const Icon(Icons.camera_alt), title: Text(l10n.takePhoto), onTap: () { Navigator.pop(ctx); _pickImageWithPreview(context, ImageSource.camera); }),
    ])));
  }
  Future<void> _pickImageWithPreview(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source, maxWidth: 1200, maxHeight: 1200, imageQuality: 85);
    if (image != null && context.mounted) {
      final confirmed = await showImagePreviewDialog(context, image.path);
      if (confirmed != null) onImageSelected(confirmed);
    }
  }
}

class _ImageActionButton extends StatelessWidget {
  final IconData icon; final String tooltip; final VoidCallback onTap;
  const _ImageActionButton({required this.icon, required this.tooltip, required this.onTap});
  @override Widget build(BuildContext context) => Tooltip(message: tooltip, child: Material(color: Colors.black54, shape: const CircleBorder(), child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: Padding(padding: const EdgeInsets.all(8), child: Icon(icon, color: Colors.white, size: 20)))));
}

class _RatingSelector extends StatelessWidget {
  final int rating; final ValueChanged<int> onChanged;
  const _RatingSelector({required this.rating, required this.onChanged});
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.rating, style: LabeledField.labelStyle(context)),
      const SizedBox(height: Space.xs + 2),
      Row(children: List.generate(5, (index) {
        final starIndex = index + 1;
        final isSelected = starIndex <= rating;
        return Clickable(onTap: () => onChanged(starIndex == rating ? 0 : starIndex), tooltip: l10n.ratingOutOfFive(starIndex), selected: starIndex == rating, builder: (context, _) => Padding(padding: const EdgeInsets.only(right: 4), child: Icon(isSelected ? Icons.star_rounded : Icons.star_outline_rounded, color: isSelected ? context.appColors.accent : theme.colorScheme.outline, size: 36)));
      })),
    ]);
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override Widget build(BuildContext context) => Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700));
}

/// A line of the ingredient list: its words, edited where they stand, a menu
/// and a handle to move it. A section reads as a heading.
class _IngredientLine extends StatelessWidget {
  final int index;
  final _SimpleIngredient line;
  final List<Recipe> linkedRecipes;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onDelete;
  final VoidCallback? onLinkRecipe;
  final VoidCallback onToggleHeader;

  const _IngredientLine({
    super.key,
    required this.index,
    required this.line,
    required this.linkedRecipes,
    required this.onChanged,
    required this.onSubmitted,
    required this.onDelete,
    required this.onToggleHeader,
    this.onLinkRecipe,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final header = line.isHeader;
    final style = header
        ? Theme.of(context).textTheme.titleMedium!.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            )
        : TextStyle(fontSize: 16, height: 1.35, color: c.textPrimary);

    PopupMenuItem<VoidCallback> item(IconData icon, String label, VoidCallback run, {bool destructive = false}) {
      final color = destructive ? c.destructive : c.textPrimary;
      return PopupMenuItem(
        value: run,
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: Space.md),
            Flexible(child: Text(label, style: TextStyle(color: color))),
          ],
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Container(
        padding: EdgeInsets.only(top: header && index > 0 ? Space.lg : 0),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.hairline))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: line.controller,
                    focusNode: line.focus,
                    minLines: 1,
                    maxLines: 4,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    // The focus is moved in onSubmitted.
                    onEditingComplete: () {},
                    onSubmitted: (_) => onSubmitted(),
                    textCapitalization: TextCapitalization.sentences,
                    style: style,
                    decoration: InputDecoration(
                      hintText: header ? l10n.ingredientHeaderHint : l10n.ingredientPlaceholder,
                      hintStyle: style.copyWith(color: c.textTertiary, fontWeight: FontWeight.w400),
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onChanged: onChanged,
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  icon: Icon(Icons.more_vert_rounded, size: 20, color: c.textTertiary),
                  tooltip: l10n.moreLabel,
                  onSelected: (run) => run(),
                  itemBuilder: (_) => [
                    if (onLinkRecipe != null) item(Icons.link_rounded, l10n.linkRecipe, onLinkRecipe!),
                    item(
                      header ? Icons.notes_rounded : Icons.title_rounded,
                      header ? l10n.ingredientMakeIngredient : l10n.ingredientMakeHeader,
                      onToggleHeader,
                    ),
                    item(Icons.delete_outline_rounded, l10n.actionDelete, onDelete, destructive: true),
                  ],
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: SizedBox(
                    width: 36,
                    height: 48,
                    child: Icon(Icons.drag_handle_rounded, color: c.textTertiary),
                  ),
                ),
              ],
            ),
            for (final recipe in linkedRecipes)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.md),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: Radii.mdAll,
                      child: RecipeImage.thumbnail(
                        imagePath: recipe.imagePath,
                        recipeId: recipe.id,
                        recipeName: recipe.title,
                        course: recipe.courseId,
                        category: recipe.categoryId,
                        width: 28,
                        height: 28,
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        recipe.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 14.5, color: c.accentText),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NutritionSection extends StatelessWidget {
  final NutritionData? nutrition;
  final bool isCalculating;
  final VoidCallback onCalculate;
  final VoidCallback onClear;

  const _NutritionSection({
    required this.nutrition,
    required this.isCalculating,
    required this.onCalculate,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (nutrition == null) {
      return _CalculateNutritionCard(
        isCalculating: isCalculating,
        onCalculate: onCalculate,
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with calories
          Row(
            children: [
              Icon(Icons.local_fire_department, color: theme.accentText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.nutritionCalCount(nutrition!.calories?.toInt() ?? 0),
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: isCalculating ? null : onCalculate,
                tooltip: AppLocalizations.of(context)!.nutritionRecalculate,
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: onClear,
                tooltip: AppLocalizations.of(context)!.actionClear,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Macros row
          Row(
            children: [
              Expanded(child: _MacroChip(label: AppLocalizations.of(context)!.nutrientProtein, value: nutrition!.protein, unit: 'g', color: const Color(0xFF4CAF50), theme: theme)),
              const SizedBox(width: 8),
              Expanded(child: _MacroChip(label: AppLocalizations.of(context)!.nutrientCarbs, value: nutrition!.carbohydrates, unit: 'g', color: const Color(0xFF2196F3), theme: theme)),
              const SizedBox(width: 8),
              Expanded(child: _MacroChip(label: AppLocalizations.of(context)!.nutrientFat, value: nutrition!.fat, unit: 'g', color: const Color(0xFFFF9800), theme: theme)),
            ],
          ),
        ],
      ),
    );
  }
}

// ============ FULL-SCREEN RECIPE LINK PICKER ============

class _RecipeLinkScreen extends StatefulWidget {
  final List<Recipe> available; // Same cookbook recipes
  final List<Recipe> otherCookbookRecipes; // Other cookbook recipes
  final List<Recipe> currentlyLinked;
  final String ingredientName;
  final String cookbookId;
  final Future<void> Function(Recipe) onLink;
  final Future<void> Function(Recipe) onLinkFromOtherCookbook;
  final Future<void> Function(String) onUnlink;

  const _RecipeLinkScreen({
    required this.available,
    this.otherCookbookRecipes = const [],
    required this.currentlyLinked,
    required this.ingredientName,
    required this.cookbookId,
    required this.onLink,
    required this.onLinkFromOtherCookbook,
    required this.onUnlink,
  });

  @override
  State<_RecipeLinkScreen> createState() => _RecipeLinkScreenState();
}

class _RecipeLinkScreenState extends State<_RecipeLinkScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  late List<Recipe> _linked;
  late List<Recipe> _available;
  late List<Recipe> _otherCookbook;
  bool _showOtherCookbooks = false;

  @override
  void initState() {
    super.initState();
    _linked = List.from(widget.currentlyLinked);
    _available = List.from(widget.available);
    _otherCookbook = List.from(widget.otherCookbookRecipes);
    // Pre-fill search with the ingredient name to help find matching recipes
    if (widget.currentlyLinked.isEmpty) {
      _searchController.text = widget.ingredientName;
      _search = widget.ingredientName;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Word-based matching: extract meaningful words from search query,
  /// match recipes where the title contains ALL of those words.
  /// Strips parenthetical text like "(see X recipe)" and common filler words.
  static const _linkSearchStopWords = {'see', 'the', 'a', 'an', 'and', 'or', 'for', 'of', 'to', 'in', 'recipe', 'recipes'};

  List<String> get _searchWords {
    // Strip parenthetical content like "(see Strawberry Puree recipe)"
    final cleaned = _search.replaceAll(RegExp(r'\([^)]*\)'), '').toLowerCase().trim();
    return cleaned
        .split(RegExp(r'[\s,.\-—–;:!?/]+'))
        .where((w) => w.length > 1)
        .where((w) => !_linkSearchStopWords.contains(w))
        .toList();
  }

  bool _matchesSearch(String title) {
    final words = _searchWords;
    if (words.isEmpty) return true;
    final lowerTitle = title.toLowerCase();
    return words.every((w) => lowerTitle.contains(w));
  }

  List<Recipe> get _filteredAvailable {
    if (_search.isEmpty) return _available;
    return _available.where((r) => _matchesSearch(r.title)).toList();
  }

  List<Recipe> get _filteredOtherCookbook {
    if (_search.isEmpty) return _otherCookbook;
    return _otherCookbook.where((r) => _matchesSearch(r.title)).toList();
  }

  Future<void> _handleLink(Recipe recipe) async {
    await widget.onLink(recipe);
    setState(() {
      _linked.add(recipe);
      _available.removeWhere((r) => r.id == recipe.id);
    });
  }

  Future<void> _handleUnlink(Recipe recipe) async {
    await widget.onUnlink(recipe.id);
    if (!mounted) return;
    setState(() {
      _linked.removeWhere((r) => r.id == recipe.id);
      _available.add(recipe);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final filtered = _filteredAvailable;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.linkToIngredient(widget.ingredientName)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.pop(context, true),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Currently linked section
          if (_linked.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Icon(Icons.link, size: 18, color: theme.accentText),
                  const SizedBox(width: 8),
                  Text(
                    l10n.linkCurrentlyLinked(_linked.length),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.accentText,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _linked.length,
                itemBuilder: (_, i) {
                  final recipe = _linked[i];
                  return _LinkedRecipeCard(
                    recipe: recipe,
                    onUnlink: () => _handleUnlink(recipe),
                  );
                },
              ),
            ),
            const Divider(height: 24),
          ],

          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: l10n.linkSearchRecipes,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: l10n.communityClearSearch,
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _search = '');
                  },
                )
                    : null,
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Available count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l10n.linkAvailable(filtered.length),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Available recipes list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              children: [
                // Same cookbook recipes
                if (filtered.isEmpty && _filteredOtherCookbook.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off, size: 48, color: theme.colorScheme.outline),
                          const SizedBox(height: 12),
                          Text(
                            _search.isNotEmpty
                                ? l10n.linkNoMatch(_search)
                                : l10n.linkNoRecipesAvailable,
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  ...filtered.map((recipe) => _AvailableRecipeCard(
                    recipe: recipe,
                    onLink: () => _handleLink(recipe),
                  )),
                ],

                // Other cookbooks section
                if (_filteredOtherCookbook.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => setState(() => _showOtherCookbooks = !_showOtherCookbooks),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.book_outlined, size: 18, color: theme.colorScheme.outline),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.linkFoundInOtherCookbooks(_filteredOtherCookbook.length),
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                            ),
                          ),
                          Semantics(
                            expanded: _showOtherCookbooks,
                            child: Icon(
                              _showOtherCookbooks ? Icons.expand_less : Icons.expand_more,
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showOtherCookbooks) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Text(
                        l10n.linkCopyToCookbookNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    ..._filteredOtherCookbook.map((recipe) => _AvailableRecipeCard(
                      recipe: recipe,
                      onLink: () async {
                        await widget.onLinkFromOtherCookbook(recipe);
                        if (!mounted) return;
                        setState(() {
                          _otherCookbook.removeWhere((r) => r.id == recipe.id);
                        });
                        // Refresh links
                        Navigator.pop(context, true);
                      },
                      subtitle: l10n.linkWillBeCopied,
                    )),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkedRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onUnlink;

  const _LinkedRecipeCard({required this.recipe, required this.onUnlink});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 140,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: RecipeImage.medium(
                  imagePath: recipe.imagePath,
                  recipeId: recipe.id,
                  recipeName: recipe.title,
                  course: recipe.courseId,
                  category: recipe.categoryId,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  recipe.title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Clickable(
              onTap: onUnlink,
              tooltip: '${AppLocalizations.of(context)!.actionRemove}, ${recipe.title}',
              focusRadius: BorderRadius.circular(20),
              builder: (context, _) => Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, size: 14, color: theme.colorScheme.onError),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailableRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onLink;
  final String? subtitle;

  const _AvailableRecipeCard({required this.recipe, required this.onLink, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalTime = (recipe.prepTimeMinutes ?? 0) + (recipe.cookTimeMinutes ?? 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onLink,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                clipBehavior: Clip.antiAlias,
                child: RecipeImage.medium(
                  imagePath: recipe.imagePath,
                  recipeId: recipe.id,
                  recipeName: recipe.title,
                  course: recipe.courseId,
                  category: recipe.categoryId,
                  width: 56,
                  height: 56,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).accentText,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ] else if (recipe.description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        recipe.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (totalTime > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 12, color: theme.colorScheme.outline),
                          const SizedBox(width: 4),
                          Text(
                            formatDurationMinutes(AppLocalizations.of(context)!, totalTime)!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add_link,
                  size: 20,
                  color: theme.accentText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}