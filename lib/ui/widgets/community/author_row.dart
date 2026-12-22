import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../person_avatar.dart';

/// Who shared a cookbook or recipe; opens their page.
class CommunityAuthorRow extends StatelessWidget {
  final CommunityPublisher publisher;
  const CommunityAuthorRow({super.key, required this.publisher});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: publisher.id.isEmpty ? null : () => context.push('/community/creator/${publisher.id}'),
      borderRadius: Radii.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        child: Row(
          children: [
            PersonAvatar(avatarUrl: publisher.avatarUrl, name: publisher.displayName, radius: 14),
            const SizedBox(width: Space.sm),
            Flexible(
              child: Text(
                l10n.bylineByAuthor(publisher.displayName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}
