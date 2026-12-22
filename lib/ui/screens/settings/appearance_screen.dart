import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import '../../../data/app_enums.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/revenuecat_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import 'custom_theme_screen.dart';
import '../../../utils/text_scale.dart';
/// The theme's name in the app's language.
String appThemeName(AppLocalizations l10n, AppColorTheme theme) => switch (theme) {
      AppColorTheme.spellbook => l10n.themeSpellbook,
      AppColorTheme.custom => l10n.themeCustom,
      AppColorTheme.forest => l10n.themeForest,
      AppColorTheme.ocean => l10n.themeOcean,
      AppColorTheme.sunset => l10n.themeSunset,
      AppColorTheme.midnight => l10n.themeMidnight,
      AppColorTheme.rose => l10n.themeRose,
      AppColorTheme.frost => l10n.themeFrost,
      AppColorTheme.ember => l10n.themeEmber,
      AppColorTheme.spring => l10n.themeSpring,
      AppColorTheme.alchemist => l10n.themeAlchemist,
      AppColorTheme.matcha => l10n.themeMatcha,
    };

/// Settings > Look and text > Appearance: the theme in use shown large,
/// light or dark, then the other themes with their art.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isPremium = ref.watch(subscriptionProvider).tier.index >= SubscriptionTier.premium.index;
    final current = settings.appTheme;
    final others = [
      for (final t in AppColorTheme.values)
        if (t != current && !t.isCustom) t,
    ];

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.settingsAppearance),
      body: Responsive.constrainScrollable(
        maxWidth: Responsive.settingsGridMaxWidth,
        minHorizontal: 0,
        builder: (context, pad) => ListView(
          padding: pad + const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.huge),
          children: [
            ClipRRect(
              borderRadius: Radii.cardAll,
              child: SizedBox(height: 165, width: double.infinity, child: _ThemeArt(current)),
            ),
            const SizedBox(height: Space.md),
            Text(
              appThemeName(l10n, current),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
            ),
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final (mode, label) in [
                  (ThemeMode.system, l10n.themeMatchDevice),
                  (ThemeMode.light, l10n.settingsThemeModeLight),
                  (ThemeMode.dark, l10n.settingsThemeModeDark),
                ])
                  TouchChip(
                    label: label,
                    selected: settings.themeMode == mode,
                    onTap: () => notifier.setThemeMode(mode),
                  ),
              ],
            ),
            GroupLabel(
              l10n.themeOthers,
              large: true,
              padding: const EdgeInsets.only(top: Space.xxl, bottom: Space.md),
            ),
            LayoutBuilder(builder: (context, box) {
              const gap = Space.md;
              final columns = (box.maxWidth / 170).ceil().clamp(3, 6);
              // Rounded down, or a hair of rounding wraps the last column.
              final width = ((box.maxWidth - gap * (columns - 1)) / columns).floorToDouble();
              return Wrap(
                spacing: gap,
                runSpacing: Space.lg,
                children: [
                  for (final t in others)
                    SizedBox(
                      width: width,
                      child: _ThemeChoice(
                        theme: t,
                        name: appThemeName(l10n, t),
                        onTap: () => notifier.setAppTheme(t),
                      ),
                    ),
                ],
              );
            }),
            const SizedBox(height: Space.xxl),
            TouchGroup(
              margin: EdgeInsets.zero,
              children: [
                TouchRow(
                  icon: Icons.brush_outlined,
                  title: l10n.themeMakeOwn,
                  subtitle: isPremium ? null : l10n.appearancePremiumBadge,
                  onTap: () {
                    if (isPremium) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomThemeScreen()));
                    } else {
                      context.push('/upgrade');
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Every theme side by side with a ring on the one in use, and light or dark
/// below them: the head of the desktop's "Look and text" page.
class ThemePicker extends ConsumerWidget {
  const ThemePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(builder: (context, box) {
          const gap = Space.md;
          final columns = (box.maxWidth / 150).floor().clamp(3, 6);
          final width = ((box.maxWidth - gap * (columns - 1)) / columns).floorToDouble();
          return Wrap(
            spacing: gap,
            runSpacing: Space.md,
            children: [
              for (final t in AppColorTheme.values)
                // An own theme is made on its page, and listed once in use.
                if (!t.isCustom || t == settings.appTheme)
                  SizedBox(
                    width: width,
                    child: _ThemeChoice(
                      theme: t,
                      name: appThemeName(l10n, t),
                      selected: t == settings.appTheme,
                      onTap: () => notifier.setAppTheme(t),
                    ),
                  ),
            ],
          );
        }),
        const SizedBox(height: Space.lg),
        TouchGroup(
          margin: EdgeInsets.zero,
          children: [
            Builder(builder: (context) {
              final modes = TouchSegmented<ThemeMode>(
                segments: [
                  TouchSegment(value: ThemeMode.system, label: l10n.themeMatchDevice),
                  TouchSegment(value: ThemeMode.light, label: l10n.settingsThemeModeLight),
                  TouchSegment(value: ThemeMode.dark, label: l10n.settingsThemeModeDark),
                ],
                selected: settings.themeMode,
                onChanged: notifier.setThemeMode,
              );
              // Large text: the choices go under the name.
              final below = textGrowth(context) > 1.3;
              final row = TouchRow(
                icon: Icons.contrast_rounded,
                title: l10n.settingsLightOrDark,
                chevron: false,
                trailing: below ? null : modes,
              );
              if (!below) return row;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  Padding(padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md), child: modes),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }
}

/// One of the other themes: its art, and the name below it where it is
/// readable.
class _ThemeChoice extends StatelessWidget {
  final AppColorTheme theme;
  final String name;
  final VoidCallback onTap;
  final bool selected;
  const _ThemeChoice({required this.theme, required this.name, required this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.lgAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: Radii.lgAll,
                border: selected ? Border.all(color: c.accent, width: 3) : null,
              ),
              child: ClipRRect(
                borderRadius: Radii.lgAll,
                child: AspectRatio(aspectRatio: 1.4, child: _ThemeArt(theme)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 6, 2, 2),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14.5, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The painted banner of a theme; the custom one has no art, so it shows
/// its own colors.
class _ThemeArt extends ConsumerWidget {
  final AppColorTheme theme;
  const _ThemeArt(this.theme);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget blend(List<Color> colors) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
          ),
          child: const SizedBox.expand(),
        );
    if (theme.isCustom) {
      final s = ref.watch(settingsProvider);
      return blend([
        s.customPrimaryColor ?? const Color(0xFF6750A4),
        s.customAccentColor ?? const Color(0xFF7D5260),
        s.customBgColor ?? const Color(0xFFF5F5F5),
      ]);
    }
    return Image.asset(
      theme.bannerAsset,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, _, _) {
        final p = Theme.of(context).brightness == Brightness.dark ? theme.dark : theme.light;
        return blend([p.primary, p.secondary]);
      },
    );
  }
}
