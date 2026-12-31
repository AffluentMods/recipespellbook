// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

import '../../models/recipe_pair.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_controls.dart';

/// Localized short label for a paired recipe's version role.
String versionRoleLabel(AppLocalizations l10n, PairRole role) {
  return switch (role) {
    PairRole.home => l10n.versionAtHome,
    PairRole.chef => l10n.versionChef,
  };
}

/// Two-segment switch ("At home" | "Chef") built on [TouchSegmented].
///
/// Shown at the top of a paired recipe and inside the pairing sheet. While
/// [enabled] is false (for example during an in-flight version swap), taps are
/// ignored so rapid clicks cannot race.
class VersionSwitch extends StatelessWidget {
  final PairRole role;
  final ValueChanged<PairRole> onChanged;
  final bool enabled;
  final bool expand;

  const VersionSwitch({
    super.key,
    required this.role,
    required this.onChanged,
    this.enabled = true,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.versionGroupLabel,
      child: IgnorePointer(
        ignoring: !enabled,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.6,
          duration: Motion.fast,
          child: TouchSegmented<PairRole>(
            selected: role,
            expand: expand,
            onChanged: onChanged,
            segments: [
              TouchSegment(
                value: PairRole.home,
                label: l10n.versionAtHome,
              ),
              TouchSegment(
                value: PairRole.chef,
                label: l10n.versionChef,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle badge for paired recipes on cards and headers.
///
/// Set [onPhoto] to true when floating over a recipe photograph on a grid card.
class VersionBadge extends StatelessWidget {
  final PairRole role;
  final bool onPhoto;

  const VersionBadge({
    super.key,
    required this.role,
    this.onPhoto = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final label = versionRoleLabel(l10n, role);

    return Container(
      constraints: const BoxConstraints(maxWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: onPhoto
            ? c.card.withValues(alpha: 0.94)
            : c.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: onPhoto ? c.hairline : c.accent.withValues(alpha: 0.28),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: onPhoto ? c.textPrimary : c.accentText,
          height: 1.2,
        ),
      ),
    );
  }
}

/// Single-line metadata text that prepends the version label in accent ink
/// when [role] is non-null (for example "Chef, 2h 30m").
class VersionMetaLine extends StatelessWidget {
  final PairRole? role;
  final String meta;
  final TextStyle? style;
  final int maxLines;

  const VersionMetaLine({
    super.key,
    required this.role,
    required this.meta,
    this.style,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    if (role == null && meta.isEmpty) return const SizedBox.shrink();
    final c = context.appColors;
    final baseStyle = style ??
        Theme.of(context).textTheme.bodySmall?.copyWith(color: c.textTertiary) ??
        TextStyle(fontSize: 13, color: c.textTertiary);

    if (role == null) {
      return Text(
        meta,
        style: baseStyle,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final roleText = versionRoleLabel(l10n, role!);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: roleText,
            style: baseStyle.copyWith(
              color: c.accentText,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (meta.isNotEmpty)
            TextSpan(
              text: ', $meta',
              style: baseStyle,
            ),
        ],
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
