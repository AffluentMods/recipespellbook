import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../database/seeded_defaults.dart';
import '../database/sync_journal.dart';
import '../models/recipe_extras.dart';
import '../models/user_doc_items.dart';
import '../services/auth_service.dart';
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../utils/native_file_image.dart';
import '../utils/photo_paths.dart';
import '../utils/planned_servings.dart' show maxPlannedServings;
import '../utils/platform_utils.dart';
import 'collab_service.dart';
import 'family_service.dart';
import 'image_service.dart';
import 'pantry_service.dart';
import 'pantry_sync.dart';
import 'recipe_photos.dart';
import 'sync_refusals.dart';

// ════════════════════════════════════════════
//  SYNC RESULT
// ════════════════════════════════════════════

class SyncResult {
  final bool success;
  final int pushedCount;
  final int pulledCount;
  final DateTime? syncedAt;
  final String? error;

  /// The account has no Cloud Sync entitlement (server said 403). Nothing of
  /// the user's own library was synced, so this is not a success. Shared
  /// cookbooks/lists still sync ([pulledCount] counts what they brought).
  final bool notEntitled;

  /// The server could not be reached (offline, timed out). Nothing is wrong
  /// with the account or the data, and the next sync tries again.
  final bool offline;

  const SyncResult({
    required this.success,
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.syncedAt,
    this.error,
    this.notEntitled = false,
    this.offline = false,
  });

  const SyncResult.failure(String message, {this.notEntitled = false, this.offline = false})
      : success = false,
        pushedCount = 0,
        pulledCount = 0,
        syncedAt = null,
        error = message;
}

/// Parts of a sync that can fail without failing the sync: the push of
/// edits to shared cookbooks, the pull of what is shared with this account,
/// and the pantry. Shown in the Cloud Sync settings, so such a failure is
/// not only in the log.
@immutable
class SyncHealth {
  const SyncHealth({this.sharedPushFailed = false, this.sharedPullFailed = false, this.pantryFailed = false});

  final bool sharedPushFailed;
  final bool sharedPullFailed;
  final bool pantryFailed;

  bool get ok => !sharedPushFailed && !sharedPullFailed && !pantryFailed;

  @override
  bool operator ==(Object other) =>
      other is SyncHealth &&
      other.sharedPushFailed == sharedPushFailed &&
      other.sharedPullFailed == sharedPullFailed &&
      other.pantryFailed == pantryFailed;

  @override
  int get hashCode => Object.hash(sharedPushFailed, sharedPullFailed, pantryFailed);
}

/// A row moved to a new id because its old id already belonged to another
/// account on the server (see [SyncService] "Re-keying").
class SyncRekey {
  final String entity;
  final String from;
  final String to;
  const SyncRekey(this.entity, this.from, this.to);
}

// ════════════════════════════════════════════
//  SYNC SERVICE
// ════════════════════════════════════════════

/// Bidirectional sync between the local Drift DB and `/v1/sync`.
///
/// Each run:
///   1. Collects rows edited since the last successful push. That cut-off is
///      kept in DEVICE time (the push mark) so it's only ever compared with
///      device timestamps; the pull cursor is SERVER time and only ever sent
///      back to the server. Mixing the two used to drop edits on devices whose
///      clock ran behind.
///   2. Sends them — plus the [SyncJournal]'s deletions and small-table edits —
///      in one or more requests (large libraries are chunked).
///   3. Applies what the server returns: changes from other devices, the
///      server's copy where it won last-write-wins, and deletions. Rows the
///      user edited while the sync was in flight are left alone; they go out
///      next time.
///   4. Pages through the rest of the pull if the server says there's more.
///
/// Cloud Sync entitlement is enforced by the server. Shared cookbooks and
/// lists sync for everyone regardless (collab push + family pull).
///
/// Re-keying: primary keys are global on the server, and older builds seeded
/// every install with the same ids ('starter', 'list_default', 'default_*'…).
/// When the server reports that an id belongs to another account, the local
/// row (and everything pointing at it) moves to `<id>~<per-user suffix>` and
/// is pushed again. The suffix is derived from the user id, so every device of
/// the same account converges on the same new id.
class SyncService {
  SyncService._();
  static final instance = SyncService._();

  final _auth = AuthService.instance;
  static const _lastSyncKeyPrefix = 'sync_last_sync_at';
  static const _pushMarkPrefix = 'sync_push_mark';
  static const _familyCursorPrefix = 'sync_family_cursor';
  static const _protocolPrefix = 'sync_protocol_v2';
  static const _foreignPrefix = 'sync_foreign_ids';
  static const _collabMarkPrefix = 'sync_collab_cookbook_mark';

  /// How far the server's clock was ahead of this one (ms) at the last sync.
  static const _clockPrefix = 'sync_clock_offset';

  /// Set once the server has taken recipe extras and personal documents from
  /// this device. Until then its "none" only means it never got any.
  static const _extrasPrefix = 'sync_extras_sent';

  /// Set (to when it was asked) while the next push has to send every row.
  /// For the device, not an account: whoever syncs next sends them.
  static const _pushAllKey = 'sync_push_all';

  /// Legacy key (pre-per-account). Used for migration.
  static const _legacyLastSyncKey = 'sync_last_sync_at';

  static const _recipesPerRequest = 100;
  static const _requestTimeout = Duration(seconds: 90);

  /// Rows edited within this window before the last push mark are re-sent —
  /// Drift stores timestamps at 1s precision, and duplicates are harmless.
  static const _pushOverlap = Duration(seconds: 3);

  /// The wait between runs while photos are still going up. With six photos
  /// and a sync per run this stays well under the server's limit of 1,000
  /// requests in 15 minutes, and 1,200 photos take about an hour.
  @visibleForTesting
  static Duration photoRunGap = const Duration(seconds: 15);

  AppDatabase? _db;

  /// Must be called once with the app's database instance.
  void setDatabase(AppDatabase db) {
    _db = db;
    _photoRun?.cancel();
    _morePhotos = false;
    _photosStuck = false;
    _filesChecked = false;
    _trashCleaned = false;
    _refusedAgain = false;
    SyncJournal.viewWrites = 0;
    _applyingUntil = null;
    _tableSub?.cancel();
    PantryService.onLocalChange = () => _localChanges.add(const {'pantry'});
    _tableSub = db
        .tableUpdates(TableUpdateQuery.onAllTables([
          db.cookbooks, db.recipes, db.ingredients, db.steps, db.recipeTags, db.recipeLinks,
          db.categories, db.customCategories, db.customCourses, db.tags, db.mealPlans,
          db.shoppingLists, db.shoppingListItems, db.shoppingCategories, db.userDocs,
        ]))
        .listen((updates) {
      // Opening a recipe only notes when: nothing to send right away.
      if (SyncJournal.viewWrites > 0 && updates.every((u) => u.table == db.recipes.actualTableName)) {
        SyncJournal.viewWrites--;
        return;
      }
      // Our own writes while applying a pull aren't local edits.
      if (_applyingUntil != null && DateTime.now().isBefore(_applyingUntil!)) return;
      _localChanges.add(updates.map((u) => u.table).toSet());
    });
  }

  StreamSubscription<Set<TableUpdate>>? _tableSub;
  DateTime? _applyingUntil;
  final _localChanges = StreamController<Set<String>>.broadcast();

  /// Fires (with the table names) when the user changes synced data, so the
  /// app can push shortly after an edit instead of waiting for a timer.
  Stream<Set<String>> get localChanges => _localChanges.stream;

  /// Run [body] — writes that came from a server — without them counting as
  /// local edits (no journal entries, no change notification).
  Future<T> runAsRemote<T>(Future<T> Function() body) async {
    _applyingUntil = DateTime.now().add(const Duration(days: 1));
    try {
      return await SyncJournal.applyingRemote(body);
    } finally {
      _applyingUntil = DateTime.now().add(const Duration(milliseconds: 800));
    }
  }

  final _rekeys = StreamController<SyncRekey>.broadcast();

  /// Emits whenever a local row is moved to a new id, so UI state holding the
  /// old id (selected cookbook, current shopping list…) can follow it.
  Stream<SyncRekey> get rekeys => _rekeys.stream;

  // ── Run coordination ──
  //
  // One sync at a time. A request that arrives mid-sync doesn't piggy-back on
  // the running one (which collected its data before the caller's edit); it
  // queues exactly one follow-up run that every waiting caller shares.

  Future<SyncResult>? _active;
  Future<SyncResult>? _queued;
  bool _queuedFull = false;

  bool get isSyncing => _active != null;

  /// Completes when no sync is running any more.
  Future<void> idle() async {
    _photoRun?.cancel();
    while (_active != null) {
      try {
        await _active;
      } catch (_) {}
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// How the parts of the last syncs that fail on their own went.
  final health = ValueNotifier<SyncHealth>(const SyncHealth());

  /// Whether this session already asked the server to verify purchases.
  bool _purchaseVerified = false;

  /// Reset in-memory session state on sign-out, account switch, or device wipe.
  void reset() {
    _purchaseVerified = false;
    _photoRefused.clear();
    _photoMissing.clear();
    _photoRun?.cancel();
    _photoRun = null;
    _morePhotos = false;
    _photosStuck = false;
    _filesChecked = false;
    _trashCleaned = false;
    _refusedAgain = false;
    health.value = const SyncHealth();
  }

  /// Kept for existing callers; the journal now tracks pending changes.
  void markPendingChanges() {}

  // ── Cursors (per-account) ──

  String _key(String prefix, [String? userId]) {
    final uid = userId ?? _auth.currentUser?.id;
    return uid != null ? '${prefix}_$uid' : prefix;
  }

  Future<DateTime?> getLastSyncAt([String? userId]) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _key(_lastSyncKeyPrefix, userId);
    var iso = prefs.getString(key);
    // Migrate from the legacy single key if the per-user key doesn't exist.
    if (iso == null && _auth.currentUser != null) {
      iso = prefs.getString(_legacyLastSyncKey);
      if (iso != null && key != _legacyLastSyncKey) {
        await prefs.setString(key, iso);
        await prefs.remove(_legacyLastSyncKey);
      }
    }
    return iso != null ? DateTime.tryParse(iso) : null;
  }

  Future<void> _saveDate(String prefix, String userId, DateTime dt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(prefix, userId), dt.toUtc().toIso8601String());
  }

  Future<DateTime?> _readDate(String prefix, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString(_key(prefix, userId));
    return iso != null ? DateTime.tryParse(iso) : null;
  }

  /// Until when this device knows all there is on the server, by its own
  /// clock. Null when it never synced.
  Future<DateTime?> syncedUntil(String userId) async {
    final pushed = await _readDate(_pushMarkPrefix, userId);
    var pulled = await _readDate(_lastSyncKeyPrefix, userId);
    final offset = (await SharedPreferences.getInstance()).getInt(_key(_clockPrefix, userId));
    pulled = pulled?.subtract(Duration(milliseconds: offset ?? 0));
    if (pushed == null || pulled == null) return null;
    return pushed.isAfter(pulled) ? pushed : pulled;
  }

  /// Forget sync state for the current user (account switch / local reset), or
  /// for [forUser]. The next sync pushes everything local and pulls
  /// everything remote. [keepJournal]: what was not sent yet still is.
  Future<void> clearLastSyncAt({String? forUser, bool keepJournal = false}) async {
    final prefs = await SharedPreferences.getInstance();
    for (final prefix in [_lastSyncKeyPrefix, _pushMarkPrefix, _familyCursorPrefix, _protocolPrefix, _collabMarkPrefix,
        _clockPrefix, _extrasPrefix, SyncRefusals.prefix]) {
      await prefs.remove(_key(prefix, forUser));
    }
    await prefs.remove(_legacyLastSyncKey);
    final userId = forUser ?? _auth.currentUser?.id;
    if (userId != null) await PantrySync.forget(prefs, userId);
    if (_db != null && !keepJournal) await SyncJournal.clear(_db!);
  }

  /// Make the next sync push every row, not only those edited since the last
  /// push. For rows that arrived here dated before that push, such as a
  /// transfer from another device: an ordinary push would never send them.
  /// The pull stays incremental.
  Future<void> pushEverythingNextSync() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pushAllKey, DateTime.now().toUtc().toIso8601String());
  }

  /// Ids the server says belong to someone else's shared resource (a list or
  /// cookbook this user collaborates on). They're never pushed via /sync.
  Future<Map<String, Set<String>>> _foreignIds(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(_foreignPrefix, userId));
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).map((k, v) => MapEntry(k as String, (v as List).cast<String>().toSet()));
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveForeignIds(String userId, Map<String, Set<String>> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(_foreignPrefix, userId), jsonEncode(ids.map((k, v) => MapEntry(k, v.toList()))));
  }

  /// The cookbooks and shopping lists on this device that someone else
  /// shares with this account: theirs, not this account's, wherever they
  /// go (a transfer leaves them out; they reach a new device through the
  /// share).
  Future<({Set<String> cookbooks, Set<String> lists})> sharedWithMe(AppDatabase db) async {
    final userId = _auth.currentUser?.id;
    final foreign = userId == null ? <String, Set<String>>{} : await _foreignIds(userId);
    final collab = CollabService.instance;
    final cookbooks = <String>{
      ...?foreign['cookbooks'],
      ...collab.collabCookbookIds,
      ...await (db.selectOnly(db.cookbooks)
            ..addColumns([db.cookbooks.id])
            ..where(db.cookbooks.sharedOwnerId.isNotNull()))
          .map((row) => row.read(db.cookbooks.id)!)
          .get(),
    };
    final lists = <String>{
      ...?foreign['shoppingLists'],
      for (final id in collab.collabListIds)
        if (collab.permissionFor(id) != 'full') id,
    };
    return (cookbooks: cookbooks, lists: lists);
  }

  /// Purge ALL synced data from the server for the current user.
  ///
  /// Called when user chooses "Delete All Data" in settings.
  /// Deletes server-side recipes, cookbooks, planner, shopping, etc.
  /// without deleting the user's account.
  Future<bool> purgeCloudData() async {
    if (!_auth.isSignedIn) return false;
    try {
      final response = await _auth.delete('/v1/sync/data');
      if (response.statusCode == 200 || response.statusCode == 204) {
        await clearLastSyncAt();
        return true;
      }
      debugPrint('[Sync] Purge cloud data failed: ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('[Sync] Purge cloud data error: $e');
      return false;
    }
  }

  // ════════════════════════════════════════════
  //  CORE SYNC
  // ════════════════════════════════════════════

  /// Run a bidirectional sync. With [fullSync] everything local is pushed and
  /// everything remote pulled (safe at any time — the server resolves it).
  Future<SyncResult> sync({bool fullSync = false}) {
    if (_active == null) return _start(fullSync);
    _queuedFull |= fullSync;
    return _queued ??= _active!.then((_) {
      final full = _queuedFull;
      _queued = null;
      _queuedFull = false;
      return _start(full);
    });
  }

  /// Pull-only entry point kept for existing callers; a full bidirectional
  /// sync is just as cheap now and never loses local edits.
  Future<SyncResult> pullOnly() => sync();

  /// Whether refused rows were sent again since the app started. The server
  /// may take today what it refused yesterday.
  bool _refusedAgain = false;

  /// What the server refuses, for the Sync status page. Rows deleted since
  /// are dropped from the list.
  Future<List<SyncRefusal>> refusals() async {
    final db = _db;
    final userId = _auth.currentUser?.id;
    if (db == null || userId == null) return const [];
    final refused = await SyncRefusals.of(userId);
    final ids = refused.idsOf(SyncJournal.recipes);
    if (ids.isNotEmpty) {
      final here = (await (db.selectOnly(db.recipes)
                ..addColumns([db.recipes.id])
                ..where(db.recipes.id.isIn(ids)))
              .map((r) => r.read(db.recipes.id)!)
              .get())
          .toSet();
      await refused.forget(SyncJournal.recipes, ids.difference(here));
    }
    return [for (final r in refused.all) if (r.visible) r];
  }

  /// "Sync now" on the status page: refused rows and photos are tried again.
  Future<SyncResult> syncNow() {
    _refusedAgain = false;
    _photoRefused.clear();
    return sync();
  }

  Future<SyncResult> _start(bool fullSync) {
    final run = _syncOnce(fullSync).whenComplete(() => _active = null);
    _active = run;
    return run;
  }

  Future<SyncResult> _syncOnce(bool fullSync) async {
    if (_db == null) return const SyncResult.failure('Database not initialized');
    if (!_auth.isSignedIn) return const SyncResult.failure('Not signed in');
    final userId = _auth.currentUser!.id;

    SyncResult own;
    try {
      own = await _syncOwnData(userId, fullSync);
    } catch (e) {
      own = _failureFrom(e);
    }

    var health = this.health.value;

    // The pantry is one small document of its own, not table rows. A family
    // pantry syncs on the family plan, without Premium of one's own.
    if ((own.success || await PantrySync.usesFamilyPantry(userId)) && _auth.currentUser?.id == userId) {
      var pantryOk = false;
      try {
        pantryOk = await PantrySync.forAuth(_auth).run(userId);
      } catch (e) {
        debugPrint('[Sync] Pantry sync failed (non-fatal): $e');
      }
      health = SyncHealth(
          sharedPushFailed: health.sharedPushFailed, sharedPullFailed: health.sharedPullFailed, pantryFailed: !pantryOk);
    }

    // Shared cookbooks / lists work on every tier and don't depend on the
    // premium push succeeding.
    var sharedPulled = 0;
    if (_auth.currentUser?.id == userId) {
      final collabStart = DateTime.now();
      var pushed = false;
      try {
        pushed = await _pushDirtyCookbookRecipes(userId, collabStart);
      } catch (e) {
        debugPrint('[Sync] Cookbook collab push failed (non-fatal): $e');
      }
      final fromScratch = _sharedFromScratch;
      _sharedFromScratch = false;
      int? pulled;
      try {
        pulled = await _pullFamilyShared(userId, inflightAfter: collabStart, fromScratch: fromScratch);
        sharedPulled = pulled ?? 0;
      } catch (e) {
        if (fromScratch) _sharedFromScratch = true;
        debugPrint('[Sync] Family pull failed (non-fatal): $e');
      }
      // Offline, everything fails and the sync says so itself.
      if (!own.offline) {
        health = SyncHealth(sharedPushFailed: !pushed, sharedPullFailed: pulled == null, pantryFailed: health.pantryFailed);
      }
      try {
        await _downloadCookbookCovers();
      } catch (e) {
        debugPrint('[Sync] Cover download failed (non-fatal): $e');
      }
      try {
        if (await _downloadRecipeImages()) _morePhotos = true;
      } catch (e) {
        debugPrint('[Sync] Recipe image download failed (non-fatal): $e');
      }
    }

    this.health.value = health;

    // Old things leave the trash only once the other devices had their say:
    // a recipe restored elsewhere last week must not be deleted here for good.
    if (own.success && !_trashCleaned && _auth.currentUser?.id == userId) {
      _trashCleaned = true;
      try {
        await _db!.recipeDao.cleanupOldDeletedRecipes();
      } catch (e) {
        debugPrint('[Sync] Trash cleanup failed (non-fatal): $e');
      }
    }

    if (own.success && _morePhotos) {
      _photoRun?.cancel();
      _photoRun = Timer(photoRunGap, () => unawaited(sync()));
    }

    if (!own.success) {
      if (own.notEntitled) {
        // Not a success: the user's own recipes went nowhere. What the shared
        // cookbooks and lists brought is still counted.
        return SyncResult(success: false, pulledCount: sharedPulled, error: own.error, notEntitled: true);
      }
      return own;
    }
    return SyncResult(
      success: true,
      pushedCount: own.pushedCount,
      pulledCount: own.pulledCount + sharedPulled,
      syncedAt: own.syncedAt,
    );
  }

  bool _trashCleaned = false;

  /// Cookbooks marked as someone else's although the owner is this account
  /// (joined under another account on the same device). They sync again.
  Future<bool> _reclaimOwnCookbooks(AppDatabase db, String userId) async {
    final mine = await (db.update(db.cookbooks)..where((c) => c.sharedOwnerId.equals(userId)))
        .write(CookbooksCompanion(sharedOwnerId: const Value(null), updatedAt: Value(DateTime.now())));
    return mine > 0;
  }

  Future<SyncResult> _syncOwnData(String userId, bool fullSync, {int depth = 0}) async {
    final db = _db!;
    final prefs = await SharedPreferences.getInstance();
    final reclaimed = await _reclaimOwnCookbooks(db, userId);
    // A row that is here again wins over the record of its deletion.
    await SyncJournal.reviveLiving(db);

    // First run of this protocol: push everything once. That repairs rows
    // older builds never managed to send (new cookbooks, checked items,
    // planner edits, renamed tags…).
    final upgraded = prefs.getBool(_key(_protocolPrefix, userId)) ?? false;
    final full = fullSync || !upgraded;
    final pullCursor = full ? null : await getLastSyncAt(userId);
    final pushAllAsked = prefs.getString(_pushAllKey);
    var pushMark =
        full || reclaimed || pushAllAsked != null ? null : await _readDate(_pushMarkPrefix, userId);
    // The clock was set back since: edits made now are dated before the mark.
    if (pushMark != null && pushMark.isAfter(DateTime.now())) pushMark = null;
    final extrasSent = prefs.getBool(_key(_extrasPrefix, userId)) ?? false;
    final refusals = await SyncRefusals.of(userId);
    final again = _refusedAgain ? const <String, Set<String>>{} : {
      for (final entity in [SyncJournal.recipes, SyncJournal.cookbooks]) entity: refusals.idsOf(entity),
    };

    _morePhotos = await _backfillImageUploads();

    final collectStart = DateTime.now();
    final foreign = await _foreignIds(userId);
    final local = await _collectLocalData(pushMark?.subtract(_pushOverlap), foreign, again: again);
    final docs = await _docsToPush(extrasSent ? pushMark?.subtract(_pushOverlap) : null);
    final deletions = await SyncJournal.pendingDeletions(db);

    final requests = _chunk(local, deletions, docs);
    final pushed = <String, Set<String>>{};
    for (final entry in local.entries) {
      if (entry.value is List) {
        pushed[entry.key] = {for (final r in entry.value as List) (r as Map)['id'] as String};
      }
    }
    final pushedCount = pushed.values.fold<int>(0, (n, s) => n + s.length) + deletions.length;
    debugPrint('[Sync] Pushing $pushedCount change(s) in ${requests.length} request(s) '
        '(${full ? 'full' : 'since ${pushMark?.toIso8601String()}'})');

    final conflicts = <String, Set<String>>{};
    final stale = <String, Set<String>>{};
    final rejected = <SyncRefusal>[];
    final deletedElsewhere = <Map<String, dynamic>>[];
    Map<String, dynamic>? pulled;

    /// Sends one request, without the rows the server cannot read. Null when
    /// it went through, else why the sync ends here.
    Future<SyncResult?> push(Map<String, dynamic> request, {required bool last}) async {
      while (true) {
        Future<http.Response> send() => _auth.post('/v1/sync/push', {
              'lastSyncAt': pullCursor?.toUtc().toIso8601String(),
              'clientTime': DateTime.now().toUtc().toIso8601String(),
              'pull': last,
              ...request,
            }, timeout: _requestTimeout);
        var response = await send();

        if (response.statusCode == 403 && !_purchaseVerified) {
          // Bought in the App Store / Play but the server hasn't heard yet:
          // have it check with RevenueCat, then try once more.
          _purchaseVerified = true;
          final tier = await _auth.verifySubscription();
          if (tier != null && tier != 'free') response = await send();
        }
        if (response.statusCode == 403) {
          return const SyncResult.failure('Cloud Sync is not included in your plan', notEntitled: true);
        }
        if (response.statusCode == 400 || response.statusCode == 413) {
          // An older server turns the whole request down for one bad row. Take
          // that row out, so the rest still syncs.
          final bad = takeOutInvalidRows(response, request);
          if (bad.isNotEmpty) {
            debugPrint('[Sync] Left out ${bad.length} row(s) the server cannot take');
            rejected.addAll(bad.where((r) => r.id.isNotEmpty));
            continue;
          }
          // Too much at once: halve the recipes until it fits.
          final recipes = response.statusCode == 413 ? request['recipes'] as List? ?? const [] : const [];
          if (recipes.length > 1) {
            final half = recipes.length ~/ 2;
            const later = {'mealPlans', 'shoppingLists', 'shoppingListItems'};
            final failed = await push({
              for (final e in request.entries) if (!later.contains(e.key)) e.key: e.value,
              'recipes': recipes.sublist(0, half),
            }, last: false);
            if (failed != null) return failed;
            request = {
              for (final e in request.entries) if (later.contains(e.key)) e.key: e.value,
              'recipes': recipes.sublist(half),
            };
            continue;
          }
          if (recipes.length == 1) {
            rejected.add(SyncRefusal(
                entity: SyncJournal.recipes, id: (recipes.single as Map)['id'] as String, reason: 'too_large'));
            request = {...request, 'recipes': const <Object>[]};
            continue;
          }
        }
        if (response.statusCode != 200) {
          final msg = _parseError(response);
          debugPrint('[Sync] Push failed: ${response.statusCode} $msg');
          return SyncResult.failure('Sync failed: $msg');
        }
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        _mergeIdMap(conflicts, body['conflicts']);
        _mergeIdMap(stale, body['stale']);
        rejected.addAll(((body['rejected'] as List?) ?? const []).map(SyncRefusal.fromJson).nonNulls);
        deletedElsewhere.addAll(((body['deletedElsewhere'] as List?) ?? const []).cast<Map<String, dynamic>>());
        if (last) pulled = body;
        return null;
      }
    }

    for (var i = 0; i < requests.length; i++) {
      final failed = await push(requests[i], last: i == requests.length - 1);
      if (failed != null) return failed;
    }
    await refusals.update(pushed, rejected);
    _refusedAgain = true;

    // Never apply a pulled row as if it were news when it's just our own push
    // coming back — unless the server kept its own newer copy (stale).
    final echo = <String, Set<String>>{
      for (final e in pushed.entries) e.key: e.value.difference(stale[e.key] ?? const {}),
    };
    // A refused row exists only here: the server's older copy must not
    // replace it.
    for (final row in refusals.all) {
      (echo[row.entity] ??= {}).add(row.id);
    }
    if (pulled != null && !extrasSent) pulled = {...pulled!, _keepExtras: true};

    var pulledCount = 0;
    if (pulled != null) {
      pulledCount += await _applyServerData(pulled!, skip: echo, inflightAfter: collectStart);
      // Page through the rest of a large pull.
      var page = pulled!;
      var guard = 0;
      while (page['more'] == true && page['pageToken'] is String && guard++ < 200) {
        final token = Uri.encodeQueryComponent(page['pageToken'] as String);
        final r = await _auth.get('/v1/sync/pull?pageToken=$token', timeout: _requestTimeout);
        if (r.statusCode != 200) {
          return SyncResult.failure('Sync failed: ${_parseError(r)}');
        }
        page = {...jsonDecode(r.body) as Map<String, dynamic>, if (!extrasSent) _keepExtras: true};
        pulledCount += await _applyServerData(page, skip: echo, inflightAfter: collectStart);
      }
      pulled = {...pulled!, 'cursor': page['cursor'] ?? page['syncedAt']};
    }

    if (deletedElsewhere.isNotEmpty) {
      await _applyDeletions(deletedElsewhere);
    }
    if (rejected.isNotEmpty) await _retryRejected(rejected);
    await _resendWaitingMeals(refusals.all, pushed[SyncJournal.recipes] ?? const {});

    if (_auth.currentUser?.id != userId) {
      debugPrint('[Sync] Account switched during sync — discarding cursors');
      return const SyncResult.failure('Account changed during sync');
    }

    // How far the two clocks are apart. When this one was set back since the
    // last sync, edits made in between are dated before the push mark and
    // were passed over: send everything once.
    final serverNow = DateTime.tryParse('${pulled?['serverTime']}');
    if (serverNow != null) {
      final offset = serverNow.difference(DateTime.now()).inMilliseconds;
      final before = prefs.getInt(_key(_clockPrefix, userId));
      if (before != null && offset - before > 10000 && pushMark != null) await pushEverythingNextSync();
      await prefs.setInt(_key(_clockPrefix, userId), offset);
    }

    final cursorRaw = (pulled?['cursor'] ?? pulled?['syncedAt']) as String?;
    final cursor = cursorRaw != null ? DateTime.tryParse(cursorRaw) : null;
    if (cursor != null) await _saveDate(_lastSyncKeyPrefix, userId, cursor);
    await _saveDate(_pushMarkPrefix, userId, collectStart);
    await SyncJournal.acknowledge(
      db,
      collectStart,
      sharedLists: CollabService.instance.collabListIds,
      sharedSentUntil: await CollabService.instance.deletionsSentUntil(),
    );
    await prefs.setBool(_key(_protocolPrefix, userId), true);
    // Done, unless it was asked for again while this push was on its way.
    if (pushAllAsked != null && prefs.getString(_pushAllKey) == pushAllAsked) await prefs.remove(_pushAllKey);

    var once = false; // push once more, right away
    // Ids that turned out to belong to another account.
    final nonEmpty = {for (final e in conflicts.entries) if (e.value.isNotEmpty) e.key: e.value};
    if (nonEmpty.isNotEmpty) {
      final moved = await _resolveConflicts(userId, nonEmpty, foreign);
      if (moved > 0) debugPrint('[Sync] Re-keyed $moved row(s) that collided with another account; pushing again');
      once = moved > 0;
    }
    // The first sync with a server that keeps recipe extras: the ones made
    // while it did not are here only.
    if (!extrasSent && pulled?['userDocs'] is List) {
      await prefs.setBool(_key(_extrasPrefix, userId), true);
      if (!full && await _resendExtras(db)) once = true;
    }
    if (once || (prefs.containsKey(_pushAllKey) && depth == 0)) {
      if (depth < 2) {
        final again = await _syncOwnData(userId, false, depth: depth + 1);
        if (again.success) {
          return SyncResult(
            success: true,
            pushedCount: pushedCount + again.pushedCount,
            pulledCount: pulledCount + again.pulledCount,
            syncedAt: again.syncedAt,
          );
        }
      }
    }

    debugPrint('[Sync] Done: pushed $pushedCount, pulled $pulledCount');
    return SyncResult(success: true, pushedCount: pushedCount, pulledCount: pulledCount, syncedAt: cursor);
  }

  /// Split a push so no single request carries more than [_recipesPerRequest]
  /// recipes. Parents go first (cookbooks, tags… with the first batch) and
  /// rows that reference recipes (meal plans, shopping items) go last, so the
  /// server has every recipe they point at by the time it sees them.
  List<Map<String, dynamic>> _chunk(
      Map<String, dynamic> local, List<JournalEntry> deletions, List<Map<String, dynamic>> docs) {
    final recipes = (local['recipes'] as List).cast<Map<String, dynamic>>();
    final head = <String, dynamic>{
      for (final k in ['cookbooks', 'categories', 'customCategories', 'customCourses', 'tags', 'shoppingCategories'])
        k: local[k],
      'deletions': [
        for (final d in deletions) {'entity': d.entity, 'id': d.id, 'deletedAt': _iso(d.at)},
      ],
      if (docs.isNotEmpty) 'userDocs': docs,
    };
    final tail = <String, dynamic>{
      for (final k in ['mealPlans', 'shoppingLists', 'shoppingListItems']) k: local[k],
    };
    final batches = <List<Map<String, dynamic>>>[];
    for (var i = 0; i < recipes.length; i += _recipesPerRequest) {
      batches.add(recipes.sublist(i, (i + _recipesPerRequest).clamp(0, recipes.length)));
    }
    if (batches.isEmpty) batches.add(const []);
    return [
      for (var i = 0; i < batches.length; i++)
        {
          if (i == 0) ...head,
          'recipes': batches[i],
          if (i == batches.length - 1) ...tail,
        },
    ];
  }

  /// Marks a pull whose missing extras say nothing (see [_extrasPrefix]).
  static const _keepExtras = 'keepLocalExtras';

  /// Personal documents changed since [since]; all of them with null.
  Future<List<Map<String, dynamic>>> _docsToPush(DateTime? since) async {
    final db = _db!;
    final rows = await (db.select(db.userDocs)
          ..where((d) => since == null ? const Constant(true) : d.updatedAt.isBiggerThanValue(since)))
        .get();
    return [for (final d in rows) {'key': d.key, 'json': d.json}];
  }

  /// Makes the recipes with extras count as edited. Whether there were any.
  Future<bool> _resendExtras(AppDatabase db) async {
    final now = DateTime.now().add(const Duration(seconds: 1));
    final rows = await (db.update(db.recipes)
          ..where((r) =>
              r.extrasJson.isNotNull() &
              r.cookbookId.isNotInQuery(db.selectOnly(db.cookbooks)
                ..addColumns([db.cookbooks.id])
                ..where(db.cookbooks.sharedOwnerId.isNotNull()))))
        .write(RecipesCompanion(updatedAt: Value(now)));
    return rows > 0;
  }

  /// Merges personal documents entry by entry; what this device alone has
  /// goes up with the next push.
  Future<int> _mergeUserDocs(dynamic data, _ApplyCtx ctx) async {
    final db = _db!;
    var n = 0;
    for (final d in _rows(data)) {
      final key = d['key'];
      if (key is! String || d['json'] is! String) continue;
      final here = await db.userDocsDao.getItems(key, withDeleted: true);
      final incoming = UserDocItems.decode(d['json'] as String);
      final merged = UserDocItems.merge(here, incoming);
      String same(List<UserDocItem> items) =>
          UserDocItems.encode([...items]..sort((a, b) => a.id.compareTo(b.id)));
      if (same(merged) == same(here)) continue;
      await db.into(db.userDocs).insertOnConflictUpdate(UserDocsCompanion.insert(
            key: key,
            json: UserDocItems.encode(merged),
            updatedAt: Value(same(merged) == same(incoming) ? ctx.clampAt : DateTime.now()),
          ));
      n++;
    }
    return n;
  }

  static void _mergeIdMap(Map<String, Set<String>> into, dynamic raw) {
    if (raw is! Map) return;
    raw.forEach((k, v) {
      if (v is List && v.isNotEmpty) into.putIfAbsent(k as String, () => {}).addAll(v.cast<String>());
    });
  }

  /// Cursor for the family (shared-with-me) pull, kept separately so a failed
  /// pull is retried from the same point instead of silently skipped.
  /// How many rows it brought; null when it could not be fetched.
  Future<int?> _pullFamilyShared(String userId, {DateTime? inflightAfter, bool fromScratch = false}) async {
    final since = fromScratch ? null : await _readDate(_familyCursorPrefix, userId);
    final requestedAt = DateTime.now().toUtc();
    final familyData = await FamilyService.instance.getSharedContent(
      // A little overlap: this cursor comes from the device clock when the
      // server doesn't report its own time.
      since: since?.subtract(const Duration(minutes: 2)),
    );
    if (familyData == null) {
      if (fromScratch) _sharedFromScratch = true; // tried again next sync
      return null;
    }
    final pulled = await _applyServerData(
      familyData,
      sharedOwners: _extractSharedCookbookOwners(familyData),
      skipRecipeIds: CollabService.instance.dirtyCookbookRecipeIds,
      inflightAfter: inflightAfter,
    );
    CollabService.instance.setCookbookAccess(_extractCookbookShares(familyData));
    // Lists shared with me belong to their owner: never push them via /sync.
    final sharedLists = {
      for (final s in ((familyData['shares'] as List?) ?? const []).whereType<Map>())
        if (s['resourceType'] == 'shopping_list' && s['resourceId'] is String) s['resourceId'] as String,
    };
    if (sharedLists.isNotEmpty) {
      final foreign = await _foreignIds(userId);
      final known = foreign.putIfAbsent('shoppingLists', () => {});
      if (!known.containsAll(sharedLists)) {
        known.addAll(sharedLists);
        await _saveForeignIds(userId, foreign);
      }
    }
    final serverTime = DateTime.tryParse((familyData['serverTime'] as String?) ?? '');
    if (_auth.currentUser?.id == userId) {
      await _saveDate(_familyCursorPrefix, userId, serverTime ?? requestedAt);
    }
    if (pulled > 0) debugPrint('[Sync] Pulled $pulled shared family entities');
    return pulled;
  }

  SyncResult _failureFrom(Object e) {
    final msg = e.toString();
    final isNetwork = msg.contains('SocketException') ||
        msg.contains('Failed to fetch') ||
        msg.contains('NetworkError') ||
        msg.contains('TimeoutException') ||
        msg.contains('ClientException') ||
        msg.contains('Connection refused') ||
        msg.contains('Connection reset');
    if (isNetwork) return const SyncResult.failure('No internet connection', offline: true);
    debugPrint('[Sync] Error: $e');
    return SyncResult.failure('Sync failed: ${_friendlyError(e)}');
  }

  // ════════════════════════════════════════════
  //  PHOTOS
  // ════════════════════════════════════════════

  /// Recipes whose photo did not go up the last time it was sent. They wait
  /// at the back of the queue, so a photo the server will never take cannot
  /// keep every other one waiting behind it.
  final _photoRefused = <String>{};

  /// Photos were still waiting when the last run had sent its share.
  bool _morePhotos = false;

  /// The server turned down the last photo sent, so photos are not reaching
  /// the other devices. Clears when a photo goes up. A photo that could not be
  /// sent (offline) leaves it as it was.
  bool get photosStuck => _photosStuck;
  bool _photosStuck = false;

  /// The next run while photos are going up.
  Timer? _photoRun;

  /// Upload local photos that never reached the cloud (imports, duplicates,
  /// community saves, failed uploads) so other devices get them. A few per run
  /// keeps each sync quick; the rest follow in runs of their own, one after
  /// the other, so a restored library does not take all day.
  ///
  /// Returns whether more are waiting. It says no after a refusal: offline,
  /// over quota or rate limited, those wait for the next regular sync.
  Future<bool> _backfillImageUploads({int limit = 6}) async {
    if (!supportsLocalFileSystem) return false;
    final queue = await _photoQueue(_db!);
    final candidates = [
      ...queue.where((photo) => !_photoRefused.contains(photo.key)),
      ...queue.where((photo) => _photoRefused.contains(photo.key)),
    ];
    var uploaded = 0;
    var more = false;
    for (final photo in candidates) {
      if (!photo.isHere) continue;
      if (uploaded >= limit) {
        more = true;
        break;
      }
      final result = await ImageService.instance.uploadFile(File(photo.path));
      if (result == null) {
        // Offline, over quota, or a photo the server will not take: try
        // again next sync, with the others ahead of this one.
        _photoRefused.add(photo.key);
        if (ImageService.instance.lastUploadRefused) _photosStuck = true;
        break;
      }
      _photoRefused.remove(photo.key);
      _photosStuck = false;
      await photo.uploaded(result.path);
      uploaded++;
    }
    if (uploaded > 0) debugPrint('[Sync] Uploaded $uploaded photo(s) for sync');
    return more;
  }

  /// How many photos are on this device only.
  Future<int> photosWaiting() async {
    final db = _db;
    if (db == null || !supportsLocalFileSystem) return 0;
    return (await _photoQueue(db)).where((photo) => photo.isHere).length;
  }

  /// The photos with no cloud copy, in the order they go up.
  Future<List<_PhotoWaiting>> _photoQueue(AppDatabase db) async {
    final recipes = db.recipes;
    // Covers first: there are few of them, and they show on every cookbook tile.
    // A cover of a cookbook shared with this account is its owner's to send.
    final covers = await (db.select(db.cookbooks)
          ..where((c) =>
              c.imageServerPath.isNull() & c.imagePath.isNotNull() & c.deletedAt.isNull() & c.sharedOwnerId.isNull()))
        .get();
    // Every recipe still waiting, newest first: one whose file is gone from
    // the device is passed over below, and a fixed window of the oldest would
    // end on such recipes for good. Three columns keep a long list light.
    final waiting = await (db.selectOnly(recipes)
          ..addColumns([recipes.id, recipes.cookbookId, recipes.imagePath])
          ..where(recipes.imageServerPath.isNull() & recipes.imagePath.isNotNull() & recipes.deletedAt.isNull())
          ..orderBy([OrderingTerm.desc(recipes.createdAt), OrderingTerm.desc(recipes.rowId)]))
        .get();
    // Step photos last. A restore, a transfer or a duplicate brings them as
    // files with no cloud copy, and they never reached the other devices.
    final steps = db.steps;
    final waitingSteps = await (db.selectOnly(steps).join([
      innerJoin(recipes, recipes.id.equalsExp(steps.recipeId), useColumns: false),
    ])
          ..addColumns([steps.id, steps.recipeId, steps.imagePath, recipes.cookbookId])
          ..where(steps.imageServerPath.isNull() & steps.imagePath.isNotNull() & recipes.deletedAt.isNull())
          ..orderBy([OrderingTerm.desc(recipes.createdAt), OrderingTerm.asc(steps.sortOrder)]))
        .get();
    Future<void> sendRecipeAgain(String recipeId, String cookbookId) async {
      // A recipe in a shared cookbook goes out through the collab push. Until
      // that push lands the pull must leave it alone: the server's copy is the
      // older one, has no photo, and would take this one's photo away.
      if (CollabService.instance.canEditCookbook(cookbookId)) {
        await CollabService.instance.markRecipeDirty(recipeId);
      }
    }

    // Further photos of a recipe live in one column of it.
    final withExtras = await (db.selectOnly(recipes)
          ..addColumns([recipes.id, recipes.cookbookId, recipes.extrasJson])
          ..where(recipes.extrasJson.like('%"photos"%') & recipes.deletedAt.isNull())
          ..orderBy([OrderingTerm.desc(recipes.createdAt)]))
        .get();

    final queue = <_PhotoWaiting>[
      for (final cb in covers)
        _PhotoWaiting('cookbook:${cb.id}', cb.imagePath!, (serverPath) async {
          await (db.update(db.cookbooks)..where((t) => t.id.equals(cb.id))).write(CookbooksCompanion(
            imageServerPath: Value(serverPath),
            updatedAt: Value(DateTime.now()),
          ));
        }),
      for (final row in waiting)
        _PhotoWaiting(row.read(recipes.id)!, row.read(recipes.imagePath)!, (serverPath) async {
          final id = row.read(recipes.id)!;
          await (db.update(recipes)..where((t) => t.id.equals(id))).write(RecipesCompanion(
            imageServerPath: Value(serverPath),
            updatedAt: Value(DateTime.now()),
          ));
          await sendRecipeAgain(id, row.read(recipes.cookbookId)!);
        }),
      for (final row in waitingSteps)
        _PhotoWaiting('step:${row.read(steps.id)}', row.read(steps.imagePath)!, (serverPath) async {
          final recipeId = row.read(steps.recipeId)!;
          await (db.update(steps)..where((t) => t.id.equals(row.read(steps.id)!)))
              .write(StepsCompanion(imageServerPath: Value(serverPath)));
          // Steps go out with their recipe.
          await (db.update(recipes)..where((t) => t.id.equals(recipeId)))
              .write(RecipesCompanion(updatedAt: Value(DateTime.now())));
          await sendRecipeAgain(recipeId, row.read(recipes.cookbookId)!);
        }),
      for (final row in withExtras)
        for (final extra in RecipeExtras.parse(row.read(recipes.extrasJson)).photos)
          if (RecipePhotos.isWaiting(extra))
            _PhotoWaiting('extra:${row.read(recipes.id)}:${extra.id}', extra.path!, (serverPath) async {
              final id = row.read(recipes.id)!;
              await _updateExtraPhoto(db, id, extra.id, serverPath: serverPath, edited: true);
              await sendRecipeAgain(id, row.read(recipes.cookbookId)!);
            }),
    ];
    return queue;
  }

  /// Fetch covers that came from another device, so that the cookbook tiles
  /// can show them as they show any other cover, also offline. A cover that
  /// cannot be fetched is tried again next sync.
  Future<void> _downloadCookbookCovers({int limit = 12}) async {
    if (!supportsLocalFileSystem) return;
    final db = _db!;
    final waiting = await (db.select(db.cookbooks)
          ..where((c) => c.imageServerPath.isNotNull() & c.deletedAt.isNull()))
        .get();
    var fetched = 0;
    for (final cb in waiting) {
      if (fetched >= limit) break;
      final path = cb.imagePath;
      final cloud = cb.imageServerPath!;
      final hasFile = path != null &&
          !ImageService.isServerPath(path) &&
          !path.startsWith('http') &&
          localFileExists(path);
      if (hasFile || !ImageService.isServerPath(cloud)) continue;
      final url = await ImageService.instance.getImageUrl(cloud);
      if (url == null) continue;
      final local = await ImageService.instance.downloadAndSaveImage(url, 'cover_${cloud.split('/').last}');
      if (local == null) continue;
      await runAsRemote(() => (db.update(db.cookbooks)..where((t) => t.id.equals(cb.id)))
          .write(CookbooksCompanion(imagePath: Value(local))));
      fetched++;
    }
  }

  /// Changes one further photo of a recipe, as it is stored now.
  Future<void> _updateExtraPhoto(AppDatabase db, String recipeId, String photoId,
          {String? path, String? serverPath, bool edited = false}) =>
      db.transaction(() async {
        final recipe = await (db.select(db.recipes)..where((r) => r.id.equals(recipeId))).getSingleOrNull();
        if (recipe == null) return;
        final extras = RecipeExtras.parse(recipe.extrasJson);
        await (db.update(db.recipes)..where((r) => r.id.equals(recipeId))).write(RecipesCompanion(
          extrasJson: Value(extras.copyWith(photos: [
            for (final p in extras.photos)
              p.id == photoId ? RecipePhoto(id: p.id, path: path ?? p.path, serverPath: serverPath ?? p.serverPath) : p,
          ]).encode()),
          updatedAt: edited ? Value(DateTime.now()) : const Value.absent(),
        ));
      });

  /// Whether the photo files of this library were looked for since the start.
  bool _filesChecked = false;

  /// Photos whose file has gone from the device (cleared by the system, moved
  /// away) go back to their cloud copy, so the download below fetches them.
  /// Looks at every file, hence once per start and off the UI thread.
  Future<void> _forgetLostFiles(AppDatabase db) async {
    if (_filesChecked) return;
    _filesChecked = true;
    for (final (table, info) in <(String, TableInfo<Table, dynamic>)>[('recipes', db.recipes), ('steps', db.steps)]) {
      final rows = await db
          .customSelect('SELECT id, image_path AS path FROM $table WHERE image_server_path IS NOT NULL '
              "AND image_path IS NOT NULL AND image_path <> image_server_path AND image_path NOT LIKE 'http%'")
          .get();
      if (rows.isEmpty) continue;
      final here = await compute(_filesHere, [for (final r in rows) r.read<String>('path')]);
      final lost = [for (final (i, r) in rows.indexed) if (!here[i]) r.read<String>('id')];
      if (lost.isEmpty) continue;
      await runAsRemote(() => db.transaction(() async {
            for (final id in lost) {
              await db.customUpdate('UPDATE $table SET image_path = image_server_path WHERE id = ?',
                  variables: [Variable.withString(id)], updates: <TableInfo<Table, dynamic>>{info});
            }
          }));
    }
  }

  final _photoMissing = <String>{};

  static List<bool> _filesHere(List<String> paths) => [for (final path in paths) localFileExists(path)];

  /// Fetch photos of recipes, steps and further photos that came from another
  /// device, saving them locally so scrolling and offline viewing use local
  /// files with zero server lookups. Only rows without a file are read.
  /// Resolves presigned URLs in one batch request (up to [limit] per sync) and
  /// returns true when more photos remain for the next background pass.
  Future<bool> _downloadRecipeImages({int limit = 60}) async {
    if (!supportsLocalFileSystem) return false;
    final db = _db!;
    await _forgetLostFiles(db);
    const missing = "image_server_path IS NOT NULL AND (image_path IS NULL OR image_path = '' "
        "OR image_path = image_server_path OR image_path LIKE 'http%')";
    Future<void> store(TableInfo<Table, dynamic> table, String id, String local) => db.customUpdate(
        'UPDATE ${table.actualTableName} SET image_path = ? WHERE id = ?',
        variables: [Variable.withString(local), Variable.withString(id)],
        updates: {table});

    final needed = <({String cloud, String name, Future<void> Function(String local) store})>[];
    for (final row in await db
        .customSelect('SELECT id, image_server_path AS cloud FROM recipes WHERE deleted_at IS NULL AND $missing')
        .get()) {
      final id = row.read<String>('id');
      needed.add((cloud: row.read('cloud'), name: 'recipe', store: (local) => store(db.recipes, id, local)));
    }
    for (final row in await db
        .customSelect('SELECT id, image_server_path AS cloud FROM steps WHERE $missing '
            'AND recipe_id IN (SELECT id FROM recipes WHERE deleted_at IS NULL)')
        .get()) {
      final id = row.read<String>('id');
      needed.add((cloud: row.read('cloud'), name: 'step', store: (local) => store(db.steps, id, local)));
    }
    for (final row in await db
        .customSelect('SELECT id, extras_json AS extras FROM recipes WHERE deleted_at IS NULL '
            "AND extras_json LIKE '%\"photos\"%'")
        .get()) {
      final id = row.read<String>('id');
      for (final photo in RecipeExtras.parse(row.read<String>('extras')).photos) {
        final cloud = photo.serverPath;
        if (!isServerPhotoPath(cloud) || RecipePhotos.hasFile(photo)) continue;
        needed.add((cloud: cloud!, name: 'extra', store: (local) => _updateExtraPhoto(db, id, photo.id, path: local)));
      }
    }
    needed.removeWhere((photo) => !isServerPhotoPath(photo.cloud));
    if (needed.isEmpty) return false;
    // Ones that could not be fetched before must not keep the rest waiting.
    needed.sort((a, b) => (_photoMissing.contains(a.cloud) ? 1 : 0) - (_photoMissing.contains(b.cloud) ? 1 : 0));

    final batch = needed.take(limit).toList();
    final hasMore = needed.length > batch.length;
    final urls = await ImageService.instance.getImageUrls([for (final photo in batch) photo.cloud]);
    if (urls.isEmpty) return false;

    var downloaded = 0;
    const concurrency = 4;
    for (var i = 0; i < batch.length; i += concurrency) {
      await Future.wait(batch.skip(i).take(concurrency).map((photo) async {
        final url = urls[photo.cloud];
        final local = url == null
            ? null
            : await ImageService.instance.downloadAndSaveImage(url, '${photo.name}_${photo.cloud.split('/').last}');
        if (local == null) {
          _photoMissing.add(photo.cloud);
          return;
        }
        _photoMissing.remove(photo.cloud);
        await runAsRemote(() => photo.store(local));
        downloaded++;
      }));
    }
    if (downloaded > 0) {
      debugPrint('[Sync] Downloaded $downloaded recipe photo(s) locally${hasMore ? ' (more waiting)' : ''}');
    }
    return hasMore && downloaded > 0;
  }

  /// What a cover from the server becomes here. Like a recipe photo it never
  /// replaces a live local file with the same picture, or with nothing.
  ({String? path, String? server}) _arrivingCover(String? incoming, Cookbook? here) {
    final herePath = here?.imagePath;
    final hereIsRemote = ImageService.isServerPath(herePath) || (herePath?.startsWith('http') ?? false);
    final hereAlive = herePath != null && !hereIsRemote && localFileExists(herePath);
    final isServer = ImageService.isServerPath(incoming);
    // Older versions send the path of the file on the device that has it,
    // which means nothing here. Older data on the server holds the same.
    if (incoming != null && safeIncomingPhoto(incoming) == null) {
      return (path: hereAlive || hereIsRemote ? herePath : null, server: here?.imageServerPath);
    }
    final keep = hereAlive &&
        ((isServer && incoming == here?.imageServerPath) || (incoming == null && here?.imageServerPath == null));
    return (path: keep ? herePath : safeIncomingPhoto(incoming), server: isServer ? incoming : (keep ? here?.imageServerPath : null));
  }

  // ════════════════════════════════════════════
  //  COLLECT LOCAL DATA FOR PUSH
  // ════════════════════════════════════════════

  /// [again]: rows per entity that go whatever their date.
  Future<Map<String, dynamic>> _collectLocalData(DateTime? since, Map<String, Set<String>> foreign,
      {Map<String, Set<String>> again = const {}}) async {
    final db = _db!;
    final changed = since;

    // ── Cookbooks ──
    // sharedOwnerId != null ⇒ pulled in via a share: it belongs to someone
    // else and must never go through this owner-only channel (member edits
    // travel through the collab cookbook push). A null updatedAt (older
    // builds) falls back to createdAt so new cookbooks are always sent.
    final cookbooks = await (db.select(db.cookbooks)
          ..where((cb) {
            var w = cb.sharedOwnerId.isNull();
            if (changed != null) {
              w = w &
                  (cb.updatedAt.isBiggerThanValue(changed) |
                      (cb.updatedAt.isNull() & cb.createdAt.isBiggerThanValue(changed)) |
                      cb.id.isIn(again[SyncJournal.cookbooks] ?? const {}));
            }
            return w;
          }))
        .get();
    // A cookbook I'm a member of is the owner's, also when its row is not
    // here (yet, or any more): its recipes go out through the collab push.
    final foreignCookbooks = {...?foreign['cookbooks'], ...CollabService.instance.collabCookbookIds};

    final sharedCookbookIds = (await (db.selectOnly(db.cookbooks)
              ..addColumns([db.cookbooks.id])
              ..where(db.cookbooks.sharedOwnerId.isNotNull()))
            .map((row) => row.read(db.cookbooks.id)!)
            .get())
        .toSet()
      ..addAll(foreignCookbooks);

    // ── Recipes ──
    var recipes = await (db.select(db.recipes)
          ..where((r) => changed == null
              ? const Constant(true)
              : r.updatedAt.isBiggerThanValue(changed) | r.id.isIn(again[SyncJournal.recipes] ?? const {})))
        .get();
    final foreignRecipes = foreign['recipes'] ?? const <String>{};
    recipes = recipes
        .where((r) => !sharedCookbookIds.contains(r.cookbookId) && !foreignRecipes.contains(r.id))
        .toList();

    final recipeIds = recipes.map((r) => r.id).toList();
    final ingredientsBy = <String, List<Ingredient>>{};
    final stepsBy = <String, List<Step>>{};
    final tagsBy = <String, List<String>>{};
    final linksBy = <String, List<RecipeLink>>{};
    for (var i = 0; i < recipeIds.length; i += 500) {
      final ids = recipeIds.sublist(i, (i + 500).clamp(0, recipeIds.length));
      for (final ing in await (db.select(db.ingredients)
            ..where((t) => t.recipeId.isIn(ids))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get()) {
        ingredientsBy.putIfAbsent(ing.recipeId, () => []).add(ing);
      }
      for (final st in await (db.select(db.steps)
            ..where((t) => t.recipeId.isIn(ids))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get()) {
        stepsBy.putIfAbsent(st.recipeId, () => []).add(st);
      }
      for (final rt in await (db.select(db.recipeTags)..where((t) => t.recipeId.isIn(ids))).get()) {
        tagsBy.putIfAbsent(rt.recipeId, () => []).add(rt.tagId);
      }
      for (final rl in await (db.select(db.recipeLinks)..where((t) => t.sourceRecipeId.isIn(ids))).get()) {
        linksBy.putIfAbsent(rl.sourceRecipeId, () => []).add(rl);
      }
    }
    final recipeMaps = [
      for (final r in recipes)
        {
          ..._serializeRecipe(r),
          'ingredients': (ingredientsBy[r.id] ?? const []).map(_serializeIngredient).toList(),
          'steps': (stepsBy[r.id] ?? const []).map(_serializeStep).toList(),
          'tags': tagsBy[r.id] ?? const <String>[],
          'recipeLinks': (linksBy[r.id] ?? const []).map(_serializeRecipeLink).toList(),
        },
    ];
    // Linked-to recipes before recipes that link to them (links are only
    // kept server-side when their target already exists).
    _topologicalSortRecipes(recipeMaps);

    // A new install names its starter cookbook in the app's language. While it
    // is empty it must not rename the one the user has on other devices.
    final emptyStarters = <String>{};
    for (final c in cookbooks.where(SeededDefaults.untouchedStarter)) {
      final any = await (db.select(db.recipes)
            ..where((r) => r.cookbookId.equals(c.id))
            ..limit(1))
          .getSingleOrNull();
      if (any == null) emptyStarters.add(c.id);
    }

    // ── Small tables: no local updatedAt, so edits are tracked in the journal ──
    Future<List<T>> small<T extends DataClass>(
      TableInfo<Table, T> table,
      GeneratedColumn<DateTime> createdAt,
      GeneratedColumn<String> id,
      Map<String, DateTime> touched,
    ) async {
      if (changed == null) return (db.select(table)).get();
      return (db.select(table)
            ..where((_) => createdAt.isBiggerThanValue(changed) | id.isIn(touched.keys)))
          .get();
    }

    final touchedCategories = await SyncJournal.touched(db, SyncJournal.categories);
    final touchedCustomCategories = await SyncJournal.touched(db, SyncJournal.customCategories);
    final touchedCustomCourses = await SyncJournal.touched(db, SyncJournal.customCourses);
    final touchedTags = await SyncJournal.touched(db, SyncJournal.tags);
    final touchedShoppingCategories = await SyncJournal.touched(db, SyncJournal.shoppingCategories);

    final categories = await small(db.categories, db.categories.createdAt, db.categories.id, touchedCategories);
    final customCategories = (await small(db.customCategories, db.customCategories.createdAt,
            db.customCategories.id, touchedCustomCategories))
        .where((c) => !sharedCookbookIds.contains(c.cookbookId))
        .toList();
    final customCourses = (await small(
            db.customCourses, db.customCourses.createdAt, db.customCourses.id, touchedCustomCourses))
        .where((c) => !sharedCookbookIds.contains(c.cookbookId))
        .toList();
    final tags = await small(db.tags, db.tags.createdAt, db.tags.id, touchedTags);
    final shoppingCategories = await small(db.shoppingCategories, db.shoppingCategories.createdAt,
        db.shoppingCategories.id, touchedShoppingCategories);

    // ── Meal plans, lists, items ──
    final mealPlans = await (db.select(db.mealPlans)
          ..where((m) => changed == null ? const Constant(true) : m.updatedAt.isBiggerThanValue(changed)))
        .get();

    // Other people's shared lists sync through /v1/collab, never here.
    final foreignLists = {
      ...?foreign['shoppingLists'],
      for (final id in CollabService.instance.collabListIds)
        if (CollabService.instance.permissionFor(id) != 'full') id,
    };
    final shoppingLists = (await (db.select(db.shoppingLists)
              ..where((l) => changed == null ? const Constant(true) : l.updatedAt.isBiggerThanValue(changed)))
            .get())
        .where((l) => !foreignLists.contains(l.id))
        .toList();
    final shoppingListItems = (await (db.select(db.shoppingListItems)
              ..where((i) => changed == null ? const Constant(true) : i.updatedAt.isBiggerThanValue(changed)))
            .get())
        .where((i) => !foreignLists.contains(i.listId) && i.name.trim().isNotEmpty)
        .toList();

    return {
      'cookbooks': [
        for (final c in cookbooks)
          if (!foreignCookbooks.contains(c.id)) _serializeCookbook(c, asSeeded: emptyStarters.contains(c.id)),
      ],
      'recipes': recipeMaps,
      'categories': [for (final c in categories) _serializeCategory(c, touchedCategories[c.id])],
      'customCategories': [
        for (final c in customCategories) _serializeCustomCategory(c, touchedCustomCategories[c.id]),
      ],
      'customCourses': [for (final c in customCourses) _serializeCustomCourse(c, touchedCustomCourses[c.id])],
      'tags': [for (final t in tags) _serializeTag(t, touchedTags[t.id])],
      'mealPlans': mealPlans.map(_serializeMealPlan).toList(),
      'shoppingLists': shoppingLists.map(_serializeShoppingList).toList(),
      'shoppingListItems': shoppingListItems.map(_serializeShoppingListItem).toList(),
      'shoppingCategories': [
        for (final c in shoppingCategories) _serializeShoppingCategory(c, touchedShoppingCategories[c.id]),
      ],
    };
  }

  // ════════════════════════════════════════════
  //  APPLY SERVER DATA (PULL)
  // ════════════════════════════════════════════

  /// Apply a server payload into local Drift, in one transaction, with the
  /// sync journal off (these changes came FROM the server).
  ///
  /// [skip] — ids per entity not to apply (our own push echoing back).
  /// [inflightAfter] — rows edited locally after this instant are unpushed
  /// edits; they win locally and go out on the next sync.
  /// [sharedOwners] maps cookbookId → owner userId for cookbooks arriving via
  /// a share; those are stamped with `sharedOwnerId`.
  /// [skipRecipeIds] are recipes with an unpushed collab edit.
  Future<int> _applyServerData(
    Map<String, dynamic> data, {
    Map<String, String>? sharedOwners,
    Set<String>? skipRecipeIds,
    Map<String, Set<String>> skip = const {},
    DateTime? inflightAfter,
  }) async {
    final db = _db!;
    // Pulled timestamps are server time. Stored as-is on a device whose clock
    // lags the server, they'd look like fresh local edits (re-pushed, or
    // mistaken for mid-sync edits). Translate to device time and keep them
    // below this sync's push mark.
    final serverNow = DateTime.tryParse((data['serverTime'] as String?) ?? '');
    final ctx = _ApplyCtx(
      skip: skip,
      inflightAfter: inflightAfter,
      skew: serverNow == null ? Duration.zero : serverNow.difference(DateTime.now()),
      keepExtras: data[_keepExtras] == true,
      clampAt: (inflightAfter ?? DateTime.now()).subtract(_pushOverlap + const Duration(seconds: 1)),
    );
    if (inflightAfter != null) {
      for (final e in const [
        SyncJournal.categories, SyncJournal.customCategories, SyncJournal.customCourses,
        SyncJournal.tags, SyncJournal.shoppingCategories,
      ]) {
        ctx.touched[e] = await SyncJournal.touched(db, e);
      }
    }

    var count = 0;
    _applyingUntil = DateTime.now().add(const Duration(days: 1));
    try {
    await SyncJournal.applyingRemote(() => db.transaction(() async {
          count += await _upsertCookbooks(data['cookbooks'], ctx, sharedOwners);
          count += await _upsertCategories(data['categories'], ctx);
          count += await _upsertCustomCategories(data['customCategories'], ctx);
          count += await _upsertCustomCourses(data['customCourses'], ctx);
          count += await _upsertTags(data['tags'], ctx);
          count += await _upsertShoppingCategories(data['shoppingCategories'], ctx);
          count += await _upsertRecipes(data['recipes'], ctx, skipRecipeIds, sharedOwners?.keys.toSet());
          count += await _upsertMealPlans(data['mealPlans'], ctx);
          count += await _upsertShoppingLists(data['shoppingLists'], ctx);
          count += await _upsertShoppingListItems(data['shoppingListItems'], ctx);
          count += await _mergeUserDocs(data['userDocs'], ctx);
          final deletions = data['deletions'];
          if (deletions is List && deletions.isNotEmpty) {
            count += await _applyDeletionsInTx(deletions.cast<Map<String, dynamic>>());
          }
        }));
    } finally {
      // Table-update notifications for this transaction arrive just after it
      // commits; give them a moment to drain before listening again.
      _applyingUntil = DateTime.now().add(const Duration(milliseconds: 800));
    }
    return count;
  }

  Future<void> _applyDeletions(List<Map<String, dynamic>> deletions) =>
      SyncJournal.applyingRemote(() => _db!.transaction(() => _applyDeletionsInTx(deletions)));

  /// Mirror deletions made on another device. Row-level only — the local
  /// journal is off, so nothing here is pushed back.
  Future<int> _applyDeletionsInTx(List<Map<String, dynamic>> deletions) async {
    final db = _db!;
    var n = 0;
    for (final d in deletions) {
      final entity = d['entity'] as String?;
      final id = d['id'] as String?;
      if (entity == null || id == null) continue;
      n++;
      switch (entity) {
        case SyncJournal.cookbooks:
          final cookbook = await (db.select(db.cookbooks)..where((t) => t.id.equals(id))).getSingleOrNull();
          if (cookbook != null && cookbook.sharedOwnerId == null && cookbook.deletedAt == null) {
            // Same as deleting it here: to the trash, not to oblivion.
            await db.cookbookDao.trashCookbook(id, at: DateTime.now(), edited: false);
            continue;
          }
          await (db.update(db.recipes)..where((r) => r.cookbookId.equals(id) & r.deletedAt.isNull()))
              .write(RecipesCompanion(deletedAt: Value(DateTime.now())));
          await (db.delete(db.cookbooks)..where((t) => t.id.equals(id))).go();
        case SyncJournal.recipes:
          await (db.delete(db.recipeTags)..where((t) => t.recipeId.equals(id))).go();
          await (db.delete(db.recipeLinks)
                ..where((t) => t.sourceRecipeId.equals(id) | t.linkedRecipeId.equals(id)))
              .go();
          await (db.delete(db.ingredients)..where((t) => t.recipeId.equals(id))).go();
          await (db.delete(db.steps)..where((t) => t.recipeId.equals(id))).go();
          await (db.delete(db.recipes)..where((t) => t.id.equals(id))).go();
        case SyncJournal.shoppingLists:
          await (db.delete(db.shoppingListItems)..where((t) => t.listId.equals(id))).go();
          await (db.delete(db.shoppingLists)..where((t) => t.id.equals(id))).go();
        case SyncJournal.shoppingListItems:
          await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(id))).go();
        case SyncJournal.mealPlans:
          await (db.delete(db.mealPlans)..where((t) => t.id.equals(id))).go();
        case SyncJournal.tags:
          await (db.delete(db.recipeTags)..where((t) => t.tagId.equals(id))).go();
          await (db.delete(db.tags)..where((t) => t.id.equals(id))).go();
        case SyncJournal.categories:
          await (db.delete(db.categories)..where((t) => t.id.equals(id))).go();
        case SyncJournal.customCategories:
          await (db.delete(db.customCategories)..where((t) => t.id.equals(id))).go();
        case SyncJournal.customCourses:
          await (db.delete(db.customCourses)..where((t) => t.id.equals(id))).go();
        case SyncJournal.shoppingCategories:
          await (db.delete(db.shoppingCategories)..where((t) => t.id.equals(id))).go();
        default:
          n--;
      }
    }
    return n;
  }

  /// A planned meal is refused as long as its recipe is. It goes again once
  /// that recipe, one of [sentRecipes], is through.
  Future<void> _resendWaitingMeals(List<SyncRefusal> refused, Set<String> sentRecipes) async {
    final db = _db!;
    final meals = {for (final r in refused) if (r.reason == 'missing_recipe') r.id};
    final accepted = sentRecipes.difference({
      for (final r in refused) if (r.entity == SyncJournal.recipes) r.id,
    });
    if (meals.isEmpty || accepted.isEmpty) return;
    for (final meal in await (db.select(db.mealPlans)..where((t) => t.id.isIn(meals))).get()) {
      if (!accepted.contains(meal.recipeId)) continue;
      await (db.update(db.mealPlans)..where((t) => t.id.equals(meal.id)))
          .write(MealPlansCompanion(updatedAt: Value(DateTime.now().add(const Duration(seconds: 1)))));
    }
  }

  /// The server couldn't place these rows (their parent isn't there yet).
  /// Make the parent and the row look freshly edited so both go next time.
  Future<void> _retryRejected(List<SyncRefusal> rejected) async {
    final db = _db!;
    final now = DateTime.now().add(const Duration(seconds: 1));
    for (final r in rejected) {
      // A retry would end the same. A server that gives no reason only ever
      // refuses for a missing parent.
      if (r.reason.isNotEmpty && !r.reason.startsWith('missing_')) continue;
      final id = r.id;
      switch (r.entity) {
        case 'recipes':
          final recipe = await (db.select(db.recipes)..where((t) => t.id.equals(id))).getSingleOrNull();
          if (recipe == null) continue;
          final cookbook = await (db.select(db.cookbooks)..where((t) => t.id.equals(recipe.cookbookId)))
              .getSingleOrNull();
          if (cookbook == null && !CollabService.instance.isCollabCookbook(recipe.cookbookId)) {
            // Restored from the trash after its cookbook was deleted, by a
            // version that left it there: it goes where a restore puts it now.
            final home = await db.recipeDao.homeCookbookFor(recipe.cookbookId);
            await (db.update(db.recipes)..where((t) => t.id.equals(id)))
                .write(RecipesCompanion(cookbookId: Value(home), updatedAt: Value(now)));
            continue;
          }
          if (cookbook == null || cookbook.sharedOwnerId != null) continue; // nothing we can fix
          await (db.update(db.cookbooks)..where((t) => t.id.equals(cookbook.id)))
              .write(CookbooksCompanion(updatedAt: Value(now)));
          await (db.update(db.recipes)..where((t) => t.id.equals(id))).write(RecipesCompanion(updatedAt: Value(now)));
        case 'shoppingListItems':
          final item = await (db.select(db.shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
          if (item == null) continue;
          await (db.update(db.shoppingLists)..where((t) => t.id.equals(item.listId)))
              .write(ShoppingListsCompanion(updatedAt: Value(now)));
          await (db.update(db.shoppingListItems)..where((t) => t.id.equals(id)))
              .write(ShoppingListItemsCompanion(updatedAt: Value(now)));
      }
    }
  }

  // ════════════════════════════════════════════
  //  RE-KEYING (id collisions with another account)
  // ════════════════════════════════════════════

  String _suffixFor(String userId) =>
      sha256.convert(utf8.encode(userId)).toString().substring(0, 10);

  /// Move colliding rows to per-user ids. Returns how many moved. Rows that
  /// are someone else's shared resource are remembered and excluded instead.
  Future<int> _resolveConflicts(
    String userId,
    Map<String, Set<String>> conflicts,
    Map<String, Set<String>> foreign,
  ) async {
    final db = _db!;
    final suffix = _suffixFor(userId);
    final moves = <SyncRekey>[];
    final dirtyCollabPartners = <String>{};
    var foreignChanged = false;

    await SyncJournal.applyingRemote(() => db.transaction(() async {
          final now = DateTime.now().add(const Duration(seconds: 1));
          for (final entry in conflicts.entries) {
            for (final from in entry.value) {
              if (from.endsWith('~$suffix')) continue; // already ours; nothing more to try
              final to = '$from~$suffix';
              switch (entry.key) {
                case 'cookbooks':
                  final cb = await (db.select(db.cookbooks)..where((t) => t.id.equals(from))).getSingleOrNull();
                  if (cb == null) continue;
                  if (cb.sharedOwnerId != null || CollabService.instance.isCollabCookbook(from)) {
                    foreign.putIfAbsent('cookbooks', () => {}).add(from);
                    foreignChanged = true;
                    continue;
                  }
                  final exists = await (db.select(db.cookbooks)..where((t) => t.id.equals(to))).getSingleOrNull();
                  if (exists == null) {
                    await db.customStatement('UPDATE cookbooks SET id = ?, updated_at = ? WHERE id = ?',
                        [to, _secs(now), from]);
                  } else {
                    await db.customStatement('DELETE FROM cookbooks WHERE id = ?', [from]);
                  }
                  for (final t in ['recipes', 'custom_categories', 'custom_courses']) {
                    await db.customStatement('UPDATE $t SET cookbook_id = ? WHERE cookbook_id = ?', [to, from]);
                  }
                  await db.customStatement('UPDATE recipes SET updated_at = ? WHERE cookbook_id = ?', [_secs(now), to]);
                  moves.add(SyncRekey('cookbooks', from, to));
                case 'recipes':
                  final r = await (db.select(db.recipes)..where((t) => t.id.equals(from))).getSingleOrNull();
                  if (r == null) continue;
                  // A recipe of a shared cookbook is the owner's, not a clash:
                  // a copy under a new id would go into the owner's cookbook.
                  final home = await (db.select(db.cookbooks)..where((t) => t.id.equals(r.cookbookId)))
                      .getSingleOrNull();
                  if (home?.sharedOwnerId != null ||
                      CollabService.instance.isCollabCookbook(r.cookbookId) ||
                      (foreign['cookbooks']?.contains(r.cookbookId) ?? false)) {
                    foreign.putIfAbsent('recipes', () => {}).add(from);
                    foreignChanged = true;
                    continue;
                  }
                  final exists = await (db.select(db.recipes)..where((t) => t.id.equals(to))).getSingleOrNull();
                  if (exists != null) {
                    // Another device of this account already moved it and we
                    // pulled that copy: move any links, planned meals and
                    // shopping items still pointing at [from] over to [to]
                    // before removing the stale duplicate.
                    await _moveRecipeRefsToExisting(db, from: from, to: to, suffix: suffix, now: now);
                    await _applyDeletionsInTx([{'entity': 'recipes', 'id': from}]);
                  } else {
                    await db.customStatement('UPDATE ingredients SET id = id || ?, recipe_id = ? WHERE recipe_id = ?',
                        ['~$suffix', to, from]);
                    await db.customStatement('UPDATE steps SET id = id || ?, recipe_id = ? WHERE recipe_id = ?',
                        ['~$suffix', to, from]);
                    await db.customStatement(
                        'UPDATE recipe_links SET ingredient_id = ingredient_id || ?, source_recipe_id = ? '
                        'WHERE source_recipe_id = ?',
                        ['~$suffix', to, from]);
                    await db.customStatement(
                        'UPDATE recipe_links SET linked_recipe_id = ? WHERE linked_recipe_id = ?', [to, from]);
                    await db.customStatement('UPDATE recipe_tags SET recipe_id = ? WHERE recipe_id = ?', [to, from]);
                    await db.customStatement('UPDATE meal_plans SET recipe_id = ?, updated_at = ? WHERE recipe_id = ?',
                        [to, _secs(now), from]);
                    await db.customStatement(
                        'UPDATE shopping_list_items SET recipe_id = ?, updated_at = ? WHERE recipe_id = ?',
                        [to, _secs(now), from]);
                    await db.customStatement('UPDATE recipes SET id = ?, updated_at = ? WHERE id = ?',
                        [to, _secs(now), from]);
                    // Recipes that link to this one changed too.
                    await db.customStatement(
                        'UPDATE recipes SET updated_at = ? WHERE id IN '
                        '(SELECT source_recipe_id FROM recipe_links WHERE linked_recipe_id = ?)',
                        [_secs(now), to]);
                  }
                  await _rewritePairPartners(db, from: from, to: to, now: now, dirtyCollab: dirtyCollabPartners);
                  moves.add(SyncRekey('recipes', from, to));
                case 'shoppingLists':
                  if (CollabService.instance.isCollab(from)) {
                    foreign.putIfAbsent('shoppingLists', () => {}).add(from);
                    foreignChanged = true;
                    continue;
                  }
                  await _moveList(db, from, to, now);
                  moves.add(SyncRekey('shoppingLists', from, to));
                case 'shoppingListItems':
                  await db.customStatement('UPDATE shopping_list_items SET id = ?, updated_at = ? WHERE id = ?',
                      [to, _secs(now), from]);
                  moves.add(SyncRekey('shoppingListItems', from, to));
                case 'mealPlans':
                  await db.customStatement('UPDATE meal_plans SET id = ?, updated_at = ? WHERE id = ?',
                      [to, _secs(now), from]);
                  moves.add(SyncRekey('mealPlans', from, to));
                default:
                  // Small tables are namespaced per account on the server and
                  // can't collide; anything else is left alone.
                  break;
              }
              await SyncJournal.rekey(db, entry.key, from, to);
            }
          }
        }));

    if (foreignChanged) await _saveForeignIds(userId, foreign);
    if (dirtyCollabPartners.isNotEmpty) {
      await CollabService.instance.markRecipesDirty(dirtyCollabPartners);
    }
    for (final m in moves) {
      _rekeys.add(m);
    }
    return moves.length;
  }

  /// Moves outgoing and incoming recipe links, planned meals, and shopping
  /// items from a stale colliding recipe [from] to its already-present target
  /// [to], stamping `updated_at` on affected rows so sync pushes them.
  ///
  /// Outgoing link ingredient matching uses a one-to-one four-pass reservation
  /// so no two source ingredients can ever claim the same target ingredient:
  /// 1. Exact rekeyed id (`ingredientId~$suffix`) or exact `ingredientId`.
  /// 2. Unique `(sortOrder, normalized name/amount/unit)` in both recipes.
  /// 3. Unique `(normalized name/amount/unit)` in both recipes.
  /// 4. Unique `sortOrder` in both recipes.
  /// 5. Any remaining unmatched source ingredient falls through to
  ///    preservation: unless `src.id~$suffix` already has that link or a
  ///    remaining pre-existing link on [to] matches `(signature, linkedRecipeId,
  ///    scale)` in the multiset count, preserve the source ingredient row on
  ///    [to] under `src.id~$suffix` and attach the link to it.
  Future<void> _moveRecipeRefsToExisting(
    AppDatabase db, {
    required String from,
    required String to,
    required String suffix,
    required DateTime now,
  }) async {
    final stamp = _secs(now);

    final outgoing = await (db.select(db.recipeLinks)..where((t) => t.sourceRecipeId.equals(from))).get();
    if (outgoing.isNotEmpty) {
      String norm(String? v) => (v ?? '').trim().toLowerCase();
      (String, String, String) sigOf(Ingredient i) => (norm(i.name), norm(i.amount), norm(i.unit));

      final fromIngList = await (db.select(db.ingredients)..where((t) => t.recipeId.equals(from))).get();
      final fromIngs = {for (final i in fromIngList) i.id: i};
      final toIngs = await (db.select(db.ingredients)..where((t) => t.recipeId.equals(to))).get();
      final toIngById = {for (final i in toIngs) i.id: i};
      final toLinks = await (db.select(db.recipeLinks)..where((t) => t.sourceRecipeId.equals(to))).get();
      final toLinkByIngAndTarget = <(String, String)>{
        for (final l in toLinks) (l.ingredientId, l.linkedRecipeId),
      };
      final preExistingToLinks = <(String, String), double>{
        for (final l in toLinks) (l.ingredientId, l.linkedRecipeId): l.scale,
      };
      final toLinkIdentityCounts = <((String, String, String), String, double), int>{};
      for (final l in toLinks) {
        final toIng = toIngById[l.ingredientId];
        if (toIng != null) {
          final idKey = (sigOf(toIng), l.linkedRecipeId, l.scale);
          toLinkIdentityCounts[idKey] = (toLinkIdentityCounts[idKey] ?? 0) + 1;
        }
      }

      final toById = {for (final i in toIngs) i.id: i.id};
      final toByOrder = <int, List<String>>{};
      final toByOrderAndSig = <(int, (String, String, String)), List<String>>{};
      final toBySig = <(String, String, String), List<String>>{};
      var nextSortOrder = 0;
      for (final i in toIngs) {
        (toByOrder[i.sortOrder] ??= []).add(i.id);
        final sig = sigOf(i);
        (toByOrderAndSig[(i.sortOrder, sig)] ??= []).add(i.id);
        (toBySig[sig] ??= []).add(i.id);
        if (i.sortOrder >= nextSortOrder) nextSortOrder = i.sortOrder + 1;
      }

      final fromOrderCount = <int, int>{};
      final fromOrderAndSigCount = <(int, (String, String, String)), int>{};
      final fromSigCount = <(String, String, String), int>{};
      for (final i in fromIngList) {
        fromOrderCount[i.sortOrder] = (fromOrderCount[i.sortOrder] ?? 0) + 1;
        final sig = sigOf(i);
        final key = (i.sortOrder, sig);
        fromOrderAndSigCount[key] = (fromOrderAndSigCount[key] ?? 0) + 1;
        fromSigCount[sig] = (fromSigCount[sig] ?? 0) + 1;
      }

      // Multi-pass one-to-one reservation so no two source ingredients can
      // claim the same target ingredient across different matching tiers.
      final reservedTarget = <String, String>{};
      final claimedTargets = <String>{};

      void reserve(String srcId, String? candidate) {
        if (candidate == null || reservedTarget.containsKey(srcId) || claimedTargets.contains(candidate)) {
          return;
        }
        reservedTarget[srcId] = candidate;
        claimedTargets.add(candidate);
      }

      // Pass 1: exact rekeyed id or exact id match.
      final allSrcIds = <String>{
        for (final i in fromIngList) i.id,
        for (final l in outgoing) l.ingredientId,
      };
      for (final srcId in allSrcIds) {
        final rekeyed = toById['$srcId~$suffix'];
        if (rekeyed != null && !claimedTargets.contains(rekeyed)) {
          reserve(srcId, rekeyed);
        } else {
          reserve(srcId, toById[srcId]);
        }
      }

      // Pass 2: unique (sortOrder, sig) match.
      for (final src in fromIngList) {
        if (reservedTarget.containsKey(src.id)) continue;
        final key = (src.sortOrder, sigOf(src));
        if (fromOrderAndSigCount[key] == 1 && toByOrderAndSig[key]?.length == 1) {
          reserve(src.id, toByOrderAndSig[key]!.single);
        }
      }

      // Pass 3: unique sig match.
      for (final src in fromIngList) {
        if (reservedTarget.containsKey(src.id)) continue;
        final sig = sigOf(src);
        if (fromSigCount[sig] == 1 && toBySig[sig]?.length == 1) {
          reserve(src.id, toBySig[sig]!.single);
        }
      }

      // Pass 4: unique sortOrder match.
      for (final src in fromIngList) {
        if (reservedTarget.containsKey(src.id)) continue;
        if (fromOrderCount[src.sortOrder] == 1 && toByOrder[src.sortOrder]?.length == 1) {
          reserve(src.id, toByOrder[src.sortOrder]!.single);
        }
      }

      final matchedOutgoing = <RecipeLink>[];
      final fallbackOutgoing = <RecipeLink>[];
      for (final link in outgoing) {
        if (reservedTarget.containsKey(link.ingredientId)) {
          matchedOutgoing.add(link);
        } else {
          fallbackOutgoing.add(link);
        }
      }

      var movedOutgoing = false;

      for (final link in matchedOutgoing) {
        final targetIngId = reservedTarget[link.ingredientId]!;
        final targetLinkedId = link.linkedRecipeId == from ? to : link.linkedRecipeId;
        final existingScale = preExistingToLinks.remove((targetIngId, targetLinkedId));
        if (existingScale != null) {
          final existingIng = toIngById[targetIngId];
          if (existingIng != null) {
            final existingIdentity = (sigOf(existingIng), targetLinkedId, existingScale);
            final remaining = toLinkIdentityCounts[existingIdentity] ?? 0;
            if (remaining > 0) {
              toLinkIdentityCounts[existingIdentity] = remaining - 1;
            }
          }
        }
        await db.into(db.recipeLinks).insert(
              RecipeLinksCompanion.insert(
                sourceRecipeId: to,
                ingredientId: targetIngId,
                linkedRecipeId: targetLinkedId,
                scale: Value(link.scale),
                sortOrder: Value(link.sortOrder),
                createdAt: Value(link.createdAt),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        toLinkByIngAndTarget.add((targetIngId, targetLinkedId));
        movedOutgoing = true;
      }

      final insertedPreserved = <String>{};
      for (final link in fallbackOutgoing) {
        final src = fromIngs[link.ingredientId];
        if (src == null) continue;
        final targetLinkedId = link.linkedRecipeId == from ? to : link.linkedRecipeId;
        final preservedId = '${src.id}~$suffix';
        if (toLinkByIngAndTarget.contains((preservedId, targetLinkedId))) {
          continue;
        }
        final identity = (sigOf(src), targetLinkedId, link.scale);
        final remaining = toLinkIdentityCounts[identity] ?? 0;
        if (remaining > 0) {
          toLinkIdentityCounts[identity] = remaining - 1;
          continue;
        }
        if (insertedPreserved.add(preservedId)) {
          await db.into(db.ingredients).insert(
                IngredientsCompanion.insert(
                  id: preservedId,
                  recipeId: to,
                  sortOrder: nextSortOrder++,
                  amount: Value(src.amount),
                  unit: Value(src.unit),
                  name: src.name,
                  notes: Value(src.notes),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
        await db.into(db.recipeLinks).insert(
              RecipeLinksCompanion.insert(
                sourceRecipeId: to,
                ingredientId: preservedId,
                linkedRecipeId: targetLinkedId,
                scale: Value(link.scale),
                sortOrder: Value(link.sortOrder),
                createdAt: Value(link.createdAt),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        toLinkByIngAndTarget.add((preservedId, targetLinkedId));
        movedOutgoing = true;
      }
      if (movedOutgoing) {
        await db.customStatement('UPDATE recipes SET updated_at = ? WHERE id = ?', [stamp, to]);
      }
    }

    final incomingSources = await db.customSelect(
      'SELECT DISTINCT source_recipe_id FROM recipe_links WHERE linked_recipe_id = ? AND source_recipe_id <> ?',
      variables: [Variable.withString(from), Variable.withString(from)],
    ).get();
    if (incomingSources.isNotEmpty) {
      await db.customStatement(
        'UPDATE OR IGNORE recipe_links SET linked_recipe_id = ? WHERE linked_recipe_id = ? AND source_recipe_id <> ?',
        [to, from, from],
      );
      final sourceIds = [for (final row in incomingSources) row.read<String>('source_recipe_id')];
      await (db.update(db.recipes)..where((t) => t.id.isIn(sourceIds)))
          .write(RecipesCompanion(updatedAt: Value(now)));
    }

    await db.customStatement('UPDATE meal_plans SET recipe_id = ?, updated_at = ? WHERE recipe_id = ?',
        [to, stamp, from]);
    await db.customStatement('UPDATE shopping_list_items SET recipe_id = ?, updated_at = ? WHERE recipe_id = ?',
        [to, stamp, from]);
  }

  /// Rewrites any recipe whose `extras_json` pair points at [from] so it now
  /// points at [to], and marks that partner updated for sync (and collab dirty
  /// if it lives in an editable shared cookbook).
  Future<void> _rewritePairPartners(
    AppDatabase db, {
    required String from,
    required String to,
    required DateTime now,
    required Set<String> dirtyCollab,
  }) async {
    final candidates = await (db.select(db.recipes)
          ..where((t) => t.extrasJson.like('%"pair"%')))
        .get();
    for (final partner in candidates) {
      final extras = RecipeExtras.parse(partner.extrasJson);
      final pair = extras.pair;
      if (pair == null || pair.withId != from) continue;
      final updatedExtras = extras.copyWith(pair: () => pair.copyWith(withId: to)).encode();
      await (db.update(db.recipes)..where((t) => t.id.equals(partner.id))).write(
        RecipesCompanion(extrasJson: Value(updatedExtras), updatedAt: Value(now)),
      );
      if (CollabService.instance.canEditCookbook(partner.cookbookId)) {
        dirtyCollab.add(partner.id);
      }
    }
  }

  /// Move the list [from] (and its items) to the id [to].
  Future<void> _moveList(AppDatabase db, String from, String to, DateTime now) async {
    final exists = await (db.select(db.shoppingLists)..where((t) => t.id.equals(to))).getSingleOrNull();
    if (exists == null) {
      await db.customStatement('UPDATE shopping_lists SET id = ?, updated_at = ? WHERE id = ?', [to, _secs(now), from]);
    } else {
      await db.customStatement('DELETE FROM shopping_lists WHERE id = ?', [from]);
    }
    await db.customStatement(
        'UPDATE shopping_list_items SET list_id = ?, updated_at = ? WHERE list_id = ?', [to, _secs(now), from]);
  }

  /// Move a shopping list of this account to an id of its own, the way a
  /// clash in /sync is resolved (see "Re-keying"), and return that id; null
  /// when nobody is signed in. Every install's default list has the same
  /// id, so sharing it for collaboration clashed between accounts on the
  /// server. The old id is recorded as deleted: where this account's
  /// server copy had it, the other devices follow to the new one.
  Future<String?> rekeyList(String listId) async {
    final db = _db;
    final userId = _auth.currentUser?.id;
    if (db == null || userId == null) return null;
    final suffix = _suffixFor(userId);
    if (listId.endsWith('~$suffix')) return listId;
    final to = '${SeededDefaults.seedIdOf(listId)}~$suffix';
    await SyncJournal.applyingRemote(() => db.transaction(() async {
          await _moveList(db, listId, to, DateTime.now().add(const Duration(seconds: 1)));
          await SyncJournal.rekey(db, SyncJournal.shoppingLists, listId, to);
        }));
    await SyncJournal.recordDeletion(db, SyncJournal.shoppingLists, listId);
    _rekeys.add(SyncRekey('shoppingLists', listId, to));
    return to;
  }

  /// Drift's default DateTime storage: unix seconds.
  static int _secs(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

  /// [d] cut to the whole second, the precision rows are stored with.
  static DateTime _wholeSecond(DateTime d) => DateTime.fromMillisecondsSinceEpoch(_secs(d) * 1000);

  /// Ids from other accounts' namespaced rows ("user:produce") → "produce".
  static String? _bare(String? id) {
    if (id == null) return null;
    final i = id.lastIndexOf(':');
    return i < 0 ? id : id.substring(i + 1);
  }

  static String _clip(String s, int max) => s.length <= max ? s : s.substring(0, max);

  // ════════════════════════════════════════════
  //  SHARED-COOKBOOK COLLABORATION
  // ════════════════════════════════════════════

  /// cookbookId → owner userId, from a /family/shared payload's `shares`.
  Map<String, String> _extractSharedCookbookOwners(Map<String, dynamic> data) {
    final shares = (data['shares'] as List?) ?? const [];
    final map = <String, String>{};
    for (final raw in shares) {
      final s = raw as Map<String, dynamic>;
      if (s['resourceType'] != 'cookbook') continue;
      final owner = s['owner'] as Map<String, dynamic>?;
      final ownerId = owner?['id'] as String?;
      final resourceId = s['resourceId'] as String?;
      // One's own cookbook is never someone else's.
      if (ownerId != null && resourceId != null && ownerId != _auth.currentUser?.id) map[resourceId] = ownerId;
    }
    return map;
  }

  /// The cookbook shares (id/permission/owner display) for CollabService, from
  /// a /family/shared payload's `shares`.
  List<Map<String, dynamic>> _extractCookbookShares(Map<String, dynamic> data) {
    final shares = (data['shares'] as List?) ?? const [];
    final out = <Map<String, dynamic>>[];
    for (final raw in shares) {
      final s = raw as Map<String, dynamic>;
      if (s['resourceType'] != 'cookbook') continue;
      final owner = s['owner'] as Map<String, dynamic>?;
      out.add({
        'resourceId': s['resourceId'],
        'permission': s['permission'] ?? 'read',
        'ownerId': owner?['id'],
        'ownerName': owner?['name'],
        'ownerAvatarUrl': owner?['avatarUrl'],
      });
    }
    return out;
  }

  /// Fetch ALL shared content (no `since` filter) and reconcile it locally.
  /// Used right after joining a shared cookbook so the member sees it even when
  /// the cookbook's `updatedAt` predates their last sync cursor.
  ///
  /// It is a sync like any other (one at a time, see [sync]) whose shared
  /// pull starts from scratch: edits to shared recipes not sent yet go out
  /// first, and the pull leaves them alone until they have.
  Future<void> pullSharedNow() async {
    if (_db == null || !_auth.isSignedIn) return;
    _sharedFromScratch = true;
    try {
      await sync();
    } catch (e) {
      debugPrint('[Sync] pullSharedNow failed: $e');
    }
  }

  /// The next shared pull fetches everything, not only what changed.
  bool _sharedFromScratch = false;

  /// Push local edits to recipes in shared cookbooks I can edit through the
  /// free /collab cookbook channel (server preserves the owner's userId).
  /// Recipes are marked dirty by the editor; each is cleared once pushed.
  ///
  /// Besides the explicit dirty set (the editor), anything in an editable
  /// shared cookbook changed since the last collab push goes too — favourites,
  /// moves, trash, course/category changes made from lists never marked
  /// themselves dirty and were silently lost. Pulled shared recipes are stored
  /// with timestamps below this mark, so they aren't mistaken for edits.
  /// Whether nothing is left to send (or nothing could be sent).
  Future<bool> _pushDirtyCookbookRecipes(String userId, DateTime startedAt) async {
    final db = _db;
    if (db == null || !_auth.isSignedIn) return true;
    final collab = CollabService.instance;
    final editable = [for (final id in collab.collabCookbookIds) if (collab.canEditCookbook(id)) id];
    final mark = await _readDate(_collabMarkPrefix, userId);
    final changed = editable.isEmpty
        ? const <String>[]
        : await (db.selectOnly(db.recipes)
              ..addColumns([db.recipes.id])
              ..where(db.recipes.cookbookId.isIn(editable) &
                  (mark == null
                      ? const Constant(false)
                      : db.recipes.updatedAt.isBiggerThanValue(mark.subtract(_pushOverlap)))))
            .map((r) => r.read(db.recipes.id)!)
            .get();
    // Into the dirty set until they have gone: the pull after this push
    // leaves dirty recipes alone, also when this push fails.
    await collab.markRecipesDirty(changed);
    final dirty = collab.dirtyCookbookRecipeIds;
    if (dirty.isEmpty) {
      await _saveDate(_collabMarkPrefix, userId, startedAt);
      return true;
    }

    // A recipe's tags go only when they were changed here: the owner's tags
    // are not all on this device, and the server replaces them with what is
    // sent (see TagsDao.setTagsForRecipe). The member's own tags mean
    // nothing to the owner and stay here.
    final tagsChanged = await SyncJournal.touched(db, SyncJournal.recipeTags);
    final localTags = (await db.select(db.tags).get()).map((t) => t.id).toSet();
    bool sendsTag(String id) => id.contains(':') || SeededDefaults.tagRows.containsKey(id) || !localTags.contains(id);

    final payloads = <Map<String, dynamic>>[];
    final pushIds = <String>[];   // cleared only on a successful push
    final dropIds = <String>[];   // unpushable (gone / no edit rights) — clear now
    // Snapshot each pushed recipe's local updatedAt so we can detect an edit
    // made DURING the in-flight push and keep that recipe dirty (never clobber
    // an unpushed newer local copy — the shopping path guards the same race).
    final pushedStamp = <String, DateTime>{};

    for (final recipeId in dirty) {
      final recipe = await (db.select(db.recipes)..where((r) => r.id.equals(recipeId))).getSingleOrNull();
      if (recipe == null || !collab.canEditCookbook(recipe.cookbookId)) {
        dropIds.add(recipeId);
        continue;
      }
      pushedStamp[recipeId] = recipe.updatedAt;
      final ingredients = await (db.select(db.ingredients)
        ..where((i) => i.recipeId.equals(recipeId))
        ..orderBy([(i) => OrderingTerm.asc(i.sortOrder)])).get();
      final steps = await (db.select(db.steps)
        ..where((s) => s.recipeId.equals(recipeId))
        ..orderBy([(s) => OrderingTerm.asc(s.sortOrder)])).get();
      final recipeTags = await (db.select(db.recipeTags)..where((rt) => rt.recipeId.equals(recipeId))).get();
      final recipeLinks = await (db.select(db.recipeLinks)..where((rl) => rl.sourceRecipeId.equals(recipeId))).get();

      payloads.add({
        // Strip personal myNotes when pushing to a shared cookbook so one
        // member's notes never leak to or overwrite another member's.
        ..._serializeRecipe(recipe, stripMyNotes: true),
        'ingredients': ingredients.map(_serializeIngredient).toList(),
        'steps': steps.map(_serializeStep).toList(),
        if (tagsChanged.containsKey(recipeId))
          'tags': [for (final rt in recipeTags) if (sendsTag(rt.tagId)) rt.tagId],
        'recipeLinks': recipeLinks.map(_serializeRecipeLink).toList(),
      });
      pushIds.add(recipeId);
    }

    if (dropIds.isNotEmpty) {
      await collab.unmarkRecipesDirty(dropIds);
      await SyncJournal.untouch(db, SyncJournal.recipeTags, dropIds);
    }
    if (payloads.isEmpty) return true;

    // Order so a recipe appears before any recipe that links to it — the
    // backend inserts recipe links sequentially and would otherwise FK-fail.
    _topologicalSortRecipes(payloads);

    final resp = await FamilyService.instance.collabCookbookPush(recipes: payloads);
    if (resp != null) {
      // Only clear recipes that weren't edited again while the push was in
      // flight; a recipe whose updatedAt changed stays dirty and is re-pushed
      // next cycle (and is protected from the family pull by skipRecipeIds).
      // Stored times have whole seconds: an edit in the second the push
      // started looks the same as the copy that went out, so it stays dirty.
      final startSecond = _wholeSecond(startedAt);
      // A recipe the server will not take stays marked, so that the pull
      // leaves the edit alone. One it passed over (a newer copy is there, or
      // the owner took the right to edit away) gets the owner's copy back.
      final refused = ((resp['rejected'] as List?) ?? const []).map(SyncRefusal.fromJson).nonNulls.toList();
      await (await SyncRefusals.of(userId)).update({SyncJournal.recipes: pushIds.toSet()}, refused);
      final refusedIds = {for (final r in refused) r.id};
      if ((resp['skipped'] as List?)?.isNotEmpty ?? false) _sharedFromScratch = true;
      final clear = <String>[];
      for (final id in pushIds) {
        if (refusedIds.contains(id)) continue;
        final current = await (db.select(db.recipes)..where((r) => r.id.equals(id))).getSingleOrNull();
        if (current == null ||
            (current.updatedAt == pushedStamp[id] && current.updatedAt.isBefore(startSecond))) {
          clear.add(id);
        }
      }
      if (clear.isNotEmpty) await collab.unmarkRecipesDirty(clear);
      // Tag changes up to the start went out (the journal has milliseconds).
      await SyncJournal.untouch(db, SyncJournal.recipeTags, pushIds, upTo: startedAt);
      await _saveDate(_collabMarkPrefix, userId, startedAt);
      debugPrint('[Sync] Pushed ${payloads.length} shared-cookbook recipe edit(s), cleared ${clear.length}');
    }
    return resp != null;
  }

  // ════════════════════════════════════════════
  //  SERIALIZATION — Local Drift → API JSON
  // ════════════════════════════════════════════

  /// The cover other devices can use: its cloud copy, or the web address an
  /// ISBN cover has. The path of a file means nothing on another device.
  String? _sharedCover(Cookbook cb) {
    final path = cb.imagePath;
    if (cb.imageServerPath != null) return cb.imageServerPath;
    return safeIncomingPhoto(path);
  }

  /// [asSeeded]: nobody changed it since the install made it, see [_smallStamps].
  Map<String, dynamic> _serializeCookbook(Cookbook cb, {bool asSeeded = false}) => {
    'id': cb.id,
    'name': cb.name,
    'description': cb.description,
    'imagePath': _sharedCover(cb),
    'createdAt': _iso(asSeeded ? SeededDefaults.epoch : cb.createdAt),
    'updatedAt': _iso(asSeeded ? SeededDefaults.epoch : cb.updatedAt ?? cb.createdAt),
    'deletedAt': _iso(cb.deletedAt),
  };

  Map<String, dynamic> _serializeRecipe(Recipe r, {bool stripMyNotes = false}) => {
    'id': r.id,
    'cookbookId': r.cookbookId,
    'title': r.title,
    'description': r.description,
    'servings': r.servings,
    'prepTimeMinutes': r.prepTimeMinutes,
    'cookTimeMinutes': r.cookTimeMinutes,
    'sourceUrl': r.sourceUrl,
    // LOCAL-FIRST: only the cloud copy is meaningful on other devices. A
    // device-local file path never goes on the wire (it used to, and other
    // devices stored a dead path).
    'imagePath': r.imageServerPath ??
        (ImageService.isServerPath(r.imagePath) ? r.imagePath : null),
    'courseId': r.courseId,
    'categoryId': r.categoryId,
    'rating': r.rating,
    'notes': r.notes,
    'nutritionJson': r.nutritionJson,
    'extrasJson': RecipePhotos.forServer(r.extrasJson, stripMyNotes: stripMyNotes),
    'isFavorite': r.isFavorite,
    'isPinned': r.isPinned,
    'deletedAt': _iso(r.deletedAt),
    'lastViewedAt': _iso(r.lastViewedAt),
    'createdAt': _iso(r.createdAt),
    'updatedAt': _iso(r.updatedAt),
  };

  Map<String, dynamic> _serializeIngredient(Ingredient i) => {
    'id': i.id,
    'recipeId': i.recipeId,
    'sortOrder': i.sortOrder,
    'amount': i.amount,
    'unit': i.unit,
    'name': i.name,
    'notes': i.notes,
  };

  Map<String, dynamic> _serializeStep(Step s) => {
    'id': s.id,
    'recipeId': s.recipeId,
    'sortOrder': s.sortOrder,
    'instruction': s.instruction,
    'durationMinutes': s.durationMinutes,
    // LOCAL-FIRST: like recipes, only the cloud copy goes on the wire — a
    // device-local step-image path is dead on other devices.
    'imagePath': s.imageServerPath ??
        (ImageService.isServerPath(s.imagePath) ? s.imagePath : null),
    // notes == '__header__' marks an instruction section header — must survive
    // the server round-trip or grouping is lost for everyone.
    'notes': s.notes,
  };

  Map<String, dynamic> _serializeRecipeLink(RecipeLink rl) => {
    'sourceRecipeId': rl.sourceRecipeId,
    'ingredientId': rl.ingredientId,
    'linkedRecipeId': rl.linkedRecipeId,
    'scale': rl.scale,
    'sortOrder': rl.sortOrder,
    'createdAt': _iso(rl.createdAt),
  };

  /// Sort recipes so that linked-to (dependency) recipes appear before
  /// recipes that reference them via recipeLinks. This prevents FK violations
  /// when the backend inserts recipe links sequentially within a transaction.
  void _topologicalSortRecipes(List<Map<String, dynamic>> recipes) {
    // Build a set of recipe IDs in this batch
    final batchIds = <String>{for (final r in recipes) r['id'] as String};

    // Build adjacency: source → {linked targets that are also in this batch}
    final deps = <String, Set<String>>{};
    for (final r in recipes) {
      final id = r['id'] as String;
      final links = r['recipeLinks'] as List<dynamic>? ?? [];
      final targets = <String>{};
      for (final link in links) {
        final linkedId = (link as Map<String, dynamic>)['linkedRecipeId'] as String;
        if (batchIds.contains(linkedId)) targets.add(linkedId);
      }
      if (targets.isNotEmpty) deps[id] = targets;
    }

    // No links in this batch — nothing to sort
    if (deps.isEmpty) return;

    // Simple stable topological sort: recipes with no dependencies first
    final sorted = <Map<String, dynamic>>[];
    final placed = <String>{};
    final remaining = List<Map<String, dynamic>>.from(recipes);

    // Keep pulling out recipes whose dependencies are all placed
    while (remaining.isNotEmpty) {
      final before = remaining.length;
      remaining.removeWhere((r) {
        final id = r['id'] as String;
        final needs = deps[id] ?? {};
        if (needs.every(placed.contains)) {
          sorted.add(r);
          placed.add(id);
          return true;
        }
        return false;
      });
      // Safety: if nothing was placed this round, break to avoid infinite loop
      // (circular links — just append the rest)
      if (remaining.length == before) {
        sorted.addAll(remaining);
        break;
      }
    }

    // Replace in-place
    recipes
      ..clear()
      ..addAll(sorted);
  }

  /// When a small-table row was made and last changed, for the server's
  /// last-write-wins. A seeded row nobody changed (see [SeededDefaults]) is
  /// dated the epoch: on the first sync of a new install it never takes the
  /// place of what the user changed on another device, and never brings
  /// back a default the user deleted there.
  Map<String, String?> _smallStamps<D>(
    Map<String, Insertable<D>> seeded,
    String id,
    Insertable<D> row,
    DateTime createdAt,
    DateTime? touchedAt,
  ) {
    if (SeededDefaults.untouched(seeded, id, row, editedAt: touchedAt)) {
      return {'createdAt': _iso(SeededDefaults.epoch), 'updatedAt': _iso(SeededDefaults.epoch)};
    }
    return {'createdAt': _iso(createdAt), 'updatedAt': _iso(touchedAt ?? createdAt)};
  }

  Map<String, dynamic> _serializeCategory(Category c, [DateTime? touchedAt]) => {
    'id': c.id,
    'name': c.name,
    'sortOrder': c.sortOrder,
    'isDefault': c.isDefault,
    'isHidden': c.isHidden,
    ..._smallStamps(SeededDefaults.categoryRows, c.id, c, c.createdAt, touchedAt),
    'deletedAt': _iso(c.deletedAt),
  };

  Map<String, dynamic> _serializeCustomCategory(CustomCategory cc, [DateTime? touchedAt]) => {
    'id': cc.id,
    'cookbookId': cc.cookbookId,
    'name': cc.name,
    'emoji': cc.emoji,
    'sortOrder': cc.sortOrder,
    'createdAt': _iso(cc.createdAt),
    'updatedAt': _iso(touchedAt ?? cc.createdAt),
    'deletedAt': _iso(cc.deletedAt),
  };

  Map<String, dynamic> _serializeCustomCourse(CustomCourse cc, [DateTime? touchedAt]) => {
    'id': cc.id,
    'cookbookId': cc.cookbookId,
    'name': cc.name,
    'emoji': cc.emoji,
    'sortOrder': cc.sortOrder,
    'createdAt': _iso(cc.createdAt),
    'updatedAt': _iso(touchedAt ?? cc.createdAt),
    'deletedAt': _iso(cc.deletedAt),
  };

  Map<String, dynamic> _serializeTag(Tag t, [DateTime? touchedAt]) => {
    'id': t.id,
    'name': t.name,
    'color': t.color,
    'icon': t.icon,
    'sortOrder': t.sortOrder,
    'isBuiltIn': t.isBuiltIn,
    ..._smallStamps(SeededDefaults.tagRows, t.id, t, t.createdAt, touchedAt),
    'deletedAt': _iso(t.deletedAt),
  };

  Map<String, dynamic> _serializeMealPlan(MealPlan mp) => {
    'id': mp.id,
    'date': _iso(mp.date),
    'time': _iso(mp.time),
    'name': mp.name,
    'mealType': mp.mealType,
    'customMeal': mp.customMeal,
    'recipeId': mp.recipeId,
    'notes': mp.notes,
    'cardColor': mp.cardColor,
    // Today's server drops keys it doesn't know, so this stays on the device
    // until the server stores it; the pull below keeps the local value then.
    'servings': mp.servings,
    'alertEnabled': mp.alertEnabled,
    'alertSent': mp.alertSent,
    'createdAt': _iso(mp.createdAt),
    'updatedAt': _iso(mp.updatedAt),
    'deletedAt': _iso(mp.deletedAt),
  };

  Map<String, dynamic> _serializeShoppingList(ShoppingList sl) => {
    'id': sl.id,
    'name': sl.name,
    'color': sl.color,
    'isDefault': sl.isDefault,
    'createdAt': _iso(sl.createdAt),
    'updatedAt': _iso(sl.updatedAt),
    'deletedAt': _iso(sl.deletedAt),
  };

  Map<String, dynamic> _serializeShoppingListItem(ShoppingListItem si) => {
    'id': si.id,
    'listId': si.listId,
    'name': si.name,
    'quantity': si.quantity,
    'unit': si.unit,
    'shoppingCategoryId': si.shoppingCategoryId,
    'isChecked': si.isChecked,
    'isFavorite': si.isFavorite,
    'useCount': si.useCount,
    'note': si.note,
    'sortOrder': si.sortOrder,
    'recipeId': si.recipeId,
    'createdAt': _iso(si.createdAt),
    'updatedAt': _iso(si.updatedAt),
    'deletedAt': _iso(si.deletedAt),
  };

  Map<String, dynamic> _serializeShoppingCategory(ShoppingCategory sc, [DateTime? touchedAt]) => {
    'id': sc.id,
    'name': sc.name,
    'iconName': sc.iconName,
    'sortOrder': sc.sortOrder,
    'isDefault': sc.isDefault,
    'isHidden': sc.isHidden,
    ..._smallStamps(SeededDefaults.shoppingCategoryRows, sc.id, sc, sc.createdAt, touchedAt),
    'deletedAt': _iso(sc.deletedAt),
  };


  // ════════════════════════════════════════════
  //  DESERIALIZATION + UPSERT — API JSON → Drift
  // ════════════════════════════════════════════
  //
  // Every upsert is defensive: one malformed row is skipped rather than
  // throwing, because a throw rolls back the whole pull and the cursor never
  // advances — every later sync would fail on the same row.

  List<Map<String, dynamic>> _rows(dynamic data) =>
      data is List ? data.whereType<Map<String, dynamic>>().toList() : const [];

  /// Local updatedAt for [ids] in [table], to detect edits made mid-sync.
  Future<Map<String, DateTime?>> _localStamps(
      TableInfo table, GeneratedColumn<String> idCol, GeneratedColumn<DateTime> updatedCol, List<String> ids) async {
    if (ids.isEmpty) return {};
    final db = _db!;
    final out = <String, DateTime?>{};
    for (var i = 0; i < ids.length; i += 500) {
      final chunk = ids.sublist(i, (i + 500).clamp(0, ids.length));
      final q = db.selectOnly(table)
        ..addColumns([idCol, updatedCol])
        ..where(idCol.isIn(chunk));
      for (final row in await q.get()) {
        out[row.read(idCol)!] = row.read(updatedCol);
      }
    }
    return out;
  }

  /// Should an incoming row for [entity]/[id] be applied?
  bool _accept(_ApplyCtx ctx, String entity, String id, [Map<String, DateTime?>? local]) {
    if (ctx.skip[entity]?.contains(id) ?? false) return false;
    final after = ctx.inflightAfter;
    if (after == null) return true;
    if (local != null) {
      // Stored times have whole seconds; [after] has milliseconds. A row
      // edited in the second the sync started counts as edited mid-sync.
      final at = local[id];
      if (at != null && !at.isBefore(_wholeSecond(after))) return false; // edited locally mid-sync
    }
    final touched = ctx.touched[entity]?[id];
    if (touched != null && touched.isAfter(after)) return false;
    return true;
  }

  /// A non-recipe row arriving with deletedAt set was deleted elsewhere
  /// (older servers and the collab channel soft-delete).
  bool _isTombstone(Map<String, dynamic> d) => d['deletedAt'] != null;

  Future<int> _upsertCookbooks(dynamic data, _ApplyCtx ctx, [Map<String, String>? sharedOwners]) async {
    final rows = _rows(data);
    if (rows.isEmpty) return 0;
    final db = _db!;
    final local = await _localStamps(db.cookbooks, db.cookbooks.id, db.cookbooks.updatedAt,
        [for (final d in rows) d['id'] as String]);
    final here = {
      for (final cb in await (db.select(db.cookbooks)..where((t) => t.id.isIn([for (final d in rows) d['id'] as String]))).get())
        cb.id: cb,
    };
    var n = 0;
    for (final d in rows) {
      final id = d['id'] as String;
      if (!_accept(ctx, SyncJournal.cookbooks, id, local)) continue;
      final shared = sharedOwners?[id] != null || here[id]?.sharedOwnerId != null;
      final deletedAt = _parseDateNullable(d['deletedAt']);
      if (deletedAt != null && shared) {
        await _applyDeletionsInTx([{'entity': SyncJournal.cookbooks, 'id': id}]);
        n++;
        continue;
      }
      final name = (d['name'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;
      // Cookbooks arriving via a share are stamped with the owner's user id so
      // they're excluded from the owner-only /sync push. On the own-sync path
      // leave the column absent so a value already set locally is preserved.
      final owner = sharedOwners?[id];
      final cover = _arrivingCover(d['imagePath'] as String?, here[id]);
      await db.into(db.cookbooks).insertOnConflictUpdate(
        CookbooksCompanion(
          id: Value(id),
          name: Value(name),
          description: Value(d['description'] as String?),
          imagePath: Value(cover.path),
          imageServerPath: Value(cover.server),
          createdAt: Value(_parseDate(d['createdAt'])),
          updatedAt: Value(ctx.localizeNullable(_parseDateNullable(d['updatedAt']))),
          // In the trash on another device: here too, but not the recipes in it.
          // They come as rows of their own, except one that was edited here
          // since or never known there. The cloud has that as live, and this
          // device would delete it everywhere on emptying its trash.
          deletedAt: Value(deletedAt),
          sharedOwnerId: owner != null ? Value(owner) : const Value.absent(),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertCategories(dynamic data, _ApplyCtx ctx) async {
    var n = 0;
    final db = _db!;
    for (final d in _rows(data)) {
      final id = _bare(d['id'] as String?)!;
      if (!_accept(ctx, SyncJournal.categories, id)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.categories)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      final name = (d['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      await db.into(db.categories).insertOnConflictUpdate(
        CategoriesCompanion(
          id: Value(id),
          name: Value(_clip(name, 50)),
          sortOrder: Value((d['sortOrder'] as num?)?.toInt() ?? 0),
          isDefault: Value(d['isDefault'] as bool? ?? false),
          isHidden: Value(d['isHidden'] as bool? ?? false),
          createdAt: Value(_parseDate(d['createdAt'])),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertCustomCategories(dynamic data, _ApplyCtx ctx) async {
    var n = 0;
    final db = _db!;
    for (final d in _rows(data)) {
      final id = _bare(d['id'] as String?)!;
      if (!_accept(ctx, SyncJournal.customCategories, id)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.customCategories)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      final cookbookId = d['cookbookId'] as String?;
      final name = (d['name'] as String?)?.trim() ?? '';
      if (cookbookId == null || name.isEmpty) continue;
      await db.into(db.customCategories).insertOnConflictUpdate(
        CustomCategoriesCompanion(
          id: Value(id),
          cookbookId: Value(cookbookId),
          name: Value(name),
          emoji: Value(d['emoji'] as String? ?? '🏷️'),
          sortOrder: Value((d['sortOrder'] as num?)?.toInt() ?? 0),
          createdAt: Value(_parseDate(d['createdAt'])),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertCustomCourses(dynamic data, _ApplyCtx ctx) async {
    var n = 0;
    final db = _db!;
    for (final d in _rows(data)) {
      final id = _bare(d['id'] as String?)!;
      if (!_accept(ctx, SyncJournal.customCourses, id)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.customCourses)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      final cookbookId = d['cookbookId'] as String?;
      final name = (d['name'] as String?)?.trim() ?? '';
      if (cookbookId == null || name.isEmpty) continue;
      await db.into(db.customCourses).insertOnConflictUpdate(
        CustomCoursesCompanion(
          id: Value(id),
          cookbookId: Value(cookbookId),
          name: Value(name),
          emoji: Value(d['emoji'] as String? ?? '🍽️'),
          sortOrder: Value((d['sortOrder'] as num?)?.toInt() ?? 0),
          createdAt: Value(_parseDate(d['createdAt'])),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertTags(dynamic data, _ApplyCtx ctx) async {
    var n = 0;
    final db = _db!;
    for (final d in _rows(data)) {
      final id = _bare(d['id'] as String?)!;
      if (!_accept(ctx, SyncJournal.tags, id)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.recipeTags)..where((t) => t.tagId.equals(id))).go();
        await (db.delete(db.tags)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      final name = (d['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      await db.into(db.tags).insertOnConflictUpdate(
        TagsCompanion(
          id: Value(id),
          name: Value(name),
          color: Value(d['color'] as String?),
          icon: Value(d['icon'] as String?),
          sortOrder: Value((d['sortOrder'] as num?)?.toInt() ?? 0),
          isBuiltIn: Value(d['isBuiltIn'] as bool? ?? false),
          createdAt: Value(_parseDate(d['createdAt'])),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertShoppingCategories(dynamic data, _ApplyCtx ctx) async {
    var n = 0;
    final db = _db!;
    for (final d in _rows(data)) {
      final id = _bare(d['id'] as String?)!;
      if (!_accept(ctx, SyncJournal.shoppingCategories, id)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.shoppingCategories)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      final name = (d['name'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      await db.into(db.shoppingCategories).insertOnConflictUpdate(
        ShoppingCategoriesCompanion(
          id: Value(id),
          name: Value(_clip(name, 50)),
          iconName: Value(d['iconName'] as String?),
          sortOrder: Value((d['sortOrder'] as num?)?.toInt() ?? 0),
          isDefault: Value(d['isDefault'] as bool? ?? false),
          isHidden: Value(d['isHidden'] as bool? ?? false),
          createdAt: Value(_parseDate(d['createdAt'])),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  /// [sharedCookbooks]: cookbooks someone else shares with this account.
  /// Their recipes keep the owner's tag ids as they come, also ones this
  /// device has no tag for, so that a member's edit can send them back.
  Future<int> _upsertRecipes(dynamic data, _ApplyCtx ctx,
      [Set<String>? skipRecipeIds, Set<String>? sharedCookbooks]) async {
    final rows = _rows(data);
    if (rows.isEmpty) return 0;
    final db = _db!;
    final ids = [for (final d in rows) d['id'] as String];

    // LOCAL-FIRST images: preload the existing rows so a pull never clobbers
    // a live local photo (server names are content-hashed, so an equal path
    // means identical bytes).
    final existingById = <String, Recipe>{};
    for (var i = 0; i < ids.length; i += 500) {
      final chunk = ids.sublist(i, (i + 500).clamp(0, ids.length));
      for (final r in await (db.select(db.recipes)..where((t) => t.id.isIn(chunk))).get()) {
        existingById[r.id] = r;
      }
    }
    final localStamps = {for (final e in existingById.entries) e.key: e.value.updatedAt as DateTime?};
    final knownTags = (await db.select(db.tags).get()).map((t) => t.id).toSet();
    // The steps there are now, for the recipes whose steps are replaced.
    final stepIds = [for (final d in rows) if (d['steps'] is List) d['id'] as String];
    final stepsBefore = <String, List<Step>>{};
    for (var i = 0; i < stepIds.length; i += 500) {
      final chunk = stepIds.sublist(i, (i + 500).clamp(0, stepIds.length));
      for (final s in await (db.select(db.steps)..where((t) => t.recipeId.isIn(chunk))).get()) {
        (stepsBefore[s.recipeId] ??= []).add(s);
      }
    }

    // Every row goes in one batch: a pull of a few hundred recipes wrote
    // each ingredient, step, tag and link with a statement of its own.
    var n = 0;
    final editedShared = <String>[];
    await db.batch((batch) {
      for (final d in rows) {
        final recipeId = d['id'] as String;
        // An unpushed local edit to a shared-cookbook recipe — don't let the
        // server's older copy overwrite it before the collab push goes out.
        if (skipRecipeIds != null && skipRecipeIds.contains(recipeId)) continue;
        if (!_accept(ctx, SyncJournal.recipes, recipeId, localStamps)) continue;
        final cookbookId = d['cookbookId'] as String?;
        final title = d['title'] as String?;
        if (cookbookId == null || title == null) continue;

        final incomingImage = safeIncomingPhoto(d['imagePath']);
        final incomingIsServer = ImageService.isServerPath(incomingImage);
        final ex = existingById[recipeId];
        final exLocal = ex?.imagePath;
        final exLocalAlive = exLocal != null && !ImageService.isServerPath(exLocal) && localFileExists(exLocal);
        // Keep this device's local file when the cloud copy is the one we already
        // know, or when the cloud has no copy at all yet (the photo was never
        // uploaded — it would otherwise be wiped from the device that has it).
        final keepLocal = exLocalAlive &&
            ((incomingIsServer && incomingImage == ex?.imageServerPath) ||
                (incomingImage == null && ex?.imageServerPath == null));
        // lastViewedAt is per-device history; never move it backwards.
        final incomingViewed = _parseDateNullable(d['lastViewedAt']);
        final exViewed = ex?.lastViewedAt;
        final viewed = exViewed != null && (incomingViewed == null || exViewed.isAfter(incomingViewed))
            ? exViewed
            : incomingViewed;

        // No extras in the payload says nothing about the ones here.
        // On shared cookbooks, keep the local user's personal myNotes intact
        // across owner updates.
        final isShared = (sharedCookbooks?.contains(cookbookId) ?? false) ||
            CollabService.instance.isCollabCookbook(cookbookId);
        final hasExtras = d.containsKey('extrasJson') && !(d['extrasJson'] == null && ctx.keepExtras);
        final extras = hasExtras
            ? RecipePhotos.fromServer(
                d['extrasJson'] as String?,
                ex?.extrasJson,
                keepLocalMyNotes: isShared,
              )
            : null;
        // A cooking log put together here goes up with the next sync. In a
        // cookbook this person can only look at it stays on this device.
        var updatedAt = ctx.localize(_parseDate(d['updatedAt']));
        if (hasExtras && d['deletedAt'] == null && RecipePhotos.logGoesUp(d['extrasJson'] as String?, extras)) {
          if (!(sharedCookbooks?.contains(cookbookId) ?? false)) {
            updatedAt = DateTime.now().add(const Duration(seconds: 1));
          } else if (CollabService.instance.canEditCookbook(cookbookId)) {
            editedShared.add(recipeId);
          }
        }

        batch.insertAllOnConflictUpdate(db.recipes, [
          RecipesCompanion(
            id: Value(recipeId),
            cookbookId: Value(cookbookId),
            title: Value(title),
            description: Value(d['description'] as String?),
            servings: Value(d['servings'] as String?),
            prepTimeMinutes: Value((d['prepTimeMinutes'] as num?)?.toInt()),
            cookTimeMinutes: Value((d['cookTimeMinutes'] as num?)?.toInt()),
            sourceUrl: Value(d['sourceUrl'] as String?),
            imagePath: Value(keepLocal ? exLocal : incomingImage),
            imageServerPath: Value(incomingIsServer ? incomingImage : (keepLocal ? ex?.imageServerPath : null)),
            courseId: Value(d['courseId'] as String?),
            categoryId: Value(d['categoryId'] as String?),
            rating: Value((d['rating'] as num?)?.toInt()),
            notes: Value(d['notes'] as String?),
            nutritionJson: Value(d['nutritionJson'] as String?),
            extrasJson: hasExtras ? Value(extras) : const Value.absent(),
            isFavorite: Value(d['isFavorite'] as bool? ?? false),
            isPinned: Value(d['isPinned'] as bool? ?? false),
            deletedAt: Value(_parseDateNullable(d['deletedAt'])),
            lastViewedAt: Value(viewed),
            createdAt: Value(_parseDate(d['createdAt'])),
            updatedAt: Value(updatedAt),
          ),
        ]);
        n++;

        // Replace ingredients
        if (d['ingredients'] is List) {
          batch.deleteWhere(db.ingredients, (i) => i.recipeId.equals(recipeId));
          var order = 0;
          for (final i in (d['ingredients'] as List).whereType<Map<String, dynamic>>()) {
            final name = (i['name'] as String?)?.trim() ?? '';
            final ingId = i['id'] as String?;
            if (ingId == null || name.isEmpty) continue;
            batch.insertAllOnConflictUpdate(db.ingredients, [
              IngredientsCompanion.insert(
                id: ingId,
                recipeId: recipeId,
                sortOrder: (i['sortOrder'] as num?)?.toInt() ?? order,
                amount: Value(i['amount'] as String?),
                unit: Value(i['unit'] as String?),
                name: _clip(name, 200),
                notes: Value(i['notes'] as String?),
              ),
            ]);
            order++;
          }
        }

        // Replace steps
        if (d['steps'] is List) {
          // LOCAL-FIRST: before wiping, remember which cloud copies already have
          // a live local file on this device so the re-insert keeps rendering it.
          final oldSteps = stepsBefore[recipeId] ?? const <Step>[];
          final localByServer = <String, String>{
            for (final s in oldSteps)
              if (s.imageServerPath != null &&
                  s.imagePath != null &&
                  !ImageService.isServerPath(s.imagePath) &&
                  localFileExists(s.imagePath!))
                s.imageServerPath!: s.imagePath!,
          };
          // A photo with no cloud copy yet stays with its own step, by id: by
          // position it went to whichever step moved into that place.
          final localOnly = <String, String>{
            for (final s in oldSteps)
              if (s.imageServerPath == null &&
                  s.imagePath != null &&
                  !ImageService.isServerPath(s.imagePath) &&
                  localFileExists(s.imagePath!))
                s.id: s.imagePath!,
          };
          batch.deleteWhere(db.steps, (s) => s.recipeId.equals(recipeId));
          var order = 0;
          for (final s in (d['steps'] as List).whereType<Map<String, dynamic>>()) {
            final stepId = s['id'] as String?;
            final instruction = s['instruction'] as String?;
            if (stepId == null || instruction == null) continue;
            final sort = (s['sortOrder'] as num?)?.toInt() ?? order;
            final sImg = safeIncomingPhoto(s['imagePath']);
            final sIsServer = ImageService.isServerPath(sImg);
            batch.insertAllOnConflictUpdate(db.steps, [
              StepsCompanion.insert(
                id: stepId,
                recipeId: recipeId,
                sortOrder: sort,
                instruction: instruction,
                durationMinutes: Value((s['durationMinutes'] as num?)?.toInt()),
                imagePath: Value(sIsServer ? (localByServer[sImg] ?? sImg) : (sImg ?? localOnly[stepId])),
                imageServerPath: Value(sIsServer ? sImg : null),
                notes: Value(s['notes'] as String?),
              ),
            ]);
            order++;
          }
        }

        // Replace recipe tags whenever the payload carries them — an empty list
        // means "all tags removed" and must clear them here too.
        final tagsList = (d['recipeTags'] ?? d['tags']) as List?;
        if (tagsList != null) {
          final owners = sharedCookbooks?.contains(cookbookId) ?? false;
          batch.deleteWhere(db.recipeTags, (rt) => rt.recipeId.equals(recipeId));
          for (final rt in tagsList) {
            final raw = rt is String ? rt : (rt is Map ? rt['tagId'] as String? : null);
            final tagId = owners ? raw : _bare(raw);
            if (tagId == null || (!owners && !knownTags.contains(tagId))) continue;
            batch.insert(
              db.recipeTags,
              RecipeTagsCompanion.insert(recipeId: recipeId, tagId: tagId),
              mode: InsertMode.insertOrIgnore,
            );
          }
        }

        // Replace recipe links (push sends 'recipeLinks', server returns 'sourceLinks').
        final linksList = (d['sourceLinks'] ?? d['recipeLinks']) as List?;
        if (linksList != null) {
          batch.deleteWhere(db.recipeLinks, (rl) => rl.sourceRecipeId.equals(recipeId));
          for (final l in linksList.whereType<Map<String, dynamic>>()) {
            final ingredientId = l['ingredientId'] as String?;
            final linkedId = l['linkedRecipeId'] as String?;
            if (ingredientId == null || linkedId == null) continue;
            batch.insertAllOnConflictUpdate(db.recipeLinks, [
              RecipeLinksCompanion.insert(
                sourceRecipeId: recipeId,
                ingredientId: ingredientId,
                linkedRecipeId: linkedId,
                scale: Value((l['scale'] as num?)?.toDouble() ?? 1.0),
                sortOrder: Value((l['sortOrder'] as num?)?.toInt() ?? 0),
              ),
            ]);
          }
        }
      }
    });
    if (editedShared.isNotEmpty) await CollabService.instance.markRecipesDirty(editedShared);
    return n;
  }

  Future<int> _upsertMealPlans(dynamic data, _ApplyCtx ctx) async {
    final rows = _rows(data);
    if (rows.isEmpty) return 0;
    final db = _db!;
    final local = await _localStamps(db.mealPlans, db.mealPlans.id, db.mealPlans.updatedAt,
        [for (final d in rows) d['id'] as String]);
    var n = 0;
    for (final d in rows) {
      final id = d['id'] as String;
      if (!_accept(ctx, SyncJournal.mealPlans, id, local)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.mealPlans)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      if (d['date'] == null) continue;
      await db.into(db.mealPlans).insertOnConflictUpdate(
        MealPlansCompanion(
          id: Value(id),
          date: Value(_parseDate(d['date'])),
          time: Value(_parseDateNullable(d['time'])),
          name: Value(d['name'] as String?),
          mealType: Value(d['mealType'] as String? ?? 'Dinner'),
          customMeal: Value(d['customMeal'] as String?),
          recipeId: Value(d['recipeId'] as String?),
          notes: Value(d['notes'] as String?),
          cardColor: Value(d['cardColor'] as String?),
          // A server (or another device's app) that doesn't carry servings
          // must not wipe the number planned here.
          servings: d.containsKey('servings') ? Value(_plannedServings(d['servings'])) : const Value.absent(),
          alertEnabled: Value(d['alertEnabled'] as bool? ?? false),
          alertSent: Value(d['alertSent'] as bool? ?? false),
          createdAt: Value(_parseDate(d['createdAt'])),
          updatedAt: Value(ctx.localize(_parseDate(d['updatedAt']))),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertShoppingLists(dynamic data, _ApplyCtx ctx) async {
    final rows = _rows(data);
    if (rows.isEmpty) return 0;
    final db = _db!;
    final local = await _localStamps(db.shoppingLists, db.shoppingLists.id, db.shoppingLists.updatedAt,
        [for (final d in rows) d['id'] as String]);
    var n = 0;
    for (final d in rows) {
      final id = d['id'] as String;
      if (!_accept(ctx, SyncJournal.shoppingLists, id, local)) continue;
      if (_isTombstone(d)) {
        await _applyDeletionsInTx([{'entity': SyncJournal.shoppingLists, 'id': id}]);
        n++;
        continue;
      }
      final name = (d['name'] as String?)?.trim() ?? '';
      await db.into(db.shoppingLists).insertOnConflictUpdate(
        ShoppingListsCompanion(
          id: Value(id),
          name: Value(_clip(name.isEmpty ? 'Shopping List' : name, 100)),
          color: Value(d['color'] as String?),
          isDefault: Value(d['isDefault'] as bool? ?? false),
          createdAt: Value(_parseDate(d['createdAt'])),
          updatedAt: Value(ctx.localize(_parseDate(d['updatedAt']))),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  Future<int> _upsertShoppingListItems(dynamic data, _ApplyCtx ctx) async {
    final rows = _rows(data);
    if (rows.isEmpty) return 0;
    final db = _db!;
    final local = await _localStamps(db.shoppingListItems, db.shoppingListItems.id, db.shoppingListItems.updatedAt,
        [for (final d in rows) d['id'] as String]);
    var n = 0;
    for (final d in rows) {
      final id = d['id'] as String;
      if (!_accept(ctx, SyncJournal.shoppingListItems, id, local)) continue;
      if (_isTombstone(d)) {
        await (db.delete(db.shoppingListItems)..where((t) => t.id.equals(id))).go();
        n++;
        continue;
      }
      final listId = d['listId'] as String?;
      final name = (d['name'] as String?)?.trim() ?? '';
      if (listId == null || name.isEmpty) continue;
      await db.into(db.shoppingListItems).insertOnConflictUpdate(
        ShoppingListItemsCompanion(
          id: Value(id),
          listId: Value(listId),
          name: Value(_clip(name, 200)),
          quantity: Value(d['quantity'] as String?),
          unit: Value(d['unit'] as String?),
          shoppingCategoryId: Value(_bare(d['shoppingCategoryId'] as String?)),
          isChecked: Value(d['isChecked'] as bool? ?? false),
          isFavorite: Value(d['isFavorite'] as bool? ?? false),
          useCount: Value((d['useCount'] as num?)?.toInt() ?? 0),
          note: Value(d['note'] as String?),
          sortOrder: Value((d['sortOrder'] as num?)?.toInt() ?? 0),
          recipeId: Value(d['recipeId'] as String?),
          createdAt: Value(_parseDate(d['createdAt'])),
          updatedAt: Value(ctx.localize(_parseDate(d['updatedAt']))),
          deletedAt: const Value(null),
        ),
      );
      n++;
    }
    return n;
  }

  // ════════════════════════════════════════════
  //  UTILITIES
  // ════════════════════════════════════════════

  String? _iso(DateTime? dt) => dt?.toUtc().toIso8601String();

  /// Parse a date from the server. Uses epoch zero (1970) as fallback
  /// instead of DateTime.now() to avoid marking pulled entities as "just modified"
  /// which would trigger re-pushing and cause an infinite sync loop.
  static final _epoch = DateTime.utc(1970);

  DateTime _parseDate(dynamic value) {
    if (value == null) return _epoch;
    if (value is String) return DateTime.tryParse(value) ?? _epoch;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return _epoch;
  }

  DateTime? _parseDateNullable(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  /// A planned meal's number of people as sent: a positive whole number, or
  /// null for anything else.
  int? _plannedServings(dynamic value) {
    final n = value is num ? value.round() : (value is String ? int.tryParse(value.trim()) : null);
    return n != null && n > 0 ? n.clamp(1, maxPlannedServings) : null;
  }

  String _parseError(dynamic response) {
    try {
      final body = jsonDecode(response.body);
      return body['error'] ?? body['message'] ?? 'Unknown error';
    } catch (_) {
      return 'HTTP ${response.statusCode}';
    }
  }

  String _friendlyError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('HandshakeException')) {
      return 'No internet connection';
    }
    if (msg.contains('TimeoutException')) return 'Connection timed out';
    return msg.replaceFirst('Exception: ', '');
  }
}
class _ApplyCtx {
  final Map<String, Set<String>> skip;
  final DateTime? inflightAfter;
  final Duration skew;
  final DateTime clampAt;
  final Map<String, Map<String, DateTime>> touched = {};

  /// A recipe without extras in the payload keeps the ones it has here.
  final bool keepExtras;

  _ApplyCtx({
    required this.skip,
    required this.inflightAfter,
    required this.skew,
    required this.clampAt,
    this.keepExtras = false,
  });

  /// Server timestamp → device clock, never later than [clampAt].
  DateTime localize(DateTime serverTime) {
    final local = serverTime.subtract(skew);
    return local.isAfter(clampAt) ? clampAt : local;
  }

  DateTime? localizeNullable(DateTime? serverTime) => serverTime == null ? null : localize(serverTime);
}

/// A photo waiting to go up, and what to do with the cloud path it gets.
class _PhotoWaiting {
  _PhotoWaiting(this.key, this.path, this.uploaded);

  final String key;
  final String path;
  final Future<void> Function(String serverPath) uploaded;

  /// A file on this device: not a web address, and not gone.
  bool get isHere => !path.startsWith('assets/') && safeIncomingPhoto(path) == null && localFileExists(path);
}
