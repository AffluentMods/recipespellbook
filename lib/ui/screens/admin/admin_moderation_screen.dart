import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../l10n/app_localizations.dart';
import '../../../services/admin_service.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import 'admin_publication_review_screen.dart';
import '../../../theme/app_colors.dart';

class AdminModerationScreen extends StatefulWidget {
  const AdminModerationScreen({super.key});

  @override
  State<AdminModerationScreen> createState() => _AdminModerationScreenState();
}

class _AdminModerationScreenState extends State<AdminModerationScreen> {
  final _admin = AdminService.instance;
  List<Map<String, dynamic>> _pendingPubs = [];
  List<Map<String, dynamic>> _pendingFlags = [];
  List<Map<String, dynamic>> _pendingReports = [];
  List<Map<String, dynamic>> _pendingAccountReports = [];
  List<Map<String, dynamic>> _handledAccountReports = [];

  /// One of the lists did not load: never "all clear" then.
  bool _loadFailed = false;
  bool _loading = true;
  bool _canGoBack = false;

  @override
  void initState() {
    super.initState();
    _load();
    // Delay back button to prevent accidental closure from tap spam
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _canGoBack = true);
    });
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      _admin.getPendingPublications(),
      _admin.getPendingFlags(),
      _admin.getPendingReports(),
      _admin.getPendingAccountReports(),
      _admin.getHandledAccountReports(),
    ]);
    if (mounted) {
      setState(() {
        _pendingPubs = results[0] ?? [];
        _pendingFlags = results[1] ?? [];
        _pendingReports = results[2] ?? [];
        _pendingAccountReports = results[3] ?? [];
        _handledAccountReports = _bannable(results[4] ?? []);
        _loadFailed = results.any((r) => r == null);
        _loading = false;
      });
    }
  }

  /// One entry a person, without the ones the server says are not banned.
  static List<Map<String, dynamic>> _bannable(List<Map<String, dynamic>> reports) {
    final seen = <String>{};
    return [
      for (final report in reports)
        if (report['reported'] case final Map reported)
          if (reported['id'] case final String id)
            if (!(reported.containsKey('bannedAt') && reported['bannedAt'] == null) && seen.add(id)) report,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: _canGoBack
            ? IconButton(icon: const Icon(Icons.arrow_back), tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => Navigator.pop(context))
            : const SizedBox.shrink(),
        title: Text(l10n.adminModerationPanel),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: l10n.actionRetry, onPressed: _load),
        ],
      ),
      body: Responsive.constrainWidth(context, child: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Stats header
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _StatChip(label: l10n.adminPendingReview, count: _pendingPubs.length, color: Colors.orange),
                          _StatChip(label: l10n.adminPendingFlags, count: _pendingFlags.length, color: Colors.red),
                          _StatChip(label: l10n.adminPendingReports, count: _pendingReports.length, color: Colors.deepPurple),
                          _StatChip(label: l10n.pendingAccountReports, count: _pendingAccountReports.length, color: Colors.teal),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_loadFailed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Text(l10n.adminLoadPartFailed, style: TextStyle(color: context.appColors.destructive)),
                    ),

                  // Pending publications
                  if (_pendingPubs.isNotEmpty) ...[
                    Text(l10n.adminPendingReview, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._pendingPubs.map((pub) => _PendingPubCard(
                      pub: pub,
                      onOpen: () => _review(
                        pub['id'] as String?,
                        keepLabel: l10n.adminApprove,
                        onKeep: () => _approvePub(pub['id'] as String, _title(pub)),
                        onRemove: () => _removePub(pub['id'] as String, _title(pub)),
                      ),
                      onApprove: () => _approvePub(pub['id'] as String, _title(pub)),
                      onRemove: () => _removePub(pub['id'] as String, _title(pub)),
                    )),
                    const SizedBox(height: 20),
                  ],

                  // User Reports
                  if (_pendingReports.isNotEmpty) ...[
                    Text(l10n.adminUserReports, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._pendingReports.map((report) => _PendingReportCard(
                      report: report,
                      onOpen: () => _review(
                        _pubOf(report)?['id'] as String?,
                        keepLabel: l10n.adminDismissReport,
                        onKeep: () => _resolveReport(report, 'dismiss'),
                        onRemove: () => _resolveReport(report, 'remove'),
                      ),
                      onRemove: () => _resolveReport(report, 'remove'),
                      onDismiss: () => _resolveReport(report, 'dismiss'),
                    )),
                    const SizedBox(height: 20),
                  ],

                  // Pending flags
                  if (_pendingFlags.isNotEmpty) ...[
                    Text(l10n.adminPendingFlags, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._pendingFlags.map((flag) => _PendingFlagCard(
                      flag: flag,
                      onOpen: () => _review(
                        _pubOf(flag)?['id'] as String?,
                        keepLabel: l10n.adminDismissFlag,
                        onKeep: () => _rejectFlag(flag['id'] as String),
                        onRemove: () => _approveFlag(flag),
                      ),
                      onApprove: () => _approveFlag(flag),
                      onReject: () => _rejectFlag(flag['id'] as String),
                    )),
                    const SizedBox(height: 20),
                  ],

                  // Account reports
                  if (_pendingAccountReports.isNotEmpty) ...[
                    Text(l10n.pendingAccountReports, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ..._pendingAccountReports.map((report) => _PendingAccountReportCard(
                      report: report,
                      onOpen: () => _openPerson(report),
                      onBan: () => _resolveAccountReport(report, 'ban'),
                      onWarn: () => _resolveAccountReport(report, 'warn'),
                      onDismiss: () => _resolveAccountReport(report, 'dismiss'),
                    )),
                    const SizedBox(height: 20),
                  ],

                  if (_handledAccountReports.isNotEmpty) ...[
                    Text(l10n.adminHandledReports, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    for (final report in _handledAccountReports)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_personName(report)),
                        subtitle: Text(adminReasonText(l10n, report['reason'] as String?)),
                        trailing: TextButton(onPressed: () => _unban(report), child: Text(l10n.adminUnban)),
                      ),
                    const SizedBox(height: 20),
                  ],

                  if (!_loadFailed && _pendingPubs.isEmpty && _pendingFlags.isEmpty && _pendingReports.isEmpty && _pendingAccountReports.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          children: [
                            Icon(Icons.check_circle, size: 64, color: theme.accentText),
                            const SizedBox(height: 16),
                            Text(l10n.adminAllClear, style: theme.textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text(l10n.adminNoPendingItems, style: TextStyle(color: theme.colorScheme.outline)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ),
    );
  }

  String _title(Map<String, dynamic>? pub) =>
      pub?['title'] as String? ?? AppLocalizations.of(context)!.shareUnknownMember;

  static Map<String, dynamic>? _pubOf(Map<String, dynamic> entry) => entry['publication'] as Map<String, dynamic>?;

  String _personName(Map<String, dynamic> report) {
    final reported = report['reported'] as Map<String, dynamic>?;
    return reported?['name'] as String? ??
        reported?['email'] as String? ??
        AppLocalizations.of(context)!.shareUnknownMember;
  }

  void _openPerson(Map<String, dynamic> report) {
    final id = (report['reported'] as Map<String, dynamic>?)?['id'] as String?;
    if (id != null) context.push('/community/creator/$id');
  }

  /// Opens what was published, to look at before deciding.
  void _review(String? pubId, {required String keepLabel, required VoidCallback onKeep, required VoidCallback onRemove}) {
    if (pubId == null) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => AdminPublicationReviewScreen(
        publicationId: pubId,
        keepLabel: keepLabel,
        onKeep: onKeep,
        onRemove: onRemove,
      ),
    ));
  }

  Future<bool> _confirm({required String title, required String body, required String action}) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: ctx.appColors.destructive,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
    return sure == true && mounted;
  }

  Future<bool> _confirmRemove(String title) {
    final l10n = AppLocalizations.of(context)!;
    return _confirm(title: l10n.adminRemoveTitle(title), body: l10n.adminRemoveBody, action: l10n.adminRemove);
  }

  /// Says how it went and loads the lists again.
  void _done(bool ok, {required String success, required String failure}) {
    if (!mounted) return;
    if (ok) {
      AppSnackbar.success(context, success);
      _load();
    } else {
      AppSnackbar.error(context, failure);
    }
  }

  Future<void> _approvePub(String id, String title) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await _admin.approvePublication(id);
    _done(ok, success: l10n.adminApprovedItem(title), failure: l10n.adminFailedToApprove);
  }

  Future<void> _removePub(String id, String title) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await _confirmRemove(title)) return;
    final ok = await _admin.removePublication(id);
    _done(ok, success: l10n.adminRemovedItem(title), failure: l10n.adminFailedToRemove);
  }

  Future<void> _approveFlag(Map<String, dynamic> flag) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await _confirmRemove(_title(_pubOf(flag)))) return;
    final ok = await _admin.approveFlag(flag['id'] as String);
    _done(ok, success: l10n.adminFlagApproved, failure: l10n.adminFailedToApproveFlag);
  }

  Future<void> _rejectFlag(String id) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await _admin.rejectFlag(id);
    _done(ok, success: l10n.adminFlagRejected, failure: l10n.adminFailedToRejectFlag);
  }

  /// [action] is one the server knows: ban, warn or dismiss.
  Future<void> _resolveAccountReport(Map<String, dynamic> report, String action) async {
    final l10n = AppLocalizations.of(context)!;
    final name = _personName(report);
    if (action == 'ban' &&
        !await _confirm(title: l10n.adminBanTitle(name), body: l10n.adminBanBody, action: l10n.adminBan)) {
      return;
    }
    if (action == 'warn' &&
        !await _confirm(title: l10n.adminWarnTitle(name), body: l10n.adminWarnBody, action: l10n.adminWarn)) {
      return;
    }
    final ok = await _admin.resolveAccountReport(report['id'] as String, action);
    _done(
      ok,
      success: switch (action) {
        'ban' => l10n.adminBanned(name),
        'warn' => l10n.adminWarned(name),
        _ => l10n.accountReportDismissed,
      },
      failure: l10n.adminFailedToResolveReport,
    );
  }

  Future<void> _unban(Map<String, dynamic> report) async {
    final l10n = AppLocalizations.of(context)!;
    final id = (report['reported'] as Map<String, dynamic>)['id'] as String;
    final ok = await _admin.unban(id);
    _done(ok, success: l10n.adminUnbanned(_personName(report)), failure: l10n.adminUnbanFailed);
  }

  Future<void> _resolveReport(Map<String, dynamic> report, String action) async {
    final l10n = AppLocalizations.of(context)!;
    if (action == 'remove' && !await _confirmRemove(_title(_pubOf(report)))) return;
    final ok = await _admin.resolveReport(report['id'] as String, action);
    _done(
      ok,
      success: action == 'remove' ? l10n.adminContentRemovedResolved : l10n.adminReportDismissed,
      failure: l10n.adminFailedToResolveReport,
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatChip({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('$count', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).readable(color), fontSize: 18)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: Theme.of(context).readable(color), fontSize: 12)),
      ]),
    );
  }
}

class _PendingPubCard extends StatelessWidget {
  final Map<String, dynamic> pub;
  final VoidCallback onOpen;
  final VoidCallback onApprove;
  final VoidCallback onRemove;
  const _PendingPubCard({required this.pub, required this.onOpen, required this.onApprove, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unknown = AppLocalizations.of(context)!.shareUnknownMember;
    final title = pub['title'] as String? ?? unknown;
    final publisher = pub['publisher'] as Map<String, dynamic>?;
    final publisherName = publisher?['name'] as String? ?? unknown;
    final recipeCount = pub['recipeCount'] as int? ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context)!.adminByPublisher(publisherName, recipeCount), style: TextStyle(color: theme.colorScheme.outline, fontSize: 12)),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(AppLocalizations.of(context)!.adminOpenAndReview),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(AppLocalizations.of(context)!.adminApprove),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRemove,
                    icon: Icon(Icons.delete, size: 18, color: theme.colorScheme.error),
                    label: Text(AppLocalizations.of(context)!.adminRemove, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onOpen;
  final VoidCallback onRemove;
  final VoidCallback onDismiss;
  const _PendingReportCard({required this.report, required this.onOpen, required this.onRemove, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pub = report['publication'] as Map<String, dynamic>?;
    final l10n = AppLocalizations.of(context)!;
    final unknown = l10n.shareUnknownMember;
    final pubTitle = pub?['title'] as String? ?? unknown;
    final pubId = pub?['id'] as String?;
    final reporter = report['reporter'] as Map<String, dynamic>?;
    final reporterName = reporter?['name'] as String? ?? unknown;
    final reason = adminReasonText(l10n, report['reason'] as String?);
    final details = (report['note'] ?? report['details']) as String? ?? '';
    final createdAt = report['createdAt'] as String?;

    String timeAgo = '';
    if (createdAt != null) {
      try {
        timeAgo = timeago.format(DateTime.parse(createdAt));
      } catch (_) {}
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The title opens what was published.
            InkWell(
              onTap: pubId != null ? onOpen : null,
              child: Row(
                children: [
                  Text('\u{1F6A9} ', style: TextStyle(fontSize: 16)),
                  Expanded(
                    child: Text(
                      pubTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  if (pubId != null) Icon(Icons.open_in_new, size: 14, color: theme.colorScheme.outline),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(AppLocalizations.of(context)!.adminReportedBy(reporterName), style: TextStyle(color: theme.colorScheme.outline, fontSize: 12)),
            const SizedBox(height: 2),
            Text(AppLocalizations.of(context)!.adminReason(reason), style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 13)),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(details, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13)),
            ],
            if (timeAgo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(timeAgo, style: TextStyle(color: theme.colorScheme.outline, fontSize: 11)),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(AppLocalizations.of(context)!.adminOpenAndReview),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onRemove,
                    style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
                    icon: const Icon(Icons.delete, size: 18),
                    label: Text(AppLocalizations.of(context)!.adminRemoveContent),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDismiss,
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(AppLocalizations.of(context)!.adminDismissReport),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingAccountReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback onOpen;
  final VoidCallback onBan;
  final VoidCallback onWarn;
  final VoidCallback onDismiss;
  const _PendingAccountReportCard({
    required this.report,
    required this.onOpen,
    required this.onBan,
    required this.onWarn,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final reported = report['reported'] as Map<String, dynamic>?;
    final reporter = report['reporter'] as Map<String, dynamic>?;
    final reportedName = reported?['name'] as String? ?? l10n.shareUnknownMember;
    final reportedEmail = reported?['email'] as String? ?? '';
    final reporterName = reporter?['name'] as String? ?? l10n.shareUnknownMember;
    final reason = adminReasonText(l10n, report['reason'] as String?);
    final details = (report['note'] ?? report['details']) as String? ?? '';
    final createdAt = report['createdAt'] as String?;

    String timeAgo = '';
    if (createdAt != null) {
      try {
        timeAgo = timeago.format(DateTime.parse(createdAt));
      } catch (_) {}
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person_off, size: 18, color: Colors.teal),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(reportedName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            if (reportedEmail.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(reportedEmail, style: TextStyle(color: theme.colorScheme.outline, fontSize: 11)),
            ],
            const SizedBox(height: 4),
            Text(l10n.adminReportedBy(reporterName), style: TextStyle(color: theme.colorScheme.outline, fontSize: 12)),
            const SizedBox(height: 2),
            Text(l10n.adminReason(reason), style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 13)),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(details, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13)),
            ],
            if (timeAgo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(timeAgo, style: TextStyle(color: theme.colorScheme.outline, fontSize: 11)),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(l10n.adminOpenAndReview),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onBan,
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                  icon: const Icon(Icons.gavel, size: 18),
                  label: Text(l10n.adminBan),
                ),
                OutlinedButton.icon(
                  onPressed: onWarn,
                  icon: const Icon(Icons.warning_amber_rounded, size: 18),
                  label: Text(l10n.adminWarn),
                ),
                OutlinedButton.icon(
                  onPressed: onDismiss,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(l10n.adminDismissReport),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingFlagCard extends StatelessWidget {
  final Map<String, dynamic> flag;
  final VoidCallback onOpen;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  const _PendingFlagCard({required this.flag, required this.onOpen, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final reason = adminReasonText(l10n, flag['reason'] as String?);
    final details = flag['details'] as String? ?? '';
    final pub = flag['publication'] as Map<String, dynamic>?;
    final pubTitle = pub?['title'] as String? ?? l10n.shareUnknownMember;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag, size: 18, color: theme.colorScheme.error),
                const SizedBox(width: 6),
                Expanded(child: Text(pubTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold))),
              ],
            ),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context)!.adminReason(reason), style: TextStyle(color: theme.colorScheme.outline, fontSize: 12)),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(details, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13)),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onOpen,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(AppLocalizations.of(context)!.adminOpenAndReview),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onApprove,
                    style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
                    icon: const Icon(Icons.delete, size: 18),
                    label: Text(AppLocalizations.of(context)!.adminRemoveContent),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(AppLocalizations.of(context)!.adminDismissFlag),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
