import 'package:flutter/material.dart';

import '../../core/domain/inventory_name.dart';
import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';

/// Transversal bell list — currently relevant reminders only (V4-05).
///
/// Opening an entry navigates; it must not mutate reminder state.
Future<BellReminderEntry?> showBellRemindersSheet(
  BuildContext context, {
  required List<BellReminderEntry> entries,
}) {
  return showModalBottomSheet<BellReminderEntry>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  AppStrings.bellTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Text(AppStrings.bellEmpty),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.55,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return ListTile(
                        leading: Icon(_iconFor(entry.space)),
                        title: Text(InventoryName.display(entry.title)),
                        subtitle: Text(
                          entry.space == BellReminderEntry.spaceActions
                              ? '${AppStrings.spaceActions} · ${InventoryName.display(entry.subtitle)}'
                              : entry.subtitle,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(entry),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

IconData _iconFor(String space) {
  return switch (space) {
    'stock' => Icons.inventory_2_outlined,
    'to_buy' => Icons.shopping_bag_outlined,
    BellReminderEntry.spaceActions => Icons.checklist_outlined,
    _ => Icons.view_in_ar_outlined,
  };
}
