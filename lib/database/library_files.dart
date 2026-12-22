import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Which recipe library this device has open, and which account each one
/// belongs to.
///
/// There is one library until somebody signs in with another account and
/// keeps the two apart. The first one stays the file it always was
/// (`recipespellbook.sqlite` in Documents); each further one is a file of its
/// own. None is ever deleted here: signing back in opens it again.
abstract final class LibraryFiles {
  static const mainKey = 'main';
  static const _currentPref = 'library_current';
  static const _ownersPref = 'library_owners';
  static const _knownPref = 'library_known';
  static const _stashPref = 'library_prefs_';

  /// Preferences that are really part of a library: they move with it.
  static const _libraryPrefs = [
    'pantry_items', 'pantry_item_info', 'pantry_basics', 'pantry_updated_at', //
    'cook_history_v1', 'shoppingLastListId', 'current_cookbook_id',
    'communityCookbookUpdatesCheckedAt',
  ];

  static Future<String> current() async =>
      (await SharedPreferences.getInstance()).getString(_currentPref) ?? mainKey;

  /// Account id to library.
  static Future<Map<String, String>> owners() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_ownersPref);
      return raw == null ? {} : (jsonDecode(raw) as Map).cast<String, String>();
    } catch (_) {
      return {};
    }
  }

  static Future<String?> ofUser(String userId) async => (await owners())[userId];

  /// Every library on this device, also one that is nobody's (its account
  /// deleted everything in it).
  static Future<Set<String>> all() async => {
        mainKey,
        await current(),
        ...(await owners()).values,
        ...?(await SharedPreferences.getInstance()).getStringList(_knownPref),
      };

  /// [key] belongs to [userId] from now on, and to nobody else. Somebody who
  /// has a library already keeps that one: it is the only way back to it.
  static Future<void> assign(String userId, String key) async {
    final next = await owners();
    if (next.containsKey(userId)) return;
    next
      ..removeWhere((_, k) => k == key)
      ..[userId] = key;
    await (await SharedPreferences.getInstance()).setString(_ownersPref, jsonEncode(next));
  }

  /// A library for [userId]: one that is nobody's any more, else a new, empty
  /// one. The name says nothing about them.
  static Future<String> createFor(String userId) async {
    final taken = await all();
    final free = taken.difference({await current(), ...(await owners()).values}).firstOrNull;
    if (free != null) {
      await assign(userId, free);
      return free;
    }
    var n = 2;
    while (taken.contains('library$n')) {
      n++;
    }
    await (await SharedPreferences.getInstance())
        .setStringList(_knownPref, [...taken.where((k) => k != mainKey), 'library$n']);
    await assign(userId, 'library$n');
    return 'library$n';
  }

  /// Makes [key] the library that is opened next. The caller closes the one
  /// in use and opens the database again (see library_provider.dart).
  static Future<void> select(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final from = await current();
    if (from == key) return;
    await prefs.setString('$_stashPref$from', jsonEncode({
      for (final pref in _libraryPrefs)
        if (prefs.get(pref) != null) pref: prefs.get(pref),
    }));
    Map<String, dynamic> kept;
    try {
      kept = jsonDecode(prefs.getString('$_stashPref$key') ?? '{}') as Map<String, dynamic>;
    } catch (_) {
      kept = {};
    }
    for (final pref in _libraryPrefs) {
      switch (kept[pref]) {
        case final String v:
          await prefs.setString(pref, v);
        case final int v:
          await prefs.setInt(pref, v);
        case final bool v:
          await prefs.setBool(pref, v);
        default:
          await prefs.remove(pref);
      }
    }
    await prefs.setString(_currentPref, key);
  }

  /// "Delete all data" clears every preference. What says which library is
  /// whose has to outlive it, or another person's library would be lost.
  static Future<Future<void> Function()> keepAcrossWipe() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await current();
    final others = await owners()
      ..removeWhere((_, k) => k == key);
    final known = (await all()).where((k) => k != mainKey).toList();
    final stashes = {
      for (final k in {...known, mainKey}.difference({key}))
        if (prefs.getString('$_stashPref$k') case final String s) '$_stashPref$k': s,
    };
    return () async {
      if (key != mainKey) await prefs.setString(_currentPref, key);
      if (known.isNotEmpty) await prefs.setStringList(_knownPref, known);
      if (others.isNotEmpty) await prefs.setString(_ownersPref, jsonEncode(others));
      for (final e in stashes.entries) {
        await prefs.setString(e.key, e.value);
      }
    };
  }
}
