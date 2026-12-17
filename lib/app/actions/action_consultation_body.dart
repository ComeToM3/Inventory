import 'package:flutter/material.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/action_notes.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_name.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../reminders/reminder_config_panel.dart';
import 'action_notes_list.dart';

/// Shared Action consultation body (origin, précisions, countdown) —
/// V4-RAP-01-C1 / V4-15-C1 / V4-ACT-04.
///
/// Used by the Actions tree sub-line and the transversal bell list so both
/// surfaces compose the same information without a second logic path.
class ActionConsultationBody extends StatelessWidget {
  const ActionConsultationBody({
    super.key,
    required this.engine,
    required this.actionId,
    required this.origin,
    this.notes,
    this.associatedGoodsName,
    this.drawerOccurrenceDue,
  });

  final InventoryEngine engine;
  final String actionId;
  final ActionOrigin origin;
  final String? notes;

  /// Associated goods display name (Actions tree sub-line, V4-ACT-04).
  /// Omitted in the bell drawer.
  final String? associatedGoodsName;

  /// When set (bell drawer), countdown uses occurrence age instead of sticky
  /// « Pertinent » (V4-RAP-01-C6). Null keeps Actions-tree wording.
  final DateTime? drawerOccurrenceDue;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: InventoryColors.mutedText,
        );
    final hasNotes = ActionNotes.parse(notes).isNotEmpty;
    final goodsLabel = associatedGoodsName == null
        ? null
        : InventoryName.display(associatedGoodsName!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (goodsLabel != null && goodsLabel.isNotEmpty) ...[
          Text(
            goodsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
          const SizedBox(height: 2),
        ],
        Text(
          AppStrings.actionOriginLabel(origin),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: muted,
        ),
        if (hasNotes) ...[
          const SizedBox(height: 2),
          ActionNotesList(notes: notes, style: muted, dense: true),
        ],
        ReminderConsultationLabel(
          engine: engine,
          actionId: actionId,
          drawerOccurrenceDue: drawerOccurrenceDue,
        ),
      ],
    );
  }
}

/// Leading flag for an Action — solid when from an objective, outlined otherwise.
IconData actionLeadingIcon(ActionOrigin origin) =>
    origin != ActionOrigin.manual ? Icons.flag : Icons.flag_outlined;
