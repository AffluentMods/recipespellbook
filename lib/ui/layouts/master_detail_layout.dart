import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/responsive_utils.dart';

/// Responsive two-pane layout for desktop screens.
///
/// When the shell's CONTENT area is wide enough ([Responsive.useTwoPane]) it
/// shows master + detail side by side with a draggable splitter between them
/// (double-click resets; the width persists under [persistKey]). Otherwise it
/// shows the master only and the detail is pushed as its own route.
///
/// Usage:
/// ```dart
/// MasterDetailLayout(
///   persistKey: 'recipes',
///   master: RecipeList(...),
///   detail: selectedId != null ? RecipeDetailView(id: selectedId) : null,
/// )
/// ```
class MasterDetailLayout extends StatefulWidget {
  /// The list/grid pane (left side on desktop).
  final Widget master;

  /// The detail pane (right side on desktop). Null shows placeholder.
  final Widget? detail;

  /// Placeholder shown when no detail is selected.
  final Widget? detailPlaceholder;

  /// Default width of the master pane.
  final double masterWidth;
  final double minMasterWidth;
  final double maxMasterWidth;

  /// Optional wider defaults used on large windows (`>= 1800px`), e.g. for
  /// photo tiles in the desktop recipe list without changing narrower layouts.
  final double? wideMasterWidth;
  final double? wideMaxMasterWidth;

  /// The detail pane never gets narrower than this; the master yields first.
  final double minDetailWidth;

  /// SharedPreferences key suffix for remembering the user's split.
  final String? persistKey;

  const MasterDetailLayout({
    super.key,
    required this.master,
    this.detail,
    this.detailPlaceholder,
    this.masterWidth = 340,
    this.minMasterWidth = 260,
    this.maxMasterWidth = 560,
    this.wideMasterWidth,
    this.wideMaxMasterWidth,
    this.minDetailWidth = 440,
    this.persistKey,
  });

  @override
  State<MasterDetailLayout> createState() => _MasterDetailLayoutState();
}

class _MasterDetailLayoutState extends State<MasterDetailLayout> {
  double? _width;
  bool _userAdjusted = false;

  String? get _prefsKey =>
      widget.persistKey == null ? null : 'master_detail_width_${widget.persistKey}';

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final key = _prefsKey;
    if (key == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(key);
      if (saved != null && mounted && !_userAdjusted) {
        setState(() => _width = saved);
      }
    } catch (_) {}
  }

  void _persist() {
    final key = _prefsKey;
    if (key == null) return;
    final w = _width;
    if (w == null) {
      SharedPreferences.getInstance()
          .then((p) => p.remove(key))
          .catchError((_) => false);
      return;
    }
    SharedPreferences.getInstance()
        .then((p) => p.setDouble(key, w))
        .catchError((_) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Two-pane only when the CONTENT area (after the sidebar) is wide enough
    // for a readable detail column — not merely the window.
    if (!Responsive.useTwoPane(context)) {
      return widget.master;
    }

    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWideWindow = windowWidth >= 1800;
    final defaultWidth = (isWideWindow && widget.wideMasterWidth != null)
        ? widget.wideMasterWidth!
        : widget.masterWidth;
    final effectiveMaxMaster = (isWideWindow && widget.wideMaxMasterWidth != null)
        ? widget.wideMaxMasterWidth!
        : widget.maxMasterWidth;

    return LayoutBuilder(builder: (context, constraints) {
      final total = constraints.maxWidth;
      final maxAllowed = (total - widget.minDetailWidth)
          .clamp(widget.minMasterWidth, effectiveMaxMaster);
      final width = (_width ?? defaultWidth).clamp(widget.minMasterWidth, maxAllowed);

      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: width, child: widget.master),
          PaneSplitter(
            onDrag: (dx) => setState(() {
              _userAdjusted = true;
              _width = (width + dx).clamp(widget.minMasterWidth, maxAllowed);
            }),
            onDragEnd: _persist,
            onReset: () {
              setState(() {
                _userAdjusted = true;
                _width = null;
              });
              _persist();
            },
          ),
          Expanded(
            child: widget.detail ?? widget.detailPlaceholder ?? const _DefaultPlaceholder(),
          ),
        ],
      );
    });
  }
}

/// A vertical pane divider you can drag or resize with the keyboard:
/// 1 px hairline inside a 9 px hit zone, resize cursor, accent highlight while
/// hovered/dragged/focused, ArrowLeft/ArrowRight (`-16px` / `+16px`) resizing,
/// and double-click to reset.
class PaneSplitter extends StatefulWidget {
  final ValueChanged<double> onDrag;
  final VoidCallback? onDragEnd;
  final VoidCallback? onReset;
  final double keyboardStep;
  final String? semanticLabel;

  const PaneSplitter({
    super.key,
    required this.onDrag,
    this.onDragEnd,
    this.onReset,
    this.keyboardStep = 16.0,
    this.semanticLabel,
  });

  @override
  State<PaneSplitter> createState() => _PaneSplitterState();
}

class _PaneSplitterState extends State<PaneSplitter> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'PaneSplitter');
  bool _hovered = false;
  bool _dragging = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final kb = HardwareKeyboard.instance;
    if (kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      widget.onDrag(-widget.keyboardStep);
      widget.onDragEnd?.call();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      widget.onDrag(widget.keyboardStep);
      widget.onDragEnd?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context);
    final label =
        widget.semanticLabel ?? l10n?.splitterResizeLabel ?? 'Resize pane';
    final active = _hovered || _dragging || _focused;
    final lineColor = _focused
        ? c.accent
        : (active ? c.accent.withValues(alpha: 0.65) : c.hairline);

    return Semantics(
      label: label,
      focusable: true,
      focused: _focused,
      child: Focus(
        focusNode: _focusNode,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _handleKey,
        child: MouseRegion(
          cursor: SystemMouseCursors.resizeColumn,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _focusNode.requestFocus(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (_) => setState(() => _dragging = true),
              onHorizontalDragUpdate: (d) => widget.onDrag(d.delta.dx),
              onHorizontalDragEnd: (_) {
                setState(() => _dragging = false);
                widget.onDragEnd?.call();
              },
              onHorizontalDragCancel: () => setState(() => _dragging = false),
              onDoubleTap: widget.onReset,
              child: SizedBox(
                width: 9,
                child: Center(
                  child: AnimatedContainer(
                    duration: Motion.fast,
                    width: _focused ? 3 : (active ? 2 : 1),
                    color: lineColor,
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

/// Warm editorial placeholder shown in the detail pane before a recipe is
/// picked — reads like an open cookbook waiting on a page.
class _DefaultPlaceholder extends StatelessWidget {
  const _DefaultPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: c.surface,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              shape: BoxShape.circle,
              border: Border.all(color: c.hairline),
            ),
            child: Icon(Icons.auto_stories_outlined, size: 40, color: c.accentText),
          ),
          const SizedBox(height: Space.xl),
          Text(
            l10n.detailChooseRecipe,
            style: theme.textTheme.titleLarge?.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Space.xs + 2),
          Text(
            l10n.detailChooseRecipeHint,
            style: theme.textTheme.bodyMedium?.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}
