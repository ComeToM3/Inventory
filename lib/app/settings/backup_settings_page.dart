import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/backup/backup_contract.dart';
import '../../core/database/inventory_database.dart';
import '../../core/profiles/inventory_profile.dart';
import '../app_strings.dart';
import '../backup_assist_service.dart';
import '../backup_protection_store.dart';
import '../backup_restore_controller.dart';
import '../environment/environment_preferences.dart';
import '../environment/usage_context_selector.dart';
import '../inventory_dialog.dart';
import '../inventory_messages.dart';
import '../profiles/profile_controller.dart';
import 'settings_page_layout.dart';

/// Assisted backup and restoration (SAU-02). Leaving the page is refused
/// while an operation runs: its controllers live with the page.
class BackupSettingsPage extends StatefulWidget {
  const BackupSettingsPage({
    super.key,
    required this.database,
    this.onInventoryRestored,
    this.profile,
    this.profiles,
  });

  final InventoryDatabase database;
  final Future<void> Function()? onInventoryRestored;

  /// Active profile: restoration replaces this profile only (SAU-01, D8).
  final InventoryProfile? profile;

  /// Existing profiles, when the application runs with the two inventories.
  final ProfileController? profiles;

  @override
  State<BackupSettingsPage> createState() => _BackupSettingsPageState();
}

class _BackupSettingsPageState extends State<BackupSettingsPage> {
  late final BackupAssistService _assist;
  late final BackupRestoreController _restore;
  var _busyExport = false;
  var _loading = true;
  List<BackupProfileStatus> _statuses = const [];
  BackupFolderView? _folder;
  List<String> _files = const [];
  String? _exportMessage;
  String? _folderMessage;

  @override
  void initState() {
    super.initState();
    _assist = BackupAssistService();
    _restore = BackupRestoreController(widget.database);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _restore.dispose();
    super.dispose();
  }

  bool get _busy => _busyExport || _restore.busy;

  Future<void> _refresh() async {
    var targets = const <BackupProfileTarget>[];
    try {
      targets = await _assist.existingTargets(
        activeDatabase: widget.database,
        profiles: widget.profiles,
        activeProfile: widget.profile,
      );
      final statuses = await _assist.evaluate(targets);
      final folder = await _assist.folders.current();
      var files = const <String>[];
      if (folder != null && await _assist.folders.accessible(folder)) {
        try {
          files = await _assist.folders.names(folder);
        } on Exception {
          files = const [];
        }
      }
      if (!mounted) return;
      setState(() {
        _statuses = statuses;
        _folder = folder == null
            ? null
            : BackupFolderView(
                label: folder.label,
                onDevice: folder.onDevice,
                accessible: true,
                folder: folder,
              );
        _files = [
          for (final name in files)
            if (name.toLowerCase().endsWith('.invbackup')) name,
        ];
        _loading = false;
      });
      if (folder != null && !await _assist.folders.accessible(folder)) {
        if (!mounted) return;
        setState(() {
          _folder = BackupFolderView(
            label: folder.label,
            onDevice: folder.onDevice,
            accessible: false,
            folder: folder,
          );
          _folderMessage = AppStrings.backupFolderUnavailable;
        });
      }
    } on Exception {
      if (mounted) setState(() => _loading = false);
    } finally {
      await _assist.release(targets);
    }
  }

  String? _otherUsage(BackupRestoreSummary summary) {
    final profile = widget.profile;
    final raw = summary.environmentContexts;
    if (profile == null || raw == null) return null;
    final usages = [
      for (final usage in EnvironmentPreferences.parse(raw))
        if (usage.proposed) usage,
    ];
    if (usages.isEmpty || usages.contains(profile.usageContext)) return null;
    return usages.map(usageContextLabel).join(', ');
  }

  Future<bool> _confirmPrivacy() async {
    final confirmed = await showInventoryDialog<bool>(
      context: context,
      builder: (context) {
        var answered = false;
        void answer(bool value) {
          if (answered) return;
          answered = true;
          Navigator.pop(context, value);
        }

        return InventoryDialog(
          title: AppStrings.backupPrivacyTitle,
          body: const Text(AppStrings.backupPrivacyMessage),
          secondary: InventoryDialogAction(
            label: AppStrings.cancel,
            onPressed: () => answer(false),
          ),
          primary: InventoryDialogAction(
            label: AppStrings.backupContinue,
            onPressed: () => answer(true),
          ),
        );
      },
    );
    return mounted && confirmed == true;
  }

  Future<void> _save({InventoryProfile? only}) async {
    if (_busy) return;
    if (!await _confirmPrivacy()) return;
    setState(() {
      _busyExport = true;
      _exportMessage = null;
    });
    var targets = const <BackupProfileTarget>[];
    try {
      targets = await _assist.existingTargets(
        activeDatabase: widget.database,
        profiles: widget.profiles,
        activeProfile: widget.profile,
      );
      final selected = [
        for (final target in targets)
          if (only == null || target.profile == only || target.profile == null)
            target,
      ];
      var folder = await _assist.ensureFolder(chooseIfMissing: true);
      if (folder != null && !await _assist.folders.accessible(folder)) {
        folder = await _assist.folders.choose();
      }
      final outcomes = <BackupProfileOutcome>[];
      if (folder != null && await _assist.folders.accessible(folder)) {
        for (final target in selected) {
          outcomes.add(
            await _assist.saveToFolder(target: target, folder: folder),
          );
        }
      } else if (selected.length == 1) {
        outcomes.add(await _assist.saveWithPicker(target: selected.single));
      } else {
        if (!mounted) return;
        setState(() {
          _busyExport = false;
          _exportMessage = AppStrings.backupCancelled;
        });
        return;
      }
      if (!mounted) return;
      final message = _batchMessage(outcomes);
      setState(() {
        _busyExport = false;
        _exportMessage = _persistentExport(outcomes) ? message : null;
      });
      if (message != null) showInventoryMessage(context, message);
      await _refresh();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _busyExport = false;
        _exportMessage = AppStrings.backupFailed;
      });
    } finally {
      await _assist.release(targets);
      if (mounted && _busyExport) setState(() => _busyExport = false);
    }
  }

  String? _batchMessage(List<BackupProfileOutcome> outcomes) {
    if (outcomes.isEmpty) return AppStrings.backupCancelled;
    if (outcomes.length == 1) {
      return switch (outcomes.single.result.outcome) {
        BackupExportOutcome.verified => AppStrings.backupVerified,
        BackupExportOutcome.writtenUnverified =>
          AppStrings.backupWrittenUnverified,
        BackupExportOutcome.failed => AppStrings.backupFailed,
        BackupExportOutcome.cancelled => AppStrings.backupCancelled,
      };
    }
    return [
      for (final outcome in outcomes)
        AppStrings.backupProfileResult(
          outcome.label,
          switch (outcome.result.outcome) {
            BackupExportOutcome.verified => AppStrings.backupOutcomeVerified,
            BackupExportOutcome.writtenUnverified =>
              AppStrings.backupOutcomeUnverified,
            BackupExportOutcome.failed => AppStrings.backupOutcomeFailed,
            BackupExportOutcome.cancelled => AppStrings.backupOutcomeCancelled,
          },
        ),
    ].join(' · ');
  }

  bool _persistentExport(List<BackupProfileOutcome> outcomes) => outcomes.any(
    (outcome) =>
        outcome.result.outcome == BackupExportOutcome.failed ||
        outcome.result.outcome == BackupExportOutcome.writtenUnverified,
  );

  Future<void> _chooseFolder() async {
    if (_busy) return;
    final folder = await _assist.folders.choose();
    if (!mounted) return;
    if (folder == null) return;
    setState(() => _folderMessage = null);
    await _refresh();
  }

  Future<void> _openFolder() async {
    final folder = _folder?.folder;
    if (folder == null) return;
    final opened = await _assist.folders.open(folder);
    if (!mounted) return;
    if (!opened) {
      showInventoryMessage(context, AppStrings.backupFolderOpenFailed);
    }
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

        final confirmed = await showInventoryDialog<bool>(
          context: context,
          builder: (context) => InventoryDialog(
            title: AppStrings.restoreConfirmTitle,
            destructive: true,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(AppStrings.restoreConfirmLead),
                if (widget.profile != null) ...[
                  const SizedBox(height: 10),
                  Text(AppStrings.restoreTargetProfile(widget.profile!)),
                ],
                if (_otherUsage(summary) case final usages?) ...[
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.restoreOtherUsage(usages),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  AppStrings.restoreSummary(
                    createdAtUtc: summary.createdAtUtc,
                    nodeCount: summary.nodeCount,
                    withdrawnCount: summary.withdrawnCount,
                  ),
                ),
              ],
            ),
            secondary: InventoryDialogAction(
              label: AppStrings.cancel,
              onPressed: () => answer(context, false),
            ),
            primary: InventoryDialogAction(
              label: AppStrings.restoreConfirmAction,
              onPressed: () => answer(context, true),
            ),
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

  String _statusLines(BackupProfileStatus status) {
    final protection = status.protection;
    final record = protection.record;
    final lines = <String>[
      '${status.target.label} — ${AppStrings.backupKindLabel(protection.kind.name)}',
    ];
    if (record != null) {
      final local = record.savedAt.toLocal();
      String two(int value) => value.toString().padLeft(2, '0');
      lines.add(
        AppStrings.backupLastSaved(
          '${local.year}-${two(local.month)}-${two(local.day)}',
        ),
      );
      if (protection.fileAvailable) {
        lines.add(
          AppStrings.backupFileReady(
            record.displayName,
            onDevice: record.onDevice,
          ),
        );
      } else {
        lines.add(AppStrings.backupFileMissing(record.displayName));
      }
    } else {
      lines.add(AppStrings.backupNoFile);
    }
    if (protection.needsBackup) {
      lines.add(AppStrings.backupNeedsRefresh);
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _restore,
      builder: (context, _) {
        final theme = Theme.of(context);
        final restoreMessage = switch (_restore.lastResult?.outcome) {
          BackupRestoreOutcome.failed ||
          BackupRestoreOutcome.rejected => _restore.statusMessage,
          _ => null,
        };
        const progress = Padding(
          padding: EdgeInsets.only(top: 16),
          child: Center(child: CircularProgressIndicator()),
        );
        final created = widget.profiles?.createdProfiles ?? const {};
        return PopScope(
          canPop: !_busy,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              showInventoryMessage(
                context,
                AppStrings.backupOperationInProgress,
              );
            }
          },
          child: SettingsPageScaffold(
            title: AppStrings.backupSection,
            children: [
              Text(
                AppStrings.backupProtectionTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.backupPrivacyMessage,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              if (_loading)
                progress
              else
                for (final status in _statuses) ...[
                  Text(_statusLines(status), style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                ],
              FilledButton(
                onPressed: _busy ? null : () => unawaited(_save()),
                child: Text(
                  _busyExport
                      ? AppStrings.backupExporting
                      : (created.length > 1
                            ? AppStrings.saveAllProfiles
                            : AppStrings.saveInventory),
                ),
              ),
              if (created.length > 1) ...[
                const SizedBox(height: 8),
                for (final profile in InventoryProfile.values)
                  if (created.contains(profile))
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => unawaited(_save(only: profile)),
                      child: Text(AppStrings.saveProfile(profile)),
                    ),
              ],
              if (_busyExport) progress,
              if (_exportMessage != null) ...[
                const SizedBox(height: 16),
                Text(_exportMessage!),
              ],
              const SizedBox(height: 32),
              Text(
                AppStrings.backupLocationTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _folder == null
                    ? AppStrings.backupFolderMissing
                    : _folder!.label,
                style: theme.textTheme.bodyMedium,
              ),
              if (_folder != null) ...[
                const SizedBox(height: 8),
                Text(
                  _folder!.onDevice
                      ? AppStrings.backupFolderOnDevice
                      : AppStrings.backupFolderExternal,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (_folderMessage != null) ...[
                const SizedBox(height: 8),
                Text(_folderMessage!),
              ],
              if (_files.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final name in _files) Text(name),
              ],
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: _busy ? null : () => unawaited(_chooseFolder()),
                child: Text(
                  _folder == null
                      ? AppStrings.backupChooseFolder
                      : AppStrings.backupChangeFolder,
                ),
              ),
              if (_folder != null && _folder!.accessible)
                TextButton(
                  onPressed: _busy ? null : () => unawaited(_openFolder()),
                  child: const Text(AppStrings.backupOpenFolder),
                ),
              const SizedBox(height: 32),
              Text(
                AppStrings.restoreInventory,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (widget.profile != null) ...[
                Text(
                  AppStrings.backupProfileScope(widget.profile!),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
              ],
              Text(AppStrings.restoreHelp, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: _busy ? null : () => unawaited(_startRestore()),
                child: Text(
                  _restore.busy
                      ? (_restore.pendingSummary == null
                            ? AppStrings.restoreValidating
                            : AppStrings.restoreApplying)
                      : AppStrings.restoreInventory,
                ),
              ),
              if (_restore.busy) progress,
              if (restoreMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  restoreMessage,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                TextButton(
                  onPressed: _busy ? null : () => unawaited(_startRestore()),
                  child: const Text(AppStrings.restoreRetry),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class BackupFolderView {
  const BackupFolderView({
    required this.label,
    required this.onDevice,
    required this.accessible,
    required this.folder,
  });

  final String label;
  final bool onDevice;
  final bool accessible;
  final BackupFolder folder;
}
