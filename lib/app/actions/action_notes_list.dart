import 'package:flutter/material.dart';

import '../../core/domain/action_notes.dart';
import '../app_theme.dart';

/// Read-only bullet restitution of Action précisions (V4-15-C1).
class ActionNotesList extends StatelessWidget {
  const ActionNotesList({
    super.key,
    required this.notes,
    this.style,
    this.dense = false,
  });

  final String? notes;
  final TextStyle? style;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final points = ActionNotes.parse(notes);
    if (points.isEmpty) return const SizedBox.shrink();
    final resolved = style ??
        Theme.of(context).textTheme.bodySmall?.copyWith(
              color: InventoryColors.mutedText,
            );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < points.length; i++) ...[
          if (i > 0) SizedBox(height: dense ? 2 : 4),
          Text(
            '• ${points[i]}',
            style: resolved,
          ),
        ],
      ],
    );
  }
}
