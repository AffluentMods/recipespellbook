import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/text_scale.dart';
import 'keycap.dart';
import 'tap_area.dart';

// ═══════════════════════════════════════════════════════════════════
// Shared controls of the app's design language. Built pointer-first for the
// desktop shell, but token-driven and size-agnostic so phone/tablet screens
// can adopt them too.
// ═══════════════════════════════════════════════════════════════════

/// A selectable list row: leading icon, label, optional trailing (count,
/// keycap, chevron). Hover / pressed / selected / focus states all come from
/// the theme's accent and text tones, so it works in every palette.
///
/// Used by the desktop sidebar, the settings section list and the shopping
/// lists pane — anything that is "one of N places".
class NavRow extends StatelessWidget {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? tooltip;

  /// Icon-only presentation (collapsed sidebar). The label moves into the
  /// tooltip.
  final bool iconOnly;
  final double height;
  final Color? iconColor;
  final void Function(Offset globalPosition)? onSecondaryTap;

  const NavRow({
    super.key,
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.selected = false,
    this.onTap,
    this.trailing,
    this.tooltip,
    this.iconOnly = false,
    this.height = DesktopMetrics.rowHeight,
    this.iconColor,
    this.onSecondaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = selected ? c.textPrimary : c.textSecondary;
    final iconFg = iconColor ?? (selected ? c.accent : c.textTertiary);

    Widget row = Material(
      color: selected ? c.selectedFill : Colors.transparent,
      borderRadius: Radii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.mdAll,
        hoverColor: c.hoverFill,
        highlightColor: c.pressedFill,
        splashFactory: NoSplash.splashFactory,
        onSecondaryTapUp: onSecondaryTap == null
            ? null
            : (d) => onSecondaryTap!(d.globalPosition),
        child: SizedBox(
          height: height,
          child: iconOnly
              ? Center(
                  child: Icon(
                    selected ? (selectedIcon ?? icon) : icon,
                    size: 19,
                    color: iconFg,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.sm + 2),
                  child: Row(
                    children: [
                      Icon(
                        selected ? (selectedIcon ?? icon) : icon,
                        size: 18,
                        color: iconFg,
                      ),
                      const SizedBox(width: Space.md - 1),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.2,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: fg,
                          ),
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: Space.sm),
                        trailing!,
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );

    final tip = tooltip ?? (iconOnly ? label : null);
    if (tip != null) {
      row = Tooltip(
        message: tip,
        waitDuration: const Duration(milliseconds: 500),
        preferBelow: false,
        verticalOffset: iconOnly ? 0 : 20,
        child: row,
      );
    }
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: row,
    );
  }
}

/// A quiet count shown at the end of a [NavRow] (item totals, not alerts).
class RowCount extends StatelessWidget {
  final int count;
  final bool emphasized;
  const RowCount(this.count, {super.key, this.emphasized = false});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Text(
      count > 9999 ? '9999+' : '$count',
      style: TextStyle(
        fontSize: 12,
        fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
        color: emphasized ? c.accentText : c.textTertiary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// Label that heads a group of rows ("Library", "Plan"). [large] is the
/// heading of the touch pages.
class GroupLabel extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;
  final Widget? trailing;
  final bool large;
  const GroupLabel(
    this.text, {
    super.key,
    this.large = false,
    this.padding = const EdgeInsets.fromLTRB(
      Space.sm + 2,
      Space.lg,
      Space.sm,
      Space.xs + 2,
    ),
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: large ? 17 : 12.5,
                fontWeight: large ? FontWeight.w700 : FontWeight.w600,
                color: large ? c.textPrimary : c.textTertiary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Compact square icon button for toolbars and page headers: 32 px, hover
/// fill, tooltip that includes the keyboard shortcut when there is one.
class ToolbarIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final String? shortcut;
  final VoidCallback? onPressed;
  final bool selected;
  final double size;
  final double iconSize;
  final Color? color;

  const ToolbarIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.shortcut,
    this.selected = false,
    this.size = 32,
    this.iconSize = 18,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      container: true,
      child: Tooltip(
        message: withShortcut(tooltip, shortcut),
        waitDuration: const Duration(milliseconds: 500),
        child: Material(
          color: selected ? c.selectedFill : Colors.transparent,
          borderRadius: Radii.mdAll,
          child: InkWell(
            onTap: onPressed,
            borderRadius: Radii.mdAll,
            hoverColor: c.hoverFill,
            highlightColor: c.pressedFill,
            splashFactory: NoSplash.splashFactory,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: iconSize,
                color: onPressed == null
                    ? c.textTertiary.withValues(alpha: 0.5)
                    : (color ?? (selected ? c.accentText : c.textSecondary)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page header of the design language: an editorial Fraunces title with
/// an optional subtitle / leading control, actions right-aligned, and an
/// optional second row (filters, tabs, search) underneath. Replaces the
/// mobile AppBar on desktop-class widths.
///
/// Implements [PreferredSizeWidget] so it can be a `Scaffold.appBar`.
class PageHeader extends StatelessWidget implements PreferredSizeWidget {
  final String? title;

  /// Custom title content (e.g. a switcher); overrides [title].
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final double bottomHeight;
  final EdgeInsetsGeometry padding;

  /// Hairline under the header (use when content scrolls beneath it).
  final bool divider;

  const PageHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.bottomHeight = 44,
    this.padding = const EdgeInsets.fromLTRB(
      Space.xxxl - 4,
      Space.lg + 2,
      Space.xl,
      Space.md,
    ),
    this.divider = false,
  }) : assert(title != null || titleWidget != null);

  @override
  Size get preferredSize => Size.fromHeight(
    DesktopMetrics.pageHeaderHeight +
        6 +
        (subtitle != null ? 18 : 0) +
        (bottom != null ? bottomHeight : 0),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = context.appColors;
    final titleStyle = t.textTheme.headlineSmall?.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      height: 1.15,
      color: c.textPrimary,
    );
    return Material(
      color: c.surface,
      child: Container(
        decoration: divider
            ? BoxDecoration(
                border: Border(bottom: BorderSide(color: c.hairline)),
              )
            : null,
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // As an app bar the height is fixed before the text size is known,
            // so the title grows only as far as there is room.
            Flexible(
              child: LayoutBuilder(
                builder: (context, room) => MediaQuery.withClampedTextScaling(
                  maxScaleFactor: math.max(1, room.maxHeight / (subtitle != null ? 50 : 28)),
                  child: SizedBox(
                    height: math.min(room.maxHeight, scaledHeight(context, 36 + (subtitle != null ? 18 : 0))),
                    child: Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: Space.sm),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DefaultTextStyle.merge(
                                style: titleStyle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                child: titleWidget ?? Text(title!),
                              ),
                              if (subtitle != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.textTheme.bodySmall?.copyWith(
                                      color: c.textTertiary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Shrinks when wider than the header, in large text.
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: math.max(0, room.maxWidth - (textGrowth(context) > 1 ? 220 : 96))),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < actions.length; i++)
                                  Padding(
                                    padding: EdgeInsets.only(left: i == 0 ? Space.md : Space.xs + 2),
                                    child: actions[i],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (bottom != null) ...[
              const SizedBox(height: Space.sm),
              SizedBox(height: bottomHeight - Space.sm, child: bottom!),
            ],
          ],
        ),
      ),
    );
  }
}

/// Back button sized for [PageHeader] / pointer UI.
class HeaderBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const HeaderBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ToolbarIconButton(
      icon: Icons.arrow_back_rounded,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}

/// A toolbar action with its name beside the icon, for tools an icon alone
/// does not explain.
class ToolbarTextButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  const ToolbarTextButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        foregroundColor: selected ? c.accentText : c.textSecondary,
        backgroundColor: selected ? c.selectedFill : null,
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// A search field sized for toolbars (34 px) with a leading magnifier, an
/// optional keycap hint and a clear button once text is entered.
class ToolbarSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? shortcutHint;
  final bool autofocus;
  final double width;

  const ToolbarSearchField({
    super.key,
    this.controller,
    this.focusNode,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.shortcutHint,
    this.autofocus = false,
    this.width = 240,
  });

  @override
  State<ToolbarSearchField> createState() => _ToolbarSearchFieldState();
}

class _ToolbarSearchFieldState extends State<ToolbarSearchField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  void _onText() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onText);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final hasText = _controller.text.isNotEmpty;
    return SizedBox(
      width: widget.width,
      height: DesktopMetrics.controlHeight,
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: TextStyle(fontSize: 13.5, color: c.textPrimary),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.textPrimary.withValues(alpha: 0.045),
          hintText: widget.hintText,
          hintStyle: TextStyle(fontSize: 13.5, color: c.textTertiary),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: 0,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 17,
            color: c.textTertiary,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
          suffixIcon: hasText
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: c.textTertiary,
                  ),
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                  splashRadius: 14,
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged?.call('');
                  },
                )
              : (widget.shortcutHint != null
                    ? Padding(
                        padding: const EdgeInsets.only(right: Space.sm),
                        child: Keycap(widget.shortcutHint!, dense: true),
                      )
                    : null),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 28,
            minHeight: 28,
          ),
          border: OutlineInputBorder(
            borderRadius: Radii.mdAll,
            borderSide: BorderSide(color: c.hairline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: Radii.mdAll,
            borderSide: BorderSide(color: c.hairline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: Radii.mdAll,
            borderSide: BorderSide(color: c.focusBorder, width: 1.5),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Touch lists — the phone / tablet counterpart of [NavRow]: the same tones
// and hairlines, sized for fingers.
// ═══════════════════════════════════════════════════════════════════

/// A soft card of [TouchRow]s (the "inset grouped" list of the
/// More page and settings). Rows are separated by hairlines inset past the
/// leading icon.
class TouchGroup extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  const TouchGroup({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: Space.lg),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: margin,
      child: Material(
        color: c.card,
        borderRadius: Radii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: Space.lg,
                  endIndent: Space.lg,
                  color: c.hairline,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One row of a [TouchGroup]: leading icon, title, optional subtitle and a
/// trailing widget (count, switch, value) followed by a chevron when it
/// navigates. At least 52 px tall.
class TouchRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// The current choice, in words, at the end of the row.
  final String? value;
  final VoidCallback? onTap;

  /// Show a disclosure chevron (navigates somewhere). Off for actions that
  /// open a sheet or dialog in place (with a [value] those get the sign for
  /// a choice) and for rows with a control.
  final bool chevron;
  final bool destructive;
  final Color? iconColor;

  const TouchRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.value,
    this.onTap,
    this.chevron = true,
    this.destructive = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = destructive ? c.destructive : c.textPrimary;
    // Large text: the value goes under the title, where both have room.
    final valueBelow = value != null && textGrowth(context) > 1.3;
    return InkWell(
      onTap: onTap,
      highlightColor: c.pressedFill,
      splashColor: c.pressedFill,
      hoverColor: c.hoverFill,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm + 2, Space.md, Space.sm + 2),
          child: Row(
            children: [
              if (icon != null) ...[
                // The same column as the icon of a [TouchSwitchRow].
                SizedBox(
                  width: 24,
                  child: Icon(
                    icon,
                    size: 22,
                    color: destructive ? c.destructive : (iconColor ?? c.textSecondary),
                  ),
                ),
                const SizedBox(width: Space.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.3,
                          color: c.textTertiary,
                        ),
                      ),
                    ],
                    if (valueBelow) ...[
                      const SizedBox(height: 2),
                      Text(value!, style: TextStyle(fontSize: 15, height: 1.25, color: c.textSecondary)),
                    ],
                  ],
                ),
              ),
              if (value != null && !valueBelow) ...[
                const SizedBox(width: Space.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Text(
                    value!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 15, height: 1.25, color: c.textSecondary),
                  ),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: Space.sm),
                trailing!,
              ],
              if (chevron && onTap != null) ...[
                const SizedBox(width: Space.xs),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: c.textTertiary.withValues(alpha: 0.7),
                ),
              ] else if (value != null && onTap != null) ...[
                // Picks one of a few, in place.
                const SizedBox(width: Space.xs),
                Icon(
                  Icons.unfold_more_rounded,
                  size: 18,
                  color: c.textTertiary.withValues(alpha: 0.7),
                ),
              ] else
                const SizedBox(width: Space.xs),
            ],
          ),
        ),
      ),
    );
  }
}

/// A switch inside a [TouchGroup]. A plain [SwitchListTile] underneath, so
/// the whole row toggles and screen readers hear a switch.
class TouchSwitchRow extends SwitchListTile {
  TouchSwitchRow({
    super.key,
    IconData? icon,
    required String label,
    String? detail,
    double indent = 0,
    required super.value,
    required super.onChanged,
  }) : super(
          secondary: icon == null ? null : Icon(icon, size: 22),
          contentPadding: EdgeInsetsDirectional.fromSTEB(Space.lg + indent, 2, Space.md, 2),
          title: Text(label, style: const TextStyle(fontSize: 16, height: 1.25, letterSpacing: 0.25, fontWeight: FontWeight.w500)),
          subtitle: detail == null ? null : Text(detail, style: const TextStyle(fontSize: 14, height: 1.3)),
        );
}

/// One row of a long list drawn as a single [TouchGroup] card, for lists
/// that build their rows lazily: the first and last rows carry the corners.
class TouchGroupItem extends StatelessWidget {
  final int index;
  final int count;
  final Widget child;
  const TouchGroupItem({super.key, required this.index, required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    const r = Radius.circular(18);
    return Material(
      color: c.card,
      borderRadius: BorderRadius.vertical(
        top: index == 0 ? r : Radius.zero,
        bottom: index == count - 1 ? r : Radius.zero,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (index > 0)
            Divider(height: 1, thickness: 1, indent: Space.lg, endIndent: Space.lg, color: c.hairline),
          child,
        ],
      ),
    );
  }
}

/// The app bar of a page with a plain title. Works as a pushed page and as
/// the first page of a pane, where there is no back button.
AppBar touchAppBar(
  BuildContext context,
  String title, {
  List<Widget> actions = const [],
  Widget? leading,
  PreferredSizeWidget? bottom,
}) {
  final hasLeading = leading != null || Navigator.of(context).canPop();
  return AppBar(
    backgroundColor: context.appColors.surface,
    centerTitle: false,
    titleSpacing: hasLeading ? 0 : Space.xl,
    leading: leading,
    title: TouchPageTitle(title),
    actions: [...actions, if (actions.isNotEmpty) const SizedBox(width: Space.md)],
    bottom: bottom,
  );
}

/// Title for touch app bars: the Fraunces page title at 26 px, one line.
/// Where it does not fit beside the buttons (long words in other languages)
/// it is set smaller, down to three quarters, before it is cut.
/// Pair with `centerTitle: false` and the page tone as the bar colour.
class TouchPageTitle extends StatelessWidget {
  final String text;
  const TouchPageTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final title = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: context.appColors.textPrimary,
          ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth.isFinite
            ? FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth / 0.75),
                  child: title,
                ),
              )
            : title,
      ),
    );
  }
}

/// Section heading for touch layouts: a large [GroupLabel] on the page
/// gutter, sitting above a [TouchGroup].
class TouchGroupLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const TouchGroupLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => GroupLabel(
    text,
    large: true,
    trailing: trailing,
    padding: const EdgeInsets.fromLTRB(
      Space.xl,
      Space.xxl,
      Space.xl,
      Space.sm + 2,
    ),
  );
}

/// The primary floating action on touch layouts: an accent pill with an icon
/// and label that folds to the icon alone ([extended] false) — pages fold it
/// while the user scrolls into content.
class AccentFab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool extended;
  final VoidCallback? onPressed;

  const AccentFab({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.extended = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Tooltip(
      message: label,
      child: Material(
        color: c.accent,
        elevation: 3,
        shadowColor: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.4),
        borderRadius: Radii.xlAll,
        child: InkWell(
          borderRadius: Radii.xlAll,
          onTap: onPressed,
          child: AnimatedSize(
            duration: Motion.slow,
            curve: Motion.standard,
            child: ConstrainedBox(
              // Large text wraps inside the pill instead of leaving the screen.
              constraints: BoxConstraints(
                minHeight: 56,
                maxWidth: math.max(56, MediaQuery.sizeOf(context).width - 2 * Space.xl),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: extended ? Space.xl : Space.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 24, color: c.onAccent),
                    if (extended) ...[
                      const SizedBox(width: Space.sm),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.onAccent),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Search field for touch layouts (50 px): a card with a visible outline, and
/// a clear button once there is text.
class TouchSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction? textInputAction;

  const TouchSearchField({
    super.key,
    this.controller,
    this.focusNode,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction,
  });

  @override
  State<TouchSearchField> createState() => _TouchSearchFieldState();
}

class _TouchSearchFieldState extends State<TouchSearchField> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  void _onText() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onText);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    const radius = BorderRadius.all(Radius.circular(14));
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: c.outline),
    );
    return SizedBox(
      height: scaledHeight(context, 50),
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: widget.textInputAction ?? TextInputAction.search,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: TextStyle(fontSize: 15, color: c.textPrimary),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.card,
          hintText: widget.hintText,
          hintStyle: TextStyle(fontSize: 15, color: c.textTertiary),
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.md),
          prefixIcon: Icon(Icons.search_rounded, size: 21, color: c.textTertiary),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.close_rounded, size: 19, color: c.textTertiary),
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged?.call('');
                  },
                ),
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: c.focusBorder, width: 2),
          ),
        ),
      ),
    );
  }
}

/// One option of a [TouchSegmented] control.
class TouchSegment<T> {
  final T value;
  final String label;
  final IconData? icon;
  const TouchSegment({required this.value, required this.label, this.icon});
}

/// Two-to-four-way switch for touch layouts: a quiet track with a paper
/// thumb under the chosen option (lifted a tone in dark mode). [expand]
/// shares the full width equally.
class TouchSegmented<T> extends StatelessWidget {
  final List<TouchSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  const TouchSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget segment(TouchSegment<T> s) {
      final on = s.value == selected;
      final child = TapArea(
        child: Clickable(
          selected: on,
          focusRadius: BorderRadius.circular(8),
          onTap: () {
            if (!on) {
              HapticFeedback.selectionClick();
              onChanged(s.value);
            }
          },
          builder: (context, _) => AnimatedContainer(
              duration: Motion.fast,
              height: scaledHeight(context, 36),
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              decoration: BoxDecoration(
                color: on ? (dark ? c.surfaceHigh : c.surface) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: on ? Border.all(color: c.hairline) : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (s.icon != null) ...[
                    Icon(s.icon, size: 16, color: on ? c.accentText : c.textTertiary),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    // Shrinks before it is cut off: every choice stays readable.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: on ? FontWeight.w600 : FontWeight.w500,
                          color: on ? c.textPrimary : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ),
      );
      return expand ? Expanded(child: child) : Flexible(child: child);
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.textPrimary.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [for (final s in segments) segment(s)],
      ),
    );
  }
}

/// The page tabs of touch layouts: words on a line, the open one underlined
/// in the accent. Shares the full width equally.
class TouchTabs<T> extends StatelessWidget {
  final List<TouchSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  const TouchTabs({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                selected: s.value == selected,
                button: true,
                child: InkWell(
                  onTap: () {
                    if (s.value == selected) return;
                    HapticFeedback.selectionClick();
                    onChanged(s.value);
                  },
                  child: AnimatedContainer(
                    duration: Motion.fast,
                    height: scaledHeight(context, 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: s.value == selected
                              ? c.accent
                              : Colors.transparent,
                        ),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: s.value == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: s.value == selected
                              ? c.textPrimary
                              : c.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The main action of a touch page, at the end of its title row ("Add",
/// "Publish", "New"). It never covers the page, unlike a floating button.
class HeaderPill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback? onPressed;

  /// What a screen reader and the tooltip say, when [label] is short.
  final String? tooltip;

  const HeaderPill({
    super.key,
    this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final style = FilledButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.standard,
    );
    return Tooltip(
      message: tooltip ?? label,
      child: icon == null
          ? FilledButton(onPressed: onPressed, style: style, child: text)
          : FilledButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon, size: 20),
              label: text,
            ),
    );
  }
}

/// Selectable pill for touch filter rows (sort orders, quick filters): a soft
/// pill that turns to ink when chosen.
class TouchChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Shown before the label, in its colour.
  final IconData? icon;

  /// A small picture before the label.
  final String? emoji;

  /// How many things the choice holds, quieter than the label.
  final int? count;

  const TouchChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.emoji,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final ink = selected ? c.surface : c.textPrimary;
    final text = Text(
      label,
      style: TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w500, color: ink),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.textPrimary : c.fill,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: icon == null && emoji == null && count == null
                ? text
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 18, color: ink),
                        const SizedBox(width: Space.xs + 2),
                      ],
                      if (emoji != null) ...[
                        ExcludeSemantics(child: Text(emoji!, style: const TextStyle(fontSize: 14, height: 1.3))),
                        const SizedBox(width: Space.xs + 2),
                      ],
                      Flexible(child: text),
                      if (count != null) ...[
                        const SizedBox(width: Space.xs + 2),
                        Text(
                          '$count',
                          style: TextStyle(fontSize: 13, height: 1.3, color: selected ? ink : c.textTertiary),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Square icon button that sits beside a [TouchSearchField] (tags, sort,
/// filters): 50 px on the quiet fill, accent when [active].
class TouchFieldButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;
  final int badge;

  const TouchFieldButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.active = false,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    Widget iconWidget = Icon(icon, size: 21, color: active ? c.accentText : c.textSecondary);
    if (badge > 0) {
      iconWidget = Badge(
        label: Text('$badge'),
        backgroundColor: c.accent,
        textColor: c.onAccent,
        child: iconWidget,
      );
    }
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? c.selectedFill : c.fill,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          onTap: onPressed,
          child: SizedBox(width: 50, height: 50, child: Center(child: iconWidget)),
        ),
      ),
    );
  }
}

/// Wraps a clickable surface that isn't an InkWell (bare GestureDetector,
/// custom painter…) with the pointer cursor, a hover flag and keyboard focus +
/// activation, so every clickable thing behaves like a control.
class Clickable extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  /// Shown on hover and read out, for a surface with no words of its own.
  final String? tooltip;

  /// Whether this one is chosen, for one of several.
  final bool? selected;

  /// Corners of the ring drawn around the surface under keyboard focus.
  final BorderRadius focusRadius;

  const Clickable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.tooltip,
    this.selected,
    this.focusRadius = Radii.mdAll,
  });

  @override
  State<Clickable> createState() => _ClickableState();
}

class _ClickableState extends State<Clickable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final tooltip = widget.tooltip;
    Widget child = widget.builder(context, _hovered || _focused);
    if (tooltip != null) child = Tooltip(message: tooltip, child: child);
    return Semantics(
      // A control of its own: a small one inside a larger one keeps its name.
      container: true,
      button: enabled || widget.selected != null,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: _focused
                ? BoxDecoration(
                    borderRadius: widget.focusRadius,
                    border: Border.all(color: context.appColors.accentText, width: 2),
                  )
                : const BoxDecoration(),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A form field with its name above it, where it stays readable while typing.
class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  const LabeledField({super.key, required this.label, required this.child});

  /// How the name of a form field looks, for the ones that are not a field.
  static TextStyle labelStyle(BuildContext context) => TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: context.appColors.textSecondary,
      );

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs + 2),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: labelStyle(context),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A quiet pill with an icon, for adding a line under a list.
class QuietPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  const QuietPill({super.key, required this.icon, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        shape: const StadiumBorder(),
        elevation: 0,
        backgroundColor: c.fill,
        foregroundColor: c.textPrimary,
        textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// The one main action of a page, pinned to its foot over a hairline.
class BottomActionBar extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  /// Shows a small spinner before [label] while the action runs.
  final bool busy;

  const BottomActionBar({super.key, required this.label, required this.onPressed, this.busy = false});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.md),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: FilledButton(
                onPressed: busy ? null : onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  maximumSize: Size.infinite,
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                child: busy
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: c.textTertiary),
                          ),
                          const SizedBox(width: Space.md),
                          Flexible(child: text),
                        ],
                      )
                    : text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
