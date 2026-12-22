import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/library_files.dart';
import '../database/safety_copies.dart';
import '../services/collab_service.dart';
import '../services/pantry_service.dart';
import '../services/sync_service.dart';
import '../services/transfer_service.dart';
import 'cookbook_provider.dart';
import 'database_provider.dart';
import 'pantry_cooking_provider.dart';
import 'settings_provider.dart';

/// What happens with the recipes on a device when another account signs in.
enum LibraryChoice {
  /// They become this account's too, and sync with it.
  add,

  /// They stay the other account's. This one gets a library of its own.
  separate,
}

final libraryProvider = Provider<LibrarySwitcher>(LibrarySwitcher.new);

/// Opens another recipe library while the app runs (see [LibraryFiles]).
class LibrarySwitcher {
  LibrarySwitcher(this._ref);
  final Ref _ref;

  Future<String?> libraryOf(String userId) => LibraryFiles.ofUser(userId);

  /// The open library is [userId]'s.
  Future<void> claimFor(String userId) async => LibraryFiles.assign(userId, await LibraryFiles.current());

  /// How many recipes here somebody added or changed. The starter recipes of
  /// a new install and cookbooks shared by others are nobody's own.
  Future<int> countOwnRecipes() async {
    final rows = await _ref.read(databaseProvider).customSelect(
        'SELECT COUNT(*) AS n FROM recipes r LEFT JOIN cookbooks c ON c.id = r.cookbook_id '
        "WHERE r.deleted_at IS NULL AND c.shared_owner_id IS NULL AND NOT (r.id LIKE 'default\\_%' ESCAPE '\\' "
        'AND ABS(r.updated_at - r.created_at) < 60)').getSingle();
    return rows.read<int>('n');
  }

  Future<void> openNewFor(String userId) async => open(await LibraryFiles.createFor(userId));

  Future<void> open(String key) async {
    if (await LibraryFiles.current() == key) return;
    await _reopen(() => LibraryFiles.select(key));
  }

  /// Puts [copy] in the place of the open library. False when it cannot be
  /// used; then nothing changed.
  Future<bool> goBackTo(SafetyCopy copy) async {
    if (!await SafetyCopies.request(_ref.read(databaseProvider), copy)) return false;
    // The copy knows less than the server: compare everything once.
    await SyncService.instance.clearLastSyncAt();
    await _reopen(() async {});
    return true;
  }

  Future<void> _reopen(Future<void> Function() whileClosed) async {
    await SyncService.instance.idle();
    final old = _ref.read(databaseProvider);
    await old.close();
    await whileClosed();
    _ref.invalidate(databaseProvider);
    final db = _ref.read(databaseProvider);
    // The services keep the database they were given.
    SyncService.instance.setDatabase(db);
    TransferService.instance.setDatabase(db);
    CollabService.instance.setDatabase(db);
    await PantryService.instance.reload();
    _ref.invalidate(cookHistoryProvider);
    final cookbooks = await _ref.read(cookbookDaoProvider).getAllCookbooks();
    final open = (await SharedPreferences.getInstance()).getString('current_cookbook_id');
    final next = cookbooks.any((c) => c.id == open) || cookbooks.isEmpty ? open : fallbackCookbookId(cookbooks, null);
    _ref.read(selectedCookbookIdProvider.notifier).state = next;
    await _ref.read(settingsProvider.notifier).setCurrentCookbook(next);
  }
}
