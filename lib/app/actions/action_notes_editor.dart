import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../app_theme.dart';
import '../tree/tree_trailing_controls.dart';

/// Editable bullet list for Action précisions (V4-15-C1).
///
/// Controllers are owned by the parent. Empty list is valid (no précisions).
class ActionNotesEditor extends StatelessWidget {
  const ActionNotesEditor({
    super.key,
    required this.controllers,
    required this.enabled,
    required this.onAdd,
    required this.onRemoveAt,
  });

  final List<TextEditingController> controllers;
  final bool enabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < controllers.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _NotePointRow(
            controller: controllers[i],
            enabled: enabled,
            onRemove: enabled ? () => onRemoveAt(i) : null,
          ),
        ],
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: TreeTrailingButton(
            semanticsLabel: AppStrings.actionNotesAddPoint,
            onPressed: enabled ? onAdd : null,
            child: const TreeStrokePlusIcon(),
          ),
        ),
      ],
    );
  }
}

class _NotePointRow extends StatelessWidget {
  const _NotePointRow({
    required this.controller,
    required this.enabled,
    required this.onRemove,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            '•',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: InventoryColors.petroleumDark,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            enabled: enabled,
            minLines: 1,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              isDense: true,
              hintText: AppStrings.actionNotesPointHint,
              alignLabelWithHint: true,
            ),
          ),
        ),
        TreeTrailingButton(
          semanticsLabel: AppStrings.actionNotesRemovePoint,
          onPressed: onRemove,
          child: const Icon(Icons.close, size: 18),
        ),
      ],
    );
  }
}
