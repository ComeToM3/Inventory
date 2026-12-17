import 'dart:async';

import 'package:flutter/material.dart';

import '../core/domain/inventory_models.dart';
import 'appearance/appearance_scope.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'inventory_node_leading.dart';
import 'inventory_ui.dart';
import 'tree/tree.dart';

/// Row height of the hierarchical step selector (~40 dp).
const hierarchyStepItemExtent = 40.0;

/// Parent context + selection surface (≈ 80 dp).
const hierarchyStepSurfaceHeight = hierarchyStepItemExtent * 2;

/// Compat aliases (V4-14-C10 / tests).
const parentTreeRouletteItemExtent = hierarchyStepItemExtent;
const parentTreeRouletteHeight = hierarchyStepSurfaceHeight;

/// One admissible step in DFS hierarchical order.
class HierarchyStepOption {
  const HierarchyStepOption({
    required this.id,
    required this.label,
    required this.depth,
    this.childCount,
    this.node,
  });

  final String id;
  final String label;
  final int depth;
  final int? childCount;

  /// When set, tree icon / title colors follow the node type.
  final InventoryNode? node;
}

/// Direct containment parent among [options], or null for a root / master row.
HierarchyStepOption? hierarchyDirectParentOf(
  HierarchyStepOption selected,
  List<HierarchyStepOption> options,
) {
  if (selected.depth <= 0) return null;
  final index = options.indexWhere((o) => o.id == selected.id);
  if (index > 0) {
    for (var j = index - 1; j >= 0; j--) {
      final candidate = options[j];
      if (candidate.depth == selected.depth - 1) return candidate;
      if (candidate.depth < selected.depth - 1) break;
    }
  }
  final parentId = selected.node?.parentId;
  if (parentId == null) return null;
  for (final option in options) {
    if (option.id == parentId) return option;
  }
  return null;
}

/// Shared hierarchical selector (V4-14-C10 / V4-17) — no internal scroll.
///
/// Parent on line 1 · selection on line 2 · buttons `+` · ↑ · ↓ centered
/// vertically. Reusable for position (Biens/Stock/À acheter) and goods target
/// (Actions form); association from Action sheet can reuse this later.
class InventoryHierarchyStepSelector extends StatelessWidget {
  const InventoryHierarchyStepSelector({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelect,
    this.enabled = true,
    this.showQuickAdd = false,
    this.onQuickAdd,
    this.quickAddSemanticsLabel = AppStrings.quickAddLocation,
    this.semanticsLabel = AppStrings.hierarchyPosition,
    this.emptySemanticsValue = AppStrings.chooseParent,
  });

  final List<HierarchyStepOption> options;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final bool enabled;
  final bool showQuickAdd;
  final Future<void> Function()? onQuickAdd;
  final String quickAddSemanticsLabel;
  final String semanticsLabel;
  final String emptySemanticsValue;

  static const _extent = hierarchyStepItemExtent;
  static const _surface = hierarchyStepSurfaceHeight;

  int _indexOf(String? id) {
    if (options.isEmpty) return 0;
    if (id == null) {
      final root = options.indexWhere((o) => o.id == '');
      return root < 0 ? 0 : root;
    }
    final i = options.indexWhere((o) => o.id == id);
    return i < 0 ? 0 : i;
  }

  void _step(int delta) {
    if (!enabled || options.isEmpty) return;
    final next = (_indexOf(selectedId) + delta).clamp(0, options.length - 1);
    onSelect(options[next].id);
  }

  @override
  Widget build(BuildContext context) {
    final index = _indexOf(selectedId);
    final selected =
        options.isEmpty ? null : options[index.clamp(0, options.length - 1)];
    final parent =
        selected == null ? null : hierarchyDirectParentOf(selected, options);
    final isMaster = selected != null && parent == null;
    final canPrev = enabled && index > 0;
    final canNext = enabled && index < options.length - 1;
    final actionsWidth = TreeHierarchy.actionColumnWidth *
        ((showQuickAdd ? 1 : 0) + 2);

    const radius = BorderRadius.all(Radius.circular(12));
    final semanticsValue = selected == null
        ? emptySemanticsValue
        : selected.childCount == null
            ? selected.label
            : '${selected.label} ${AppStrings.contentCount(selected.childCount!)}';

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: InventoryColors.outline),
        color: InventoryColors.card,
      ),
      child: SizedBox(
        height: _surface,
        child: ClipRRect(
          borderRadius: radius,
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Semantics(
              label: semanticsLabel,
              value: semanticsValue,
              child: Stack(
                children: [
                  if (isMaster)
                    Positioned(
                      left: 0,
                      right: actionsWidth,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: SizedBox(
                          height: _extent,
                          width: double.infinity,
                          child: _HierarchyStepRow(
                            option: selected,
                            role: _HierarchyStepRowRole.selection,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    Positioned(
                      left: 0,
                      right: actionsWidth,
                      top: 0,
                      height: _extent,
                      child: parent == null
                          ? const SizedBox.expand()
                          : KeyedSubtree(
                              key: ValueKey('ctx-${parent.id}'),
                              child: _HierarchyStepRow(
                                option: parent,
                                role: _HierarchyStepRowRole.context,
                              ),
                            ),
                    ),
                    Positioned(
                      left: 0,
                      right: actionsWidth,
                      bottom: 0,
                      height: _extent,
                      child: selected == null
                          ? const SizedBox.expand()
                          : _HierarchyStepRow(
                              option: selected,
                              role: _HierarchyStepRowRole.selection,
                            ),
                    ),
                  ],
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (showQuickAdd)
                          TreeTrailingButton(
                            semanticsLabel: quickAddSemanticsLabel,
                            onPressed: !enabled || onQuickAdd == null
                                ? null
                                : () => unawaited(onQuickAdd!()),
                            child: const TreeStrokePlusIcon(),
                          ),
                        TreeTrailingButton(
                          semanticsLabel: AppStrings.previousHierarchyPosition,
                          onPressed: canPrev ? () => _step(-1) : null,
                          child: Icon(
                            Icons.keyboard_arrow_up,
                            size: 28,
                            color: canPrev
                                ? InventoryColors.mintDeep
                                : InventoryColors.mutedText,
                          ),
                        ),
                        TreeTrailingButton(
                          semanticsLabel: AppStrings.nextHierarchyPosition,
                          onPressed: canNext ? () => _step(1) : null,
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 28,
                            color: canNext
                                ? InventoryColors.mintDeep
                                : InventoryColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _HierarchyStepRowRole { context, selection }

class _HierarchyStepRow extends StatelessWidget {
  const _HierarchyStepRow({
    required this.option,
    required this.role,
  });

  final HierarchyStepOption option;
  final _HierarchyStepRowRole role;

  @override
  Widget build(BuildContext context) {
    final node = option.node;
    final appearance = AppearanceScope.colorsOf(context);
    final titleColor = node == null
        ? InventoryColors.petroleumDark
        : inventoryTitleColorForNode(node, appearance: appearance);
    final isSelection = role == _HierarchyStepRowRole.selection;
    final color = isSelection
        ? titleColor
        : Color.lerp(titleColor, InventoryColors.mutedText, 0.35)!;
    final guide = TreeHierarchyGuideData(
      depth: option.depth,
      continuesBelow: [
        for (var level = 0; level < option.depth; level++) false,
      ],
      drawDescentStem: role == _HierarchyStepRowRole.context,
    );
    final count = option.childCount;
    final title = count == null
        ? option.label
        : '${option.label} ${AppStrings.contentCount(count)}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (node != null)
            TreeHierarchyGutter(
              depth: option.depth,
              guide: guide,
              attachmentColor: treeGuideAccentForTitle(color),
              icon: InventoryNodeLeading(node: node, color: color),
            )
          else
            SizedBox(
              width: TreeHierarchy.hierarchyWidthForDepth(0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Icon(
                  Icons.account_tree_outlined,
                  size: InventoryNodeLeading.size,
                  color: color,
                ),
              ),
            ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: isSelection
                      ? TreeHierarchy.titleFontSize
                      : TreeHierarchy.titleFontSize - 1,
                  height: 1.0,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
