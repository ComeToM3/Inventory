import 'package:flutter/material.dart';

import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_compact_roulette.dart';
import '../tree/tree_trailing_controls.dart';

/// Free-duration control for tree reminder sub-lines (V4-05-C1).
///
/// Reuses [TreeTrailingButton] and [InventoryCompactRoulette] at the same
/// density as valuation / quick-create (`34` / `17`), not the fiche stepper.
class ReminderDurationControl extends StatelessWidget {
  const ReminderDurationControl({
    super.key,
    required this.days,
    required this.onDaysChanged,
    this.enabled = true,
    this.minDays = 1,
  });

  final int days;
  final ValueChanged<int> onDaysChanged;
  final bool enabled;
  final int minDays;

  static const _rouletteHeight = 34.0;
  static const _rouletteItemExtent = 17.0;
  static const _unitWidth = 88.0;

  @override
  Widget build(BuildContext context) {
    final display = reminderDaysToDisplay(days < minDays ? minDays : days);
    final unitIndex = ReminderDurationUnit.values.indexOf(display.unit);
    return SizedBox(
      height: _rouletteHeight,
      child: Row(
        children: [
          TreeTrailingButton(
            semanticsLabel: AppStrings.decreaseQuantity,
            onPressed: enabled && display.value > 1
                ? () {
                    final next = reminderDurationToDays(
                      display.value - 1,
                      display.unit,
                    );
                    onDaysChanged(next < minDays ? minDays : next);
                  }
                : null,
            child: const Icon(Icons.remove, size: 18),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '${display.value}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                height: 1.0,
                color: InventoryColors.petroleumDark,
              ),
            ),
          ),
          TreeTrailingButton(
            semanticsLabel: AppStrings.increaseQuantity,
            onPressed: enabled
                ? () {
                    final next = reminderDurationToDays(
                      display.value + 1,
                      display.unit,
                    );
                    onDaysChanged(next);
                  }
                : null,
            child: const Icon(Icons.add, size: 18),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: _unitWidth,
            height: _rouletteHeight,
            child: InventoryCompactRoulette(
              itemCount: ReminderDurationUnit.values.length,
              selectedIndex: unitIndex,
              enabled: enabled,
              showChrome: false,
              viewportHeight: _rouletteHeight,
              itemExtent: _rouletteItemExtent,
              labelForIndex: (index) =>
                  switch (ReminderDurationUnit.values[index]) {
                    ReminderDurationUnit.days => AppStrings.reminderUnitDays,
                    ReminderDurationUnit.weeks => AppStrings.reminderUnitWeeks,
                  },
              onSelectedIndexChanged: (index) {
                final unit = ReminderDurationUnit.values[index];
                final next = reminderDurationToDays(display.value, unit);
                onDaysChanged(next < minDays ? minDays : next);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact active/inactive control for reminder state.
///
/// Icon-only form mirrors trailing tree chrome; label form for wider hosts.
class ReminderEnabledToggle extends StatelessWidget {
  const ReminderEnabledToggle({
    super.key,
    required this.enabled,
    required this.onChanged,
    this.compact = false,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return TreeTrailingButton(
      semanticsLabel:
          enabled ? AppStrings.reminderEnabled : AppStrings.reminderDisabled,
      onPressed: () => onChanged(!enabled),
      child: Icon(
        enabled
            ? Icons.notifications_active_outlined
            : Icons.notifications_off_outlined,
        size: compact ? 16 : 18,
        color: enabled ? InventoryColors.mint : InventoryColors.mutedText,
      ),
    );
  }
}
