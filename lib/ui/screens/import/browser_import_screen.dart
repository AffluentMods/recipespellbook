import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/imported_recipe.dart';
import '../../../services/browser_page_extract.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_snackbar.dart';

/// Result returned when the user imports from [BrowserImportScreen].
class BrowserImportOutcome {
  final List<ImportedRecipe> recipes;
  final String? aiText;
  final String sourceUrl;

  const BrowserImportOutcome._({
    this.recipes = const [],
    this.aiText,
    required this.sourceUrl,
  });

  /// Structured recipe(s) extracted directly from the loaded page.
  factory BrowserImportOutcome.recipes(
    List<ImportedRecipe> recipes, {
    required String sourceUrl,
  }) =>
      BrowserImportOutcome._(
        recipes: List.unmodifiable(recipes),
        sourceUrl: sourceUrl,
      );

  /// Visible page text handed off to the AI importer when no structured recipe
  /// markup was found on the page.
  factory BrowserImportOutcome.aiText(
    String text, {
    required String sourceUrl,
  }) =>
      BrowserImportOutcome._(
        aiText: text,
        sourceUrl: sourceUrl,
      );

  bool get hasRecipes => recipes.isNotEmpty;
  bool get hasAiText => aiText != null && aiText!.trim().isNotEmpty;
}

/// In-app web browser screen for loading login-gated, JS-rendered, or
/// direct-import-restricted recipe pages and extracting the active page.
///
/// Uses [WebViewWidget] only when [supportsInAppBrowser] is true (iOS, Android,
/// macOS). Never logs or persists credentials or cookies.
class BrowserImportScreen extends StatefulWidget {
  final String? initialUrl;

  /// Test hook replacing the native [WebViewWidget] surface.
  @visibleForTesting
  final WidgetBuilder? webViewBuilder;

  /// Test hook replacing `WebViewController.runJavaScriptReturningResult`.
  @visibleForTesting
  final Future<Object?> Function()? pageExtractor;

  /// Test hook notified whenever a validated URL is submitted or loaded.
  @visibleForTesting
  final void Function(Uri uri)? onNavigate;

  const BrowserImportScreen({
    super.key,
    this.initialUrl,
    this.webViewBuilder,
    this.pageExtractor,
    this.onNavigate,
  });

  @override
  State<BrowserImportScreen> createState() => _BrowserImportScreenState();
}

class _BrowserImportScreenState extends State<BrowserImportScreen> {
  final _urlController = TextEditingController();
  final _urlFocusNode = FocusNode();

  WebViewController? _controller;
  Uri? _activeUri;
  String _currentUrl = '';
  bool _canGoBack = false;
  bool _canGoForward = false;
  int _progress = 0;
  bool _isLoading = false;
  bool _isExtracting = false;
  BrowserExtractResult? _noRecipeResult;

  bool get _hasWebSurface =>
      widget.webViewBuilder != null || supportsInAppBrowser;

  @override
  void initState() {
    super.initState();
    final rawInitial = widget.initialUrl?.trim();
    if (rawInitial != null && rawInitial.isNotEmpty) {
      final parsed = parseAllowedBrowserUrl(rawInitial);
      if (parsed != null) {
        _activeUri = parsed;
        _currentUrl = parsed.toString();
        _urlController.text = _currentUrl;
        if (widget.webViewBuilder == null && supportsInAppBrowser) {
          _initController(initialUri: parsed);
        }
      } else {
        _urlController.text = rawInitial;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          AppSnackbar.error(
            context,
            AppLocalizations.of(context)!.browserImportInvalidUrl,
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  void _initController({Uri? initialUri}) {
    if (_controller != null || !supportsInAppBrowser) return;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null || !isAllowedBrowserNavigation(uri)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onProgress: (progress) {
            if (!mounted) return;
            setState(() {
              _progress = progress.clamp(0, 100);
              _isLoading = progress < 100;
            });
          },
          onPageStarted: (url) {
            if (!mounted) return;
            _syncDisplayedUrl(url);
            setState(() {
              _isLoading = true;
              _noRecipeResult = null;
            });
            _refreshNavButtons();
          },
          onUrlChange: (change) {
            if (!mounted || change.url == null) return;
            _syncDisplayedUrl(change.url!);
            _refreshNavButtons();
          },
          onPageFinished: (url) {
            if (!mounted) return;
            _syncDisplayedUrl(url);
            setState(() {
              _isLoading = false;
              _progress = 100;
            });
            _refreshNavButtons();
          },
        ),
      );
    _controller = controller;
    if (initialUri != null) {
      controller.loadRequest(initialUri);
    }
  }

  void _syncDisplayedUrl(String rawUrl) {
    final parsed = parseAllowedBrowserUrl(rawUrl);
    if (parsed == null) return;
    final normalized = parsed.toString();
    final schemeChanged = _activeUri?.scheme.toLowerCase() != parsed.scheme.toLowerCase();
    _activeUri = parsed;
    _currentUrl = normalized;
    if (!_urlFocusNode.hasFocus && _urlController.text != normalized) {
      _urlController.text = normalized;
    }
    if (schemeChanged && mounted) {
      setState(() {});
    }
  }

  Future<void> _refreshNavButtons() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      final back = await controller.canGoBack();
      final forward = await controller.canGoForward();
      if (!mounted) return;
      if (back != _canGoBack || forward != _canGoForward) {
        setState(() {
          _canGoBack = back;
          _canGoForward = forward;
        });
      }
    } catch (_) {
      // Ignore transient WebView channel errors while disposing.
    }
  }

  void _submitUrl() {
    final l10n = AppLocalizations.of(context)!;
    final parsed = parseAllowedBrowserUrl(_urlController.text);
    if (parsed == null) {
      AppSnackbar.error(context, l10n.browserImportInvalidUrl);
      return;
    }
    _urlFocusNode.unfocus();
    final normalized = parsed.toString();
    setState(() {
      _activeUri = parsed;
      _currentUrl = normalized;
      _urlController.text = normalized;
      _noRecipeResult = null;
    });
    widget.onNavigate?.call(parsed);
    if (widget.webViewBuilder == null && supportsInAppBrowser) {
      if (_controller == null) {
        _initController(initialUri: parsed);
      } else {
        _controller!.loadRequest(parsed);
      }
    }
  }

  Future<void> _goBack() async {
    final controller = _controller;
    if (controller == null || !_canGoBack) return;
    await controller.goBack();
    await _refreshNavButtons();
  }

  Future<void> _goForward() async {
    final controller = _controller;
    if (controller == null || !_canGoForward) return;
    await controller.goForward();
    await _refreshNavButtons();
  }

  Future<void> _reload() async {
    final controller = _controller;
    if (controller == null) {
      if (_activeUri != null) _submitUrl();
      return;
    }
    await controller.reload();
  }

  Future<void> _importActivePage() async {
    if (_isExtracting) return;
    final canExtract = widget.pageExtractor != null || _controller != null;
    if (!canExtract) {
      if (_urlController.text.trim().isNotEmpty) {
        _submitUrl();
      } else {
        AppSnackbar.error(
          context,
          AppLocalizations.of(context)!.browserImportInvalidUrl,
        );
      }
      return;
    }

    setState(() {
      _isExtracting = true;
      _noRecipeResult = null;
    });

    Object? rawResult;
    try {
      rawResult = widget.pageExtractor != null
          ? await widget.pageExtractor!()
          : await _controller!.runJavaScriptReturningResult(
              browserPageExtractScript,
            );
    } catch (_) {
      rawResult = null;
    }

    if (!mounted) return;
    final extracted = extractRecipesFromBrowserResult(
      rawResult,
      fallbackUrl: _currentUrl,
    );
    setState(() => _isExtracting = false);

    // Require at least one ingredient so plain login walls or paywall prose
    // parsed by the plain-text fallback do not falsely trigger recipe preview.
    final usableRecipes = extracted.recipes
        .where((r) => r.ingredients.isNotEmpty)
        .toList();
    if (usableRecipes.isNotEmpty) {
      Navigator.of(context).pop(
        BrowserImportOutcome.recipes(
          usableRecipes,
          sourceUrl: extracted.pageUrl,
        ),
      );
      return;
    }

    setState(() => _noRecipeResult = extracted);
  }

  void _extractWithAi() {
    final result = _noRecipeResult;
    if (result == null || !result.hasTextForAi) return;
    Navigator.of(context).pop(
      BrowserImportOutcome.aiText(
        result.visibleText,
        sourceUrl: result.pageUrl,
      ),
    );
  }

  Widget _buildUrlField(BuildContext context, AppColors c, AppLocalizations l10n) {
    OutlineInputBorder border(Color? color) => OutlineInputBorder(
          borderRadius: Radii.mdAll,
          borderSide: color == null
              ? BorderSide.none
              : BorderSide(color: color, width: 1.5),
        );
    final urlPrefixIcon = switch (_activeUri?.scheme.toLowerCase()) {
      'https' => Icons.lock_outline_rounded,
      'http' => Icons.lock_open_rounded,
      _ => Icons.public_rounded,
    };
    return TextField(
      controller: _urlController,
      focusNode: _urlFocusNode,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.go,
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: (_) => _submitUrl(),
      style: TextStyle(fontSize: 14.5, color: c.textPrimary),
      decoration: InputDecoration(
        isDense: true,
        hintText: l10n.browserImportUrlHint,
        hintStyle: TextStyle(fontSize: 14.5, color: c.textTertiary),
        prefixIcon: Icon(
          urlPrefixIcon,
          size: 18,
          color: c.textTertiary,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        suffixIcon: IconButton(
          icon: Icon(Icons.arrow_forward_rounded, size: 18, color: c.accentText),
          tooltip: l10n.browserImportGoTooltip,
          visualDensity: VisualDensity.compact,
          onPressed: _submitUrl,
        ),
        filled: true,
        fillColor: c.fill,
        border: border(null),
        enabledBorder: border(null),
        focusedBorder: border(c.focusBorder),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.sm,
          vertical: Space.sm + 2,
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, AppColors c, AppLocalizations l10n) {
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16.0;
    final wideToolbar = width >= 600 && textScale < 1.5;

    final closeButton = IconButton(
      icon: Icon(Icons.close_rounded, color: c.textPrimary),
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      onPressed: () => Navigator.of(context).pop(),
    );
    final backButton = IconButton(
      icon: Icon(
        Icons.arrow_back_rounded,
        color: _canGoBack ? c.textPrimary : c.textTertiary,
      ),
      tooltip: l10n.browserImportBackTooltip,
      onPressed: _canGoBack ? _goBack : null,
    );
    final forwardButton = IconButton(
      icon: Icon(
        Icons.arrow_forward_rounded,
        color: _canGoForward ? c.textPrimary : c.textTertiary,
      ),
      tooltip: l10n.browserImportForwardTooltip,
      onPressed: _canGoForward ? _goForward : null,
    );
    final reloadButton = IconButton(
      icon: Icon(Icons.refresh_rounded, color: c.textPrimary),
      tooltip: l10n.browserImportReloadTooltip,
      onPressed: _activeUri != null ? _reload : null,
    );

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (wideToolbar)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.sm,
                  vertical: Space.xs,
                ),
                child: Row(
                  children: [
                    closeButton,
                    backButton,
                    forwardButton,
                    reloadButton,
                    const SizedBox(width: Space.xs),
                    Expanded(child: _buildUrlField(context, c, l10n)),
                  ],
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.xs,
                  Space.xs,
                  Space.xs,
                  0,
                ),
                child: Row(
                  children: [
                    closeButton,
                    Expanded(
                      child: Text(
                        l10n.browserImportTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    backButton,
                    forwardButton,
                    reloadButton,
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  Space.xs,
                  Space.md,
                  Space.sm,
                ),
                child: _buildUrlField(context, c, l10n),
              ),
            ],
            if (_isLoading)
              LinearProgressIndicator(
                minHeight: 2.5,
                value: _progress > 0 && _progress < 100
                    ? _progress / 100.0
                    : null,
                color: c.accent,
                backgroundColor: c.fill,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppColors c, AppLocalizations l10n) {
    if (!_hasWebSurface) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.public_off_rounded, size: 48, color: c.textTertiary),
              const SizedBox(height: Space.md),
              Text(
                l10n.browserImportUnsupported,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    if (_activeUri == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.xxl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: c.fill,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.public_rounded,
                    size: 28,
                    color: c.accentText,
                  ),
                ),
                const SizedBox(height: Space.lg),
                Text(
                  l10n.browserImportEmptyTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: Space.sm),
                Text(
                  l10n.browserImportEmptyBody,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: c.textSecondary, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (widget.webViewBuilder != null) {
      return widget.webViewBuilder!(context);
    }

    final controller = _controller;
    if (controller == null) {
      return const SizedBox.shrink();
    }
    return WebViewWidget(controller: controller);
  }

  Widget _buildNoRecipeBanner(
    BuildContext context,
    AppColors c,
    AppLocalizations l10n,
    BrowserExtractResult result,
  ) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.34),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.md,
            Space.lg,
            Space.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: Space.xxs),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: c.accentText,
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Text(
                      l10n.browserImportNoRecipeFound,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: c.textPrimary, height: 1.35),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.xs,
                children: [
                  if (result.hasTextForAi)
                    OutlinedButton.icon(
                      onPressed: _extractWithAi,
                      icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                      label: Text(l10n.browserImportExtractWithAi),
                    ),
                  TextButton(
                    onPressed: () => setState(() => _noRecipeResult = null),
                    child: Text(l10n.browserImportKeepBrowsing),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    AppColors c,
    AppLocalizations l10n,
  ) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16.0;
    final wideBar = width >= 600 && textScale < 1.5;
    final canPressImport = !_isExtracting &&
        (_activeUri != null || widget.pageExtractor != null) &&
        _hasWebSurface;

    final helperText = Text(
      l10n.browserImportHelper,
      maxLines: textScale >= 1.5 ? 2 : 3,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: c.textSecondary, height: 1.35),
    );

    final importButton = FilledButton.icon(
      onPressed: canPressImport ? _importActivePage : null,
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.xl,
          vertical: Space.sm + 2,
        ),
        shape: const StadiumBorder(),
      ),
      icon: _isExtracting
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.onAccent,
              ),
            )
          : const Icon(Icons.download_rounded, size: 20),
      label: Text(
        _isExtracting ? l10n.browserImportExtracting : l10n.browserImportAction,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: size.height * 0.30),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.sm + 2,
              Space.lg,
              Space.sm + 2,
            ),
            child: wideBar
                ? Row(
                    children: [
                      Expanded(child: helperText),
                      const SizedBox(width: Space.lg),
                      importButton,
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      helperText,
                      const SizedBox(height: Space.sm),
                      importButton,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: c.surface,
      body: Column(
        children: [
          _buildTopBar(context, c, l10n),
          Expanded(child: _buildBody(context, c, l10n)),
          if (_noRecipeResult case final noRecipe?)
            _buildNoRecipeBanner(context, c, l10n, noRecipe),
          _buildBottomBar(context, c, l10n),
        ],
      ),
    );
  }
}
