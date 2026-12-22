import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/admin_service.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/community_image.dart';

/// The reason of a report or flag in words. Reasons this app does not know
/// show as the server wrote them.
String adminReasonText(AppLocalizations l10n, String? reason) {
  switch (reason) {
    case null || '':
      return l10n.adminReasonNone;
    case 'spam':
      return l10n.communityReportSpam;
    case 'inappropriate':
      return l10n.communityReportInappropriate;
    case 'stolen':
      return l10n.communityReportStolen;
    case 'harassment':
      return l10n.reportHarassment;
    case 'other':
      return l10n.communityReportOther;
    case 'bad_text':
      return l10n.adminReasonBadText;
    case 'user_report':
      return l10n.adminReasonUserReport;
  }
  // The photo check did not run (scan_failed, unscanned_image and the like).
  return reason.contains('scan') ? l10n.adminReasonUnscanned : reason;
}

/// Everything in a publication, whatever its state, so a decision is made on
/// what it holds: text, photos, why it is here.
class AdminPublicationReviewScreen extends StatefulWidget {
  final String publicationId;
  final String keepLabel;
  final VoidCallback onKeep;
  final VoidCallback onRemove;

  const AdminPublicationReviewScreen({
    super.key,
    required this.publicationId,
    required this.keepLabel,
    required this.onKeep,
    required this.onRemove,
  });

  @override
  State<AdminPublicationReviewScreen> createState() => _AdminPublicationReviewScreenState();
}

class _AdminPublicationReviewScreenState extends State<AdminPublicationReviewScreen> {
  Map<String, dynamic>? _pub;
  List<CommunityRecipe> _recipes = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pub = await AdminService.instance.getPublication(widget.publicationId);
    final recipes = <CommunityRecipe>[];
    for (final r in (pub?['recipes'] as List?) ?? const []) {
      try {
        recipes.add(CommunityRecipe.fromJson((r as Map).cast<String, dynamic>()));
      } catch (e) {
        debugPrint('[Admin] a recipe could not be read: $e');
      }
    }
    if (!mounted) return;
    setState(() {
      _pub = pub;
      _recipes = recipes;
      _loading = false;
    });
  }

  void _decide(VoidCallback action) {
    Navigator.pop(context);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final pub = _pub;

    if (pub == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(Space.xxl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.communityLoadFailed, textAlign: TextAlign.center),
                      const SizedBox(height: Space.lg),
                      FilledButton.tonal(
                        onPressed: () {
                          setState(() => _loading = true);
                          _load();
                        },
                        child: Text(l10n.actionRetry),
                      ),
                    ],
                  ),
                ),
        ),
      );
    }

    final publisher = pub['publisher'] as Map<String, dynamic>?;
    final publisherName = publisher?['name'] as String? ?? l10n.shareUnknownMember;
    final description = pub['description'] as String? ?? '';
    final tags = pub['tags'] as String? ?? '';
    final flags = _maps(pub['flags']);
    final reports = _maps(pub['reports']);
    final body = TextStyle(fontSize: 15, height: 1.4, color: c.textPrimary);
    final quiet = TextStyle(fontSize: 14, height: 1.4, color: c.textTertiary);

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(backgroundColor: c.surface),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(color: c.surface, border: Border(top: BorderSide(color: c.hairline))),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => _decide(widget.onKeep), child: Text(widget.keepLabel)),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _decide(widget.onRemove),
                    style: FilledButton.styleFrom(
                      backgroundColor: c.destructive,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    ),
                    child: Text(l10n.adminRemove),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Responsive.constrainWidth(
        context,
        maxWidth: 800,
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xxl),
            children: [
              Text(
                pub['title'] as String? ?? l10n.shareUnknownMember,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontSize: 24, fontWeight: FontWeight.w600, color: c.textPrimary),
              ),
              Text(l10n.adminByPublisher(publisherName, _recipes.length), style: quiet),
              for (final (entries, title) in [(flags, l10n.adminPendingFlags), (reports, l10n.adminUserReports)])
                if (entries.isNotEmpty) ...[
                  _Heading(title),
                  for (final e in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.sm),
                      child: Text(
                        [
                          adminReasonText(l10n, e['reason'] as String?),
                          (e['note'] ?? e['details'] ?? '').toString(),
                        ].where((t) => t.isNotEmpty).join('\n'),
                        style: body,
                      ),
                    ),
                ],
              if (_hasPath(pub['imagePath'])) ...[
                const SizedBox(height: Space.lg),
                _photo(pub['imagePath'] as String),
              ],
              if (description.isNotEmpty) ...[
                const SizedBox(height: Space.md),
                Text(description, style: body),
              ],
              if (tags.isNotEmpty) ...[
                const SizedBox(height: Space.sm),
                Text(tags, style: quiet),
              ],
              for (final recipe in _recipes) ..._recipe(recipe, body, quiet),
            ],
          ),
        ),
      ),
    );
  }

  static List<Map<String, dynamic>> _maps(Object? list) =>
      [for (final e in (list as List?) ?? const []) if (e is Map) e.cast<String, dynamic>()];

  static bool _hasPath(Object? path) => path is String && path.isNotEmpty;

  Widget _photo(String path) => Padding(
        padding: const EdgeInsets.only(bottom: Space.sm),
        child: ClipRRect(
          borderRadius: Radii.lgAll,
          child: CommunityImage(
            publicationId: widget.publicationId,
            imagePath: path,
            height: 220,
            width: double.infinity,
            fit: BoxFit.contain,
            flatPlaceholder: true,
            memCacheWidth: 1200,
          ),
        ),
      );

  List<Widget> _recipe(CommunityRecipe r, TextStyle body, TextStyle quiet) => [
        _Heading(r.title),
        if (_hasPath(r.imagePath)) _photo(r.imagePath!),
        if (r.description?.isNotEmpty ?? false) Text(r.description!, style: body),
        const SizedBox(height: Space.sm),
        for (final i in r.ingredients)
          Text(
            [i.amount, i.unit, i.name, if (i.notes != '__header__') i.notes]
                .whereType<String>()
                .where((t) => t.isNotEmpty)
                .join(' '),
            style: body,
          ),
        const SizedBox(height: Space.sm),
        for (final s in r.steps) ...[
          Text(s.instruction, style: body),
          const SizedBox(height: Space.xs),
          if (_hasPath(s.imagePath)) _photo(s.imagePath!),
        ],
        if (r.tags.isNotEmpty) Text(r.tags.join(', '), style: quiet),
        if (r.notes?.isNotEmpty ?? false) Text(r.notes!, style: body),
        if (r.sourceUrl?.isNotEmpty ?? false) Text(r.sourceUrl!, style: quiet),
      ];
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Space.xl, bottom: Space.sm),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontSize: 18, fontWeight: FontWeight.w600, color: context.appColors.textPrimary),
        ),
      );
}
