/// Which version of a paired dish a recipe represents.
enum PairRole {
  home('home'),
  chef('chef');

  const PairRole(this.wire);

  /// Wire string stored in JSON (`'home'` or `'chef'`).
  final String wire;

  PairRole get opposite => this == PairRole.home ? PairRole.chef : PairRole.home;

  static PairRole? fromWire(Object? value) => switch (value) {
        'home' => PairRole.home,
        'chef' => PairRole.chef,
        _ => null,
      };
}

/// One recipe's claim to be paired with another version of the same dish.
/// Stored under `pair` inside `recipes.extras_json` as `{"with": id, "as": "home"|"chef"}`.
/// Unknown nested keys inside the `pair` object are preserved across round trips
/// so older app versions never drop metadata saved by newer ones.
class RecipePair {
  final String withId;
  final PairRole role;
  final Map<String, dynamic> _unknown;

  const RecipePair({
    required this.withId,
    required this.role,
    Map<String, dynamic> unknown = const {},
  }) : _unknown = unknown;

  static const _known = {'with', 'as'};

  Map<String, dynamic> toJson() => {
        ..._unknown,
        'with': withId,
        'as': role.wire,
      };

  static RecipePair? fromJson(Object? json) {
    if (json is! Map) return null;
    final withId = json['with'];
    final role = PairRole.fromWire(json['as']);
    if (withId is! String || withId.trim().isEmpty || role == null) return null;
    final unknown = <String, dynamic>{
      for (final entry in json.entries)
        if (entry.key is String && !_known.contains(entry.key))
          entry.key as String: entry.value,
    };
    return RecipePair(withId: withId, role: role, unknown: unknown);
  }

  RecipePair copyWith({String? withId, PairRole? role}) => RecipePair(
        withId: withId ?? this.withId,
        role: role ?? this.role,
        unknown: _unknown,
      );

  @override
  bool operator ==(Object other) =>
      other is RecipePair && other.withId == withId && other.role == role;

  @override
  int get hashCode => Object.hash(withId, role);

  @override
  String toString() => 'RecipePair(withId: $withId, role: ${role.wire})';
}

/// A verified pair entry for a recipe after checking both sides agree.
class ResolvedRecipePair {
  final String partnerId;
  final PairRole role;

  const ResolvedRecipePair({required this.partnerId, required this.role});

  @override
  bool operator ==(Object other) =>
      other is ResolvedRecipePair &&
      other.partnerId == partnerId &&
      other.role == role;

  @override
  int get hashCode => Object.hash(partnerId, role);

  @override
  String toString() => 'ResolvedRecipePair(partnerId: $partnerId, role: ${role.wire})';
}

/// Resolves per-recipe pair claims into valid, mutual pairs.
///
/// A pair counts only when both recipes exist in [claims] (caller passes only
/// non-deleted recipes), neither names itself, each names the other in
/// [RecipePair.withId], and one is [PairRole.home] while the other is
/// [PairRole.chef]. Anything else is ignored cleanly.
Map<String, ResolvedRecipePair> resolveRecipePairs(Map<String, RecipePair> claims) {
  final resolved = <String, ResolvedRecipePair>{};
  for (final MapEntry(key: id, value: claim) in claims.entries) {
    final partnerId = claim.withId;
    if (id.trim().isEmpty || partnerId.trim().isEmpty || partnerId == id) {
      continue;
    }
    final other = claims[partnerId];
    if (other == null) continue;
    if (other.withId != id) continue;
    if (other.role == claim.role) continue;
    resolved[id] = ResolvedRecipePair(partnerId: partnerId, role: claim.role);
  }
  return resolved;
}
