import 'dart:async';

import 'package:flutter/material.dart';

import '../core/backup/backup_protection.dart';
import '../core/database/inventory_database.dart';
import '../core/domain/inventory_engine.dart';
import '../core/reminders/reminder_scheduler.dart';
import 'about_screen.dart';
import 'app_strings.dart';
import 'appearance/appearance_scope.dart';
import 'appearance/chromatic_harmony.dart';
import 'backup_assist_service.dart';
import 'help_screen.dart';
import 'inventory_messages.dart';
import 'profiles/profile_controller.dart';
import 'settings/appearance_settings_page.dart';
import 'settings/backup_settings_page.dart';
import 'settings/profile_settings_page.dart';
import 'settings/reminders_settings_page.dart';
import 'settings/settings_page_layout.dart';

/// Paramètres home (PAR-01): one row per page with a short state summary.
/// Groups are visual separations only; every change happens in a page.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.database,
    this.engine,
    this.reminderScheduler,
    this.onInventoryRestored,
    this.profiles,
  });

  final InventoryDatabase database;
  final InventoryEngine? engine;
  final ReminderScheduler? reminderScheduler;
  final Future<void> Function()? onInventoryRestored;

  /// Two independent profiles (ENV-01); null for a single base (tests).
  final ProfileController? profiles;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  var _pendingCount = 0;
  String? _remindersSummary;
  var _remindersEssentialMissing = false;
  String? _backupSummary;
  var _backupNeedsAttention = false;
  var _inviteShown = false;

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
    if (state == AppLifecycleState.resumed) unawaited(_refresh());
  }

  Future<void> _refresh() async {
    await Future.wait([_loadPending(), _loadReminders(), _loadBackup()]);
  }

  Future<void> _loadBackup() async {
    final assist = BackupAssistService();
    List<BackupProfileTarget> targets = const [];
    try {
      targets = await assist.existingTargets(
        activeDatabase: widget.database,
        profiles: widget.profiles,
        activeProfile: widget.profiles?.active,
      );
      final statuses = await assist.evaluate(targets);
      if (!mounted) return;
      setState(() {
        _backupSummary = _summaryOf(statuses);
        _backupNeedsAttention = statuses.any(
          (status) => status.protection.needsBackup,
        );
      });
      if (!_inviteShown) {
        final relevant = await _inviteRelevant(statuses);
        if (!relevant) return;
        final message = await assist.invitation(statuses);
        if (!mounted || message == null) return;
        _inviteShown = true;
        showInventoryMessage(context, message);
      }
    } on Exception {
      // Informative only.
    } finally {
      await assist.release(targets);
    }
  }

  Future<bool> _inviteRelevant(List<BackupProfileStatus> statuses) async {
    for (final status in statuses) {
      if (!status.protection.needsBackup) continue;
      if (status.protection.kind != BackupProtectionKind.none) return true;
    }
    final engine = widget.engine;
    if (engine == null) return statuses.any((s) => s.protection.needsBackup);
    try {
      return await engine.hasUserContent();
    } on Exception {
      return false;
    }
  }

  String _summaryOf(List<BackupProfileStatus> statuses) {
    if (statuses.isEmpty) return AppStrings.backupSummaryNone;
    if (statuses.any(
      (status) => status.protection.kind == BackupProtectionKind.inaccessible,
    )) {
      return AppStrings.backupSummaryInaccessible;
    }
    if (statuses.any(
      (status) => status.protection.kind == BackupProtectionKind.none,
    )) {
      return AppStrings.backupSummaryNone;
    }
    if (statuses.any(
      (status) => status.protection.kind == BackupProtectionKind.stale,
    )) {
      return AppStrings.backupSummaryStale;
    }
    return AppStrings.backupSummaryCurrent;
  }

  Future<void> _loadPending() async {
    final engine = widget.engine;
    if (engine == null) return;
    try {
      final pending = await engine.pendingCorrespondences();
      if (mounted) setState(() => _pendingCount = pending.length);
    } on Exception {
      // Informative only.
    }
  }

  Future<void> _loadReminders() async {
    final scheduler = widget.reminderScheduler;
    if (scheduler == null) return;
    final caps = await scheduler.presentationCapabilities();
    if (!mounted) return;
    setState(() {
      _remindersSummary = ReminderCapabilities.summary(caps);
      _remindersEssentialMissing =
          ReminderCapabilities.countInsufficient(
            caps,
            ReminderCapabilities.essentialKeys,
          ) >
          0;
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => page));
    if (mounted) await _refresh();
  }

  Widget _row({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? subtitleColor,
    Widget? preview,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: TextStyle(color: subtitleColor)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (preview != null) ...[preview, const SizedBox(width: 8)],
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    final profiles = widget.profiles;
    final profile = profiles?.active;
    final appearance = AppearanceScope.maybeOf(context);
    final scheduler = widget.reminderScheduler;
    final harmony = appearance == null
        ? null
        : ChromaticHarmonies.byId(appearance.harmony);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            if (profile != null || harmony != null) ...[
              const SettingsGroupHeader(AppStrings.settingsGroupPreferences),
              if (profiles != null && profile != null)
                _row(
                  icon: Icons.home_work_outlined,
                  title: AppStrings.profileSection,
                  subtitle: [
                    AppStrings.profileLabel(profile),
                    if (_pendingCount > 0)
                      AppStrings.pendingCorrespondencesCount(_pendingCount),
                  ].join('\n'),
                  subtitleColor: _pendingCount > 0 ? error : null,
                  onTap: () => unawaited(
                    _open(
                      ProfileSettingsPage(
                        profiles: profiles,
                        engine: widget.engine,
                      ),
                    ),
                  ),
                ),
              if (harmony != null)
                _row(
                  icon: Icons.palette_outlined,
                  title: AppStrings.appearanceSection,
                  subtitle: harmonyLabel(harmony.id),
                  preview: HarmonySwatches(
                    harmony: harmony,
                    width: 48,
                    height: 20,
                  ),
                  onTap: () => unawaited(_open(const AppearanceSettingsPage())),
                ),
            ],
            if (scheduler != null) ...[
              const Divider(height: 24),
              _row(
                icon: Icons.notifications_none_outlined,
                title: AppStrings.remindersPresentationSection,
                subtitle: _remindersSummary,
                subtitleColor: _remindersEssentialMissing ? error : null,
                onTap: () => unawaited(
                  _open(RemindersSettingsPage(scheduler: scheduler)),
                ),
              ),
            ],
            const Divider(height: 24),
            const SettingsGroupHeader(AppStrings.settingsGroupData),
            _row(
              icon: Icons.save_alt_outlined,
              title: AppStrings.backupSection,
              subtitle: _backupSummary,
              subtitleColor: _backupNeedsAttention ? error : null,
              onTap: () => unawaited(
                _open(
                  BackupSettingsPage(
                    database: widget.database,
                    onInventoryRestored: widget.onInventoryRestored,
                    profile: profile,
                    profiles: profiles,
                  ),
                ),
              ),
            ),
            const Divider(height: 24),
            const SettingsGroupHeader(AppStrings.settingsGroupAssistance),
            _row(
              icon: Icons.help_outline,
              title: AppStrings.help,
              onTap: () => unawaited(_open(const HelpScreen())),
            ),
            _row(
              icon: Icons.info_outline,
              title: AppStrings.about,
              onTap: () => unawaited(_open(const AboutScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
