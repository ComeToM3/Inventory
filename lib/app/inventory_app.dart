import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/backup/backup_contract.dart';
import '../core/backup/backup_exporter.dart';
import '../core/backup/restoration_recovery.dart';
import '../core/database/inventory_database.dart';
import '../core/domain/inventory_engine.dart';
import '../core/domain/title_orthography.dart';
import '../core/reminders/reminder_scheduler.dart';
import 'appearance/appearance_preferences.dart';
import 'appearance/appearance_scope.dart';
import 'appearance/chromatic_harmony.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'main_navigation_screen.dart';

class InventoryApp extends StatefulWidget {
  const InventoryApp({
    super.key,
    required this.database,
    this.initialHarmony,
  });

  final InventoryDatabase database;

  /// Launch-cache harmony (SharedPreferences mirror) applied before DB load.
  final ChromaticHarmonyId? initialHarmony;

  @override
  State<InventoryApp> createState() => _InventoryAppState();
}

class _InventoryAppState extends State<InventoryApp> {
  late final InventoryDatabase _database;
  late final ReminderScheduler _scheduler;
  late final AppearancePreferences _appearance;
  late InventoryEngine _engine;
  RestorationRecoveryState? _recovery;
  bool _recoveryBlocking = false;
  bool _booting = true;
  String? _pendingReminderId;

  @override
  void initState() {
    super.initState();
    _database = widget.database;
    _appearance = AppearancePreferences(
      _database,
      cachedHarmony: widget.initialHarmony,
    );
    _scheduler = ReminderScheduler();
    _engine = InventoryEngine(
      _database,
      onReminderSchedule: _scheduler.handle,
    );
    _scheduler.attachEngine(_engine);
    unawaited(_boot());
  }

  Future<void> _boot() async {
    unawaited(BackupExporter.cleanupOrphanTemps());
    // Lexicon load is best-effort: typography-only display remains if it fails.
    await TitleOrthography.instance.ensureLoaded();
    try {
      await _appearance.load();
      await _scheduler.initialize();
      unawaited(_scheduler.requestPermissionIfNeeded());
      // V4-RAP-04-C4: apply durable notif interventions before OS rebuild.
      await _scheduler.applyPendingNativeInterventions();
      unawaited(_scheduler.reconcileAll());
      final pendingReminder =
          await _scheduler.consumePendingNotificationReminderId();
      final recovery = await RestorationRecovery(_database).inspect();
      if (!mounted) return;
      setState(() {
        _pendingReminderId = pendingReminder;
        _recovery = recovery;
        _recoveryBlocking =
            recovery?.messageKind == RestorationRecoveryMessage.unreliable;
        _booting = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _recovery = const RestorationRecoveryState(
          status: RestorationJournalStatus.pending,
          operationId: 'unknown',
          messageKind: RestorationRecoveryMessage.unreliable,
        );
        _recoveryBlocking = true;
        _booting = false;
      });
    }
  }

  Future<void> _acknowledgeRecovery() async {
    final recovery = _recovery;
    if (recovery == null) return;
    if (recovery.messageKind == RestorationRecoveryMessage.unreliable) {
      return;
    }
    await RestorationRecovery(_database).acknowledge(recovery);
    if (!mounted) return;
    setState(() => _recovery = null);
  }

  Future<void> _retryBoot() async {
    if (_booting) return;
    setState(() {
      _booting = true;
      _recovery = null;
      _recoveryBlocking = false;
    });
    await _boot();
  }

  Future<void> _onInventoryRestored() async {
    // Purge prior OS schedules then rebuild from restored SQLite truth.
    await _scheduler.cancelAll();
    await _scheduler.reconcileAll();
    // Re-read Drift harmony and mirror launch cache (V4-UX-03-C4).
    await _appearance.load();
  }

  @override
  void dispose() {
    _appearance.dispose();
    unawaited(_closeDatabase());
    super.dispose();
  }

  Future<void> _closeDatabase() async {
    try {
      await _database.close();
    } on Exception {
      debugPrint('Impossible de fermer la base locale.');
    }
  }

  String _recoveryMessage(RestorationRecoveryState state) =>
      switch (state.messageKind) {
        RestorationRecoveryMessage.notApplied => AppStrings.recoveryNotApplied,
        RestorationRecoveryMessage.completed => AppStrings.recoveryCompleted,
        RestorationRecoveryMessage.unreliable => AppStrings.recoveryUnreliable,
      };

  @override
  Widget build(BuildContext context) {
    return AppearanceScope(
      controller: _appearance,
      child: ListenableBuilder(
        listenable: _appearance,
        builder: (context, _) {
          return MaterialApp(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.forHarmony(_appearance.colors),
            locale: const Locale('fr'),
            supportedLocales: const [Locale('fr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: _booting
                ? Scaffold(
                    backgroundColor: _appearance.colors.chrome.dominant,
                    body: Center(
                      child: CircularProgressIndicator(
                        color: _appearance.colors.chrome.onDominant,
                      ),
                    ),
                  )
                : _recovery != null
                ? Scaffold(
                    backgroundColor: _appearance.colors.chrome.neutralSurface,
                    body: SafeArea(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _recoveryMessage(_recovery!),
                                textAlign: TextAlign.center,
                              ),
                              if (_recoveryBlocking) ...[
                                const SizedBox(height: 24),
                                FilledButton(
                                  onPressed: () => unawaited(_retryBoot()),
                                  child: const Text(AppStrings.retry),
                                ),
                              ] else ...[
                                const SizedBox(height: 24),
                                FilledButton(
                                  onPressed: () =>
                                      unawaited(_acknowledgeRecovery()),
                                  child: const Text(
                                    AppStrings.recoveryAcknowledge,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : MainNavigationScreen(
                    engine: _engine,
                    database: _database,
                    reminderScheduler: _scheduler,
                    onInventoryRestored: _onInventoryRestored,
                    initialReminderId: _pendingReminderId,
                  ),
          );
        },
      ),
    );
  }
}
