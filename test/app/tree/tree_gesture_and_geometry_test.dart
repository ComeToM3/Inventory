import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

InventoryNode _node({
  required String id,
  required InventorySpace space,
  required NodeType type,
  required String? parentId,
  NodeValuation? valuation,
  String name = 'n',
}) {
  return InventoryNode(
    id: id,
    parentId: parentId,
    space: space,
    name: name,
    type: type,
    condition: null,
    quantity: type.isItem ? 1 : null,
    valuation: valuation,
    status: NodeStatus.active,
    withdrawalReason: null,
    withdrawnAt: null,
    createdAt: DateTime.utc(2024),
    updatedAt: DateTime.utc(2024),
  );
}

void main() {
  group('TreeGesturePolicy — matrice d’éligibilité', () {
    test('Biens location: LTR rename/delete, pas de RTL', () {
      final loc = _node(
        id: 'l1',
        space: InventorySpace.goods,
        type: NodeType.location,
        parentId: PermanentRoots.goodsId,
      );
      expect(TreeGesturePolicy.leadingSwipeCount(loc), 2);
      expect(TreeGesturePolicy.trailingSwipeCount(loc), 0);
      expect(TreeGesturePolicy.swipeHasWithdraw(loc), isFalse);
    });

    test('Biens item: LTR×2 + RTL×4 (sans rappel direct)', () {
      final item = _node(
        id: 'i1',
        space: InventorySpace.goods,
        type: NodeType.item,
        parentId: 'loc',
      );
      expect(TreeGesturePolicy.leadingSwipeCount(item), 3);
      expect(TreeGesturePolicy.trailingSwipeCount(item), 4);
      expect(TreeGesturePolicy.valuationEditable(item), isTrue);
    });

    test('Biens sentimental: valorisation éditable inline (V4-05-C4)', () {
      final item = _node(
        id: 'i2',
        space: InventorySpace.goods,
        type: NodeType.item,
        parentId: 'loc',
        valuation: const SentimentalValuation(3),
      );
      expect(TreeGesturePolicy.valuationEditable(item), isTrue);
    });

    test('À acheter need: LTR×2 + RTL×2 (acheter/abandonner, sans rappel)', () {
      final need = _node(
        id: 'n1',
        space: InventorySpace.toBuy,
        type: NodeType.item,
        parentId: PermanentRoots.toBuyId,
      );
      expect(TreeGesturePolicy.swipeHasPurchase(need), isTrue);
      expect(TreeGesturePolicy.reminderEligible(need), isFalse);
      expect(TreeGesturePolicy.leadingSwipeCount(need), 2);
      expect(TreeGesturePolicy.trailingSwipeCount(need), 2);
    });

    test('seuils press/long/triple restent isolés du touchSlop drag', () {
      expect(TreeGesturePolicy.isMediumPress(const Duration(milliseconds: 350)),
          isTrue);
      expect(TreeGesturePolicy.isMediumPress(const Duration(milliseconds: 849)),
          isTrue);
      expect(TreeGesturePolicy.isLongPressHold(const Duration(milliseconds: 850)),
          isTrue);
      expect(TreeGesturePolicy.dragTouchSlop, isNot(TreeGesturePolicy.swipeActionSlot));
    });
  });

  group('TreeGeometryPolicy', () {
    test('hold uniquement pendant interaction ou viewport réduit', () {
      expect(
        TreeGeometryPolicy.holdTreeAnchor(
          quickOpen: false,
          infoOpen: false,
          valuationEditing: false,
          reminderEditing: false,
          dragging: false,
          treeViewportShrunk: false,
        ),
        isFalse,
      );
      for (final flag in [
        (q: true, i: false, v: false, r: false, d: false, s: false),
        (q: false, i: true, v: false, r: false, d: false, s: false),
        (q: false, i: false, v: true, r: false, d: false, s: false),
        (q: false, i: false, v: false, r: true, d: false, s: false),
        (q: false, i: false, v: false, r: false, d: true, s: false),
        (q: false, i: false, v: false, r: false, d: false, s: true),
      ]) {
        expect(
          TreeGeometryPolicy.holdTreeAnchor(
            quickOpen: flag.q,
            infoOpen: flag.i,
            valuationEditing: flag.v,
            reminderEditing: flag.r,
            dragging: flag.d,
            treeViewportShrunk: flag.s,
          ),
          isTrue,
        );
      }
    });
  });
}
