import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import 'import_guides_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// QUESTIONS AND HOW-TO GUIDES
// ═══════════════════════════════════════════════════════════════════

/// Opens one how-to guide straight away (for example 'pantry' from the
/// pantry screen's help button).
void openFaqHowTo(BuildContext context, String id) {
  final l10n = AppLocalizations.of(context)!;
  final howTo = _FaqScreenState._buildHowTos(l10n).where((h) => h.id == id).firstOrNull;
  if (howTo == null) return;
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => _FaqDetailScreen(howTo: howTo)));
}

class FaqScreen extends StatefulWidget {
  /// Opens ready to type (from the search field on the Help page).
  final bool searching;
  const FaqScreen({super.key, this.searching = false});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _howToMatchesQuery(_HowTo howTo, String q) {
    if (howTo.title.toLowerCase().contains(q)) return true;
    if (howTo.subtitle.toLowerCase().contains(q)) return true;
    for (final step in howTo.steps) {
      if (step.title.toLowerCase().contains(q)) return true;
      if (step.description.toLowerCase().contains(q)) return true;
      if (step.tip != null && step.tip!.toLowerCase().contains(q)) return true;
    }
    return false;
  }

  bool _questionMatchesQuery(_TextQuestion question, String q) {
    if (question.question.toLowerCase().contains(q)) return true;
    if (question.subtitle.toLowerCase().contains(q)) return true;
    if (question.answer.toLowerCase().contains(q)) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final allHowTos = _buildHowTos(l10n);
    final q = _query.toLowerCase().trim();
    final howTos = [for (final h in allHowTos) if (q.isEmpty || _howToMatchesQuery(h, q)) h];
    final questions = [for (final f in _buildQuestions(l10n)) if (q.isEmpty || _questionMatchesQuery(f, q)) f];
    // The import guides answer questions too; they join in while searching.
    final guides = q.isEmpty ? const <ImportGuideLink>[] : findImportGuides(l10n, q);

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.faqTitle),
      body: Responsive.constrainWidth(
        context,
        maxWidth: Responsive.isDesktopLayout(context) ? Responsive.kReadingMaxWidth : null,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 0),
              child: TouchSearchField(
                controller: _searchController,
                hintText: l10n.helpSearchHint,
                autofocus: widget.searching,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: howTos.isEmpty && questions.isEmpty && guides.isEmpty
                  ? Center(
                      child: Text(l10n.searchNoResults, style: TextStyle(fontSize: 16, color: c.textSecondary)),
                    )
                  : SelectionArea(
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: Space.xxxl),
                        children: [
                          if (questions.isNotEmpty) ...[
                            TouchGroupLabel(l10n.faqCommonQuestions),
                            TouchGroup(children: [
                              for (final f in questions) _QuestionRow(question: f, allHowTos: allHowTos),
                            ]),
                          ],
                          if (howTos.isNotEmpty) ...[
                            TouchGroupLabel(l10n.faqHowToGuides),
                            TouchGroup(children: [
                              for (final h in howTos)
                                TouchRow(
                                  title: h.title,
                                  subtitle: h.subtitle,
                                  onTap: () => Navigator.of(context)
                                      .push(MaterialPageRoute(builder: (_) => _FaqDetailScreen(howTo: h))),
                                ),
                            ]),
                          ],
                          if (guides.isNotEmpty) ...[
                            TouchGroupLabel(l10n.importGuidesTitle),
                            TouchGroup(children: [
                              for (final g in guides)
                                TouchRow(
                                  title: g.title,
                                  subtitle: g.subtitle,
                                  onTap: () => openImportGuide(context, g.id),
                                ),
                            ]),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static List<_HowTo> _buildHowTos(AppLocalizations l10n) {
    return [
      _HowTo(
        id: 'pantry',
        title: l10n.faqPantryTitle,
        subtitle: l10n.faqPantrySubtitle,
        steps: [
          _FaqStep(
            title: l10n.faqPantryStep1Title,
            description: l10n.faqPantryStep1Desc,
            asset: const _FaqAsset(filename: 'pantry_1.jpg', description: 'More tab with Kitchen circled'),
          ),
          _FaqStep(
            title: l10n.faqPantryStep2Title,
            description: l10n.faqPantryStep2Desc,
            asset: const _FaqAsset(filename: 'pantry_2.jpg', description: 'Pantry add field circled'),
          ),
          _FaqStep(
            title: l10n.faqPantryStep3Title,
            description: l10n.faqPantryStep3Desc,
            asset: const _FaqAsset(filename: 'pantry_3.jpg', description: 'Common ingredients lists'),
          ),
          _FaqStep(
            title: l10n.faqPantryStep4Title,
            description: l10n.faqPantryStep4Desc,
            asset: const _FaqAsset(filename: 'pantry_4.jpg', description: 'On hand now list with pin and snowflake circled'),
            tip: l10n.faqPantryStep4Tip,
          ),
          _FaqStep(
            title: l10n.faqPantryStep5Title,
            description: l10n.faqPantryStep5Desc,
            asset: const _FaqAsset(filename: 'pantry_5.jpg', description: 'Clear all with Yes and No'),
          ),
          _FaqStep(
            title: l10n.faqPantryStep6Title,
            description: l10n.faqPantryStep6Desc,
            asset: const _FaqAsset(filename: 'pantry_6.jpg', description: 'Still have these? card'),
          ),
          _FaqStep(
            title: l10n.faqPantryStep7Title,
            description: l10n.faqPantryStep7Desc,
            asset: const _FaqAsset(filename: 'pantry_7.jpg', description: 'What can I make? results'),
          ),
        ],
      ),
      _HowTo(
        id: 'plan-and-shop',
        title: l10n.faqPlanTitle,
        subtitle: l10n.faqPlanSubtitle,
        steps: [
          _FaqStep(
            title: l10n.faqPlanStep1Title,
            description: l10n.faqPlanStep1Desc,
            asset: const _FaqAsset(filename: 'plan_1.jpg', description: 'Planner with Add meal circled'),
          ),
          _FaqStep(
            title: l10n.faqPlanStep2Title,
            description: l10n.faqPlanStep2Desc,
            asset: const _FaqAsset(filename: 'plan_2.jpg', description: 'Meal type and number of people'),
          ),
          _FaqStep(
            title: l10n.faqPlanStep3Title,
            description: l10n.faqPlanStep3Desc,
            asset: const _FaqAsset(filename: 'plan_3.jpg', description: 'Planned dinner with servings'),
          ),
          _FaqStep(
            title: l10n.faqPlanStep4Title,
            description: l10n.faqPlanStep4Desc,
            asset: const _FaqAsset(filename: 'plan_4.jpg', description: 'Groceries with pantry items unticked'),
            tip: l10n.faqPlanStep4Tip,
          ),
          _FaqStep(
            title: l10n.faqPlanStep5Title,
            description: l10n.faqPlanStep5Desc,
            asset: const _FaqAsset(filename: 'plan_5.jpg', description: 'Shopping list by aisle'),
          ),
          _FaqStep(
            title: l10n.faqPlanStep6Title,
            description: l10n.faqPlanStep6Desc,
            asset: const _FaqAsset(filename: 'plan_6.jpg', description: 'Put away above the ticked items'),
          ),
          _FaqStep(
            title: l10n.faqPlanStep7Title,
            description: l10n.faqPlanStep7Desc,
            asset: const _FaqAsset(filename: 'plan_7.jpg', description: 'Put away message with Remove from list'),
          ),
        ],
      ),
      _HowTo(
        id: 'community-cookbooks',
        title: l10n.faqCommTitle,
        subtitle: l10n.faqCommSubtitle,
        steps: [
          _FaqStep(
            title: l10n.faqCommStep1Title,
            description: l10n.faqCommStep1Desc,
            asset: const _FaqAsset(filename: 'comm_1.jpg', description: 'Community with Cookbooks circled'),
          ),
          _FaqStep(
            title: l10n.faqCommStep2Title,
            description: l10n.faqCommStep2Desc,
            asset: const _FaqAsset(filename: 'comm_2.jpg', description: 'Cookbook with Download all circled'),
            tip: l10n.faqCommStep2Tip,
          ),
          _FaqStep(
            title: l10n.faqCommStep3Title,
            description: l10n.faqCommStep3Desc,
            asset: const _FaqAsset(filename: 'comm_3.jpg', description: 'New or existing cookbook'),
          ),
          _FaqStep(
            title: l10n.faqCommStep4Title,
            description: l10n.faqCommStep4Desc,
            asset: const _FaqAsset(filename: 'comm_4.jpg', description: 'Recipe preview'),
          ),
          _FaqStep(
            title: l10n.faqCommStep5Title,
            description: l10n.faqCommStep5Desc,
            asset: const _FaqAsset(filename: 'comm_5.jpg', description: 'Publish circled'),
          ),
        ],
      ),
      _HowTo(
        id: 'add-headers',
        title: l10n.faqAddHeadersTitle,
        subtitle: l10n.faqAddHeadersSubtitle,
        steps: [
          _FaqStep(
            title: l10n.faqAddHeadersStep1Title,
            description: l10n.faqAddHeadersStep1Desc,
            asset: const _FaqAsset(filename: 'add_headers_1.jpg', description: 'Recipe view with edit icon circled'),
          ),
          _FaqStep(
            title: l10n.faqAddHeadersStep2Title,
            description: l10n.faqAddHeadersStep2Desc,
            asset: const _FaqAsset(filename: 'add_headers_2.jpg', description: 'Add header button circled'),
          ),
          _FaqStep(
            title: l10n.faqAddHeadersStep3Title,
            description: l10n.faqAddHeadersStep3Desc,
            asset: const _FaqAsset(filename: 'add_headers_3.jpg', description: 'Three dots menu circled'),
          ),
          _FaqStep(
            title: l10n.faqAddHeadersStep4Title,
            description: l10n.faqAddHeadersStep4Desc,
            asset: const _FaqAsset(filename: 'add_headers_4.jpg', description: 'Sort order with drag handle'),
            tip: l10n.faqAddHeadersStep4Tip,
          ),
          _FaqStep(
            title: l10n.faqAddHeadersStep5Title,
            description: l10n.faqAddHeadersStep5Desc,
            asset: const _FaqAsset(filename: 'add_headers_5.jpg', description: 'Save button circled'),
          ),
          _FaqStep(
            title: l10n.faqAddHeadersStep6Title,
            description: l10n.faqAddHeadersStep6Desc,
            asset: const _FaqAsset(filename: 'add_headers_6.jpg', description: 'Final result with headers'),
          ),
        ],
      ),
      _HowTo(
        id: 'add-sublinked-recipes',
        title: l10n.faqAddSublinkedTitle,
        subtitle: l10n.faqAddSublinkedSubtitle,
        steps: [
          _FaqStep(
            title: l10n.faqAddSublinkedStep1Title,
            description: l10n.faqAddSublinkedStep1Desc,
            asset: const _FaqAsset(filename: 'add_sublinked_recipe_1.jpg', description: 'Edit icon circled'),
          ),
          _FaqStep(
            title: l10n.faqAddSublinkedStep2Title,
            description: l10n.faqAddSublinkedStep2Desc,
            asset: const _FaqAsset(filename: 'add_sublinked_recipe_2.jpg', description: 'Three dots circled'),
          ),
          _FaqStep(
            title: l10n.faqAddSublinkedStep3Title,
            description: l10n.faqAddSublinkedStep3Desc,
            asset: const _FaqAsset(filename: 'add_sublinked_recipe_3.jpg', description: 'Link recipe option circled'),
          ),
          _FaqStep(
            title: l10n.faqAddSublinkedStep4Title,
            description: l10n.faqAddSublinkedStep4Desc,
            asset: const _FaqAsset(filename: 'add_sublinked_recipe_4.jpg', description: 'Link icon next to recipe'),
          ),
          _FaqStep(
            title: l10n.faqAddSublinkedStep5Title,
            description: l10n.faqAddSublinkedStep5Desc,
            asset: const _FaqAsset(filename: 'add_sublinked_recipe_5.jpg', description: 'Save icon circled'),
          ),
          _FaqStep(
            title: l10n.faqAddSublinkedStep6Title,
            description: l10n.faqAddSublinkedStep6Desc,
            asset: const _FaqAsset(filename: 'add_sublinked_recipe_6.jpg', description: 'Final result with linked recipe'),
          ),
        ],
      ),
      _HowTo(
        id: 'macro-calculator',
        title: l10n.faqMacroCalcTitle,
        subtitle: l10n.faqMacroCalcSubtitle,
        steps: [
          _FaqStep(
            title: l10n.faqMacroCalcStep1Title,
            description: l10n.faqMacroCalcStep1Desc,
            asset: const _FaqAsset(filename: 'macro_calc_1.jpg', description: 'Recipe view screen'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep2Title,
            description: l10n.faqMacroCalcStep2Desc,
            asset: const _FaqAsset(filename: 'macro_calc_2.jpg', description: 'Empty nutrition section at bottom of recipe'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep3Title,
            description: l10n.faqMacroCalcStep3Desc,
            asset: const _FaqAsset(filename: 'macro_calc_3.jpg', description: 'Calculator showing match rate, calories, and macros'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep4Title,
            description: l10n.faqMacroCalcStep4Desc,
            asset: const _FaqAsset(filename: 'macro_calc_4.jpg', description: 'Enter Manually screen for editing values'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep5Title,
            description: l10n.faqMacroCalcStep5Desc,
            asset: const _FaqAsset(filename: 'macro_calc_5.jpg', description: 'Ingredient matches showing USDA foods and sublinked recipes'),
            tip: l10n.faqMacroCalcStep5Tip,
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep6Title,
            description: l10n.faqMacroCalcStep6Desc,
            asset: const _FaqAsset(filename: 'macro_calc_6.jpg', description: 'USDA food database search screen'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep7Title,
            description: l10n.faqMacroCalcStep7Desc,
            asset: const _FaqAsset(filename: 'macro_calc_7.jpg', description: 'Linked recipe nutrition detail screen'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep8Title,
            description: l10n.faqMacroCalcStep8Desc,
            asset: const _FaqAsset(filename: 'macro_calc_8.jpg', description: 'Nutrition widget showing saved data on recipe'),
          ),
          _FaqStep(
            title: l10n.faqMacroCalcStep9Title,
            description: l10n.faqMacroCalcStep9Desc,
            asset: const _FaqAsset(filename: 'macro_calc_9.jpg', description: 'Nutrition display settings screen'),
          ),
        ],
      ),
    ];
  }

  List<_TextQuestion> _buildQuestions(AppLocalizations l10n) {
    return [
      _TextQuestion(
        question: l10n.faqPantryQTitle,
        subtitle: l10n.faqPantryQSubtitle,
        answer: l10n.faqPantryQAnswer,
        linkedHowToId: 'pantry',
      ),
      _TextQuestion(
        question: l10n.faqWhatAreHeadersTitle,
        subtitle: l10n.faqWhatAreHeadersSubtitle,
        answer: l10n.faqWhatAreHeadersAnswer,
        linkedHowToId: 'add-headers',
      ),
      _TextQuestion(
        question: l10n.faqWhatAreSublinkedTitle,
        subtitle: l10n.faqWhatAreSublinkedSubtitle,
        answer: l10n.faqWhatAreSublinkedAnswer,
        linkedHowToId: 'add-sublinked-recipes',
      ),
      _TextQuestion(
        question: l10n.faqWhatIsMacroCalcTitle,
        subtitle: l10n.faqWhatIsMacroCalcSubtitle,
        answer: l10n.faqWhatIsMacroCalcAnswer,
        linkedHowToId: 'macro-calculator',
      ),
      _TextQuestion(
        question: l10n.faqImportFailedTitle,
        subtitle: l10n.faqImportFailedSubtitle,
        answer: l10n.faqImportFailedAnswer,
      ),
      _TextQuestion(
        question: l10n.faqDeviceTransferTitle,
        subtitle: l10n.faqDeviceTransferSubtitle,
        answer: l10n.faqDeviceTransferAnswer,
      ),
    ];
  }
}

// ═══════════════════════════════════════════════════════════════════
// DATA MODELS
// ═══════════════════════════════════════════════════════════════════

class _HowTo {
  final String id;
  final String title;
  final String subtitle;
  final List<_FaqStep> steps;
  const _HowTo({required this.id, required this.title, required this.subtitle, required this.steps});
}

class _FaqStep {
  final String title;
  final String description;
  final _FaqAsset? asset;
  final String? tip;
  const _FaqStep({required this.title, required this.description, this.asset, this.tip});
}

class _FaqAsset {
  final String filename;
  final String description;
  const _FaqAsset({required this.filename, required this.description});
}

class _TextQuestion {
  final String question;
  final String subtitle;
  final String answer;
  final String? linkedHowToId;
  const _TextQuestion({required this.question, required this.subtitle, required this.answer, this.linkedHowToId});
}

// ═══════════════════════════════════════════════════════════════════
// QUESTION: opens in place
// ═══════════════════════════════════════════════════════════════════

class _QuestionRow extends StatelessWidget {
  final _TextQuestion question;
  final List<_HowTo> allHowTos;
  const _QuestionRow({required this.question, required this.allHowTos});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final linked = allHowTos.where((h) => h.id == question.linkedHowToId).firstOrNull;
    return ExpansionTile(
      key: PageStorageKey(question.question),
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: c.textSecondary,
      collapsedIconColor: c.textTertiary,
      tilePadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 2),
      childrenPadding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: Text(
        question.question,
        style: TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w500, color: c.textPrimary),
      ),
      children: [
        Text(question.answer, style: TextStyle(fontSize: 15.5, height: 1.5, color: c.textSecondary)),
        if (linked != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => _FaqDetailScreen(howTo: linked))),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(l10n.faqSeeHowTo),
            ),
          )
        else
          const SizedBox(height: Space.xs),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// ONE HOW-TO, STEP BY STEP
// ═══════════════════════════════════════════════════════════════════

class _FaqDetailScreen extends StatelessWidget {
  final _HowTo howTo;
  const _FaqDetailScreen({required this.howTo});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: touchAppBar(context, howTo.title),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.huge),
          children: [
            Responsive.constrainWidth(
              context,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GuideIntro(text: howTo.subtitle, steps: l10n.faqStepsCount(howTo.steps.length)),
                  for (final (i, step) in howTo.steps.indexed)
                    GuideStep(
                      number: i + 1,
                      title: step.title,
                      description: step.description,
                      tip: step.tip,
                      picture: step.asset == null ? null : 'assets/images/faqs/${step.asset!.filename}',
                      pictureLabel: step.asset?.description,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a guide is for and how long it is, above its steps.
class GuideIntro extends StatelessWidget {
  final String text;
  final String steps;
  const GuideIntro({super.key, required this.text, required this.steps});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: TextStyle(fontSize: 16, height: 1.4, color: c.textPrimary)),
          const SizedBox(height: Space.xs),
          Text(steps, style: TextStyle(fontSize: 14.5, color: c.textTertiary)),
        ],
      ),
    );
  }
}

/// One numbered step of a guide, with its picture and a tip if it has them.
class GuideStep extends StatelessWidget {
  final int number;
  final String title;
  final String description;
  final String? tip;
  final String? picture;
  final String? pictureLabel;

  const GuideStep({
    super.key,
    required this.number,
    required this.title,
    required this.description,
    this.tip,
    this.picture,
    this.pictureLabel,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final picture = this.picture;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xxl + Space.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
            width: 32,
            child: Text(
              '$number',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
            ),
          ),
          const SizedBox(width: Space.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                Text(
                  title,
                  style: TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w600, color: c.textPrimary),
                ),
                const SizedBox(height: Space.xs),
                Text(description, style: TextStyle(fontSize: 15.5, height: 1.5, color: c.textSecondary)),
                if (picture != null) ...[
                  const SizedBox(height: Space.md),
                  // Tap for the full-size picture.
                  Semantics(
                    image: true,
                    child: Clickable(
                      onTap: () => showGuideScreenshot(context, picture),
                      semanticLabel: pictureLabel,
                      focusRadius: Radii.photoAll,
                      builder: (context, _) => ClipRRect(
                        borderRadius: Radii.photoAll,
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxHeight: 460),
                          color: c.fill,
                          child: Image.asset(
                            picture,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (tip != null) ...[
                  const SizedBox(height: Space.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Space.md + 2),
                    decoration: BoxDecoration(color: c.card, borderRadius: Radii.lgAll),
                    child: Text(tip!, style: TextStyle(fontSize: 15, height: 1.45, color: c.textPrimary)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A guide picture at full size, zoomable; tap anywhere to close.
void showGuideScreenshot(BuildContext context, String assetPath) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (ctx) => GestureDetector(
      onTap: () => Navigator.of(ctx).pop(),
      excludeFromSemantics: true,
      child: Dialog.fullscreen(
        backgroundColor: Colors.transparent,
        child: SafeArea(
          child: Stack(
            children: [
              InteractiveViewer(
                maxScale: 4,
                child: Center(child: Image.asset(assetPath, fit: BoxFit.contain)),
              ),
              PositionedDirectional(
                top: Space.sm,
                end: Space.sm,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: MaterialLocalizations.of(ctx).closeButtonTooltip,
                  style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
