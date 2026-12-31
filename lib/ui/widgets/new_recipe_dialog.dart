import 'dart:async';
import 'dart:convert';
import '../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/platform_utils.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/nutrition_data.dart';
import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../models/imported_recipe.dart';
import '../../services/backup_zip.dart';
import '../../services/browser_page_extract.dart';
import '../../services/export_import_service.dart';
import '../../services/imported_recipe_saver.dart';
import '../../services/recipe_file_importers/file_import_dispatcher.dart';
import '../../services/recipe_file_importers/import_photos.dart';
import '../../services/recipe_file_importers/import_support.dart';
import '../../providers/database_provider.dart';
import '../../services/ocr_service.dart';
import '../../services/pdf_recipe_text.dart';
import '../../services/pdf_text_layer.dart';
import '../../services/recipe_import_engine.dart';
import '../../services/shared_import.dart';
import '../../services/video_recipe_import.dart';
import '../screens/book_scan/book_scan_entry.dart';
import '../screens/import/ai_import_screen.dart';
import '../screens/import/browser_import_screen.dart';
import '../screens/import/choose_import_cookbook.dart';
import '../screens/import/import_guides_screen.dart';
import '../screens/import/import_preview_screen.dart';
import '../screens/import/video_import_ui.dart';
import '../screens/import/web_import_ui.dart';
import '../../services/web_import_error.dart';
import 'app_controls.dart';
import 'app_snackbar.dart';
import 'backup_restore.dart';
import 'platform_brand.dart';
import '../../services/barcode_scanner_service.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/text_normalize.dart';
import '../../utils/friendly_error.dart';
import 'sheet_chrome.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';

/// "Add a recipe": every way in on one sheet, from a link to writing it.
Future<void> showNewRecipeDialog(BuildContext context, String cookbookId) =>
    showImportDialog(context, cookbookId);

/// The add sheet itself.
/// [autoScanBarcode] jumps straight into the barcode scanner on open — used by
/// the menu/drawer "Scan barcode" entry so it reuses the full import handling.
/// [shared] is what another app shared to this one: it is imported straight
/// away, the way it would be if it were pasted or picked here.
/// [pickFile] opens the file picker straight away.
/// [askCookbook] asks which cookbook a recipe goes to once there is one,
/// instead of putting it into [cookbookId].
Future<void> showImportDialog(
  BuildContext context,
  String cookbookId, {
  bool autoScanBarcode = false,
  bool pickFile = false,
  SharedImport? shared,
  bool askCookbook = false,
}) {
  return Responsive.showAdaptiveSheet(
    context,
    builder: (context) => _ImportRecipeSheet(
      cookbookId: cookbookId,
      autoScanBarcode: autoScanBarcode,
      pickFile: pickFile,
      shared: shared,
      askCookbook: askCookbook,
    ),
  );
}

/// Turns a failed import from a link into a message in the user's language.
/// The engine's own failures say why with a code; anything else (no
/// connection, an unexpected error) is told by what it says.
String friendlyImportError(Object e, AppLocalizations l10n) {
  if (e is WebImportException) return webImportErrorMessage(l10n, e);
  final s = e.toString().toLowerCase();
  if (s.contains('socketexception') || s.contains('failed host lookup') ||
      s.contains('network') || s.contains('timeout') || s.contains('timed out') ||
      s.contains('connection')) {
    return l10n.addRecipeLinkUnreachable;
  }
  if (s.contains('403') || s.contains('401') || s.contains('login') ||
      s.contains('private') || s.contains('sign in')) {
    return l10n.addRecipeLinkNeedsLogin;
  }
  if (s.contains('404') || s.contains('not found')) {
    return l10n.addRecipeLinkNotFound;
  }
  if (s.contains('no recipe') || s.contains('empty')) {
    return l10n.importNoRecipeAtLink;
  }
  return l10n.addRecipeLinkUnreadable;
}

/// Choice picked by the user from [showWebImportRescueSheet].
enum WebImportRescueAction {
  openInAppBrowser,
  openExternalBrowser,
  pasteText,
  extractWithAi,
}

/// Whether [problem] can be rescued via the browser, pasted text, or AI sheet.
bool isRescuableWebImportProblem(WebImportProblem problem) =>
    problem == WebImportProblem.blocked ||
    problem == WebImportProblem.needsLogin ||
    problem == WebImportProblem.rateLimited ||
    problem == WebImportProblem.noRecipe;

/// Presents a one-tap rescue sheet when a website blocks direct import, asks
/// for a login, rate-limits requests, or renders its recipe only in JavaScript.
Future<WebImportRescueAction?> showWebImportRescueSheet(
  BuildContext context, {
  required WebImportProblem problem,
}) {
  return Responsive.showAdaptiveSheet<WebImportRescueAction>(
    context,
    builder: (ctx) => _WebImportRescueSheet(problem: problem),
  );
}

class _WebImportRescueSheet extends StatelessWidget {
  final WebImportProblem problem;
  const _WebImportRescueSheet({required this.problem});

  String _title(AppLocalizations l10n) => switch (problem) {
        WebImportProblem.needsLogin => l10n.webRescueTitleNeedsLogin,
        WebImportProblem.noRecipe => l10n.webRescueTitleNoRecipe,
        _ => l10n.webRescueTitleBlocked,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final inApp = supportsInAppBrowser;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: SheetPresentation.surfaceRadius(context),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Space.xl,
              Space.md,
              Space.xl,
              Space.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SheetHandle(top: 0, bottom: Space.sm),
                SheetTitle(
                  _title(l10n),
                  subtitle: inApp
                      ? l10n.webRescueBodyInApp
                      : l10n.webRescueBodyDesktop,
                  inset: false,
                ),
                const SizedBox(height: Space.md),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    inApp
                        ? WebImportRescueAction.openInAppBrowser
                        : WebImportRescueAction.openExternalBrowser,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: c.onAccent,
                    minimumSize: const Size(0, 50),
                    shape: const StadiumBorder(),
                  ),
                  icon: Icon(
                    inApp
                        ? Icons.public_rounded
                        : Icons.open_in_browser_rounded,
                  ),
                  label: Text(
                    inApp
                        ? l10n.webRescueOpenInAppBrowser
                        : l10n.webRescueOpenExternalBrowser,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: Space.sm),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    WebImportRescueAction.pasteText,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.content_paste_rounded),
                  label: Text(l10n.webRescuePasteText),
                ),
                const SizedBox(height: Space.sm),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(
                    context,
                    WebImportRescueAction.extractWithAi,
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(l10n.webRescueExtractWithAi),
                ),
                const SizedBox(height: Space.xs),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============ IMPORT SHEET ============

/// What to tell the user when a file could not be imported, in their
/// language.
String fileImportMessage(FileImportException e, AppLocalizations l10n) => switch (e.problem) {
      FileImportProblem.unreadable => l10n.importFileUnreadable,
      FileImportProblem.empty => l10n.fileImportEmpty,
      FileImportProblem.unsupported => l10n.fileImportUnsupported,
      FileImportProblem.notText => l10n.fileImportNotText,
      FileImportProblem.richText => l10n.fileImportRichText,
      FileImportProblem.unknownXml => l10n.fileImportUnknownXml,
      FileImportProblem.damagedZip => l10n.fileImportDamagedZip,
      FileImportProblem.ownBackup => l10n.fileImportOwnBackup,
      FileImportProblem.damaged => l10n.fileImportDamaged(e.app ?? 'ZIP'),
      FileImportProblem.noRecipes => l10n.fileImportNoRecipes(e.app ?? ''),
      FileImportProblem.tooLarge => l10n.fileImportTooLarge,
    };

/// [_ownExportIn] of the file at [file.path], or of [file.bytes] where
/// there is no path. Read in the background, so the file is not copied
/// over from the screen. Null also when the file cannot be read: the
/// importer then says so.
///
/// The photos it carries are written to `photoFolder`, when there is one.
Future<List<ImportedRecipe>?> _ownExportOf(({String? path, Uint8List? bytes, String? photoFolder}) file) async {
  try {
    final recipes = _ownExportIn(file.bytes ?? await File(file.path!).readAsBytes());
    ImportPhotos.inFolder(file.photoFolder, () => recipes?.forEach(ImportPhotos.release));
    return recipes;
  } catch (_) {
    return null;
  }
}

/// The recipes of the app's own export, when that is what the [bytes] of a
/// JSON file hold, or null when they hold anything else. Runs in the
/// background: a backup with its photos in it is a long text to take apart.
List<ImportedRecipe>? _ownExportIn(Uint8List bytes) {
  // Read the way the file importers read text: UTF-8 or, behind its byte
  // order mark, UTF-16. The mark is not part of the JSON.
  final text = ImportSupport.decodeText(bytes);
  // The JSON of another app is left to its importer and not decoded twice.
  if (!text.contains('"version"') || !text.contains('"cookbook')) return null;
  try {
    final json = jsonDecode(text);
    return OwnExport.matches(json) ? OwnExport.recipes(json as Map) : null;
  } catch (_) {
    return null;
  }
}

/// The kinds of picked file that are read with the text recognition.
enum _FileKind { pdf, photo }

class _ImportRecipeSheet extends ConsumerStatefulWidget {
  final String cookbookId;
  final bool autoScanBarcode;
  final bool pickFile;
  final SharedImport? shared;
  final bool askCookbook;
  const _ImportRecipeSheet({
    required this.cookbookId,
    this.autoScanBarcode = false,
    this.pickFile = false,
    this.shared,
    this.askCookbook = false,
  });

  @override
  ConsumerState<_ImportRecipeSheet> createState() => _ImportRecipeSheetState();
}

class _ImportRecipeSheetState extends ConsumerState<_ImportRecipeSheet> {
  final _urlController = TextEditingController();
  bool _isLoading = false;
  String? _loadingMessage;
  bool _hasLink = false;
  RecipePlatform? _detected; // live platform detected from the pasted link

  /// Stops the import that is running, from the Cancel button or when the
  /// sheet goes away.
  ImportCancellation? _running;

  @override
  void initState() {
    super.initState();
    _urlController.addListener(_onUrlChanged);
    // Menu/drawer "Scan barcode" entry: jump straight into the scanner.
    if (widget.autoScanBarcode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _importFromBarcode();
      });
    }
    if (widget.pickFile || widget.shared != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final shared = widget.shared;
        shared != null ? _importShared(shared) : _importFromFile();
      });
    }
  }

  void _onUrlChanged() {
    final next = detectPlatform(_urlController.text);
    final has = _urlController.text.trim().isNotEmpty;
    if (next != _detected || has != _hasLink) {
      setState(() {
        _detected = next;
        _hasLink = has;
      });
    }
  }

  Future<void> _pasteUrl() async {
    HapticFeedback.selectionClick();
    final nothingToPaste = AppLocalizations.of(context)!.addRecipeNothingToPaste;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      _showError(nothingToPaste);
      return;
    }
    _urlController.text = text;
    _urlController.selection = TextSelection.collapsed(offset: text.length);
  }

  @override
  void dispose() {
    _running?.cancel();
    _urlController.removeListener(_onUrlChanged);
    _urlController.dispose();
    super.dispose();
  }

  // The sheet can be closed while a scan or a download is still running, so
  // what comes back afterwards must not touch it any more.
  void _showLoading(String message) {
    if (!mounted) return;
    setState(() { _isLoading = true; _loadingMessage = message; });
  }

  void _hideLoading() {
    if (!mounted) return;
    setState(() { _isLoading = false; _loadingMessage = null; _running = null; });
  }

  /// Starts an import that Cancel can stop. What it does after a wait it
  /// does only while [_stopped] says no.
  ImportCancellation _begin(String message) {
    _running?.cancel();
    final cancellation = _running = ImportCancellation();
    _showLoading(message);
    return cancellation;
  }

  bool _stopped(ImportCancellation cancellation) => cancellation.isCancelled || !mounted;

  void _cancelImport() {
    _running?.cancel();
    _running = null;
    _hideLoading();
  }

  void _showError(String message) {
    if (!mounted) return;
    AppSnackbar.error(context, message);
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    AppSnackbar.success(context, message);
  }

  /// Whether this sheet is still the page on top. Closing it when it was
  /// swiped away would close the page under it instead (a blank screen on
  /// phones).
  bool get _onTop => mounted && ModalRoute.of(context)?.isCurrent == true;

  /// The cookbook the recipe goes to, asked for now when it was left open.
  /// Null when the user backs out: the sheet is then still there.
  Future<String?> _targetCookbook() async {
    if (!widget.askCookbook) return widget.cookbookId;
    if (!_onTop) return null;
    final l10n = AppLocalizations.of(context)!;
    try {
      final chosen = await chooseImportCookbook(context, ref.read, message: l10n.sharedChooseCookbookMessage);
      if (chosen.none) _showError(l10n.clipNoCookbook);
      return chosen.id;
    } catch (e) {
      debugPrint('[Import] Could not list the cookbooks: $e');
      _showError(l10n.addRecipeLinkUnreadable);
      return null;
    }
  }

  // ========== SHARED FROM ANOTHER APP ==========
  /// Imports what another app shared, with the same code as when it is
  /// pasted or picked here.
  Future<void> _importShared(SharedImport shared) async {
    final text = shared.text?.trim() ?? '';
    final photos = [
      for (final path in shared.paths)
        if (_photoExtensions.contains(_extensionOf(path))) path,
    ];
    if (shared.paths.isNotEmpty && photos.isEmpty) {
      final path = shared.paths.first;
      if (shared.paths.length > 1) AppSnackbar.info(context, AppLocalizations.of(context)!.sharedOnlyFirstFile);
      return _importPickedFile(p.basename(path), path: path);
    }
    if (photos.isNotEmpty) {
      // A photo often comes with a caption or a link. A link or a whole
      // recipe says more than the picture of the dish does.
      final link = _linkIn(text);
      if (link != null) return _importShared(SharedImport(text: text));
      final written = text.isEmpty ? const <ImportedRecipe>[] : RecipeImportEngine.parseTextMulti(text);
      if (written.any((r) => r.ingredients.isNotEmpty && r.instructions.isNotEmpty)) {
        if (written.length == 1) written.single.imagePath = photos.first;
        await _showImportPreview(written, sourceText: text);
        return;
      }
      if (!supportsOcr) return _showError(AppLocalizations.of(context)!.importPhotoMobileOnly);
      return _processMultipleImages(photos);
    }

    if (_linkIn(text) case final link?) {
      // Stays in the box, to try again when the page does not answer.
      _urlController.text = link;
    }
    if (_looksLikeJson(text) || _linkIn(text) != null) return _importInput(text);
    return _importPastedText(text);
  }

  static String _extensionOf(String path) => p.extension(path).replaceFirst('.', '').toLowerCase();

  static bool _looksLikeJson(String text) => text.startsWith('{') || text.startsWith('[') || text.startsWith('```');

  // ========== URL IMPORT ==========
  Future<void> _importFromUrl() async {
    final raw = _urlController.text.trim();
    if (raw.isEmpty) { _showError(AppLocalizations.of(context)!.addRecipePasteLinkFirst); return; }

    return _importInput(raw);
  }

  /// Imports what was put in the link box, or shared: a link, a message with
  /// a link in it, recipe JSON or the text of a recipe.
  Future<void> _importInput(String raw) async {
    // This box is for links, but people paste recipe JSON or plain text into it.
    // Detect that and route it to the right parser instead of trying to fetch it
    // as a URL (which used to crash with "Invalid port").
    if (_looksLikeJson(raw)) {
      return _importPastedJson(raw);
    }

    // What gets pasted is often a share message with the link somewhere in
    // it ("Check out this recipe! https://..."). The link is what counts then.
    final link = _linkIn(raw);
    final finalUrl = _normalizeAndValidateUrl(link ?? raw);
    if (finalUrl == null) {
      // Not a valid link. If it's a decent chunk of text, treat it as a pasted
      // recipe; otherwise tell the user plainly.
      if (raw.length > 40 && raw.contains(' ')) {
        return _importPastedText(raw);
      }
      _showError(AppLocalizations.of(context)!.addRecipeNotALink);
      return;
    }

    final around = link == null ? '' : raw.replaceAll(_links, ' ').trim();
    if (around.isNotEmpty) return _importPastedText(around, link: finalUrl);
    return _importFromLink(finalUrl);
  }

  /// Fetches the recipe behind [url]. [otherwise] is what the text pasted
  /// around the link was read as: it is offered when the link gives nothing.
  Future<void> _importFromLink(String url, {List<ImportedRecipe> otherwise = const [], String? sourceText}) async {
    if (!mounted) return;
    // A cooking video is no recipe page: its recipe is in the text that
    // comes with it.
    final video = VideoLink.parse(url);
    if (video != null) return _importFromVideo(video, otherwise: otherwise, sourceText: sourceText);
    return _importFromWebPage(url, otherwise: otherwise, sourceText: sourceText);
  }

  /// [_importFromLink] for a link that is not a video.
  ///
  /// [temporaryFolder] holds photos [otherwise] points at (a PDF's pages):
  /// the preview of [otherwise] takes it over, else it is deleted.
  Future<void> _importFromWebPage(
    String url, {
    List<ImportedRecipe> otherwise = const [],
    String? sourceText,
    String? temporaryFolder,
  }) async {
    void dropFolder() {
      if (temporaryFolder != null) unawaited(ImportPreviewScreen.deleteTemporaryFolder(temporaryFolder));
    }

    if (!mounted) return dropFolder();
    final l10n = AppLocalizations.of(context)!;
    var failure = l10n.importNoRecipeAtLink;
    final cancellation = _begin(l10n.importProgress);
    var recipes = const <ImportedRecipe>[];
    WebImportProblem? problem;
    var threwNonWebError = false;
    try {
      recipes = await RecipeImportEngine.parseAllFromUrl(url);
    } catch (e) {
      if (e is WebImportException) {
        problem = e.problem;
      } else {
        threwNonWebError = true;
      }
      failure = friendlyImportError(e, l10n);
    }
    if (_stopped(cancellation)) return dropFolder();
    _hideLoading();
    if (recipes.any(hasRecipeContent)) {
      dropFolder();
      await _showImportPreview(recipes, sourceUrl: url);
      return;
    }
    if (otherwise.any(hasRecipeContent)) {
      if (!await _showImportPreview(otherwise, sourceText: sourceText, temporaryFolder: temporaryFolder)) dropFolder();
      return;
    }
    dropFolder();
    // Sites that block direct requests, ask for login, rate-limit, or render
    // recipes via JavaScript offer a one-tap rescue flow.
    final rescueProblem =
        !threwNonWebError ? (problem ?? WebImportProblem.noRecipe) : null;
    if (rescueProblem != null &&
        isRescuableWebImportProblem(rescueProblem) &&
        _onTop) {
      await _handleWebImportRescue(url, problem: rescueProblem);
      return;
    }
    _showError(failure);
  }

  /// Launches the built-in browser importer (iOS, Android, macOS) and routes
  /// extracted recipes or visible text into the preview or AI importer.
  Future<void> _importFromBrowser({String? initialUrl}) async {
    if (!supportsInAppBrowser || !_onTop) return;
    final outcome = await Navigator.of(context).push<BrowserImportOutcome>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => BrowserImportScreen(initialUrl: initialUrl),
      ),
    );
    if (outcome == null || !mounted) return;
    if (outcome.hasRecipes) {
      await _showImportPreview(outcome.recipes, sourceUrl: outcome.sourceUrl);
      return;
    }
    if (outcome.hasAiText) {
      _openAiImport(text: outcome.aiText, sourceUrl: outcome.sourceUrl);
    }
  }

  /// Offers one-tap recovery when a recipe URL could not be fetched directly.
  Future<void> _handleWebImportRescue(
    String url, {
    required WebImportProblem problem,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showWebImportRescueSheet(context, problem: problem);
    if (action == null || !mounted) return;
    switch (action) {
      case WebImportRescueAction.openInAppBrowser:
        await _importFromBrowser(initialUrl: url);
        return;
      case WebImportRescueAction.openExternalBrowser:
        final uri = parseAllowedBrowserUrl(url);
        if (uri == null || !isAllowedBrowserNavigation(uri)) {
          _showError(l10n.browserImportInvalidUrl);
          return;
        }
        var launched = false;
        try {
          launched = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
        } catch (_) {
          launched = false;
        }
        if (!launched && mounted) {
          _showError(l10n.webRescueOpenBrowserFailed);
        }
        return;
      case WebImportRescueAction.pasteText:
        await _importFromText(
          message: l10n.importBlockedPasteHere,
          sourceUrl: url,
        );
        return;
      case WebImportRescueAction.extractWithAi:
        _openAiImport(sourceUrl: url);
        return;
    }
  }

  /// Reads the recipe of a YouTube, TikTok or Instagram video from its
  /// description or caption. When that text holds no recipe the text
  /// importer can find, the AI import is offered with it. [otherwise] is
  /// what the text pasted around the link was read as, offered first.
  Future<void> _importFromVideo(VideoLink video, {List<ImportedRecipe> otherwise = const [], String? sourceText}) async {
    final l10n = AppLocalizations.of(context)!;
    final cancellation = _begin(l10n.importProgress);
    VideoImportResult? result;
    String? failure;
    var notAVideo = false;
    try {
      result = await VideoRecipeImporter(cancellation: cancellation).import(video);
    } on VideoImportCancelled {
      // Stopped with Cancel, or the sheet was closed.
    } on VideoImportException catch (e) {
      notAVideo = e.failure == VideoImportFailure.notAVideo;
      failure = videoImportErrorMessage(l10n, e);
    } catch (e) {
      debugPrint('[Import] Video import failed: $e');
      failure = l10n.videoImportUnreadable;
    }
    if (_stopped(cancellation)) return;
    _hideLoading();
    // A short link to something else than a video: read as any page.
    if (notAVideo) return _importFromWebPage(video.url, otherwise: otherwise, sourceText: sourceText);

    final recipe = result?.recipe;
    if (result != null && recipe != null && hasRecipeContent(recipe)) {
      await _showImportPreview([recipe], sourceUrl: result.video.link.url, videoTextSource: result.source);
      return;
    }
    if (otherwise.any(hasRecipeContent)) {
      await _showImportPreview(otherwise, sourceText: sourceText);
      return;
    }
    if (result == null || !result.hasTextForAi) {
      _showError(failure ?? l10n.videoImportNoRecipe);
      return;
    }
    if (!await askForVideoAiImport(context) || !mounted) return;
    if (!_onTop) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(videoAiImportRoute(result, widget.cookbookId, askCookbook: widget.askCookbook));
  }

  /// Leaves this sheet for the AI import, with [text] in its box.
  void _openAiImport({String? text, String? sourceUrl}) {
    if (!_onTop) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(MaterialPageRoute(
      builder: (_) => AiImportScreen(
        cookbookId: widget.cookbookId,
        askCookbook: widget.askCookbook,
        sourceText: text,
        sourceUrl: sourceUrl,
      ),
    ));
  }

  // A link ends where something comes that no address holds: a space, a
  // quote of any kind, the punctuation of Chinese and Japanese text, the
  // full-width forms, guillemets and the long dashes.
  static final _links = RegExp(
    r'https?://[^\s<>"{}|\\^`\[\]\u2010-\u205E\u3000-\u303F\uFF00-\uFF65«»]+',
    caseSensitive: false,
  );

  /// The first http(s) link in [text], without the full stop, bracket or
  /// quote of the sentence around it. Null when there is none.
  static String? _linkIn(String text) {
    final found = _links.firstMatch(text)?.group(0);
    if (found == null) return null;
    // Brackets the link itself has open, as in ".../wiki/Roux_(sauce)". A
    // closing one beyond those belongs to the sentence.
    var open = '('.allMatches(found).length - ')'.allMatches(found).length;
    var end = found.length;
    while (end > 0) {
      final last = found[end - 1];
      if (last == ')' && open < 0) {
        open++;
      } else if (!_sentenceEnd.hasMatch(last) || _addressEnd.contains(last)) {
        break;
      }
      end--;
    }
    return found.substring(0, end);
  }

  /// Punctuation and symbols, of any script, that a sentence can put after a
  /// link. Of those, an address can end in the ones in [_addressEnd].
  static final _sentenceEnd = RegExp(r'[\p{P}\p{S}]', unicode: true);
  static const _addressEnd = '/=&#%+-_~)';

  /// Validate + normalize a user-entered URL. Returns null when it isn't a safe
  /// http(s) link — blocks other schemes (file:, javascript:, data:…) and
  /// local/private hosts so a malicious shared "link" can't point the app at
  /// the device's own network.
  String? _normalizeAndValidateUrl(String input) {
    var s = input.trim();
    // Several lines are a text, whatever the first of them looks like.
    if (s.isEmpty || s.contains('\n') || s.contains('\r')) return null;
    final lower = s.toLowerCase();
    if (!lower.startsWith('http://') && !lower.startsWith('https://')) {
      // A different explicit scheme is never a recipe link — reject it rather
      // than blindly prefixing https://.
      if (RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*:').hasMatch(s)) return null;
      s = 'https://$s';
    }
    final uri = Uri.tryParse(s);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (!uri.host.contains('.')) return null; // needs a real domain
    // Uri takes a sentence for a host name and writes its spaces as %20. No
    // host has those, and a pasted sentence must not be fetched as a link.
    if (uri.host.contains('%')) return null;
    if (_isBlockedHost(uri.host)) return null;
    return uri.toString();
  }

  /// Basic SSRF guard: block localhost / private / link-local hosts.
  bool _isBlockedHost(String host) {
    final h = host.toLowerCase();
    if (h == 'localhost' || h.endsWith('.local') || h.endsWith('.internal')) return true;
    if (h == '::1' || h.startsWith('[')) return true; // IPv6 loopback / literal
    final m = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$').firstMatch(h);
    if (m != null) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (a == 0 || a == 127 || a == 10) return true;         // this-host / loopback / private
      if (a == 192 && b == 168) return true;                  // private
      if (a == 169 && b == 254) return true;                  // link-local
      if (a == 172 && b >= 16 && b <= 31) return true;        // private
    }
    return false;
  }

  /// Parse recipe JSON pasted into the link box (e.g. AI-generated JSON).
  Future<void> _importPastedJson(String content) async {
    var body = content.trim();
    if (body.startsWith('```')) {
      body = body
          .replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '')
          .replaceFirst(RegExp(r'```\s*$'), '')
          .trim();
    }
    final noRecipe = AppLocalizations.of(context)!.addRecipeNoRecipeInJson;
    _showLoading(AppLocalizations.of(context)!.parsingRecipe);
    try {
      // App's own export bundle?
      dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } catch (_) {
        _hideLoading();
        // "[Budget Bytes] One Pot Chili https://..." only starts like JSON.
        // A share message is read for its link.
        final link = _linkIn(body);
        final url = link == null ? null : _normalizeAndValidateUrl(link);
        if (url != null) {
          final around = body.replaceAll(_links, ' ').trim();
          return await (around.isEmpty ? _importFromLink(url) : _importPastedText(around, link: url));
        }
        _showError(AppLocalizations.of(context)!.addRecipeInvalidJson);
        return;
      }
      if (OwnExport.matches(decoded)) {
        _hideLoading();
        await _processOwnExportFormat(OwnExport.recipes(decoded as Map), nothingFound: noRecipe);
        return;
      }

      final recipes = RecipeImportEngine.parseFromFileBulk(body, 'pasted.json');
      _hideLoading();
      if (recipes.any(hasRecipeContent)) {
        await _showImportPreview(recipes, sourceText: body);
        return;
      }
      _showError(noRecipe);
    } catch (e) {
      _hideLoading();
      _showError(noRecipe);
    }
  }

  /// Parse a big blob of pasted recipe text that isn't a link. [link] is the
  /// link that was pasted along with it, if there was one.
  Future<void> _importPastedText(String text, {String? link}) async {
    final l10n = AppLocalizations.of(context)!;
    _showLoading(l10n.parsingRecipe);
    try {
      final recipes = RecipeImportEngine.parseTextMulti(text);
      _hideLoading();
      // A share message says little besides its link, and the recipe is
      // behind the link. Only a text that is a whole recipe by itself, with
      // ingredients and steps, is taken for what it says.
      if (link != null && !recipes.any((r) => r.ingredients.isNotEmpty && r.instructions.isNotEmpty)) {
        return await _importFromLink(link, otherwise: recipes, sourceText: text);
      }
      if (!recipes.any(hasRecipeContent)) {
        _showError(l10n.addRecipeNoRecipeInText);
        return;
      }
      await _showImportPreview(recipes, sourceText: text);
    } catch (e) {
      _hideLoading();
      _showError(friendlyImportError(e, l10n));
    }
  }

  // ========== BARCODE / QR IMPORT ==========
  Future<void> _importFromBarcode() async {

    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (result == null || !mounted) return;

    final action = result['action'] as String?;

    switch (action) {
      case 'importFromUrl':
      // QR code with a URL → run through recipe import engine
        final url = result['url'] as String;
        _urlController.text = url;
        _importFromUrl();
        break;

      case 'saveAsRecipe':
      // Barcode product → create a quick pantry recipe
        final l10n = AppLocalizations.of(context)!;
        final product = result['product'] as ProductInfo;
        // Taken from the product itself: whatever form its figures came in,
        // nothing here can fail on them.
        final nutrition = _productNutrition(product);
        final brand = _brandOf(product);
        final servingSize = product.servingSize?.trim();
        final recipe = ImportedRecipe(
          title: _productName(product) ?? l10n.unknownProduct,
          description: brand == null ? null : l10n.scanProductFrom(brand),
          servings: nutrition?.servings ?? (servingSize == null || servingSize.isEmpty ? null : servingSize),
          ingredients: List.of(product.ingredients ?? const <String>[]),
          instructions: [],
          imageUrl: product.imageUrl,
          nutritionJson: nutrition?.json,
        );
        // With no list of ingredients and no nutrition facts there is only
        // a name, and a name alone is not a recipe.
        if (!hasRecipeContent(recipe)) {
          _showError(l10n.scanProductNoRecipe);
          break;
        }
        await _showImportPreview([recipe]);
        break;

      case 'addToShopping':
      // Add scanned product to default shopping list
        final product = result['product'] as ProductInfo?;
        final manualName = result['name'] as String?;
        final itemName = (product == null ? manualName : _productName(product))?.trim();

        if (itemName == null || itemName.isEmpty) {
          _showError(AppLocalizations.of(context)!.scanProductNoName);
        } else {
          try {
            final shoppingDao = ref.read(shoppingDaoProvider);
            await shoppingDao.addLines(
              listId: await shoppingDao.defaultListId(),
              lines: [ShoppingLine.typed(itemName)],
            );
            if (mounted) {
              _showSuccess(AppLocalizations.of(context)!.addRecipeAddedToShopping(itemName));
            }
          } catch (e) {
            if (mounted) {
              _showError(AppLocalizations.of(context)!.addRecipeAddToShoppingFailed(friendlyReason(AppLocalizations.of(context)!, e)));
            }
          }
        }
        break;

      case 'searchRecipes':
      // Navigate to search screen
        if (mounted) {
          Navigator.of(context).pop(); // Close import sheet
          context.push('/search');
        }
        break;
    }
  }

  /// What a scanned product is called: its name, with its brand in front
  /// unless the name already says it. The product database lists several
  /// brands for some products ("Nutella, Ferrero"), repeats the brand in the
  /// name of others and leaves either field empty for many. Null when it has
  /// neither.
  ///
  /// "Lays Classic" says the brand "Lay's", and "Nestle KitKat" says
  /// "Nestlé": accents and apostrophes do not count. A name that starts with
  /// the first word of the brand says it too ("Coca-Cola Original" of
  /// "COCA-COLA SERVICES SA/NV").
  static String? _productName(ProductInfo product) {
    final name = (product.name ?? '').trim();
    final brand = _brandOf(product);
    if (name.isEmpty) return brand;
    if (brand == null) return name;
    final plainName = _plain(name), plainBrand = _plain(brand);
    final firstWord = plainBrand.split(' ').first;
    if (plainName.contains(plainBrand) || (firstWord.isNotEmpty && plainName.split(' ').first == firstWord)) return name;
    return '$brand $name';
  }

  /// The first brand a product lists, or null when it lists none.
  static String? _brandOf(ProductInfo product) {
    final brand = (product.brand ?? '').split(',').first.trim();
    return brand.isEmpty ? null : brand;
  }

  /// [text] in lower case without accents and apostrophes, its words split
  /// at anything that is not a letter or a digit.
  static String _plain(String text) =>
      foldAccents(text).replaceAll(_apostrophes, '').replaceAll(_notWord, ' ').trim();
  static final _apostrophes = RegExp('[\'\u2019]');
  static final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// The nutrition facts of a scanned product in the app's own format, and
  /// what the recipe then gives as its servings. Null when the product has
  /// none.
  ///
  /// The product database gives them for 100 g. When the pack says what a
  /// serving weighs ("2 tbsp (37 g)") they are worked out for that serving,
  /// otherwise 100 g is the serving.
  ///
  /// A recipe counts its servings, and the recipe screen takes the first
  /// number in that text for the count: it divides the nutrition by it and
  /// steps it up and down. So the product is one serving, with the size of
  /// it in brackets, "1 (15 g)". Left as "15 g" it would be read as fifteen
  /// servings, each with a fifteenth of the figures.
  static ({String json, String servings})? _productNutrition(ProductInfo product) {
    final per100g = product.nutrition;
    if (per100g == null) return null;
    final weight = _servingWeight(product.servingSize);
    final serving = weight == null ? '100 g' : product.servingSize!.trim();

    double? perServing(String key) {
      final value = per100g[key];
      final number = value is num ? value.toDouble() : (value is String ? double.tryParse(value.trim()) : null);
      if (number == null || !number.isFinite) return null;
      return (number * (weight ?? 100)).roundToDouble() / 100;
    }

    final facts = NutritionData(
      calories: perServing('calories'),
      protein: perServing('protein'),
      carbohydrates: perServing('carbs'),
      fat: perServing('fat'),
      fiber: perServing('fiber'),
      sugar: perServing('sugar'),
      sodium: perServing('sodium'),
      saturatedFat: perServing('saturatedFat'),
      servingSize: serving,
      calculatedServings: 1,
    );
    if (!facts.hasAnyData && facts.saturatedFat == null) return null;
    return (json: jsonEncode(facts.toJson()), servings: '1 ($serving)');
  }

  /// What one serving weighs in grams (or measures in millilitres), as far as
  /// the serving size printed on a pack says: "39g", "1 cup (240 ml)",
  /// "1 biscuit (12,5 g)", "2 Löffel (30 g)", "30 grams".
  ///
  /// The weight in brackets is the one that counts when there is one: the
  /// count in front of it is of spoons, biscuits or slices. A unit is a unit
  /// only when no letter follows it, so the G of "2 gâteaux" is not grams.
  static double? _servingWeight(String? servingSize) {
    final text = servingSize ?? '';
    // The serving size of a pack is a few words. Anything longer is not one.
    if (text.length > 100) return null;
    final bracketed = _bracketed.allMatches(text).map((m) => m.group(1)!);
    for (final part in [...bracketed, text]) {
      final found = _weight.firstMatch(part);
      if (found == null) continue;
      final digits = found.group(1)!;
      // "1,000 g" is a thousand grams, "12,5 g" twelve and a half.
      final amount = double.tryParse(
        RegExp(r'^\d{1,3},\d{3}$').hasMatch(digits) ? digits.replaceFirst(',', '') : digits.replaceFirst(',', '.'),
      );
      if (amount == null || amount <= 0) return null;
      final unit = found.group(2)!.toLowerCase();
      return amount *
          switch (unit) {
            'kg' || 'l' || 'л' => 1000,
            'dl' => 100,
            'cl' => 10,
            'mg' => 0.001,
            _ => 1,
          };
    }
    return null;
  }

  static final _bracketed = RegExp(r'\(([^()]*)\)');
  static final _weight = RegExp(
    r'(?<![\d.,])(\d{1,6}(?:[.,]\d{1,3})?)\s*(kg|mg|grammes?|grams?|gr|g|ml|мл|cl|dl|l|г|л)(?![\p{L}\p{N}])',
    caseSensitive: false,
    unicode: true,
  );

  // ========== SCANS (PDF + IMAGE) ==========

  /// The parser scores how much of the text it understood, the text
  /// recognition how well it could read the picture. Either being low is
  /// worth a warning in the preview, so the lower one is kept.
  static double _lowerConfidence(double? parsed, double read) => parsed != null && parsed < read ? parsed : read;

  // ========== PDF IMPORT ==========
  /// Reads the PDF at [path], or [bytes] where the picker gave no path
  /// (in the browser). [name] is the file's name, for titles.
  Future<void> _processPdfFile(String? path, {Uint8List? bytes, String? name}) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final cancellation = _begin(l10n.readingImage);
    // The photos cut out of the pages wait in a temporary folder. The
    // preview deletes it once the recipes are saved; until it is shown,
    // giving up here deletes it.
    String? workFolder;
    var handedOver = false;
    try {
      // The text the PDF carries itself (a saved web page, a document): exact,
      // in reading order, and read on every platform. A scan has none.
      final layer = await compute(PdfTextLayer.read, bytes ?? await File(path!).readAsBytes());
      if (_stopped(cancellation)) return;
      final ownText = layer.usable ? tidyPdfRecipeText(layer.text) : null;

      // The page pictures: the photos, and the text of a scan.
      OcrResult? scan;
      if (supportsOcr && path != null) {
        scan = await OcrService.instance.processPdf(
          path,
          onProgress: (current, total) {
            if (!_stopped(cancellation)) _showLoading(l10n.scanProgress(current, total));
          },
          isCancelled: () => _stopped(cancellation),
          ownText: ownText == null ? null : layer.boxes,
        );
        workFolder = scan.workFolder;
        if (_stopped(cancellation)) return;
      } else if (ownText == null) {
        _hideLoading();
        _showError(l10n.importPdfScanMobileOnly);
        return;
      }
      final result = scan;
      final text = ownText ?? result!.text;

      if (ownText == null && result!.isEmpty) {
        _hideLoading();
        _showError(l10n.scanNoTextPdf);
        return;
      }

      if (text.trim().length < 20) {
        _hideLoading();
        _showError(l10n.scanLittleTextPdf(text.trim().length));
        return;
      }

      _showLoading(l10n.parsingRecipe);

      // Try multi-recipe parser first — handles cookbook PDFs with many recipes.
      // Pass per-page metadata so each recipe gets a cover image extracted from
      // the PDF page where it starts. Falls back to single-recipe parse if only
      // one recipe is detected.
      final recipes = RecipeImportEngine.parseOcrTextMulti(text, pagePhotos: result?.pagePhotos);

      // A scan nothing could be made of: no ingredient and no step in any of
      // the recipes.
      if (!recipes.any(hasRecipeContent)) {
        _hideLoading();
        _showError(l10n.scanNoRecipePdf);
        return;
      }

      // Use filename as fallback title only when there's a single result
      // (otherwise each recipe should keep its own recovered title)
      if (recipes.length == 1) {
        final r = recipes.first;
        // Text read from the file itself has no reading confidence to lower it.
        if (ownText == null) r.parseConfidence = _lowerConfidence(r.parseConfidence, result!.confidence);
        r.rawOcrText = withoutPageBreaks(text);
        if (RecipeImportEngine.isTitleSuspicious(r.title)) {
          r.title = p.basenameWithoutExtension(name ?? path ?? 'PDF').replaceAll(RegExp(r'[-_]'), ' ');
        }
        // For single-recipe PDFs, use the highest-scoring page image as cover.
        if ((r.imagePath == null || r.imagePath!.isEmpty) && result != null) {
          final photos = [for (final page in result.pagePhotos) ...page];
          if (photos.isNotEmpty) r.imagePath = photos.reduce((a, b) => b.score > a.score ? b : a).path;
        }
      } else {
        // Number recipes that survived with bad titles — better than showing
        // "Macros per serving 511 calories..." or "Ingredients (4 servings)"
        for (var i = 0; i < recipes.length; i++) {
          final r = recipes[i];
          if (RecipeImportEngine.isTitleSuspicious(r.title)) {
            final base = p.basenameWithoutExtension(name ?? path ?? 'PDF').replaceAll(RegExp(r'[-_]'), ' ');
            r.title = l10n.importPdfRecipeNumbered(base, i + 1);
          }
        }
      }

      // A printed web page names where it came from ("Find it online: ..."):
      // the recipe on that page is the full one, with its photo and times.
      // What the PDF says is kept for when the page cannot be read.
      final link = recipes.length == 1 ? recipeLinkIn(text) : null;
      if (link != null) {
        final r = recipes.first;
        r.sourceUrl ??= link;
        r.notes = r.notes
            ?.split('\n')
            .where((line) => !line.contains(link))
            .join('\n')
            .trim();
        if (r.notes?.isEmpty ?? false) r.notes = null;
        _hideLoading();
        handedOver = true;
        await _importFromWebPage(link, otherwise: recipes, sourceText: withoutPageBreaks(text), temporaryFolder: workFolder);
        return;
      }

      _hideLoading();
      handedOver = await _showImportPreview(recipes, sourceText: withoutPageBreaks(text), temporaryFolder: workFolder);
    } catch (e) {
      if (_stopped(cancellation)) return;
      _hideLoading();
      _showError(l10n.failedToImport(friendlyReason(l10n, e)));
    } finally {
      if (!handedOver && workFolder != null) unawaited(ImportPreviewScreen.deleteTemporaryFolder(workFolder));
    }
  }

  // ========== IMAGE IMPORT ==========
  Future<void> _importFromImage() async {
    final l10n = AppLocalizations.of(context)!;
    final source = await Responsive.showAdaptiveSheet<ImageSource>(
      context,
      builder: (ctx) => SafeArea(
        child: Wrap(children: [
          if (supportsCamera)
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.photoTakePhoto),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text(l10n.photoChooseGallery),
            subtitle: Text(l10n.scanSelectPages),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (source == null) return;

    final ocr = OcrService.instance;

    if (source == ImageSource.gallery) {
      // Multi-image selection
      final images = await ocr.pickMultipleFromGallery();
      if (images.isEmpty) return;
      _processMultipleImages(images.map((f) => f.path).toList());
    } else {
      // Camera — single shot
      final image = await ocr.pickFromCamera();
      if (image == null) return;
      _processMultipleImages([image.path]);
    }
  }

  Future<void> _processMultipleImages(List<String> imagePaths) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final cancellation = _begin(imagePaths.length > 1
        ? l10n.scanProgress(1, imagePaths.length)
        : l10n.readingImage);
    try {
      final result = await OcrService.instance.processMultipleImages(
        imagePaths,
        onProgress: (current, total) {
          if (!_stopped(cancellation)) _showLoading(l10n.scanProgress(current, total));
        },
        isCancelled: () => _stopped(cancellation),
      );
      if (_stopped(cancellation)) return;

      if (result.isEmpty) {
        _hideLoading();
        _showError(l10n.scanNoTextImage);
        return;
      }

      if (result.text.trim().length < 20) {
        _hideLoading();
        _showError(l10n.scanLittleTextImage(result.text.trim().length));
        return;
      }

      _showLoading(l10n.parsingRecipe);

      // Try multi-recipe parser first — handles photos of cookbook pages where
      // multiple recipes appear in one batch. Falls back to single-recipe if
      // the text only looks like one recipe.
      final recipes = RecipeImportEngine.parseOcrTextMulti(result.text);

      if (!recipes.any(hasRecipeContent)) {
        _hideLoading();
        _showError(l10n.scanNoRecipeImage);
        return;
      }

      // A picked photo is a file on this device, so it goes in imagePath and
      // the save copies it out of the picker's temp folder. imageUrl is for
      // web addresses only.
      if (recipes.length == 1) {
        // Single-recipe path — use the first picked image as the cover
        final r = recipes.first;
        r.imagePath = imagePaths.first;
        r.parseConfidence = _lowerConfidence(r.parseConfidence, result.confidence);
        r.rawOcrText = result.text;
      } else {
        // Multi-recipe path — assign each image as a cover round-robin
        // (best-effort; user can swap covers in preview)
        for (var i = 0; i < recipes.length; i++) {
          recipes[i].imagePath = imagePaths[i % imagePaths.length];
        }
      }

      _hideLoading();
      await _showImportPreview(recipes, sourceText: result.text);
    } catch (e) {
      if (_stopped(cancellation)) return;
      _hideLoading();
      _showError(l10n.failedProcessImage(friendlyReason(l10n, e)));
    }
  }

  // ========== TEXT IMPORT ==========
  /// Asks for the text of a recipe. [message] says why, and [sourceUrl] is
  /// the page the text is from, when a link could not be read.
  Future<void> _importFromText({String? message, String? sourceUrl}) async {
    final l10n = AppLocalizations.of(context)!;
    final pasted = await Responsive.showAdaptiveSheet<_PastedText>(
      context,
      builder: (ctx) => _TextInputSheet(message: message),
    );
    if (pasted == null || pasted.text.isEmpty || !mounted) return;
    final text = pasted.text;
    if (pasted.useAi) return _openAiImport(text: text, sourceUrl: sourceUrl);

    _showLoading(l10n.parsingRecipe);
    try {
      // Try multi-recipe parser — pasted text might be a whole cookbook section
      final recipes = RecipeImportEngine.parseTextMulti(text);
      _hideLoading();
      if (!recipes.any(hasRecipeContent)) {
        if (await askForAiImport(context, message: l10n.importNoRecipeInText)) {
          _openAiImport(text: text, sourceUrl: sourceUrl);
        }
        return;
      }
      for (final recipe in recipes) {
        recipe.sourceUrl ??= sourceUrl;
      }
      await _showImportPreview(recipes, sourceText: text, sourceUrl: sourceUrl);
    } catch (e) {
      _hideLoading();
      _showError(l10n.failedToImport(friendlyReason(l10n, e)));
    }
  }

  // ========== FILE IMPORT ==========

  /// A picked photo is read with the text recognition, the way the Photo
  /// tile does it. Taken apart as text it would be offered as a recipe made
  /// of noise.
  static const _photoExtensions = {'jpg', 'jpeg', 'png', 'heic', 'heif', 'webp', 'bmp', 'gif'};

  Future<void> _importFromFile() async {
    final l10n = AppLocalizations.of(context)!;
    final PlatformFile file;
    try {
      // Use FileType.any because Android doesn't recognize custom extensions.
      // In the browser a picked file has no path, so it has to come with its
      // bytes. Anywhere else it is read from its path, and asking the picker
      // for the bytes too would hold a large export in memory twice.
      final result = await FilePicker.platform.pickFiles(type: FileType.any, withData: isWeb);
      if (result == null || result.files.isEmpty) return;
      file = result.files.first;
    } catch (_) {
      _showError(l10n.importFileUnreadable);
      return;
    }
    if (!mounted) return;

    // The bytes are looked at first and the path only when there are none:
    // in the browser even asking for the path throws.
    final picked = file.bytes;
    final path = picked == null && !isWeb ? file.path : null;
    return _importPickedFile(file.name, path: path, picked: picked);
  }

  /// Imports a file, picked here or shared from another app: a PDF, a photo,
  /// a backup of this app or a recipe file. [path] is where it is, [picked]
  /// what is in it when it has no path.
  Future<void> _importPickedFile(String name, {String? path, Uint8List? picked}) async {
    final l10n = AppLocalizations.of(context)!;
    final ext = _extensionOf(name);

    // PDF is handled separately, and so is a photo. A photo needs the text
    // recognition of a phone and a file on the device to point it at; a PDF
    // with text of its own is read anywhere, a scanned one on a phone.
    // How the file starts tells them apart from text when the name does not:
    // IMG_2041.jfif, scan.tiff, a photo saved without an extension.
    var kind = ext == 'pdf' ? _FileKind.pdf : (_photoExtensions.contains(ext) ? _FileKind.photo : null);
    final start = kind != null ? const <int>[] : (picked ?? await _startOf(path));
    kind ??= _kindOf(start);
    if (!mounted) return;
    if (kind != null) {
      if (!supportsOcr && kind != _FileKind.pdf) {
        _showError(l10n.importPhotoMobileOnly);
      } else if (kind == _FileKind.pdf && (path != null || picked != null)) {
        _processPdfFile(path, bytes: picked, name: name);
      } else if (path == null) {
        // The mobile app reads them, but the picker gave no file to read.
        _showError(l10n.importFileUnreadable);
      } else {
        _processMultipleImages([path]);
      }
      return;
    }

    // A backup of this app, or a cookbook ZIP made in its format, is put
    // back whole, the way Settings does it. Whatever its name: how the zip
    // starts and what is in it decide.
    if (ImportSupport.isZip(start)) {
      _showLoading(l10n.importProcessing);
      final backup = path != null ? await compute(_isBackupAt, path) : await compute(_isBackupIn, picked!);
      if (!mounted) return;
      if (backup) {
        _restoreBackup(path: path, bytes: picked);
        return;
      }
    }

    _processFileWithDispatcher(name, bytes: picked, path: path);
  }

  // What [BackupZip] says of a picked zip, in the background: a backup is
  // long, and its data.json is unpacked to read the start of it.
  static bool _isBackupAt(String path) => BackupZip.isBackupFile(path: path);
  static bool _isBackupIn(Uint8List bytes) => BackupZip.isBackupFile(bytes: bytes);

  /// Restores a backup ZIP with the progress and the result message of
  /// Settings > Import data, through the same restore. On success the sheet
  /// makes way for the cookbook the backup brought in.
  Future<void> _restoreBackup({String? path, Uint8List? bytes}) async {
    final l10n = AppLocalizations.of(context)!;
    final service = ExportImportService(ref.read(databaseProvider));
    _showLoading(l10n.importing);
    final result = await restoreBackupWithProgress(
      context,
      (onProgress) => path != null
          ? service.importFromZipPath(path, onProgress: onProgress)
          : service.importFromZipBytes(bytes!, onProgress: onProgress),
    );
    // Closed while the restore ran: the library has it all the same.
    if (!mounted) return;
    _hideLoading();
    if (result.success && ModalRoute.of(context)?.isCurrent == true) Navigator.of(context).pop();
    showBackupRestoreResult(context, result);
  }

  /// The first bytes of the file at [path], or nothing when it cannot be
  /// read.
  static Future<List<int>> _startOf(String? path) async {
    if (path == null) return const [];
    try {
      final start = <int>[];
      await for (final chunk in File(path).openRead(0, 16)) {
        start.addAll(chunk);
      }
      return start;
    } catch (_) {
      return const [];
    }
  }

  /// A PDF or a photo, by how [bytes] start, or null for anything else.
  static _FileKind? _kindOf(List<int> bytes) {
    bool has(int offset, List<int> signature) {
      if (bytes.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[offset + i] != signature[i]) return false;
      }
      return true;
    }

    if (has(0, '%PDF-'.codeUnits)) return _FileKind.pdf;
    final photo = has(0, const [0xFF, 0xD8, 0xFF]) ||
        has(0, const [0x89, 0x50, 0x4E, 0x47]) ||
        has(0, 'GIF8'.codeUnits) ||
        (has(0, 'RIFF'.codeUnits) && has(8, 'WEBP'.codeUnits)) ||
        has(0, const [0x49, 0x49, 0x2A, 0x00]) ||
        has(0, const [0x4D, 0x4D, 0x00, 0x2A]) ||
        (has(4, 'ftyp'.codeUnits) &&
            const ['heic', 'heix', 'hevc', 'mif1', 'msf1', 'avif', 'avis'].any((brand) => has(8, brand.codeUnits)));
    return photo ? _FileKind.photo : null;
  }

  Future<void> _createManually() async {
    final cookbookId = await _targetCookbook();
    if (cookbookId == null || !_onTop) return;
    Navigator.of(context).pop();
    context.push('/cookbook/$cookbookId/new-recipe');
  }

  /// Unified file import using FileImportDispatcher.
  /// Handles all formats: ZIP-based (Paprika, Mela, Recipe Keeper, Cookmate),
  /// text-based (MasterCook, Plan to Eat CSV, Cooklang, Living Cookbook),
  /// and legacy formats (MealMaster, HTML, Markdown, etc.)
  ///
  /// The file is what the picker handed over: its [bytes], or the [path] to
  /// read them from.
  Future<void> _processFileWithDispatcher(String filename, {Uint8List? bytes, String? path}) async {
    final l10n = AppLocalizations.of(context)!;
    final cancellation = _begin(l10n.importProcessing);
    if (bytes == null && path == null) {
      _hideLoading();
      _showError(l10n.importFileUnreadable);
      return;
    }
    // The file is read in the background from its path, not here and then
    // copied over, and the photos it carries go to a temporary folder there
    // instead of coming back as text. The preview deletes the folder once
    // the recipes are saved.
    final photoFolder = await _importPhotoFolder();
    var handedOver = false;
    try {
      // JSON might be our own export format: check first
      if (p.extension(filename).toLowerCase() == '.json') {
        final exported = await compute(_ownExportOf, (path: path, bytes: bytes, photoFolder: photoFolder));
        if (_stopped(cancellation)) return;
        if (exported != null) {
          _hideLoading();
          handedOver = await _processOwnExportFormat(
            exported,
            nothingFound: l10n.importNoRecipeInFile,
            temporaryFolder: photoFolder,
          );
          return;
        }
      }

      var skipped = 0;
      final recipes = await FileImportDispatcher.importFile(
        filename,
        path: path,
        bytes: bytes,
        photoFolder: photoFolder,
        onSkipped: (count) => skipped = count,
      );
      if (_stopped(cancellation)) return;

      _hideLoading();
      if (!recipes.any(hasRecipeContent)) {
        _showError(l10n.importNoRecipeInFile);
        return;
      }
      handedOver = await _showImportPreview(recipes, temporaryFolder: photoFolder, unreadable: skipped);
    } on FileImportException catch (e) {
      if (_stopped(cancellation)) return;
      _hideLoading();
      _showError(fileImportMessage(e, l10n));
    } catch (e) {
      if (_stopped(cancellation)) return;
      _hideLoading();
      _showError(l10n.failedToImport(friendlyReason(l10n, e)));
    } finally {
      if (!handedOver && photoFolder != null) unawaited(ImportPreviewScreen.deleteTemporaryFolder(photoFolder));
    }
  }

  /// A new temporary folder for the photos of one file import, or null where
  /// there is no file system (in the browser).
  static Future<String?> _importPhotoFolder() async {
    if (isWeb) return null;
    try {
      final temp = await getTemporaryDirectory();
      return p.join(temp.path, 'import_photos', '${DateTime.now().microsecondsSinceEpoch}');
    } catch (_) {
      return null;
    }
  }

  /// Handle Recipe Spellbook's own JSON export format: a cookbook export or
  /// a backup. Its [recipes] go through the preview like any others, into the
  /// cookbook that is open, and keep everything the file says about them.
  /// Returns whether the preview took [temporaryFolder] over.
  Future<bool> _processOwnExportFormat(
    List<ImportedRecipe> recipes, {
    required String nothingFound,
    String? temporaryFolder,
  }) async {
    if (!mounted) return false;
    if (!recipes.any(hasRecipeContent)) {
      _showError(nothingFound);
      return false;
    }
    return _showImportPreview(
      recipes,
      sourceText: AppLocalizations.of(context)!.importPreviewOwnExport(recipes.length),
      temporaryFolder: temporaryFolder,
    );
  }

  /// Opens the preview of [recipes]. False when it could not be shown, and
  /// [temporaryFolder] is then still the caller's to delete.
  Future<bool> _showImportPreview(
    List<ImportedRecipe> recipes, {
    String? sourceUrl,
    String? sourceText,
    VideoTextSource? videoTextSource,
    String? temporaryFolder,
    int unreadable = 0,
  }) async {
    if (!_onTop) return false;
    final cookbookId = await _targetCookbook();
    if (cookbookId == null || !_onTop) return false;
    // Navigate to the full import preview screen
    Navigator.of(context).pop(); // Close the new recipe dialog first
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ImportPreviewScreen(
          recipes: recipes,
          cookbookId: cookbookId,
          sourceUrl: sourceUrl,
          sourceText: sourceText,
          videoTextSource: videoTextSource,
          temporaryFolder: temporaryFolder,
          unreadable: unreadable,
        ),
      ),
    );
    return true;
  }

  /// The link box. Its import button shows once there is something in it.
  Widget _linkField(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final platform = _detected;
    final known = platform != null && platform != RecipePlatform.website;
    OutlineInputBorder border(Color? color) => OutlineInputBorder(
          borderRadius: Radii.photoAll,
          borderSide: color == null ? BorderSide.none : BorderSide(color: color, width: 2),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _urlController,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => _importFromUrl(),
          style: TextStyle(fontSize: 16, color: c.textPrimary),
          decoration: InputDecoration(
            hintText: l10n.addRecipeSheetLinkHint,
            hintStyle: TextStyle(fontSize: 16, color: c.textTertiary),
            prefixIcon: known
                ? Padding(padding: const EdgeInsets.all(Space.md), child: PlatformLogo(platform, size: 24))
                : Icon(Icons.link_rounded, color: c.textSecondary),
            suffixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(end: Space.xs),
              child: _hasLink
                  ? IconButton(
                      icon: Icon(Icons.close_rounded, color: c.textSecondary),
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      onPressed: _urlController.clear,
                    )
                  : TextButton(
                      onPressed: _pasteUrl,
                      child: Text(l10n.addSheetPaste, semanticsLabel: l10n.addRecipeSheetPasteFromClipboard),
                    ),
            ),
            filled: true,
            fillColor: c.fill,
            border: border(null),
            enabledBorder: border(null),
            focusedBorder: border(c.focusBorder),
            contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 17),
          ),
        ),
        if (_hasLink)
          Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: FilledButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                _importFromUrl();
              },
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52), shape: const StadiumBorder()),
              child: Text(
                known ? l10n.addRecipeSheetImportFrom(platformInfo(platform).name) : l10n.addRecipeSheetImportRecipe,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomPadding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: SheetPresentation.surfaceRadius(context),
      ),
      child: Material(type: MaterialType.transparency, child: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SheetHandle(top: 0, bottom: Space.sm),
                  SheetTitle(l10n.addRecipeSheetTitle, inset: false),
                  const SizedBox(height: Space.sm),
                  _linkField(context),
                  const SizedBox(height: Space.lg),
                  TouchGroup(
                    margin: EdgeInsets.zero,
                    children: [
                      if (supportsInAppBrowser)
                        TouchRow(
                          icon: Icons.public_rounded,
                          title: l10n.addSheetBrowseWeb,
                          subtitle: l10n.addSheetBrowseWebSub,
                          onTap: _importFromBrowser,
                        ),
                      if (supportsOcr)
                        TouchRow(
                          icon: Icons.photo_camera_outlined,
                          title: l10n.addSheetPhoto,
                          subtitle: l10n.addSheetPhotoSub,
                          onTap: _importFromImage,
                        ),
                      // Many pages of a printed cookbook in one sitting.
                      if (supportsBookScan && canAddRecipesTo(widget.cookbookId))
                        TouchRow(
                          icon: Icons.document_scanner_outlined,
                          title: l10n.bookScanTile,
                          subtitle: l10n.bookScanMoreSubtitle,
                          onTap: () async {
                            final cookbookId = await _targetCookbook();
                            if (cookbookId == null || !_onTop || !context.mounted) return;
                            // The sheet closes first, so start from a context
                            // that outlives it.
                            final root = Navigator.of(context, rootNavigator: true).context;
                            Navigator.pop(context);
                            startBookScan(root, cookbookId: cookbookId);
                          },
                        ),
                      TouchRow(
                        icon: Icons.notes_rounded,
                        title: l10n.addSheetText,
                        subtitle: l10n.addSheetTextSub,
                        onTap: _importFromText,
                      ),
                      TouchRow(
                        icon: Icons.folder_open_rounded,
                        title: l10n.addSheetFile,
                        subtitle: l10n.addSheetFileSub,
                        onTap: _importFromFile,
                      ),
                      TouchRow(
                        icon: Icons.auto_awesome_outlined,
                        title: l10n.aiImportAction,
                        subtitle: l10n.aiImportTileSub,
                        onTap: _openAiImport,
                      ),
                      if (supportsBarcodeScanner)
                        TouchRow(
                          icon: Icons.qr_code_scanner_rounded,
                          title: l10n.moreScanProduct,
                          subtitle: l10n.moreScanProductSubtitle,
                          onTap: _importFromBarcode,
                        ),
                      TouchRow(
                        icon: Icons.edit_outlined,
                        title: l10n.addSheetWrite,
                        onTap: _createManually,
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  TextButton(
                    onPressed: () {
                      // Desktop: open the guides in-shell (sidebar stays).
                      final desktop = Responsive.isDesktopLayout(context);
                      final router = GoRouter.of(context);
                      Navigator.pop(context);
                      if (desktop) {
                        router.push('/import-guides');
                      } else {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ImportGuidesScreen()));
                      }
                    },
                    child: Text(l10n.addRecipeSheetHowToImport),
                  ),
                ],
              ),
            ),
          ),

          // Loading overlay — shows the platform we're grabbing from
          if (_isLoading)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.96),
                  borderRadius: SheetPresentation.surfaceRadius(context),
                ),
                child: Material(type: MaterialType.transparency, child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_detected != null && _detected != RecipePlatform.website) ...[
                      PlatformLogo(_detected!, size: 56),
                      const SizedBox(height: 20),
                    ],
                    const SizedBox(width: 34, height: 34, child: CircularProgressIndicator(strokeWidth: 3)),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        (_detected != null && _detected != RecipePlatform.website)
                            ? l10n.addRecipeSheetGrabbing(platformInfo(_detected!).name)
                            : (_loadingMessage ?? l10n.loadingText),
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // A slow site or a long PDF can be stopped rather than
                    // waited out. A backup being restored cannot.
                    if (_running != null) ...[
                      const SizedBox(height: 16),
                      TextButton(onPressed: _cancelImport, child: Text(l10n.cancel)),
                    ],
                  ],
                )),
              ),
            ),
        ],
      )),
    );
  }
}

// ============ TEXT INPUT SHEET ============

/// What was pasted, and whether the AI is to read it.
typedef _PastedText = ({String text, bool useAi});

class _TextInputSheet extends StatefulWidget {
  /// Why the text is asked for, over the box.
  final String? message;
  const _TextInputSheet({this.message});
  @override
  State<_TextInputSheet> createState() => _TextInputSheetState();
}

class _TextInputSheetState extends State<_TextInputSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && mounted) setState(() => _controller.text = data!.text!);
  }

  void _done({required bool useAi}) {
    final text = _controller.text.trim();
    Navigator.pop(context, text.isEmpty ? null : (text: text, useAi: useAi));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: SheetPresentation.surfaceRadius(context)),
      child: Material(type: MaterialType.transparency, child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(
              l10n.pasteRecipeTitle,
              inset: false,
              trailing: TextButton.icon(onPressed: _paste, icon: const Icon(Icons.content_paste, size: 18), label: Text(l10n.actionPaste)),
            ),
            if (widget.message case final message?) ...[
              Semantics(
                liveRegion: true,
                child: Text(message, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
              ),
              const SizedBox(height: Space.md),
            ],
            const SizedBox(height: Space.sm),
            Flexible(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(hintText: l10n.pasteRecipeHint, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), alignLabelWithHint: true),
                maxLines: null, minLines: 10, autofocus: true,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _done(useAi: false),
              icon: const Icon(Icons.auto_fix_high),
              label: Text(l10n.parseRecipe),
            ),
            const SizedBox(height: Space.sm),
            OutlinedButton.icon(
              onPressed: () => _done(useAi: true),
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(l10n.aiImportAction),
            ),
          ],
        ),
      )),
    );
  }
}