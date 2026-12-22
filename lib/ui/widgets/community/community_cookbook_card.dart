import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/duration_format.dart';
import '../community_image.dart';

/// A shared cookbook: its cover, its name in the serif, and one line with the
/// number of recipes, who made it and how often it was saved. Counts of zero
/// are left out.
class CommunityCookbookCard extends StatelessWidget {
  final CommunityListItem item;
  final VoidCallback onTap;

  /// Off on the maker's own page, where every card would repeat the name.
  final bool showMaker;

  /// A narrow cell of a grid: a squarer cover and a smaller title.
  final bool dense;

  const CommunityCookbookCard({
    super.key,
    required this.item,
    required this.onTap,
    this.showMaker = true,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final meta = [
      l10n.countRecipes(item.recipeCount),
      if (showMaker) l10n.bylineByAuthor(item.publisher.displayName),
      countOrNull(item.downloadCount, l10n.countSaves),
    ].whereType<String>().join(', ');

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.cardAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: Radii.cardAll,
              child: AspectRatio(
                aspectRatio: dense ? 4 / 3 : 2,
                child: CommunityImage(
                  publicationId: item.id,
                  imagePath: item.imagePath,
                  fit: BoxFit.cover,
                  flatPlaceholder: true,
                  memCacheWidth: dense ? 640 : 1200,
                ),
              ),
            ),
            const SizedBox(height: Space.sm + 2),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: dense ? 17 : 20,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
            ),
            const SizedBox(height: 3),
            Text(
              meta,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, height: 1.35, color: c.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}
