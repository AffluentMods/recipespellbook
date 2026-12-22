import 'package:drift/drift.dart';

/// Small personal documents that follow the account: saved menus, favorite
/// shopping items, saved filters. One row per kind; [json] is what
/// UserDocItems encodes, merged item by item between devices.
class UserDocs extends Table {
  TextColumn get key => text()();
  TextColumn get json => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {key};
}
