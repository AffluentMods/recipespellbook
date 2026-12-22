import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_controls.dart';
import '../screens/import/faq_screen.dart';

/// A Home card pointing at the how-to guides, until it is closed or used.
class GuidesTipCard extends StatefulWidget {
  final EdgeInsetsGeometry padding;

  const GuidesTipCard({super.key, this.padding = EdgeInsets.zero});

  static const dismissedKey = 'guides_tip_dismissed';

  @override
  State<GuidesTipCard> createState() => _GuidesTipCardState();
}

class _GuidesTipCardState extends State<GuidesTipCard> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) setState(() => _show = !(prefs.getBool(GuidesTipCard.dismissedKey) ?? false));
    });
  }

  Future<void> _dismiss() async {
    setState(() => _show = false);
    await (await SharedPreferences.getInstance()).setBool(GuidesTipCard.dismissedKey, true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return Padding(
      padding: widget.padding,
      child: Material(
        key: const ValueKey('guides-tip'),
        color: c.card,
        borderRadius: Radii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              child: TouchRow(
                icon: Icons.menu_book_outlined,
                title: l10n.guidesTipTitle,
                subtitle: l10n.guidesTipOpen,
                chevron: false,
                onTap: () {
                  _dismiss();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FaqScreen()));
                },
              ),
            ),
            IconButton(
              tooltip: l10n.actionClose,
              icon: Icon(Icons.close_rounded, size: 20, color: c.textTertiary),
              onPressed: _dismiss,
            ),
            const SizedBox(width: Space.xs),
          ],
        ),
      ),
    );
  }
}
