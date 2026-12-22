import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import '../../../providers/settings_provider.dart';
import '../../../utils/responsive_utils.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// Where Settings > Home screen lives. The old Quick Access address opens
/// it too.
const homeScreenSettingsPath = '/settings/home-screen';

/// Settings > Home screen: a switch for every section of Home, so people can
/// clear off what they do not use. The greeting with the cookbook switcher,
/// the search bar and the add button always stay. "Jump back in" keeps the
/// Quick Access choices of what goes into it (today's meals, pinned and
/// recently viewed recipes, and how many of those).
class HomeScreenSettingsScreen extends ConsumerWidget {
  const HomeScreenSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    Widget section(HomeSection s, String title) => TouchSwitchRow(
          key: ValueKey('home-section-${s.name}'),
          label: title,
          value: settings.showsHomeSection(s),
          onChanged: (v) => notifier.setHomeSectionShown(s, v),
        );

    // What goes into "Jump back in", under it while it is on.
    Widget source(String key, String title, bool value, ValueChanged<bool> onChanged) => TouchSwitchRow(
          key: ValueKey(key),
          indent: Space.xl,
          label: title,
          value: value,
          onChanged: onChanged,
        );
    final jumpBackIn = settings.showsHomeSection(HomeSection.jumpBackIn);

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.settingsHomeScreen),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsListMaxWidth,
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.huge),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, 0),
              child: Text(
                l10n.settingsHomeScreenSubtitle,
                style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
              ),
            ),

            TouchGroupLabel(l10n.homeSettingsGroupPlanning),
            TouchGroup(children: [
              section(HomeSection.nextSevenDays, l10n.homeNextSevenDays),
              section(HomeSection.shoppingList, l10n.homeSectionShoppingList),
              section(HomeSection.whatCanIMake, l10n.pantryCookTitle),
              section(HomeSection.dinnerIdeas, l10n.dinnerTitle),
            ]),

            TouchGroupLabel(l10n.settingsRecipes),
            TouchGroup(children: [
              section(HomeSection.libraryChips, l10n.homeSectionLibraryChips),
              section(HomeSection.jumpBackIn, l10n.homeJumpBackIn),
              if (jumpBackIn) ...[
                source('jump-back-in-meals', l10n.homeJumpBackInMeals, settings.quickAccessShowMealPlan,
                    notifier.setQuickAccessShowMealPlan),
                source('jump-back-in-pinned', l10n.homeJumpBackInPinned, settings.quickAccessShowPinned,
                    notifier.setQuickAccessShowPinned),
                source('jump-back-in-recent', l10n.homeJumpBackInRecent, settings.quickAccessShowHistory,
                    notifier.setQuickAccessShowHistory),
                if (settings.quickAccessShowHistory)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: Space.lg + Space.xl,
                      end: Space.lg,
                      top: Space.sm,
                      bottom: Space.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.homeJumpBackInRecentCount,
                            style: TextStyle(fontSize: 14, height: 1.3, color: c.textSecondary),
                          ),
                        ),
                        SizedBox(
                          width: 150,
                          child: Slider(
                            value: settings.quickAccessHistoryCount.clamp(3, 20).toDouble(),
                            min: 3,
                            max: 20,
                            divisions: 17,
                            label: '${settings.quickAccessHistoryCount}',
                            onChanged: (v) => notifier.setQuickAccessHistoryCount(v.round()),
                          ),
                        ),
                        SizedBox(
                          width: 28,
                          child: Text(
                            '${settings.quickAccessHistoryCount}',
                            textAlign: TextAlign.end,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              section(HomeSection.favorites, l10n.favoritesTitle),
              section(HomeSection.browse, l10n.homeSectionBrowse),
              section(HomeSection.cookbookShelf, l10n.navCookbooks),
            ]),

            TouchGroupLabel(l10n.homeSettingsGroupTips),
            TouchGroup(children: [
              TouchSwitchRow(
                key: const ValueKey('home-section-craving'),
                label: l10n.cravingCardTitle,
                value: settings.showSurpriseMe,
                onChanged: notifier.setShowSurpriseMe,
              ),
              section(HomeSection.guidesTip, l10n.homeSectionGuides),
              section(HomeSection.backupReminder, l10n.homeSectionBackup),
              section(HomeSection.cookbookUpdates, l10n.homeSectionCookbookUpdates),
            ]),
          ],
        ),
      ),
    );
  }
}
