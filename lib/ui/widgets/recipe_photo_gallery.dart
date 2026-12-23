import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:url_launcher/url_launcher.dart';

import '../../database/database.dart' show Recipe;
import '../../l10n/app_localizations.dart';
import '../../models/recipe_extras.dart';
import '../../services/image_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/default_recipe_images.dart';
import '../../utils/platform_utils.dart' show isMobile;
import '../../utils/video_link.dart';
import 'app_controls.dart';
import 'app_snackbar.dart';
import 'recipe_extra_photos_editor.dart' show extraPhotoSource;
import 'recipe_image.dart';

/// Every photo of [recipe] that can be shown, the main one first.
List<String> recipePhotoSources(Recipe recipe) {
  bool shows(String? path) => path != null && (ImageService.isServerPath(path) || FileExistsCache.exists(path));
  return [
    if (shows(recipe.imagePath)) recipe.imagePath! else ?defaultRecipeImageAsset(recipe.id),
    for (final photo in RecipeExtras.parse(recipe.extrasJson).photos)
      if (shows(extraPhotoSource(photo))) extraPhotoSource(photo)!,
  ];
}

Widget _photo(String source, {required BoxFit fit, int? cacheHeight}) => source.startsWith('assets/')
    ? Image.asset(source, fit: fit)
    : RecipeImage(
        imagePath: source,
        width: double.infinity,
        height: double.infinity,
        fit: fit,
        memCacheHeight: cacheHeight,
      );

/// Several photos of a recipe to swipe through. A tap opens them full screen.
class RecipePhotoPager extends StatefulWidget {
  const RecipePhotoPager({super.key, required this.sources, this.dotsBottom = Space.md});

  final List<String> sources;

  /// Room under the dots, where the page overlaps the photo.
  final double dotsBottom;

  @override
  State<RecipePhotoPager> createState() => _RecipePhotoPagerState();
}

class _RecipePhotoPagerState extends State<RecipePhotoPager> {
  final _controller = PageController();
  int _page = 0;

  @override
  void didUpdateWidget(RecipePhotoPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= widget.sources.length) _page = widget.sources.length - 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final last = await showRecipePhotos(context, widget.sources, initial: _page);
    // Come back to the photo that was looked at last.
    if (last != null && mounted && _controller.hasClients) _controller.jumpToPage(last);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = widget.sources.length;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: total,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, i) => Semantics(
            image: true,
            child: Clickable(
              onTap: _open,
              semanticLabel: l10n.photoPosition(i + 1, total),
              focusRadius: BorderRadius.zero,
              builder: (context, _) => _photo(
                widget.sources[i],
                fit: BoxFit.cover,
                cacheHeight: (800 * MediaQuery.devicePixelRatioOf(context)).toInt(),
              ),
            ),
          ),
        ),
        // A mouse cannot swipe.
        if (!isMobile) _PageArrows(controller: _controller, page: _page, total: total),
        Positioned(
          left: 0,
          right: 0,
          bottom: widget.dotsBottom,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < total; i++)
                    AnimatedContainer(
                      duration: Motion.fast,
                      width: i == _page ? 18 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: i == _page ? 1 : 0.6),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 3)],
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
}

class _PageArrows extends StatelessWidget {
  const _PageArrows({required this.controller, required this.page, required this.total});

  final PageController controller;
  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget arrow(IconData icon, int to) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: IconButton(
            style: IconButton.styleFrom(backgroundColor: Colors.black45, foregroundColor: Colors.white),
            icon: Icon(icon),
            tooltip: l10n.photoPosition(to + 1, total),
            onPressed: () => controller.animateToPage(to, duration: Motion.base, curve: Motion.standard),
          ),
        );
    return Row(
      children: [
        if (page > 0) arrow(Icons.chevron_left_rounded, page - 1),
        const Spacer(),
        if (page < total - 1) arrow(Icons.chevron_right_rounded, page + 1),
      ],
    );
  }
}

/// Opens [sources] full screen, to swipe and zoom. Completes with the one that
/// was on screen last.
Future<int?> showRecipePhotos(BuildContext context, List<String> sources, {int initial = 0}) =>
    Navigator.of(context, rootNavigator: true).push<int>(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, _, _) => _PhotoViewer(sources: sources, initial: initial),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    );

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.sources, required this.initial});

  final List<String> sources;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _page = widget.initial;

  /// While zoomed in, a drag moves the photo and does not turn the page.
  bool _zoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => Navigator.pop(context, _page);

  void _go(int by) {
    final to = _page + by;
    if (to < 0 || to >= widget.sources.length) return;
    _controller.animateToPage(to, duration: Motion.base, curve: Motion.standard);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = widget.sources.length;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _close,
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _controller,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                itemCount: total,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: _close,
                  child: Semantics(
                    image: true,
                    label: l10n.photoPosition(i + 1, total),
                    child: _ZoomablePhoto(
                      onZoomed: (zoomed) {
                        if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                      },
                      child: _photo(widget.sources[i], fit: BoxFit.contain),
                    ),
                  ),
                ),
              ),
              if (!isMobile && !_zoomed) _PageArrows(controller: _controller, page: _page, total: total),
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Row(
                      children: [
                        const SizedBox(width: 48),
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(
                              total > 1 ? '${_page + 1} / $total' : '',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 15),
                            ),
                          ),
                        ),
                        IconButton(
                          style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white),
                          icon: const Icon(Icons.close),
                          tooltip: l10n.actionClose,
                          onPressed: _close,
                        ),
                      ],
                    ),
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

class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({required this.child, required this.onZoomed});

  final Widget child;
  final ValueChanged<bool> onZoomed;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _transform = TransformationController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(() {
      final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
      if (zoomed == _zoomed) return;
      setState(() => _zoomed = zoomed);
      widget.onZoomed(zoomed);
    });
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
        transformationController: _transform,
        maxScale: 4,
        panEnabled: _zoomed,
        child: widget.child,
      );
}

/// "Watch the video": opens in the site's app or the browser. The tooltip
/// names the site.
class RecipeVideoLine extends StatelessWidget {
  const RecipeVideoLine({super.key, required this.url});

  final Uri url;

  Future<void> _open(BuildContext context) async {
    final failed = AppLocalizations.of(context)!.videoOpenFailed;
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && context.mounted) AppSnackbar.error(context, failed);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Clickable(
      onTap: () => _open(context),
      tooltip: videoSiteOf(url),
      builder: (context, hovered) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_outline_rounded, size: 17, color: c.accentText),
            const SizedBox(width: Space.xs + 2),
            Flexible(
              child: Text(
                AppLocalizations.of(context)!.videoWatch,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: c.accentText,
                  decoration: hovered ? TextDecoration.underline : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
