import 'package:flutter/material.dart';

import '../../core/domain/inventory_models.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../appearance/appearance_scope.dart';
import '../inventory_node_leading.dart';
import '../inventory_ui.dart';
import 'tree_hierarchy.dart';

/// Condensed ancestors as one interactive path `A › B › C` (ARB-05): every
/// segment keeps its name, color and direct counter (ARB-06, ARB-18), and a
/// tap on a segment reveals it on its own line (ARB-16.4).
///
/// Spaces that allow moves wrap each segment with their drop target through
/// [wrapSegment]; Actions passes none (no move on a path).
class TreePathRow extends StatelessWidget {
  const TreePathRow({
    super.key,
    required this.nodes,
    required this.depth,
    required this.guide,
    required this.childCountFor,
    required this.directChildrenFor,
    required this.onSegmentTap,
    this.wrapSegment,
    this.value,
    this.valueLabel,
  });

  final List<InventoryNode> nodes;
  final int depth;
  final TreeHierarchyGuideData guide;
  final int? Function(String nodeId) childCountFor;
  final List<InventoryNode>? Function(String nodeId) directChildrenFor;
  final ValueChanged<InventoryNode> onSegmentTap;
  final Widget Function(InventoryNode node, Widget segment)? wrapSegment;

  /// Zone B content of the deepest node (Analyse branch amount); spaces
  /// without one leave the row unchanged.
  final Widget? value;
  final String? valueLabel;

  @override
  Widget build(BuildContext context) {
    final deepest = nodes.last;
    final appearance = AppearanceScope.colorsOf(context);
    final pathLabel = nodes.map((n) {
      final name = inventoryDisplayName(n.name);
      final count = n.type.canContain ? childCountFor(n.id) : null;
      return count == null ? name : '$name ${AppStrings.contentCount(count)}';
    }).join(' › ');
    // Touch surfaces span the full row height; each separator is split
    // between its two neighbours, so adjacent segments never overlap.
    Widget tapArea(InventoryNode node) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSegmentTap(node),
          child: const SizedBox.expand(),
        );
    final segments = <Widget>[];
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      if (i > 0) {
        segments.add(
          Stack(
            children: [
              Align(
                child: Text(
                  ' › ',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: TreeHierarchy.titleFontSize,
                    color: InventoryColors.mutedText,
                  ),
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(child: tapArea(nodes[i - 1])),
                    Expanded(child: tapArea(node)),
                  ],
                ),
              ),
            ],
          ),
        );
      }
      final count = node.type.canContain ? childCountFor(node.id) : null;
      final color = inventoryTitleColorForNode(
        node,
        appearance: appearance,
        directChildren: directChildrenFor(node.id),
      );
      final segment = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSegmentTap(node),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: TreeHierarchy.contextVerticalPadding,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: inventoryDisplayName(node.name),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontStyle: inventoryTitleFontStyle(node),
                      fontSize: TreeHierarchy.titleFontSize,
                      color: color,
                    ),
                  ),
                  if (count != null)
                    TextSpan(
                      text: ' ${AppStrings.contentCount(count)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: TreeHierarchy.titleFontSize,
                        color: color,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      segments.add(wrapSegment?.call(node, segment) ?? segment);
    }

    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreeUnconsultedIndicator(visible: false),
            TreeHierarchyGutter(
              depth: depth,
              guide: guide,
              attachmentColor: treeGuideAccentForTitle(
                inventoryLegacyTitleColorForNode(deepest),
              ),
              icon: InventoryNodeLeading(
                node: deepest,
                color: inventoryTitleColorForNode(
                  deepest,
                  appearance: appearance,
                  directChildren: directChildrenFor(deepest.id),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  // Free space after the last segment belongs to the deepest
                  // node, whose icon the gutter already shows.
                  Positioned.fill(child: tapArea(deepest)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: segments,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (value != null)
              SizedBox(
                width: MediaQuery.textScalerOf(
                  context,
                ).scale(TreeHierarchy.priceColumnWidth),
                child: Center(child: value),
              ),
            const SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
            ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      label: valueLabel == null ? pathLabel : '$pathLabel, $valueLabel',
      excludeSemantics: true,
      child: body,
    );
  }
}
