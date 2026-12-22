import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/community/community_cookbook_card.dart';
import '../../widgets/sheet_chrome.dart';

class CreatorProfileScreen extends StatefulWidget {
  final String userId;
  const CreatorProfileScreen({super.key, required this.userId});

  @override
  State<CreatorProfileScreen> createState() => _CreatorProfileScreenState();
}

class _CreatorProfileScreenState extends State<CreatorProfileScreen> {
  CreatorProfile? _profile;
  bool _loading = true;
  bool _isFollowing = false;
  int _followerCount = 0;
  bool _followLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await CommunityService.instance.getCreatorProfile(widget.userId);
    if (mounted) {
      setState(() {
        _profile = profile;
        _loading = false;
        _isFollowing = profile?.isFollowing ?? false;
        _followerCount = profile?.followerCount ?? 0;
      });
    }
  }

  bool get _isOwnProfile =>
      AuthService.instance.currentUser?.id == widget.userId;

  Future<void> _toggleFollow() async {
    if (_followLoading || _isOwnProfile) return;
    final wasFollowing = _isFollowing;
    final oldCount = _followerCount;

    // Optimistic update
    setState(() {
      _followLoading = true;
      _isFollowing = !wasFollowing;
      _followerCount = wasFollowing ? oldCount - 1 : oldCount + 1;
    });

    final result = wasFollowing
        ? await CommunityService.instance.unfollowCreator(widget.userId)
        : await CommunityService.instance.followCreator(widget.userId);

    if (!mounted) return;
    setState(() {
      _followLoading = false;
      // The server's answer when it went through; otherwise back to how it
      // was, so a failed unfollow never shows as done.
      _isFollowing = result?.following ?? wasFollowing;
      _followerCount = result?.followerCount ?? oldCount;
    });
    if (result == null) {
      AppSnackbar.error(context, AppLocalizations.of(context)!.communityFollowFailed);
    }
  }

  static String _resolveAvatarUrl(String avatarUrl) {
    if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) return avatarUrl;
    final apiUrl = AuthService.instance.apiBaseUrl;
    return '$apiUrl/v1/web/avatar/$avatarUrl';
  }

  void _showReportSheet() {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final reasons = [
      ('spam', l10n.reportSpam),
      ('inappropriate', l10n.reportInappropriate),
      ('stolen', l10n.reportStolen),
      ('harassment', l10n.reportHarassment),
      ('other', l10n.reportOther),
    ];

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            const SheetHandle(top: 0),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(l10n.reportAccountTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            ...reasons.map((r) => ListTile(
              title: Text(r.$2),
              onTap: () async {
                Navigator.pop(ctx);
                final result = await CommunityService.instance.reportAccount(widget.userId, r.$1);
                if (mounted) {
                  if (result.success) {
                    AppSnackbar.success(context, l10n.reportSubmitted);
                  } else if (result.error == 'Already reported recently') {
                    AppSnackbar.info(context, l10n.alreadyReportedRecently);
                  } else if (result.error == 'Cannot report yourself') {
                    AppSnackbar.info(context, l10n.cannotReportSelf);
                  } else {
                    // The server's own text is English: say it in the user's language.
                    AppSnackbar.error(context, l10n.communityReportFailed);
                  }
                }
              },
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_profile == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppLocalizations.of(context)!.creatorNotFound, style: TextStyle(color: theme.colorScheme.outline))),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final p = _profile!;
    final hasAvatar = p.avatarUrl != null && p.avatarUrl!.isNotEmpty;

    final c = context.appColors;
    final signedIn = AuthService.instance.currentUser != null;
    final desktop = Responsive.isDesktopLayout(context);
    final columns = desktop ? Responsive.cookbookColumns(context).clamp(2, 4) : (Responsive.useNavRail(context) ? 3 : 2);
    final rows = (p.publications.length / columns).ceil();

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        actions: [
          if (!_isOwnProfile && signedIn)
            PopupMenuButton<String>(
              tooltip: l10n.moreLabel,
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (value) {
                if (value == 'report') _showReportSheet();
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'report', child: Text(l10n.reportAccount)),
              ],
            ),
          const SizedBox(width: Space.sm),
        ],
      ),
      body: Responsive.constrainWidth(context, maxWidth: 900, child: ListView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xxxl),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: c.fill,
                backgroundImage: hasAvatar ? NetworkImage(_resolveAvatarUrl(p.avatarUrl!)) : null,
                onBackgroundImageError: hasAvatar ? (_, __) {} : null,
                child: hasAvatar
                    ? null
                    : Text(
                        p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: c.textSecondary),
                      ),
              ),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 24,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${l10n.countFollowers(_followerCount)}, ${l10n.countRecipes(p.totalRecipes)}',
                      style: TextStyle(fontSize: 15, height: 1.35, color: c.textSecondary),
                    ),
                    Text(
                      l10n.creatorMemberSince(DateFormat.yMMM(Localizations.localeOf(context).toString()).format(p.memberSince)),
                      style: TextStyle(fontSize: 14, height: 1.35, color: c.textTertiary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!_isOwnProfile && signedIn) ...[
            const SizedBox(height: Space.lg),
            Align(
              alignment: AlignmentDirectional.centerStart,
              // Following is the quiet state: nothing more to do there.
              child: FilledButton.icon(
                onPressed: _toggleFollow,
                icon: Icon(_isFollowing ? Icons.check_rounded : Icons.add_rounded, size: 20),
                label: Text(_isFollowing ? l10n.following : l10n.follow),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(132, 44),
                  shape: const StadiumBorder(),
                  backgroundColor: _isFollowing ? c.fill : null,
                  foregroundColor: _isFollowing ? c.textPrimary : null,
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(0, Space.xxl, 0, Space.md),
            child: Text(
              l10n.communityBrowseCookbooks,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: c.textPrimary),
            ),
          ),
          if (p.publications.isEmpty)
            Text(l10n.creatorNoCookbooksYet, style: TextStyle(fontSize: 15, color: c.textSecondary)),
          for (var row = 0; row < rows; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xl),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) const SizedBox(width: Space.lg),
                    Expanded(
                      child: row * columns + i < p.publications.length
                          ? CommunityCookbookCard(
                              item: p.publications[row * columns + i],
                              dense: true,
                              showMaker: false,
                              onTap: () => context.push('/community/${p.publications[row * columns + i].id}'),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      )),
    );
  }
}
