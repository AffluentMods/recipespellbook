import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Someone the signed-in person blocked in the Community.
class BlockedPerson {
  final String id;
  final String? name;
  final String? avatarUrl;
  final DateTime? blockedAt;

  /// The server knows about it, so it counts on every device. False while it
  /// only hides them here (no connection, or a server without blocks yet).
  final bool saved;

  const BlockedPerson({required this.id, this.name, this.avatarUrl, this.blockedAt, this.saved = false});

  BlockedPerson asSaved() =>
      BlockedPerson(id: id, name: name, avatarUrl: avatarUrl, blockedAt: blockedAt, saved: true);

  Map<String, dynamic> toJson() => {
        'userId': id,
        if (name != null) 'name': name,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (blockedAt != null) 'createdAt': blockedAt!.toIso8601String(),
        'saved': saved,
      };

  static BlockedPerson? fromJson(Object? json, {bool? saved}) {
    if (json is! Map) return null;
    final id = json['userId'];
    if (id is! String || id.isEmpty) return null;
    return BlockedPerson(
      id: id,
      name: json['name'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      blockedAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      saved: saved ?? json['saved'] == true,
    );
  }
}

/// How asking the server for the blocked people went. [unsupported]: the
/// server has no blocks yet, so the list is what this device keeps.
enum BlockListState { loaded, unsupported, failed }

/// The people this account blocked. What this device knows is kept locally
/// and applied at once; the server's list is the same on every device. A
/// block the server could not take is sent again with the next [refresh].
class CommunityBlocks extends ChangeNotifier {
  CommunityBlocks._();
  static final instance = CommunityBlocks._();

  static const _keyPrefix = 'communityBlocks:';

  final _auth = AuthService.instance;

  /// The account [_people] belongs to.
  String? _account;
  Map<String, BlockedPerson> _people = {};

  /// Goes up with every block and unblock, so an answer that was on its way
  /// meanwhile does not undo it.
  int _changes = 0;

  String? get _me => _auth.currentUser?.id;

  /// Whether [userId] is blocked by the account signed in now.
  bool isBlocked(String? userId) =>
      userId != null && _account != null && _account == _me && _people.containsKey(userId);

  BlockedPerson? personFor(String userId) => isBlocked(userId) ? _people[userId] : null;

  /// Newest first.
  List<BlockedPerson> get people {
    if (_account == null || _account != _me) return const [];
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    return _people.values.toList()
      ..sort((a, b) => (b.blockedAt ?? epoch).compareTo(a.blockedAt ?? epoch));
  }

  /// Reads what this device keeps for the signed-in account, once.
  Future<void> ensureLoaded() async {
    final me = _me;
    if (me == _account) return;
    final people = me == null ? <String, BlockedPerson>{} : await _read(me);
    // The account changed, or another call was first.
    if (me != _me || me == _account) return;
    _account = me;
    _people = people;
    notifyListeners();
  }

  /// Brings the list up to date with the server, and sends it the blocks it
  /// does not have yet.
  Future<BlockListState> refresh() async {
    await ensureLoaded();
    final me = _me;
    if (me == null) return BlockListState.failed;
    final before = _changes;
    try {
      final r = await _auth.get('/v1/community/blocks');
      if (me != _me) return BlockListState.failed;
      if (r.statusCode == 404 || r.statusCode == 405) return BlockListState.unsupported;
      if (r.statusCode != 200) return BlockListState.failed;
      final list = (jsonDecode(r.body) as Map<String, dynamic>)['blocks'];
      if (list is! List) return BlockListState.failed;
      if (before == _changes) {
        final fromServer = <String, BlockedPerson>{};
        for (final entry in list) {
          final person = BlockedPerson.fromJson(entry, saved: true);
          if (person != null) fromServer[person.id] = person;
        }
        final waiting = [
          for (final p in _people.values)
            if (!p.saved && !fromServer.containsKey(p.id)) p,
        ];
        _people = {...fromServer, for (final p in waiting) p.id: p};
        await _changed(me);
        for (final p in waiting) {
          await _send(p, me);
        }
      }
      return BlockListState.loaded;
    } catch (e) {
      debugPrint('[Community] blocks: $e');
      return BlockListState.failed;
    }
  }

  /// Blocks [userId]. They disappear from this device at once whatever the
  /// server says; true when the server saved it for every device.
  Future<bool> block({required String userId, String? name, String? avatarUrl}) async {
    await ensureLoaded();
    final me = _me;
    if (me == null || userId.isEmpty || userId == me) return false;
    final person = BlockedPerson(id: userId, name: name, avatarUrl: avatarUrl, blockedAt: DateTime.now());
    _changes++;
    _people[userId] = person;
    await _changed(me);
    final saved = await _send(person, me);
    if (!saved) {
      // A server without blocks still knows follows: stop hearing from them.
      try {
        await _auth.delete('/v1/community/creator/${Uri.encodeComponent(userId)}/follow');
      } catch (_) {}
    }
    return saved;
  }

  /// Unblocks [userId]. False when the server could not be told, and then
  /// they stay blocked.
  Future<bool> unblock(String userId) async {
    await ensureLoaded();
    final me = _me;
    final person = personFor(userId);
    if (me == null || person == null) return true;
    var gone = false;
    try {
      final r = await _auth.delete('/v1/community/blocks/${Uri.encodeComponent(userId)}');
      gone = (r.statusCode >= 200 && r.statusCode < 300) || r.statusCode == 404;
    } catch (e) {
      debugPrint('[Community] unblock: $e');
    }
    if (me != _me) return false;
    // One that only ever hid them here goes without the server.
    if (!gone && person.saved) return false;
    _changes++;
    _people.remove(userId);
    await _changed(me);
    return true;
  }

  Future<bool> _send(BlockedPerson person, String me) async {
    try {
      final r = await _auth.post('/v1/community/blocks', {'userId': person.id});
      final ok = (r.statusCode >= 200 && r.statusCode < 300) || r.statusCode == 409;
      if (ok && me == _account && _people.containsKey(person.id)) {
        _people[person.id] = person.asSaved();
        await _write(me);
      }
      return ok;
    } catch (e) {
      debugPrint('[Community] block: $e');
      return false;
    }
  }

  Future<void> _changed(String me) async {
    notifyListeners();
    await _write(me);
  }

  Future<Map<String, BlockedPerson>> _read(String me) async {
    final out = <String, BlockedPerson>{};
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_keyPrefix$me');
      if (raw == null) return out;
      for (final entry in jsonDecode(raw) as List) {
        final person = BlockedPerson.fromJson(entry);
        if (person != null) out[person.id] = person;
      }
    } catch (e) {
      debugPrint('[Community] read blocks: $e');
    }
    return out;
  }

  Future<void> _write(String me) async {
    if (me != _account) return;
    final text = jsonEncode([for (final p in _people.values) p.toJson()]);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_keyPrefix$me', text);
    } catch (e) {
      debugPrint('[Community] save blocks: $e');
    }
  }

  /// Test hook: forget what is in memory, as a fresh start does.
  @visibleForTesting
  void debugReset() {
    _account = null;
    _people = {};
  }
}
