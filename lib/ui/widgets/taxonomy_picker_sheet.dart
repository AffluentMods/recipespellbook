import 'package:flutter/material.dart';

import '../../data/course_category_data.dart' as taxonomy;
import '../../database/daos/custom_taxonomy_dao.dart';
import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/taxonomy_translator.dart';
import 'sheet_chrome.dart';

/// Every course of a cookbook as (id, emoji, name): the built-in ones, then
/// the user's own.
List<(String, String, String)> courseOptions(TaxonomyTranslator translator, Iterable<CustomCourse> own) => [
      for (final e in taxonomy.CourseData.courses) (e.id, e.emoji, translator.translateCourse(e.name)),
      for (final e in own) (e.id, e.emoji, e.name),
    ];

/// Every category of a cookbook as (id, emoji, name), the user's own last.
List<(String, String, String)> categoryOptions(TaxonomyTranslator translator, Iterable<CustomCategory> own) => [
      for (final e in taxonomy.CategoryData.categories) (e.id, e.emoji, translator.translateCategory(e.name)),
      for (final e in own) (e.id, e.emoji, e.name),
    ];

/// Lets the user pick one course or category for several recipes. Returns
/// its id.
Future<String?> showTaxonomyPicker(
  BuildContext context, {
  required CustomTaxonomyDao dao,
  required String cookbookId,
  required bool course,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final translator = TaxonomyTranslator.of(context);
  final options = course
      ? courseOptions(translator, await dao.getCustomCourses(cookbookId))
      : categoryOptions(translator, await dao.getCustomCategories(cookbookId));
  if (!context.mounted) return null;
  return Responsive.showAdaptiveSheet<String>(
    context,
    builder: (ctx) => AdaptiveDraggableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (ctx, scroll) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.md),
              child: Text(course ? l10n.setCourse : l10n.setCategory, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            Expanded(
              child: ListView(
                controller: scroll,
                children: [
                  for (final (id, emoji, name) in options)
                    ListTile(
                      leading: ExcludeSemantics(child: Text(emoji, style: const TextStyle(fontSize: 24))),
                      title: Text(name),
                      onTap: () => Navigator.pop(ctx, id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
