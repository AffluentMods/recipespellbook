import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'auth_service.dart';

/// Lightweight admin service for in-app moderation panel.
/// Only works for users with role == 'admin'.
class AdminService {
  AdminService._();
  static final instance = AdminService._();
  final _auth = AuthService.instance;

  /// Check if current user is admin
  bool get isAdmin => _auth.currentUser?.role == 'admin';

  /// Get pending review count (includes reports if available)
  Future<Map<String, int>> getPendingCounts() async {
    try {
      final r = await _auth.get('/v1/admin/stats');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return {
          'pendingReview': (data['pendingReviewCount'] as int?) ?? 0,
          'pendingFlags': (data['pendingFlags'] as int?) ?? 0,
          'pendingReports': (data['pendingReports'] as int?) ?? 0,
          'pendingAccountReports': (data['pendingAccountReports'] as int?) ?? 0,
        };
      }
    } catch (e) {
      debugPrint('[Admin] getPendingCounts: $e');
    }
    return {'pendingReview': 0, 'pendingFlags': 0, 'pendingReports': 0, 'pendingAccountReports': 0};
  }

  /// Everything that waits for a decision: publications, flags, reports and
  /// reported accounts.
  Future<int> getPendingCount() async {
    final counts = await getPendingCounts();
    return counts.values.fold<int>(0, (sum, n) => sum + n);
  }

  // The lists below are null when they could not be loaded, so a failure
  // never looks like "nothing to do".

  /// Get pending publications
  Future<List<Map<String, dynamic>>?> getPendingPublications() async {
    try {
      final r = await _auth.get('/v1/admin/publications?status=pending_review&limit=50');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['publications'] as List).cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('[Admin] getPendingPublications: $e');
    }
    return null;
  }

  /// Get pending flags
  Future<List<Map<String, dynamic>>?> getPendingFlags() async {
    try {
      final r = await _auth.get('/v1/admin/flags?status=pending&limit=50');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['flags'] as List).cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('[Admin] getPendingFlags: $e');
    }
    return null;
  }

  /// Approve a flag (removes the publication)
  Future<bool> approveFlag(String flagId) async {
    try {
      final r = await _auth.post('/v1/admin/flags/${Uri.encodeComponent(flagId)}/approve', {});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Reject a flag (keeps the publication published)
  Future<bool> rejectFlag(String flagId) async {
    try {
      final r = await _auth.post('/v1/admin/flags/${Uri.encodeComponent(flagId)}/reject', {});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Directly approve a pending_review publication (set to published)
  Future<bool> approvePublication(String pubId) async {
    try {
      final r = await _auth.post('/v1/admin/publications/${Uri.encodeComponent(pubId)}/approve', {});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Directly remove a publication
  Future<bool> removePublication(String pubId) async {
    try {
      final r = await _auth.post('/v1/admin/publications/${Uri.encodeComponent(pubId)}/remove', {});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Get pending reports
  Future<List<Map<String, dynamic>>?> getPendingReports() async {
    try {
      final r = await _auth.get('/v1/admin/reports?status=pending&limit=50');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['reports'] as List).cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('[Admin] getPendingReports: $e');
    }
    return null;
  }

  /// Resolve a report ('remove' or 'dismiss')
  Future<bool> resolveReport(String reportId, String action) async {
    try {
      final r = await _auth.post('/v1/admin/reports/${Uri.encodeComponent(reportId)}/resolve', {'action': action});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Get pending account reports
  Future<List<Map<String, dynamic>>?> getPendingAccountReports() async {
    try {
      final r = await _auth.get('/v1/admin/account-reports?status=pending&limit=50');
      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        return (data['reports'] as List).cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('[Admin] getPendingAccountReports: $e');
    }
    return null;
  }

  /// Account reports that were handled (banned or warned), to undo a ban.
  Future<List<Map<String, dynamic>>?> getHandledAccountReports() async {
    try {
      final r = await _auth.get('/v1/admin/account-reports?status=resolved&limit=50');
      if (r.statusCode == 200) {
        return (jsonDecode(r.body)['reports'] as List).cast<Map<String, dynamic>>();
      }
    } catch (e) {
      debugPrint('[Admin] getHandledAccountReports: $e');
    }
    return null;
  }

  /// A publication as it is now, whatever its state, with its recipes,
  /// flags and reports. Null when it could not be loaded.
  Future<Map<String, dynamic>?> getPublication(String pubId) async {
    try {
      final r = await _auth.get('/v1/admin/publications/${Uri.encodeComponent(pubId)}');
      if (r.statusCode == 200) return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('[Admin] getPublication: $e');
    }
    return null;
  }

  /// Lets a banned person back in and brings back what the ban hid. False
  /// when it did not go through (an older server cannot do this).
  Future<bool> unban(String userId) async {
    try {
      final r = await _auth.post('/v1/admin/users/${Uri.encodeComponent(userId)}/unban', {});
      return r.statusCode == 200 || r.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  /// Resolve an account report ('ban', 'warn', 'dismiss')
  Future<bool> resolveAccountReport(String id, String action) async {
    try {
      final r = await _auth.post('/v1/admin/account-reports/${Uri.encodeComponent(id)}/resolve', {'action': action});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
