import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart' show debugPrint, setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../database/going_back.dart';
import '../database/library_files.dart';
import '../database/safety_copies.dart';
import '../database/seeded_defaults.dart';
import '../models/user_doc_items.dart';
import '../services/auth_service.dart';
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

/// What came of [LibrarySwitcher.goBackTo].
enum WentBack {
  /// Nothing changed: the copy could not be used.
  no,
  yes,

  /// The copy is back, but what was added since was to go to the trash and
  /// did not, none of it.
  addedNotTrashed,

  /// Nothing changed: what was added since is no longer what the user was
  /// shown, so they have to be asked again.
  addedChanged,
}

final libraryProvider = Provider<LibrarySwitcher>(LibrarySwitcher.new);

/// Opens another recipe library while the app runs (see [LibraryFiles]).
class LibrarySwitcher {
  LibrarySwitcher(this._ref);
  final Ref _ref;

  Future<String?> libraryOf(String userId) => LibraryFiles.ofUser(userId);

  /// The open library is [userId]'s, unless they have one already.
  Future<void> claimFor(String userId) async => LibraryFiles.assign(userId, await LibraryFiles.current());

  /// Who the open library belongs to, as far as this device knows.
  Future<String?> ownerOfOpen() async {
    final open = await LibraryFiles.current();
    return (await LibraryFiles.owners()).entries.where((e) => e.value == open).firstOrNull?.key;
  }

  /// How many recipes here somebody added or changed. The starter recipes of
  /// a new install and cookbooks shared by others are nobody's own.
  Future<int> countOwnRecipes() async {
    final rows = await _ref.read(databaseProvider).customSelect(
        'SELECT COUNT(*) AS n FROM recipes r LEFT JOIN cookbooks c ON c.id = r.cookbook_id '
        "WHERE r.deleted_at IS NULL AND c.shared_owner_id IS NULL AND NOT (r.id LIKE 'default\\_%' ESCAPE '\\' "
        'AND ABS(r.updated_at - r.created_at) < 60)').getSingle();
    return rows.read<int>('n');
  }

  /// Whether there is anything here somebody made: recipes, but also lists,
  /// planned meals, the pantry and so on. What every install starts with and
  /// cookbooks shared by others do not count.
  Future<bool> hasOwnThings() async {
    if (await countOwnRecipes() > 0) return true;
    final db = _ref.read(databaseProvider);
    final found = await db.customSelect(
        'SELECT EXISTS (SELECT 1 FROM recipes r LEFT JOIN cookbooks c ON c.id = r.cookbook_id '
        '  WHERE r.deleted_at IS NOT NULL AND c.shared_owner_id IS NULL) '
        'OR EXISTS (SELECT 1 FROM cookbooks WHERE shared_owner_id IS NULL AND id <> ?1) '
        'OR EXISTS (SELECT 1 FROM shopping_list_items) '
        'OR EXISTS (SELECT 1 FROM shopping_lists WHERE id <> ?2) '
        'OR EXISTS (SELECT 1 FROM meal_plans) '
        'OR EXISTS (SELECT 1 FROM custom_categories) '
        'OR EXISTS (SELECT 1 FROM custom_courses) '
        'OR EXISTS (SELECT 1 FROM tags WHERE is_built_in = 0) AS n',
        variables: [
          Variable.withString(SeededDefaults.starterCookbookId),
          Variable.withString(SeededDefaults.defaultListId),
        ]).getSingle();
    if (found.read<bool>('n')) return true;
    // The starter cookbook is named in the app's language.
    final starter = await db.cookbookDao.getCookbookById(SeededDefaults.starterCookbookId);
    if (starter != null && starter.sharedOwnerId == null && !SeededDefaults.isStarterName(starter.name)) return true;
    for (final doc in await db.select(db.userDocs).get()) {
      if (UserDocItems.decode(doc.json).any((i) => !i.deleted)) return true;
    }
    final prefs = await SharedPreferences.getInstance();
    return [for (final pref in const ['pantry_items', 'cook_history_v1']) prefs.get(pref)]
        .any((v) => v is String && !const {'', '[]', '{}'}.contains(v));
  }

  Future<void> openNewFor(String userId) async => open(await LibraryFiles.createFor(userId));

  Future<void> open(String key) async {
    if (await LibraryFiles.current() == key) return;
    await _reopen(() => LibraryFiles.select(key));
  }

  /// The cookbooks and recipes added since [copy], for the question whether to
  /// go back to it: those [goBackTo] with removeAdded puts in the trash. Null
  /// when the copy cannot be read.
  Future<Added?> addedSince(SafetyCopy copy) =>
      GoingBack.addedSince(_ref.read(databaseProvider), copy.path);

  /// Puts [copy] in the place of the open library, when it can be used. What
  /// Cloud Sync makes of it: [GoingBack].
  /// [shown] is the [addedSince] the user was asked about: when it is not the
  /// same any more, nothing changes. With [removeAdded] those cookbooks and
  /// recipes go to the trash, here and with the next sync everywhere, instead
  /// of coming back with it.
  Future<WentBack> goBackTo(SafetyCopy copy, {Added? shown, bool removeAdded = false}) async {
    assert(shown != null || !removeAdded, 'only what the user was asked about goes to the trash');
    final sync = SyncService.instance;
    await sync.idle();
    if (shown != null) {
      final now = await addedSince(copy);
      if (now == null) {
        if (removeAdded) return WentBack.no;
      } else if (!setEquals(now.cookbooks, shown.cookbooks) || !setEquals(now.recipes, shown.recipes)) {
        return WentBack.addedChanged;
      }
    }
    final auth = AuthService.instance;
    final user = auth.currentUser?.id ?? await auth.getLastBoundUserId();
    final syncedUntil = user == null ? null : await sync.syncedUntil(user);
    final before = await SafetyCopies.request(_ref.read(databaseProvider), copy);
    if (before == null) return WentBack.no;
    var settled = true;
    await _reopen(
      // The copy knows less than the server: compare everything once.
      () => sync.clearLastSyncAt(forUser: user, keepJournal: true),
      onOpen: (db) async {
        try {
          await db.customSelect('SELECT 1').get();
          if (!SafetyCopies.applied) return;
          await GoingBack.settle(db, before,
              syncedUntil: syncedUntil,
              sharedLists: CollabService.instance.collabListIds,
              toTrash: removeAdded ? shown : null);
        } catch (e) {
          settled = false;
          debugPrint('[SafetyCopies] The next sync may undo some of this: $e');
        }
      },
    );
    if (!SafetyCopies.applied) return WentBack.no;
    return settled || !removeAdded ? WentBack.yes : WentBack.addedNotTrashed;
  }

  Future<void> _reopen(Future<void> Function() whileClosed, {Future<void> Function(AppDatabase db)? onOpen}) async {
    // A sync that still runs would leave its mark, and rows, behind.
    await SyncService.instance.idle();
    final old = _ref.read(databaseProvider);
    await old.close();
    await whileClosed();
    _ref.invalidate(databaseProvider);
    final db = _ref.read(databaseProvider);
    await onOpen?.call(db);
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
