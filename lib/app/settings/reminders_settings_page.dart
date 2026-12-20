import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/reminders/reminder_scheduler.dart';
import '../app_strings.dart';
import 'reminder_notification_preview.dart';
import 'settings_page_layout.dart';
import '../inventory_dialog.dart';

/// Classification of the presentation capabilities read by
/// [ReminderScheduler.presentationCapabilities] (V4-RAP-04-C7). Single source
/// for the page grouping and the Paramètres summary.
abstract final class ReminderCapabilities {
  /// Without them, reminders are not shown, or not on time.
  static const essentialKeys = [
    'notificationsStatus',
    'exactAlarmStatus',
    'backgroundStatus',
  ];
  static const presentationKeys = [
    'nativeBannerStatus',
    'soundStatus',
    'vibrationStatus',
    'lockscreenStatus',
    'persistentBannerStatus',
  ];
  static const contextKeys = ['dndStatus', 'contextualUsageStatus'];

  /// « À vérifier » (unreadable, e.g. lock screen) is not an insufficiency.
  static bool isInsufficient(Object? status) =>
      status == 'limited' || status == 'disabled';

  static int countInsufficient(
    Map<String, Object?> caps,
    Iterable<String> keys,
  ) =>
      keys.where((key) => isInsufficient(caps[key])).length;

  static String summary(Map<String, Object?> caps) =>
      AppStrings.remindersSummary(
        essential: countInsufficient(caps, essentialKeys),
        optional: countInsufficient(caps, [...presentationKeys, ...contextKeys]),
      );
}

class RemindersSettingsPage extends StatefulWidget {
  const RemindersSettingsPage({super.key, required this.scheduler});

  final ReminderScheduler scheduler;

  @override
  State<RemindersSettingsPage> createState() => _RemindersSettingsPageState();
}

class _RemindersSettingsPageState extends State<RemindersSettingsPage>
    with WidgetsBindingObserver {
  Map<String, Object?> _caps = const {};
  var _loading = true;
  String? _trialMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refresh());
    }
  }

  Future<void> _refresh() async {
    final caps = await widget.scheduler.presentationCapabilities();
    if (!mounted) return;
    setState(() {
      _caps = caps;
      _loading = false;
    });
  }

  static String _statusLabel(Object? status) => switch (status) {
        'available' => AppStrings.remindersStatusAvailable,
        'limited' => AppStrings.remindersStatusLimited,
        'disabled' => AppStrings.remindersStatusDisabled,
        'unused' => AppStrings.remindersStatusUnused,
        _ => AppStrings.remindersStatusUnknown,
      };

  Future<void> _openThenRefresh(Future<bool> Function() open) async {
    await open();
    await _refresh();
  }

  Future<void> _showLockscreenGuide() async {
    if (!mounted) return;
    await showInventoryDialog<void>(
      context: context,
      builder: (context) => InventoryDialog(
        title: AppStrings.remindersCapLockscreen,
        body: const Text(AppStrings.remindersCapLockscreenGuide),
        primary: InventoryDialogAction(
          label: AppStrings.confirm,
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Future<void> _startTrial() async {
    await widget.scheduler.startPresentationTrial();
    if (!mounted) return;
    setState(() => _trialMessage = AppStrings.remindersTrialStarted);
    await _refresh();
  }

  Future<void> _startDeferredTrial() async {
    await widget.scheduler.startDeferredPresentationTrial();
    if (!mounted) return;
    setState(() => _trialMessage = AppStrings.remindersTrialDeferredStarted);
    await _refresh();
  }

  Future<void> _stopTrial() async {
    await widget.scheduler.cancelPresentationTrial();
    if (!mounted) return;
    setState(() => _trialMessage = AppStrings.remindersTrialStopped);
    await _refresh();
  }

  static String? _intervention(String statusKey, Object? status) {
    if (status == 'available' || status == 'unused') return null;
    return switch (statusKey) {
      'notificationsStatus' => AppStrings.remindersCapNotificationsOff,
      'exactAlarmStatus' => AppStrings.remindersCapExactOff,
      'backgroundStatus' => AppStrings.remindersCapBackgroundOff,
      'nativeBannerStatus' => AppStrings.remindersCapBannerOff,
      'soundStatus' => AppStrings.remindersCapSoundOff,
      'vibrationStatus' => AppStrings.remindersCapVibrationOff,
      'lockscreenStatus' => AppStrings.remindersCapLockscreenOff,
      'persistentBannerStatus' => AppStrings.remindersCapOverlayOff,
      'dndStatus' => AppStrings.remindersCapDndOff,
      'contextualUsageStatus' => AppStrings.remindersCapUsageOff,
      _ => null,
    };
  }

  Widget _capabilityCard({
    required String title,
    required String benefit,
    required String statusKey,
    List<Widget> actions = const [],
  }) {
    final theme = Theme.of(context);
    final status = _caps[statusKey];
    final essential = ReminderCapabilities.essentialKeys.contains(statusKey);
    final statusColor = essential && ReminderCapabilities.isInsufficient(status)
        ? theme.colorScheme.error
        : theme.colorScheme.primary;
    final intervention = _intervention(statusKey, status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: theme.textTheme.titleSmall),
              ),
              Text(
                _statusLabel(status),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(benefit, style: theme.textTheme.bodySmall),
          if (intervention != null) ...[
            const SizedBox(height: 4),
            Text(intervention, style: theme.textTheme.bodySmall),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }

  Widget _openButton(String label, Future<bool> Function() open) =>
      OutlinedButton(
        onPressed: () => unawaited(_openThenRefresh(open)),
        child: Text(label),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheduler = widget.scheduler;
    final trialActive = _caps['trialActive'] == true;
    return SettingsPageScaffold(
      title: AppStrings.remindersPresentationSection,
      children: [
        Text(
          AppStrings.remindersPresentationHelp,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.remindersDegradedNote,
          style: theme.textTheme.bodySmall,
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('…'),
          )
        else ...[
          const SizedBox(height: 16),
          ReminderNotificationPreview(caps: _caps),
          const SettingsGroupHeader(AppStrings.remindersGroupEssential),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersGroupEssentialHelp,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          _capabilityCard(
            title: AppStrings.remindersCapNotifications,
            benefit: AppStrings.remindersCapNotificationsBenefit,
            statusKey: 'notificationsStatus',
            actions: [
              _openButton(
                AppStrings.remindersOpenSettings,
                scheduler.openNotificationSettings,
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapExact,
            benefit: AppStrings.remindersCapExactBenefit,
            statusKey: 'exactAlarmStatus',
            actions: [
              if (_caps['canScheduleExactAlarms'] != true)
                _openButton(
                  AppStrings.remindersExactEnable,
                  scheduler.openExactAlarmSettings,
                ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapBackground,
            benefit: AppStrings.remindersCapBackgroundBenefit,
            statusKey: 'backgroundStatus',
            actions: [
              _openButton(
                AppStrings.remindersOpenSettings,
                scheduler.openBatterySettings,
              ),
            ],
          ),
          const SettingsGroupHeader(AppStrings.remindersGroupPresentation),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersGroupPresentationHelp,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          _capabilityCard(
            title: AppStrings.remindersCapNativeBanner,
            benefit: AppStrings.remindersCapNativeBannerBenefit,
            statusKey: 'nativeBannerStatus',
            actions: [
              _openButton(
                AppStrings.remindersOpenChannel,
                scheduler.openChannelSettings,
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapSound,
            benefit: AppStrings.remindersCapSoundBenefit,
            statusKey: 'soundStatus',
            actions: [
              _openButton(
                AppStrings.remindersOpenChannel,
                scheduler.openChannelSettings,
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapVibration,
            benefit: AppStrings.remindersCapVibrationBenefit,
            statusKey: 'vibrationStatus',
            actions: [
              _openButton(
                AppStrings.remindersOpenChannel,
                scheduler.openChannelSettings,
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapLockscreen,
            benefit: AppStrings.remindersCapLockscreenBenefit,
            statusKey: 'lockscreenStatus',
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(_showLockscreenGuide()),
                child: const Text(AppStrings.remindersCapLockscreenAction),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapPersistentBanner,
            benefit: AppStrings.remindersCapPersistentBannerBenefit,
            statusKey: 'persistentBannerStatus',
            actions: [
              if (_caps['canDrawOverlays'] != true)
                _openButton(
                  AppStrings.remindersOverlayEnable,
                  scheduler.openOverlaySettings,
                ),
            ],
          ),
          const SettingsGroupHeader(AppStrings.remindersGroupContext),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersGroupContextHelp,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          _capabilityCard(
            title: AppStrings.remindersCapDnd,
            benefit: AppStrings.remindersCapDndBenefit,
            statusKey: 'dndStatus',
            actions: [
              _openButton(
                AppStrings.remindersOpenSettings,
                scheduler.openDndSettings,
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapUsage,
            benefit: AppStrings.remindersCapUsageBenefit,
            statusKey: 'contextualUsageStatus',
            actions: [
              if (_caps['usageAccessGranted'] != true)
                _openButton(
                  AppStrings.remindersUsageEnable,
                  scheduler.openUsageAccessSettings,
                ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            AppStrings.remindersTrialTitle,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersTrialHelp,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersTrialDeferredHelp,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => unawaited(_startTrial()),
                child: const Text(AppStrings.remindersTrialStart),
              ),
              OutlinedButton(
                onPressed: () => unawaited(_startDeferredTrial()),
                child: const Text(AppStrings.remindersTrialDeferred),
              ),
              if (trialActive)
                OutlinedButton(
                  onPressed: () => unawaited(_stopTrial()),
                  child: const Text(AppStrings.remindersTrialStop),
                ),
            ],
          ),
          if (_trialMessage != null) ...[
            const SizedBox(height: 8),
            Text(_trialMessage!, style: theme.textTheme.bodySmall),
          ],
        ],
      ],
    );
  }
}
