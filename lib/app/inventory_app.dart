import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/backup/backup_contract.dart';
import '../core/backup/backup_exporter.dart';
import '../core/database/inventory_database.dart';
import '../core/domain/title_orthography.dart';
import '../core/reminders/reminder_scheduler.dart';
import 'appearance/appearance_scope.dart';
import 'appearance/chromatic_harmony.dart';
import 'appearance/inventory_launch_mark.dart';
import 'environment/environment_scope.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'main_navigation_screen.dart';
import 'profiles/profile_controller.dart';
import 'profiles/profile_screens.dart';
import 'profiles/profile_session.dart';

class InventoryApp extends StatefulWidget {
  const InventoryApp({super.key, this.database, this.initialHarmony});

  /// Single fixed Domestique base (smoke tests); profiles otherwise.
  final InventoryDatabase? database;

  /// Launch-cache harmony (SharedPreferences mirror) applied before DB load.
  final ChromaticHarmonyId? initialHarmony;

  @override
  State<InventoryApp> createState() => _InventoryAppState();
}

class _InventoryAppState extends State<InventoryApp> {
  late final ReminderScheduler _scheduler;
  late final ProfileController _profiles;
  late final ResolvedAppearanceColors _launchColors;
  var _launchDone = false;
  var _launchStarted = false;

  @override
  void initState() {
    super.initState();
    _launchColors = ResolvedAppearanceColors.resolve(
      harmonyId: widget.initialHarmony ?? AppearanceDefaults.harmony,
    );
    InventoryColors.applyAppearance(_launchColors);
    _scheduler = ReminderScheduler();
    _profiles = ProfileController(
      scheduler: _scheduler,
      fixedDatabase: widget.database,
    );
    _profiles.addListener(_onProfilesChanged);
    unawaited(_boot());
  }

  Future<void> _boot() async {
    unawaited(BackupExporter.cleanupOrphanTemps());
    // Lexicon load is best-effort: typography-only display remains if it fails.
    await TitleOrthography.instance.ensureLoaded();
    try {
      await _scheduler.initialize();
      unawaited(_scheduler.requestPermissionIfNeeded());
    } on Exception {
      debugPrint('Rappels non initialisés.');
    }
    await _profiles.start();
  }

  void _onProfilesChanged() {
    if (_profiles.phase == ProfilePhase.ready && !_launchStarted) {
      _launchStarted = true;
      unawaited(_startReminders());
    }
    if (mounted) setState(() {});
  }

  /// Once a profile is open: interventions made while Flutter was stopped,
  /// OS projection of every profile, then the launch notification (if any).
  Future<void> _startReminders() async {
    try {
      // V4-RAP-04-C4: apply durable notif interventions before OS rebuild.
      await _scheduler.applyPendingNativeInterventions();
      for (final profile in _profiles.closedProfiles) {
        unawaited(_scheduler.cancelProfile(profile.storageValue));
      }
      unawaited(_scheduler.reconcileAll());
      final pendingKey = await _scheduler
          .consumePendingNotificationReminderId();
      if (pendingKey != null) await _profiles.routeLaunchReminder(pendingKey);
    } on Exception {
      debugPrint('Rappels non rétablis au démarrage.');
    }
    if (!mounted) return;
    setState(() => _launchDone = true);
  }

  Future<void> _onInventoryRestored(ProfileSession session) async {
    // Purge this profile's prior OS schedules then rebuild from its base.
    await _scheduler.cancelProfile(session.id);
    await _scheduler.reconcileProfile(session.id);
    // Re-read Drift harmony and mirror launch cache (V4-UX-03-C4).
    await session.appearance.load();
    await session.environment.load();
    await session.reviseEnvironmentStructure();
    await session.repriseAcquisitions();
  }

  @override
  void dispose() {
    _profiles.removeListener(_onProfilesChanged);
    _profiles.dispose();
    super.dispose();
  }

  String _recoveryMessage(RestorationRecoveryState state) =>
      switch (state.messageKind) {
        RestorationRecoveryMessage.notApplied => AppStrings.recoveryNotApplied,
        RestorationRecoveryMessage.completed => AppStrings.recoveryCompleted,
        RestorationRecoveryMessage.unreliable => AppStrings.recoveryUnreliable,
      };

  MaterialApp _app({
    Key? key,
    required ResolvedAppearanceColors colors,
    required Widget home,
  }) => MaterialApp(
    key: key,
    title: AppStrings.appTitle,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.forHarmony(colors),
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: home,
  );

  Widget _booting(ResolvedAppearanceColors colors) {
    // Native splash is centered on the physical screen. With
    // `setDecorFitsSystemWindows(true)`, the Flutter view can be shorter than
    // the display (navigation bar outside the view, bottom inset unreported).
    return Builder(
      builder: (context) {
        final view = View.of(context);
        final screenH =
            view.display.size.height / view.display.devicePixelRatio;
        final viewH = MediaQuery.sizeOf(context).height;
        final dy = viewH <= 0 ? 0.0 : (screenH - viewH) / 2;
        return ColoredBox(
          color: colors.chrome.dominant,
          child: Center(
            child: Transform.translate(
              offset: Offset(0, dy),
              child: InventoryLaunchMark(colors: colors),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = _profiles.activeSession;
    if (_profiles.phase != ProfilePhase.ready || session == null) {
      return _app(
        colors: _launchColors,
        home: switch (_profiles.phase) {
          ProfilePhase.choosing => ProfileFirstUseScreen(controller: _profiles),
          ProfilePhase.unreadableRegistry ||
          ProfilePhase.failed => ProfileRecoveryScreen(controller: _profiles),
          _ => _booting(_launchColors),
        },
      );
    }
    final profile = session.profile;
    return AppearanceScope(
      controller: session.appearance,
      child: EnvironmentScope(
        controller: session.environment,
        child: ListenableBuilder(
          listenable: session.appearance,
          builder: (context, _) {
            final colors = session.appearance.colors;
            final recovery = _profiles.recovery;
            return _app(
              // One navigation state per session: switching profile
              // rebuilds every route of the new profile from its base.
              key: ValueKey(profile),
              colors: colors,
              home: !_launchDone
                  ? _booting(colors)
                  : recovery != null
                  ? _RecoveryScreen(
                      background: colors.chrome.neutralSurface,
                      message: _recoveryMessage(recovery),
                      blocking: _profiles.recoveryBlocking,
                      busy: _profiles.busy,
                      onRetry: () => unawaited(_profiles.reinspectRecovery()),
                      onAcknowledge: () =>
                          unawaited(_profiles.acknowledgeRecovery()),
                    )
                  : MainNavigationScreen(
                      engine: session.engine,
                      database: session.database,
                      reminderScheduler: _scheduler,
                      profiles: _profiles,
                      onInventoryRestored: () => _onInventoryRestored(session),
                      initialReminderId: _profiles.takePendingReminderId(
                        profile,
                      ),
                      initialMessage: _profiles.takePendingMessage(profile),
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _RecoveryScreen extends StatelessWidget {
  const _RecoveryScreen({
    required this.background,
    required this.message,
    required this.blocking,
    required this.busy,
    required this.onRetry,
    required this.onAcknowledge,
  });

  final Color background;
  final String message;
  final bool blocking;
  final bool busy;
  final VoidCallback onRetry;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy ? null : (blocking ? onRetry : onAcknowledge),
                  child: Text(
                    blocking
                        ? AppStrings.retry
                        : AppStrings.recoveryAcknowledge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
