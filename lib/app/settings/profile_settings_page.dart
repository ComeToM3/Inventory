import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/profiles/inventory_profile.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_messages.dart';
import '../profiles/profile_controller.dart';
import '../profiles/profile_screens.dart';
import 'settings_page_layout.dart';

/// Profil (PAR-01, ENV-01): the two independent inventories, the active one
/// marked, the other opened on demand — created on its first opening with
/// its base structures (ENV-02). Opening is refused while a form is open.
class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({
    super.key,
    required this.profiles,
    this.engine,
  });

  final ProfileController profiles;
  final InventoryEngine? engine;

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  List<({InventorySpace space, String name})> _pending = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadPending());
  }

  Future<void> _loadPending() async {
    final engine = widget.engine;
    if (engine == null) return;
    try {
      final pending = await engine.pendingCorrespondences();
      if (mounted) setState(() => _pending = pending);
    } on Exception {
      // Informative only.
    }
  }

  Future<void> _open(InventoryProfile profile) async {
    final outcome = await widget.profiles.activate(profile);
    if (!mounted) return;
    final message = switch (outcome) {
      ProfileActivation.workInProgress => AppStrings.profileSwitchWorkInProgress,
      ProfileActivation.busy => AppStrings.profileSwitchBusy,
      ProfileActivation.missing => AppStrings.profileMissing(profile),
      ProfileActivation.failed => AppStrings.profileActivationFailed,
      ProfileActivation.activated || ProfileActivation.alreadyActive => null,
    };
    if (message != null) showInventoryMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.profiles,
      builder: (context, _) {
        final profiles = widget.profiles;
        final busy = profiles.busy;
        return SettingsPageScaffold(
          title: AppStrings.profileSection,
          children: [
            if (_pending.isNotEmpty) ...[
              Text(
                AppStrings.pendingCorrespondences(_pending),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              AppStrings.profileHelp,
              style: TextStyle(color: InventoryColors.mutedText),
            ),
            const SizedBox(height: 8),
            for (final profile in InventoryProfile.values)
              ProfileChoiceTile(
                profile: profile,
                selected: profiles.active == profile,
                onTap: null,
                status: profiles.active == profile
                    ? AppStrings.profileActive
                    : profiles.isCreated(profile)
                    ? null
                    : AppStrings.profileNotCreated,
                trailing: profiles.active == profile
                    ? null
                    : TextButton(
                        onPressed: busy ? null : () => unawaited(_open(profile)),
                        child: const Text(AppStrings.profileOpen),
                      ),
              ),
            if (busy)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
            const SizedBox(height: 16),
            Text(
              AppStrings.profileStructureHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: InventoryColors.mutedText,
              ),
            ),
          ],
        );
      },
    );
  }
}
