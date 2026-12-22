import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_blocks.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/community/block_person.dart';
import '../../widgets/community/community_cookbook_card.dart';
import '../../widgets/community/report_sheet.dart';
import '../../widgets/person_avatar.dart';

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
    await CommunityBlocks.instance.ensureLoaded();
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

  String get _name => _profile?.name ?? CommunityBlocks.instance.personFor(widget.userId)?.name ?? '';

  Future<void> _onMenu(String value) async {
    if (value == 'report') {
      await reportPerson(context, userId: widget.userId, name: _name, avatarUrl: _profile?.avatarUrl);
    } else {
      await confirmBlockPerson(context, userId: widget.userId, name: _name, avatarUrl: _profile?.avatarUrl);
    }
    if (mounted) setState(() {});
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

    // Before "not found": the server hides someone you blocked.
    if (CommunityBlocks.instance.isBlocked(widget.userId)) {
      final name = _name.isEmpty ? AppLocalizations.of(context)!.shareUnknownMember : _name;
      return Scaffold(
        appBar: AppBar(),
        body: BlockedPersonPanel(
          userId: widget.userId,
          name: name,
          onUnblocked: () {
            setState(() => _loading = true);
            _load();
          },
        ),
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
          if (!_isOwnProfile)
            PopupMenuButton<String>(
              tooltip: l10n.moreLabel,
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: _onMenu,
              itemBuilder: (_) => [
                PopupMenuItem(value: 'report', child: Text(l10n.reportAccount)),
                PopupMenuItem(value: 'block', child: Text(l10n.communityBlockPerson(p.name))),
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
              PersonAvatar(avatarUrl: p.avatarUrl, name: p.name, radius: 34),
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
