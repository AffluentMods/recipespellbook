import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/settings_provider.dart';
import '../../../services/feedback_service.dart';
import '../../../utils/platform_utils.dart';
import '../../../utils/responsive_utils.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  /// Where "Rate the App" writes a review: the store this build comes from.
  /// Null where there is no store listing to rate (macOS, Linux, web).
  static String? get _reviewUrl {
    if (isAndroid) return 'https://play.google.com/store/apps/details?id=com.affluentlabs.recipespellbook';
    if (isIOS) return 'https://apps.apple.com/app/id6759309654?action=write-review';
    if (isWindows) return 'ms-windows-store://review/?ProductId=9N8882PR02J3';
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final version = ref.watch(appVersionAndBuildProvider).valueOrNull ?? '...';
    final reviewUrl = _reviewUrl;

    Widget icon(double size, double radius) => ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.asset(
            'assets/images/icon.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
          ),
        );

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.settingsAbout),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.settingsListMaxWidth,
        child: ListView(
          padding: const EdgeInsets.only(top: Space.sm, bottom: Space.huge),
          children: [
            // The version comes first: it is what support asks for.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Row(
                children: [
                  icon(76, 18),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontSize: 23,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 3),
                        SelectableText(
                          l10n.settingsVersion(version),
                          style: TextStyle(fontSize: 15, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.xxl),
            TouchGroup(children: [
              TouchRow(
                title: l10n.aboutWhatsNew,
                onTap: () => _launchUrl('https://recipespellbook.app/changelog', context),
              ),
              if (reviewUrl != null)
                TouchRow(title: l10n.aboutRateApp, onTap: () => _launchUrl(reviewUrl, context)),
              TouchRow(
                title: l10n.aboutWebsite,
                subtitle: 'recipespellbook.app',
                onTap: () => _launchUrl('https://recipespellbook.app', context),
              ),
            ]),
            const SizedBox(height: Space.lg),
            TouchGroup(children: [
              TouchRow(
                title: l10n.aboutReportBug,
                // An email with the app version and device model filled in.
                onTap: () async {
                  final uri = await FeedbackService.bugReportEmail();
                  if (context.mounted) await _launchUrl(uri.toString(), context);
                },
              ),
              TouchRow(
                title: l10n.aboutCommunitySub,
                onTap: () => _launchUrl('https://discord.gg/NnkUwxSdFX', context),
              ),
            ]),
            const SizedBox(height: Space.lg),
            TouchGroup(children: [
              TouchRow(
                title: l10n.aboutPrivacyPolicy,
                onTap: () => _launchUrl('https://recipespellbook.app/privacy', context),
              ),
              TouchRow(
                title: l10n.aboutTermsOfService,
                onTap: () => _launchUrl('https://recipespellbook.app/terms', context),
              ),
              TouchRow(
                title: l10n.aboutLicenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appTitle,
                  applicationVersion: version,
                  applicationIcon: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.lg),
                    child: icon(64, 16),
                  ),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, 0),
              child: Text(
                '© 2026 Affluent Labs LLC. All rights reserved.',
                style: TextStyle(fontSize: 13, color: c.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotOpenUrl(url)), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotOpenUrl(url)), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}
