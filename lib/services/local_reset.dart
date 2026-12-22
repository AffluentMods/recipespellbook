import '../database/database.dart';
import '../database/safety_copies.dart';
import 'auth_service.dart';
import 'sync_service.dart';

/// Settings > Delete data > Local data.
abstract final class LocalReset {
  /// Syncs, photos included. True when all there is on this device is in the
  /// cloud too.
  static Future<bool> saveToCloud() async {
    if (!AuthService.instance.isSignedIn) return false;
    final sync = SyncService.instance;
    var waiting = -1;
    while (true) {
      final result = await sync.syncNow();
      if (!result.success) return false;
      // Photos go a few at a time. As long as their number falls, go on.
      final left = await sync.photosWaiting();
      if (left == 0) return (await sync.refusals()).isEmpty;
      if (waiting >= 0 && left >= waiting) return false;
      waiting = left;
    }
  }

  /// Deletes the recipe data on this device. A safety copy is made first. The
  /// next sync compares everything: with the old mark it would leave the
  /// library empty, so the mark goes before the rows do.
  static Future<void> deleteRecipes(AppDatabase db) async {
    await SyncService.instance.idle();
    await SafetyCopies.make(db, SafetyReason.reset);
    // One may have started while the copy was made.
    await SyncService.instance.idle();
    await SyncService.instance.clearLastSyncAt();
    await db.deleteLocalRecipeData();
  }
}
