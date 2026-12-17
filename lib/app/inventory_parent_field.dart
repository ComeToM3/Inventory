import 'dart:async';

import 'package:flutter/material.dart';

import '../core/domain/inventory_models.dart';
import 'app_strings.dart';
import 'inventory_hierarchy_step_selector.dart';
import 'inventory_tree_controller.dart';
import 'inventory_ui.dart';

export 'inventory_hierarchy_step_selector.dart'
    show
        HierarchyStepOption,
        InventoryHierarchyStepSelector,
        hierarchyStepItemExtent,
        hierarchyStepSurfaceHeight,
        parentTreeRouletteHeight,
        parentTreeRouletteItemExtent;

/// In-form parent / position selector (V4-14-C10 / V4-17).
///
/// Loads containment candidates then renders
/// [InventoryHierarchyStepSelector]. Optional `+` creates a location inline.
class InventoryParentField extends StatefulWidget {
  const InventoryParentField({
    super.key,
    required this.controller,
    required this.allowRoot,
    required this.selected,
    required this.onChanged,
    this.excludingSubtreeRootId,
    this.forChildType,
    this.enabled = true,
    this.showQuickAdd = false,
    this.onQuickAdd,
    this.trailingWidth,
  });

  final InventoryTreeController controller;
  final bool allowRoot;
  final InventoryNode? selected;
  final ValueChanged<InventoryNode?> onChanged;
  final String? excludingSubtreeRootId;

  /// When [NodeType.item] in Biens, Inventaire is omitted as a destination.
  final NodeType? forChildType;
  final bool enabled;
  final bool showQuickAdd;
  final Future<void> Function()? onQuickAdd;

  /// Kept for call-site compatibility; unused since `+` lives in the row.
  final double? trailingWidth;

  @override
  State<InventoryParentField> createState() => InventoryParentFieldState();
}

class InventoryParentFieldState extends State<InventoryParentField> {
  static const _rootValue = '';
  var _loading = true;
  String? _loadError;
  List<({InventoryNode node, String pathLabel, int depth, int childCount})>
      _candidates = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  @override
  void didUpdateWidget(covariant InventoryParentField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.excludingSubtreeRootId != widget.excludingSubtreeRootId ||
        oldWidget.forChildType != widget.forChildType ||
        oldWidget.controller != widget.controller) {
      unawaited(_reload());
    }
  }

  Future<void> reload() => _reload();

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final candidates = await widget.controller.listContainmentCandidates(
        excludingSubtreeRootId: widget.excludingSubtreeRootId,
        forChildType: widget.forChildType,
      );
      if (!mounted) return;
      setState(() {
        _candidates = candidates;
        _loading = false;
      });
      _syncSelectionWithCandidates();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _loadError = AppStrings.parentUnavailable;
        _loading = false;
      });
    }
  }

  void _syncSelectionWithCandidates() {
    final selected = widget.selected;
    final knownIds = {for (final c in _candidates) c.node.id};
    if (selected != null && knownIds.contains(selected.id)) return;
    if (widget.allowRoot && selected == null) return;
    if (_candidates.isEmpty) {
      if (selected == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.selected != null) widget.onChanged(null);
      });
      return;
    }
    final first = _candidates.first.node;
    if (selected?.id == first.id) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final current = widget.selected;
      if (current != null && knownIds.contains(current.id)) return;
      widget.onChanged(first);
    });
  }

  String? get _selectedValue {
    final selectedId = widget.selected?.id;
    if (selectedId == null) {
      return widget.allowRoot ? _rootValue : null;
    }
    return selectedId;
  }

  int _visualDepth(int depth) => depth + (widget.allowRoot ? 1 : 0);

  List<HierarchyStepOption> get _options {
    return [
      if (widget.allowRoot)
        const HierarchyStepOption(
          id: _rootValue,
          label: AppStrings.rootLocation,
          depth: 0,
        ),
      for (final c in _candidates)
        HierarchyStepOption(
          id: c.node.id,
          label: inventoryDisplayName(c.node.name),
          depth: _visualDepth(c.depth),
          childCount: c.childCount,
          node: c.node,
        ),
    ];
  }

  Future<void> _runQuickAdd() async {
    final add = widget.onQuickAdd;
    if (add == null) return;
    await add();
    if (mounted) await _reload();
  }

  void _onSelect(String id) {
    if (id == _rootValue) {
      widget.onChanged(null);
      return;
    }
    for (final c in _candidates) {
      if (c.node.id == id) {
        widget.onChanged(c.node);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && _loadError == null && !_loading;

    final selector = _loading
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: LinearProgressIndicator(minHeight: 2),
          )
        : InventoryHierarchyStepSelector(
            options: _options,
            selectedId: _selectedValue,
            enabled: enabled,
            showQuickAdd: widget.showQuickAdd,
            onQuickAdd: widget.onQuickAdd == null ? null : _runQuickAdd,
            onSelect: _onSelect,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        selector,
        if (_loadError != null) ...[
          const SizedBox(height: 6),
          Text(
            _loadError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}
