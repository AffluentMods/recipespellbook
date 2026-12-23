import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../database/seeded_defaults.dart';
import 'auth_service.dart';
import 'sync_refusals.dart';
import 'collab_service.dart';
import 'sync_service.dart';
import '../utils/friendly_error.dart';
import '../utils/app_text.dart';

const _apiUrl = String.fromEnvironment('API_URL', defaultValue: 'https://api.recipespellbook.app');

// ════════════════════════════════════════════
//  MODELS
// ════════════════════════════════════════════

class FamilyMemberInfo {
  final String userId;
  final String? name;
  final String? email;
  final String? avatarUrl;
  final String? tier;
  final String role;
  final DateTime? joinedAt;

  /// Uses the family pantry ("Share my pantry").
  final bool sharePantry;

  const FamilyMemberInfo({
    required this.userId, this.name, this.email, this.avatarUrl,
    this.tier, required this.role, this.joinedAt, this.sharePantry = false,
  });

  factory FamilyMemberInfo.fromJson(Map<String, dynamic> json) => FamilyMemberInfo(
    userId: json['userId'] as String,
    name: json['name'] as String?,
    email: json['email'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    tier: json['tier'] as String?,
    role: json['role'] as String? ?? 'member',
    joinedAt: json['joinedAt'] != null ? DateTime.tryParse(json['joinedAt'] as String) : null,
    sharePantry: json['sharePantry'] == true,
  );

  String get displayName => name ?? email?.split('@').first ?? AppText.current.shareUnknownMember;
  bool get isOwner => role == 'owner';
  bool get isAdmin => role == 'admin' || role == 'owner';
}

class FamilyInfo {
  final String id;
  final String name;
  final String ownerId;
  final String inviteCode;
  final int maxMembers;
  final String myRole;
  final List<FamilyMemberInfo> members;
  final DateTime? createdAt;

  const FamilyInfo({
    required this.id, required this.name, required this.ownerId,
    required this.inviteCode, required this.maxMembers, required this.myRole,
    required this.members, this.createdAt,
  });

  factory FamilyInfo.fromJson(Map<String, dynamic> json) => FamilyInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    ownerId: json['ownerId'] as String,
    inviteCode: json['inviteCode'] as String,
    maxMembers: json['maxMembers'] as int? ?? 30,
    myRole: json['myRole'] as String? ?? 'member',
    members: (json['members'] as List?)?.map((m) => FamilyMemberInfo.fromJson(m)).toList() ?? [],
    createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
  );

  bool get isOwner => myRole == 'owner';
  bool get isAdmin => myRole == 'admin' || myRole == 'owner';
  bool get isFull => members.length >= maxMembers;
  String get shareLink => 'https://recipespellbook.app/family/join/$inviteCode';

  /// Other members (not me)
  List<FamilyMemberInfo> otherMembers(String myUserId) =>
      members.where((m) => m.userId != myUserId).toList();
}

/// A share grant on a specific resource → specific family member.
class FamilyShareInfo {
  final String id;
  final String resourceType; // 'cookbook' | 'shopping_list'
  final String resourceId;
  final String permission;   // cookbook: read|add|edit  list: read|add|full
  final String? ownerName;
  final String? ownerAvatarUrl;
  final String? sharedWithName;
  final String? sharedWithEmail;
  final String? sharedWithAvatarUrl;

  const FamilyShareInfo({
    required this.id, required this.resourceType, required this.resourceId,
    required this.permission, this.ownerName, this.ownerAvatarUrl,
    this.sharedWithName, this.sharedWithEmail, this.sharedWithAvatarUrl,
  });

  factory FamilyShareInfo.fromJson(Map<String, dynamic> json) {
    final owner = json['owner'] as Map<String, dynamic>?;
    final shared = json['sharedWith'] as Map<String, dynamic>?;
    return FamilyShareInfo(
      id: json['id'] as String,
      resourceType: json['resourceType'] as String,
      resourceId: json['resourceId'] as String,
      permission: json['permission'] as String,
      ownerName: owner?['name'] as String?,
      ownerAvatarUrl: owner?['avatarUrl'] as String?,
      sharedWithName: shared?['name'] as String?,
      sharedWithEmail: shared?['email'] as String?,
      sharedWithAvatarUrl: shared?['avatarUrl'] as String?,
    );
  }

  bool get isCookbook => resourceType == 'cookbook';
  bool get isShoppingList => resourceType == 'shopping_list';
}

/// Why a family / invite request failed, so the UI can offer the right fix
/// (sign in again, upgrade, try another code…) instead of a generic error.
enum InviteErrorKind {
  /// Not signed in on this device.
  signedOut,

  /// Signed in, but the server rejected the session (401) — sign in again.
  sessionExpired,

  /// The signed-in user's plan doesn't include this (403).
  subscriptionRequired,

  /// The owner's plan lapsed, so the shared item can't sync to members.
  ownerSubscriptionRequired,

  /// Unknown / expired code, or the shared item was deleted.
  notFound,

  /// A one-time copy link was used where a live invite was expected.
  notCollab,

  /// The family has no free seats.
  familyFull,

  /// Already in a different family (must leave it first).
  alreadyInFamily,

  /// No connection / server unreachable.
  network,

  /// Anything else — see the accompanying server message.
  other,
}

/// Details of a family invite, shown before joining ("Join the Smiths?").
class FamilyInvitePreview {
  final String familyName;
  final String? ownerName;
  final String? ownerAvatarUrl;
  final int memberCount;
  final int maxMembers;
  final bool isFull;
  final bool alreadyMember;

  /// Name of the family the user is already in, when it's a different one.
  final String? currentFamilyName;

  const FamilyInvitePreview({
    required this.familyName, this.ownerName, this.ownerAvatarUrl,
    required this.memberCount, required this.maxMembers, required this.isFull,
    this.alreadyMember = false, this.currentFamilyName,
  });

  factory FamilyInvitePreview.fromJson(Map<String, dynamic> json) {
    final count = (json['memberCount'] as num?)?.toInt() ?? 0;
    final max = (json['maxMembers'] as num?)?.toInt() ?? 30;
    return FamilyInvitePreview(
      familyName: (json['familyName'] as String?) ?? '',
      ownerName: json['ownerName'] as String?,
      ownerAvatarUrl: json['ownerAvatarUrl'] as String?,
      memberCount: count,
      maxMembers: max,
      isFull: (json['isFull'] as bool?) ?? count >= max,
      alreadyMember: (json['alreadyMember'] as bool?) ?? false,
      currentFamilyName: json['currentFamilyName'] as String?,
    );
  }
}

/// A successful collaboration join.
class ShareJoinInfo {
  final String resourceType;
  final String resourceId;
  final String permission;

  /// The link is the current user's own — nothing was joined.
  final bool isOwner;

  const ShareJoinInfo({
    required this.resourceType, required this.resourceId,
    required this.permission, this.isOwner = false,
  });
}

/// A share link: a one-time copy (24 hours) or a live invite to join.
class ShareLinkInfo {
  final String code;
  final String url;
  final String resourceType;
  final String resourceId;
  final DateTime expiresAt;
  final DateTime? createdAt;

  /// What people who join through a live link may do; null for a one-time
  /// link and from a server that does not say.
  final String? permission;

  /// 'collab' or 'snapshot'; null from a server that does not say.
  final String? kind;

  const ShareLinkInfo({
    required this.code, required this.url, this.resourceType = '',
    this.resourceId = '', required this.expiresAt, this.createdAt, this.permission, this.kind,
  });

  /// An invite people join through, until it is turned off. One-time links
  /// last a day and live ones a century, which tells them apart on a server
  /// that does not send the kind.
  bool get isLive =>
      kind != null ? kind == 'collab' : expiresAt.difference(DateTime.now()) > const Duration(days: 30);

  /// Older links spell the shopping list type differently.
  bool isFor(String type, String id) =>
      resourceId == id && (resourceType == type || (type == 'shopping_list' && resourceType == 'shoppingList'));

  // The POST /v1/share response only returns { code, url, expiresAt }; the
  // list endpoint adds resourceType/resourceId. Tolerate either — casting a
  // missing field to a non-null String used to throw and silently drop the
  // whole link (falling back to a plain title share).
  factory ShareLinkInfo.fromJson(Map<String, dynamic> json) => ShareLinkInfo(
    code: json['code'] as String,
    url: json['url'] as String,
    resourceType: (json['resourceType'] as String?) ?? '',
    resourceId: (json['resourceId'] as String?) ?? '',
    expiresAt: DateTime.parse(json['expiresAt'] as String),
    createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? ''),
    permission: json['permission'] as String?,
    kind: json['kind'] as String?,
  );
}

// ════════════════════════════════════════════
//  FAMILY SERVICE
// ════════════════════════════════════════════

class FamilyService {
  FamilyService._();
  static final instance = FamilyService._();

  final _auth = AuthService.instance;

  FamilyInfo? _cachedFamily;
  FamilyInfo? get currentFamily => _cachedFamily;
  bool get isInFamily => _cachedFamily != null;

  /// Clear cached family info on sign-out or account switch.
  void reset() {
    _cachedFamily = null;
  }

  // ────────────────────────────────────
  //  FAMILY CRUD
  // ────────────────────────────────────

  /// The family I am in, or null when there is none or it could not be
  /// loaded. Where that matters, use [loadFamily].
  Future<FamilyInfo?> getFamily() async => (await loadFamily()).family;

  /// The family I am in. [failed]: it could not be loaded, so whether there
  /// is one is not known; what was known before is kept.
  Future<({FamilyInfo? family, bool failed})> loadFamily() async {
    try {
      final response = await _auth.get('/v1/family');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['family'] != null) {
          _cachedFamily = FamilyInfo.fromJson(data['family']);
        } else {
          _cachedFamily = null;
        }
        return (family: _cachedFamily, failed: false);
      }
    } catch (e) { debugPrint('[Family] getFamily: $e'); }
    return (family: _cachedFamily, failed: true);
  }

  /// Create a family owned by the current user. On failure [error] says why;
  /// [message] carries the server's wording for [InviteErrorKind.other].
  Future<({bool success, InviteErrorKind? error, String? message, FamilyInfo? family})>
      createFamily(String name) async {
    if (!_auth.isSignedIn) {
      return (success: false, error: InviteErrorKind.signedOut, message: null, family: null);
    }
    try {
      final response = await _auth.post('/v1/family', {'name': name});
      if (response.statusCode == 201) {
        _cachedFamily = FamilyInfo.fromJson(jsonDecode(response.body)['family']);
        return (success: true, error: null, message: null, family: _cachedFamily);
      }
      final (kind, message) = _classifyError(response, forbidden: InviteErrorKind.subscriptionRequired);
      return (success: false, error: kind, message: message, family: null);
    } catch (e) {
      return (success: false, error: InviteErrorKind.network, message: null, family: null);
    }
  }

  /// Join the family with [inviteCode]. Joining never needs a paid plan — the
  /// owner's plan covers the family — so a 403 here is NOT "subscription
  /// required" (it's e.g. a disabled account); 401 means the session expired.
  Future<({bool success, InviteErrorKind? error, String? message, String? familyName})>
      joinFamily(String inviteCode) async {
    if (!_auth.isSignedIn) {
      return (success: false, error: InviteErrorKind.signedOut, message: null, familyName: null);
    }
    try {
      final response = await _auth.post('/v1/family/join', {'inviteCode': inviteCode.trim()});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await getFamily();
        return (success: true, error: null, message: null, familyName: data['familyName'] as String?);
      }
      final (kind, message) = _classifyError(response);
      return (success: false, error: kind, message: message, familyName: null);
    } catch (e) {
      return (success: false, error: InviteErrorKind.network, message: null, familyName: null);
    }
  }

  /// Look up a family invite before joining it. [unsupported] is true when the
  /// server predates the preview endpoint — callers can still offer to join.
  Future<({FamilyInvitePreview? preview, InviteErrorKind? error, bool unsupported})>
      previewFamilyInvite(String inviteCode) async {
    if (!_auth.isSignedIn) {
      return (preview: null, error: InviteErrorKind.signedOut, unsupported: false);
    }
    try {
      final r = await _auth.get('/v1/family/invite/${Uri.encodeComponent(inviteCode.trim())}');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        return (
          preview: FamilyInvitePreview.fromJson(data['invite'] as Map<String, dynamic>),
          error: null,
          unsupported: false,
        );
      }
      // Our 404 is JSON ({error, code}); Express's own "Cannot GET" 404 for an
      // unknown route is HTML — that means an older server without previews.
      if (r.statusCode == 404 && _errorBody(r) == null) {
        return (preview: null, error: null, unsupported: true);
      }
      final (kind, _) = _classifyError(r);
      return (preview: null, error: kind, unsupported: false);
    } catch (e) {
      debugPrint('[Family] previewInvite: $e');
      return (preview: null, error: InviteErrorKind.network, unsupported: false);
    }
  }

  /// Check whether [code] is a live share link (public, no auth). Returns the
  /// HTTP status (200 found, 404 unknown, 410 expired) or null when offline.
  Future<int?> probeShareCode(String code) async {
    try {
      final r = await http
          .get(Uri.parse('$_apiUrl/v1/share/${Uri.encodeComponent(code)}'))
          .timeout(const Duration(seconds: 10));
      return r.statusCode;
    } catch (e) {
      debugPrint('[Share] probe: $e');
      return null;
    }
  }

  /// Turns "Share my pantry with the family" on or off. Returns the pantry
  /// the account uses now ('family' or 'personal'), or null when it failed.
  Future<String?> setPantrySharing(bool shared) async {
    try {
      final r = await _auth.put('/v1/sync/pantry/sharing', {'shared': shared});
      if (r.statusCode != 200) {
        debugPrint('[Family] setPantrySharing: HTTP ${r.statusCode}');
        return null;
      }
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      return data['scope'] == 'family' ? 'family' : 'personal';
    } catch (e) {
      debugPrint('[Family] setPantrySharing: $e');
      return null;
    }
  }

  Future<bool> leaveFamily() async {
    try {
      final r = await _auth.post('/v1/family/leave', {});
      if (r.statusCode == 200) { _cachedFamily = null; return true; }
    } catch (e) { debugPrint('[Family] leave: $e'); }
    return false;
  }

  Future<bool> removeMember(String targetUserId) async {
    try {
      final r = await _auth.delete('/v1/family/members/${Uri.encodeComponent(targetUserId)}');
      if (r.statusCode == 200) {
        final codeBefore = _cachedFamily?.inviteCode;
        final family = await getFamily();
        // They know the family code. A newer server changes it by itself.
        if (family != null && family.isOwner && family.inviteCode == codeBefore) await regenerateInviteCode();
        return true;
      }
    } catch (e) { debugPrint('[Family] remove: $e'); }
    return false;
  }

  Future<String?> regenerateInviteCode() async {
    try {
      final r = await _auth.post('/v1/family/regenerate-code', {});
      if (r.statusCode == 200) { await getFamily(); return jsonDecode(r.body)['inviteCode']; }
    } catch (e) {
      logError('Family', e);
    }
    return null;
  }

  Future<bool> updateName(String name) async {
    try {
      final r = await _auth.patch('/v1/family', {'name': name});
      if (r.statusCode == 200) { await getFamily(); return true; }
    } catch (e) {
      logError('Family', e);
    }
    return false;
  }

  Future<bool> deleteFamily() async {
    try {
      final r = await _auth.delete('/v1/family');
      if (r.statusCode == 200) { _cachedFamily = null; return true; }
    } catch (e) {
      logError('Family', e);
    }
    return false;
  }

  // ────────────────────────────────────
  //  FAMILY SHARING (per-resource, per-member)
  // ────────────────────────────────────

  /// Who a cookbook or list I own is shared with; empty when it could not be
  /// loaded (see [loadShares]).
  Future<List<FamilyShareInfo>> getSharesForResource(String resourceType, String resourceId) async =>
      await loadShares(resourceType, resourceId) ?? [];

  /// Who a cookbook or list I own is shared with, or null when that could
  /// not be loaded.
  Future<List<FamilyShareInfo>?> loadShares(String resourceType, String resourceId) async {
    try {
      final r = await _auth.get('/v1/family/shares/${Uri.encodeComponent(resourceType)}/${Uri.encodeComponent(resourceId)}');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['shares'] as List).map((s) => FamilyShareInfo.fromJson(s)).toList();
      }
    } catch (e) { debugPrint('[Family] getShares: $e'); }
    return null;
  }

  /// Get all shares I've granted and received.
  Future<({List<FamilyShareInfo> granted, List<FamilyShareInfo> received})> getAllShares() async {
    try {
      final r = await _auth.get('/v1/family/shares');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (
        granted: (data['granted'] as List).map((s) => FamilyShareInfo.fromJson(s as Map<String, dynamic>)).toList(),
        received: (data['received'] as List).map((s) => FamilyShareInfo.fromJson(s as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) { debugPrint('[Family] getAllShares: $e'); }
    return (granted: <FamilyShareInfo>[], received: <FamilyShareInfo>[]);
  }

  /// Share a resource with a family member.
  /// resourceType: 'cookbook' | 'shopping_list'
  /// permission: cookbook → read|add|edit, list → read|add|full
  Future<FamilyShareInfo?> shareResource({
    required String resourceType,
    required String resourceId,
    required String sharedWithUserId,
    required String permission,
  }) async {
    try {
      final r = await _auth.post('/v1/family/shares', {
        'resourceType': resourceType,
        'resourceId': resourceId,
        'sharedWithUserId': sharedWithUserId,
        'permission': permission,
      });
      if (r.statusCode == 200) {
        return FamilyShareInfo.fromJson(jsonDecode(r.body)['share']);
      }
      debugPrint('[Family] shareResource failed: ${_parseError(r)}');
    } catch (e) { debugPrint('[Family] shareResource: $e'); }
    return null;
  }

  /// Update permission on an existing share.
  Future<bool> updateSharePermission(String shareId, String permission) async {
    try {
      final r = await _auth.patch('/v1/family/shares/${Uri.encodeComponent(shareId)}', {'permission': permission});
      return r.statusCode == 200;
    } catch (e) {
      logError('Family', e);
    }
    return false;
  }

  /// Revoke a share.
  Future<bool> revokeShare(String shareId) async {
    try {
      final r = await _auth.delete('/v1/family/shares/${Uri.encodeComponent(shareId)}');
      return r.statusCode == 200 || r.statusCode == 404;
    } catch (e) {
      logError('Family', e);
    }
    return false;
  }

  /// Takes a person off a cookbook or list of mine. They may still have the
  /// live link and could walk back in, so that goes off too (a newer server
  /// does it by itself). False when either did not go through.
  Future<bool> removePerson(FamilyShareInfo share) async {
    if (!await revokeShare(share.id)) return false;
    return turnOffLiveLinks(share.resourceType, share.resourceId);
  }

  /// Turns off every live link to a cookbook or list of mine.
  Future<bool> turnOffLiveLinks(String resourceType, String resourceId) async {
    final links = await getMyShareLinks();
    if (links == null) return false;
    var ok = true;
    for (final link in links) {
      if (link.isLive && link.isFor(resourceType, resourceId)) ok = await revokeShareLink(link.code) && ok;
    }
    return ok;
  }

  /// Ends all access others have to a cookbook or list of mine: the live
  /// link first, so nobody joins meanwhile, then everyone who is on it.
  /// False when any of it did not go through; then it is still shared.
  Future<bool> stopSharing(String resourceType, String resourceId) async {
    if (!await turnOffLiveLinks(resourceType, resourceId)) return false;
    final shares = await loadShares(resourceType, resourceId);
    if (shares == null) return false;
    var ok = true;
    for (final share in shares) {
      ok = await revokeShare(share.id) && ok;
    }
    if (ok && resourceType == 'shopping_list') await CollabService.instance.unmarkCollab(resourceId);
    return ok;
  }

  /// Whether a cookbook or list is someone else's, shared with me. Null when
  /// the server could not be asked.
  Future<bool?> isSharedWithMe(String resourceType, String resourceId) async {
    try {
      final r = await _auth.get('/v1/family/shares');
      if (r.statusCode != 200) return null;
      return ((jsonDecode(r.body) as Map)['received'] as List? ?? const [])
          .whereType<Map>()
          .any((s) => s['resourceType'] == resourceType && s['resourceId'] == resourceId);
    } catch (e) {
      debugPrint('[Family] isSharedWithMe: $e');
      return null;
    }
  }

  /// Stop being a member of a cookbook or list someone else shares with me
  /// (a family share or a joined invite link alike). True when no share of
  /// it is left for me, also when there was none; false when the server
  /// could not be reached or would not remove it.
  Future<bool> leaveSharedResource(String resourceType, String resourceId) async {
    try {
      final r = await _auth.get('/v1/family/shares');
      if (r.statusCode != 200) return false;
      final received = ((jsonDecode(r.body) as Map)['received'] as List? ?? const []).whereType<Map>();
      for (final share in received) {
        if (share['resourceType'] != resourceType || share['resourceId'] != resourceId) continue;
        final id = share['id'];
        if (id is! String) continue;
        final d = await _auth.delete('/v1/family/shares/${Uri.encodeComponent(id)}');
        if (d.statusCode != 200 && d.statusCode != 404) return false;
      }
      return true;
    } catch (e) {
      debugPrint('[Family] leaveSharedResource: $e');
      return false;
    }
  }

  /// Fetch shared content from family members (for sync).
  Future<Map<String, dynamic>?> getSharedContent({DateTime? since}) async {
    try {
      final sinceParam = since != null ? '?since=${since.toUtc().toIso8601String()}' : '';
      final r = await _auth.get('/v1/family/shared$sinceParam');
      if (r.statusCode == 200) return jsonDecode(r.body);
    } catch (e) { debugPrint('[Family] getSharedContent: $e'); }
    return null;
  }

  // ────────────────────────────────────
  //  ONE-TIME SHARE LINKS
  // ────────────────────────────────────

  /// Create a temporary share link (24h expiry, free).
  /// Create a 24h share link. Pass [snapshot] for a self-contained recipe
  /// share (a frozen copy that works even for unsynced recipes and survives
  /// edits/deletes of the original).
  Future<ShareLinkInfo?> createShareLink(String resourceType, String resourceId,
      {Map<String, dynamic>? snapshot}) async {
    try {
      final body = <String, dynamic>{
        'resourceType': resourceType,
        'resourceId': resourceId,
        if (snapshot != null) 'snapshot': snapshot,
      };
      final r = await _auth.post('/v1/share', body);
      if (r.statusCode == 201) {
        return ShareLinkInfo.fromJson(jsonDecode(r.body));
      }
    } catch (e) { debugPrint('[Share] createLink: $e'); }
    return null;
  }

  /// Create (or reuse) a LIVE-COLLABORATION link with a permission. Anyone who
  /// opens it (signed in) joins the resource as a member.
  /// [resourceType]: 'shopping_list' | 'cookbook'.
  /// [permission]: list → 'read' | 'check' | 'full'; cookbook → 'read' | 'edit'.
  /// For shopping lists, pass [snapshot] ({name, color, items:[...]}) so the
  /// list is published server-side (works on any tier).
  ///
  /// A shopping list can move to a new id on the way (the link's
  /// [ShareLinkInfo.resourceId] says which): every install's default list
  /// has the same id, so an unshared one is first moved to an id of this
  /// account's own, and so is any list the server says another account
  /// holds (409 list_id_taken).
  ///
  /// [rotate] turns the present link off and makes a new one.
  Future<ShareLinkInfo?> createCollabLink(
      String resourceType, String resourceId, String permission,
      {Map<String, dynamic>? snapshot, bool rotate = false}) async {
    try {
      final isList = resourceType == 'shopping_list';
      var id = resourceId;
      if (isList &&
          SeededDefaults.seedIdOf(id) == SeededDefaults.defaultListId &&
          !id.contains('~') &&
          !CollabService.instance.isCollab(id)) {
        id = await SyncService.instance.rekeyList(id) ?? id;
      }
      Future<http.Response> send() => _auth.post('/v1/share', <String, dynamic>{
            'resourceType': resourceType,
            'resourceId': id,
            'kind': 'collab',
            'permission': permission,
            if (snapshot != null) 'snapshot': snapshot,
            if (rotate) 'rotate': true,
          });
      var r = await send();
      if (isList && r.statusCode == 409 && _errorBody(r)?['error'] == 'list_id_taken') {
        final moved = await SyncService.instance.rekeyList(id);
        if (moved != null && moved != id) {
          id = moved;
          r = await send();
        }
      }
      if (r.statusCode == 201) {
        final link = ShareLinkInfo.fromJson(jsonDecode(r.body));
        return ShareLinkInfo(
            code: link.code, url: link.url, resourceType: resourceType, resourceId: id, expiresAt: link.expiresAt,
            permission: permission, kind: 'collab');
      }
      debugPrint('[Share] createCollabLink failed: ${_parseError(r)}');
    } catch (e) { debugPrint('[Share] createCollabLink: $e'); }
    return null;
  }

  /// Join a collaboration invite by code. Returns the resource + granted
  /// permission, or why it failed (expired link, paywalled cookbook, expired
  /// session…) so the caller can offer the right next step.
  Future<({ShareJoinInfo? joined, InviteErrorKind? error, String? message})>
      joinShareLink(String code) async {
    if (!_auth.isSignedIn) {
      return (joined: null, error: InviteErrorKind.signedOut, message: null);
    }
    try {
      final r = await _auth.post('/v1/share/${Uri.encodeComponent(code)}/join', {});
      if (r.statusCode == 200) {
        final d = jsonDecode(r.body) as Map<String, dynamic>;
        return (
          joined: ShareJoinInfo(
            resourceType: d['resourceType'] as String,
            resourceId: d['resourceId'] as String,
            permission: (d['permission'] as String?) ?? 'read',
            isOwner: d['owner'] == true,
          ),
          error: null,
          message: null,
        );
      }
      debugPrint('[Share] join failed (${r.statusCode}): ${_parseError(r)}');
      if (r.statusCode == 400) {
        return (joined: null, error: InviteErrorKind.notCollab, message: null);
      }
      final (kind, message) = _classifyError(r, forbidden: InviteErrorKind.subscriptionRequired);
      return (joined: null, error: kind, message: message);
    } catch (e) {
      debugPrint('[Share] join: $e');
      return (joined: null, error: InviteErrorKind.network, message: null);
    }
  }

  /// Pull collaborative shopping lists shared with me (free channel). Returns
  /// the raw decoded { serverTime, lists, items, members, permissions }.
  Future<Map<String, dynamic>?> collabPull({String? since}) async {
    try {
      final q = since != null ? '?since=${Uri.encodeComponent(since)}' : '';
      final r = await _auth.get('/v1/collab/pull$q');
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (e) { debugPrint('[Collab] pull: $e'); }
    return null;
  }

  /// Push my local changes to collaborative shopping lists (permission-enforced
  /// server-side) and get server changes back in the same shape as [collabPull].
  Future<Map<String, dynamic>?> collabPush({
    required List<Map<String, dynamic>> lists,
    required List<Map<String, dynamic>> items,
    String? since,
  }) async {
    try {
      return await _pushRows('/v1/collab/push', {
        if (since != null) 'since': since,
        'lists': lists,
        'items': items,
      });
    } catch (e) { debugPrint('[Collab] push: $e'); }
    return null;
  }

  /// Whether the server turned down shared items that name their aisle: it is
  /// older than this app. Asked again when the app starts.
  bool _aislesRefused = false;

  /// Posts edits to shared things. An older server turns down all of them for
  /// one row it cannot take; that row is left out and named in `rejected`.
  Future<Map<String, dynamic>?> _pushRows(String path, Map<String, dynamic> body) async {
    final refused = <SyncRefusal>[];
    bool withoutAisles() {
      var found = false;
      for (final item in (body['items'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        if (item.containsKey('category')) {
          item.remove('category');
          found = true;
        }
      }
      return found;
    }

    if (_aislesRefused) withoutAisles();
    while (true) {
      final r = await _auth.post(path, {'clientTime': DateTime.now().toUtc().toIso8601String(), ...body});
      if (r.statusCode == 200) {
        final answer = jsonDecode(r.body) as Map<String, dynamic>;
        if (answer.containsKey('skipped')) _aislesRefused = false;
        return refused.isEmpty
            ? answer
            : {...answer, 'rejected': [...?(answer['rejected'] as List?), for (final row in refused) row.toJson()]};
      }
      if (r.statusCode == 400 && r.body.contains('category') && withoutAisles()) {
        _aislesRefused = true;
        continue;
      }
      final bad = r.statusCode == 400 ? takeOutInvalidRows(r, body) : const <SyncRefusal>[];
      if (bad.isEmpty) {
        debugPrint('[Collab] $path failed: ${_parseError(r)}');
        return null;
      }
      refused.addAll(bad.where((row) => row.id.isNotEmpty));
    }
  }

  /// Push my edits to recipes in shared cookbooks I can edit (server enforces
  /// permission + preserves the owner's userId). [recipes] each carry their
  /// children (ingredients/steps/tags/recipeLinks) inline, same shape as sync.
  Future<Map<String, dynamic>?> collabCookbookPush({
    required List<Map<String, dynamic>> recipes,
    String? since,
  }) async {
    try {
      return await _pushRows('/v1/collab/cookbook-push', {
        if (since != null) 'since': since,
        'recipes': recipes,
      });
    } catch (e) { debugPrint('[Collab] cookbook-push: $e'); }
    return null;
  }

  /// My active share links, or null when they could not be loaded.
  Future<List<ShareLinkInfo>?> getMyShareLinks() async {
    try {
      final r = await _auth.get('/v1/share');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['links'] as List).map((l) => ShareLinkInfo.fromJson(l)).toList();
      }
    } catch (e) { debugPrint('[Share] my links: $e'); }
    return null;
  }

  /// Turn a share link off. One that is gone already counts as off.
  Future<bool> revokeShareLink(String code) async {
    try {
      final r = await _auth.delete('/v1/share/${Uri.encodeComponent(code)}');
      return r.statusCode == 200 || r.statusCode == 404;
    } catch (e) {
      logError('Family', e);
    }
    return false;
  }

  // ────────────────────────────────────

  String _parseError(dynamic response) {
    try {
      return jsonDecode(response.body)['error'] ?? 'Unknown error';
    } catch (_) { return 'Request failed'; }
  }

  /// The decoded JSON error body, or null when the body isn't a JSON object.
  Map<String, dynamic>? _errorBody(http.Response r) {
    try {
      final d = jsonDecode(r.body);
      return d is Map<String, dynamic> ? d : null;
    } catch (_) {
      return null;
    }
  }

  /// Map a failed family / share response to an [InviteErrorKind]. Prefers the
  /// server's machine-readable `code`; falls back to the status for older
  /// servers. [forbidden] is what a code-less 403 means for this endpoint.
  (InviteErrorKind, String?) _classifyError(http.Response r,
      {InviteErrorKind forbidden = InviteErrorKind.other}) {
    final body = _errorBody(r);
    final message = body?['error'] as String?;
    switch (body?['code']) {
      case 'invalid_code' || 'not_found' || 'resource_gone':
        return (InviteErrorKind.notFound, message);
      case 'family_full':
        return (InviteErrorKind.familyFull, message);
      case 'already_in_family':
        return (InviteErrorKind.alreadyInFamily, message);
      case 'subscription_required':
        return (InviteErrorKind.subscriptionRequired, message);
      case 'owner_subscription_required':
        return (InviteErrorKind.ownerSubscriptionRequired, message);
      case 'not_collab':
        return (InviteErrorKind.notCollab, message);
    }
    switch (r.statusCode) {
      case 401:
        return (InviteErrorKind.sessionExpired, message);
      case 403:
        // requireAuth answers 403 for disabled accounts on every route.
        return (message == 'Account disabled' ? InviteErrorKind.other : forbidden, message);
      case 404 || 410:
        return (InviteErrorKind.notFound, message);
      case 409:
        // Older servers send no code: "Family is full" vs "Already in a family".
        final full = (message ?? '').toLowerCase().contains('full');
        return (full ? InviteErrorKind.familyFull : InviteErrorKind.alreadyInFamily, message);
    }
    return (InviteErrorKind.other, message);
  }
}