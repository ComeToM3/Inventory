import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/profiles/inventory_profile.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import 'profile_controller.dart';

/// One profile among the two, selected exclusively (first use, Profil page).
class ProfileChoiceTile extends StatelessWidget {
  const ProfileChoiceTile({
    super.key,
    required this.profile,
    required this.selected,
    required this.onTap,
    this.status,
    this.trailing,
  });

  final InventoryProfile profile;
  final bool selected;
  final VoidCallback? onTap;
  final String? status;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: onTap,
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: selected ? theme.colorScheme.primary : null,
        ),
        title: Text(AppStrings.profileLabel(profile)),
        subtitle: Text(
          status == null
              ? AppStrings.profileDescription(profile)
              : '${AppStrings.profileDescription(profile)}\n$status',
        ),
        isThreeLine: status != null,
        trailing: trailing,
      ),
    );
  }
}

/// First use: exclusive choice of the profile to start (D4).
class ProfileFirstUseScreen extends StatefulWidget {
  const ProfileFirstUseScreen({super.key, required this.controller});

  final ProfileController controller;

  @override
  State<ProfileFirstUseScreen> createState() => _ProfileFirstUseScreenState();
}

class _ProfileFirstUseScreenState extends State<ProfileFirstUseScreen> {
  InventoryProfile? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = widget.controller.busy;
    return _ProfileGateScaffold(
      children: [
        Text(AppStrings.profileFirstUseTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(
          AppStrings.profileFirstUseHelp,
          style: TextStyle(color: InventoryColors.mutedText),
        ),
        const SizedBox(height: 8),
        for (final profile in InventoryProfile.values)
          ProfileChoiceTile(
            profile: profile,
            selected: _selected == profile,
            onTap: busy ? null : () => setState(() => _selected = profile),
          ),
        const SizedBox(height: 8),
        Text(
          AppStrings.profileStructureHelp,
          style: theme.textTheme.bodySmall?.copyWith(
            color: InventoryColors.mutedText,
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: busy || _selected == null
                ? null
                : () => unawaited(widget.controller.choose(_selected!)),
            child: const Text(AppStrings.profileFirstUseConfirm),
          ),
        ),
      ],
    );
  }
}

/// Unreadable registry or missing base: nothing is created silently; the
/// user opens a base actually present, or retries.
class ProfileRecoveryScreen extends StatelessWidget {
  const ProfileRecoveryScreen({super.key, required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final busy = controller.busy;
    final missing = controller.missing;
    final message = controller.phase == ProfilePhase.unreadableRegistry
        ? AppStrings.profileRegistryUnreadable
        : missing != null
        ? AppStrings.profileMissing(missing)
        : controller.openFailure ?? AppStrings.profileStartFailed;
    final available = [
      for (final profile in InventoryProfile.values)
        if (controller.available.contains(profile)) profile,
    ];
    return _ProfileGateScaffold(
      children: [
        Text(message),
        const SizedBox(height: 24),
        for (final profile in available) ...[
          FilledButton(
            onPressed: busy
                ? null
                : () => unawaited(controller.openAvailable(profile)),
            child: Text(AppStrings.profileOpenOther(profile)),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton(
          onPressed: busy ? null : () => unawaited(controller.start()),
          child: const Text(AppStrings.retry),
        ),
        if (available.isEmpty && missing != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: busy ? null : controller.startOver,
            child: const Text(AppStrings.profileFirstUseTitle),
          ),
        ],
      ],
    );
  }
}

class _ProfileGateScaffold extends StatelessWidget {
  const _ProfileGateScaffold({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
