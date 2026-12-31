part of 'shopping_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// DESKTOP SHOPPING - Kitchen Table layout
// Multi-column aisles, list tabs, print/share header, and recipe aside
// ═══════════════════════════════════════════════════════════════════

/// Optional test hook to intercept the print action without opening a native
/// OS print dialog in widget tests.
@visibleForTesting
Future<void> Function(String listName, List<ShoppingListItem> items)?
    debugShoppingPrintHook;

/// Duration for Undo snackbars on desktop shopping deletes.
const Duration _kShoppingUndoDuration = Duration(seconds: 6);

/// Builds a clean, printable multi-page PDF for a shopping list grouped by
/// aisle, with empty checkboxes for unchecked items and a separate "In the
/// basket" section for checked items.
@visibleForTesting
Future<pw.Document> buildShoppingListPdf({
  required String listName,
  required List<ShoppingListItem> items,
  required List<ShoppingCategory> categories,
  required Map<String, String> userMappings,
  required AppLocalizations l10n,
}) async {
  final aisles = ShoppingAisles(categories);
  final unchecked = items.where((i) => !i.isChecked).toList();
  final checked = items.where((i) => i.isChecked).toList();

  final grouped = <String, List<ShoppingListItem>>{};
  for (final item in unchecked) {
    var key = item.shoppingCategoryId ?? '';
    if (key.isEmpty) key = shoppingAisleFor(item.name, userMappings: userMappings);
    key = aisles.idOf(key);
    grouped.putIfAbsent(key, () => []).add(item);
  }
  final aisleKeys = grouped.keys.toList()..sort(aisles.compare);

  final allText = StringBuffer()
    ..writeln(listName)
    ..writeln(l10n.appTitle)
    ..writeln(l10n.shoppingInTheBasket)
    ..writeln(l10n.shoppingEmpty);
  for (final key in aisleKeys) {
    allText.writeln(aisles.nameOf(key, l10n));
    for (final item in grouped[key]!) {
      allText.writeln(item.name);
      final note = ShoppingSourceTracker.userNote(item.note);
      if (note != null) allText.writeln(note);
    }
  }
  for (final item in checked) {
    allText.writeln(item.name);
  }

  final theme = await PdfFonts.themeFor(
    allText.toString(),
    languageCode: l10n.localeName,
  );
  final pdf = pw.Document(theme: theme);

  pw.Widget checkbox(bool isChecked) {
    return pw.Container(
      width: 10,
      height: 10,
      margin: const pw.EdgeInsets.only(right: 8, top: 2),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey700, width: 0.9),
        borderRadius: pw.BorderRadius.circular(2),
        color: isChecked ? PdfColors.grey300 : null,
      ),
      child: isChecked
          ? pw.Center(
              child: pw.Text(
                'x',
                style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold),
              ),
            )
          : null,
    );
  }

  pw.Widget itemBlock(ShoppingListItem item, {bool done = false}) {
    final note = ShoppingSourceTracker.userNote(item.note);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          checkbox(done),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  stripPdfEmoji(item.name),
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    color: done ? PdfColors.grey600 : PdfColors.black,
                    decoration: done ? pw.TextDecoration.lineThrough : null,
                  ),
                ),
                if (note != null && note.isNotEmpty)
                  pw.Text(
                    stripPdfEmoji(note),
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.all(40),
      maxPages: 100,
      header: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Expanded(
                child: pw.Text(
                  stripPdfEmoji(listName),
                  maxLines: 2,
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                stripPdfEmoji(l10n.shoppingItemCount(unchecked.length)),
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Divider(thickness: 0.8, color: PdfColors.grey400),
          pw.SizedBox(height: 8),
        ],
      ),
      footer: (ctx) => pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(top: 8),
        child: pw.Text(
          '${stripPdfEmoji(l10n.appTitle)} - ${stripPdfEmoji(l10n.bookScanPageOf(ctx.pageNumber, ctx.pagesCount))}',
          style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600),
        ),
      ),
      build: (ctx) => [
        if (items.isEmpty)
          pw.Text(
            stripPdfEmoji(l10n.shoppingEmpty),
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
          ),
        for (final key in aisleKeys) ...[
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 10, bottom: 4),
            child: pw.Row(
              children: [
                pw.Text(
                  stripPdfEmoji(aisles.nameOf(key, l10n)),
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(width: 6),
                pw.Text(
                  '(${grouped[key]!.length})',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                ),
              ],
            ),
          ),
          for (final item in grouped[key]!) itemBlock(item),
        ],
        if (checked.isNotEmpty) ...[
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
            child: pw.Row(
              children: [
                pw.Text(
                  stripPdfEmoji(l10n.shoppingInTheBasket),
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(width: 6),
                pw.Text(
                  '(${checked.length})',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                ),
              ],
            ),
          ),
          for (final item in checked) itemBlock(item, done: true),
        ],
      ],
    ),
  );

  return pdf;
}

/// Unique recipe IDs contributing to [item], combining source-tracked notes
/// and the legacy [ShoppingListItem.recipeId] column.
List<String> _itemRecipeIds(ShoppingListItem item) {
  final ids = <String>[];
  final seen = <String>{};
  for (final id in ShoppingSourceTracker.getRecipeIds(item.note)) {
    if (id.isNotEmpty && seen.add(id)) ids.add(id);
  }
  final direct = item.recipeId;
  if (direct != null && direct.isNotEmpty && seen.add(direct)) {
    ids.add(direct);
  }
  return ids;
}

/// Short recipe title for an item's right-aligned source label, or "N recipes"
/// when combined from multiple recipes. Empty when the item has no recipe.
String _itemSourceLabel(
  ShoppingListItem item,
  Map<String, String> recipeTitles,
  AppLocalizations l10n,
) {
  final ids = _itemRecipeIds(item);
  if (ids.isEmpty) return '';
  if (ids.length > 1) return l10n.countRecipes(ids.length);
  final id = ids.first;
  final known = recipeTitles[id];
  if (known != null && known.isNotEmpty) return known;
  final breakdown = ShoppingSourceTracker.getSourceBreakdown(item.note);
  for (final s in breakdown) {
    if (s.recipeId == id && s.recipeName.isNotEmpty) {
      return normalizeTitle(s.recipeName, extractQualifier: true).title;
    }
  }
  return '';
}

/// Responsive aisle column count matching the Kitchen Table breakpoints,
/// clamped so columns never squeeze narrower than ~210 px.
int _aisleColumnCount(double windowWidth, double aislesWidth) {
  final target = windowWidth >= 1800
      ? 4
      : (windowWidth >= 1280 ? 3 : (windowWidth >= 1024 ? 2 : 1));
  final maxFit = math.max(1, ((aislesWidth + 24) / 230).floor());
  return math.min(target, maxFit);
}

/// Responsive right-aside width matching the Kitchen Table breakpoints.
double _asideWidthFor(double windowWidth) {
  if (windowWidth >= 1800) return 420;
  if (windowWidth >= 1180) return 300;
  return 248;
}

/// Desktop Kitchen Table layout for the shopping list:
/// - Top header ("Shopping", Print, Share, More)
/// - Horizontal list tabs with unchecked counts, right-click menus, "+ New list"
/// - Always-ready "Add an item" row
/// - Responsive multi-column masonry aisles + "In the basket" checked section
/// - Right aside ("What it is for") with bidirectional hover/focus highlighting
///
/// Owns no list-management logic itself - [ShoppingScreen] passes its actions
/// in so phone, tablet and desktop share one implementation.
class _DesktopShoppingView extends ConsumerStatefulWidget {
  final String listId;
  final String listName;
  final ShoppingGroupMode groupMode;
  final ValueChanged<ShoppingGroupMode> onGroupModeChanged;
  final Map<String, String> userMappings;
  final Set<String> recentlyCheckedIds;
  final Map<String, int> sharedListCounts;
  final List<_ShopMember> members;
  final void Function(String id, String name) onSelectList;
  final VoidCallback onNewList;
  final void Function(ShoppingList list) onRenameList;
  final void Function(ShoppingList list) onDeleteList;
  final void Function(String id, String name) onShareList;
  final void Function(ShoppingList list) onSetDefaultList;
  final VoidCallback onMoreOptions;
  final ValueChanged<String> onItemChecked;
  final ValueChanged<String> onItemUnchecked;
  final Function(String, String, String) onCategoryChanged;
  final Widget? banner;

  const _DesktopShoppingView({
    required this.listId,
    required this.listName,
    required this.groupMode,
    required this.onGroupModeChanged,
    required this.userMappings,
    required this.recentlyCheckedIds,
    required this.sharedListCounts,
    required this.members,
    required this.onSelectList,
    required this.onNewList,
    required this.onRenameList,
    required this.onDeleteList,
    required this.onShareList,
    required this.onSetDefaultList,
    required this.onMoreOptions,
    required this.onItemChecked,
    required this.onItemUnchecked,
    required this.onCategoryChanged,
    this.banner,
  });

  @override
  ConsumerState<_DesktopShoppingView> createState() =>
      _DesktopShoppingViewState();
}

class _DesktopShoppingViewState extends ConsumerState<_DesktopShoppingView> {
  final FocusNode _listFocus = FocusNode(debugLabel: 'shoppingItems');
  String? _focusedItemId;
  List<ShoppingListItem> _visibleOrder = const [];

  // Bidirectional highlighting between aisle items and the right recipe aside.
  String? _hoveredAsideRecipeId;
  String? _focusedAsideRecipeId;
  Set<String> _hoveredItemRecipeIds = const {};

  // Undo tracking for Ctrl/Cmd+Z within the 6-second Undo window.
  ShoppingListItem? _lastDeletedItem;
  Timer? _undoExpiryTimer;

  bool _printing = false;

  @override
  void didUpdateWidget(covariant _DesktopShoppingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listId != widget.listId) {
      _focusedItemId = null;
      _hoveredAsideRecipeId = null;
      _focusedAsideRecipeId = null;
      _hoveredItemRecipeIds = const {};
    }
  }

  @override
  void dispose() {
    _undoExpiryTimer?.cancel();
    _listFocus.dispose();
    super.dispose();
  }

  bool get _canEdit => CollabService.instance.canEdit(widget.listId);
  bool get _canDelete => CollabService.instance.canDelete(widget.listId);
  bool get _canCheck => CollabService.instance.canCheck(widget.listId);

  String? get _highlightedRecipeId =>
      _hoveredAsideRecipeId ?? _focusedAsideRecipeId;

  Set<String> _highlightedRecipesForAside(List<ShoppingListItem> items) {
    if (_hoveredItemRecipeIds.isNotEmpty) return _hoveredItemRecipeIds;
    if (_focusedItemId != null) {
      for (final item in items) {
        if (item.id == _focusedItemId) {
          return _itemRecipeIds(item).toSet();
        }
      }
    }
    return const {};
  }

  void _toggle(ShoppingListItem item) {
    if (!_canCheck) return;
    final pending = widget.recentlyCheckedIds.contains(item.id);
    if (item.isChecked || pending) {
      widget.onItemUnchecked(item.id);
    } else {
      widget.onItemChecked(item.id);
    }
  }

  Future<void> _restoreDeletedItem(ShoppingListItem item) async {
    _undoExpiryTimer?.cancel();
    if (_lastDeletedItem?.id == item.id) {
      _lastDeletedItem = null;
    }
    if (!CollabService.instance.canEdit(item.listId)) return;
    await ref.read(shoppingDaoProvider).insertItem(
          ShoppingListItemsCompanion.insert(
            id: item.id,
            listId: item.listId,
            name: item.name,
            isChecked: drift.Value(item.isChecked),
            sortOrder: drift.Value(item.sortOrder),
            note: drift.Value(item.note),
            shoppingCategoryId: drift.Value(item.shoppingCategoryId),
            recipeId: drift.Value(item.recipeId),
          ),
        );
  }

  Future<void> _delete(ShoppingListItem item) async {
    if (!_canDelete) return;
    final dao = ref.read(shoppingDaoProvider);
    await dao.deleteItem(item.id);
    if (!mounted) return;
    _undoExpiryTimer?.cancel();
    _lastDeletedItem = item;
    _undoExpiryTimer = Timer(_kShoppingUndoDuration, () {
      if (_lastDeletedItem?.id == item.id) {
        _lastDeletedItem = null;
      }
    });
    final l10n = AppLocalizations.of(context)!;
    AppSnackbar.successWithAction(
      context,
      l10n.shoppingItemRemoved,
      actionLabel: l10n.actionUndo,
      duration: _kShoppingUndoDuration,
      onAction: () => _restoreDeletedItem(item),
    );
  }

  void _edit(ShoppingListItem item) {
    if (!_canEdit) return;
    _showShoppingItemEditor(
      context,
      ref,
      item: item,
      userMappings: widget.userMappings,
      onCategoryChanged: widget.onCategoryChanged,
    );
  }

  Future<void> _printList(
    BuildContext context,
    List<ShoppingListItem> items,
    List<ShoppingCategory> categories,
  ) async {
    if (_printing) return;
    setState(() => _printing = true);
    try {
      final hook = debugShoppingPrintHook;
      if (hook != null) {
        await hook(widget.listName, items);
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      final pdf = await buildShoppingListPdf(
        listName: widget.listName,
        items: items,
        categories: categories,
        userMappings: widget.userMappings,
        l10n: l10n,
      );
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: '${widget.listName}.pdf',
      );
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(this.context)!;
        AppSnackbar.error(this.context, friendlyError(l10n, e));
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  List<ContextMenuItem> _itemMenu(ShoppingListItem item) {
    final l10n = AppLocalizations.of(context)!;
    final selection = ref.read(_shoppingSelectionProvider.notifier);
    final favorites = ref.read(shoppingFavoritesProvider);
    final favoriteId = FavoriteShoppingItem.idFor(item.name);
    final favorite = ref
        .read(favoriteItemsProvider)
        .valueOrNull
        ?.where((f) => f.id == favoriteId)
        .firstOrNull;
    return [
      if (_canCheck)
        ContextMenuItem(
          icon: item.isChecked ? Icons.undo_rounded : Icons.check_rounded,
          label: item.isChecked ? l10n.shoppingUncheck : l10n.shoppingMarkBought,
          onTap: () => _toggle(item),
        ),
      if (_canEdit) ...[
        ContextMenuItem(
          icon: Icons.edit_outlined,
          label: l10n.actionEdit,
          onTap: () => _edit(item),
        ),
        ContextMenuItem(
          icon: Icons.check_circle_outline,
          label: l10n.selectAction,
          onTap: () => selection.add(item.id),
        ),
        ContextMenuItem(
          icon: favorite == null
              ? Icons.star_outline_rounded
              : Icons.star_rounded,
          label: favorite == null
              ? l10n.shoppingFavoriteAdd
              : l10n.shoppingFavoriteRemove,
          onTap: () =>
              favorite == null ? favorites.add(item) : favorites.remove(favorite.id),
        ),
        if (_canDelete)
          ContextMenuItem(
            icon: Icons.delete_outline,
            label: l10n.actionDelete,
            isDestructive: true,
            onTap: () => _delete(item),
          ),
      ],
    ];
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    // Ctrl+Z / Cmd+Z restores the most recently deleted item within 6 seconds.
    final kb = HardwareKeyboard.instance;
    final primaryMod = usesCommandKey ? kb.isMetaPressed : kb.isControlPressed;
    final oppositeMod = usesCommandKey ? kb.isControlPressed : kb.isMetaPressed;
    if (primaryMod &&
        !oppositeMod &&
        !kb.isShiftPressed &&
        !kb.isAltPressed &&
        event.logicalKey == LogicalKeyboardKey.keyZ) {
      final deleted = _lastDeletedItem;
      if (deleted != null && CollabService.instance.canEdit(deleted.listId)) {
        AppSnackbar.dismiss(context);
        _restoreDeletedItem(deleted);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    final hasShortcutMod =
        kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed;
    final order = _visibleOrder;
    if (order.isEmpty) return KeyEventResult.ignored;
    final idx = _focusedItemId == null
        ? -1
        : order.indexWhere((i) => i.id == _focusedItemId);
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        if (hasShortcutMod) return KeyEventResult.ignored;
        setState(
          () => _focusedItemId = order[(idx + 1).clamp(0, order.length - 1)].id,
        );
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        if (hasShortcutMod) return KeyEventResult.ignored;
        setState(
          () => _focusedItemId = order[(idx - 1).clamp(0, order.length - 1)].id,
        );
        return KeyEventResult.handled;
      case LogicalKeyboardKey.space:
        if (hasShortcutMod || idx < 0 || !_canCheck) {
          return KeyEventResult.ignored;
        }
        _toggle(order[idx]);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        if (hasShortcutMod || idx < 0 || !_canEdit) {
          return KeyEventResult.ignored;
        }
        _edit(order[idx]);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.delete:
      case LogicalKeyboardKey.backspace:
        if (hasShortcutMod || idx < 0 || !_canDelete) {
          return KeyEventResult.ignored;
        }
        final next = idx + 1 < order.length
            ? order[idx + 1].id
            : (idx > 0 ? order[idx - 1].id : null);
        _delete(order[idx]);
        setState(() => _focusedItemId = next);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        if (hasShortcutMod) return KeyEventResult.ignored;
        final hasSelection = ref.read(_shoppingSelectionProvider).isNotEmpty;
        if (!hasSelection && _focusedItemId == null) {
          return KeyEventResult.ignored;
        }
        ref.read(_shoppingSelectionProvider.notifier).clear();
        setState(() => _focusedItemId = null);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(favoriteItemsProvider); // Row context menus show favorite star.
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.watch(shoppingDaoProvider);
    final planStart = ref.watch(todayProvider);
    final planEnd = addDays(planStart, 14);
    final categories =
        ref.watch(shoppingCategoriesProvider).valueOrNull ??
        const <ShoppingCategory>[];
    final recipes =
        ref.watch(allRecipesProvider).valueOrNull ?? const <Recipe>[];
    final recipeById = {for (final r in recipes) r.id: r};
    final recipeTitles = {
      for (final r in recipes)
        r.id: normalizeTitle(r.title, extractQualifier: true).title,
    };

    final windowWidth = MediaQuery.sizeOf(context).width;
    final isLarge = windowWidth >= 1800;
    final edgePadding = isLarge ? 32.0 : 24.0;
    final asideWidth = _asideWidthFor(windowWidth);

    return Scaffold(
      key: const ValueKey('shopping-desktop-scaffold'),
      backgroundColor: c.desktopPage,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final showAside = constraints.maxWidth >= 640;

          return StreamBuilder<List<ShoppingListItem>>(
            stream: dao.watchItemsInList(widget.listId),
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <ShoppingListItem>[];
              final unchecked = items
                  .where(
                    (i) =>
                        !i.isChecked ||
                        widget.recentlyCheckedIds.contains(i.id),
                  )
                  .toList();
              final checked = items
                  .where(
                    (i) =>
                        i.isChecked &&
                        !widget.recentlyCheckedIds.contains(i.id),
                  )
                  .toList();

              final mainPane = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top header: "Shopping", Print, Share, More.
                  _DesktopShoppingHeader(
                    title: l10n.navShopping,
                    isLarge: isLarge,
                    edgePadding: edgePadding,
                    members: widget.members,
                    printing: _printing,
                    onPrint: () => _printList(context, items, categories),
                    onShare: () =>
                        widget.onShareList(widget.listId, widget.listName),
                    onMore: widget.onMoreOptions,
                  ),

                  // Horizontal list tabs with counts, context menus, + New list.
                  _DesktopListTabs(
                    currentListId: widget.listId,
                    sharedListCounts: widget.sharedListCounts,
                    edgePadding: edgePadding,
                    onSelect: widget.onSelectList,
                    onNewList: widget.onNewList,
                    onRename: widget.onRenameList,
                    onDelete: widget.onDeleteList,
                    onShare: widget.onShareList,
                    onSetDefault: widget.onSetDefaultList,
                  ),

                  // Restricted collaborator banner when read-only / check-only.
                  if (widget.banner != null)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        edgePadding - 12,
                        Space.sm,
                        edgePadding - 12,
                        0,
                      ),
                      child: widget.banner!,
                    ),

                  // Always-ready "Add an item" input row.
                  if (_canEdit)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        edgePadding,
                        14,
                        edgePadding,
                        10,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: _DesktopQuickAdd(
                            listId: widget.listId,
                            userMappings: widget.userMappings,
                          ),
                        ),
                      ),
                    ),

                  // Multi-column aisles body.
                  Expanded(
                    child: items.isEmpty
                        ? EmptyState(
                            icon: Icons.shopping_basket_outlined,
                            title: l10n.shoppingEmpty,
                            message: l10n.shoppingEmptySubtitle,
                          )
                        : Focus(
                            focusNode: _listFocus,
                            onKeyEvent: _onKey,
                            child: _DesktopAislesMasonry(
                              unchecked: unchecked,
                              checked: checked,
                              categories: categories,
                              recipeTitles: recipeTitles,
                              userMappings: widget.userMappings,
                              recentlyCheckedIds: widget.recentlyCheckedIds,
                              focusedItemId: _focusedItemId,
                              highlightedRecipeId: _highlightedRecipeId,
                              windowWidth: windowWidth,
                              edgePadding: edgePadding,
                              isLarge: isLarge,
                              canCheck: _canCheck,
                              onVisibleOrder: (order) => _visibleOrder = order,
                              onHoverItemRecipes: (ids) {
                                final same =
                                    ids.length == _hoveredItemRecipeIds.length &&
                                    ids.every(_hoveredItemRecipeIds.contains);
                                if (!same) {
                                  setState(() => _hoveredItemRecipeIds = ids);
                                }
                              },
                              onTap: (item) {
                                _listFocus.requestFocus();
                                final kb = HardwareKeyboard.instance;
                                final additive = usesCommandKey
                                    ? kb.isMetaPressed
                                    : kb.isControlPressed;
                                final selection = ref.read(
                                  _shoppingSelectionProvider.notifier,
                                );
                                if (_canEdit &&
                                    (additive ||
                                        ref
                                            .read(_shoppingSelectionProvider)
                                            .isNotEmpty)) {
                                  selection.toggle(item.id);
                                } else {
                                  setState(() => _focusedItemId = item.id);
                                }
                              },
                              onToggle: _toggle,
                              onEdit: _canEdit ? _edit : null,
                              onDelete: _canDelete ? _delete : null,
                              menuFor: _itemMenu,
                              onClearChecked: _canDelete
                                  ? () => dao.deleteCheckedItems(widget.listId)
                                  : null,
                            ),
                          ),
                  ),
                ],
              );

              if (!showAside) return mainPane;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: mainPane),
                  VerticalDivider(width: 1, thickness: 1, color: c.hairline),
                  SizedBox(
                    width: asideWidth,
                    child: _DesktopShoppingAside(
                      items: items,
                      recipeById: recipeById,
                      recipeTitles: recipeTitles,
                      planStart: planStart,
                      planEnd: planEnd,
                      isLarge: isLarge,
                      activeRecipeId: _highlightedRecipeId,
                      highlightedFromItem: _highlightedRecipesForAside(items),
                      onHoverRecipe: (id) {
                        if (_hoveredAsideRecipeId != id) {
                          setState(() => _hoveredAsideRecipeId = id);
                        }
                      },
                      onFocusRecipe: (id) {
                        if (_focusedAsideRecipeId != id) {
                          setState(() => _focusedAsideRecipeId = id);
                        }
                      },
                      onOpenRecipe: (id) => context.push('/recipe/$id'),
                      onChangePlan: () => context.go('/planner'),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

// ── Header ──

class _DesktopShoppingHeader extends StatelessWidget {
  final String title;
  final bool isLarge;
  final double edgePadding;
  final List<_ShopMember> members;
  final bool printing;
  final VoidCallback onPrint;
  final VoidCallback onShare;
  final VoidCallback onMore;

  const _DesktopShoppingHeader({
    required this.title,
    required this.isLarge,
    required this.edgePadding,
    required this.members,
    required this.printing,
    required this.onPrint,
    required this.onShare,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        edgePadding,
        isLarge ? 24 : 18,
        edgePadding,
        8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: isLarge ? 32 : 27,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                height: 1.15,
                color: c.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: Space.md),
          if (members.length > 1) ...[
            _ShopAvatarStack(members: members),
            const SizedBox(width: Space.sm),
          ],
          _KitchenPillButton(
            key: const ValueKey('shopping-print-button'),
            icon: Icons.print_outlined,
            label: l10n.sharePrint,
            onPressed: printing ? null : onPrint,
          ),
          const SizedBox(width: Space.sm),
          _KitchenPillButton(
            key: const ValueKey('shopping-share-button'),
            icon: Icons.ios_share_rounded,
            label: l10n.actionShare,
            onPressed: onShare,
          ),
          const SizedBox(width: Space.xs),
          ToolbarIconButton(
            key: const ValueKey('shopping-more-button'),
            icon: Icons.more_horiz_rounded,
            tooltip: l10n.moreLabel,
            size: 38,
            iconSize: 20,
            onPressed: onMore,
          ),
        ],
      ),
    );
  }
}

/// Soft pill button matching Kitchen Table `.btn` (38 px tall, well fill,
/// warm tint on hover).
class _KitchenPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _KitchenPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(0, 38)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14),
        ),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? c.textTertiary
              : c.textPrimary,
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return c.pressedFill;
          if (states.contains(WidgetState.hovered)) return c.selectedFill;
          return c.fill;
        }),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

// ── Horizontal list tabs ──

class _DesktopListTabs extends ConsumerWidget {
  final String currentListId;
  final Map<String, int> sharedListCounts;
  final double edgePadding;
  final void Function(String id, String name) onSelect;
  final VoidCallback onNewList;
  final void Function(ShoppingList list) onRename;
  final void Function(ShoppingList list) onDelete;
  final void Function(String id, String name) onShare;
  final void Function(ShoppingList list) onSetDefault;

  const _DesktopListTabs({
    required this.currentListId,
    required this.sharedListCounts,
    required this.edgePadding,
    required this.onSelect,
    required this.onNewList,
    required this.onRename,
    required this.onDelete,
    required this.onShare,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final lists =
        ref.watch(shoppingListsProvider).valueOrNull ?? const <ShoppingList>[];
    final counts =
        ref.watch(shoppingListCountsProvider).valueOrNull ??
        const <String, int>{};

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      padding: EdgeInsets.symmetric(horizontal: edgePadding),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final list in lists) ...[
                    _ShoppingListTab(
                      key: ValueKey('shopping-tab-${list.id}'),
                      list: list,
                      displayName: shownListName(l10n, list.id, list.name),
                      count: counts[list.id] ?? 0,
                      selected: list.id == currentListId,
                      shared: sharedListCounts.containsKey(list.id),
                      onTap: () => onSelect(
                        list.id,
                        shownListName(l10n, list.id, list.name),
                      ),
                      onSecondaryTap: (pos) {
                        final name = shownListName(l10n, list.id, list.name);
                        showAppContextMenu(context, pos, [
                          if (CollabService.instance.canEdit(list.id))
                            ContextMenuItem(
                              icon: Icons.edit_outlined,
                              label: l10n.rename,
                              onTap: () => onRename(list),
                            ),
                          ContextMenuItem(
                            icon: Icons.ios_share_rounded,
                            label: l10n.actionShare,
                            onTap: () => onShare(list.id, name),
                          ),
                          if (!list.isDefault)
                            ContextMenuItem(
                              icon: Icons.star_outline_rounded,
                              label: l10n.defaultLabel,
                              onTap: () => onSetDefault(list),
                            ),
                          if (!list.isDefault)
                            ContextMenuItem(
                              icon: Icons.delete_outline,
                              label: l10n.actionDelete,
                              isDestructive: true,
                              onTap: () => onDelete(list),
                            ),
                        ]);
                      },
                    ),
                    const SizedBox(width: Space.xs),
                  ],
                  _NewListTabButton(
                    key: const ValueKey('shopping-new-list-button'),
                    label: l10n.shoppingNewList,
                    onTap: onNewList,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: Space.xs),
          ToolbarIconButton(
            icon: Icons.group_add_outlined,
            tooltip: l10n.joinLinkTitleList,
            size: 32,
            iconSize: 18,
            onPressed: () => showJoinWithLinkDialog(
              context,
              purpose: JoinLinkPurpose.shoppingList,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShoppingListTab extends StatefulWidget {
  final ShoppingList list;
  final String displayName;
  final int count;
  final bool selected;
  final bool shared;
  final VoidCallback onTap;
  final void Function(Offset globalPosition) onSecondaryTap;

  const _ShoppingListTab({
    super.key,
    required this.list,
    required this.displayName,
    required this.count,
    required this.selected,
    required this.shared,
    required this.onTap,
    required this.onSecondaryTap,
  });

  @override
  State<_ShoppingListTab> createState() => _ShoppingListTabState();
}

class _ShoppingListTabState extends State<_ShoppingListTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final fg = widget.selected || _hovered ? c.textPrimary : c.textSecondary;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: '${widget.displayName}, ${l10n.shoppingItemCount(widget.count)}',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapUp: (d) => widget.onSecondaryTap(d.globalPosition),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.md)),
            hoverColor: Colors.transparent,
            splashFactory: NoSplash.splashFactory,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: widget.selected ? c.accent : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.shared) ...[
                    Icon(
                      Icons.people_outline_rounded,
                      size: 15,
                      color: widget.selected ? c.accentText : c.textTertiary,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    widget.displayName,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: widget.selected ? c.selectedFill : c.fill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${widget.count}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: widget.selected ? c.accentText : c.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NewListTabButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _NewListTabButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  State<_NewListTabButton> createState() => _NewListTabButtonState();
}

class _NewListTabButtonState extends State<_NewListTabButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.md)),
        hoverColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 9, 12, 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_rounded,
                size: 17,
                color: _hovered ? c.textPrimary : c.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _hovered ? c.textPrimary : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Quick add ──

class _DesktopQuickAdd extends ConsumerStatefulWidget {
  final String listId;
  final Map<String, String> userMappings;

  const _DesktopQuickAdd({
    required this.listId,
    required this.userMappings,
  });

  @override
  ConsumerState<_DesktopQuickAdd> createState() => _DesktopQuickAddState();
}

class _DesktopQuickAddState extends ConsumerState<_DesktopQuickAdd> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode(debugLabel: 'shoppingQuickAdd');

  @override
  void initState() {
    super.initState();
    IngredientSuggestionService.instance.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add(String rawName) async {
    final text = rawName.trim();
    if (text.isEmpty) return;
    if (!CollabService.instance.canEdit(widget.listId)) return;
    await ref.read(shoppingDaoProvider).addLines(
          listId: widget.listId,
          lines: [ShoppingLine.typed(text)],
          userMappings: widget.userMappings,
        );
    if (!mounted) return;
    _controller.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return RawAutocomplete<String>(
      textEditingController: _controller,
      focusNode: _focus,
      optionsBuilder: (value) {
        final q = value.text.trim();
        if (q.isEmpty) return const Iterable<String>.empty();
        final suggestions = IngredientSuggestionService.instance
            .search(q, limit: 7)
            .map((r) => withSuggestion(q, r.name))
            .where((n) => n.toLowerCase() != q.toLowerCase());
        // The typed text is always the first option so Enter adds what was
        // typed; arrow down picks a suggestion instead.
        return [q, ...suggestions];
      },
      onSelected: _add,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return SizedBox(
          height: 42,
          child: TextField(
            key: const ValueKey('shopping-quick-add-field'),
            controller: controller,
            focusNode: focusNode,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => onFieldSubmitted(),
            style: TextStyle(fontSize: 15, color: c.textPrimary),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: c.desktopWell,
              hintText: l10n.quickAddHint,
              hintStyle: TextStyle(color: c.textTertiary, fontSize: 15),
              prefixIcon: Icon(Icons.add_rounded, size: 20, color: c.accentText),
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: Space.sm),
                child: Center(
                  widthFactor: 1,
                  child: Keycap(l10n.keyEnter, dense: true),
                ),
              ),
              suffixIconConstraints: const BoxConstraints(minHeight: 24),
              contentPadding: const EdgeInsets.symmetric(vertical: Space.sm + 2),
              border: OutlineInputBorder(
                borderRadius: Radii.mdAll,
                borderSide: BorderSide(color: c.outline.withValues(alpha: 0.45)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: Radii.mdAll,
                borderSide: BorderSide(color: c.outline.withValues(alpha: 0.45)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: Radii.mdAll,
                borderSide: BorderSide(color: c.focusBorder, width: 1.5),
              ),
            ),
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final highlighted = AutocompleteHighlightedOption.of(context);
        return Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Material(
              key: const ValueKey('shopping-quick-add-dropdown'),
              color: c.desktopRaised,
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: Radii.lgAll,
                side: BorderSide(color: c.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320, maxWidth: 420),
                child: ListView.builder(
                  padding: const EdgeInsets.all(Space.xs),
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, i) {
                    final option = options.elementAt(i);
                    final active = i == highlighted;
                    return InkWell(
                      onTap: () => onSelected(option),
                      borderRadius: Radii.smAll,
                      child: Container(
                        height: 34,
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.sm + 2,
                        ),
                        decoration: BoxDecoration(
                          color: active ? c.selectedFill : Colors.transparent,
                          borderRadius: Radii.smAll,
                        ),
                        child: Row(
                          children: [
                            Text(
                              IngredientImages.getEmoji(foodInTyped(option)),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: Space.sm + 2),
                            Expanded(
                              child: Text(
                                i == 0 ? l10n.shoppingAddNamed(option) : option,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: c.textPrimary,
                                  fontWeight: i == 0
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Multi-column aisles masonry ──

class _AisleSectionData {
  final String id;
  final String title;
  final int badgeCount;
  final List<ShoppingListItem> items;
  final bool isBasket;

  const _AisleSectionData({
    required this.id,
    required this.title,
    required this.badgeCount,
    required this.items,
    this.isBasket = false,
  });

  double get weight => 2.0 + items.length + (isBasket ? 1.5 : 0.0);
}

class _DesktopAislesMasonry extends ConsumerWidget {
  final List<ShoppingListItem> unchecked;
  final List<ShoppingListItem> checked;
  final List<ShoppingCategory> categories;
  final Map<String, String> recipeTitles;
  final Map<String, String> userMappings;
  final Set<String> recentlyCheckedIds;
  final String? focusedItemId;
  final String? highlightedRecipeId;
  final double windowWidth;
  final double edgePadding;
  final bool isLarge;
  final bool canCheck;
  final ValueChanged<List<ShoppingListItem>> onVisibleOrder;
  final ValueChanged<Set<String>> onHoverItemRecipes;
  final ValueChanged<ShoppingListItem> onTap;
  final ValueChanged<ShoppingListItem> onToggle;
  final ValueChanged<ShoppingListItem>? onEdit;
  final ValueChanged<ShoppingListItem>? onDelete;
  final List<ContextMenuItem> Function(ShoppingListItem item) menuFor;
  final VoidCallback? onClearChecked;

  const _DesktopAislesMasonry({
    required this.unchecked,
    required this.checked,
    required this.categories,
    required this.recipeTitles,
    required this.userMappings,
    required this.recentlyCheckedIds,
    required this.focusedItemId,
    required this.highlightedRecipeId,
    required this.windowWidth,
    required this.edgePadding,
    required this.isLarge,
    required this.canCheck,
    required this.onVisibleOrder,
    required this.onHoverItemRecipes,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.menuFor,
    required this.onClearChecked,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final aisles = ShoppingAisles(categories);
    final selectedIds = ref.watch(_shoppingSelectionProvider);

    // Group unchecked items by aisle.
    final groups = <String, List<ShoppingListItem>>{};
    for (final item in unchecked) {
      var key = item.shoppingCategoryId ?? '';
      if (key.isEmpty) {
        key = shoppingAisleFor(item.name, userMappings: userMappings);
      }
      key = aisles.idOf(key);
      groups.putIfAbsent(key, () => []).add(item);
    }
    final aisleKeys = groups.keys.toList()..sort(aisles.compare);
    // Keep recently-checked items in place during the 2s settle window rather
    // than jumping to the bottom of their aisle before moving to the basket.
    for (final list in groups.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    final sections = <_AisleSectionData>[
      for (final key in aisleKeys)
        _AisleSectionData(
          id: key,
          title: aisles.nameOf(key, l10n),
          badgeCount: groups[key]!.where((i) => !i.isChecked).length,
          items: groups[key]!,
        ),
      if (checked.isNotEmpty)
        _AisleSectionData(
          id: '__basket__',
          title: l10n.shoppingInTheBasket,
          badgeCount: checked.length,
          items: checked,
          isBasket: true,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final innerWidth = math.max(0.0, constraints.maxWidth - edgePadding * 2);
        final colCount = _aisleColumnCount(windowWidth, innerWidth);
        final gap = isLarge ? 28.0 : 24.0;

        // Shortest-column-first balanced masonry distribution.
        final columns = List.generate(colCount, (_) => <_AisleSectionData>[]);
        final heights = List.filled(colCount, 0.0);
        for (final section in sections) {
          var shortest = 0;
          for (var i = 1; i < colCount; i++) {
            if (heights[i] < heights[shortest]) shortest = i;
          }
          columns[shortest].add(section);
          heights[shortest] += section.weight;
        }

        // Visual reading order across columns for keyboard navigation.
        final order = <ShoppingListItem>[
          for (final col in columns)
            for (final section in col) ...section.items,
        ];
        onVisibleOrder(order);

        Widget buildSection(_AisleSectionData section) {
          final c = context.appColors;
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AisleHeading(
                  title: section.title,
                  count: section.badgeCount,
                  isLarge: isLarge,
                  dimmed: section.isBasket,
                ),
                for (final item in section.items)
                  _DesktopItemRow(
                    key: ValueKey('shopping-item-${item.id}'),
                    item: item,
                    recipeIds: _itemRecipeIds(item),
                    sourceLabel: section.isBasket
                        ? ''
                        : _itemSourceLabel(item, recipeTitles, l10n),
                    pendingCheck: recentlyCheckedIds.contains(item.id),
                    focused: focusedItemId == item.id,
                    selected: selectedIds.contains(item.id),
                    selecting: selectedIds.isNotEmpty,
                    highlightedByRecipe: highlightedRecipeId != null &&
                        _itemRecipeIds(item).contains(highlightedRecipeId),
                    dimmed: section.isBasket,
                    isLarge: isLarge,
                    canCheck: canCheck,
                    onHoverRecipes: onHoverItemRecipes,
                    onTap: () => onTap(item),
                    onToggle: () => onToggle(item),
                    onEdit: onEdit == null ? null : () => onEdit!(item),
                    onDelete: onDelete == null ? null : () => onDelete!(item),
                    menu: menuFor(item),
                  ),
                if (section.isBasket) ...[
                  const SizedBox(height: Space.sm),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                    child: Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _KitchenPillButton(
                          key: const ValueKey('shopping-put-away'),
                          icon: Icons.kitchen_outlined,
                          label: l10n.shoppingPutAway,
                          onPressed: () => putAwayInPantry(
                            context,
                            ref,
                            checked,
                            removeFromList: onClearChecked,
                          ),
                        ),
                        if (onClearChecked != null)
                          TextButton(
                            key: const ValueKey('shopping-clear-checked'),
                            onPressed: onClearChecked,
                            style: TextButton.styleFrom(
                              foregroundColor: c.textSecondary,
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: Space.md,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            child: Text(l10n.shoppingDeleteChecked),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(edgePadding, 4, edgePadding, 80),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < colCount; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(
                  key: ValueKey('shopping-aisle-column-$i'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final section in columns[i]) buildSection(section),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AisleHeading extends StatelessWidget {
  final String title;
  final int count;
  final bool isLarge;
  final bool dimmed;

  const _AisleHeading({
    required this.title,
    required this.count,
    required this.isLarge,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: isLarge ? 20 : 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.15,
                color: dimmed ? c.textSecondary : c.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopItemRow extends StatefulWidget {
  final ShoppingListItem item;
  final List<String> recipeIds;
  final String sourceLabel;
  final bool pendingCheck;
  final bool focused;
  final bool selected;
  final bool selecting;
  final bool highlightedByRecipe;
  final bool dimmed;
  final bool isLarge;
  final bool canCheck;
  final ValueChanged<Set<String>> onHoverRecipes;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final List<ContextMenuItem> menu;

  const _DesktopItemRow({
    super.key,
    required this.item,
    required this.recipeIds,
    required this.sourceLabel,
    required this.pendingCheck,
    required this.focused,
    required this.selected,
    required this.selecting,
    required this.highlightedByRecipe,
    required this.dimmed,
    required this.isLarge,
    required this.canCheck,
    required this.onHoverRecipes,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.menu,
  });

  @override
  State<_DesktopItemRow> createState() => _DesktopItemRowState();
}

class _DesktopItemRowState extends State<_DesktopItemRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    final done = item.isChecked || widget.pendingCheck;
    final parsed = parseIngredient(item.name);
    final emoji = IngredientImages.getEmoji(
      parsed.name,
      unit: parsed.unit,
      amount: parsed.amount,
    );
    final note = ShoppingSourceTracker.userNote(item.note);

    final bg = widget.selected || widget.highlightedByRecipe
        ? c.selectedFill
        : (widget.focused
            ? c.textPrimary.withValues(alpha: 0.07)
            : (_hovered ? c.hoverFill : Colors.transparent));

    final showHoverActions =
        (_hovered || widget.focused) &&
        (widget.onEdit != null || widget.onDelete != null);

    return ContextMenuRegion(
      items: widget.menu,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _hovered = true);
          widget.onHoverRecipes(widget.recipeIds.toSet());
        },
        onExit: (_) {
          setState(() => _hovered = false);
          widget.onHoverRecipes(const {});
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onDoubleTap: widget.onEdit,
          child: AnimatedContainer(
            duration: Motion.fast,
            constraints: BoxConstraints(minHeight: widget.isLarge ? 40 : 36),
            margin: const EdgeInsets.symmetric(vertical: 1),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: Radii.smAll,
              border: widget.focused
                  ? Border.all(color: c.accent.withValues(alpha: 0.45))
                  : null,
            ),
            child: Row(
              children: [
                // Circular check tick.
                Semantics(
                  container: true,
                  checked: done,
                  label: done ? l10n.shoppingUncheck : l10n.shoppingMarkBought,
                  child: Tooltip(
                    message: done
                        ? l10n.shoppingUncheck
                        : l10n.shoppingMarkBought,
                    waitDuration: const Duration(milliseconds: 700),
                    child: InkResponse(
                      onTap: widget.canCheck ? widget.onToggle : null,
                      radius: 16,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: AnimatedContainer(
                          duration: Motion.fast,
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done ? c.accent : Colors.transparent,
                            border: Border.all(
                              color: done
                                  ? c.accent
                                  : (widget.canCheck
                                      ? c.outline
                                      : c.outline.withValues(alpha: 0.4)),
                              width: 1.8,
                            ),
                          ),
                          child: done
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: c.onAccent,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.selecting)
                  Padding(
                    padding: const EdgeInsets.only(right: Space.xs),
                    child: Semantics(
                      selected: widget.selected,
                      child: Icon(
                        widget.selected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: widget.selected ? c.accentText : c.textTertiary,
                      ),
                    ),
                  ),
                SizedBox(
                  width: 24,
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: widget.isLarge ? 16 : 14.5,
                          color: done || widget.dimmed
                              ? c.textTertiary
                              : c.textPrimary,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: c.textTertiary,
                        ),
                      ),
                      if (note != null)
                        Text(
                          note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: c.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (showHoverActions)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onEdit != null)
                        ToolbarIconButton(
                          icon: Icons.edit_outlined,
                          tooltip: l10n.actionEdit,
                          shortcut: l10n.keyEnter,
                          size: 26,
                          iconSize: 15,
                          onPressed: widget.onEdit,
                        ),
                      if (widget.onDelete != null)
                        ToolbarIconButton(
                          icon: Icons.delete_outline_rounded,
                          tooltip: l10n.actionDelete,
                          shortcut: l10n.keyDelete,
                          size: 26,
                          iconSize: 15,
                          onPressed: widget.onDelete,
                        ),
                    ],
                  )
                else if (widget.sourceLabel.isNotEmpty && !done)
                  Padding(
                    padding: const EdgeInsets.only(left: Space.sm),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: widget.isLarge ? 130 : 104,
                      ),
                      child: Text(
                        widget.sourceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: c.textTertiary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Right aside ("What it is for") ──

class _AsideRecipeEntry {
  final String id;
  final String title;
  final Recipe? recipe;
  final MealPlan? nextPlan;

  const _AsideRecipeEntry({
    required this.id,
    required this.title,
    required this.recipe,
    required this.nextPlan,
  });
}

class _DesktopShoppingAside extends ConsumerWidget {
  final List<ShoppingListItem> items;
  final Map<String, Recipe> recipeById;
  final Map<String, String> recipeTitles;
  final DateTime planStart;
  final DateTime planEnd;
  final bool isLarge;
  final String? activeRecipeId;
  final Set<String> highlightedFromItem;
  final ValueChanged<String?> onHoverRecipe;
  final ValueChanged<String?> onFocusRecipe;
  final ValueChanged<String> onOpenRecipe;
  final VoidCallback onChangePlan;

  const _DesktopShoppingAside({
    required this.items,
    required this.recipeById,
    required this.recipeTitles,
    required this.planStart,
    required this.planEnd,
    required this.isLarge,
    required this.activeRecipeId,
    required this.highlightedFromItem,
    required this.onHoverRecipe,
    required this.onFocusRecipe,
    required this.onOpenRecipe,
    required this.onChangePlan,
  });

  String _formatPlanSlot(
    BuildContext context,
    AppLocalizations l10n,
    MealPlan? plan,
  ) {
    if (plan == null) return l10n.shoppingNotInPlan;
    final day = DateTime(plan.date.year, plan.date.month, plan.date.day);
    final today = DateTime(planStart.year, planStart.month, planStart.day);
    final diff = calendarDaysBetween(today, day);
    final String dayLabel;
    if (diff == 0) {
      dayLabel = l10n.today;
    } else if (diff == 1) {
      dayLabel = l10n.dateTomorrow;
    } else {
      final locale = Localizations.localeOf(context).toLanguageTag();
      dayLabel = DateFormat.EEEE(locale).format(day);
    }

    final mealLabel = mealTypeLabel(l10n, plan.mealType);

    if (mealLabel.isEmpty) return dayLabel;
    return '$dayLabel, $mealLabel';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final mealPlanDao = ref.watch(mealPlanDaoProvider);

    // Collect unique contributing recipe IDs and fallback names from items.
    final fallbackNames = <String, String>{};
    final orderedIds = <String>[];
    final seen = <String>{};
    for (final item in items) {
      for (final source in ShoppingSourceTracker.getSourceBreakdown(item.note)) {
        if (source.recipeId.isNotEmpty) {
          if (source.recipeName.isNotEmpty) {
            fallbackNames.putIfAbsent(
              source.recipeId,
              () => normalizeTitle(source.recipeName, extractQualifier: true).title,
            );
          }
          if (seen.add(source.recipeId)) orderedIds.add(source.recipeId);
        }
      }
      final direct = item.recipeId;
      if (direct != null && direct.isNotEmpty && seen.add(direct)) {
        orderedIds.add(direct);
      }
    }

    return StreamBuilder<List<MealPlanWithRecipe>>(
      stream: mealPlanDao.watchMealPlansWithRecipesForRange(planStart, planEnd),
      builder: (context, planSnap) {
        final plans = planSnap.data ?? const <MealPlanWithRecipe>[];
        final earliestByRecipe = <String, MealPlan>{};
        for (final entry in plans) {
          final rid = entry.mealPlan.recipeId;
          if (rid == null || rid.isEmpty) continue;
          final existing = earliestByRecipe[rid];
          if (existing == null || entry.mealPlan.date.isBefore(existing.date)) {
            earliestByRecipe[rid] = entry.mealPlan;
          }
        }

        final entries = <_AsideRecipeEntry>[
          for (final id in orderedIds)
            _AsideRecipeEntry(
              id: id,
              title: recipeTitles[id] ?? fallbackNames[id] ?? l10n.untitled,
              recipe: recipeById[id],
              nextPlan: earliestByRecipe[id],
            ),
        ];

        // Planned recipes first (by date), then unplanned in order.
        entries.sort((a, b) {
          final ap = a.nextPlan;
          final bp = b.nextPlan;
          if (ap != null && bp != null) return ap.date.compareTo(bp.date);
          if (ap != null) return -1;
          if (bp != null) return 1;
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });

        return Padding(
          key: const ValueKey('shopping-aside'),
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: Text(
                  l10n.shoppingWhatItIsFor,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: isLarge ? 21 : 19,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
                  child: Text(
                    l10n.shoppingAsideEmpty,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: c.textSecondary,
                      height: 1.4,
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                  child: Text(
                    l10n.shoppingPointAtRecipe,
                    style: TextStyle(fontSize: 13.5, color: c.textSecondary),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final lit =
                          entry.id == activeRecipeId ||
                          highlightedFromItem.contains(entry.id);
                      return _AsideRecipeTile(
                        key: ValueKey('shopping-aside-recipe-${entry.id}'),
                        entry: entry,
                        subtitle: _formatPlanSlot(context, l10n, entry.nextPlan),
                        highlighted: lit,
                        isLarge: isLarge,
                        onHoverChanged: (hovering) =>
                            onHoverRecipe(hovering ? entry.id : null),
                        onFocusChanged: (focused) =>
                            onFocusRecipe(focused ? entry.id : null),
                        onTap: () => onOpenRecipe(entry.id),
                      );
                    },
                  ),
                ),
              ],
              if (entries.isEmpty) const Spacer(),
              const SizedBox(height: Space.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('shopping-change-plan'),
                  onPressed: onChangePlan,
                  style: TextButton.styleFrom(
                    foregroundColor: c.accentText,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 38),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(l10n.shoppingChangePlan),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Dialog that owns its [TextEditingController] lifecycle so closing the
/// dialog never disposes the controller while the exit transition is running.
class _ListNameDialog extends StatefulWidget {
  final String title;
  final String? initialValue;
  final String? hintText;
  final String confirmLabel;

  const _ListNameDialog({
    required this.title,
    this.initialValue,
    this.hintText,
    required this.confirmLabel,
  });

  @override
  State<_ListNameDialog> createState() => _ListNameDialogState();
}

class _ListNameDialogState extends State<_ListNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isNotEmpty) {
      Navigator.pop(context, trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        onSubmitted: (_) => _submit(),
        decoration: widget.hintText != null
            ? InputDecoration(hintText: widget.hintText)
            : null,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

class _AsideRecipeTile extends StatelessWidget {

  final _AsideRecipeEntry entry;
  final String subtitle;
  final bool highlighted;
  final bool isLarge;
  final ValueChanged<bool> onHoverChanged;
  final ValueChanged<bool> onFocusChanged;
  final VoidCallback onTap;

  const _AsideRecipeTile({
    super.key,
    required this.entry,
    required this.subtitle,
    required this.highlighted,
    required this.isLarge,
    required this.onHoverChanged,
    required this.onFocusChanged,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final thumbSize = isLarge ? 60.0 : 46.0;

    return MouseRegion(
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onFocusChange: onFocusChanged,
          borderRadius: Radii.mdAll,
          hoverColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          child: AnimatedContainer(
            duration: Motion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: highlighted ? c.selectedFill : Colors.transparent,
              borderRadius: Radii.mdAll,
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: Radii.mdAll,
                  child: RecipeImage.thumbnail(
                    imagePath: entry.recipe?.imagePath,
                    recipeId: entry.id,
                    width: thumbSize,
                    height: thumbSize,
                    recipeName: entry.title,
                    course: entry.recipe?.courseId,
                    category: entry.recipe?.categoryId,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isLarge ? 15.5 : 14.5,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
