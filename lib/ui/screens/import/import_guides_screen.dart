import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/platform_utils.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import 'faq_screen.dart' show GuideIntro, GuideStep;

// ═══════════════════════════════════════════════════════════════════
// CONSTANTS
// ═══════════════════════════════════════════════════════════════════

const _kWebGuideBaseUrl = 'https://recipespellbook.app/guides';

/// Store page of the browser extension in web_clipper/ (Chrome Web Store or
/// Edge Add-ons). Fill in once it is published. While it is empty the Web
/// clipper guide is left out of the guides.
const webClipperStoreUrl = '';

// ═══════════════════════════════════════════════════════════════════
// IMPORT GUIDES LANDING PAGE
// ═══════════════════════════════════════════════════════════════════

class ImportGuidesScreen extends StatefulWidget {
  const ImportGuidesScreen({super.key});

  @override
  State<ImportGuidesScreen> createState() => _ImportGuidesScreenState();
}

class _ImportGuidesScreenState extends State<ImportGuidesScreen> {
  bool _searching = false;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
        _searching = !_searching;
        _searchController.clear();
        _query = '';
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final categories = _buildCategories(l10n);
    final q = _query.toLowerCase().trim();
    final all = [for (final cat in categories) ...cat.guides];

    /// Plain rows on the page; two columns where there is room.
    Widget rows(List<_ImportGuide> guides) => LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth >= 640 ? 2 : 1;
            final width = (box.maxWidth - (columns - 1) * Space.xl) / columns;
            return Wrap(
              spacing: Space.xl,
              children: [
                for (final g in guides)
                  SizedBox(
                    width: width,
                    child: TouchRow(
                      icon: g.icon,
                      iconColor: c.accentText,
                      title: g.title,
                      onTap: () => _open(context, g),
                    ),
                  ),
              ],
            );
          },
        );

    final Widget body;
    if (q.isNotEmpty) {
      final matches = [for (final g in all) if (_guideMatches(g, q)) g];
      body = matches.isEmpty
          ? Center(child: Text(l10n.searchNoResults, style: TextStyle(fontSize: 16, color: c.textSecondary)))
          : ListView(padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, Space.xxxl), children: [rows(matches)]);
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(Space.xs, Space.xs, Space.xs, Space.xxxl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Material(
              color: c.card,
              borderRadius: Radii.cardAll,
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.guidesFastest,
                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      isMobile ? l10n.guidesFastestBody : l10n.guidesFastestBodyDesktop,
                      style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Social apps first, the recipe managers last, the rest between.
          for (final (title, ids) in [
            (l10n.guidesSocial, {'instagram', 'tiktok', 'youtube', 'pinterest'}),
            (l10n.guidesElse, {'website', 'web-clipper', 'photo', 'pdf', 'text', 'ai', 'device-transfer'}),
          ]) ...[
            _label(title),
            rows([
              for (final id in ids)
                for (final g in all)
                  if (g.id == id) g,
            ]),
          ],
          _label(l10n.importGuideCategoryOtherApps),
          rows([
            for (final g in categories.last.guides)
              if (g.id != 'device-transfer') g,
          ]),
        ],
      );
    }

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(
        context,
        l10n.importGuidesTitle,
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
            tooltip: _searching ? l10n.actionClose : MaterialLocalizations.of(context).searchFieldLabel,
            onPressed: _toggleSearch,
          ),
          IconButton(
            icon: const Icon(Icons.open_in_browser_rounded),
            tooltip: l10n.importGuidesOpenInBrowser,
            onPressed: () => _launchUrl(_kWebGuideBaseUrl),
          ),
        ],
      ),
      body: Responsive.constrainWidth(
        context,
        child: Column(
          children: [
            if (_searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.sm),
                child: TouchSearchField(
                  controller: _searchController,
                  hintText: MaterialLocalizations.of(context).searchFieldLabel,
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => GroupLabel(
        text,
        large: true,
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.xxl, Space.lg, Space.xs),
      );
}

void _open(BuildContext context, _ImportGuide guide) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _GuideDetailScreen(guide: guide)));

bool _guideMatches(_ImportGuide guide, String q) {
  if (guide.title.toLowerCase().contains(q)) return true;
  if (guide.subtitle.toLowerCase().contains(q)) return true;
  for (final step in guide.steps) {
    if (step.title.toLowerCase().contains(q)) return true;
    if (step.description.toLowerCase().contains(q)) return true;
    if (step.tip != null && step.tip!.toLowerCase().contains(q)) return true;
  }
  return false;
}

/// Opens one import guide straight away, for example 'instagram'.
void openImportGuide(BuildContext context, String id) {
  final l10n = AppLocalizations.of(context)!;
  for (final cat in _buildCategories(l10n)) {
    for (final guide in cat.guides) {
      if (guide.id == id) return _open(context, guide);
    }
  }
}

/// The recipe apps recipes can be brought from, "another recipe app" last.
List<({String id, String title, IconData icon})> recipeAppGuides(AppLocalizations l10n) {
  final guides = _buildCategories(l10n).last.guides.where((g) => g.id != 'device-transfer').toList();
  return [
    for (final g in [...guides.where((g) => g.id != 'other-apps'), ...guides.where((g) => g.id == 'other-apps')])
      (id: g.id, title: g.title, icon: g.icon),
  ];
}

/// Opens the steps for one app with a button that goes on to the file picker.
/// True when the user tapped it.
Future<bool> openImportGuideForFile(BuildContext context, String id) async {
  final guide = _buildCategories(AppLocalizations.of(context)!).last.guides.firstWhere((g) => g.id == id);
  return await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => _GuideDetailScreen(guide: guide, offersFile: true)),
      ) ??
      false;
}

/// An import guide as a search result elsewhere; see [openImportGuide].
typedef ImportGuideLink = ({String id, String title, String subtitle});

/// The import guides that mention [query] (lower case).
List<ImportGuideLink> findImportGuides(AppLocalizations l10n, String query) => [
      for (final cat in _buildCategories(l10n))
        for (final g in cat.guides)
          if (_guideMatches(g, query)) (id: g.id, title: g.title, subtitle: g.subtitle),
    ];

/// The steps for a link on a computer, where nothing can be shared to the app.
List<_StepText> _linkSteps(AppLocalizations l10n, {String? tip}) => [
      _StepText(title: l10n.guideCopyLinkTitle, description: l10n.guideCopyLinkDesc),
      _StepText(title: l10n.guidePasteLinkTitle, description: l10n.guidePasteLinkDesc),
      _StepText(title: l10n.importGuideWebsiteStep5Title, description: l10n.importGuideWebsiteStep5Desc, tip: tip),
    ];

List<_GuideCategory> _buildCategories(AppLocalizations l10n) {
  return [
    // ── AI IMPORT ──
    _GuideCategory(
      guides: [
        _ImportGuide(
          id: 'ai',
          icon: Icons.auto_awesome,
          title: l10n.importGuideAiTitle,
          subtitle: l10n.importGuideAiSubtitle,
          webSlug: 'ai',
          steps: [
            _StepText(
              title: l10n.importGuideAiStep1Title,
              description: l10n.importGuideAiStep1Desc,
              asset: const _StepAsset(
                description: 'Home > Add Recipe > Import > AI button highlighted',
                filename: 'ai_import.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideAiStep2Title,
              description: l10n.importGuideAiStep2Desc,
              asset: const _StepAsset(
                description: 'Copy prompt button highlighted',
                filename: 'ai_copy_prompt.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideAiStep3Title,
              description: l10n.importGuideAiStep3Desc,
              asset: const _StepAsset(
                description: 'AI response with JSON recipe, copy button visible',
                filename: 'ai_copy_output.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideAiStep4Title,
              description: l10n.importGuideAiStep4Desc,
              asset: const _StepAsset(
                description: 'Paste button and preview button in Recipe Spellbook',
                filename: 'ai_paste_output.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideAiStep5Title,
              description: l10n.importGuideAiStep5Desc,
              asset: const _StepAsset(
                description: 'Import preview showing parsed AI recipe ready to save',
                filename: 'ai_import_preview.jpg',
              ),
            ),
          ],
        ),
      ],
    ),

    // ── SOCIAL MEDIA ──
    _GuideCategory(
      guides: [
        _ImportGuide(
          id: 'instagram',
          icon: Icons.camera_alt_rounded,
          title: l10n.importGuideInstagramTitle,
          subtitle: l10n.importGuideInstagramSubtitle,
          webSlug: 'instagram',
          steps: !isMobile ? _linkSteps(l10n) : [
            _StepText(
              title: l10n.importGuideInstagramStep1Title,
              description: l10n.importGuideInstagramStep1Desc,
              asset: const _StepAsset(
                description: 'Instagram Reel showing a recipe video',
                filename: 'ig_recipe_reel.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideInstagramStep2Title,
              description: l10n.importGuideInstagramStep2Desc,
              asset: const _StepAsset(
                description: 'Instagram share button circled',
                filename: 'ig_share_buton.jpg', // actual filename has typo
              ),
            ),
            _StepText(
              title: l10n.importGuideInstagramStep3Title,
              description: l10n.importGuideInstagramStep3Desc,
              asset: const _StepAsset(
                description: 'Share sheet with app options',
                filename: 'ig_share_sheet.jpg',
              ),
              tip: l10n.importGuideInstagramStep3Tip,
            ),
            _StepText(
              title: l10n.importGuideInstagramStep4Title,
              description: l10n.importGuideInstagramStep4Desc,
              asset: const _StepAsset(
                description: 'Full app list with Recipe Spellbook circled',
                filename: 'final_share.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideInstagramStep5Title,
              description: l10n.importGuideInstagramStep5Desc,
              asset: const _StepAsset(
                description: 'Import preview showing recipe ready to import',
                filename: 'import_preview.jpg',
              ),
            ),
          ],
        ),
        _ImportGuide(
          id: 'tiktok',
          icon: Icons.music_note_rounded,
          title: l10n.importGuideTiktokTitle,
          subtitle: l10n.importGuideTiktokSubtitle,
          webSlug: 'tiktok',
          steps: !isMobile ? _linkSteps(l10n) : [
            _StepText(
              title: l10n.importGuideTiktokStep1Title,
              description: l10n.importGuideTiktokStep1Desc,
              asset: const _StepAsset(
                description: 'TikTok recipe video with share arrow visible',
                filename: 'tt_recipe_video.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideTiktokStep2Title,
              description: l10n.importGuideTiktokStep2Desc,
              asset: const _StepAsset(
                description: 'TikTok share arrow highlighted',
                filename: 'tt_share_arrow.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideTiktokStep3Title,
              description: l10n.importGuideTiktokStep3Desc,
              asset: const _StepAsset(
                description: 'TikTok share menu with Copy Link',
                filename: 'tt_copy_link.jpg',
              ),
              tip: l10n.importGuideTiktokStep3Tip,
            ),
            _StepText(
              title: l10n.importGuideTiktokStep4Title,
              description: l10n.importGuideTiktokStep4Desc,
              asset: const _StepAsset(
                description: 'Full app list with Recipe Spellbook circled',
                filename: 'final_share.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideTiktokStep5Title,
              description: l10n.importGuideTiktokStep5Desc,
              asset: const _StepAsset(
                description: 'Import preview showing recipe ready to import',
                filename: 'import_preview.jpg',
              ),
            ),
          ],
        ),
        _ImportGuide(
          id: 'youtube',
          icon: Icons.play_circle_filled,
          title: l10n.importGuideYoutubeTitle,
          subtitle: l10n.importGuideYoutubeSubtitle,
          webSlug: 'youtube',
          steps: !isMobile ? _linkSteps(l10n, tip: l10n.importGuideYoutubeStep3Tip) : [
            _StepText(
              title: l10n.importGuideYoutubeStep1Title,
              description: l10n.importGuideYoutubeStep1Desc,
              asset: const _StepAsset(
                description: 'YouTube recipe video with share button visible',
                filename: 'yt_recipe_video.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideYoutubeStep2Title,
              description: l10n.importGuideYoutubeStep2Desc,
              asset: const _StepAsset(
                description: 'YouTube share button highlighted',
                filename: 'yt_share_button.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideYoutubeStep3Title,
              description: l10n.importGuideYoutubeStep3Desc,
              asset: const _StepAsset(
                description: 'YouTube share options with Copy Link',
                filename: 'yt_copy_link.jpg',
              ),
              tip: l10n.importGuideYoutubeStep3Tip,
            ),
            _StepText(
              title: l10n.importGuideYoutubeStep4Title,
              description: l10n.importGuideYoutubeStep4Desc,
              asset: const _StepAsset(
                description: 'Import preview showing recipe ready to import',
                filename: 'import_preview.jpg',
              ),
            ),
          ],
        ),
        _ImportGuide(
          id: 'pinterest',
          icon: Icons.push_pin_rounded,
          title: l10n.importGuidePinterestTitle,
          subtitle: l10n.importGuidePinterestSubtitle,
          webSlug: 'pinterest',
          steps: !isMobile ? _linkSteps(l10n) : [
            _StepText(
              title: l10n.importGuidePinterestStep1Title,
              description: l10n.importGuidePinterestStep1Desc,
              asset: const _StepAsset(
                description: 'Pinterest pin showing a recipe',
                filename: 'pin_recipe_pin.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuidePinterestStep2Title,
              description: l10n.importGuidePinterestStep2Desc,
              asset: const _StepAsset(
                description: 'Pinterest source link highlighted',
                filename: 'pin_source_link.jpg',
              ),
              tip: l10n.importGuidePinterestStep2Tip,
            ),
            _StepText(
              title: l10n.importGuidePinterestStep3Title,
              description: l10n.importGuidePinterestStep3Desc,
              asset: const _StepAsset(
                description: 'Share via dialog with Recipe Spellbook option',
                filename: 'pin_share_via.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuidePinterestStep4Title,
              description: l10n.importGuidePinterestStep4Desc,
              asset: const _StepAsset(
                description: 'Import preview showing recipe ready to import',
                filename: 'import_preview.jpg',
              ),
            ),
          ],
        ),
      ],
    ),

    // ── WEBSITES ──
    _GuideCategory(
      guides: [
        _ImportGuide(
          id: 'website',
          icon: Icons.link_rounded,
          title: l10n.importGuideWebsiteTitle,
          subtitle: l10n.importGuideWebsiteSubtitle,
          webSlug: 'website',
          steps: !isMobile ? _linkSteps(l10n, tip: l10n.importGuideWebsiteStep5Tip) : [
            _StepText(
              title: l10n.importGuideWebsiteStep1Title,
              description: l10n.importGuideWebsiteStep1Desc,
              asset: const _StepAsset(
                description: 'Recipe website page',
                filename: 'web_recipe_page.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideWebsiteStep2Title,
              description: l10n.importGuideWebsiteStep2Desc,
              asset: const _StepAsset(
                description: 'Copy URL from browser',
                filename: 'web_copy_url.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideWebsiteStep3Title,
              description: l10n.importGuideWebsiteStep3Desc,
              asset: const _StepAsset(
                description: 'Browser More button to share',
                filename: 'web_more_button.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideWebsiteStep4Title,
              description: l10n.importGuideWebsiteStep4Desc,
              asset: const _StepAsset(
                description: 'Full app list with Recipe Spellbook circled',
                filename: 'final_share.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideWebsiteStep5Title,
              description: l10n.importGuideWebsiteStep5Desc,
              asset: const _StepAsset(
                description: 'Import preview showing recipe ready to import',
                filename: 'import_preview.jpg',
              ),
              tip: l10n.importGuideWebsiteStep5Tip,
            ),
          ],
        ),
        // The browser extension (web_clipper/ in this repo). Its README
        // has the same steps. Hidden until it is published in a store.
        if (webClipperStoreUrl.isNotEmpty) _ImportGuide(
          id: 'web-clipper',
          icon: Icons.extension_outlined,
          title: l10n.webClipperGuideTitle,
          subtitle: l10n.webClipperGuideSubtitle,
          actionUrl: webClipperStoreUrl,
          actionLabel: l10n.webClipperGetExtension,
          steps: [
            _StepText(
              title: l10n.webClipperStep1Title,
              description: l10n.webClipperStep1Desc,
            ),
            _StepText(
              title: l10n.webClipperStep2Title,
              description: l10n.webClipperStep2Desc,
            ),
            _StepText(
              title: l10n.webClipperStep3Title,
              description: l10n.webClipperStep3Desc,
            ),
            _StepText(
              title: l10n.webClipperStep4Title,
              description: l10n.webClipperStep4Desc,
              tip: l10n.webClipperTip,
            ),
          ],
        ),
      ],
    ),

    // ── PHOTOS & FILES ──
    _GuideCategory(
      guides: [
        _ImportGuide(
          id: 'photo',
          icon: Icons.camera_alt_outlined,
          title: l10n.importGuidePhotoTitle,
          subtitle: l10n.importGuidePhotoSubtitle,
          webSlug: 'photo',
          steps: !supportsOcr
              ? [_StepText(title: l10n.importGuidePhotoStep1Title, description: l10n.importPhotoMobileOnly)]
              : [
            _StepText(
              title: l10n.importGuidePhotoStep1Title,
              description: l10n.importGuidePhotoStep1Desc,
              asset: const _StepAsset(
                description: 'Camera capturing a recipe from a cookbook',
                filename: 'photo_capture.jpg',
              ),
              tip: l10n.importGuidePhotoStep1Tip,
            ),
            _StepText(
              title: l10n.importGuidePhotoStep2Title,
              description: l10n.importGuidePhotoStep2Desc,
              asset: const _StepAsset(
                description: 'Photo picker showing gallery and camera options',
                filename: 'photo_select.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuidePhotoStep3Title,
              description: l10n.importGuidePhotoStep3Desc,
              asset: const _StepAsset(
                description: 'Selecting an image from gallery',
                filename: 'photo_select_image.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuidePhotoStep4Title,
              description: l10n.importGuidePhotoStep4Desc,
              asset: const _StepAsset(
                description: 'Import preview from photo scan',
                filename: 'photo_review.jpg',
              ),
              tip: l10n.importGuidePhotoStep4Tip,
            ),
          ],
        ),
        _ImportGuide(
          id: 'pdf',
          icon: Icons.picture_as_pdf_outlined,
          title: l10n.importGuidePdfTitle,
          subtitle: l10n.importGuidePdfSubtitle,
          webSlug: 'pdf',
          steps: [
            _StepText(
              title: l10n.importGuidePdfStep1Title,
              description: l10n.importGuidePdfStep1Desc,
            ),
            _StepText(
              title: l10n.importGuidePdfStep2Title,
              description: l10n.importGuidePdfStep2Desc,
            ),
            _StepText(
              title: l10n.importGuidePdfStep3Title,
              description: l10n.importGuidePdfStep3Desc,
            ),
            _StepText(
              title: l10n.importGuidePdfStep4Title,
              description: l10n.importGuidePdfStep4Desc,
            ),
          ],
        ),
        _ImportGuide(
          id: 'text',
          icon: Icons.text_snippet_outlined,
          title: l10n.importGuideTextTitle,
          subtitle: l10n.importGuideTextSubtitle,
          webSlug: 'text',
          steps: [
            _StepText(
              title: l10n.importGuideTextStep1Title,
              description: l10n.importGuideTextStep1Desc,
              asset: const _StepAsset(
                description: 'Copying recipe text from a message or email',
                filename: 'text_copy_source.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideTextStep2Title,
              description: l10n.importGuideTextStep2Desc,
              asset: const _StepAsset(
                description: 'Add recipe menu with From Text option',
                filename: 'text_add_menu.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideTextStep3Title,
              description: l10n.importGuideTextStep3Desc,
              asset: const _StepAsset(
                description: 'Text paste field with recipe text',
                filename: 'text_paste_field.jpg',
              ),
              tip: l10n.importGuideTextStep3Tip,
            ),
            _StepText(
              title: l10n.importGuideTextStep4Title,
              description: l10n.importGuideTextStep4Desc,
              asset: const _StepAsset(
                description: 'Import preview from pasted text',
                filename: 'text_import_preview.jpg',
              ),
            ),
          ],
        ),
      ],
    ),

    // ── OTHER APPS ──
    _GuideCategory(
      guides: [
        _ImportGuide(
          id: 'other-apps',
          icon: Icons.apps_rounded,
          title: l10n.importGuideOtherAppsTitle,
          subtitle: l10n.importGuideOtherAppsSubtitle,
          webSlug: 'other-apps',
          steps: [
            _StepText(
              title: l10n.importGuideOtherAppsStep1Title,
              description: l10n.importGuideOtherAppsStep1Desc,
              asset: const _StepAsset(
                description: 'Export screen from a recipe app',
                filename: 'other_export.jpg',
              ),
              tip: l10n.importGuideOtherAppsStep1Tip,
            ),
            _StepText(
              title: l10n.importGuideOtherAppsStep2Title,
              description: l10n.importGuideOtherAppsStep2Desc,
              asset: const _StepAsset(
                description: 'Downloaded recipe export file',
                filename: 'other_file_ready.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideOtherAppsStep3Title,
              description: l10n.importGuideOtherAppsStep3Desc,
              asset: const _StepAsset(
                description: 'Recipe Spellbook import screen',
                filename: 'other_import.jpg',
              ),
            ),
            _StepText(
              title: l10n.importGuideOtherAppsStep4Title,
              description: l10n.importGuideOtherAppsStep4Desc,
              asset: const _StepAsset(
                description: 'Import preview showing recipes from another app',
                filename: 'other_import_preview.jpg',
              ),
            ),
          ],
        ),

        // ── App-Specific Guides ──

        _ImportGuide(
          id: 'paprika',
          icon: Icons.local_fire_department,
          title: 'Paprika 3',
          subtitle: l10n.importGuidePaprikaSubtitle,
          webSlug: 'paprika',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Paprika'),
              description: l10n.importGuidePaprikaStep1,
            ),
            _StepText(
              title: l10n.importGuidePaprikaStep2Title,
              description: l10n.importGuidePaprikaStep2,
              tip: l10n.importGuidePaprikaStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.paprikarecipes'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuidePaprikaStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'mela',
          icon: Icons.restaurant_menu,
          title: 'Mela',
          subtitle: l10n.importGuideMelaSubtitle,
          webSlug: 'mela',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Mela'),
              description: l10n.importGuideOpenSettings('Mela'),
            ),
            _StepText(
              title: l10n.importGuideExportRecipes,
              description: l10n.importGuideMelaStep2,
              tip: l10n.importGuideMelaStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.melarecipes'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideMelaStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'crouton',
          icon: Icons.bakery_dining,
          title: 'Crouton',
          subtitle: l10n.importGuideCroutonSubtitle,
          webSlug: 'crouton',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Crouton'),
              description: l10n.importGuideOpenSettings('Crouton'),
            ),
            _StepText(
              title: l10n.importGuideCroutonStep2Title,
              description: l10n.importGuideCroutonStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.crumb'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideCroutonStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'recipe-keeper',
          icon: Icons.menu_book,
          title: 'Recipe Keeper',
          subtitle: l10n.importGuideRecipeKeeperSubtitle,
          webSlug: 'recipe-keeper',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Recipe Keeper'),
              description: l10n.importGuideRecipeKeeperStep1,
            ),
            _StepText(
              title: l10n.importGuideExportAs('ZIP'),
              description: l10n.importGuideRecipeKeeperStep2,
              tip: l10n.importGuideRecipeKeeperStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuideRecipeKeeperStep3,
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideRecipeKeeperStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'copy-me-that',
          icon: Icons.content_copy,
          title: 'CopyMeThat',
          subtitle: l10n.importGuideCopyMeThatSubtitle,
          webSlug: 'copy-me-that',
          steps: [
            _StepText(
              title: l10n.importGuideGoToSite('CopyMeThat.com'),
              description: l10n.importGuideCopyMeThatStep1,
            ),
            _StepText(
              title: l10n.importGuideExportRecipes,
              description: l10n.importGuideCopyMeThatStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.html'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideCopyMeThatStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'mealie',
          icon: Icons.dinner_dining,
          title: 'Mealie',
          subtitle: l10n.importGuideMealieSubtitle,
          webSlug: 'mealie',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Mealie'),
              description: l10n.importGuideLogIn('Mealie'),
            ),
            _StepText(
              title: l10n.importGuideExportRecipes,
              description: l10n.importGuideMealieStep2,
              tip: l10n.importGuideMealieStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('JSON'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideMealieStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'tandoor',
          icon: Icons.outdoor_grill,
          title: 'Tandoor',
          subtitle: l10n.importGuideTandoorSubtitle,
          webSlug: 'tandoor',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Tandoor'),
              description: l10n.importGuideLogIn('Tandoor'),
            ),
            _StepText(
              title: l10n.importGuideExportRecipes,
              description: l10n.importGuideTandoorStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('JSON'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideTandoorStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'cookmate',
          icon: Icons.menu_book_rounded,
          title: 'Cookmate (My CookBook)',
          subtitle: l10n.importGuideCookmateSubtitle,
          webSlug: 'cookmate',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Cookmate'),
              description: l10n.importGuideCookmateStep1,
            ),
            _StepText(
              title: l10n.importGuideExportAs('MCB'),
              description: l10n.importGuideCookmateStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.mcb'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideCookmateStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'plan-to-eat',
          icon: Icons.calendar_today,
          title: 'Plan to Eat',
          subtitle: l10n.importGuidePlanToEatSubtitle,
          webSlug: 'plan-to-eat',
          steps: [
            _StepText(
              title: l10n.importGuideGoToSite('plantoeat.com'),
              description: l10n.importGuidePlanToEatStep1,
            ),
            _StepText(
              title: l10n.importGuideExportAs('CSV'),
              description: l10n.importGuidePlanToEatStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.csv'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuidePlanToEatStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'mastercook',
          icon: Icons.restaurant,
          title: 'MasterCook',
          subtitle: l10n.importGuideMasterCookSubtitle,
          webSlug: 'mastercook',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('MasterCook'),
              description: l10n.importGuideMasterCookStep1,
            ),
            _StepText(
              title: l10n.importGuideExportAs('MXP'),
              description: l10n.importGuideMasterCookStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.mxp'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideMasterCookStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'meal-master',
          icon: Icons.food_bank,
          title: 'Meal-Master',
          subtitle: l10n.importGuideMealMasterSubtitle,
          webSlug: 'meal-master',
          steps: [
            _StepText(
              title: l10n.importGuideMealMasterStep1Title,
              description: l10n.importGuideMealMasterStep1,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.mmf'),
              tip: l10n.importGuideMealMasterStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideMealMasterStep3,
            ),
          ],
        ),

        _ImportGuide(
          id: 'cooklang',
          icon: Icons.code,
          title: 'Cooklang',
          subtitle: l10n.importGuideCooklangSubtitle,
          webSlug: 'cooklang',
          steps: [
            _StepText(
              title: l10n.importGuideCooklangStep1Title,
              description: l10n.importGuideCooklangStep1,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.cook'),
              tip: l10n.importGuideCooklangStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideCooklangStep3,
            ),
          ],
        ),

        _ImportGuide(
          id: 'living-cookbook',
          icon: Icons.book,
          title: 'Living Cookbook',
          subtitle: l10n.importGuideLivingCookbookSubtitle,
          webSlug: 'living-cookbook',
          steps: [
            _StepText(
              title: l10n.importGuideOpenApp('Living Cookbook'),
              description: l10n.importGuideLivingCookbookStep1,
            ),
            _StepText(
              title: l10n.importGuideExportAs('FDX'),
              description: l10n.importGuideLivingCookbookStep2,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('.fdx'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideLivingCookbookStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'samsung-food',
          icon: Icons.phone_android_rounded,
          title: 'Samsung Food / Whisk',
          subtitle: l10n.importGuideSamsungFoodSubtitle,
          webSlug: 'samsung-food',
          steps: [
            _StepText(
              title: l10n.importGuideSamsungFoodStep1Title,
              description: l10n.importGuideSamsungFoodStep1,
            ),
            _StepText(
              title: l10n.importGuideSamsungFoodStep2Title,
              description: l10n.importGuideSamsungFoodStep2,
              tip: l10n.importGuideSamsungFoodStep2Tip,
            ),
            _StepText(
              title: l10n.importGuideOpenInApp,
              description: l10n.importGuidePickFile('JSON'),
            ),
            _StepText(
              title: l10n.importGuideReviewImport,
              description: l10n.importGuideSamsungFoodStep4,
            ),
          ],
        ),

        _ImportGuide(
          id: 'device-transfer',
          icon: Icons.phone_android,
          title: l10n.importGuideDeviceTransferTitle,
          subtitle: l10n.importGuideDeviceTransferSubtitle,
          webSlug: 'device-transfer',
          steps: [
            _StepText(
              title: l10n.importGuideDeviceTransferStep1Title,
              description: l10n.importGuideDeviceTransferStep1Desc,
            ),
            _StepText(
              title: l10n.importGuideDeviceTransferStep2Title,
              description: l10n.importGuideDeviceTransferStep2Desc,
            ),
            _StepText(
              title: l10n.importGuideDeviceTransferStep3Title,
              description: l10n.importGuideDeviceTransferStep3Desc,
            ),
            _StepText(
              title: l10n.importGuideDeviceTransferStep4Title,
              description: l10n.importGuideDeviceTransferStep4Desc,
              tip: l10n.importGuideDeviceTransferStep4Tip,
            ),
          ],
        ),
      ],
    ),
  ];
}

// ═══════════════════════════════════════════════════════════════════
// DATA MODELS
// ═══════════════════════════════════════════════════════════════════

class _GuideCategory {
  final List<_ImportGuide> guides;
  const _GuideCategory({required this.guides});
}

class _ImportGuide {
  final String id;
  final IconData icon;
  final String title;
  final String subtitle;

  /// Its page under [_kWebGuideBaseUrl], when the website has one.
  final String? webSlug;

  /// A page the guide sends people to, with [actionLabel] on its button.
  final String? actionUrl;
  final String? actionLabel;
  final List<_StepText> steps;

  const _ImportGuide({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.webSlug,
    this.actionUrl,
    this.actionLabel,
    required this.steps,
  });
}

class _StepText {
  final String title;
  final String description;
  final _StepAsset? asset;
  final String? tip;

  const _StepText({
    required this.title,
    required this.description,
    this.asset,
    this.tip,
  });
}

class _StepAsset {
  final String description; // What the picture shows, for whoever replaces it
  final String filename;

  const _StepAsset({required this.description, required this.filename});
}

// ═══════════════════════════════════════════════════════════════════
// ONE GUIDE
// ═══════════════════════════════════════════════════════════════════

class _GuideDetailScreen extends StatelessWidget {
  final _ImportGuide guide;

  /// Whether the way on is the file picker (see [openImportGuideForFile]).
  final bool offersFile;
  const _GuideDetailScreen({required this.guide, this.offersFile = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wide = FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 52),
      maximumSize: Size.infinite,
    );
    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: touchAppBar(context, guide.title),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.huge),
        children: [
          Responsive.constrainWidth(
            context,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GuideIntro(text: guide.subtitle, steps: l10n.importGuideStepsCount(guide.steps.length)),
                for (final (i, step) in guide.steps.indexed)
                  GuideStep(
                    number: i + 1,
                    title: step.title,
                    description: step.description,
                    tip: step.tip,
                    picture: step.asset == null ? null : 'assets/images/guides/${step.asset!.filename}',
                    pictureLabel: l10n.guidePictureLabel(step.title),
                  ),
                if (offersFile) ...[
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: wide,
                    child: Text(l10n.bringRecipesChooseFile),
                  ),
                  const SizedBox(height: Space.sm),
                ],
                // The guide's own page (a store page, say).
                if (guide.actionUrl != null && guide.actionLabel != null) ...[
                  FilledButton(
                    onPressed: () => _launchUrl(guide.actionUrl!),
                    style: wide,
                    child: Text(guide.actionLabel!),
                  ),
                  const SizedBox(height: Space.sm),
                ],
                if (guide.id == 'device-transfer') ...[
                  FilledButton(
                    onPressed: () => context.push('/transfer'),
                    style: wide,
                    child: Text(l10n.transferMoveTitle),
                  ),
                  const SizedBox(height: Space.sm),
                ],
                if (guide.webSlug != null)
                  Center(
                    child: QuietPill(
                      icon: Icons.open_in_browser_rounded,
                      label: l10n.importGuideFollowInBrowser,
                      onPressed: () => _launchUrl('$_kWebGuideBaseUrl/${guide.webSlug}'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// URL LAUNCHER
// ═══════════════════════════════════════════════════════════════════

Future<void> _launchUrl(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    // Fallback: try in-app webview
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
    } catch (_) {
      debugPrint('[Guides] Could not launch $url');
    }
  }
}
