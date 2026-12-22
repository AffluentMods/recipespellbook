import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/community_blocks.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/community/block_person.dart';
import '../../widgets/person_avatar.dart';

/// Everyone you blocked in the Community, each with the way back.
class BlockedPeopleScreen extends StatefulWidget {
  const BlockedPeopleScreen({super.key});

  @override
  State<BlockedPeopleScreen> createState() => _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends State<BlockedPeopleScreen> {
  final _blocks = CommunityBlocks.instance;
  BlockListState? _state;
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _blocks.addListener(_changed);
    _load();
  }

  @override
  void dispose() {
    _blocks.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final state = await _blocks.refresh();
    if (mounted) setState(() => _state = state);
  }

  Future<void> _unblock(BlockedPerson person, String name) async {
    setState(() => _busy.add(person.id));
    await unblockPerson(context, userId: person.id, name: name);
    if (mounted) setState(() => _busy.remove(person.id));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final people = _blocks.people;
    final quiet = TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary);

    final Widget body;
    if (people.isEmpty && _state == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (people.isEmpty && _state == BlockListState.failed) {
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
                  setState(() => _state = null);
                  _load();
                },
                child: Text(l10n.actionRetry),
              ),
            ],
          ),
        ),
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(0, Space.sm, 0, Space.huge),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
            child: Text(people.isEmpty ? l10n.blockedPeopleEmpty : l10n.blockedPeopleIntro, style: quiet),
          ),
          if (people.isNotEmpty)
            TouchGroup(children: [
              for (final p in people) _row(p, l10n, c),
            ]),
        ],
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.blockedPeople),
      body: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: body),
      ),
    );
  }

  Widget _row(BlockedPerson person, AppLocalizations l10n, AppColors c) {
    final name = (person.name?.trim().isNotEmpty ?? false) ? person.name!.trim() : l10n.shareUnknownMember;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm + 2, Space.sm, Space.sm + 2),
      child: Row(
        children: [
          PersonAvatar(avatarUrl: person.avatarUrl, name: name, radius: 20),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.textPrimary),
                ),
                if (!person.saved)
                  Text(l10n.blockedOnThisDevice, style: TextStyle(fontSize: 14, height: 1.3, color: c.textTertiary)),
              ],
            ),
          ),
          TextButton(
            onPressed: _busy.contains(person.id) ? null : () => _unblock(person, name),
            child: Text(l10n.communityUnblock),
          ),
        ],
      ),
    );
  }
}
