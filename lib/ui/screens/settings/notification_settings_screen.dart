import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/notification_provider.dart';
import '../../../services/notification_service.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_snackbar.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';

/// Notification settings for this device. Only shown where push works
/// (Android and iOS). The one notification the server sends is a download of
/// something the user published to Community; the app itself reminds the
/// evening before a planned meal that needs prep.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  /// Whether the system lets the app show notifications; null until known.
  bool? _systemAllowed;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _checkSystemPermission();
  }

  Future<void> _checkSystemPermission() async {
    try {
      final allowed = await NotificationService.instance.isPermissionGranted();
      if (mounted) setState(() => _systemAllowed = allowed);
    } catch (_) {/* push unavailable: leave unknown */}
  }

  Future<void> _setDownloads(bool v) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final result = await ref.read(notificationPrefsProvider.notifier).setCommunityUpdates(v);
      if (!mounted) return;
      final message = notificationSwitchMessage(l10n, result);
      if (message != null) AppSnackbar.info(context, message);
      await _checkSystemPermission();
    } catch (_) {
      if (mounted) AppSnackbar.error(context, l10n.notifPushUnavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickPrepTime(int minutes) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null || !mounted) return;
    await ref.read(notificationPrefsProvider.notifier).setPrepReminderMinutes(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(notificationPrefsProvider);
    final blockedBySystem = prefs.communityUpdates && _systemAllowed == false;
    final prepTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: prefs.prepReminderMinutes ~/ 60, minute: prefs.prepReminderMinutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    final note = Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm + 2, Space.xl, 0),
      child: Text(
        l10n.notifPermissionDenied,
        style: TextStyle(color: c.textSecondary, fontSize: 14, height: 1.35),
      ),
    );

    return Scaffold(
      backgroundColor: c.surface,
      appBar: touchAppBar(context, l10n.settingsNotifications),
      body: Responsive.constrainWidth(context, maxWidth: Responsive.settingsListMaxWidth, child: ListView(
        padding: const EdgeInsets.only(bottom: Space.huge),
        children: [
          TouchGroupLabel(l10n.plannerTitle),
          TouchGroup(children: [
            TouchSwitchRow(
              key: const Key('prepRemindersSwitch'),
              label: l10n.prepRemindersName,
              detail: l10n.prepRemindersDesc,
              value: prefs.prepReminders,
              onChanged: (v) => ref.read(notificationPrefsProvider.notifier).setPrepReminders(v),
            ),
            ListTile(
              key: const Key('prepReminderTime'),
              contentPadding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 2),
              title: Text(
                l10n.prepReminderTime,
                style: const TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w500),
              ),
              trailing: Text(prepTime, style: const TextStyle(fontSize: 15)),
              enabled: prefs.prepReminders,
              onTap: () => _pickPrepTime(prefs.prepReminderMinutes),
            ),
          ]),
          if (prefs.prepReminders && _systemAllowed == false) note,

          TouchGroupLabel(l10n.navCommunity),
          TouchGroup(children: [
            TouchSwitchRow(
              label: l10n.settingsNotifNewDownloads,
              detail: l10n.settingsNotifNewDownloadsSubtitle,
              value: prefs.communityUpdates && !blockedBySystem,
              onChanged: _busy ? null : _setDownloads,
            ),
          ]),
          if (blockedBySystem) note,
        ],
      )),
    );
  }
}
