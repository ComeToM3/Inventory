import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../inventory_node_leading.dart';

/// Shared hierarchy geometry for Inventory tree spaces (V3 Option C / V4-03-C3).
///
/// V4-05-C7: indent and stroke are designed **together**. A pure center→center
/// step of ~12 dp left almost no horizontal run (~1 px), so branches read as
/// vertical rails. Restoring a large indent alone is rejected.
///
/// Solution: keep a compact icon step, and place the guide axis near the **left
/// of the parent icon slot** (still icon-anchored). The elbow then has a real
/// horizontal segment to the child icon without pushing deep trees off-screen.
///
/// `indentPerLevel ≈ branchFromIconLeft + minElbowRun + branchToIconGap`
abstract final class TreeHierarchy {
  /// Clearance between elbow end and the child icon’s left edge.
  static const branchToIconGap = 2.0;

  /// Guide sits this far into the icon slot (from the slot’s left).
  /// Anchors the stem to the parent icon without requiring full radius+elbow.
  static const branchFromIconLeft = 3.0;

  /// Minimum horizontal run so the elbow reads as a branch, not a rail.
  static const minElbowRun = 11.0;

  /// Compact parent→child step (derived; see class doc).
  static const indentPerLevel =
      branchFromIconLeft + minElbowRun + branchToIconGap;

  /// Unique guide axes through depth 5 (0…5).
  static const maxVisualIndent = indentPerLevel * 5;

  static const iconTextGap = 6.0;
  static const strokeWidth = 1.2;

  /// Filiation stroke — harmony-aware (nocturnal uses chrome.treeGuide).
  static Color get strokeColor => InventoryColors.treeGuide;

  /// Zone B — financial / heart / stock level.
  static const priceColumnWidth = 64.0;

  /// Optional reminder frequency trailing (`N` + bell, V4-05-C4).
  static const reminderColumnWidth = 52.0;

  /// Zone C — `+` / edit / confirm.
  static const actionColumnWidth = 48.0;

  /// Minimum row height shared by Biens / Stock / À acheter / Actions so
  /// title lines, trailing columns and guides share one density grammar.
  /// V5-CONS-12: ~20 % above the former 40 dp floor. Sub-line height is
  /// independent (`secondaryRowHeight`).
  static const minRowHeight = 48.0;

  /// Informational sub-line density — unchanged by the main-row increase.
  static const secondaryRowHeight = 34.0;

  /// Default item / action leaf title padding (Biens possessions, etc.).
  static const contentVerticalPadding = 7.0;

  /// Received title size for all tree labels (do not shrink for density).
  static const titleFontSize = 16.0;

  /// Directly manipulable Zone B / reminder characteristics.
  static const characteristicFontSize = 14.0;
  static const characteristicIconSize = 17.0;
  static const heartGlyphSize = 24.0;
  static const rouletteHeight = 40.0;

  /// Location / structural rows: compactness via vertical padding only.
  /// Expanded parents yield more room to children.
  static double locationVerticalPadding({required bool expanded}) =>
      expanded ? 0.0 : 2.0;

  /// Actions / À acheter condensed context strip.
  static const contextVerticalPadding = 2.0;

  static double indentForDepth(int depth) =>
      (depth * indentPerLevel).clamp(0.0, maxVisualIndent);

  static double hierarchyWidthForDepth(int depth) =>
      indentForDepth(depth) + InventoryNodeLeading.size + iconTextGap;

  /// Secondary info leading: one hierarchy step, not icon+gap.
  static double secondaryLeadingWidth(int depth) {
    final step = indentForDepth(depth) + indentPerLevel;
    final paintNeed = guideAxisX(depth) + strokeWidth;
    return math.max(step, paintNeed);
  }

  /// Icon disc center (placement only).
  static double iconCenterX(int depth) =>
      indentForDepth(depth) + (InventoryNodeLeading.size / 2);

  /// Vertical guide / elbow origin — left of the icon, still in the glyph slot.
  static double guideAxisX(int depth) =>
      indentForDepth(depth) + branchFromIconLeft;

  /// Vertical axis from which a node at [depth] branches: the parent's guide
  /// axis ([guideAxisX] of `depth - 1`), where [TreeHierarchyGuidePainter]
  /// draws this row's elbow. Roots have no branch and keep their icon edge.
  /// Beyond [maxVisualIndent] axes merge and may pass the icon edge; the
  /// result never exceeds the node's own icon edge.
  static double branchAxisXForDepth(int depth) {
    final iconLeft = indentForDepth(depth);
    if (depth <= 0) return iconLeft;
    return math.min(guideAxisX(depth - 1), iconLeft);
  }

  /// End of the horizontal elbow — just left of the child icon.
  static double branchConnectorEndX(int depth) =>
      math.max(0.0, indentForDepth(depth) - branchToIconGap);

  /// Horizontal length of the elbow for [depth] (0 at root).
  static double elbowRunForDepth(int depth) {
    if (depth <= 0) return 0;
    return math.max(
      0.0,
      branchConnectorEndX(depth) - guideAxisX(depth - 1),
    );
  }

  /// Builds guide data from the depths that follow this row in the flattened
  /// visible tree.
  ///
  /// V4-10: do not treat a deeper neighbour as proof that every ancestor rail
  /// continues (that painted parallel verticals through finished branches).
  ///
  /// V4-10-C1: a later sibling beyond an **open** subtree must not keep a
  /// vertical rail alive through that subtree. Indent + elbow on the later
  /// sibling identify its level (e.g. Garage after expanded Appartement).
  /// Continuity (T) remains only between **adjacent** same-depth siblings.
  static TreeHierarchyGuideData guideForDepth(
    int depth,
    List<int> followingDepths, {
    bool? drawDescentStem,
  }) {
    final nextDepth =
        followingDepths.isEmpty ? null : followingDepths.first;
    return TreeHierarchyGuideData(
      depth: depth,
      continuesBelow: continuesBelowFor(depth, followingDepths),
      drawDescentStem: drawDescentStem ??
          (nextDepth != null && nextDepth > depth),
    );
  }

  /// For each ancestor level `L` in `0..depth-1`, whether the guide axis at
  /// `L` should continue below this row’s elbow.
  ///
  /// True only when this row **is** a node at depth `L+1` and the immediate
  /// next visible row is the next sibling at the same depth. A sibling that
  /// appears only after descendants (open subtree) does not prolong the rail.
  static List<bool> continuesBelowFor(
    int depth,
    List<int> followingDepths,
  ) {
    final nextDepth =
        followingDepths.isEmpty ? null : followingDepths.first;
    return [
      for (var level = 0; level < depth; level++)
        adjacentSiblingContinues(
          level: level,
          depth: depth,
          nextDepth: nextDepth,
        ),
    ];
  }

  static bool adjacentSiblingContinues({
    required int level,
    required int depth,
    required int? nextDepth,
  }) {
    final siblingDepth = level + 1;
    return depth == siblingDepth && nextDepth == siblingDepth;
  }
}

class TreeHierarchyGuideData {
  const TreeHierarchyGuideData({
    required this.depth,
    required this.continuesBelow,
    required this.drawDescentStem,
    this.passThrough = false,
  });

  final int depth;
  final List<bool> continuesBelow;
  final bool drawDescentStem;
  final bool passThrough;

  TreeHierarchyGuideData get asPassThrough => TreeHierarchyGuideData(
        depth: depth,
        continuesBelow: continuesBelow,
        drawDescentStem: drawDescentStem,
        passThrough: true,
      );
}

class TreeHierarchyGuidePainter extends CustomPainter {
  const TreeHierarchyGuidePainter({
    required this.guide,
    required this.connectorEndX,
    required this.iconRadius,
    this.attachmentColor,
  });

  final TreeHierarchyGuideData guide;
  final double connectorEndX;
  final double iconRadius;

  /// Soft accent for this row’s elbow / descent (element nature). Ancestors stay
  /// on [TreeHierarchy.strokeColor] to avoid a rainbow of verticals.
  final Color? attachmentColor;

  Color get _stemColor => TreeHierarchy.strokeColor;

  Color get _attachColor =>
      attachmentColor ?? TreeHierarchy.strokeColor;

  Paint _paint(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = TreeHierarchy.strokeWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0) return;
    final centerY = size.height / 2;
    final stem = _paint(_stemColor);
    final attach = _paint(_attachColor);

    if (guide.passThrough) {
      for (var level = 0; level < guide.depth; level++) {
        if (guide.continuesBelow[level]) {
          final x = TreeHierarchy.guideAxisX(level);
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), stem);
        }
      }
      if (guide.drawDescentStem) {
        final x = TreeHierarchy.guideAxisX(guide.depth);
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), attach);
      }
      return;
    }

    for (var level = 0; level < guide.depth; level++) {
      final x = TreeHierarchy.guideAxisX(level);
      final continues = guide.continuesBelow[level];
      if (level < guide.depth - 1) {
        if (continues) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), stem);
        }
        continue;
      }

      // Attachment: L or T elbow from parent guide axis → child icon left.
      // Never enter this row’s icon disc (disc starts at indentForDepth).
      final endX = connectorEndX;
      final hasElbow = endX >= x + TreeHierarchy.minElbowRun - 0.5;
      final iconLeft = TreeHierarchy.indentForDepth(guide.depth);
      final iconTop = (centerY - iconRadius).clamp(0.0, size.height);
      final iconBottom = (centerY + iconRadius).clamp(0.0, size.height);

      if (hasElbow) {
        canvas.drawLine(Offset(x, 0), Offset(x, centerY), attach);
        if (continues) {
          // Sibling continuation — stops for the last child.
          canvas.drawLine(Offset(x, centerY), Offset(x, size.height), stem);
        }
        canvas.drawLine(Offset(x, centerY), Offset(endX, centerY), attach);
      } else if (iconLeft > x + 0.5) {
        // Partial run still preferred over glyph traversal.
        canvas.drawLine(Offset(x, 0), Offset(x, centerY), attach);
        if (continues) {
          canvas.drawLine(Offset(x, centerY), Offset(x, size.height), stem);
        }
        canvas.drawLine(Offset(x, centerY), Offset(iconLeft - 0.5, centerY), attach);
      } else {
        if (iconTop > 0) {
          canvas.drawLine(Offset(x, 0), Offset(x, iconTop), attach);
        }
        if (continues && iconBottom < size.height) {
          canvas.drawLine(
            Offset(x, iconBottom),
            Offset(x, size.height),
            stem,
          );
        }
      }
    }

    if (guide.drawDescentStem) {
      final x = TreeHierarchy.guideAxisX(guide.depth);
      // Leave the icon disc: start just below the glyph.
      final startY = (centerY + iconRadius).clamp(0.0, size.height);
      if (startY < size.height) {
        canvas.drawLine(Offset(x, startY), Offset(x, size.height), attach);
      }
    }
  }

  @override
  bool shouldRepaint(covariant TreeHierarchyGuidePainter oldDelegate) {
    return oldDelegate.guide.depth != guide.depth ||
        oldDelegate.guide.drawDescentStem != guide.drawDescentStem ||
        oldDelegate.guide.passThrough != guide.passThrough ||
        oldDelegate.connectorEndX != connectorEndX ||
        oldDelegate.iconRadius != iconRadius ||
        oldDelegate.attachmentColor != attachmentColor ||
        !_sameBoolList(
          oldDelegate.guide.continuesBelow,
          guide.continuesBelow,
        );
  }
}

bool _sameBoolList(List<bool> a, List<bool> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) return false;
  }
  return true;
}

/// Leading gutter: hierarchy guides + icon at the consolidated indent.
class TreeHierarchyGutter extends StatelessWidget {
  const TreeHierarchyGutter({
    super.key,
    required this.depth,
    required this.guide,
    required this.icon,
    this.attachmentColor,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final Widget icon;

  /// Soft accent for this row’s attachment stroke (optional, C7).
  final Color? attachmentColor;

  @override
  Widget build(BuildContext context) {
    final indent = TreeHierarchy.indentForDepth(depth);
    return SizedBox(
      width: TreeHierarchy.hierarchyWidthForDepth(depth),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: CustomPaint(
              painter: TreeHierarchyGuidePainter(
                guide: guide,
                connectorEndX: TreeHierarchy.branchConnectorEndX(depth),
                iconRadius: InventoryNodeLeading.size / 2,
                attachmentColor: attachmentColor,
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: indent),
              child: icon,
            ),
          ),
        ],
      ),
    );
  }
}

/// V4-ACT-07 / §3.8 — reserved left slot for the unconsulted-sheet green dot.
///
/// Width is always allocated so appearance / disappearance does not shift
/// indentation, guides, or Zone C. Horizontal position is constant across
/// depths (left of [TreeHierarchyGutter]).
class TreeUnconsultedIndicator extends StatelessWidget {
  const TreeUnconsultedIndicator({
    super.key,
    required this.visible,
  });

  final bool visible;

  /// Fixed column before hierarchy guides (constant across depths).
  static const slotWidth = 8.0;

  static const _radius = 2.5;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: slotWidth,
      child: visible
          ? Center(
              child: ExcludeSemantics(
                child: Container(
                  width: _radius * 2,
                  height: _radius * 2,
                  decoration: BoxDecoration(
                    color: InventoryColors.mintDeep,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

/// Convenience: muted title color for filiation attachment.
Color treeGuideAccentForTitle(Color titleColor) =>
    InventoryColors.guideAccentFor(titleColor);
