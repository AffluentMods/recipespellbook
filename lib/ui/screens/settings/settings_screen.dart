import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../utils/app_exit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/ui/screens/settings/pantry_screen.dart';
import '../../../data/app_enums.dart';
import '../../../database/database.dart';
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
import '../../widgets/app_controls.dart';
import 'account_screen.dart';

import '../../../providers/settings_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/device_data_wiper.dart';
import '../../../services/export_import_service.dart';
import '../../../services/share_file.dart';
import '../../../services/family_service.dart';
import '../../../services/onboarding_service.dart';
import '../../../services/sync_service.dart';
import '../../../services/revenuecat_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/backup_restore.dart';
import 'allergy_settings_screen.dart';
import 'custom_theme_screen.dart';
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

// ════════════════════════════════════════════════════════════
//  SETTINGS SCREEN
// ════════════════════════════════════════════════════════════

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  /// Desktop two-pane: the section shown on the right (by title), or
  /// [_accountKey] for the account page. Null = first section.
  String? _desktopSection;
  static const _accountKey = '__account';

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
            color: context.appColors.surfaceRaised,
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

  Widget? _section({required String title, required IconData icon, required List<Widget?> children}) {
    final visible = children.whereType<Widget>().toList();
    if (visible.isEmpty) return null;
    return _Section(title: title, icon: icon, children: visible);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final isFree = ref.watch(subscriptionProvider).tier == SubscriptionTier.free;

    // FIX: Use untyped list literal so Widget? returns from _section() are accepted.
    // .whereType<Widget>() at the end filters out nulls.
    final sections = [
      // ─── ACCOUNT ───
      if (_query.isEmpty) _AccountCard(authState: auth, isFree: isFree),

      // ─── APPEARANCE ───
      _section(title: l10n.settingsAppearance, icon: Icons.palette_outlined, children: [
        _m(l10n.settingsTheme) ? _ThemeSelectionTile(
          currentTheme: s.appTheme,
          onThemeSelected: (t) => ref.read(settingsProvider.notifier).setAppTheme(t),
        ) : null,
        _m(l10n.settingsThemeMode) ? _ThemeModeTile(
          currentMode: s.themeMode,
          onModeSelected: (m) => ref.read(settingsProvider.notifier).setThemeMode(m),
        ) : null,
        _m(l10n.settingsLanguage) ? _LanguageTile(
          currentLanguage: s.languageCode,
          onLanguageSelected: (c) => ref.read(settingsProvider.notifier).setLanguage(c),
        ) : null,
        _m(l10n.textSize, 'accessibility font') ? _TextScaleTile(
          currentScale: s.textScaleFactor,
          onScaleChanged: (v) => ref.read(settingsProvider.notifier).setTextScaleFactor(v),
        ) : null,
        _m(l10n.nutritionDisplay) ? _Tile(
          icon: Icons.tune, title: l10n.nutritionDisplay, subtitle: l10n.nutritionDisplaySubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const NutritionSettingsScreen(), maxWidth: 600, maxHeight: 500);
            } else {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NutritionSettingsScreen()));
            }
          },
        ) : null,
        _m(l10n.settingsWeekStartDay) ? _WeekStartDayTile(
          currentDay: s.weekStartDay,
          onDaySelected: (d) => ref.read(settingsProvider.notifier).setWeekStartDay(d),
        ) : null,
        // Every section of Home, the "What are you craving?" button and what
        // goes into "Jump back in" (once Settings > Quick Access).
        _m(l10n.settingsHomeScreen,
            '${l10n.settingsHomeScreenSubtitle} ${l10n.settingsQuickAccess} ${l10n.settingsSurpriseMe} '
            '${l10n.cravingCardTitle} ${l10n.homeJumpBackIn} quick access surprise dashboard') ? _Tile(
          icon: Icons.dashboard_customize_outlined, title: l10n.settingsHomeScreen,
          subtitle: l10n.settingsHomeScreenSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const HomeScreenSettingsScreen(), maxWidth: 700, maxHeight: 640);
            } else {
              context.push(homeScreenSettingsPath);
            }
          },
        ) : null,
      ]),

      // ─── RECIPES ───
      _section(title: l10n.settingsRecipes, icon: Icons.menu_book_outlined, children: [
        _m(l10n.settingsIngredientLayout) ? _Tile(
          icon: Icons.format_align_left, title: l10n.settingsIngredientLayout,
          subtitle: s.ingredientLayout == IngredientLayout.columnar ? l10n.ingredientLayoutColumnar : l10n.ingredientLayoutInline,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const IngredientLayoutSettingsScreen(), maxWidth: 700, maxHeight: 500);
            } else {
              context.push('/settings/ingredient-layout');
            }
          },
        ) : null,
        _m(l10n.settingsMeasurements, 'metric imperial') ? _MeasurementSystemTile(
          currentSystem: s.measurementSystem,
          onSystemSelected: (v) => ref.read(settingsProvider.notifier).setMeasurementSystem(v),
        ) : null,
        _m('Auto-convert recipe units', 'convert units original metric imperial default') ? SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          secondary: _SettingIcon(Icons.swap_horiz, color: Theme.of(context).colorScheme.primary),
          title: const Text('Auto-convert recipe units', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          subtitle: Text(
            s.autoConvertUnits
                ? 'Automatically convert ingredients to ${s.measurementSystem.displayName}'
                : 'Off: always keep each recipe in its original units',
            style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          value: s.autoConvertUnits,
          onChanged: (v) => ref.read(settingsProvider.notifier).setAutoConvertUnits(v),
        ) : null,
        _m(l10n.settingsAllergies, 'allergy') ? _Tile(
          icon: Icons.warning_amber,
          title: l10n.settingsAllergies,
          subtitle: l10n.settingsAllergiesSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const AllergySettingsScreen(), maxWidth: 800, maxHeight: 600);
            } else {
              context.push('/settings/allergies');
            }
          },
        ) : null,
      ]),

      // ─── SHOPPING & PLANNING ───
      _section(title: l10n.settingsShoppingPlanning, icon: Icons.shopping_cart_outlined, children: [
        _m(l10n.settingsHouseholdServings, 'people servings family meal plan') ? _HouseholdServingsTile(
          people: s.householdServings,
          onChanged: (n) => ref.read(settingsProvider.notifier).setHouseholdServings(n),
        ) : null,
        _m(l10n.myPantry, 'always on hand') ? _Tile(
          icon: Icons.kitchen, title: l10n.myPantry, subtitle: l10n.itemsAlwaysOnHand,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const PantryScreen(), maxWidth: 800, maxHeight: 600);
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PantryScreen()));
            }
          },
        ) : null,
        _m(l10n.settingsShoppingCategories) ? _Tile(
          icon: Icons.view_list, title: l10n.settingsShoppingCategories, subtitle: l10n.settingsShoppingCategoriesSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const ManageShoppingCategoriesScreen(), maxWidth: 700, maxHeight: 550);
            } else {
              context.push('/settings/shopping-categories');
            }
          },
        ) : null,
        _m(l10n.trashTitle, 'deleted') ? _Tile(
          icon: Icons.delete_outline, title: l10n.trashTitle, subtitle: l10n.trashSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const TrashScreen(), maxWidth: 800, maxHeight: 600);
            } else {
              context.push('/settings/trash');
            }
          },
        ) : null,
      ]),

      // ─── NOTIFICATIONS ─── (push exists on Android and iOS only)
      if (supportsFirebaseMessaging)
        _section(title: l10n.settingsNotifications, icon: Icons.notifications_outlined, children: [
          _Tile(
            icon: Icons.notifications_outlined,
            title: l10n.settingsNotifications,
            subtitle: l10n.settingsNotifManagePreferences,
            onTap: () {
              if (Responsive.isDesktopLayout(context)) {
                _openSettingsPanel(const NotificationSettingsScreen(), maxWidth: 600, maxHeight: 640);
              } else {
                context.push('/settings/notifications');
              }
            },
          ),
        ]),

      // ─── MANAGE ───
      _section(title: l10n.settingsManage, icon: Icons.tune, children: [
        _m(l10n.settingsManageTags, 'tag label') ? _Tile(
          icon: Icons.local_offer_outlined, title: l10n.settingsManageTags, subtitle: l10n.settingsManageTagsSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const ManageTagsScreen(), maxWidth: 800, maxHeight: 600);
            } else {
              context.push('/settings/tags');
            }
          },
        ) : null,
        _m(l10n.settingsManageCourses, 'course meal') ? _Tile(
          icon: Icons.restaurant_menu, title: l10n.settingsManageCourses, subtitle: l10n.settingsManageCoursesSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const ManageCoursesScreen(), maxWidth: 700, maxHeight: 550);
            } else {
              context.push('/settings/courses');
            }
          },
        ) : null,
        _m(l10n.settingsManageCategories, 'category') ? _Tile(
          icon: Icons.category_outlined, title: l10n.settingsManageCategories, subtitle: l10n.settingsManageCategoriesSubtitle,
          onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _openSettingsPanel(const ManageCategoriesScreen(), maxWidth: 700, maxHeight: 550);
            } else {
              context.push('/settings/categories');
            }
          },
        ) : null,
      ]),

      // ─── FAMILY ───
      if (_query.isEmpty || _m(l10n.settingsFamily, 'sharing invite members household'))
        _section(title: l10n.settingsFamily, icon: Icons.family_restroom, children: [
          _m(l10n.familySharing, 'invite share cookbook list') ? _Tile(
            icon: Icons.family_restroom, title: l10n.familySharing,
            subtitle: FamilyService.instance.isInFamily
                ? l10n.familyManage
                : l10n.familySharingSubtitle,
            onTap: () {
              if (Responsive.isDesktopLayout(context)) {
                _openSettingsPanel(const FamilyScreen(), maxWidth: 700, maxHeight: 550);
              } else {
                context.push('/settings/family');
              }
            },
          ) : null,
        ]),

      // ─── DATA ───
      _section(title: l10n.settingsData, icon: Icons.storage_outlined, children: [
        _m(l10n.settingsExport, 'backup') ? _Tile(
          icon: Icons.file_upload_outlined, title: l10n.settingsExport, subtitle: l10n.settingsExportSubtitle,
          onTap: () => _showExportOptions(context, ref),
        ) : null,
        _m(l10n.settingsImport, 'restore') ? _Tile(
          icon: Icons.file_download_outlined, title: l10n.settingsImport, subtitle: l10n.settingsImportSubtitle,
          onTap: () => _showImportOptions(context, ref),
        ) : null,
        _m(l10n.settingsRestoreDefaults, 'starter recipes default') ? _Tile(
          icon: Icons.auto_fix_high_rounded, title: l10n.settingsRestoreDefaults, subtitle: l10n.settingsRestoreDefaultsSubtitle,
          onTap: () => _restoreDefaultRecipes(context, ref),
        ) : null,
        _m(l10n.settingsDeleteData, 'erase reset') ? _Tile(
          icon: Icons.delete_forever_outlined, title: l10n.settingsDeleteData, subtitle: l10n.settingsDeleteDataSubtitle,
          titleColor: theme.colorScheme.error,
          onTap: () => _showResetConfirmation(context, ref),
        ) : null,
      ]),

      // TODO: Kitchen Buddy — hidden for now. Finish if app grows and community wants it.
      // See lib/ui/screens/kitchen_buddy/, lib/ui/widgets/kitchen_buddy/

      // ─── ABOUT ───
      if (_query.isEmpty || _m(l10n.appTitle, 'version about'))
        _Section(title: l10n.settingsAbout, icon: Icons.info_outline, children: [
          _Tile(
            icon: Icons.info_outline, title: l10n.appTitle,
            subtitle: l10n.settingsVersion(ref.watch(appVersionProvider).valueOrNull ?? '...'),
            onTap: () => context.push('/about'),
          ),
        ]),
    ].whereType<Widget>().toList();

    if (Responsive.isDesktopLayout(context)) {
      return _buildDesktop(context, sections, auth);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true, snap: true,
            centerTitle: false,
            backgroundColor: context.appColors.surface,
            title: Text(
              l10n.settingsTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: context.appColors.textPrimary,
              ),
            ),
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
          if (sections.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 48, color: theme.colorScheme.outline),
                    const SizedBox(height: 12),
                    Text(l10n.settingsNoMatchingSettings,
                        style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.outline)),
                  ],
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Responsive.constrainWidth(context, maxWidth: Responsive.settingsListMaxWidth, child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(children: sections),
              )),
            ),
        ],
      ),
    );
  }

  // ─── DESKTOP: section list + page (like System Settings) ───

  void _selectDesktopSection(String key) {
    _paneNavKey.currentState?.popUntil((r) => r.isFirst);
    setState(() => _desktopSection = key);
  }

  Widget _buildDesktop(BuildContext context, List<Widget> sections, AuthState auth) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final named = sections.whereType<_Section>().toList();
    final selectedKey = _desktopSection ?? (named.isNotEmpty ? named.first.title : _accountKey);
    final selected = named.where((s) => s.title == selectedKey).firstOrNull;

    Widget page;
    if (_query.isNotEmpty) {
      page = named.isEmpty
          ? Center(
              child: Text(l10n.settingsNoMatchingSettings,
                  style: TextStyle(color: c.textTertiary)),
            )
          : Responsive.constrainScrollable(
              maxWidth: 720,
              minHorizontal: Space.xxl,
              bottom: Space.huge,
              builder: (context, pad) => ListView(
                padding: pad,
                children: [for (final s in named) s],
              ),
            );
    } else if (selectedKey == _accountKey || selected == null) {
      page = const AccountScreen();
    } else {
      page = Responsive.constrainScrollable(
        maxWidth: 720,
        minHorizontal: Space.xxl,
        top: Space.xl,
        bottom: Space.huge,
        builder: (context, pad) => ListView(
          padding: pad,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
              child: Text(
                selected.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
              ),
            ),
            _Section(
              title: selected.title,
              icon: selected.icon,
              showTitle: false,
              children: selected.children,
            ),
          ],
        ),
      );
    }

    final user = auth.user;
    final avatarUrl = user?.avatarUrl;
    final hasAvatar = auth.isSignedIn && avatarUrl != null && avatarUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: c.surface,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 264,
            child: ColoredBox(
              color: c.textPrimary.withValues(alpha: 0.018),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Space.md, Space.xl, Space.md, Space.xl),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.sm, 0, Space.sm, Space.md),
                    child: Text(
                      l10n.settingsTitle,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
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
                    color: selectedKey == _accountKey && _query.isEmpty ? c.selectedFill : Colors.transparent,
                    borderRadius: Radii.mdAll,
                    child: InkWell(
                      onTap: () => _selectDesktopSection(_accountKey),
                      borderRadius: Radii.mdAll,
                      hoverColor: c.hoverFill,
                      splashFactory: NoSplash.splashFactory,
                      child: Padding(
                        padding: const EdgeInsets.all(Space.sm + 2),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: c.accent.withValues(alpha: 0.16),
                              backgroundImage: hasAvatar ? NetworkImage(resolveAvatarUrl(avatarUrl)) : null,
                              onBackgroundImageError: hasAvatar ? (_, _) {} : null,
                              child: hasAvatar
                                  ? null
                                  : Icon(Icons.person_outline_rounded, size: 18, color: c.accent),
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
                  for (final section in named)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1),
                      child: NavRow(
                        icon: section.icon,
                        label: section.title,
                        selected: _query.isEmpty && section.title == selectedKey,
                        onTap: () {
                          if (_query.isNotEmpty) {
                            _searchController.clear();
                            _query = '';
                          }
                          _selectDesktopSection(section.title);
                        },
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
          if (context.mounted) AppSnackbar.error(context, l10n.somethingWentWrong(e.toString()));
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
          if (context.mounted) AppSnackbar.error(context, l10n.somethingWentWrong(e.toString()));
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
      if (context.mounted) AppSnackbar.error(context, l10n.somethingWentWrong(e.toString()));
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
          Padding(padding: const EdgeInsets.all(16), child: Text(l10n.settingsImport, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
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
            title: const Text('Import & update existing'),
            subtitle: const Text('Updates matching cookbooks and recipes in place, adds new ones'),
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
        AppSnackbar.error(context, l10n.somethingWentWrong(e.toString()));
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
  /// - With cloud sync: simple type-DELETE (data recoverable from cloud).
  /// - Without cloud sync (free tier): double-checkbox warning first,
  ///   because this is ALL their data with no way to get it back.
  void _showLocalResetConfirmation(BuildContext context, WidgetRef ref) {
    final hasCloud = ref.read(subscriptionProvider).hasCloudSync;
    if (hasCloud) {
      _showTypeDeleteConfirmation(context, ref, _ResetScope.local);
    } else {
      _showLocalNoCloudWarning(context, ref);
    }
  }

  /// Free-tier local delete — SCREEN 1: Checkbox acknowledgments.
  /// Without cloud sync this deletes everything with no recovery.
  void _showLocalNoCloudWarning(BuildContext context, WidgetRef ref) {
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
          _DeleteBullet(icon: Icons.cloud_off, text: l10n.localNoCloudWarning),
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
          final ok = controller.text.toUpperCase() == l10n.typeDeleteHint.toUpperCase();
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
          if (context.mounted) {
            Navigator.of(context, rootNavigator: true).maybePop(); // drop progress dialog
            AppSnackbar.error(context, l10n.deleteAllDataAccountFailed);
          }
          return;
        }
        // The preferences are cleared already; this resets what the
        // running app holds (the web build does not restart).
        await settingsNotifier?.resetToDefaults();
      } else {
        await db.deleteLocalRecipeData();
        await SyncService.instance.clearLastSyncAt();
      }
    } catch (e) {
      // The wipe runs in a transaction — an exception means it ROLLED
      // BACK and nothing was deleted. Don't force-close as if it
      // succeeded; tell the user and bail so they can retry/report.
      debugPrint('Reset error: $e');
      if (progress != null && progress.isActive) progress.navigator?.removeRoute(progress); // drop progress dialog
      if (context.mounted) {
        AppSnackbar.error(context, AppLocalizations.of(context)!.resetFailedNothingDeleted('$e'));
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
//  ACCOUNT CARD
// ════════════════════════════════════════════

class _AccountCard extends ConsumerWidget {
  final AuthState authState;
  final bool isFree;
  const _AccountCard({required this.authState, required this.isFree});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isIn = authState.isSignedIn;
    final user = authState.user;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Material(
        color: context.appColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.lgAll,
          side: BorderSide(color: context.appColors.hairline),
        ),
        child: InkWell(
          onTap: () => context.push('/settings/account'),
          borderRadius: Radii.lgAll,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colorScheme.primary.withValues(alpha: 0.15)),
                child: isIn && user?.avatarUrl != null && user!.avatarUrl!.isNotEmpty
                    ? ClipOval(child: Image.network(user.avatarUrl!, width: 48, height: 48, fit: BoxFit.cover, cacheWidth: 96, cacheHeight: 96, errorBuilder: (_, __, ___) => _avatar(theme, user.displayName)))
                    : _avatar(theme, user?.displayName),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(isIn ? (user?.displayName ?? l10n.settingsUserFallback) : l10n.signIn, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  const _TierBadge(),
                ]),
                const SizedBox(height: 2),
                Text(isIn ? (user?.email ?? '') : l10n.signInDescription, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline), maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
              Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _avatar(ThemeData theme, String? name) {
    return Center(child: Text((name != null && name.isNotEmpty) ? name[0].toUpperCase() : '?',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)));
  }
}

class _TierBadge extends ConsumerWidget {
  const _TierBadge();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tier = ref.watch(subscriptionProvider).tier;
    final (label, color) = switch (tier) {
      SubscriptionTier.free => (l10n.tierFree, Theme.of(context).colorScheme.outline),
      SubscriptionTier.premium => (l10n.tierPremium, Colors.amber.shade700),
      SubscriptionTier.family => (l10n.tierFamily, Colors.deepPurple),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: color)),
    );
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
  await DeviceDataWiper.wipe(photoPaths: photos, documentsDir: documentsDir, sharedDocuments: sharedDocuments);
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
    return Material(color: context.appColors.surface, child: page ?? const SizedBox.shrink());
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  /// False when the page already titles the section (desktop pane).
  final bool showTitle;
  const _Section({required this.title, required this.icon, required this.children, this.showTitle = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!Responsive.isDesktopLayout(context)) {
      // Phone / tablet: the design language's grouped list — a quiet label
      // and a hairline card with inset hairlines between rows.
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (showTitle) TouchGroupLabel(title),
        TouchGroup(children: children),
      ]);
    }
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.surfaceContainerLowest;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (showTitle) Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
        child: Row(children: [
          Icon(icon, size: 14, color: theme.colorScheme.outline),
          const SizedBox(width: 6),
          Text(title.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
        ]),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.5), width: 0.5)),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) Divider(height: 0.5, thickness: 0.5, indent: 56, color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
          ],
        ]),
      ),
    ]);
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? titleColor;
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap, this.titleColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!Responsive.isDesktopLayout(context)) {
      return TouchRow(
        icon: icon,
        title: title,
        subtitle: subtitle,
        destructive: titleColor != null,
        onTap: onTap,
      );
    }
    final c = titleColor ?? theme.colorScheme.primary;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(icon, color: c),
      title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: titleColor)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: onTap,
    );
  }
}

/// Leading icon of a settings row: a tinted square on desktop, the plain
/// quiet icon of the touch list on phones and tablets.
class _SettingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _SettingIcon(this.icon, {required this.color});

  @override
  Widget build(BuildContext context) {
    if (!Responsive.isDesktopLayout(context)) {
      return SizedBox(
        width: 24,
        child: Icon(icon, size: 21, color: context.appColors.textSecondary),
      );
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, size: 20, color: color),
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
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(Icons.text_fields_rounded, color: theme.colorScheme.primary),
      title: Text(l10n.textSize, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(_label(l10n), style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    double temp = currentScale;
    Responsive.showAdaptiveSheet(context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SheetHandle(top: 0),
          const SizedBox(height: 20),
          Text(l10n.textSize, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(l10n.settingsTextSizeSubtitle, style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 24),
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
          Text('${(temp * 100).round()}%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
          const SizedBox(height: 16),
        ]),
      )),
    ));
  }
}

// ════════════════════════════════════════════
//  THEME SELECTION TILE + CARD
// ════════════════════════════════════════════

class _ThemeSelectionTile extends ConsumerWidget {
  final AppColorTheme currentTheme;
  final ValueChanged<AppColorTheme> onThemeSelected;
  const _ThemeSelectionTile({required this.currentTheme, required this.onThemeSelected});

  String _name(BuildContext context, AppColorTheme t) {
    final l = AppLocalizations.of(context)!;
    return switch (t) {
      AppColorTheme.spellbook => l.themeSpellbook,
      AppColorTheme.custom => l.themeCustom,
      AppColorTheme.forest => l.themeForest,
      AppColorTheme.ocean => l.themeOcean,
      AppColorTheme.sunset => l.themeSunset,
      AppColorTheme.midnight => l.themeMidnight,
      AppColorTheme.rose => l.themeRose,
      AppColorTheme.frost => l.themeFrost,
      AppColorTheme.ember => l.themeEmber,
      AppColorTheme.spring => l.themeSpring,
      AppColorTheme.alchemist => l.themeAlchemist,
      AppColorTheme.matcha => l.themeMatcha,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(Icons.palette_outlined, color: theme.colorScheme.primary),
      title: Text(l10n.settingsTheme, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text('${currentTheme.emoji} ${_name(context, currentTheme)}', style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () => _showPicker(context, ref),
    );
  }

  void _showPicker(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tier = ref.read(subscriptionProvider).tier;
    final isPremium = tier.index >= SubscriptionTier.premium.index;
    Responsive.showAdaptiveSheet(context, builder: (context) => DraggableScrollableSheet(
      expand: false, initialChildSize: 0.7, maxChildSize: 0.9, minChildSize: 0.4,
      builder: (context, sc) => SafeArea(child: Column(children: [
        const SizedBox(height: 8),
        const SheetHandle(top: 0),
        Padding(padding: const EdgeInsets.all(16), child: Text(l10n.settingsTheme, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Expanded(child: GridView.builder(
          controller: sc, padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.5, crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: AppColorTheme.values.length,
          itemBuilder: (context, i) {
            final t = AppColorTheme.values[i];
            return _ThemeCard(
              theme: t,
              label: _name(context, t),
              isSelected: currentTheme == t,
              isPremiumLocked: t.isCustom && !isPremium,
              onTap: () {
                if (t.isCustom && !isPremium) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppLocalizations.of(context)!.appearanceCustomThemeRequiresPremium)),
                  );
                } else if (t.isCustom) {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomThemeScreen()));
                } else {
                  onThemeSelected(t);
                  Navigator.pop(context);
                }
              },
            );
          },
        )),
        const SizedBox(height: 16),
      ])),
    ));
  }
}


class _ThemeCard extends StatelessWidget {
  final AppColorTheme theme; final String label; final bool isSelected; final bool isPremiumLocked; final VoidCallback onTap;
  const _ThemeCard({required this.theme, required this.label, required this.isSelected, required this.onTap, this.isPremiumLocked = false});

  @override
  Widget build(BuildContext context) {
    final ui = Theme.of(context);
    return GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isSelected ? ui.colorScheme.primary : Colors.transparent, width: isSelected ? 3 : 0),
        boxShadow: isSelected ? [BoxShadow(color: ui.colorScheme.primary.withValues(alpha: 0.3), blurRadius: 8)] : [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4)],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(isSelected ? 11 : 14), child: Stack(fit: StackFit.expand, children: [
        Image.asset(theme.bannerAsset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: theme.seedColor.withValues(alpha: 0.3))),
        // Premium lock badge
        if (isPremiumLocked)
          Positioned(top: 8, left: 8, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_rounded, color: Colors.amber, size: 12),
              const SizedBox(width: 2),
              Text(AppLocalizations.of(context)!.appearancePremiumBadge, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
            ]),
          )),
        Positioned(left: 0, right: 0, bottom: 0, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withValues(alpha: 0.0), Colors.black.withValues(alpha: 0.65)])),
          child: Row(children: [
            Text(theme.emoji, style: const TextStyle(fontSize: 14)), const SizedBox(width: 4),
            Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 4, color: Colors.black)]), overflow: TextOverflow.ellipsis)),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.white, size: 18),
          ]),
        )),
      ])),
    ));
  }
}

// ════════════════════════════════════════════
//  THEME MODE TILE
// ════════════════════════════════════════════

class _ThemeModeTile extends StatelessWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onModeSelected;
  const _ThemeModeTile({required this.currentMode, required this.onModeSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final (subtitle, icon) = switch (currentMode) {
      ThemeMode.system => (l10n.settingsThemeModeSystem, Icons.brightness_auto),
      ThemeMode.light => (l10n.settingsThemeModeLight, Icons.light_mode),
      ThemeMode.dark => (l10n.settingsThemeModeDark, Icons.dark_mode),
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(icon, color: theme.colorScheme.primary),
      title: Text(l10n.settingsThemeMode, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(16), child: Text(l10n.settingsThemeMode, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          for (final m in ThemeMode.values)
            ListTile(
              leading: Icon(switch (m) { ThemeMode.system => Icons.brightness_auto, ThemeMode.light => Icons.light_mode, ThemeMode.dark => Icons.dark_mode }),
              title: Text(switch (m) { ThemeMode.system => l10n.settingsThemeModeSystem, ThemeMode.light => l10n.settingsThemeModeLight, ThemeMode.dark => l10n.settingsThemeModeDark }),
              trailing: currentMode == m ? Icon(Icons.check, color: theme.colorScheme.primary) : null,
              onTap: () { onModeSelected(m); Navigator.pop(context); },
            ),
          const SizedBox(height: 16),
        ])));
      },
    );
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
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(Icons.straighten, color: theme.colorScheme.primary),
      title: Text(l10n.settingsMeasurements, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(currentSystem.displayName, style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(16), child: Text(l10n.settingsMeasurements, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ListTile(leading: const Text('\u{1F1FA}\u{1F1F8}', style: TextStyle(fontSize: 24)), title: Text(l10n.settingsMeasurementsUS), subtitle: Text(l10n.usUnits), trailing: currentSystem == MeasurementSystem.us ? Icon(Icons.check, color: theme.colorScheme.primary) : null, onTap: () { onSystemSelected(MeasurementSystem.us); Navigator.pop(context); }),
          ListTile(leading: const Text('\u{1F30D}', style: TextStyle(fontSize: 24)), title: Text(l10n.settingsMeasurementsMetric), subtitle: Text(l10n.metricUnits), trailing: currentSystem == MeasurementSystem.metric ? Icon(Icons.check, color: theme.colorScheme.primary) : null, onTap: () { onSystemSelected(MeasurementSystem.metric); Navigator.pop(context); }),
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
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(Icons.calendar_today, color: theme.colorScheme.primary),
      title: Text(l10n.settingsWeekStartDay, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(_name(context, currentDay), style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(16), child: Text(l10n.settingsWeekStartDay, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          for (final d in [1,2,3,4,5,6,7])
            ListTile(title: Text(_name(context, d)), trailing: currentDay == d ? Icon(Icons.check, color: theme.colorScheme.primary) : null, onTap: () { onDaySelected(d); Navigator.pop(context); }),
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
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(Icons.people_alt_outlined, color: theme.colorScheme.primary),
      title: Text(l10n.settingsHouseholdServings, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(
        people > 0 ? l10n.plannedServingsPeople(people) : l10n.settingsHouseholdServingsUnset,
        style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
      ),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () => _showPicker(context),
    );
  }

  void _showPicker(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    int? current = people > 0 ? people : null;
    Responsive.showAdaptiveSheet(context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SheetHandle(top: 0),
          const SizedBox(height: 20),
          Text(l10n.settingsHouseholdServings, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            l10n.settingsHouseholdServingsHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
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

  String? get _currentName {
    for (final lang in supportedLanguages) {
      if (lang.code == currentLanguage) return '${lang.flag} ${lang.nativeName}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: _SettingIcon(Icons.language, color: theme.colorScheme.primary),
      title: Text(l10n.settingsLanguage, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      subtitle: Text(_currentName ?? '\u{1F310} ${l10n.settingsSystemLanguage}', style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      onTap: () {
        Responsive.showAdaptiveSheet(context, builder: (context) => DraggableScrollableSheet(
          expand: false, initialChildSize: 0.6, maxChildSize: 0.85, minChildSize: 0.3,
          builder: (context, sc) => SafeArea(child: Column(children: [
            const SizedBox(height: 8),
            const SheetHandle(top: 0),
            Padding(padding: const EdgeInsets.all(16), child: Text(l10n.settingsLanguage, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Expanded(child: ListView(controller: sc, children: [
              ...supportedLanguages.map((lang) => ListTile(
                leading: Text(lang.flag, style: const TextStyle(fontSize: 24)),
                title: Text(lang.nativeName), subtitle: Text(lang.name),
                trailing: currentLanguage == lang.code ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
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
//  ADVANCED SETTINGS SCREEN (route target)
// ════════════════════════════════════════════

void _showSettingsPanel(BuildContext context, Widget screen, {double maxWidth = 800, double maxHeight = 600}) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => Center(
      child: Material(
        color: Theme.of(context).colorScheme.surface,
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
}

class AdvancedSettingsScreen extends StatelessWidget {
  const AdvancedSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsAdvanced)),
      body: ListView(children: [
        _Section(title: l10n.settingsManageSection, icon: Icons.tune, children: [
          _Tile(icon: Icons.local_offer_outlined, title: l10n.settingsManageTags, subtitle: l10n.settingsManageTagsSubtitle, onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _showSettingsPanel(context, const ManageTagsScreen(), maxWidth: 800, maxHeight: 600);
            } else {
              context.push('/settings/tags');
            }
          }),
          _Tile(icon: Icons.restaurant_menu, title: l10n.settingsManageCourses, subtitle: l10n.settingsManageCoursesSubtitle, onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _showSettingsPanel(context, const ManageCoursesScreen(), maxWidth: 700, maxHeight: 550);
            } else {
              context.push('/settings/courses');
            }
          }),
          _Tile(icon: Icons.category_outlined, title: l10n.settingsManageCategories, subtitle: l10n.settingsManageCategoriesSubtitle, onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _showSettingsPanel(context, const ManageCategoriesScreen(), maxWidth: 700, maxHeight: 550);
            } else {
              context.push('/settings/categories');
            }
          }),
          _Tile(icon: Icons.view_list, title: l10n.settingsShoppingCategories, subtitle: l10n.settingsShoppingCategoriesSubtitle, onTap: () {
            if (Responsive.isDesktopLayout(context)) {
              _showSettingsPanel(context, const ManageShoppingCategoriesScreen(), maxWidth: 700, maxHeight: 550);
            } else {
              context.push('/settings/shopping-categories');
            }
          }),
        ]),
        const SizedBox(height: 32),
      ]),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.settingsExport, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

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