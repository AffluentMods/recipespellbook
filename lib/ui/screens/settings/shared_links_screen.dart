import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../services/family_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/share_origin.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/share_link_dialogs.dart';

/// Every share link that works right now, each with the way to turn it off.
class SharedLinksScreen extends ConsumerStatefulWidget {
  const SharedLinksScreen({super.key});

  @override
  ConsumerState<SharedLinksScreen> createState() => _SharedLinksScreenState();
}

class _SharedLinksScreenState extends ConsumerState<SharedLinksScreen> {
  List<ShareLinkInfo>? _links;
  bool _loading = true;
  final _names = <String, String>{};
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final links = await FamilyService.instance.getMyShareLinks();
    for (final link in links ?? const <ShareLinkInfo>[]) {
      final name = await _nameOf(link);
      if (name != null) _names[link.code] = name;
    }
    if (!mounted) return;
    setState(() {
      _links = links?.where((l) => l.expiresAt.isAfter(DateTime.now())).toList();
      _loading = false;
    });
  }

  /// What the link is to, by its name on this device.
  Future<String?> _nameOf(ShareLinkInfo link) async {
    final db = ref.read(databaseProvider);
    final id = link.resourceId;
    switch (link.resourceType) {
      case 'cookbook':
        return (await db.cookbookDao.getCookbookById(id))?.name;
      case 'recipe':
        return (await (db.select(db.recipes)..where((r) => r.id.equals(id))).getSingleOrNull())?.title;
      default:
        return (await (db.select(db.shoppingLists)..where((l) => l.id.equals(id))).getSingleOrNull())?.name;
    }
  }

  Future<void> _turnOff(ShareLinkInfo link) async {
    setState(() => _busy.add(link.code));
    final off = await turnOffShareLink(context, link);
    if (!mounted) return;
    setState(() {
      _busy.remove(link.code);
      if (off) _links = [for (final l in _links!) if (l.code != link.code) l];
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final quiet = TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary);
    final links = _links;

    final Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (links == null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.communityLoadFailed, textAlign: TextAlign.center, style: quiet),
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
      );
    } else {
      final live = links.where((l) => l.isLive).toList();
      final copies = links.where((l) => !l.isLive).toList();
      body = ListView(
        padding: const EdgeInsets.fromLTRB(0, Space.sm, 0, Space.huge),
        children: [
          if (links.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Text(l10n.myShareLinksEmpty, style: quiet),
            ),
          for (final (group, title, about) in [
            (live, l10n.myShareLinksLive, l10n.shareLiveExplained),
            (copies, l10n.myShareLinksCopies, l10n.shareCopyExplained),
          ])
            if (group.isNotEmpty) ...[
              TouchGroupLabel(title),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
                child: Text(about, style: quiet),
              ),
              TouchGroup(children: [for (final link in group) _row(link, l10n, c)]),
              const SizedBox(height: Space.lg),
            ],
        ],
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.myShareLinks),
      body: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: body),
      ),
    );
  }

  Widget _row(ShareLinkInfo link, AppLocalizations l10n, AppColors c) {
    final kind = switch (link.resourceType) {
      'cookbook' => l10n.communityKindCookbook,
      'recipe' => l10n.communityKindRecipe,
      _ => l10n.widgetShoppingListTitle,
    };
    final name = _names[link.code];
    // As wide as its word: a short one would be centred in a wider button.
    final compact = TextButton.styleFrom(minimumSize: const Size(0, 44));
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.sm, Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name ?? kind,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            [
              if (name != null) kind,
              if (!link.isLive) l10n.shareHoursLeft(shareHoursLeft(link)),
              link.url,
            ].join('\n'),
            style: TextStyle(fontSize: 14, height: 1.35, color: c.textTertiary),
          ),
          // Lined up with the words above: a text button pads its label.
          Transform.translate(
            offset: const Offset(-Space.md, 0),
            child: Wrap(
            children: [
              TextButton(
                style: compact,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: link.url));
                  AppSnackbar.success(context, l10n.shareLinkCopied);
                },
                child: Text(l10n.actionCopy),
              ),
              Builder(
                builder: (button) => TextButton(
                  style: compact,
                  onPressed: () => SharePlus.instance.share(ShareParams(
                    text: link.url,
                    subject: l10n.shareFromApp,
                    sharePositionOrigin: shareOrigin(button),
                  )),
                  child: Text(l10n.actionShare),
                ),
              ),
              TextButton(
                onPressed: _busy.contains(link.code) ? null : () => _turnOff(link),
                style: compact.merge(TextButton.styleFrom(foregroundColor: c.destructive)),
                child: Text(l10n.shareTurnOff),
              ),
            ],
          ),
          ),
        ],
      ),
    );
  }
}
