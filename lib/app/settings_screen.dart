import 'dart:async';

import 'package:flutter/material.dart';

import '../core/backup/backup_contract.dart';
import '../core/database/inventory_database.dart';
import '../core/domain/inventory_engine.dart';
import '../core/reminders/reminder_scheduler.dart';
import 'about_screen.dart';
import 'appearance/appearance_scope.dart';
import 'appearance/chromatic_harmony.dart';
import 'appearance/harmony_chrome.dart';
import 'app_strings.dart';
import 'backup_export_controller.dart';
import 'backup_restore_controller.dart';
import 'help_screen.dart';
import 'inventory_messages.dart';
import 'inventory_thumb_layout.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.database,
    this.engine,
    this.reminderScheduler,
    this.onInventoryRestored,
  });

  final InventoryDatabase database;
  final InventoryEngine? engine;
  final ReminderScheduler? reminderScheduler;
  final Future<void> Function()? onInventoryRestored;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final BackupExportController _export;
  late final BackupRestoreController _restore;

  @override
  void initState() {
    super.initState();
    _export = BackupExportController(widget.database);
    _restore = BackupRestoreController(widget.database);
  }

  @override
  void dispose() {
    _export.dispose();
    _restore.dispose();
    super.dispose();
  }

  bool get _busy => _export.exporting || _restore.busy;

  Future<void> _startExport() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        var answered = false;
        void answer(bool value) {
          if (answered) return;
          answered = true;
          Navigator.pop(context, value);
        }

        return AlertDialog(
          title: const Text(AppStrings.backupPrivacyTitle),
          content: const SingleChildScrollView(
            child: Text(AppStrings.backupPrivacyMessage),
          ),
          actions: [
            TextButton(
              onPressed: () => answer(false),
              child: const Text(AppStrings.cancel),
            ),
            FilledButton(
              onPressed: () => answer(true),
              child: const Text(AppStrings.backupContinue),
            ),
          ],
        );
      },
    );
    if (!mounted || confirmed != true) return;
    await _export.export();
    if (!mounted) return;
    final message = _export.statusMessage;
    if (message != null) showInventoryMessage(context, message);
  }

  Future<void> _startRestore() async {
    if (_busy) return;
    final result = await _restore.restore(
      confirm: (summary) async {
        if (!mounted) return false;
        var answered = false;
        void answer(BuildContext dialogContext, bool value) {
          if (answered) return;
          answered = true;
          Navigator.pop(dialogContext, value);
        }

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(AppStrings.restoreConfirmTitle),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(AppStrings.restoreConfirmLead),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.restoreSummary(
                      createdAtUtc: summary.createdAtUtc,
                      nodeCount: summary.nodeCount,
                      withdrawnCount: summary.withdrawnCount,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => answer(context, false),
                child: const Text(AppStrings.cancel),
              ),
              FilledButton(
                onPressed: () => answer(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                child: const Text(AppStrings.restoreConfirmAction),
              ),
            ],
          ),
        );
        return confirmed == true;
      },
    );
    if (!mounted) return;
    if (result.outcome == BackupRestoreOutcome.success) {
      await widget.onInventoryRestored?.call();
    }
    if (!mounted) return;
    final message = _restore.statusMessage;
    if (message != null) showInventoryMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_export, _restore]),
      builder: (context, _) {
        final exportMessage = _export.statusMessage;
        final restoreMessage = _restore.statusMessage;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.settings)),
          body: SafeArea(
            child: InventoryThumbBody(
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: _busy ? null : () => unawaited(_startExport()),
                    child: Text(
                      _export.exporting
                          ? AppStrings.backupExporting
                          : AppStrings.saveInventory,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed:
                        _busy ? null : () => unawaited(_startRestore()),
                    child: Text(
                      _restore.busy
                          ? (_restore.pendingSummary == null
                                ? AppStrings.restoreValidating
                                : AppStrings.restoreApplying)
                          : AppStrings.restoreInventory,
                    ),
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (restoreMessage != null &&
                      (_restore.lastResult?.outcome ==
                              BackupRestoreOutcome.failed ||
                          _restore.lastResult?.outcome ==
                              BackupRestoreOutcome.rejected))
                    TextButton(
                      onPressed:
                          _busy ? null : () => unawaited(_startRestore()),
                      child: const Text(AppStrings.restoreRetry),
                    ),
                ],
              ),
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.help_outline),
                  title: const Text(AppStrings.help),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(builder: (_) => const HelpScreen()),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: const Text(AppStrings.about),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(builder: (_) => const AboutScreen()),
                    );
                  },
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 16),
                const _AppearanceSettingsSection(),
                if (widget.reminderScheduler != null) ...[
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 16),
                  _RemindersPresentationSection(
                    scheduler: widget.reminderScheduler!,
                  ),
                ],
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  AppStrings.saveInventory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.backupPrivacyMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (exportMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(exportMessage),
                ],
                const SizedBox(height: 24),
                Text(
                  AppStrings.restoreInventory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.restoreHelp,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (restoreMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    restoreMessage,
                    style: TextStyle(
                      color: switch (_restore.lastResult?.outcome) {
                        BackupRestoreOutcome.failed ||
                        BackupRestoreOutcome.rejected =>
                          Theme.of(context).colorScheme.error,
                        _ => Theme.of(context).colorScheme.primary,
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RemindersPresentationSection extends StatefulWidget {
  const _RemindersPresentationSection({required this.scheduler});

  final ReminderScheduler scheduler;

  @override
  State<_RemindersPresentationSection> createState() =>
      _RemindersPresentationSectionState();
}

class _RemindersPresentationSectionState
    extends State<_RemindersPresentationSection>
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
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppStrings.remindersCapLockscreen),
          content: const SingleChildScrollView(
            child: Text(AppStrings.remindersCapLockscreenGuide),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.confirm),
            ),
          ],
        );
      },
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

  Widget _capabilityCard({
    required String title,
    required String benefit,
    required Object? status,
    List<Widget> actions = const [],
  }) {
    final theme = Theme.of(context);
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
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(benefit, style: theme.textTheme.bodySmall),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trialActive = _caps['trialActive'] == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.remindersPresentationSection,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.remindersPresentationHelp,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.remindersDegradedNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Text('…')
        else ...[
          _capabilityCard(
            title: AppStrings.remindersCapNotifications,
            benefit: AppStrings.remindersCapNotificationsBenefit,
            status: _caps['notificationsStatus'],
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(
                  _openThenRefresh(widget.scheduler.openNotificationSettings),
                ),
                child: const Text(AppStrings.remindersOpenSettings),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapNativeBanner,
            benefit: AppStrings.remindersCapNativeBannerBenefit,
            status: _caps['nativeBannerStatus'],
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(
                  _openThenRefresh(widget.scheduler.openChannelSettings),
                ),
                child: const Text(AppStrings.remindersOpenChannel),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapSound,
            benefit: AppStrings.remindersCapSoundBenefit,
            status: _caps['soundStatus'],
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(
                  _openThenRefresh(widget.scheduler.openChannelSettings),
                ),
                child: const Text(AppStrings.remindersOpenChannel),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapVibration,
            benefit: AppStrings.remindersCapVibrationBenefit,
            status: _caps['vibrationStatus'],
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(
                  _openThenRefresh(widget.scheduler.openChannelSettings),
                ),
                child: const Text(AppStrings.remindersOpenChannel),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapLockscreen,
            benefit: AppStrings.remindersCapLockscreenBenefit,
            status: _caps['lockscreenStatus'],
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
            status: _caps['persistentBannerStatus'],
            actions: [
              if (_caps['canDrawOverlays'] != true)
                OutlinedButton(
                  onPressed: () => unawaited(
                    _openThenRefresh(widget.scheduler.openOverlaySettings),
                  ),
                  child: const Text(AppStrings.remindersOverlayEnable),
                ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapBackground,
            benefit: AppStrings.remindersCapBackgroundBenefit,
            status: _caps['backgroundStatus'],
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(
                  _openThenRefresh(widget.scheduler.openBatterySettings),
                ),
                child: const Text(AppStrings.remindersOpenSettings),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapDnd,
            benefit: AppStrings.remindersCapDndBenefit,
            status: _caps['dndStatus'],
            actions: [
              OutlinedButton(
                onPressed: () => unawaited(
                  _openThenRefresh(widget.scheduler.openDndSettings),
                ),
                child: const Text(AppStrings.remindersOpenSettings),
              ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapExact,
            benefit: AppStrings.remindersCapExactBenefit,
            status: _caps['exactAlarmStatus'],
            actions: [
              if (_caps['canScheduleExactAlarms'] != true)
                OutlinedButton(
                  onPressed: () => unawaited(
                    _openThenRefresh(widget.scheduler.openExactAlarmSettings),
                  ),
                  child: const Text(AppStrings.remindersExactEnable),
                ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapUsage,
            benefit: AppStrings.remindersCapUsageBenefit,
            status: _caps['contextualUsageStatus'],
            actions: [
              if (_caps['usageAccessGranted'] != true)
                OutlinedButton(
                  onPressed: () => unawaited(
                    _openThenRefresh(widget.scheduler.openUsageAccessSettings),
                  ),
                  child: const Text(AppStrings.remindersUsageEnable),
                ),
            ],
          ),
          _capabilityCard(
            title: AppStrings.remindersCapFsi,
            benefit: AppStrings.remindersCapFsiBenefit,
            status: _caps['fullScreenAlertStatus'],
          ),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            AppStrings.remindersTrialTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersTrialHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.remindersTrialDeferredHelp,
            style: Theme.of(context).textTheme.bodySmall,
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
            Text(
              _trialMessage!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ],
    );
  }
}

class _AppearanceSettingsSection extends StatelessWidget {
  const _AppearanceSettingsSection();

  static String _familyLabel(ChromaticHarmonyFamily family) => switch (family) {
    ChromaticHarmonyFamily.musicales => AppStrings.harmonyFamilyMusicales,
    ChromaticHarmonyFamily.matieres => AppStrings.harmonyFamilyMatieres,
    ChromaticHarmonyFamily.nocturnes => AppStrings.harmonyFamilyNocturnes,
    ChromaticHarmonyFamily.elegance => AppStrings.harmonyFamilyElegance,
  };

  static String _harmonyLabel(ChromaticHarmonyId id) => switch (id) {
    ChromaticHarmonyId.jazz => AppStrings.harmonyJazz,
    ChromaticHarmonyId.funk => AppStrings.harmonyFunk,
    ChromaticHarmonyId.swing => AppStrings.harmonySwing,
    ChromaticHarmonyId.classique => AppStrings.harmonyClassique,
    ChromaticHarmonyId.mineral => AppStrings.harmonyMineral,
    ChromaticHarmonyId.graphite => AppStrings.harmonyGraphite,
    ChromaticHarmonyId.pigmentsNaturels => AppStrings.harmonyPigmentsNaturels,
    ChromaticHarmonyId.encreEtPapier => AppStrings.harmonyEncreEtPapier,
    ChromaticHarmonyId.titane => AppStrings.harmonyTitane,
    ChromaticHarmonyId.porcelaine => AppStrings.harmonyPorcelaine,
    ChromaticHarmonyId.obsidienne => AppStrings.harmonyObsidienne,
    ChromaticHarmonyId.nocturne => AppStrings.harmonyNocturne,
    ChromaticHarmonyId.eclipse => AppStrings.harmonyEclipse,
    ChromaticHarmonyId.midnightJazz => AppStrings.harmonyMidnightJazz,
    ChromaticHarmonyId.foretNocturne => AppStrings.harmonyForetNocturne,
    ChromaticHarmonyId.ambre => AppStrings.harmonyAmbre,
    ChromaticHarmonyId.rosePoudre => AppStrings.harmonyRosePoudre,
    ChromaticHarmonyId.amethyste => AppStrings.harmonyAmethyste,
    ChromaticHarmonyId.pivoine => AppStrings.harmonyPivoine,
    ChromaticHarmonyId.lavande => AppStrings.harmonyLavande,
    ChromaticHarmonyId.velours => AppStrings.harmonyVelours,
  };

  @override
  Widget build(BuildContext context) {
    final appearance = AppearanceScope.of(context);
    return AnimatedBuilder(
      animation: appearance,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.appearanceSection,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.chromaticHarmony,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            for (final family in ChromaticHarmonyFamily.values) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: Text(
                  _familyLabel(family),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              for (final harmony in ChromaticHarmonies.inFamily(family))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _HarmonyPreviewTile(
                    harmony: harmony,
                    label: _harmonyLabel(harmony.id),
                    selected: appearance.harmony == harmony.id,
                    onTap: () => unawaited(appearance.setHarmony(harmony.id)),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

/// Compact chromatic preview generated from the live palette (V4-UX-03-C3).
class _HarmonyPreviewTile extends StatelessWidget {
  const _HarmonyPreviewTile({
    required this.harmony,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ChromaticHarmony harmony;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chrome = HarmonyChromePalettes.forId(harmony.id);
    final border = selected
        ? Border.all(color: chrome.dominant, width: 2)
        : Border.all(color: Theme.of(context).dividerColor);
    return Material(
      color: chrome.neutralSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: border,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              _HarmonySwatches(harmony: harmony, chrome: chrome),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: chrome.bodyText,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: chrome.dominant, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _HarmonySwatches extends StatelessWidget {
  const _HarmonySwatches({required this.harmony, required this.chrome});

  final ChromaticHarmony harmony;
  final HarmonyChromePalette chrome;

  @override
  Widget build(BuildContext context) {
    final colors = [
      chrome.dominant,
      harmony.surfaces.master,
      harmony.surfaces.materialContext,
      harmony.surfaces.materialContainer,
    ];
    return SizedBox(
      width: 72,
      height: 28,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Row(
          children: [
            for (final color in colors)
              Expanded(child: ColoredBox(color: color)),
          ],
        ),
      ),
    );
  }
}
