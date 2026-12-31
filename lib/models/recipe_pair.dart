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

final RegExp _trailingAtHomeSuffix = RegExp(
  r'\s*\(At Home\)\s*$',
  caseSensitive: false,
);

/// Clean display title for a collapsed pair card.
///
/// When [homeTitle] ends with ` (At Home)` (case-insensitive) and [chefTitle]
/// does not, returns [homeTitle] without that redundant suffix so the card
/// pairs the clean dish name with its `"2 versions"` badge. Otherwise returns
/// null to display [homeTitle] unchanged.
String? collapsedPairDisplayTitle(String homeTitle, String chefTitle) {
  if (!_trailingAtHomeSuffix.hasMatch(homeTitle)) return null;
  if (_trailingAtHomeSuffix.hasMatch(chefTitle)) return null;
  final stripped = homeTitle.replaceFirst(_trailingAtHomeSuffix, '').trim();
  return stripped.isEmpty ? null : stripped;
}

/// One entry in a recipe list/grid after collapsing valid `At home | Chef`
/// pairs when both halves are present in the current list.
class CollapsedRecipeEntry<T> {
  final T recipe;
  final String id;
  final bool isCollapsedPair;
  final String? partnerId;
  final String? partnerTitle;
  final String? displayTitleOverride;

  const CollapsedRecipeEntry({
    required this.recipe,
    required this.id,
    this.isCollapsedPair = false,
    this.partnerId,
    this.partnerTitle,
    this.displayTitleOverride,
  });

  /// Whether [targetId] refers to either this entry's recipe or its collapsed
  /// partner.
  bool containsId(String? targetId) =>
      targetId != null && (targetId == id || targetId == partnerId);
}

/// Collapses valid mutual `At home | Chef` pairs when BOTH halves appear in
/// [recipes].
///
/// - When both `home` and `chef` halves are present, emits ONE
///   [CollapsedRecipeEntry] holding the `home` recipe at the earlier position
///   of the two in [recipes] (preserving sort order stability), marked with
///   `isCollapsedPair: true`, `partnerId`, `partnerTitle`, and optional
///   [CollapsedRecipeEntry.displayTitleOverride].
/// - When only one half of a pair is present (e.g. search or filters matched
///   only the Chef version), keeps that single recipe as-is with
///   `isCollapsedPair: false` so matching recipes are never hidden.
/// - Unpaired recipes remain untouched in their original order.
List<CollapsedRecipeEntry<T>> collapsePairedRecipes<T>({
  required List<T> recipes,
  required Map<String, ResolvedRecipePair> pairs,
  required String Function(T recipe) idOf,
  required String Function(T recipe) titleOf,
}) {
  if (recipes.isEmpty || pairs.isEmpty) {
    return [
      for (final r in recipes) CollapsedRecipeEntry<T>(recipe: r, id: idOf(r)),
    ];
  }

  final byId = <String, T>{
    for (final r in recipes) idOf(r): r,
  };
  final emittedHomeIds = <String>{};
  final out = <CollapsedRecipeEntry<T>>[];

  for (final r in recipes) {
    final id = idOf(r);
    final pair = pairs[id];
    if (pair == null || !byId.containsKey(pair.partnerId)) {
      out.add(CollapsedRecipeEntry<T>(recipe: r, id: id));
      continue;
    }

    final homeId = pair.role == PairRole.home ? id : pair.partnerId;
    final chefId = pair.role == PairRole.chef ? id : pair.partnerId;
    if (!emittedHomeIds.add(homeId)) continue;

    final homeRecipe = byId[homeId] as T;
    final chefRecipe = byId[chefId] as T;
    final homeTitle = titleOf(homeRecipe);
    final chefTitle = titleOf(chefRecipe);
    out.add(
      CollapsedRecipeEntry<T>(
        recipe: homeRecipe,
        id: homeId,
        isCollapsedPair: true,
        partnerId: chefId,
        partnerTitle: chefTitle,
        displayTitleOverride: collapsedPairDisplayTitle(homeTitle, chefTitle),
      ),
    );
  }
  return out;
}
