import 'package:drift/drift.dart';
import '../../models/user_doc_items.dart';
import '../database.dart';
import '../tables/user_docs.dart';

part 'user_docs_dao.g.dart';

/// Saved menus, favorite shopping items and saved filters. See [UserDocKeys].
@DriftAccessor(tables: [UserDocs])
class UserDocsDao extends DatabaseAccessor<AppDatabase> with _$UserDocsDaoMixin {
  UserDocsDao(super.db);

  /// The entries of a document that were not removed.
  Stream<List<UserDocItem>> watchItems(String key) =>
      (select(userDocs)..where((t) => t.key.equals(key))).watchSingleOrNull().map(
          (row) => UserDocItems.decode(row?.json).where((i) => !i.deleted).toList());

  Future<List<UserDocItem>> getItems(String key, {bool withDeleted = false}) async {
    final row = await (select(userDocs)..where((t) => t.key.equals(key))).getSingleOrNull();
    return UserDocItems.decode(row?.json).where((i) => withDeleted || !i.deleted).toList();
  }

  Future<void> putItem(String key, String id, Map<String, dynamic> data) =>
      mergeItems(key, [UserDocItem(id: id, updatedAt: DateTime.now().toUtc(), data: data)]);

  Future<void> removeItem(String key, String id) =>
      mergeItems(key, [UserDocItem(id: id, updatedAt: DateTime.now().toUtc(), deleted: true)]);

  /// Merges [incoming] into what is stored. Used by edits here and by sync.
  Future<void> mergeItems(String key, Iterable<UserDocItem> incoming) => transaction(() async {
        final here = await getItems(key, withDeleted: true);
        await into(userDocs).insertOnConflictUpdate(UserDocsCompanion.insert(
          key: key,
          json: UserDocItems.encode(UserDocItems.merge(here, incoming)),
          updatedAt: Value(DateTime.now()),
        ));
      });
}
