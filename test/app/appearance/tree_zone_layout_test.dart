import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/tree_zone_surface.dart';
import 'package:inventory/app/tree/tree_hierarchy.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

InventoryNode _node({
  required String id,
  required NodeType type,
  String? parentId,
}) {
  final now = DateTime.utc(2026, 1, 1);
  return InventoryNode(
    id: id,
    parentId: parentId,
    space: InventorySpace.goods,
    name: id,
    type: type,
    condition: null,
    quantity: type.isItem ? 1 : null,
    valuation: null,
    status: NodeStatus.active,
    withdrawalReason: null,
    withdrawnAt: null,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('zone spans cover full visible branch territories', () {
    final root = _node(id: PermanentRoots.goodsId, type: NodeType.location);
    final apt = _node(id: 'apt', type: NodeType.location, parentId: root.id);
    final room = _node(id: 'room', type: NodeType.location, parentId: apt.id);
    final box = _node(
      id: 'box',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final item = _node(id: 'item', type: NodeType.item, parentId: box.id);
    final park = _node(id: 'park', type: NodeType.location, parentId: root.id);

    final entries = [
      (node: root, depth: 0),
      (node: apt, depth: 1),
      (node: room, depth: 2),
      (node: box, depth: 3),
      (node: item, depth: 4),
      (node: park, depth: 1),
    ];

    final children = <String, List<InventoryNode>>{
      root.id: [apt, park],
      apt.id: [room],
      room.id: [box],
      box.id: [item],
      park.id: const [],
    };

    final spans = TreeZoneLayout.compute(
      entries: entries,
      roleFor: (node) => chromaticRoleFor(
        node: node,
        isActionLeaf: false,
        directChildren: children[node.id],
      ),
    );

    TreeZoneSpan spanOf(String id) =>
        spans.firstWhere((s) => s.nodeId == id);

    expect(spanOf(root.id).startIndex, 0);
    expect(spanOf(root.id).endIndex, 5);
    expect(spanOf(apt.id).startIndex, 1);
    expect(spanOf(apt.id).endIndex, 4);
    expect(spanOf(room.id).endIndex, 4);
    expect(spanOf(box.id).endIndex, 4);
    expect(spanOf(park.id).startIndex, 5);
    expect(spanOf(park.id).endIndex, 5);
    expect(spanOf(apt.id).nestLevel, greaterThan(spanOf(root.id).nestLevel));
    expect(spanOf(root.id).depth, 0);
    expect(spanOf(apt.id).depth, 1);
    expect(spanOf(room.id).depth, 2);
    expect(spanOf(park.id).depth, 1);
    expect(
      TreeZoneGeometry.leftForDepth(1),
      greaterThan(TreeZoneGeometry.leftForDepth(0)),
    );
    expect(
      TreeZoneGeometry.leftForDepth(2),
      greaterThan(TreeZoneGeometry.leftForDepth(1)),
    );
  });

  test('territory left edge sits on the branch axis of its group', () {
    const gutterOrigin = TreeZoneGeometry.rowHorizontalPad +
        TreeUnconsultedIndicator.slotWidth;
    expect(TreeZoneGeometry.leftForDepth(0), gutterOrigin);
    for (var depth = 1; depth <= 5; depth++) {
      final left = TreeZoneGeometry.leftForDepth(depth);
      expect(left, gutterOrigin + TreeHierarchy.guideAxisX(depth - 1));
      expect(
        left,
        lessThan(gutterOrigin + TreeHierarchy.indentForDepth(depth)),
      );
      expect(left, greaterThan(TreeZoneGeometry.leftForDepth(depth - 1)));
    }
    for (var depth = 6; depth <= 8; depth++) {
      expect(
        TreeZoneGeometry.leftForDepth(depth),
        lessThanOrEqualTo(gutterOrigin + TreeHierarchy.indentForDepth(depth)),
      );
    }
  });

  test('computeEntries nestBoost restores condensed Actions path nest', () {
    final root = _node(id: PermanentRoots.goodsId, type: NodeType.location);
    final apt = _node(id: 'apt', type: NodeType.location, parentId: root.id);
    final room = _node(id: 'room', type: NodeType.location, parentId: apt.id);
    final item = _node(id: 'item', type: NodeType.item, parentId: room.id);

    // Condensed path [root, apt, room] at depth 0, then an action-hosting item.
    final spans = TreeZoneLayout.computeEntries(
      entries: [
        TreeZoneLayoutEntry(
          zoneNode: room,
          depth: 0,
          nestBoost: 2,
        ),
        const TreeZoneLayoutEntry(zoneNode: null, depth: 1),
      ],
      roleFor: (node) => chromaticRoleFor(
        node: node,
        isActionLeaf: false,
        directChildren: node.id == room.id ? [item] : const [],
      ),
    );

    expect(spans, hasLength(1));
    expect(spans.single.nodeId, room.id);
    expect(spans.single.nestLevel, 2);
  });
}
