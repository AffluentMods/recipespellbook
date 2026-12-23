import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/imported_recipe.dart';
import '../../../services/clip_importer.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/clip_request.dart';
import '../../widgets/new_recipe_dialog.dart' show friendlyImportError;
import 'choose_import_cookbook.dart';
import 'import_preview_screen.dart';
import '../../widgets/app_controls.dart';

/// The route the browser extension's clip links open (see [ClipRequest]),
/// on [parentNavigatorKey] when given.
GoRoute clipImportRoute({GlobalKey<NavigatorState>? parentNavigatorKey}) => GoRoute(
      path: ClipRequest.path,
      name: 'clip',
      parentNavigatorKey: parentNavigatorKey,
      pageBuilder: (context, state) => MaterialPage(
        key: state.pageKey,
        fullscreenDialog: true,
        child: ClipImportScreen(clip: ClipRequest.fromParameters(state.uri.queryParameters)),
      ),
    );

/// Imports a recipe page sent from the browser extension: reads the recipe,
/// asks which cookbook it goes to when there is a choice, then shows the
/// usual import preview.
class ClipImportScreen extends ConsumerStatefulWidget {
  /// Null when the link could not be read.
  final ClipRequest? clip;

  const ClipImportScreen({super.key, required this.clip});

  @override
  ConsumerState<ClipImportScreen> createState() => _ClipImportScreenState();
}

class _ClipImportScreenState extends ConsumerState<ClipImportScreen> {
  ImportedRecipe? _recipe;
  String? _cookbookId;
  String? _error;

  /// Whether the recipe waits on the clipboard for the user to paste it.
  bool _askPaste = false;

  /// Whether what was on the clipboard was something else.
  bool _pasteFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final clip = widget.clip;
    if (clip == null) {
      setState(() => _error = l10n.addRecipeLinkUnreadable);
      return;
    }
    if (clip.onClipboard && clip.jsonLd == null) {
      setState(() => _askPaste = true);
      return;
    }
    await _import(clip);
  }

  Future<void> _paste() async {
    final copied = await Clipboard.getData(Clipboard.kTextPlain).catchError((_) => null);
    if (!mounted) return;
    final clip = widget.clip!.withClipboard(copied?.text);
    if (clip == null) {
      setState(() => _pasteFailed = true);
      return;
    }
    await _import(clip);
  }

  Future<void> _import(ClipRequest clip) async {
    final l10n = AppLocalizations.of(context)!;
    if (_askPaste) setState(() => _askPaste = false);

    final ImportedRecipe recipe;
    try {
      recipe = await ClipImporter.load(clip);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyImportError(e, l10n));
      return;
    }
    if (!mounted) return;
    if (!hasRecipeContent(recipe)) {
      setState(() => _error = l10n.importNoRecipeAtLink);
      return;
    }

    final String? cookbookId;
    try {
      final choice = await chooseImportCookbook(context, ref.read, message: l10n.clipChooseCookbookMessage);
      if (!mounted) return;
      if (choice.none) {
        setState(() => _error = l10n.clipNoCookbook);
        return;
      }
      cookbookId = choice.id;
    } catch (e) {
      if (mounted) setState(() => _error = l10n.addRecipeLinkUnreadable);
      return;
    }
    if (cookbookId == null) {
      // Backed out of the choice.
      _close();
      return;
    }
    setState(() {
      _recipe = recipe;
      _cookbookId = cookbookId;
    });

    final photo = await ClipImporter.missingPhoto(clip, recipe);
    if (photo != null && mounted) setState(() => recipe.imageUrl = photo);
  }

  void _close() {
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    final cookbookId = _cookbookId;
    if (recipe != null && cookbookId != null) {
      return ImportPreviewScreen(
        recipes: [recipe],
        cookbookId: cookbookId,
        sourceUrl: widget.clip?.url,
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final error = _error;
    final title = widget.clip?.title;
    return Scaffold(
      appBar: touchAppBar(context, l10n.clipScreenTitle),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_askPaste) ...[
                    Icon(Icons.content_paste_rounded, size: 40, color: theme.accentText),
                    const SizedBox(height: 16),
                    Text(
                      _pasteFailed ? l10n.clipPasteOther : l10n.clipPastePrompt,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ] else if (error == null) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(l10n.importingRecipe, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                  ] else ...[
                    Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
                    const SizedBox(height: 16),
                    Text(error, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
                  ],
                  if (title != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (_askPaste) ...[
                    const SizedBox(height: 24),
                    FilledButton(onPressed: _paste, child: Text(l10n.clipPasteAction)),
                    const SizedBox(height: 8),
                    TextButton(onPressed: () => _import(widget.clip!), child: Text(l10n.clipReadPageInstead)),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 24),
                    FilledButton(onPressed: _close, child: Text(l10n.actionClose)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
