// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/update_providers.dart';
import '../../services/background_update.dart' show BackgroundReady;
import '../../services/update_check_service.dart' show sameRelease;
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/text_scale.dart';
import 'update_check_now.dart'
    show openReleaseNotes, openUpdate, releaseNotesUrl;

/// Slim, dismissible desktop banner mounted at the top of the Kitchen Table
/// content sheet when a newer non-dismissed release is available. Renders
/// nothing when there is no update, when hidden by [updateNoticeHiddenProvider],
/// or when already downloaded in the background (the title bar shows the quiet
/// "Update ready" pill instead).
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(inAppUpdateSupportedProvider)) {
      return const SizedBox.shrink();
    }
    final update = ref.watch(updateBannerProvider);
    if (update == null || ref.watch(updateNoticeHiddenProvider)) {
      return const SizedBox.shrink();
    }
    final background = ref.watch(backgroundUpdateProvider);
    if (background is BackgroundReady && sameRelease(background.info, update)) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final tone = update.critical ? c.destructive : c.accent;
    final ink = update.critical ? c.destructive : c.accentText;
    final buttonFg = update.critical ? scheme.onError : c.onAccent;
    final surface = Color.lerp(c.desktopWell, tone, 0.10)!;
    final border = Color.lerp(c.hairline, tone, 0.35)!;
    final hasDetails = releaseNotesUrl(update.version).isNotEmpty;

    final titleText = update.critical
        ? l10n.updateBannerImportantUpdate(update.version)
        : l10n.updateBannerVersionAvailable(update.version);

    Widget actionsWidget = Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (hasDetails)
          TextButton(
            key: const ValueKey('update-banner-details'),
            onPressed: () => openReleaseNotes(context, ref, update.version),
            style: TextButton.styleFrom(
              foregroundColor: ink,
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.xs + 2,
              ),
              minimumSize: const Size(0, 32),
              shape: const RoundedRectangleBorder(borderRadius: Radii.smAll),
            ),
            child: Text(
              l10n.updateBannerDetailsAction,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        FilledButton(
          key: const ValueKey('update-banner-update'),
          onPressed: () => openUpdate(context, ref, update),
          style: FilledButton.styleFrom(
            backgroundColor: tone,
            foregroundColor: buttonFg,
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md + 2,
              vertical: Space.xs + 2,
            ),
            minimumSize: const Size(0, 32),
            shape: const RoundedRectangleBorder(borderRadius: Radii.smAll),
          ),
          child: Text(
            l10n.updateBannerUpdateAction,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          key: const ValueKey('update-banner-dismiss'),
          onPressed: () => ref.read(updateBannerProvider.notifier).dismiss(),
          icon: const Icon(Icons.close_rounded, size: 17),
          color: c.textTertiary,
          tooltip: l10n.updateBannerDismissTooltip,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        ),
      ],
    );

    Widget textColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titleText,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (update.notes != null && update.notes!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              update.notes!,
              style: TextStyle(
                fontSize: 12,
                color: c.textSecondary,
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );

    return Semantics(
      liveRegion: true,
      label: titleText,
      child: Container(
        key: const ValueKey('update-banner'),
        width: double.infinity,
        decoration: BoxDecoration(
          color: surface,
          border: Border(bottom: BorderSide(color: border, width: 1)),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.sm + 2,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                textGrowth(context) > 1.3 || constraints.maxWidth < 720;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          update.critical
                              ? Icons.shield_outlined
                              : Icons.arrow_circle_up_rounded,
                          size: 18,
                          color: ink,
                        ),
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(child: textColumn),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  actionsWidget,
                ],
              );
            }
            return Row(
              children: [
                Icon(
                  update.critical
                      ? Icons.shield_outlined
                      : Icons.arrow_circle_up_rounded,
                  size: 18,
                  color: ink,
                ),
                const SizedBox(width: Space.md),
                Expanded(child: textColumn),
                const SizedBox(width: Space.md),
                actionsWidget,
              ],
            );
          },
        ),
      ),
    );
  }
}
