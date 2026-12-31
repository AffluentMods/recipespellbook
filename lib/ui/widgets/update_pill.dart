// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart' show appVersionProvider;
import '../../providers/update_providers.dart';
import '../../router/router.dart' show rootNavigatorKey;
import '../../services/background_update.dart' show BackgroundReady;
import '../../services/update_check_service.dart'
    show UpdateInfo, isMajorUpdate, sameRelease;
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'update_dialog.dart';

/// Compact Kitchen Table pill mounted in the desktop title bar when a newer
/// signed release is available ("Update available" / "Major update available")
/// or staged in the background ("Update ready", shown quietly on the chrome
/// surface). Hidden on mobile, Store builds, or when [updateNoticeHiddenProvider]
/// is true.
class UpdatePill extends ConsumerStatefulWidget {
  const UpdatePill({super.key});

  @override
  ConsumerState<UpdatePill> createState() => _UpdatePillState();
}

class _UpdatePillState extends ConsumerState<UpdatePill> {
  bool _hover = false;

  void _openDialog(UpdateInfo info) {
    // DesktopTitleBar is mounted above the Navigator in DesktopWindowFrame.
    final navCtx = rootNavigatorKey.currentContext ??
        (Navigator.maybeOf(context) != null ? context : null);
    if (navCtx == null || !navCtx.mounted) return;
    showUpdateDialog(navCtx, info);
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(inAppUpdateSupportedProvider)) {
      return const SizedBox.shrink();
    }
    final update = ref.watch(availableUpdateProvider);
    if (update == null || ref.watch(updateNoticeHiddenProvider)) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final background = ref.watch(backgroundUpdateProvider);
    if (background is BackgroundReady && sameRelease(background.info, update)) {
      return _buildReady(context, l10n, background);
    }
    return _buildAvailable(context, l10n, update);
  }

  Widget _buildAvailable(
    BuildContext context,
    AppLocalizations? l10n,
    UpdateInfo update,
  ) {
    final c = context.appColors;
    final current = ref.watch(appVersionProvider).valueOrNull;
    final major = current != null && isMajorUpdate(current, update.version);
    final label = major
        ? (l10n?.updatePillMajor ?? 'Major update available')
        : (l10n?.updatePill ?? 'Update available');
    final tooltip = update.critical
        ? (l10n?.updatePillCriticalTooltip(update.version) ??
            'Important update ${update.version} is available')
        : (l10n?.updatePillTooltip(update.version) ??
            'Version ${update.version} is available');

    final fill = update.critical ? c.destructive : c.accent;
    final ink = update.critical
        ? Theme.of(context).colorScheme.onError
        : c.onAccent;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.25,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: Space.sm),
        child: Tooltip(
          message: tooltip,
          waitDuration: const Duration(milliseconds: 400),
          child: Semantics(
            button: true,
            label: label,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hover = true),
              onExit: (_) => setState(() => _hover = false),
              child: Material(
                color: _hover ? Color.lerp(fill, c.desktopPage, 0.10) : fill,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('update-pill'),
                  onTap: () => _openDialog(update),
                  hoverColor: Colors.transparent,
                  highlightColor: c.pressedFill,
                  splashFactory: NoSplash.splashFactory,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 32,
                      maxHeight: 36,
                      maxWidth: 196,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            update.critical
                                ? Icons.shield_outlined
                                : Icons.arrow_circle_up_rounded,
                            size: 15,
                            color: ink,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: ink,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReady(
    BuildContext context,
    AppLocalizations? l10n,
    BackgroundReady ready,
  ) {
    final c = context.appColors;
    final label = l10n?.updatePillReady ?? 'Update ready';
    final tooltip = ready.atQuit
        ? (l10n?.updatePillReadyTooltip(ready.info.version) ??
            'Version ${ready.info.version} is ready and will install when you close the app')
        : (l10n?.updatePillReadyAdminTooltip(ready.info.version) ??
            'Version ${ready.info.version} is downloaded and ready to install');

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.25,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: Space.sm),
        child: Tooltip(
          message: tooltip,
          waitDuration: const Duration(milliseconds: 400),
          child: Semantics(
            button: true,
            label: label,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _hover = true),
              onExit: (_) => setState(() => _hover = false),
              child: Material(
                color: _hover ? c.hoverFill : Colors.transparent,
                shape: StadiumBorder(
                  side: BorderSide(color: _hover ? c.outline : c.hairline),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('update-pill-ready'),
                  onTap: () => _openDialog(ready.info),
                  hoverColor: Colors.transparent,
                  highlightColor: c.pressedFill,
                  splashFactory: NoSplash.splashFactory,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 32,
                      maxHeight: 36,
                      maxWidth: 180,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md - 2,
                        vertical: Space.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            key: const ValueKey('update-ready-dot'),
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: c.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: c.textSecondary,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
