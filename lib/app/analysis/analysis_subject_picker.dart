import 'package:flutter/material.dart';

import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/permanent_roots.dart';
import '../app_strings.dart';
import '../inventory_dialog.dart';
import '../inventory_hierarchy_step_selector.dart';
import '../inventory_ui.dart';

/// Active goods and Analyse elements in their hierarchy (Biens, then the
/// own structure of Analyse), for the shared step selector. Locations and
/// groupings give context only; [isAnalysisSubject] tells what can be
/// chosen.
List<HierarchyStepOption> analysisSubjectOptions(AnalysisView view) {
  final children = <String, List<AnalysisNodeRecord>>{};
  for (final node in view.snapshot.nodes.values) {
    final parent = node.parentId;
    if (parent == null || !node.isActive) continue;
    if (node.space != AnalysisNodeSpace.goods &&
        node.space != AnalysisNodeSpace.analysis) {
      continue;
    }
    (children[parent] ??= []).add(node);
  }
  String label(String id) => inventoryDisplayName(view.names[id] ?? '');
  for (final list in children.values) {
    list.sort((a, b) => label(a.id).compareTo(label(b.id)));
  }
  final out = <HierarchyStepOption>[];
  void walk(String id, int depth) {
    final kids = children[id] ?? const <AnalysisNodeRecord>[];
    out.add(
      HierarchyStepOption(
        id: id,
        label: label(id),
        depth: depth,
        childCount: kids.isEmpty ? null : kids.length,
        node: view.nodes[id],
      ),
    );
    for (final kid in kids) {
      walk(kid.id, depth + 1);
    }
  }

  for (final root in [PermanentRoots.goodsId, PermanentRoots.analysisId]) {
    if (view.snapshot.nodes[root] != null) walk(root, 0);
  }
  return out;
}

bool isAnalysisSubject(AnalysisView view, String id) {
  final node = view.snapshot.nodes[id];
  return node != null && node.isActive && node.isAcquisitionSubject;
}

/// Chooses an active good or Analyse element. Null when cancelled.
Future<String?> showAnalysisSubjectPicker(
  BuildContext context, {
  required AnalysisView view,
  required String title,
  String? initialId,
}) {
  final options = analysisSubjectOptions(view);
  return showInventoryDialog<String>(
    context: context,
    builder: (context) => _SubjectPickerDialog(
      view: view,
      title: title,
      options: options,
      initialId: initialId ?? (options.isEmpty ? null : options.first.id),
    ),
  );
}

class _SubjectPickerDialog extends StatefulWidget {
  const _SubjectPickerDialog({
    required this.view,
    required this.title,
    required this.options,
    required this.initialId,
  });

  final AnalysisView view;
  final String title;
  final List<HierarchyStepOption> options;
  final String? initialId;

  @override
  State<_SubjectPickerDialog> createState() => _SubjectPickerDialogState();
}

class _SubjectPickerDialogState extends State<_SubjectPickerDialog> {
  late String? _selected = widget.initialId;

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final choosable =
        selected != null && isAnalysisSubject(widget.view, selected);
    return InventoryDialog(
      title: widget.title,
      body: InventoryHierarchyStepSelector(
        options: widget.options,
        selectedId: selected,
        semanticsLabel: AppStrings.analysisLineSubject,
        emptySemanticsValue: AppStrings.analysisChooseSubject,
        onSelect: (id) => setState(() => _selected = id),
      ),
      secondary: InventoryDialogAction(
        label: AppStrings.cancel,
        onPressed: () => Navigator.pop(context),
      ),
      primary: InventoryDialogAction(
        label: AppStrings.analysisChooseSubject,
        onPressed: choosable ? () => Navigator.pop(context, selected) : null,
      ),
    );
  }
}
