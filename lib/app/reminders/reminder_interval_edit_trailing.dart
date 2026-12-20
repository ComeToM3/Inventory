import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_compact_roulette.dart';
import '../tree/tree_hierarchy.dart';
import '../tree/tree_trailing_controls.dart';

/// Inline reminder-interval edit controls (V4-RAP-01-C1 / V4-16).
///
/// Layout width includes ✓ · roulette · × so the confirm control stays inside
/// hit-test bounds (overflowing ✓ over the title was untappable).
class ReminderIntervalEditTrailing extends StatelessWidget {
  const ReminderIntervalEditTrailing({
    super.key,
    required this.draftDays,
    required this.initialDays,
    required this.onDraftChanged,
    required this.onConfirm,
    required this.onCancel,
    this.enabled = true,
    this.height = TreeHierarchy.minRowHeight,
  });

  final int draftDays;
  final int initialDays;
  final ValueChanged<int> onDraftChanged;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool enabled;
  final double height;

  static const itemExtent = 20.0;

  /// ✓ + reminder column + × — full trailing width while editing.
  static double get editWidth =>
      TreeHierarchy.actionColumnWidth +
      TreeHierarchy.reminderColumnWidth +
      TreeHierarchy.actionColumnWidth;

  @override
  Widget build(BuildContext context) {
    final hasLegacy = initialDays > ReminderDefaults.maxIntervalDays;
    final values = <int>[
      for (
        var d = ReminderDefaults.minIntervalDays;
        d <= ReminderDefaults.maxIntervalDays;
        d++
      )
        d,
      if (hasLegacy) initialDays,
    ];
    final selectedIdx = values.indexOf(draftDays);
    final reminderW = TreeHierarchy.reminderColumnWidth;
    final actionW = TreeHierarchy.actionColumnWidth;

    return SizedBox(
      width: editWidth,
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: actionW,
            child: TreeTrailingButton(
              semanticsLabel: AppStrings.save,
              onPressed: enabled ? onConfirm : null,
              child: Icon(
                Icons.check,
                size: TreeHierarchy.characteristicIconSize,
                color: InventoryColors.mintDeep,
              ),
            ),
          ),
          SizedBox(
            width: reminderW,
            child: MediaQuery(
              // Restore platform touchSlop so vertical wheel drag beats tree slop.
              data: MediaQuery.of(context).copyWith(
                gestureSettings: const DeviceGestureSettings(
                  touchSlop: kTouchSlop,
                ),
              ),
              child: InventoryCompactRoulette(
                itemCount: values.length,
                selectedIndex: selectedIdx < 0 ? 0 : selectedIdx,
                enabled: enabled,
                showChrome: false,
                viewportHeight: height,
                itemExtent: itemExtent,
                labelForIndex: (i) => '${values[i]}',
                onSelectedIndexChanged: (i) => onDraftChanged(values[i]),
              ),
            ),
          ),
          SizedBox(
            width: actionW,
            child: TreeTrailingButton(
              semanticsLabel: AppStrings.cancel,
              onPressed: enabled ? onCancel : null,
              child: Icon(
                Icons.close,
                size: TreeHierarchy.characteristicIconSize,
                color: InventoryColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
