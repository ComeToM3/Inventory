import 'package:flutter/material.dart';

import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';
import '../inventory_compact_roulette.dart';

/// Desired wall-clock hour + minute for Action fiche (V4-RAP-01 / V4-15-C1).
///
/// Reuses [InventoryCompactRoulette] — same compact wheel as positions,
/// intervals, and other Inventory selectors.
class ReminderDesiredTimeSelector extends StatelessWidget {
  const ReminderDesiredTimeSelector({
    super.key,
    required this.hour,
    required this.minute,
    required this.onHourChanged,
    required this.onMinuteChanged,
    this.enabled = true,
  });

  final int hour;
  final int minute;
  final ValueChanged<int> onHourChanged;
  final ValueChanged<int> onMinuteChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final h = hour.clamp(0, 23);
    final m = minute.clamp(0, 59);
    return Row(
      children: [
        Expanded(
          child: InventoryCompactRoulette(
            itemCount: 24,
            selectedIndex: h,
            enabled: enabled,
            semanticsLabel: AppStrings.reminderDesiredTime,
            labelForIndex: (i) => '${i.toString().padLeft(2, '0')} h',
            onSelectedIndexChanged: onHourChanged,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InventoryCompactRoulette(
            itemCount: 60,
            selectedIndex: m,
            enabled: enabled,
            semanticsLabel: AppStrings.reminderDesiredTime,
            labelForIndex: (i) => '${i.toString().padLeft(2, '0')} min',
            onSelectedIndexChanged: onMinuteChanged,
          ),
        ),
      ],
    );
  }
}

/// Interval days `1..90` (plus optional legacy value) for Action fiche.
///
/// Same [InventoryCompactRoulette] as the Actions-tree inline editor
/// (V4-RAP-01); distinct from [ReminderDurationControl] (days/weeks free form
/// used in the swipe configuration strip).
class ReminderIntervalDaysSelector extends StatelessWidget {
  const ReminderIntervalDaysSelector({
    super.key,
    required this.days,
    required this.onDaysChanged,
    this.legacyDays,
    this.enabled = true,
  });

  final int days;
  final ValueChanged<int> onDaysChanged;

  /// When the configured interval exceeds [ReminderDefaults.maxIntervalDays],
  /// keep it selectable without silent clamp.
  final int? legacyDays;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final legacy = legacyDays;
    final hasLegacy =
        legacy != null && legacy > ReminderDefaults.maxIntervalDays;
    final values = <int>[
      for (
        var d = ReminderDefaults.minIntervalDays;
        d <= ReminderDefaults.maxIntervalDays;
        d++
      )
        d,
      if (hasLegacy) legacy,
    ];
    final selectedIdx = values.indexOf(days);
    return InventoryCompactRoulette(
      itemCount: values.length,
      selectedIndex: selectedIdx < 0 ? 0 : selectedIdx,
      enabled: enabled,
      semanticsLabel: AppStrings.reminderFrequency,
      labelForIndex: (i) => AppStrings.reminderIntervalDaysLabel(values[i]),
      onSelectedIndexChanged: (i) => onDaysChanged(values[i]),
    );
  }
}
