import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/backup/backup_contract.dart';
import '../../core/database/inventory_database.dart';
import '../../core/profiles/inventory_profile.dart';
import '../app_strings.dart';
import '../backup_export_controller.dart';
import '../backup_restore_controller.dart';
import '../environment/environment_preferences.dart';
import '../environment/usage_context_selector.dart';
import '../inventory_messages.dart';
import 'settings_page_layout.dart';
import '../inventory_dialog.dart';

/// Export and full replacement of the inventory (SAU-02). Leaving the page is
/// refused while an operation runs: its controllers live with the page.
class BackupSettingsPage extends StatefulWidget {
  const BackupSettingsPage({
    super.key,
    required this.database,
    this.onInventoryRestored,
    this.profile,
  });

  final InventoryDatabase database;
  final Future<void> Function()? onInventoryRestored;

  /// Active profile: the only one saved or replaced (SAU-01, D8).
  final InventoryProfile? profile;

  @override
  State<BackupSettingsPage> createState() => _BackupSettingsPageState();
}

class _BackupSettingsPageState extends State<BackupSettingsPage> {
  late final BackupExportController _export;
  late final BackupRestoreController _restore;

  @override
  void initState() {
    super.initState();
    _export = BackupExportController(
      widget.database,
      fileLabel: widget.profile?.storageValue,
    );
    _restore = BackupRestoreController(widget.database);
  }

  @override
  void dispose() {
    _export.dispose();
    _restore.dispose();
    super.dispose();
  }

  bool get _busy => _export.exporting || _restore.busy;

  /// Usages of a backup made for another orientation than this profile's.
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

  Future<void> _startExport() async {
    if (_busy) return;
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_export, _restore]),
      builder: (context, _) {
        final theme = Theme.of(context);
        // Confirmations stay in the transient bubble; only failures and
        // warnings remain on the page (MSG-01).
        final exportMessage = switch (_export.lastResult?.outcome) {
          BackupExportOutcome.failed ||
          BackupExportOutcome.writtenUnverified => _export.statusMessage,
          _ => null,
        };
        final restoreMessage = switch (_restore.lastResult?.outcome) {
          BackupRestoreOutcome.failed ||
          BackupRestoreOutcome.rejected => _restore.statusMessage,
          _ => null,
        };
        const progress = Padding(
          padding: EdgeInsets.only(top: 16),
          child: Center(child: CircularProgressIndicator()),
        );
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
              if (widget.profile != null) ...[
                Text(
                  AppStrings.backupProfileScope(widget.profile!),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
              ],
              Text(
                AppStrings.saveInventory,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.backupPrivacyMessage,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : () => unawaited(_startExport()),
                child: Text(
                  _export.exporting
                      ? AppStrings.backupExporting
                      : AppStrings.saveInventory,
                ),
              ),
              if (_export.exporting) progress,
              if (exportMessage != null) ...[
                const SizedBox(height: 16),
                Text(exportMessage),
              ],
              const SizedBox(height: 32),
              Text(
                AppStrings.restoreInventory,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.restoreHelp,
                style: theme.textTheme.bodyMedium,
              ),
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
