import 'dart:async';

import '../../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'package:drift/drift.dart' as drift;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

import '../../../database/database.dart';
import '../../../models/imported_recipe.dart';
import '../../../providers/database_provider.dart';
import '../../../services/ai_import_service.dart';
import '../../../services/imported_recipe_saver.dart';
import '../../../services/video_recipe_import.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/ai_assist_panel.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/sheet_chrome.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';
import 'choose_import_cookbook.dart';

/// What is wrong with a pasted AI answer, in the user's language.
String aiImportErrorMessage(AiImportError e, AppLocalizations l10n) {
  final n = e.item ?? 0;
  final problem = switch (e.problem) {
    AiImportProblem.noRecipes => l10n.aiImportErrNoRecipes,
    AiImportProblem.invalidJson => l10n.aiImportErrInvalidJson,
    AiImportProblem.cutOff => l10n.aiImportErrCutOff,
    AiImportProblem.outsideBrackets => l10n.aiImportErrOutsideBrackets(e.field ?? ''),
    AiImportProblem.blockUnreadable => l10n.aiImportErrBlockUnreadable(n, e.count ?? 0),
    AiImportProblem.missingTitle => l10n.aiImportErrMissingTitle,
    AiImportProblem.missingIngredients => l10n.aiImportErrMissingIngredients,
    AiImportProblem.noIngredients => l10n.aiImportErrNoIngredients,
    AiImportProblem.ingredientInvalid => l10n.aiImportErrIngredientInvalid(n),
    AiImportProblem.ingredientNoName => l10n.aiImportErrIngredientNoName(n),
    AiImportProblem.missingSteps => l10n.aiImportErrMissingSteps,
    AiImportProblem.noSteps => l10n.aiImportErrNoSteps,
    AiImportProblem.stepInvalid => l10n.aiImportErrStepInvalid(n),
    AiImportProblem.stepNoInstruction => l10n.aiImportErrStepNoInstruction(n),
  };
  final recipe = e.recipe;
  return recipe == null ? problem : l10n.aiImportErrInRecipe(recipe, problem);
}

/// Downloads [photoUrl] and makes it the picture of each recipe of
/// [recipeIds] that has none. A picture that cannot be had is left out.
///
/// It is downloaded once, with [client] when given. Every other recipe gets
/// a copy of the file, so deleting one recipe's picture leaves the others
/// theirs. [documentsDir] is the app's documents directory.
Future<void> attachPhotoToRecipes(
  AppDatabase db,
  List<String> recipeIds,
  String photoUrl, {
  String? documentsDir,
  http.Client? client,
}) async {
  try {
    final without = await (db.select(db.recipes)..where((r) => r.id.isIn(recipeIds) & r.imagePath.isNull())).get();
    final ids = [for (final id in recipeIds) if (without.any((r) => r.id == id)) id];
    if (ids.isEmpty) return;
    final folder = documentsDir ?? (await getApplicationDocumentsDirectory()).path;
    final downloaded = await ImportedRecipeSaver.storeImage(
      ImportedRecipe(title: '', ingredients: const [], instructions: const [], imageUrl: photoUrl),
      documentsDir: folder,
      client: client,
    );
    if (downloaded == null) return;
    for (final (i, id) in ids.indexed) {
      final path = i == 0 ? downloaded : await ImportedRecipeSaver.copyImage(downloaded, documentsDir: folder);
      if (path == null) continue;
      final written = await (db.update(db.recipes)..where((r) => r.id.equals(id) & r.imagePath.isNull()))
          .write(RecipesCompanion(imagePath: drift.Value(path), updatedAt: drift.Value(DateTime.now())));
      // Given a picture meanwhile: this copy belongs to no recipe.
      if (written == 0) await ImportedRecipeSaver.discardImages([path], documentsDir: folder);
    }
  } catch (e) {
    debugPrint('[Import] Could not add the video picture: $e');
  }
}

/// Reads recipes out of a text with an AI: the built-in one, or, in the part
/// that folds open, any other one by hand (copy the prompt, paste the JSON it
/// answers with). Both end in the same preview.
class AiImportScreen extends ConsumerStatefulWidget {
  /// The cookbook the recipes go into: the one the import was started from.
  final String cookbookId;

  /// Asks which cookbook the recipes go to once they are there, instead of
  /// putting them into [cookbookId].
  final bool askCookbook;

  /// Text to read the recipe from: what was pasted, or the text of a cooking
  /// video that the text importer found no recipe in.
  final String? sourceText;

  /// The page or video [sourceText] came from. A recipe that names no source
  /// of its own is saved with this one.
  final String? sourceUrl;

  /// A picture for the recipes that come back, the video's thumbnail. It is
  /// downloaded once they are saved.
  final String? photoUrl;

  const AiImportScreen({
    super.key,
    required this.cookbookId,
    this.askCookbook = false,
    this.sourceText,
    this.sourceUrl,
    this.photoUrl,
  });

  @override
  ConsumerState<AiImportScreen> createState() => _AiImportScreenState();
}

class _AiImportScreenState extends ConsumerState<AiImportScreen> {
  final _jsonController = TextEditingController();
  late final _textController = TextEditingController(text: widget.sourceText);

  /// What the built-in AI answered last, and the text it was asked about.
  /// Kept, so that closing the preview costs no second try.
  ({String text, String recipes})? _aiAnswer;
  String _askedText = '';
  bool _ownAiOpen = false;
  String? _error;
  String? _fileName;
  bool _importing = false;
  bool _promptCopied = false;
  bool _showPromptPreview = false;

  @override
  void dispose() {
    _jsonController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickJsonFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'],
      );
      if (!mounted || result == null || result.files.isEmpty) return;

      final file = File(result.files.first.path!);
      final content = await file.readAsString();
      if (!mounted) return;

      setState(() {
        _jsonController.text = content;
        _fileName = result.files.first.name;
        _error = null;
      });
    } catch (e) {
      debugPrint('[AI import] Could not read the file: $e');
      if (mounted) setState(() => _error = AppLocalizations.of(context)!.importFileUnreadable);
    }
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    if (!mounted) return;
    if (data?.text != null) {
      setState(() {
        _jsonController.text = data!.text!;
        _error = null;
        _fileName = null;
      });
    }
  }

  Future<void> _validateAndPreview() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _jsonController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = l10n.aiImportPasteFirst);
      return;
    }

    final problem = AiImportService.check(text);
    if (problem != null) {
      setState(() => _error = aiImportErrorMessage(problem, l10n));
      return;
    }

    setState(() => _error = null);
    await _previewAndImport(text);
  }

  /// Shows the recipes in [json], and imports the ones that are wanted.
  Future<void> _previewAndImport(String json) async {
    final keep = await _showPreviewSheet(json);
    if (keep == null || keep.isEmpty || !mounted) return;
    var cookbookId = widget.cookbookId;
    if (widget.askCookbook) {
      final l10n = AppLocalizations.of(context)!;
      final chosen = await chooseImportCookbook(context, ref.read, message: l10n.sharedChooseCookbookMessage);
      if (!mounted) return;
      if (chosen.none) AppSnackbar.error(context, l10n.clipNoCookbook);
      if (chosen.id == null) return;
      cookbookId = chosen.id!;
    }
    await _doImport(json, cookbookId, only: keep);
  }

  /// The answer of the built-in AI. Returns what is wrong with it, or null.
  String? _onAiAnswer(String recipes) {
    final problem = AiImportService.check(recipes);
    if (problem != null) {
      debugPrint('[AI import] The answer could not be used: ${problem.message}');
      return AppLocalizations.of(context)!.aiErrBusy;
    }
    setState(() => _aiAnswer = (text: _askedText, recipes: recipes));
    // The page has another text by now: this is not its recipe.
    if (_askedText == _textController.text.trim()) unawaited(_previewAndImport(recipes));
    return null;
  }

  Future<void> _pasteText() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || !mounted) return;
    setState(() => _textController.text = text);
  }

  /// Shows what was found. Returns the positions of the recipes to import
  /// when the user confirms (every one, unless some were unticked), or null;
  /// the import itself runs on this screen, once the sheet has closed.
  Future<Set<int>?> _showPreviewSheet(String jsonString) async {
    final recipes = _parsePreview(jsonString);
    if (recipes == null || recipes.isEmpty) return null;

    final recipeCount = recipes.length;
    final theme = Theme.of(context);
    // Recipes the user unticked. Lives outside the builder so it outlasts
    // the sheet's rebuilds.
    final skipped = <int>{};

    return Responsive.showAdaptiveSheet<Set<int>>(
      context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheetState) {
        final keepCount = recipeCount - skipped.length;
        return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (ctx, scrollController) => Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius:
                SheetPresentation.surfaceRadius(ctx),
          ),
          child: Material(type: MaterialType.transparency, child: Column(
            children: [
              // Handle
              const SizedBox(height: 8),
              const SheetHandle(top: 0),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome,
                        color: theme.accentText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.aiRecipesFound(recipeCount),
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          // With several, any that are not wanted can be
                          // unticked before importing the rest.
                          if (recipeCount > 1)
                            Text(
                              skipped.isEmpty
                                  ? AppLocalizations.of(context)!.aiUntickHint
                                  : AppLocalizations.of(context)!.aiKeepCount(keepCount, recipeCount),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: theme.colorScheme.outline),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Divider(
                  color:
                      theme.colorScheme.outline.withValues(alpha: 0.1)),

              // Scrollable recipe list
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: recipes.length,
                  itemBuilder: (ctx, index) {
                    final data = recipes[index];
                    final ingredients = (data['ingredients'] as List?) ?? [];
                    final steps = (data['steps'] as List?) ?? [];
                    final ingCount = ingredients
                        .where((i) => (i['notes'] ?? '') != '__header__')
                        .length;

                    return _AiRecipePreviewCard(
                      data: data,
                      ingredientCount: ingCount,
                      stepCount: steps.length,
                      theme: theme,
                      included: !skipped.contains(index),
                      onIncludedChanged: recipeCount > 1
                          ? (include) => setSheetState(() =>
                              include ? skipped.remove(index) : skipped.add(index))
                          : null,
                    );
                  },
                ),
              ),

              // Import button
              Container(
                padding: EdgeInsets.fromLTRB(
                    16, 12, 16, 12 + MediaQuery.of(ctx).padding.bottom),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                        color: theme.colorScheme.outline
                            .withValues(alpha: 0.1)),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    // The sheet only confirms, and only while it is the
                    // route on top: a second tap that lands as it closes
                    // must not close the page underneath as well.
                    onPressed: keepCount == 0
                        ? null
                        : () {
                            if (ModalRoute.of(ctx)?.isCurrent ?? true) {
                              Navigator.pop(ctx, {
                                for (var i = 0; i < recipeCount; i++)
                                  if (!skipped.contains(i)) i,
                              });
                            }
                          },
                    icon: const Icon(Icons.add),
                    label: Text(keepCount == 0
                        ? AppLocalizations.of(context)!.aiNothingSelected
                        : recipeCount > 1
                            ? AppLocalizations.of(context)!.importCountRecipes(keepCount)
                            : AppLocalizations.of(context)!.aiImportToCookbook),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: const Color(0xFFE8A860),
                      disabledBackgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
              ),
            ],
          )),
        ),
        );
      }),
    );
  }

  Future<void> _doImport(String json, String wantedId, {Set<int>? only}) async {
    if (_importing) return;
    final l10n = AppLocalizations.of(context)!;
    // Everything that is needed after the screen may be gone is taken hold of
    // before the first wait: "View" on the banner is tapped once this screen
    // has closed, and only this screen's own route may be closed, whatever
    // is on top by then.
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final db = ref.read(databaseProvider);
    setState(() {
      _importing = true;
      _error = null;
    });

    try {
      // The cookbook may have been deleted since it was chosen. Home then
      // shows the starter cookbook, so that is where the recipes go.
      final cookbook = await db.cookbookDao.getCookbookById(wantedId) ??
          await db.cookbookDao.getCookbookById('starter') ??
          await db.cookbookDao.getDefaultCookbook();
      if (cookbook == null) {
        if (mounted) {
          setState(() {
            _error = l10n.aiNoCookbook;
            _importing = false;
          });
          if (!_ownAiOpen) AppSnackbar.error(context, l10n.aiNoCookbook);
        }
        return;
      }

      final recipeIds = await AiImportService.importAllFromJson(
        json,
        db,
        cookbookId: cookbook.id,
        only: only,
        sourceUrl: widget.sourceUrl,
      );
      // The video's picture goes on in the background: the recipes are in,
      // and a slow download must not hold the screen open.
      final photoUrl = widget.photoUrl;
      if (photoUrl != null) unawaited(attachPhotoToRecipes(db, recipeIds, photoUrl));

      // Left while it was saving: the recipes are in, and nothing of this
      // screen is left to close.
      if (!mounted) return;

      // The banner goes up on this screen's context BEFORE the screen closes.
      // It sits in the root overlay, so it stays over the page underneath;
      // after the pop there may be no context left to show it on (with
      // animations switched off the screen is gone at once).
      final count = recipeIds.length;
      final message = cookbook.id != wantedId
          ? l10n.aiImportedInto(count, cookbook.name)
          : count == 1
              ? l10n.recipeImportedSuccess
              : l10n.aiImportedCount(count);
      if (count == 1) {
        AppSnackbar.successWithAction(
          context,
          message,
          actionLabel: l10n.actionView,
          onAction: () => router.push('/recipe/${recipeIds.first}'),
        );
      } else {
        AppSnackbar.success(context, message);
      }

      if (route != null && route.isCurrent) {
        navigator.pop();
      } else if (route != null && route.isActive) {
        navigator.removeRoute(route);
      }
    } catch (e) {
      debugPrint('[Import] Failed to import the pasted recipes: $e');
      if (mounted) {
        setState(() {
          _error = l10n.importNothingSaved;
          _importing = false;
        });
        // The message above is in the folded part.
        if (!_ownAiOpen) AppSnackbar.error(context, l10n.importNothingSaved);
      }
    }
  }

  /// Returns a list of recipe maps. Supports both single objects and arrays.
  List<Map<String, dynamic>>? _parsePreview(String jsonString) {
    final recipes = AiImportService.extractRecipes(jsonString);
    return recipes.isEmpty ? null : recipes;
  }

  /// The prompt for another AI, with the text of the box when there is one.
  String get _prompt {
    final text = _textController.text.trim();
    return text.isEmpty
        ? AiImportService.generateRecipePrompt()
        : AiImportService.generateRecipePromptForText(text, sourceUrl: widget.sourceUrl, fromVideo: _fromVideo);
  }

  bool get _fromVideo => widget.sourceText != null && VideoLink.parse(widget.sourceUrl ?? '') != null;

  void _copyPrompt() {
    final l10n = AppLocalizations.of(context)!;
    final prompt = _prompt;
    Clipboard.setData(ClipboardData(text: prompt));
    setState(() => _promptCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _promptCopied = false);
    });
    AppSnackbar.info(context, l10n.promptCopied);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TouchPageTitle(l10n.importFromAI),
      ),
      body: Responsive.constrainWidth(context, maxWidth: Responsive.isDesktopLayout(context) ? Responsive.kReadingMaxWidth : null, child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            _builtInAi(l10n),
            const SizedBox(height: Space.lg),
            OwnAiSection(
              open: _ownAiOpen,
              onToggle: () => setState(() => _ownAiOpen = !_ownAiOpen),
              child: _ownAi(theme, l10n),
            ),
            const SizedBox(height: 32),
          ],
        ),
      )),
    );
  }

  Widget _builtInAi(AppLocalizations l10n) {
    final c = context.appColors;
    final text = _textController.text.trim();
    // Another text is another recipe: the last answer is not its.
    final answer = _aiAnswer?.text == text ? _aiAnswer?.recipes : null;
    return AiAssistPanel(
      actionLabel: l10n.aiImportAction,
      ask: text.isEmpty || _importing
          ? null
          : (ai, cancel) {
              final text = _askedText = _textController.text.trim();
              return ai.importText(text, cancel: cancel);
            },
      onAnswer: _onAiAnswer,
      onUnavailable: () => setState(() => _ownAiOpen = true),
      reviewLabel: l10n.previewAndImport,
      onReview: answer == null || _importing ? null : () => _previewAndImport(answer),
      input: (locked) => [
        Text(l10n.aiImportIntro, style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary)),
        const SizedBox(height: Space.md),
        TextField(
          controller: _textController,
          enabled: !locked,
          minLines: 5,
          maxLines: 10,
          keyboardType: TextInputType.multiline,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.pasteRecipeHint,
            border: const OutlineInputBorder(borderRadius: Radii.lgAll),
            contentPadding: const EdgeInsets.all(Space.md),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: locked ? null : _pasteText,
            icon: const Icon(Icons.content_paste_rounded, size: 18),
            label: Text(l10n.actionPaste),
          ),
        ),
        const SizedBox(height: Space.xs),
      ],
    );
  }

  /// The prompt to copy, and the box its answer goes in.
  Widget _ownAi(ThemeData theme, AppLocalizations l10n) {
    final hasInput = _jsonController.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Hero: Copy Prompt ──
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primaryContainer,
                theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                Icons.auto_awesome,
                size: 36,
                color: theme.accentText,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.aiCopyPrompt,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _fromVideo ? l10n.aiVideoTextIncluded : l10n.aiCopyPromptHelp,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _copyPrompt,
                  icon: Icon(
                    _promptCopied ? Icons.check : Icons.copy,
                    size: 18,
                  ),
                  label: Text(_promptCopied
                      ? AppLocalizations.of(context)!.aiCopied
                      : AppLocalizations.of(context)!.aiCopyPrompt),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Clickable(
                onTap: () => setState(() => _showPromptPreview = !_showPromptPreview),
                builder: (context, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _showPromptPreview ? AppLocalizations.of(context)!.aiHidePrompt : AppLocalizations.of(context)!.aiViewPrompt,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.accentText,
                      ),
                    ),
                    Icon(
                      _showPromptPreview
                          ? Icons.expand_less
                          : Icons.expand_more,
                      size: 16,
                      color: theme.accentText,
                    ),
                  ],
                ),
              ),
              if (_showPromptPreview) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    _prompt,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Bulk / weird format hint ──
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tips_and_updates_outlined, color: theme.accentText, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.aiWeirdFormatTip,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── Paste AI Response ──
        Text(
          AppLocalizations.of(context)!.aiPasteResponseTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _jsonController,
          maxLines: 8,
          minLines: 4,
          onChanged: (_) => setState(() {}),
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            fontSize: 12,
          ),
          decoration: InputDecoration(
            hintText:
                '{\n  "title": "...",\n  "ingredients": [...],\n  "steps": [...]\n}',
            hintStyle: TextStyle(
              color: theme.colorScheme.outline.withValues(alpha: 0.4),
              fontFamily: 'monospace',
              fontSize: 12,
            ),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.all(12),
            suffixIcon: hasInput
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                      tooltip: AppLocalizations.of(context)!.actionClear,
                    onPressed: () => setState(() {
                      _jsonController.clear();
                      _fileName = null;
                      _error = null;
                    }),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 8),

        // Action row: Paste + File
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pasteFromClipboard,
                icon: const Icon(Icons.paste, size: 18),
                label: Text(l10n.paste),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickJsonFile,
                icon: const Icon(Icons.file_open, size: 18),
                label: Text(_fileName ?? AppLocalizations.of(context)!.aiLoadJsonFile),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),

        // Error
        if (_error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline,
                    color: theme.colorScheme.error, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        // ── Import Button ──
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: hasInput && !_importing ? _validateAndPreview : null,
            icon: _importing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome),
            label: Text(
                _importing ? l10n.aiImporting : l10n.previewAndImport),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              backgroundColor: const Color(0xFFE8A860),
              disabledBackgroundColor:
                  theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ),

        const SizedBox(height: 24),

        // ── Tips (compact) ──
        Row(
          children: [
            Icon(Icons.lightbulb_outline,
                size: 16, color: theme.colorScheme.outline),
            const SizedBox(width: 6),
            Text(
              AppLocalizations.of(context)!.aiTipsTitle,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.outline,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)!.aiTipsBody,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

// ── Helper widgets ──

/// Expandable card for each recipe in the AI import preview sheet. With
/// [onIncludedChanged] it has a checkbox, and an unticked recipe is faded and
/// left out of the import.
class _AiRecipePreviewCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final int ingredientCount;
  final int stepCount;
  final ThemeData theme;
  final bool included;
  final ValueChanged<bool>? onIncludedChanged;

  const _AiRecipePreviewCard({
    required this.data,
    required this.ingredientCount,
    required this.stepCount,
    required this.theme,
    this.included = true,
    this.onIncludedChanged,
  });

  @override
  State<_AiRecipePreviewCard> createState() => _AiRecipePreviewCardState();
}

class _AiRecipePreviewCardState extends State<_AiRecipePreviewCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final data = widget.data;
    final ingredients = (data['ingredients'] as List?) ?? [];
    final steps = (data['steps'] as List?) ?? [];

    final onIncludedChanged = widget.onIncludedChanged;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedOpacity(
        opacity: widget.included ? 1 : 0.5,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            // Collapsed header
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: EdgeInsets.fromLTRB(onIncludedChanged != null ? 4 : 14, 14, 14, 14),
                child: Row(
                  children: [
                    if (onIncludedChanged != null)
                      Checkbox(
                        value: widget.included,
                        onChanged: (v) => onIncludedChanged(v ?? false),
                        semanticLabel: widget.included
                            ? AppLocalizations.of(context)!.aiIncludeRecipe('${data['title'] ?? AppLocalizations.of(context)!.aiUntitledRecipe}')
                            : AppLocalizations.of(context)!.aiLeaveOutRecipe('${data['title'] ?? AppLocalizations.of(context)!.aiUntitledRecipe}'),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['title'] ?? AppLocalizations.of(context)!.aiUntitledRecipe,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _MetaChip(
                                  icon: Icons.egg_outlined,
                                  label: AppLocalizations.of(context)!.ingredientCount(widget.ingredientCount)),
                              _MetaChip(
                                  icon: Icons.format_list_numbered,
                                  label: AppLocalizations.of(context)!.stepCount(widget.stepCount)),
                              if (data['course'] != null)
                                _MetaChip(
                                    icon: Icons.restaurant_menu,
                                    label: data['course']),
                              if (data['category'] != null)
                                _MetaChip(
                                    icon: Icons.category,
                                    label: data['category']),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Semantics(
                        expanded: _expanded,
                        child: Icon(
                          Icons.expand_more,
                          color: theme.colorScheme.outline,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Expanded details
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),

                    if (data['description'] != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        data['description'],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Meta chips row
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (data['servings'] != null)
                          _MetaChip(
                              icon: Icons.people,
                              label: switch (int.tryParse('${data['servings']}')) {
                                final int n => AppLocalizations.of(context)!.aiServingsLabel(n),
                                null => '${data['servings']}',
                              }),
                        if (data['prepTimeMinutes'] != null)
                          _MetaChip(
                              icon: Icons.timer_outlined,
                              label: AppLocalizations.of(context)!.aiPrepLabel('${data['prepTimeMinutes']}')),
                        if (data['cookTimeMinutes'] != null)
                          _MetaChip(
                              icon: Icons.local_fire_department,
                              label: AppLocalizations.of(context)!.aiCookLabel('${data['cookTimeMinutes']}')),
                        // The tags the recipe will carry, its cuisine first.
                        for (final tag in (data['tags'] as List?) ?? const [])
                          _MetaChip(icon: Icons.label_outline, label: tag),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Ingredients
                    Text(
                      AppLocalizations.of(context)!.aiIngredientsCount(widget.ingredientCount),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.accentText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...ingredients.take(8).map((ing) {
                      final name = ing['name'] ?? '';
                      final notes = ing['notes'] ?? '';
                      if (notes == '__header__') {
                        return Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 2),
                          child: Text(name,
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                        );
                      }
                      final amount = ing['amount'] ?? '';
                      final unit = ing['unit'] ?? '';
                      final prefix = [amount, unit]
                          .where((s) => s.toString().isNotEmpty)
                          .join(' ');
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Text(
                          prefix.isNotEmpty ? '$prefix $name' : name,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                    if (ingredients.length > 8)
                      Text(
                        AppLocalizations.of(context)!.homeAndMore(ingredients.length - 8),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.outline, fontStyle: FontStyle.italic),
                      ),

                    const SizedBox(height: 10),

                    // Steps
                    Text(
                      AppLocalizations.of(context)!.aiStepsCount(steps.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.accentText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ...steps.take(3).toList().asMap().entries.map((entry) {
                      final step = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${entry.key + 1}. ${step['instruction'] ?? ''}',
                          style: theme.textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                    if (steps.length > 3)
                      Text(
                        AppLocalizations.of(context)!.importMoreSteps(steps.length - 3),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.outline, fontStyle: FontStyle.italic),
                      ),
                  ],
                ),
              ),
              crossFadeState: _expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.outline),
          const SizedBox(width: 4),
          Text(label,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurface)),
        ],
      ),
    );
  }
}
