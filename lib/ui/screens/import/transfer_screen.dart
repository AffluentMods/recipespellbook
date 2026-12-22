import '../../../utils/platform_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/transfer_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/scanner_error_view.dart';
import '../../widgets/sign_in_prompt.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// One-time device transfer screen for free users.
///
/// Two modes:
///   - SEND: Generates a transfer code + QR, packages all local data
///   - RECEIVE: Scan QR or enter code, downloads data bundle
///
/// Route: context.push('/transfer')
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  // 0 = pick mode, 1 = sending, 2 = receiving
  int _step = 0;

  static bool get _isDesktop => isDesktop;


  // SEND state
  String? _transferCode;
  bool _isSending = false;
  bool _sendReady = false;
  String? _sendError;
  int _recipesCount = 0;
  int _cookbooksCount = 0;
  int _photosLeftOut = 0;
  DateTime? _expiresAt;

  // RECEIVE state
  final _codeController = TextEditingController();
  bool _isReceiving = false;
  String? _receiveError;
  bool _receiveSuccess = false;
  int _importedCount = 0;
  int _alreadyHere = 0;
  int _rowsLeftOut = 0;
  bool _didRestoreAuth = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: touchAppBar(
        context,
        l10n.transferMoveTitle,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (_step == 0) {
              Navigator.pop(context);
            } else {
              setState(() => _step = 0);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _step == 0
                  ? _buildModePicker(theme, l10n)
                  : _step == 1
                  ? _buildSendMode(theme, l10n)
                  : _buildReceiveMode(theme, l10n),
            ),
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  MODE PICKER
  // ════════════════════════════════════════════════════════════════

  Widget _buildModePicker(ThemeData theme, AppLocalizations l10n) {
    final c = context.appColors;
    // The switcher centres a page shorter than the screen; this one starts
    // at the top.
    return Align(
      key: const ValueKey('picker'),
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, Space.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.transferOnceNote, style: TextStyle(fontSize: 16, height: 1.4, color: c.textPrimary)),
            const SizedBox(height: Space.lg + 2),
            _ModeCard(
              icon: Icons.upload_rounded,
              title: l10n.transferThisHas,
              subtitle: l10n.transferThisHasSub,
              onTap: _startSend,
            ),
            const SizedBox(height: Space.md + 2),
            _ModeCard(
              icon: Icons.download_rounded,
              title: l10n.transferThisNew,
              // "or scan it" only where there is a camera to scan with.
              subtitle: supportsCamera ? l10n.transferThisNewSub : l10n.transferThisNewSubTyped,
              onTap: () => setState(() => _step = 2),
            ),
            const SizedBox(height: Space.lg),
            Text(l10n.transferStepNote, style: TextStyle(fontSize: 15, height: 1.4, color: c.textTertiary)),
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  SEND MODE
  // ════════════════════════════════════════════════════════════════

  /// Sending needs an account, the server takes a transfer from nobody
  /// else. Asking for it here beats collecting the whole library first and
  /// showing the server's refusal afterwards. [expired] is for a sign-in
  /// the server has just turned down.
  Future<void> _startSend({bool expired = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final signedIn = await promptSignIn(
      context,
      ref,
      message: expired ? l10n.inviteErrorSessionExpired : l10n.transferSignInToSend,
    );
    if (!signedIn || !mounted) return;
    setState(() => _step = 1);
    _prepareSend();
  }

  Future<void> _prepareSend() async {
    setState(() { _isSending = true; _sendError = null; });
    try {
      final result = await TransferService.instance.createTransfer(leaveOutPhotos: _askAboutPhotos);
      if (!mounted) return;
      if (result == null) {
        // Not sent: the user would rather move everything with a backup.
        setState(() { _isSending = false; _step = 0; });
        return;
      }
      setState(() {
        _transferCode = result.code;
        _isSending = false;
        _sendReady = true;
        _recipesCount = result.recipesCount;
        _cookbooksCount = result.cookbooksCount;
        _photosLeftOut = result.photosLeftOut;
        _expiresAt = result.expiresAt;
      });
    } catch (e) {
      debugPrint('[Transfer] Send failed: $e');
      if (e is TransferException && e.failure == TransferFailure.signInExpired && await _clearSignIn()) {
        if (!mounted) return;
        setState(() { _isSending = false; _step = 0; });
        await _startSend(expired: true);
        return;
      }
      if (mounted) {
        setState(() {
          _isSending = false;
          _sendError = _failureText(e);
        });
      }
    }
  }

  /// Clears a sign-in the server has turned down, and says whether this
  /// device is signed out now. Sending again with a dead sign-in can only
  /// fail again, so the user is asked to sign in afresh instead of being
  /// offered "Try Again".
  Future<bool> _clearSignIn() async {
    try {
      await ref.read(authProvider.notifier).signOut();
    } catch (e) {
      debugPrint('[Transfer] Could not clear the sign-in: $e');
    }
    return !AuthService.instance.isSignedIn;
  }

  /// Asked before anything is sent, when not every photo fits. Afterwards
  /// is too late: the advice to move the photos with a backup then doubles
  /// the library, because a backup restored after a transfer adds every
  /// recipe again.
  Future<bool> _askAboutPhotos(int photos) async {
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context)!;
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.transferPhotosLeftOutTitle),
        content: SingleChildScrollView(child: Text(l10n.transferPhotosLeftOutAsk(photos))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.transferSendWithoutPhotos)),
        ],
      ),
    );
    return send == true;
  }

  /// What went wrong, as a sentence for the user.
  String _failureText(Object error) {
    final l10n = AppLocalizations.of(context)!;
    if (error is! TransferException) return l10n.errorGenericMessage;
    return switch (error.failure) {
      TransferFailure.signInNeeded => l10n.transferSignInToSend,
      TransferFailure.signInExpired => l10n.inviteErrorSessionExpired,
      TransferFailure.tooLarge => l10n.transferErrorTooLarge,
      TransferFailure.offline => l10n.transferErrorOffline,
      TransferFailure.server => l10n.transferErrorServer,
      TransferFailure.codeNotFound => l10n.transferErrorCodeNotFound,
      TransferFailure.codeExpired => l10n.transferErrorCodeExpired,
      TransferFailure.codeUsed => l10n.transferErrorCodeUsed,
      TransferFailure.syncRunning => l10n.transferErrorSyncRunning,
      TransferFailure.unreadable => l10n.transferErrorUnreadable,
      TransferFailure.notSaved => l10n.transferErrorNotSaved,
    };
  }

  Widget _buildSendMode(ThemeData theme, AppLocalizations l10n) {
    final c = context.appColors;
    return SingleChildScrollView(
      key: const ValueKey('send'),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          if (_isSending) ...[
            const SizedBox(height: 60),
            CircularProgressIndicator(color: theme.colorScheme.primary),
            const SizedBox(height: 24),
            Text(l10n.transferPreparing, style: theme.textTheme.titleMedium),
          ] else if (_sendError != null) ...[
            const SizedBox(height: 40),
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(l10n.transferFailed, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(_sendError!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(onPressed: _prepareSend, icon: const Icon(Icons.refresh), label: Text(l10n.tryAgain)),
          ] else if (_sendReady) ...[
            // ── Real QR Code ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: _transferCode ?? '',
                version: QrVersions.auto,
                size: 180,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.transferScanDesc,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: Radii.cardAll,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Shrinks to fit: on a narrow screen or with large text
                  // the code and the copy button ran past the edge.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_transferCode ?? '',
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 6, fontFamily: 'monospace')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _transferCode ?? ''));
                      AppSnackbar.success(context, l10n.codeCopied);
                    },
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: l10n.actionCopy,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.transferReady,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: c.textPrimary),
            ),
            const SizedBox(height: Space.xs),
            Text(
              '${l10n.recipesTitle}: $_recipesCount, ${l10n.cookbooksTitle}: $_cookbooksCount',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: c.textSecondary),
            ),
            // Photos that stayed behind are said out loud. A recipe arriving
            // without its picture and no word about it would be a loss
            // nobody notices until the old phone is gone.
            if (_photosLeftOut > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: Radii.lgAll,
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 18, color: theme.colorScheme.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(l10n.transferPhotosLeftOut(_photosLeftOut),
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ),
                  ],
                ),
              ),
            ],
            // The server decides how long a code lives and says so with
            // the code. The screen used to promise an hour for 15 minutes.
            if (_expiresAt != null) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule, size: 16, color: theme.colorScheme.outline),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                        l10n.transferCodeExpiresAt(TimeOfDay.fromDateTime(_expiresAt!.toLocal()).format(context)),
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  RECEIVE MODE
  // ════════════════════════════════════════════════════════════════

  Widget _buildReceiveMode(ThemeData theme, AppLocalizations l10n) {
    final c = context.appColors;

    if (_receiveSuccess) {
      return Center(
        key: const ValueKey('receive-success'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, size: 64, color: c.positive),
              const SizedBox(height: 24),
              Text(l10n.transferComplete, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(l10n.transferImportedSuccess(_importedCount),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (_alreadyHere > 0) ...[
                const SizedBox(height: 4),
                Text(l10n.transferAlreadyHere(_alreadyHere),
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center),
              ],
              if (_rowsLeftOut > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.transferRowsLeftOut(_rowsLeftOut),
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                    textAlign: TextAlign.center),
              ],
              if (_didRestoreAuth) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.account_circle, size: 16, color: theme.accentText),
                    const SizedBox(width: 6),
                    Text(l10n.transferAccountSynced,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.accentText)),
                  ],
                ),
              ],
              const SizedBox(height: 32),
              FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionDone)),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      key: const ValueKey('receive'),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Scanning needs a camera. Without one (desktop, web) the card only
          // said "mobile only", so the code entry leads there instead.
          if (supportsCamera) ...[
            // At least this tall. With large text the two lines need more, and
            // a fixed height pushed them out of the box.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 160),
              child: Material(
                color: c.card,
                borderRadius: Radii.cardAll,
                child: InkWell(
                  borderRadius: Radii.cardAll,
                  onTap: _scanQR,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12),
                      Icon(Icons.qr_code_scanner, size: 56, color: theme.accentText),
                      const SizedBox(height: 12),
                      Text(l10n.transferScanQr,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      Text(l10n.transferScanQrDesc,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(l10n.transferOr, style: TextStyle(fontSize: 14, color: c.textTertiary)),
                ),
                Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
              ],
            ),
            const SizedBox(height: 24),
          ],
          Text(l10n.transferEnterCode, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            maxLength: 6,
            style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 6, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
            decoration: InputDecoration(
              hintText: '------', counterText: '',
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              errorText: _receiveError,
              // Room for all of it, however narrow the screen and however
              // large the text. The last sentence says what to do next.
              errorMaxLines: 20,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
              UpperCaseTextFormatter(),
            ],
            onChanged: (_) {
              if (_receiveError != null) setState(() => _receiveError = null);
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                maximumSize: Size.infinite,
              ),
              onPressed: _isReceiving ? null : _submitCode,
              child: _isReceiving
                  ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: c.textTertiary))
                  : Text(l10n.settingsImport),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: Radii.cardAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.transferWhatMoves, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _transferItem(Icons.restaurant, l10n.transferItemRecipes, theme),
                _transferItem(Icons.menu_book, l10n.transferItemCookbooks, theme),
                _transferItem(Icons.calendar_month, l10n.transferItemMealPlans, theme),
                _transferItem(Icons.shopping_cart, l10n.transferItemShoppingLists, theme),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: Radii.lgAll,
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: theme.colorScheme.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(l10n.transferMergeNote,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _transferItem(IconData icon, String label, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.accentText),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════
  //  QR SCANNER
  // ════════════════════════════════════════════════════════════════

  void _scanQR() {
    if (_isDesktop) {
      AppSnackbar.info(context, AppLocalizations.of(context)!.qrScanningMobileOnly);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _QRScannerPage(
          onCodeScanned: (code) {
            Navigator.pop(context);
            _codeController.text = code.toUpperCase();
            _receiveData(code.toUpperCase());
          },
        ),
      ),
    );
  }

  Future<void> _submitCode() async {
    final l10n = AppLocalizations.of(context)!;
    final code = _codeController.text.trim().toUpperCase();
    if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) {
      setState(() => _receiveError = l10n.transferCodeLength);
      return;
    }
    await _receiveData(code);
  }

  Future<void> _receiveData(String code) async {
    setState(() { _isReceiving = true; _receiveError = null; });
    try {
      final result = await TransferService.instance.claimTransfer(code);

      bool didAuth = false;
      if (result.authToken != null &&
          result.userId != null &&
          !AuthService.instance.isSignedIn) {
        didAuth = await ref.read(authProvider.notifier).restoreFromTransfer(
          token: result.authToken!,
          userId: result.userId!,
          displayName: result.displayName,
          email: result.email,
          avatarUrl: result.avatarUrl,
        );
      }

      if (mounted) {
        setState(() {
          _isReceiving = false;
          _receiveSuccess = true;
          _importedCount = result.importedCount;
          _alreadyHere = result.recipesAlreadyHere;
          _rowsLeftOut = result.rowsLeftOut;
          _didRestoreAuth = didAuth;
        });
      }
    } catch (e) {
      debugPrint('[Transfer] Receive failed: $e');
      if (mounted) {
        setState(() {
          _isReceiving = false;
          _receiveError = _failureText(e);
        });
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════════════
//  QR SCANNER PAGE (full-screen camera with overlay)
// ═══════════════════════════════════════════════════════════════════

class _QRScannerPage extends StatefulWidget {
  final ValueChanged<String> onCodeScanned;
  const _QRScannerPage({required this.onCodeScanned});

  @override
  State<_QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<_QRScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _hasScanned = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => ScannerErrorView(
              error: error,
              onRetry: () => restartScanner(_controller),
            ),
          ),
          HideOnScannerError(controller: _controller, child: _ScannerOverlay(theme: theme)),
          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.actionClose,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: l10n.flashLabel,
                    onPressed: () async {
                      await _controller.toggleTorch();
                      if (mounted) setState(() => _torchOn = !_torchOn);
                    },
                    icon: Icon(
                      _torchOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom label
          Positioned(
            bottom: 80, left: 0, right: 0,
            child: Text(l10n.transferPointCamera,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty) continue;
      final code = value.trim().toUpperCase();
      if (RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) {
        _hasScanned = true;
        HapticFeedback.mediumImpact();
        widget.onCodeScanned(code);
        return;
      }
    }
  }
}

/// Dark overlay with a transparent cutout for the scan area.
class _ScannerOverlay extends StatelessWidget {
  final ThemeData theme;
  const _ScannerOverlay({required this.theme});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final scanSize = constraints.maxWidth * 0.65;
      final left = (constraints.maxWidth - scanSize) / 2;
      final top = (constraints.maxHeight - scanSize) / 2 - 40;

      return Stack(
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.mode(Colors.black54, BlendMode.srcOut),
            child: Stack(
              children: [
                Container(decoration: const BoxDecoration(color: Colors.black, backgroundBlendMode: BlendMode.dstOut)),
                Positioned(
                  left: left, top: top,
                  child: Container(
                    width: scanSize, height: scanSize,
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
          ..._buildCorners(left, top, scanSize, constraints.maxHeight),
        ],
      );
    });
  }

  List<Widget> _buildCorners(double left, double top, double size, double totalH) {
    final bottom = totalH - top - size;
    return [
      Positioned(left: left, top: top, child: _corner(true, true)),
      Positioned(right: left, top: top, child: _corner(true, false)),
      Positioned(left: left, bottom: bottom, child: _corner(false, true)),
      Positioned(right: left, bottom: bottom, child: _corner(false, false)),
    ];
  }

  Widget _corner(bool isTop, bool isLeft) {
    return SizedBox(
      width: 32, height: 32,
      child: CustomPaint(painter: _CornerPainter(color: theme.colorScheme.primary, isTop: isTop, isLeft: isLeft)),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool isTop;
  final bool isLeft;
  _CornerPainter({required this.color, required this.isTop, required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 3..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    final path = Path();
    const len = 24.0;
    if (isTop && isLeft) {
      path.moveTo(0, len); path.lineTo(0, 4); path.quadraticBezierTo(0, 0, 4, 0); path.lineTo(len, 0);
    } else if (isTop && !isLeft) {
      path.moveTo(size.width - len, 0); path.lineTo(size.width - 4, 0); path.quadraticBezierTo(size.width, 0, size.width, 4); path.lineTo(size.width, len);
    } else if (!isTop && isLeft) {
      path.moveTo(0, size.height - len); path.lineTo(0, size.height - 4); path.quadraticBezierTo(0, size.height, 4, size.height); path.lineTo(len, size.height);
    } else {
      path.moveTo(size.width, size.height - len); path.lineTo(size.width, size.height - 4); path.quadraticBezierTo(size.width, size.height, size.width - 4, size.height); path.lineTo(size.width - len, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════════
//  MODE CARD
// ═══════════════════════════════════════════════════════════════════

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModeCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: c.card,
      borderRadius: Radii.cardAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: c.hoverFill,
        highlightColor: c.pressedFill,
        splashColor: c.pressedFill,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg + 2, vertical: Space.xl + 2),
          child: Row(
            children: [
              Icon(icon, size: 30, color: c.accentText),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 18, height: 1.25, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontSize: 14.5, height: 1.35, color: c.textTertiary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 22, color: c.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  TEXT FORMATTER (uppercase)
// ═══════════════════════════════════════════════════════════════════

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(text: newValue.text.toUpperCase(), selection: newValue.selection);
  }
}