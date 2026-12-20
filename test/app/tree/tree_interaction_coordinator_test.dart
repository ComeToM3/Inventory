import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

InventoryNode _node({
  required String id,
  required InventorySpace space,
  required NodeType type,
  required String? parentId,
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
    valuation: null,
    status: NodeStatus.active,
    withdrawalReason: null,
    withdrawnAt: null,
    createdAt: DateTime.utc(2024),
    updatedAt: DateTime.utc(2024),
  );
}

void main() {
  group('TreeGesturePolicy', () {
    test('drag touchSlop is independent of swipe slot geometry', () {
      expect(TreeGesturePolicy.dragTouchSlop, 56);
      expect(TreeGesturePolicy.swipeActionSlot, 44);
      expect(TreeGesturePolicy.mediumPress.inMilliseconds, 350);
      expect(TreeGesturePolicy.longPress.inMilliseconds, 850);
      expect(TreeGesturePolicy.tripleGap.inMilliseconds, 350);
    });

    test('swipe matrix: stock product has LTR only', () {
      final stockProduct = _node(
        id: 'p1',
        space: InventorySpace.stock,
        type: NodeType.item,
        parentId: PermanentRoots.stockId,
        name: 'Produit',
      );
      expect(TreeGesturePolicy.reminderEligible(stockProduct), isFalse);
      expect(TreeGesturePolicy.leadingSwipeCount(stockProduct), 2);
      expect(TreeGesturePolicy.trailingSwipeCount(stockProduct), 0);
    });

    test('swipe matrix: goods item has LTR+RTL', () {
      final item = _node(
        id: 'i1',
        space: InventorySpace.goods,
        type: NodeType.item,
        parentId: PermanentRoots.goodsId,
        name: 'Lampe',
      );
      expect(TreeGesturePolicy.leadingSwipeCount(item), 3);
      expect(TreeGesturePolicy.trailingSwipeCount(item), 5);
    });

    test('permanent root is not swipeable', () {
      final root = _node(
        id: PermanentRoots.goodsId,
        space: InventorySpace.goods,
        type: NodeType.location,
        parentId: null,
        name: 'Inventaire',
      );
      expect(TreeGesturePolicy.swipeEnabled(root), isFalse);
      expect(TreeGesturePolicy.leadingSwipeCount(root), 0);
    });
  });

  group('TreeInteractionCoordinator', () {
    test('toggleInfo closes swipe and is exclusive', () {
      final ix = TreeInteractionCoordinator();
      ix.beginSwipe('a');
      expect(ix.swipeNodeId, 'a');
      expect(ix.toggleInfo('b'), isTrue);
      expect(ix.infoOpenId, 'b');
      expect(ix.swipeNodeId, isNull);
      expect(ix.toggleInfo('b'), isTrue);
      expect(ix.infoOpenId, isNull);
    });

    test('clearTransientUi preserves non-empty create draft', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickCreate(
        parentId: 'parent',
        type: NodeType.item,
        anchorId: 'anchor',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.syncDraftFromText('brouillon');
      ix.openDetailInfo('other');
      final closed = ix.clearTransientUi();
      expect(closed, isFalse);
      expect(ix.quickParentId, 'parent');
      expect(ix.draftModified, isTrue);
      expect(ix.infoOpenId, isNull);
    });

    test('clearTransientUi closes empty create and rename', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickCreate(
        parentId: 'parent',
        type: NodeType.item,
        anchorId: 'anchor',
        placement: TreeQuickPlacement.afterAnchor,
      );
      expect(ix.clearTransientUi(), isTrue);
      expect(ix.quickOpen, isFalse);

      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'Nom');
      ix.syncDraftFromText('Nom');
      expect(ix.clearTransientUi(), isTrue);
      expect(ix.quickOpen, isFalse);
    });

    test('non-empty create draft blocks drag and medium info', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickCreate(
        parentId: 'parent',
        type: NodeType.item,
        anchorId: 'anchor',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.syncDraftFromText('x');
      expect(ix.canStartDrag(nodeAllowsDrag: true), isFalse);
      expect(ix.toggleInfo('n'), isFalse);
      expect(ix.infoOpenId, isNull);
      expect(ix.quickParentId, 'parent');
    });

    test('onDragStarted clears empty quick but keeps draft', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickCreate(
        parentId: 'parent',
        type: NodeType.item,
        anchorId: 'anchor',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.onDragStarted('drag');
      expect(ix.quickOpen, isFalse);
      expect(ix.draggingId, 'drag');

      ix.closeAllForSpaceChange();
      ix.openQuickCreate(
        parentId: 'parent',
        type: NodeType.item,
        anchorId: 'anchor',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.syncDraftFromText('keep');
      expect(ix.canStartDrag(nodeAllowsDrag: true), isFalse);
      ix.onDragStarted('drag2');
      expect(ix.draftModified, isTrue);
      expect(ix.quickParentId, 'parent');
    });

    test('swipe begin closes empty quick, keeps draft', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickCreate(
        parentId: 'parent',
        type: NodeType.item,
        anchorId: 'anchor',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.syncDraftFromText('keep');
      ix.beginSwipe('s1');
      expect(ix.quickParentId, 'parent');
      expect(ix.swipeNodeId, 's1');
      expect(ix.infoOpenId, isNull);
    });

    test('geometry hold while quick or info open', () {
      expect(
        TreeGeometryPolicy.holdTreeAnchor(
          quickOpen: true,
          infoOpen: false,
          valuationEditing: false,
          reminderEditing: false,
          dragging: false,
          treeViewportShrunk: false,
        ),
        isTrue,
      );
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
    });

    test('openValuation ferme info, swipe et quick', () {
      final ix = TreeInteractionCoordinator();
      ix.toggleInfo('a');
      ix.beginSwipe('b');
      ix.openQuickCreate(
        parentId: 'p',
        type: NodeType.item,
        anchorId: 'a',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.openValuation(nodeId: 'v1', cents: 500);
      expect(ix.valuationNodeId, 'v1');
      expect(ix.valuationCents, 500);
      expect(ix.infoOpenId, isNull);
      expect(ix.swipeNodeId, isNull);
      expect(ix.quickOpen, isFalse);
    });

    test('closeAllForSpaceChange remet une session neuve', () {
      final ix = TreeInteractionCoordinator();
      ix.toggleInfo('a');
      ix.openQuickRename(nodeId: 'r', type: NodeType.item, original: 'R');
      ix.setPressArmed(true);
      ix.closeAllForSpaceChange();
      expect(ix.session.infoOpenId, isNull);
      expect(ix.quickOpen, isFalse);
      expect(ix.pressArmed, isFalse);
      expect(ix.draftModified, isFalse);
    });

    test('séquence de taps : même cible dans la fenêtre triple', () {
      final ix = TreeInteractionCoordinator();
      final t0 = DateTime.utc(2026, 1, 1, 12);
      ix.beginTapSequence('n1', t0);
      expect(ix.sameTapTarget('n1', t0.add(const Duration(milliseconds: 200))),
          isTrue);
      expect(ix.sameTapTarget('n2', t0.add(const Duration(milliseconds: 200))),
          isFalse);
      expect(
        ix.sameTapTarget('n1', t0.add(const Duration(milliseconds: 400))),
        isFalse,
      );
      ix.incrementTap(t0.add(const Duration(milliseconds: 100)));
      expect(ix.tapCount, 2);
      expect(ix.inTripleSequence('n1', t0.add(const Duration(milliseconds: 150))),
          isTrue);
    });

    test('rename prérempli non modifié : jetable (D09-17)', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'Lampe');
      ix.syncDraftFromText('Lampe');
      expect(ix.draftModified, isFalse); // prérempli ≠ modification
      expect(ix.quickDisposable, isTrue);
      expect(ix.toggleInfo('n1'), isTrue);
      expect(ix.quickRenameOpen, isFalse);
      expect(ix.infoOpenId, 'n1');
    });

    test(
        'rename : espaces de bord seuls ne constituent pas une modification ; '
        'un nom entièrement effacé en est une (V4-REF-14)', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'Lampe');
      ix.syncDraftFromText('  Lampe ');
      expect(ix.draftModified, isFalse);
      ix.syncDraftFromText('');
      expect(ix.draftModified, isTrue);
      expect(ix.clearTransientUi(), isFalse);
      expect(ix.quickRenameId, 'n1');
    });

    test('rename modifié protégé comme un brouillon de création (OUV-05)', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'Lampe');
      ix.syncDraftFromText('Lampe de chevet');
      expect(ix.draftModified, isTrue);
      expect(ix.quickDraftBlocks, isTrue);
      expect(ix.toggleInfo('n2'), isFalse);
      expect(ix.canStartDrag(nodeAllowsDrag: true), isFalse);
      expect(ix.clearTransientUi(), isFalse);
      expect(ix.beginSwipe('s'), isFalse);
      expect(ix.quickRenameId, 'n1');
      expect(ix.openValuation(nodeId: 'v'), isFalse);
      expect(ix.valuationEditing, isFalse);
      expect(ix.openReminderEditor('r'), isFalse);
      expect(ix.reminderEditing, isFalse);
      expect(ix.quickRenameId, 'n1');
      // Retour au nom d'origine : redevient jetable.
      ix.syncDraftFromText('Lampe');
      expect(ix.quickDraftBlocks, isFalse);
      expect(ix.clearTransientUi(), isTrue);
      expect(ix.quickOpen, isFalse);
    });

    test('brouillon de création refuse valorisation et éditeur de rappel', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickCreate(
        parentId: 'p',
        type: NodeType.item,
        anchorId: 'a',
        placement: TreeQuickPlacement.afterAnchor,
      );
      ix.syncDraftFromText('Nouveau');
      expect(ix.openValuation(nodeId: 'v'), isFalse);
      expect(ix.openReminderEditor('r'), isFalse);
      expect(ix.quickParentId, 'p');
      expect(ix.draftModified, isTrue);
    });

    test('éditeur de rappel ferme un champ non modifié', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'A');
      expect(ix.openReminderEditor('r', isAction: true), isTrue);
      expect(ix.quickOpen, isFalse);
      expect(ix.reminderTargetId, 'r');
    });

    test('balayage et drag signalent la fermeture du champ jetable', () {
      final ix = TreeInteractionCoordinator();
      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'A');
      expect(ix.beginSwipe('s'), isTrue);
      expect(ix.quickOpen, isFalse);
      ix.closeSwipe();
      ix.openQuickRename(nodeId: 'n1', type: NodeType.item, original: 'A');
      expect(ix.onDragStarted('d'), isTrue);
      expect(ix.quickOpen, isFalse);
    });
  });
}
