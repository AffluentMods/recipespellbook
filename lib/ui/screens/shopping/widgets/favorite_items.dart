import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/ingredient_images.dart';
import '../../../../database/database.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/database_provider.dart';
import '../../../../services/shopping_favorites.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/tokens.dart';
import '../../../../utils/responsive_utils.dart';
import '../../../../utils/shopping_amounts.dart';
import '../../../widgets/app_snackbar.dart';
import '../../../widgets/sheet_chrome.dart';

final shoppingFavoritesProvider = Provider<ShoppingFavorites>((ref) => ShoppingFavorites(ref.watch(databaseProvider)));

final favoriteItemsProvider =
    StreamProvider<List<FavoriteShoppingItem>>((ref) => ref.watch(shoppingFavoritesProvider).watch());

/// The days a favorite can repeat after.
const repeatChoices = [1, 2, 3, 4, 5, 7, 10, 14, 21, 28, 30, 60, 90];

/// Adds the repeating items that are due and says so.
Future<void> addDueFavorites(BuildContext context, WidgetRef ref) async {
  final added = await ref.read(shoppingFavoritesProvider).addDue();
  if (added > 0 && context.mounted) {
    AppSnackbar.info(context, AppLocalizations.of(context)!.shoppingRepeatAdded(added));
  }
}

/// Star and repeat choice for one item, for its edit sheet.
class FavoriteItemControls extends ConsumerWidget {
  const FavoriteItemControls({super.key, required this.item});

  final ShoppingListItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final favorites = ref.read(shoppingFavoritesProvider);
    final id = FavoriteShoppingItem.idFor(item.name);
    final favorite = ref.watch(favoriteItemsProvider).valueOrNull?.where((f) => f.id == id).firstOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            favorite == null ? Icons.star_outline_rounded : Icons.star_rounded,
            color: favorite == null ? null : context.appColors.accentText,
          ),
          title: Text(favorite == null ? l10n.shoppingFavoriteAdd : l10n.shoppingFavoriteRemove),
          onTap: () => favorite == null ? favorites.add(item) : favorites.remove(favorite.id),
        ),
        if (favorite != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.repeat_rounded),
            title: Text(l10n.shoppingRepeat),
            subtitle: RepeatChoice(favorite: favorite),
          ),
      ],
    );
  }
}

class RepeatChoice extends ConsumerWidget {
  const RepeatChoice({super.key, required this.favorite});

  final FavoriteShoppingItem favorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final days = favorite.repeatDays;
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: days ?? 0,
        // As wide as there is room for: some languages and text sizes need it.
        isExpanded: true,
        items: [
          DropdownMenuItem(value: 0, child: Text(l10n.shoppingRepeatNever, overflow: TextOverflow.ellipsis)),
          for (final choice in {...repeatChoices, ?days}.toList()..sort())
            DropdownMenuItem(
              value: choice,
              child: Text(l10n.shoppingRepeatEvery(choice), overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (choice) {
          if (choice == null) return;
          ref.read(shoppingFavoritesProvider).setRepeat(favorite, choice == 0 ? null : choice);
        },
      ),
    );
  }
}

/// The favorites, each one tap away from the list [listId].
Future<void> showFavoriteItems(BuildContext context, {required String listId}) => Responsive.showAdaptiveSheet<void>(
      context,
      isScrollControlled: true,
      builder: (ctx) => _FavoriteItemsSheet(listId: listId),
    );

class _FavoriteItemsSheet extends ConsumerWidget {
  const _FavoriteItemsSheet({required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final favorites = ref.watch(favoriteItemsProvider).valueOrNull ?? const <FavoriteShoppingItem>[];
    final onList = {
      for (final item in ref.watch(shoppingItemsForListProvider(listId)).valueOrNull ?? const <ShoppingListItem>[])
        if (!item.isChecked) FavoriteShoppingItem.idFor(item.name),
    };
    return Container(
      decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: SheetPresentation.surfaceRadius(context)),
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Center(child: SheetHandle(top: 0)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  l10n.favoritesTitle,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (favorites.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Text(l10n.shoppingFavoritesEmpty, style: TextStyle(color: c.textSecondary)),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: Space.lg),
                    children: [
                      for (final favorite in favorites)
                        _FavoriteRow(favorite: favorite, listId: listId, onList: onList.contains(favorite.id)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteRow extends ConsumerWidget {
  const _FavoriteRow({required this.favorite, required this.listId, required this.onList});

  final FavoriteShoppingItem favorite;
  final String listId;
  final bool onList;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final favorites = ref.read(shoppingFavoritesProvider);
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 20, right: 8),
      leading: Text(IngredientImages.getEmoji(foodInTyped(favorite.name)), style: const TextStyle(fontSize: 21)),
      title: Text(favorite.name),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
        child: DefaultTextStyle.merge(
          style: TextStyle(fontSize: 13, color: c.textTertiary),
          child: Row(
            children: [
              Icon(Icons.repeat_rounded, size: 15, color: c.textTertiary),
              const SizedBox(width: Space.sm),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: RepeatChoice(favorite: favorite),
                ),
              ),
            ],
          ),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.star_rounded, color: c.accentText),
            tooltip: l10n.shoppingFavoriteRemove,
            onPressed: () => favorites.remove(favorite.id),
          ),
          Semantics(
            label: onList ? null : l10n.shoppingAddNamed(favorite.name),
            child: Icon(onList ? Icons.check_rounded : Icons.add_rounded, color: onList ? c.positive : c.accentText),
          ),
          const SizedBox(width: 12),
        ],
      ),
      // Already on the list: nothing to add twice.
      onTap: onList ? null : () => favorites.addToList(favorite, listId),
    );
  }
}
