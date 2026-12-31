import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../utils/app_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/ui/screens/settings/pantry_screen.dart';
import 'package:recipespellbook/ui/screens/settings/auto_backup_screen.dart';
import 'package:recipespellbook/ui/screens/settings/safety_copies_screen.dart';
import 'package:recipespellbook/ui/screens/settings/sync_status_screen.dart';
import '../../../data/app_enums.dart';
import '../../../database/database.dart';
import '../../../database/safety_copies.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
// TODO: Kitchen Buddy hidden for now
// import '../../../providers/kitchen_buddy_provider.dart';
import '../../../utils/platform_utils.dart' show isDesktop, supportsFileSharing, supportsFirebaseMessaging;
import '../../../utils/responsive_utils.dart';
import '../../../utils/share_origin.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/avatar_url.dart';
import '../../../utils/friendly_error.dart';
import '../../../utils/app_text.dart';
import '../../widgets/app_controls.dart';
import 'account_screen.dart';

import '../../../providers/settings_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/auto_backup_service.dart';
import '../../../services/local_reset.dart';
import '../../../services/device_data_wiper.dart';
import '../../../services/export_import_service.dart';
import '../../../services/share_file.dart';
import '../../../services/family_service.dart';
import '../../../services/onboarding_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/backup_restore.dart';
import '../../../services/feature_gate.dart' show SubscriptionTierL10n;
import '../more/more_screen.dart' show showSubscriptionSheet;
import 'about_screen.dart';
import 'allergy_settings_screen.dart';
import 'appearance_screen.dart';
import 'ingredient_layout_settings_screen.dart';
import 'manage_categories_screen.dart';
import 'manage_courses_screen.dart';
import 'manage_shopping_categories_screen.dart';
import 'manage_tags_screen.dart';
import 'notification_settings_screen.dart';
import 'nutrition_settings_screen.dart';
import 'home_screen_settings_screen.dart';
import 'trash_screen.dart';
import '../premium/family_screen.dart';
import '../../widgets/planned_servings_stepper.dart';
import '../../widgets/sheet_chrome.dart';
import '../../widgets/translate_widgets.dart';

// ════════════════════════════════════════════════════════════
//  SETTINGS SCREEN
// ════════════════════════════════════════════════════════════

/// The groups of the Settings page. On phones each opens its own short
/// page; on desktop they are the list on the left.
enum SettingsGroup { look, recipes, planning, allergies, labels, data, family, about }

class SettingsScreen extends ConsumerStatefulWidget {
  /// Show only this group, as its own page (phones and tablets).
  final SettingsGroup? group;
  const SettingsScreen({super.key, this.group});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  /// Desktop two-pane: the group shown on the right, unless [_showAccount]
  /// puts the account page there. Null = the first group.
  SettingsGroup? _desktopGroup;
  bool _showAccount = false;

  /// Desktop: sub-pages (allergies, tags, trash…) open inside the right pane.
  final GlobalKey<NavigatorState> _paneNavKey = GlobalKey<NavigatorState>();
  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool _m(String title, [String extra = '']) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return title.toLowerCase().contains(q) || extra.toLowerCase().contains(q);
  }

  void _openSettingsPanel(Widget screen, {double maxWidth = 800, double maxHeight = 600}) {
    // Desktop two-pane: open the sub-page inside the right pane (its own
    // navigator, so its back button returns to the section).
    final pane = _paneNavKey.currentState;
    if (Responsive.isDesktopLayout(context) && pane != null) {
      pane.push(MaterialPageRoute(builder: (_) => screen));
      return;
    }
    if (Responsive.isDesktopLayout(context)) {
      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (_) => Center(
          child: Material(
            color: context.appColors.desktopRaised,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            elevation: 8,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
              child: screen,
            ),
          ),
        ),
      );
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    }
  }

  /// Opens a settings page: in the right pane on desktop, else by its
  /// [route], or pushed when it has none.
  void _open(Widget screen, {String? route}) {
    if (route != null && !Responsive.isDesktopLayout(context)) {
      context.push(route);
    } else {
      _openSettingsPanel(screen, maxWidth: 800, maxHeight: 640);
    }
  }

  /// Every group with the rows that match the search. Groups without a
  /// match are left out.
  List<_Group> _groups(AppLocalizations l10n) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final groups = [
      _Group(
        id: SettingsGroup.look,
        title: l10n.settingsGroupLook,
        summary: l10n.settingsGroupLookSub,
        icon: Icons.palette_outlined,
        rows: [
          if (_m(l10n.settingsAppearance, '${l10n.settingsTheme} ${l10n.settingsThemeMode} ${l10n.settingsThemeModeDark} ${l10n.settingsThemeModeLight} theme color dark light'))
            TouchRow(
              icon: Icons.palette_outlined,
              title: l10n.settingsAppearance,
              value: appThemeName(l10n, s.appTheme),
              onTap: () => _open(const AppearanceScreen(), route: '/settings/appearance'),
            ),
          if (_m(l10n.textSize, 'accessibility font'))
            _TextScaleTile(currentScale: s.textScaleFactor, onScaleChanged: notifier.setTextScaleFactor),
          // Every section of Home, the "What are you craving?" button and what
          // goes into "Jump back in" (once Settings > Quick Access).
          if (_m(l10n.settingsHomeScreen,
              '${l10n.settingsHomeScreenSubtitle} ${l10n.settingsQuickAccess} ${l10n.settingsSurpriseMe} '
              '${l10n.cravingCardTitle} ${l10n.homeJumpBackIn} quick access surprise dashboard'))
            TouchRow(
              icon: Icons.dashboard_customize_outlined,
              title: l10n.settingsHomeScreen,
              subtitle: l10n.settingsHomeScreenSubtitle,
              onTap: () => _open(const HomeScreenSettingsScreen(), route: homeScreenSettingsPath),
            ),
          if (_m(l10n.settingsLanguage, 'language'))
            _LanguageTile(currentLanguage: s.languageCode, onLanguageSelected: notifier.setLanguage),
        ],
      ),
      _Group(
        id: SettingsGroup.recipes,
        title: l10n.settingsRecipes,
        summary: l10n.settingsGroupRecipesSub,
        icon: Icons.restaurant_rounded,
        rows: [
          if (_m(l10n.settingsMeasurements, 'units metric imperial'))
            _MeasurementSystemTile(
              currentSystem: s.measurementSystem,
              onSystemSelected: notifier.setMeasurementSystem,
            ),
          if (_m(l10n.autoConvertTitle, 'auto convert units original metric imperial default'))
            TouchSwitchRow(
              icon: Icons.swap_horiz_rounded,
              label: l10n.autoConvertTitle,
              detail: l10n.convertUnitsSub,
              value: s.autoConvertUnits,
              onChanged: notifier.setAutoConvertUnits,
            ),
          if (_m(l10n.settingsIngredientLayout))
            TouchRow(
              icon: Icons.format_align_left_rounded,
              title: l10n.settingsIngredientLayout,
              subtitle: s.ingredientLayout == IngredientLayout.columnar
                  ? l10n.ingredientLayoutColumnar
                  : l10n.ingredientLayoutInline,
              onTap: () => _open(const IngredientLayoutSettingsScreen(), route: '/settings/ingredient-layout'),
            ),
          if (_m(l10n.nutritionDisplay, 'nutrition calories chart'))
            TouchRow(
              icon: Icons.pie_chart_outline_rounded,
              title: l10n.nutritionDisplay,
              subtitle: l10n.nutritionDisplaySubtitle,
              onTap: () => _open(const NutritionSettingsScreen()),
            ),
        ],
      ),
      _Group(
        id: SettingsGroup.planning,
        title: l10n.settingsShoppingPlanning,
        summary: l10n.settingsGroupPlanningSub,
        icon: Icons.shopping_basket_outlined,
        rows: [
          if (_m(l10n.settingsHouseholdServings, 'people servings family meal plan'))
            _HouseholdServingsTile(people: s.householdServings, onChanged: notifier.setHouseholdServings),
          if (_m(l10n.settingsWeekStartDay, 'week calendar'))
            _WeekStartDayTile(currentDay: s.weekStartDay, onDaySelected: notifier.setWeekStartDay),
          // Push exists on Android and iOS only.
          if (supportsFirebaseMessaging &&
              _m(l10n.settingsNotifications, '${l10n.prepRemindersName} reminder notification'))
            TouchRow(
              icon: Icons.notifications_outlined,
              title: l10n.settingsNotifications,
              onTap: () => _open(const NotificationSettingsScreen(), route: '/settings/notifications'),
            ),
          if (_m(l10n.myPantry, 'always on hand'))
            TouchRow(
              icon: Icons.kitchen_outlined,
              title: l10n.myPantry,
              onTap: () => _open(const PantryScreen()),
            ),
          if (_m(l10n.settingsShoppingCategories, 'aisle'))
            TouchRow(
              icon: Icons.view_list_rounded,
              title: l10n.settingsShoppingCategories,
              subtitle: l10n.settingsShoppingCategoriesSubtitle,
              onTap: () => _open(const ManageShoppingCategoriesScreen(), route: '/settings/shopping-categories'),
            ),
        ],
      ),
      _Group(
        id: SettingsGroup.allergies,
        title: l10n.settingsAllergies,
        summary: s.allergens.isEmpty
            ? l10n.settingsAllergiesNone
            : s.allergens.map((a) => a.getLocalizedName(l10n)).join(', '),
        icon: Icons.warning_amber_rounded,
        page: const AllergySettingsScreen(),
        rows: [
          if (_m(l10n.settingsAllergies, 'allergy allergen'))
            TouchRow(
              icon: Icons.warning_amber_rounded,
              title: l10n.settingsAllergies,
              subtitle: l10n.settingsAllergiesSubtitle,
              onTap: () => _open(const AllergySettingsScreen(), route: '/settings/allergies'),
            ),
        ],
      ),
      _Group(
        id: SettingsGroup.labels,
        title: l10n.settingsGroupLabels,
        summary: l10n.settingsGroupLabelsSub,
        icon: Icons.label_outline_rounded,
        rows: [
          if (_m(l10n.settingsManageTags, 'tag label'))
            TouchRow(
              icon: Icons.label_outline_rounded,
              title: l10n.settingsManageTags,
              onTap: () => _open(const ManageTagsScreen(), route: '/settings/tags'),
            ),
          if (_m(l10n.settingsManageCourses, 'course meal'))
            TouchRow(
              icon: Icons.restaurant_menu_rounded,
              title: l10n.settingsManageCourses,
              onTap: () => _open(const ManageCoursesScreen(), route: '/settings/courses'),
            ),
          if (_m(l10n.settingsManageCategories, 'category'))
            TouchRow(
              icon: Icons.category_outlined,
              title: l10n.settingsManageCategories,
              onTap: () => _open(const ManageCategoriesScreen(), route: '/settings/categories'),
            ),
        ],
      ),
      _Group(
        id: SettingsGroup.data,
        title: l10n.settingsGroupData,
        summary: l10n.settingsGroupDataSub,
        icon: Icons.cloud_queue_rounded,
        rows: [
          if (_m(l10n.settingsExport, 'backup'))
            TouchRow(
              icon: Icons.file_upload_outlined,
              title: l10n.settingsExport,
              subtitle: l10n.settingsExportSubtitle,
              chevron: false,
              onTap: () => _showExportOptions(context, ref),
            ),
          if (_m(l10n.settingsImport, 'restore'))
            TouchRow(
              icon: Icons.file_download_outlined,
              title: l10n.settingsImport,
              subtitle: l10n.settingsImportSubtitle,
              chevron: false,
              onTap: () => _showImportOptions(context, ref),
            ),
          if (ref.watch(authProvider).isSignedIn && _m(l10n.syncStatusTitle, 'cloud sync photos'))
            TouchRow(
              icon: Icons.cloud_sync_outlined,
              title: l10n.syncStatusTitle,
              subtitle: l10n.syncStatusDetail,
              onTap: () => _open(const SyncStatusScreen(), route: syncStatusPath),
            ),
          if (!kIsWeb && _m(l10n.autoBackupTitle, 'backup restore folder daily weekly'))
            TouchRow(
              icon: Icons.backup_outlined,
              title: l10n.autoBackupTitle,
              subtitle: l10n.autoBackupDetail,
              onTap: () => _open(const AutoBackupScreen(), route: autoBackupPath),
            ),
          if (!kIsWeb && _m(l10n.safetyCopiesTitle, 'backup restore undo update'))
            TouchRow(
              icon: Icons.history_rounded,
              title: l10n.safetyCopiesTitle,
              subtitle: l10n.safetyCopiesDetail,
              onTap: () => _open(const SafetyCopiesScreen(), route: safetyCopiesPath),
            ),
          if (_m(l10n.transferTitle, 'transfer move new device phone'))
            TouchRow(
              icon: Icons.swap_horiz_rounded,
              title: l10n.transferTitle,
              onTap: () => context.push('/transfer'),
            ),
          if (_m(l10n.trashTitle, 'deleted'))
            TouchRow(
              icon: Icons.delete_outline_rounded,
              title: l10n.trashTitle,
              subtitle: l10n.trashSubtitle,
              onTap: () => _open(const TrashScreen(), route: '/settings/trash'),
            ),
          if (_m(l10n.settingsRestoreDefaults, 'starter recipes default'))
            TouchRow(
              icon: Icons.auto_fix_high_rounded,
              title: l10n.settingsRestoreDefaults,
              subtitle: l10n.settingsRestoreDefaultsSubtitle,
              chevron: false,
              onTap: () => _restoreDefaultRecipes(context, ref),
            ),
        ],
        danger: [
          if (_m(l10n.settingsDeleteData, 'erase reset'))
            TouchRow(
              icon: Icons.delete_forever_outlined,
              title: l10n.settingsDeleteData,
              subtitle: l10n.settingsDeleteDataSubtitle,
              destructive: true,
              chevron: false,
              onTap: () => _showResetConfirmation(context, ref),
            ),
        ],
      ),
      _Group(
        id: SettingsGroup.family,
        title: l10n.settingsFamily,
        icon: Icons.people_outline_rounded,
        page: const FamilyScreen(),
        rows: [
          if (_m(l10n.familySharing, '${l10n.settingsFamily} sharing invite members household cookbook list'))
            TouchRow(
              icon: Icons.people_outline_rounded,
              title: l10n.settingsFamily,
              subtitle: FamilyService.instance.isInFamily ? l10n.familyManage : l10n.familySharingSubtitle,
              onTap: () => _open(const FamilyScreen(), route: '/settings/family'),
            ),
        ],
      ),
      _Group(
        id: SettingsGroup.about,
        title: l10n.settingsAbout,
        icon: Icons.info_outline_rounded,
        page: const AboutScreen(),
        rows: [
          if (_m(l10n.settingsAbout, '${l10n.appTitle} version about privacy terms'))
            TouchRow(
              icon: Icons.info_outline_rounded,
              title: l10n.settingsAbout,
              subtitle: l10n.settingsVersion(ref.watch(appVersionProvider).valueOrNull ?? '...'),
              onTap: () => _open(const AboutScreen(), route: '/about'),
            ),
        ],
      ),
    ];
    return [
      for (final g in groups)
        if (g.rows.isNotEmpty || g.danger.isNotEmpty) g,
    ];
  }

  List<_Group> _allGroups(AppLocalizations l10n) {
    final query = _query;
    _query = '';
    final all = _groups(l10n);
    _query = query;
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final groups = _groups(l10n);

    // One group as its own page.
    if (widget.group != null) {
      final g = groups.firstWhere((g) => g.id == widget.group);
      return Scaffold(
        backgroundColor: c.surface,
        appBar: touchAppBar(context, g.title),
        body: Responsive.constrainWidth(
          context,
          maxWidth: Responsive.settingsListMaxWidth,
          child: ListView(
            padding: const EdgeInsets.only(top: Space.sm, bottom: Space.huge),
            children: [_GroupRows(g)],
          ),
        ),
      );
    }

    if (Responsive.isDesktopLayout(context)) {
      return _buildDesktop(context, groups, ref.watch(authProvider));
    }

    return Scaffold(
      backgroundColor: c.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true, snap: true,
            centerTitle: false,
            backgroundColor: c.surface,
            titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
            title: TouchPageTitle(l10n.settingsTitle),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Responsive.constrainWidth(context, maxWidth: Responsive.settingsListMaxWidth, child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                child: TouchSearchField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: l10n.settingsSearchHint,
                  onChanged: (q) => setState(() => _query = q.trim()),
                ),
              )),
            ),
          ),
          if (groups.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(l10n.settingsNoMatchingSettings, style: TextStyle(fontSize: 16, color: c.textSecondary)),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Responsive.constrainWidth(context, maxWidth: Responsive.settingsListMaxWidth, child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _query.isNotEmpty
                      ? [
                          for (final g in groups) ...[TouchGroupLabel(g.title), _GroupRows(g)],
                        ]
                      : _overview(l10n, groups),
                ),
              )),
            ),
        ],
      ),
    );
  }

  /// The first page on phones: who you are, then one row per group.
  List<Widget> _overview(AppLocalizations l10n, List<_Group> groups) {
    final auth = ref.watch(authProvider);
    final plan = ref.watch(subscriptionProvider);
    Widget row(_Group g) => TouchRow(
          icon: g.icon,
          title: g.title,
          subtitle: g.summary,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => SettingsScreen(group: g.id)),
          ),
        );
    const own = {SettingsGroup.family, SettingsGroup.about};
    return [
      const SizedBox(height: Space.sm),
      TouchGroup(children: [
        TouchRow(
          icon: Icons.person_outline_rounded,
          title: auth.isSignedIn ? l10n.accountTitle : l10n.signIn,
          subtitle: auth.isSignedIn ? auth.user?.email : l10n.menuSignInSync,
          onTap: () => context.push('/settings/account'),
        ),
        TouchRow(
          icon: Icons.workspace_premium_outlined,
          title: plan.isPro ? plan.tier.localizedName(l10n) : l10n.tierPremiumName,
          subtitle: plan.isPro ? l10n.manageSubscription : l10n.premiumOnceNote,
          onTap: () => plan.isPro ? showSubscriptionSheet(context, ref, plan) : context.push('/upgrade'),
        ),
      ]),
      const SizedBox(height: Space.lg),
      TouchGroup(children: [
        for (final g in groups)
          if (!own.contains(g.id))
            // A group that is one page opens that page.
            g.page == null
                ? row(g)
                : TouchRow(
                    icon: g.icon,
                    title: g.title,
                    subtitle: g.summary,
                    onTap: (g.rows.first as TouchRow).onTap,
                  ),
      ]),
      const SizedBox(height: Space.lg),
      TouchGroup(children: [
        for (final g in groups)
          if (own.contains(g.id)) ...g.rows,
      ]),
    ];
  }

  // ─── DESKTOP: group list + page (like System Settings) ───

  void _selectDesktop({SettingsGroup? group}) {
    _paneNavKey.currentState?.popUntil((r) => r.isFirst);
    if (_query.isNotEmpty) _searchController.clear();
    setState(() {
      _query = '';
      _showAccount = group == null;
      _desktopGroup = group;
    });
  }

  Widget _buildDesktop(BuildContext context, List<_Group> groups, AuthState auth) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final isNarrowDesktop = windowWidth < 1180;
    final railWidth = isWide ? 288.0 : (isNarrowDesktop ? 236.0 : 264.0);
    final readingMaxWidth = isWide ? 800.0 : 720.0;
    final edgePad = isWide ? Space.xxxl : Space.xxl;
    final sectionTitleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontFamily: 'Fraunces',
          fontSize: isWide ? 32 : 27,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          height: 1.15,
          color: c.textPrimary,
        );
    final selected = _showAccount
        ? null
        : groups.where((g) => g.id == _desktopGroup).firstOrNull ?? groups.firstOrNull;

    Widget page;
    if (_query.isNotEmpty) {
      page = groups.isEmpty
          ? Center(
              child: Text(l10n.settingsNoMatchingSettings,
                  style: TextStyle(color: c.textTertiary)),
            )
          : Responsive.constrainScrollable(
              maxWidth: readingMaxWidth,
              minHorizontal: edgePad,
              top: Space.lg,
              bottom: Space.huge,
              builder: (context, pad) => ListView(
                padding: pad,
                children: [
                  for (final g in groups) ...[
                    TouchGroupLabel(g.title),
                    _GroupRows(g, desktop: true),
                  ],
                ],
              ),
            );
    } else if (selected == null) {
      page = const AccountScreen();
    } else if (selected.page != null) {
      page = selected.page!;
    } else {
      page = Responsive.constrainScrollable(
        maxWidth: readingMaxWidth,
        minHorizontal: edgePad,
        top: Space.xl,
        bottom: Space.huge,
        builder: (context, pad) => ListView(
          padding: pad,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selected.title, style: sectionTitleStyle),
                  if (selected.summary != null) ...[
                    const SizedBox(height: Space.xs),
                    Text(
                      selected.summary!,
                      style: TextStyle(
                        fontSize: isWide ? 15 : 14,
                        height: 1.35,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (selected.id == SettingsGroup.look && _query.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
                child: ThemePicker(),
              ),
            _GroupRows(selected, desktop: true),
          ],
        ),
      );
    }

    final user = auth.user;
    final picture = auth.isSignedIn ? avatarImage(user?.avatarUrl) : null;
    final hasAvatar = picture != null;
    final accountSelected = _showAccount && _query.isEmpty;

    return Scaffold(
      key: const ValueKey('settings-desktop'),
      backgroundColor: c.desktopPage,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: railWidth,
            child: ColoredBox(
              key: const ValueKey('settings-desktop-rail'),
              color: c.desktopWell,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Space.md, Space.xl, Space.md, Space.xl),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.sm, 0, Space.sm, Space.md),
                    child: Text(
                      l10n.settingsTitle,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontFamily: 'Fraunces',
                            fontSize: isWide ? 28 : 24,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: c.textPrimary,
                          ),
                    ),
                  ),
                  ToolbarSearchField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hintText: l10n.settingsSearchHint,
                    width: double.infinity,
                    onChanged: (q) => setState(() => _query = q.trim()),
                  ),
                  const SizedBox(height: Space.md),
                  // Account
                  Material(
                    color: accountSelected ? c.selectedFill : c.desktopPage,
                    shape: RoundedRectangleBorder(
                      borderRadius: Radii.lgAll,
                      side: BorderSide(
                        color: accountSelected
                            ? c.accent.withValues(alpha: 0.4)
                            : c.hairline,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _selectDesktop(),
                      borderRadius: Radii.lgAll,
                      hoverColor: c.hoverFill,
                      splashFactory: NoSplash.splashFactory,
                      child: Padding(
                        padding: const EdgeInsets.all(Space.sm + 2),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: c.accent.withValues(alpha: 0.16),
                              backgroundImage: picture,
                              onBackgroundImageError: hasAvatar ? (_, _) {} : null,
                              child: hasAvatar
                                  ? null
                                  : Icon(Icons.person_outline_rounded, size: 18, color: c.accentText),
                            ),
                            const SizedBox(width: Space.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    auth.isSignedIn ? (user?.displayName ?? l10n.accountTitle) : l10n.signIn,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary),
                                  ),
                                  Text(
                                    auth.isSignedIn ? (user?.email ?? '') : l10n.sidebarSignInToSync,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, color: c.textTertiary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  // While searching, every group stays in the list.
                  for (final g in _query.isEmpty ? groups : _allGroups(l10n))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1),
                      child: NavRow(
                        icon: g.icon,
                        label: g.title,
                        selected: _query.isEmpty && g.id == selected?.id,
                        onTap: () => _selectDesktop(group: g.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: c.hairline),
          Expanded(
            child: _SettingsPaneContent(
              page: page,
              child: Navigator(
                key: _paneNavKey,
                onGenerateRoute: (_) => PageRouteBuilder(
                  pageBuilder: (context, _, _) => const _SettingsPaneRoot(),
                  transitionDuration: Duration.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── DATA DIALOGS ───

  void _showExportOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.read(databaseProvider);
    final service = ExportImportService(db);
    Responsive.showAdaptiveSheet(context, builder: (sheetCtx) => _ExportOptionsSheet(
      l10n: l10n,
      onSaveFullZip: (options) async {
        // A big backup on a phone goes out through the share sheet, which
        // needs an anchor on iPad.
        final origin = shareOrigin(sheetCtx);
        Navigator.pop(sheetCtx);
        AppSnackbar.loading(context, l10n.exporting);
        try {
          final saved = await service.saveFullZipExport(
            options: options,
            onProgress: (status) {
              if (context.mounted) AppSnackbar.loading(context, status);
            },
            sharePositionOrigin: origin,
          );
          if (context.mounted) {
            AppSnackbar.dismiss(context);
            if (saved.done && saved.photosLeftOut > 0) {
              AppSnackbar.warning(context, l10n.backupPhotosLeftOut(saved.photosLeftOut));
            } else if (saved.done) {
              AppSnackbar.success(context, l10n.exportSaved);
            }
          }
        } catch (e) {
          if (context.mounted) AppSnackbar.error(context, friendlyError(l10n, e, what: l10n.errorExportFailed));
        }
      },
      // Linux cannot share files: "Save to device" is the way out there.
      onExportFullZip: !supportsFileSharing ? null : (options) async {
        final origin = shareOrigin(sheetCtx);
        Navigator.pop(sheetCtx);
        AppSnackbar.loading(context, l10n.exporting);
        final BackupExportResult shared;
        try {
          shared = await service.shareFullZipExport(
            options: options,
            onProgress: (status) {
              if (context.mounted) AppSnackbar.loading(context, status);
            },
            sharePositionOrigin: origin,
          );
        } catch (e) {
          if (context.mounted) AppSnackbar.error(context, friendlyError(l10n, e, what: l10n.errorExportFailed));
          return;
        }
        if (context.mounted) {
          AppSnackbar.dismiss(context);
          if (shared.done && shared.photosLeftOut > 0) {
            AppSnackbar.warning(context, l10n.backupPhotosLeftOut(shared.photosLeftOut));
          }
        }
      },
      onExportCookbook: () async {
        final origin = shareOrigin(sheetCtx);
        Navigator.pop(sheetCtx);
        AppSnackbar.loading(context, l10n.exporting);
        final cookbookId = ref.read(selectedCookbookIdProvider) ?? 'starter';
        await _shareOrSaveJson(context, () => service.exportCookbook(cookbookId),
            service: service, filename: 'cookbook_export.json', origin: origin);
      },
      onExportSelective: (options) async {
        final origin = shareOrigin(sheetCtx);
        Navigator.pop(sheetCtx);
        AppSnackbar.loading(context, l10n.exporting);
        await _shareOrSaveJson(context, () => service.exportSelective(options),
            service: service, filename: 'recipe_spellbook_backup.json', origin: origin);
      },
    ));
  }

  /// A JSON export: a Save as dialog on desktop, the share sheet on phones
  /// and tablets. Assumes the "Exporting" snackbar is showing.
  Future<void> _shareOrSaveJson(
    BuildContext context,
    Future<Map<String, dynamic>> Function() build, {
    required ExportImportService service,
    required String filename,
    Rect? origin,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    var saved = false;
    try {
      final data = await build();
      if (isDesktop) {
        saved = await service.saveExport(data, filename);
      } else {
        saved = await service.shareExport(data, filename, sharePositionOrigin: origin) ==
            FileShareOutcome.saved;
      }
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, friendlyError(l10n, e, what: l10n.errorExportFailed));
      return;
    }
    if (context.mounted) {
      AppSnackbar.dismiss(context);
      if (saved) AppSnackbar.success(context, l10n.successSaved);
    }
  }

  void _showImportOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.read(databaseProvider);
    final service = ExportImportService(db);
    Responsive.showAdaptiveSheet(context, builder: (sheetCtx) => Material(
      color: Theme.of(sheetCtx).colorScheme.surfaceContainerLow,
      borderRadius: SheetPresentation.surfaceRadius(sheetCtx),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SheetTitle(l10n.settingsImport),
          ListTile(
            leading: const Icon(Icons.file_open), title: Text(l10n.importFromFile), subtitle: Text(l10n.importFromFileSubtitle),
            onTap: () async {
              Navigator.pop(sheetCtx);
              // The same progress and result as a backup picked under
              // Import, File: the imported cookbook opens on success.
              final result = await restoreBackupWithProgress(
                context,
                (onProgress) => service.importFromFile(onProgress: onProgress),
              );
              if (context.mounted) showBackupRestoreResult(context, result);
            },
          ),
          ListTile(
            leading: const Icon(Icons.sync_rounded),
            title: Text(l10n.importUpdateTitle),
            subtitle: Text(l10n.importUpdateSub),
            onTap: () async {
              Navigator.pop(sheetCtx);
              final result = await restoreBackupWithProgress(
                context,
                (onProgress) => service.importFromFile(onProgress: onProgress, updateExisting: true),
              );
              if (context.mounted) showBackupRestoreResult(context, result);
            },
          ),
          const SizedBox(height: 16),
        ]),
      ),
    ));
  }

  Future<void> _restoreDefaultRecipes(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsRestoreDefaults),
        content: Text(l10n.settingsRestoreDefaultsConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.actionAdd),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      final db = ref.read(databaseProvider);
      final count = await OnboardingService.seedDefaultRecipes(db);
      if (context.mounted) {
        AppSnackbar.success(context, l10n.starterRecipesAdded(count));
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.error(context, friendlyError(l10n, e));
      }
    }
  }

  void _showResetConfirmation(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    showDialog(context: context, builder: (dialogCtx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, size: 48, color: theme.colorScheme.error),
      title: Text(l10n.resetApp),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.resetAppWarning), const SizedBox(height: 20),
        Text(l10n.whatToDelete, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _ResetOptionTile(icon: Icons.phone_android, title: l10n.localData, subtitle: l10n.localDataDesc, color: theme.colorScheme.error, onTap: () { Navigator.pop(dialogCtx); _showLocalResetConfirmation(context, ref); }),
        const SizedBox(height: 8),
        _ResetOptionTile(icon: Icons.delete_forever, title: l10n.allData, subtitle: l10n.allDataDesc, color: theme.colorScheme.error, onTap: () { Navigator.pop(dialogCtx); _showAllDataWarning(context, ref); }),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(l10n.actionCancel))],
    ));
  }

  /// Local data deletion.
  /// - With cloud sync: everything is synced first, then a simple type-DELETE
  ///   (data recoverable from cloud).
  /// - Without cloud sync (free tier), or when not all of it could be synced:
  ///   double-checkbox warning first, because there is no way to get it back.
  Future<void> _showLocalResetConfirmation(BuildContext context, WidgetRef ref) async {
    if (!ref.read(subscriptionProvider).hasCloudSync) return _showLocalNoCloudWarning(context, ref);
    final l10n = AppLocalizations.of(context)!;
    AppSnackbar.loading(context, l10n.resetSaving);
    final saved = await LocalReset.saveToCloud();
    if (!context.mounted) return;
    AppSnackbar.dismiss(context);
    saved
        ? _showTypeDeleteConfirmation(context, ref, _ResetScope.local)
        : _showLocalNoCloudWarning(context, ref, notSaved: true);
  }

  /// Free-tier local delete — SCREEN 1: Checkbox acknowledgments.
  /// Without cloud sync this deletes everything with no recovery.
  void _showLocalNoCloudWarning(BuildContext context, WidgetRef ref, {bool notSaved = false}) {
    final l10n = AppLocalizations.of(context)!;
    final check1 = ValueNotifier(false);
    final check2 = ValueNotifier(false);
    showDialog<void>(context: context, builder: (dialogCtx) {
      final theme = Theme.of(dialogCtx);
      final errorColor = theme.colorScheme.error;
      return AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, size: 48, color: errorColor),
        title: Text(l10n.allDataWarningTitle),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          _DeleteBullet(icon: Icons.phone_android, text: l10n.allDataWarningLocalData),
          const SizedBox(height: 6),
          _DeleteBullet(icon: Icons.settings, text: l10n.allDataWarningSettings),
          const SizedBox(height: 6),
          _DeleteBullet(icon: Icons.cloud_off, text: notSaved ? l10n.resetNotSaved : l10n.localNoCloudWarning),
          const SizedBox(height: 20),
          ValueListenableBuilder<bool>(valueListenable: check1, builder: (_, v, __) =>
            CheckboxListTile(
              value: v, onChanged: (val) => check1.value = val ?? false,
              title: Text(l10n.allDataIUnderstand, style: theme.textTheme.bodySmall),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true, contentPadding: EdgeInsets.zero,
              activeColor: errorColor,
            ),
          ),
          ValueListenableBuilder<bool>(valueListenable: check2, builder: (_, v, __) =>
            CheckboxListTile(
              value: v, onChanged: (val) => check2.value = val ?? false,
              title: Text(l10n.allDataNoUndo, style: theme.textTheme.bodySmall),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true, contentPadding: EdgeInsets.zero,
              activeColor: errorColor,
            ),
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(l10n.actionCancel)),
          ListenableBuilder(listenable: Listenable.merge([check1, check2]), builder: (_, __) {
            final ok = check1.value && check2.value;
            return FilledButton(
              style: FilledButton.styleFrom(backgroundColor: errorColor),
              onPressed: ok ? () { Navigator.pop(dialogCtx); _showTypeDeleteConfirmation(context, ref, _ResetScope.local); } : null,
              child: Text(l10n.actionContinue),
            );
          }),
        ],
      );
    }).then((_) { check1.dispose(); check2.dispose(); });
  }

  /// Simple type-DELETE confirmation screen (used by both local+cloud and all-data flows).
  void _showTypeDeleteConfirmation(BuildContext context, WidgetRef ref, _ResetScope scope) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final scopeLabel = switch (scope) { _ResetScope.local => l10n.resetScopeLocal, _ResetScope.all => l10n.resetScopeAll };
    showDialog<void>(context: context, builder: (dialogCtx) => AlertDialog(
      icon: Icon(Icons.delete_forever, size: 48, color: Theme.of(dialogCtx).colorScheme.error),
      title: Text(l10n.finalConfirmation),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(l10n.permanentlyDeleteWarning(scopeLabel)), const SizedBox(height: 16),
        Text(l10n.typeDeleteToConfirm, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 16),
        TextField(controller: controller, decoration: InputDecoration(hintText: l10n.typeDeleteHint, border: const OutlineInputBorder()), textCapitalization: TextCapitalization.characters, autofocus: true),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(l10n.actionCancel)),
        ListenableBuilder(listenable: controller, builder: (btnCtx, _) {
          final ok = isDeleteWord(l10n, controller.text);
          return FilledButton(style: FilledButton.styleFrom(backgroundColor: Theme.of(btnCtx).colorScheme.error), onPressed: ok ? () { Navigator.pop(dialogCtx); _performReset(context, ref, l10n, scope); } : null, child: Text(l10n.actionDelete));
        }),
      ],
    )).then((_) => controller.dispose());
  }

  /// All data — SCREEN 1: Checkbox acknowledgments showing exactly what will be deleted.
  void _showAllDataWarning(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final check1 = ValueNotifier(false);
    final check2 = ValueNotifier(false);
    showDialog<void>(context: context, builder: (dialogCtx) {
      final theme = Theme.of(dialogCtx);
      final errorColor = theme.colorScheme.error;
      return AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, size: 48, color: errorColor),
        title: Text(l10n.allDataWarningTitle),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          // What will be deleted
          _DeleteBullet(icon: Icons.cloud_off, text: l10n.allDataWarningCloudData),
          const SizedBox(height: 6),
          _DeleteBullet(icon: Icons.phone_android, text: l10n.allDataWarningLocalData),
          const SizedBox(height: 6),
          _DeleteBullet(icon: Icons.person_off, text: l10n.allDataWarningAccount),
          const SizedBox(height: 6),
          _DeleteBullet(icon: Icons.settings, text: l10n.allDataWarningSettings),
          const SizedBox(height: 20),
          // Checkbox acknowledgments
          ValueListenableBuilder<bool>(valueListenable: check1, builder: (_, v, __) =>
            CheckboxListTile(
              value: v, onChanged: (val) => check1.value = val ?? false,
              title: Text(l10n.allDataIUnderstand, style: theme.textTheme.bodySmall),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true, contentPadding: EdgeInsets.zero,
              activeColor: errorColor,
            ),
          ),
          ValueListenableBuilder<bool>(valueListenable: check2, builder: (_, v, __) =>
            CheckboxListTile(
              value: v, onChanged: (val) => check2.value = val ?? false,
              title: Text(l10n.allDataNoUndo, style: theme.textTheme.bodySmall),
              controlAffinity: ListTileControlAffinity.leading,
              dense: true, contentPadding: EdgeInsets.zero,
              activeColor: errorColor,
            ),
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: Text(l10n.actionCancel)),
          ListenableBuilder(listenable: Listenable.merge([check1, check2]), builder: (_, __) {
            final ok = check1.value && check2.value;
            return FilledButton(
              style: FilledButton.styleFrom(backgroundColor: errorColor),
              onPressed: ok ? () { Navigator.pop(dialogCtx); _showTypeDeleteConfirmation(context, ref, _ResetScope.all); } : null,
              child: Text(l10n.actionContinue),
            );
          }),
        ],
      );
    }).then((_) { check1.dispose(); check2.dispose(); });
  }

  Future<void> _performReset(BuildContext context, WidgetRef ref, AppLocalizations l10n, _ResetScope scope) async {
    // Capture DB reference before any navigation
    final db = ref.read(databaseProvider);
    final settingsNotifier = scope == _ResetScope.all
        ? ref.read(settingsProvider.notifier)
        : null;

    // Show a simple loading overlay so the user knows it's working. Keep its
    // route: PopScope(canPop: false) refuses maybePop(), so the error path
    // removes the route itself.
    DialogRoute<void>? progress;
    if (context.mounted) {
      progress = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black54,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.actionDelete, style: const TextStyle(fontSize: 16)),
                ]),
              ),
            ),
          ),
        ),
      );
      Navigator.of(context, rootNavigator: true).push(progress);
    }

    try {
      if (scope == _ResetScope.all) {
        if (!await deleteAccountThenData(db)) {
          // Offline or a server error: the account is still there, so
          // nothing here was deleted either. Say so and let them retry.
          if (progress != null && progress.isActive) progress.navigator?.removeRoute(progress);
          if (context.mounted) {
            AppSnackbar.error(context, l10n.deleteAllDataAccountFailed);
          }
          return;
        }
        // The preferences are cleared already; this resets what the
        // running app holds (the web build does not restart).
        await settingsNotifier?.resetToDefaults();
      } else {
        await LocalReset.deleteRecipes(db);
      }
    } catch (e) {
      // The wipe runs in a transaction — an exception means it ROLLED
      // BACK and nothing was deleted. Don't force-close as if it
      // succeeded; tell the user and bail so they can retry/report.
      logError('Reset', e);
      if (progress != null && progress.isActive) progress.navigator?.removeRoute(progress); // drop progress dialog
      if (context.mounted) {
        AppSnackbar.error(context, AppLocalizations.of(context)!.resetFailedNothingDeleted);
      }
      return;
    }

    // Force-close the app so it restarts clean.
    // This avoids all the fragile state management of trying to
    // navigate while providers are rebuilding against empty data.
    if (kIsWeb) {
      // Web: reload the page
      // ignore: undefined_prefixed_name
      // Use go_router to navigate to splash as fallback
      if (context.mounted) context.go('/splash');
    } else {
      // Mobile/desktop: close the app — user reopens to fresh state
      SystemNavigator.pop();
      // Fallback if SystemNavigator.pop() doesn't work (iOS)
      quitApp();
    }
  }

}

// ════════════════════════════════════════════
//  CORE WIDGETS
// ════════════════════════════════════════════

enum _ResetScope { local, all }

/// "Delete all data": the account on the server first, then everything on
/// this device: the database, the photos, every setting and what is kept
/// in preferences (pantry, cook history, Kitchen Buddy...), and the Kroger
/// connection (see [DeviceDataWiper]). When there is an account and it
/// could not be deleted (offline, a server error), nothing is deleted and
/// this says false: wiping the device and quitting would leave the cloud
/// account and its data behind while the app said they were gone.
///
/// [documentsDir] and [sharedDocuments] are for tests (see
/// [DeviceDataWiper.wipe]).
Future<bool> deleteAccountThenData(AppDatabase db, {String? documentsDir, bool? sharedDocuments}) async {
  if (AuthService.instance.isSignedIn && !await AuthService.instance.deleteAccount()) return false;
  final photos = await DeviceDataWiper.photoPaths(db);
  // Throws (and rolls back) before anything else is touched.
  await db.deleteAllUserData();
  // The copies of what was just deleted. Libraries of other accounts stay.
  try {
    await SafetyCopies.deleteAll();
    await AutoBackupService.instance.deleteInApp();
  } catch (e) {
    debugPrint('[Wipe] Copies and backups: $e');
  }
  final keep = kIsWeb ? const <String>{} : await SafetyCopies.photoPathsElsewhere();
  await DeviceDataWiper.wipe(photoPaths: photos, keep: keep, documentsDir: documentsDir, sharedDocuments: sharedDocuments);
  return true;
}

/// Hands the desktop settings pane's current page to the pane navigator's
/// root route (which is built once), so switching sections just rebuilds it.
class _SettingsPaneContent extends InheritedWidget {
  final Widget page;
  const _SettingsPaneContent({required this.page, required super.child});

  @override
  bool updateShouldNotify(_SettingsPaneContent oldWidget) => oldWidget.page != page;
}

class _SettingsPaneRoot extends StatelessWidget {
  const _SettingsPaneRoot();

  @override
  Widget build(BuildContext context) {
    final page = context.dependOnInheritedWidgetOfExactType<_SettingsPaneContent>()?.page;
    return Material(color: context.appColors.desktopPage, child: page ?? const SizedBox.shrink());
  }
}

/// A group of settings: its rows, and [danger] rows in a card of their own.
class _Group {
  final SettingsGroup id;
  final String title;
  final String? summary;
  final IconData icon;
  final List<Widget> rows;
  final List<Widget> danger;

  /// The whole group is this one page.
  final Widget? page;
  const _Group({
    required this.id,
    required this.title,
    required this.icon,
    required this.rows,
    this.summary,
    this.danger = const [],
    this.page,
  });
}

class _GroupRows extends StatelessWidget {
  final _Group group;
  final bool desktop;
  const _GroupRows(this.group, {this.desktop = false});

  Widget _card(BuildContext context, List<Widget> children) {
    if (children.isEmpty) return const SizedBox.shrink();
    if (!desktop) return TouchGroup(children: children);
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      child: Material(
        color: c.desktopWell,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.lgAll,
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: Space.lg,
                  endIndent: Space.lg,
                  color: c.hairline,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(context, group.rows),
        if (group.rows.isNotEmpty && group.danger.isNotEmpty) const SizedBox(height: Space.lg),
        _card(context, group.danger),
      ],
    );
  }
}

class _ResetOptionTile extends StatelessWidget {
  final IconData icon; final String title; final String subtitle; final Color color; final VoidCallback onTap;
  const _ResetOptionTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: 0.3)), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(icon, color: color, size: 24), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: color)),
            Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ])),
          Icon(Icons.chevron_right, color: color, size: 20),
        ]),
      ),
    ));
  }
}

class _DeleteBullet extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DeleteBullet({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(children: [
      Icon(icon, size: 18, color: theme.colorScheme.error),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
    ]);
  }
}

// ════════════════════════════════════════════
//  TEXT SCALE TILE
// ════════════════════════════════════════════

class _TextScaleTile extends StatelessWidget {
  final double currentScale;
  final ValueChanged<double> onScaleChanged;
  const _TextScaleTile({required this.currentScale, required this.onScaleChanged});

  String _label(AppLocalizations l10n) {
    if (currentScale <= 0.85) return l10n.textSizeSmall;
    if (currentScale <= 0.95) return l10n.textSizeDefault;
    if (currentScale <= 1.05) return l10n.textSizeMedium;
    if (currentScale <= 1.15) return l10n.textSizeLarge;
    return l10n.textSizeExtraLarge;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TouchRow(
      icon: Icons.text_fields_rounded,
      title: l10n.textSize,
      value: _label(l10n),
      chevron: false,
      onTap: () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    double temp = currentScale;
    Responsive.showAdaptiveSheet(context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SheetHandle(top: 0),
          SheetTitle(l10n.textSize, subtitle: l10n.settingsTextSizeSubtitle, inset: false),
          const SizedBox(height: Space.sm),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.textSizePreview, style: TextStyle(fontSize: 12 * temp, color: theme.colorScheme.outline)),
              const SizedBox(height: 4),
              Text(l10n.previewRecipeTitle, style: TextStyle(fontSize: 16 * temp, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(l10n.previewRecipeIngredients, style: TextStyle(fontSize: 14 * temp, color: theme.colorScheme.onSurfaceVariant)),
            ]),
          ),
          const SizedBox(height: 24),
          Row(children: [
            Text('A', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.outline)),
            Expanded(child: Slider(value: temp, min: 0.8, max: 1.3, divisions: 5, label: '${(temp * 100).round()}%', onChanged: (v) { ss(() => temp = v); onScaleChanged(v); })),
            Text('A', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.outline)),
          ]),
          const SizedBox(height: 4),
          Text('${(temp * 100).round()}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.accentText)),
          const SizedBox(height: 16),
        ]),
      )),
    ));
  }
}

// ════════════════════════════════════════════
//  MEASUREMENT SYSTEM TILE
// ════════════════════════════════════════════

class _MeasurementSystemTile extends StatelessWidget {
  final MeasurementSystem currentSystem;
  final ValueChanged<MeasurementSystem> onSystemSelected;
  const _MeasurementSystemTile({required this.currentSystem, required this.onSystemSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return TouchRow(
      icon: Icons.straighten,
      title: l10n.settingsMeasurements,
      value: currentSystem == MeasurementSystem.us ? l10n.settingsMeasurementsUS : l10n.settingsMeasurementsMetric,
      chevron: false,
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SheetTitle(l10n.settingsMeasurements),
          ListTile(title: Text(l10n.settingsMeasurementsUS), subtitle: Text(l10n.usUnits), trailing: currentSystem == MeasurementSystem.us ? Icon(Icons.check, color: theme.accentText) : null, onTap: () { onSystemSelected(MeasurementSystem.us); Navigator.pop(context); }),
          ListTile(title: Text(l10n.settingsMeasurementsMetric), subtitle: Text(l10n.metricUnits), trailing: currentSystem == MeasurementSystem.metric ? Icon(Icons.check, color: theme.accentText) : null, onTap: () { onSystemSelected(MeasurementSystem.metric); Navigator.pop(context); }),
          const SizedBox(height: 16),
        ])));
      },
    );
  }
}

// ════════════════════════════════════════════
//  WEEK START DAY TILE
// ════════════════════════════════════════════

class _WeekStartDayTile extends StatelessWidget {
  final int currentDay;
  final ValueChanged<int> onDaySelected;
  const _WeekStartDayTile({required this.currentDay, required this.onDaySelected});

  String _name(BuildContext context, int d) {
    final l = AppLocalizations.of(context)!;
    return switch (d) { 1 => l.monday, 2 => l.tuesday, 3 => l.wednesday, 4 => l.thursday, 5 => l.friday, 6 => l.saturday, 7 => l.sunday, _ => l.monday };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return TouchRow(
      icon: Icons.calendar_today,
      title: l10n.settingsWeekStartDay,
      value: _name(context, currentDay),
      chevron: false,
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SheetTitle(l10n.settingsWeekStartDay),
          for (final d in [1,2,3,4,5,6,7])
            ListTile(title: Text(_name(context, d)), trailing: currentDay == d ? Icon(Icons.check, color: theme.accentText) : null, onTap: () { onDaySelected(d); Navigator.pop(context); }),
          const SizedBox(height: 16),
        ])));
      },
    );
  }
}

// ════════════════════════════════════════════
//  HOUSEHOLD SIZE TILE
// ════════════════════════════════════════════

/// Planner > the household's usual number of people: where new planned meals
/// start, so their shopping lists scale to it. 0 = each recipe's own servings.
class _HouseholdServingsTile extends StatelessWidget {
  final int people;
  final ValueChanged<int?> onChanged;
  const _HouseholdServingsTile({required this.people, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TouchRow(
      icon: Icons.people_alt_outlined,
      title: l10n.settingsHouseholdServings,
      value: people > 0 ? l10n.plannedServingsPeople(people) : l10n.settingsHouseholdServingsUnset,
      chevron: false,
      onTap: () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int? current = people > 0 ? people : null;
    Responsive.showAdaptiveSheet(context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.xl),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SheetHandle(top: 0),
          SheetTitle(l10n.settingsHouseholdServings, subtitle: l10n.settingsHouseholdServingsHint, inset: false),
          const SizedBox(height: Space.md),
          PlannedServingsStepper(
            value: current,
            recipeServings: null,
            onChanged: (v) {
              ss(() => current = v);
              onChanged(v);
            },
          ),
          const SizedBox(height: 8),
          if (current != null)
            TextButton(
              onPressed: () {
                ss(() => current = null);
                onChanged(null);
              },
              child: Text(l10n.settingsHouseholdServingsUnset),
            ),
          const SizedBox(height: 8),
        ]),
      )),
    ));
  }
}

// ════════════════════════════════════════════
//  LANGUAGE TILE
// ════════════════════════════════════════════

class _LanguageTile extends StatelessWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageSelected;
  const _LanguageTile({required this.currentLanguage, required this.onLanguageSelected});

  static const _system = 'system';

  String _name(AppLocalizations l10n, SupportedLanguage lang) =>
      lang.code == _system ? l10n.settingsSystemLanguage : lang.nativeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TouchRow(
      icon: Icons.language,
      title: l10n.settingsLanguage,
      value: _name(
        l10n,
        supportedLanguages.firstWhere((lang) => lang.code == currentLanguage, orElse: () => supportedLanguages.first),
      ),
      chevron: false,
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => DraggableScrollableSheet(
          expand: false, initialChildSize: 0.6, maxChildSize: 0.85, minChildSize: 0.3,
          builder: (context, sc) => SafeArea(child: Column(children: [
            SheetTitle(l10n.settingsLanguage),
            Expanded(child: ListView(controller: sc, children: [
              ...supportedLanguages.map((lang) => ListTile(
                leading: SizedBox(
                  width: 30,
                  child: lang.code == _system
                      ? Icon(Icons.language_rounded, color: context.appColors.textSecondary)
                      : LanguageFlag(lang.code),
                ),
                title: Text(_name(l10n, lang)),
                // Only where it adds something: not "English, English".
                subtitle: lang.code == _system || lang.name == lang.nativeName ? null : Text(lang.name),
                trailing: currentLanguage == lang.code ? Icon(Icons.check, color: Theme.of(context).accentText) : null,
                onTap: () { onLanguageSelected(lang.code); Navigator.pop(context); },
              )),
              const SizedBox(height: 16),
            ])),
          ])),
        ));
      },
    );
  }
}


// ════════════════════════════════════════════
//  EXPORT OPTIONS SHEET
// ════════════════════════════════════════════

class _ExportOptionsSheet extends StatefulWidget {
  final AppLocalizations l10n;
  final VoidCallback onExportCookbook;
  final ValueChanged<ExportOptions> onExportSelective;
  final ValueChanged<ExportOptions>? onExportFullZip;
  final ValueChanged<ExportOptions>? onSaveFullZip;
  const _ExportOptionsSheet({required this.l10n, required this.onExportCookbook, required this.onExportSelective, this.onExportFullZip, this.onSaveFullZip});
  @override
  State<_ExportOptionsSheet> createState() => _ExportOptionsSheetState();
}

class _ExportOptionsSheetState extends State<_ExportOptionsSheet> {
  bool _showAdvanced = false;
  bool _cookbooks = true, _shoppingLists = true, _mealPlans = true;
  bool _tags = true, _customCategories = true, _customCourses = true;
  // Applies to the full ZIP backup (Save/Share). Default on.
  bool _zipIncludeShopping = true;

  ExportOptions get _zipOptions => ExportOptions(
        cookbooks: true,
        shoppingLists: _zipIncludeShopping,
        mealPlans: true,
        tags: true,
        customCategories: true,
        customCourses: true,
      );

  int get _checkedCount => [_cookbooks, _shoppingLists, _mealPlans, _tags, _customCategories, _customCourses].where((b) => b).length;
  bool get _allChecked => _checkedCount == 6;
  bool get _noneChecked => _checkedCount == 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = widget.l10n;
    final l10n = AppLocalizations.of(context)!;
    final buttonLabel = _allChecked ? l.exportFullBackup : _noneChecked ? l10n.settingsExportNone : l10n.settingsExportPartial;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: SheetPresentation.surfaceRadius(context),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.md),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, Space.xs),
            child: SheetTitle(l.settingsExport, inset: false),
          ),

          // ── Primary: save backup to device (normal "Save as…") ──
          if (widget.onSaveFullZip != null)
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: Text(l10n.exportSaveToDevice),
              subtitle: Text(l10n.exportSaveToDeviceSubtitle),
              trailing: const Icon(Icons.chevron_right),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
              onTap: () => widget.onSaveFullZip!(_zipOptions),
            ),
          if (widget.onSaveFullZip != null) const SizedBox(height: 8),

          // ── Share backup (send to another app/device) ──
          if (widget.onExportFullZip != null)
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: Text(l10n.exportShareZip),
              subtitle: Text(l10n.exportShareZipSubtitle),
              trailing: const Icon(Icons.chevron_right),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: theme.colorScheme.surfaceContainerHigh,
              onTap: () => widget.onExportFullZip!(_zipOptions),
            ),

          const SizedBox(height: 12),

          // ── Advanced toggle ──
          InkWell(
            onTap: () => setState(() => _showAdvanced = !_showAdvanced),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    _showAdvanced ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.exportAdvanced,
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline),
                  ),
                ],
              ),
            ),
          ),

          // ── Advanced options (collapsed by default) ──
          if (_showAdvanced) ...[
            const SizedBox(height: 4),
            // Full-zip content toggle: shopping lists in/out (default in)
            SwitchListTile(
              dense: true,
              title: Text(l10n.exportZipIncludeShopping),
              subtitle: Text(l10n.exportZipIncludeShoppingSubtitle),
              value: _zipIncludeShopping,
              onChanged: (v) => setState(() => _zipIncludeShopping = v),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: Text(l.exportCurrentCookbook),
              subtitle: Text(l10n.exportCurrentCookbookSubtitle),
              trailing: const Icon(Icons.chevron_right),
              dense: true,
              onTap: widget.onExportCookbook,
            ),
            const Divider(height: 1),
            Padding(padding: const EdgeInsets.only(top: 12, bottom: 4), child: Text(l10n.exportJsonCustom, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
            _Chk(title: l.exportCookbooksRecipes, value: _cookbooks, onChanged: (v) => setState(() => _cookbooks = v ?? true)),
            _Chk(title: l.exportShoppingLists, value: _shoppingLists, onChanged: (v) => setState(() => _shoppingLists = v ?? false)),
            _Chk(title: l.exportMealPlans, value: _mealPlans, onChanged: (v) => setState(() => _mealPlans = v ?? false)),
            _Chk(title: l.exportTags, value: _tags, onChanged: (v) => setState(() => _tags = v ?? false)),
            _Chk(title: l.exportCategories, value: _customCategories, onChanged: (v) => setState(() => _customCategories = v ?? false)),
            _Chk(title: l.exportCourses, value: _customCourses, onChanged: (v) => setState(() => _customCourses = v ?? false)),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(
              onPressed: _noneChecked ? null : () => widget.onExportSelective(ExportOptions(cookbooks: _cookbooks, shoppingLists: _shoppingLists, mealPlans: _mealPlans, tags: _tags, customCategories: _customCategories, customCourses: _customCourses)),
              icon: const Icon(Icons.download, size: 18), label: Text(buttonLabel),
            )),
          ],
          const SizedBox(height: 12),
        ]),
      )),
    );
  }
}

class _Chk extends StatelessWidget {
  final String title; final bool value; final ValueChanged<bool?> onChanged;
  const _Chk({required this.title, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => CheckboxListTile(title: Text(title), value: value, onChanged: onChanged, dense: true, controlAffinity: ListTileControlAffinity.leading, contentPadding: EdgeInsets.zero);
}