import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// A row the server would not take. Everything else keeps syncing; this one
/// stays on the device, is left alone by what comes back from the server, and
/// is listed on the Sync status page until it goes through.
class SyncRefusal {
  final String entity;
  final String id;

  /// A short code: `too_long:description`, `invalid:steps`, `too_large`,
  /// `missing:title`, `too_many:steps`, `missing_cookbook`, `missing_list`,
  /// `not_saved`.
  final String reason;

  /// How many syncs in a row refused it.
  final int times;

  const SyncRefusal({required this.entity, required this.id, required this.reason, this.times = 1});

  /// The next sync puts a missing parent right by itself, and most often a
  /// row the server could not save, so the first time is nothing to tell.
  bool get visible => times > 1 || !(reason.isEmpty || reason.startsWith('missing_') || reason == 'not_saved');

  Map<String, dynamic> toJson() => {'entity': entity, 'id': id, 'reason': reason, 'times': times};

  static SyncRefusal? fromJson(Object? json) {
    if (json is! Map || json['entity'] is! String || json['id'] is! String) return null;
    return SyncRefusal(
      entity: json['entity'] as String,
      id: json['id'] as String,
      reason: json['reason'] is String ? json['reason'] as String : '',
      times: json['times'] is int ? json['times'] as int : 1,
    );
  }
}

/// The refused rows of an account, kept between runs.
class SyncRefusals {
  SyncRefusals._(this._prefs, this._key, this._rows);

  static const prefix = 'sync_refused';

  final SharedPreferences _prefs;
  final String _key;
  final Map<String, SyncRefusal> _rows;

  static Future<SyncRefusals> of(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${prefix}_$userId';
    final rows = <String, SyncRefusal>{};
    try {
      final json = jsonDecode(prefs.getString(key) ?? '[]');
      for (final row in (json as List).map(SyncRefusal.fromJson).nonNulls) {
        rows['${row.entity}/${row.id}'] = row;
      }
    } catch (_) {}
    return SyncRefusals._(prefs, key, rows);
  }

  List<SyncRefusal> get all => _rows.values.toList();

  Set<String> idsOf(String entity) => {for (final r in _rows.values) if (r.entity == entity) r.id};

  /// After a push: [sent] are the ids per entity that went, [refused] what
  /// came back. What went and did not come back is through.
  Future<void> update(Map<String, Set<String>> sent, Iterable<SyncRefusal> refused) async {
    if (_rows.isEmpty && refused.isEmpty) return;
    final before = Map.of(_rows);
    _rows.removeWhere((_, r) => sent[r.entity]?.contains(r.id) ?? false);
    for (final r in refused) {
      final key = '${r.entity}/${r.id}';
      _rows[key] = SyncRefusal(entity: r.entity, id: r.id, reason: r.reason, times: (before[key]?.times ?? 0) + 1);
    }
    await _save();
  }

  /// Forgets rows that no longer exist here.
  Future<void> forget(String entity, Iterable<String> ids) async {
    final gone = {for (final id in ids) '$entity/$id'};
    if (gone.isEmpty) return;
    _rows.removeWhere((key, _) => gone.contains(key));
    await _save();
  }

  Future<void> _save() => _rows.isEmpty
      ? _prefs.remove(_key)
      : _prefs.setString(_key, jsonEncode([for (final r in _rows.values) r.toJson()]));
}

/// Which rows of [request] a server that checks a request as a whole (one bad
/// row fails all of it with a 400) complained about. They are taken out of
/// [request]. Empty when the answer does not say.
List<SyncRefusal> takeOutInvalidRows(http.Response response, Map<String, dynamic> request) {
  Object? body;
  try {
    body = jsonDecode(response.body);
  } catch (_) {}
  final details = body is Map ? body['details'] : null;
  if (details is! List) return const [];
  final bad = <String, Map<int, String>>{};
  for (final d in details.whereType<Map>()) {
    final path = '${d['path']}'.split('.');
    final index = path.length < 2 ? null : int.tryParse(path[1]);
    final rows = request[path.first];
    if (index == null || rows is! List || index < 0 || index >= rows.length) continue;
    final tooLong = RegExp(r'too big|too long|at most|<=', caseSensitive: false).hasMatch('${d['message']}');
    final field = path.length > 2 ? ':${path[2]}' : '';
    (bad[path.first] ??= {}).putIfAbsent(index, () => '${tooLong ? 'too_long' : 'invalid'}$field');
  }
  final out = <SyncRefusal>[];
  for (final MapEntry(key: entity, value: rows) in bad.entries) {
    final list = request[entity] as List;
    request[entity] = [
      for (var i = 0; i < list.length; i++)
        if (!rows.containsKey(i)) list[i],
    ];
    for (final MapEntry(key: index, value: reason) in rows.entries) {
      final id = (list[index] as Map)['id'];
      // A recorded deletion or a document has no row to show.
      if (id is String && entity != 'deletions') out.add(SyncRefusal(entity: entity, id: id, reason: reason));
    }
  }
  // Something has to be gone, or the same request would go again for ever.
  return out.isEmpty && bad.isNotEmpty ? const [SyncRefusal(entity: '', id: '', reason: 'invalid')] : out;
}
