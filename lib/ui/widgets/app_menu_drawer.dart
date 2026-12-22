import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';
import '../../services/feedback_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../ui/screens/import/faq_screen.dart';
import '../../ui/screens/import/import_guides_screen.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/friendly_error.dart';
import 'app_controls.dart';
import 'app_snackbar.dart';

// ═══════════════════════════════════════════════════════════════════
// URL LAUNCH HELPER: robust, no canLaunchUrl checks needed
// ═══════════════════════════════════════════════════════════════════

Future<void> _launchExternalUrl(BuildContext context, String url) async {
  try {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      AppSnackbar.error(context, AppLocalizations.of(context)!.menuDrawerCouldNotOpenUrl(url));
    }
  } catch (e) {
    logError('Link', e);
    if (context.mounted) {
      AppSnackbar.error(context, AppLocalizations.of(context)!.menuDrawerCouldNotOpenUrl(url));
    }
  }
}

Future<void> _launchMailto(BuildContext context, Uri uri) async {
  try {
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      AppSnackbar.error(context, AppLocalizations.of(context)!.menuDrawerCouldNotOpenEmail);
    }
  } catch (e) {
    logError('Link', e);
    if (context.mounted) {
      AppSnackbar.error(context, AppLocalizations.of(context)!.menuDrawerCouldNotOpenEmail);
    }
  }
}

// ═══════════════════════════════════════════════════════════════════
// HELP
// ═══════════════════════════════════════════════════════════════════

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _discordUrl = 'https://discord.gg/NnkUwxSdFX';
  static const _supportEmail = FeedbackService.supportEmail;
  static const _website = 'recipespellbook.app';

  /// Answers first, then a person: search, the questions most people have,
  /// and the ways to reach us.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    // Desktop reaches Help from the sidebar: left-aligned under the title.
    final desktop = Responsive.isDesktopLayout(context);
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

    final children = [
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 0),
        child: Semantics(
          button: true,
          label: l10n.helpSearchHint,
          excludeSemantics: true,
          child: Material(
            color: c.card,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(Radius.circular(14)),
              side: BorderSide(color: c.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => open(const FaqScreen(searching: true)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.md),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, size: 21, color: c.textTertiary),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(l10n.helpSearchHint, style: TextStyle(fontSize: 15, color: c.textTertiary)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      TouchGroupLabel(l10n.faqCommonQuestions),
      TouchGroup(children: [
        TouchRow(title: l10n.helpImportSocial, onTap: () => openImportGuide(context, 'instagram')),
        TouchRow(title: l10n.helpMoveDevice, onTap: () => openImportGuide(context, 'device-transfer')),
        TouchRow(title: l10n.faqPlanTitle, onTap: () => openFaqHowTo(context, 'plan-and-shop')),
        TouchRow(title: l10n.faqPantryTitle, onTap: () => openFaqHowTo(context, 'pantry')),
        TouchRow(title: l10n.helpSeeAll, onTap: () => open(const FaqScreen())),
        TouchRow(title: l10n.importGuides, onTap: () => open(const ImportGuidesScreen())),
      ]),
      TouchGroupLabel(l10n.helpGetInTouch),
      TouchGroup(children: [
        TouchRow(
          icon: Icons.mail_outline_rounded,
          title: l10n.helpEmailUs,
          subtitle: _supportEmail,
          onTap: () => _launchMailto(context, FeedbackService.email('Recipe Spellbook support request')),
        ),
        TouchRow(
          icon: Icons.bug_report_outlined,
          title: l10n.helpReportProblem,
          onTap: () => _reportBug(context),
        ),
        TouchRow(
          icon: Icons.lightbulb_outline_rounded,
          title: l10n.helpSuggest,
          onTap: () => _sendSuggestion(context),
        ),
        TouchRow(
          icon: Icons.forum_outlined,
          title: l10n.joinDiscord,
          onTap: () => _launchExternalUrl(context, _discordUrl),
        ),
        TouchRow(
          icon: Icons.language_rounded,
          title: l10n.menuVisitWebsite,
          subtitle: _website,
          onTap: () => _launchExternalUrl(context, 'https://$_website'),
        ),
      ]),
    ];

    if (desktop) {
      return Scaffold(
        backgroundColor: c.surface,
        appBar: PageHeader(title: l10n.menuHelpSupport),
        // The list stays full-width so the wheel scrolls anywhere in the pane.
        body: LayoutBuilder(
          builder: (context, box) => ListView(
            padding: EdgeInsets.fromLTRB(12, 0, (box.maxWidth - 12 - 720).clamp(12.0, double.infinity), 32),
            children: children,
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.menuHelpSupport),
      body: Responsive.constrainScrollable(
        maxWidth: Responsive.settingsListMaxWidth,
        minHorizontal: 0,
        builder: (context, padding) => ListView(
          padding: padding.copyWith(bottom: Space.xxxl),
          children: children,
        ),
      ),
    );
  }

  /// Feedback goes by email; the bug report comes with the app version and
  /// device model filled in.
  void _sendSuggestion(BuildContext context) =>
      _launchMailto(context, FeedbackService.email('Recipe Spellbook suggestion'));

  Future<void> _reportBug(BuildContext context) async {
    final uri = await FeedbackService.bugReportEmail();
    if (context.mounted) await _launchMailto(context, uri);
  }
}
