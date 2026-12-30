import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../services/ai_assistant_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import 'app_controls.dart';
import 'sign_in_prompt.dart';

/// Where it is kept that the account [userId] agreed to send its texts. Each
/// account is asked: a phone is shared, and the text of one person is not for
/// another to send. When what the dialog says changes (another company,
/// other data), the number goes up and everybody is asked again.
@visibleForTesting
String aiAgreedPref(String userId) => 'ai_send_agreed_v1_$userId';

/// Why the built-in AI gave nothing, in the user's language. Null when there
/// is nothing to say: it was stopped by the user.
String? aiAssistMessage(AiAssistProblem problem, AppLocalizations l10n) => switch (problem) {
      AiAssistProblem.signedOut => l10n.aiSignInFirst,
      AiAssistProblem.upgradeRequired => l10n.aiUpgradeToContinue,
      AiAssistProblem.rateLimited => l10n.aiErrRateLimited,
      AiAssistProblem.noRecipe => l10n.aiErrNoRecipe,
      AiAssistProblem.refused => l10n.aiErrRefused,
      AiAssistProblem.tooLarge => l10n.aiErrTooLarge,
      AiAssistProblem.tooLong => l10n.aiErrTooLong,
      AiAssistProblem.busy => l10n.aiErrBusy,
      AiAssistProblem.unavailable => l10n.aiErrUnavailable,
      AiAssistProblem.offline => l10n.aiErrOffline,
      AiAssistProblem.cancelled => null,
    };

/// The card that puts the built-in AI to work: what goes to it ([input]),
/// the button, and what is left of the free tries. It signs the user in, asks
/// once whether the text may be sent, and offers the upgrade when the free
/// tries are used up.
class AiAssistPanel extends ConsumerStatefulWidget {
  const AiAssistPanel({
    super.key,
    required this.actionLabel,
    required this.ask,
    required this.onAnswer,
    this.input,
    this.onUnavailable,
    this.reviewLabel,
    this.onReview,
  });

  final String actionLabel;

  /// Sends the work to the AI, and stops when it is told to. Null while there
  /// is nothing to send.
  final Future<AiAnswer> Function(AiAssistantService ai, AiCancellation cancel)? ask;

  /// Takes the recipes that came back. Returns what is wrong with them, in
  /// the user's language, or null.
  final String? Function(String recipes) onAnswer;

  /// What goes to the AI. It is locked from the tap on the button to the
  /// answer, so that an answer always belongs to what is on the page.
  final List<Widget> Function(bool locked)? input;

  /// The server does not offer the AI.
  final VoidCallback? onUnavailable;

  /// Opens the last answer again, so that closing it costs no second try.
  final String? reviewLabel;
  final VoidCallback? onReview;

  @override
  ConsumerState<AiAssistPanel> createState() => _AiAssistPanelState();
}

class _AiAssistPanelState extends ConsumerState<AiAssistPanel> with AutomaticKeepAliveClientMixin {
  /// Scrolled out of sight in a long page it goes on working.
  @override
  bool get wantKeepAlive => true;

  late final AiAssistantService _ai = ref.read(aiAssistantProvider);

  /// Null until the server has said it.
  AiQuota? _quota;
  Future<void>? _loadingQuota;

  /// From the tap on the button to the answer.
  bool _busy = false;

  /// The AI is at it.
  bool _working = false;

  /// Stops the request that is running, this panel's own. One that was
  /// stopped has nothing to say any more.
  AiCancellation? _running;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQuota();
  }

  @override
  void dispose() {
    _running?.cancel();
    super.dispose();
  }

  Future<void> _loadQuota() => _loadingQuota ??= _fetchQuota().whenComplete(() => _loadingQuota = null);

  Future<void> _fetchQuota() async {
    // Not during the first build: the providers may still be starting.
    await Future<void>.value();
    if (!mounted) return;
    if (!ref.read(isSignedInProvider)) return setState(() => _quota = null);
    AiQuota? quota;
    try {
      quota = await _ai.quota(paidHere: ref.read(isPaidProvider));
    } on AiAssistException {
      // The button stays, and says what is wrong when it is tapped.
    }
    if (!mounted) return;
    setState(() => _quota = quota ?? _quota);
    if (quota?.available == false) widget.onUnavailable?.call();
  }

  Future<void> _start() async {
    if (_busy || widget.ask == null) return;
    final request = _running = AiCancellation();
    setState(() {
      _busy = true;
      _error = null;
    });
    FocusScope.of(context).unfocus();
    try {
      await _run(request);
    } finally {
      if (mounted && !request.isCancelled) {
        setState(() => _busy = _working = false);
        _running = null;
      }
    }
  }

  Future<void> _run(AiCancellation request) async {
    final l10n = AppLocalizations.of(context)!;
    if (!ref.read(isSignedInProvider)) {
      if (!await promptSignIn(context, ref, message: l10n.aiSignInFirst, icon: Icons.auto_awesome_rounded)) return;
      if (!mounted) return;
    }
    if (_quota == null) await _loadQuota();
    if (!mounted || _quota?.available == false || (_quota?.usedUp ?? false)) return;
    if (!await _agreed() || !mounted) return;

    final ask = widget.ask;
    if (ask == null) return;
    setState(() => _working = true);
    try {
      final answer = await _askTwiceIfPaid(ask, request);
      if (!mounted || request.isCancelled) return;
      setState(() {
        _quota = answer.quota;
        _busy = _working = false;
      });
      final problem = widget.onAnswer(answer.recipes);
      if (mounted && problem != null) setState(() => _error = problem);
    } on AiAssistException catch (e) {
      if (!mounted || request.isCancelled) return;
      if (e.problem == AiAssistProblem.upgradeRequired) {
        setState(() => _quota = const AiQuota(available: true, unlimited: false, freeUsesRemaining: 0));
        return;
      }
      if (e.problem == AiAssistProblem.unavailable) {
        setState(() => _quota = AiQuota.unavailable);
        widget.onUnavailable?.call();
        return;
      }
      setState(() => _error = aiAssistMessage(e.problem, l10n));
    }
  }

  /// Somebody who has paid is not told to pay. When the server does not know
  /// of the purchase yet, it looks again, and then gets the same request once
  /// more.
  Future<AiAnswer> _askTwiceIfPaid(
    Future<AiAnswer> Function(AiAssistantService ai, AiCancellation cancel) ask,
    AiCancellation request,
  ) async {
    try {
      return await ask(_ai, request);
    } on AiAssistException catch (e) {
      if (e.problem != AiAssistProblem.upgradeRequired || !mounted || !ref.read(isPaidProvider)) rethrow;
      await _loadQuota();
      if (!mounted || request.isCancelled) throw const AiAssistException(AiAssistProblem.cancelled);
      if (!(_quota?.unlimited ?? false)) rethrow;
      return ask(_ai, request);
    }
  }

  void _cancel() {
    _running?.cancel();
    _running = null;
    setState(() => _busy = _working = false);
  }

  /// Whether the text may go to the company that runs the AI. Every account
  /// is asked once on this device.
  Future<bool> _agreed() async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return false;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(aiAgreedPref(userId)) ?? false) return true;
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context)!;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.auto_awesome_rounded),
        title: Text(l10n.aiConsentTitle),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.aiConsentBody),
            const SizedBox(height: Space.sm),
            TextButton(
              onPressed: () =>
                  launchUrl(Uri.parse('https://recipespellbook.app/privacy'), mode: LaunchMode.externalApplication),
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: Text(l10n.paywallPrivacyPolicy),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.aiConsentAgree)),
        ],
      ),
    );
    if (agreed != true) return false;
    await prefs.setBool(aiAgreedPref(userId), true);
    return true;
  }

  Future<void> _upgrade() async {
    await context.push('/upgrade');
    if (mounted) await _loadQuota();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final signedIn = ref.watch(isSignedInProvider);
    ref.listen(isSignedInProvider, (_, __) => _loadQuota());
    ref.listen(isPaidProvider, (_, __) => _loadQuota());

    final quota = signedIn ? _quota : null;
    final unavailable = quota?.available == false;
    final usedUp = !unavailable && (quota?.usedUp ?? false);
    final note = !signedIn
        ? l10n.aiSignInFirst
        : quota == null || quota.unlimited || !quota.available || quota.usedUp
            ? null
            : l10n.aiTriesLeft(quota.freeUsesRemaining);

    return Material(
      color: c.card,
      borderRadius: Radii.cardAll,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...?widget.input?.call(_busy),
            if (_working) ...[
              Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3)),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Text(l10n.aiWorking, style: TextStyle(fontSize: 15, height: 1.35, color: c.textPrimary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.sm),
              TextButton(onPressed: _cancel, child: Text(l10n.cancel)),
            ] else if (unavailable)
              _message(l10n.aiErrUnavailable, c.textSecondary)
            else if (usedUp) ...[
              _message(l10n.aiUpgradeToContinue, c.textPrimary),
              const SizedBox(height: Space.md),
              _button(label: l10n.upgradeButton, icon: Icons.workspace_premium_rounded, onPressed: _upgrade),
            ] else ...[
              _button(
                label: widget.actionLabel,
                icon: Icons.auto_awesome_rounded,
                onPressed: _busy || widget.ask == null ? null : _start,
              ),
              if (note != null) ...[
                const SizedBox(height: Space.sm),
                _message(note, c.textSecondary),
              ],
            ],
            if (_error != null && !_working) ...[
              const SizedBox(height: Space.md),
              Semantics(liveRegion: true, child: _message(_error!, Theme.of(context).colorScheme.error)),
            ],
            if (widget.onReview != null && !_working) ...[
              const SizedBox(height: Space.sm),
              OutlinedButton(
                onPressed: widget.onReview,
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: const StadiumBorder()),
                child: Text(widget.reviewLabel ?? ''),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _message(String text, Color color) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, height: 1.35, color: color),
      );

  Widget _button({required String label, required IconData icon, required VoidCallback? onPressed}) => FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(minimumSize: const Size(0, 52), shape: const StadiumBorder()),
      );
}

/// The way to use ChatGPT, Claude or another AI by hand, folded away under
/// the built-in one.
class OwnAiSection extends StatelessWidget {
  const OwnAiSection({super.key, required this.open, required this.onToggle, required this.child});

  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: TouchGroup(
            margin: EdgeInsets.zero,
            children: [
              TouchRow(
                icon: Icons.content_copy_rounded,
                title: l10n.aiOwnTitle,
                subtitle: l10n.aiOwnSubtitle,
                chevron: false,
                trailing: Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    color: context.appColors.textSecondary),
                onTap: onToggle,
              ),
            ],
          ),
        ),
        if (open) ...[const SizedBox(height: Space.lg), child],
      ],
    );
  }
}
