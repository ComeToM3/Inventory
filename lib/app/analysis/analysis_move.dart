import 'package:flutter/material.dart';

import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/permanent_roots.dart';
import '../app_strings.dart';
import '../inventory_dialog.dart';
import '../inventory_hierarchy_step_selector.dart';
import 'analysis_subject_picker.dart';

/// Whether [destinationId] can receive [nodeId] in Analyse (V5-REF-07 §2.4).
/// The engine refuses the same cases; this only filters the selector.
bool analysisMoveAllowed(
  AnalysisView view,
  String nodeId,
  String destinationId,
) {
  if (nodeId == destinationId) return false;
  final node = view.nodes[nodeId];
  final destination = view.nodes[destinationId];
  if (node == null || destination == null) return false;
  final role = view.roleOf(nodeId);
  if (role == AnalysisRole.member) {
    return destination.space == InventorySpace.goods &&
        destination.type.canContain &&
        !_isUnder(view, destinationId, nodeId);
  }
  if (role == AnalysisRole.element) {
    if (destination.space == InventorySpace.analysis &&
        destination.type.canContain) {
      return !_isUnder(view, destinationId, nodeId);
    }
    return destination.space == InventorySpace.goods &&
        destination.type.isItem &&
        view.projection.isVisible(destinationId);
  }
  if (role == AnalysisRole.grouping) {
    return destination.space == InventorySpace.analysis &&
        destination.type.canContain &&
        !_isUnder(view, destinationId, nodeId);
  }
  return false;
}

bool _isUnder(AnalysisView view, String candidateId, String ancestorId) {
  var cursor = view.projection.projectedParentOf(candidateId);
  final seen = <String>{};
  while (cursor != null && seen.add(cursor)) {
    if (cursor == ancestorId) return true;
    cursor = view.projection.projectedParentOf(cursor);
  }
  return false;
}

/// Destination picker for a move started in Analyse. Null when cancelled.
Future<String?> showAnalysisMovePicker(
  BuildContext context, {
  required AnalysisView view,
  required String nodeId,
}) {
  final options = analysisSubjectOptions(view);
  final allowed = {
    for (final option in options)
      if (analysisMoveAllowed(view, nodeId, option.id)) option.id,
  };
  // Groupings and the Analyse root are destinations too, though they are
  // not acquisition subjects.
  for (final node in view.nodes.values) {
    if (analysisMoveAllowed(view, nodeId, node.id)) allowed.add(node.id);
  }
  return showInventoryDialog<String>(
    context: context,
    builder: (context) => _MoveDialog(
      options: [
        for (final option in options)
          if (allowed.contains(option.id) ||
              option.id == PermanentRoots.goodsId ||
              option.id == PermanentRoots.analysisId)
            option,
      ],
      allowed: allowed,
    ),
  );
}

class _MoveDialog extends StatefulWidget {
  const _MoveDialog({required this.options, required this.allowed});

  final List<HierarchyStepOption> options;
  final Set<String> allowed;

  @override
  State<_MoveDialog> createState() => _MoveDialogState();
}

class _MoveDialogState extends State<_MoveDialog> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final choosable = selected != null && widget.allowed.contains(selected);
    return InventoryDialog(
      title: AppStrings.analysisMoveTitle,
      body: InventoryHierarchyStepSelector(
        options: widget.options,
        selectedId: selected,
        semanticsLabel: AppStrings.analysisMove,
        emptySemanticsValue: AppStrings.analysisChooseDestination,
        onSelect: (id) => setState(() => _selected = id),
      ),
      secondary: InventoryDialogAction(
        label: AppStrings.cancel,
        onPressed: () => Navigator.pop(context),
      ),
      primary: InventoryDialogAction(
        label: AppStrings.analysisChooseDestination,
        onPressed: choosable ? () => Navigator.pop(context, selected) : null,
      ),
    );
  }
}
