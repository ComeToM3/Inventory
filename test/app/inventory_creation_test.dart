import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import '../helpers/engine_fixtures.dart';

void main() {
  test(
    'une lecture commencée avant la création ne masque pas le nouveau bien',
    () async {
      final database = InventoryDatabase(NativeDatabase.memory());
      final engine = _ControlledEngine(database);
      final permanent = await engine.goodsRoot();
      final root = await engine.createNode(
        name: 'Maison',
        type: NodeType.location,
        parentId: permanent.id,
      );
      final controller = InventoryTreeController(engine);
      final releaseRead = Completer<void>();
      final capturedRead = Completer<void>();
      final committed = Completer<void>();

      try {
        controller.loadRoots();
        await controller.waitForPendingOperations();
        engine.holdChildren = releaseRead;
        engine.childrenCaptured = capturedRead;
        engine.creationCommitted = committed;

        controller.toggle(root);
        await capturedRead.future;
        final creation = controller.createNode(
          name: 'Livre',
          type: NodeType.item,
          parentId: root.id,
        );
        await committed.future;
        releaseRead.complete();
        await creation;

        expect(
          controller.visibleEntries.map((entry) => entry.node.name).toList(),
          containsAll([PermanentRoots.defaultName, 'Maison', 'Livre']),
        );
      } finally {
        if (!releaseRead.isCompleted) releaseRead.complete();
        controller.dispose();
        await controller.waitForPendingOperations();
        await database.close();
      }
    },
  );

  test(
    'une erreur de rafraîchissement ne présente pas la création comme échouée',
    () async {
      final database = InventoryDatabase(NativeDatabase.memory());
      final engine = _ControlledEngine(database);
      final permanent = await engine.goodsRoot();
      final root = await engine.createNode(
        name: 'Maison',
        type: NodeType.location,
        parentId: permanent.id,
      );
      final controller = InventoryTreeController(engine);

      try {
        controller.loadRoots();
        await controller.waitForPendingOperations();
        engine.failChildren = true;

        await controller.createNode(
          name: 'Livre',
          type: NodeType.item,
          parentId: root.id,
        );

        expect(controller.hasChildError(root.id), isTrue);
        expect(
          (await InventoryEngine(database).getChildren(root.id)).single.name,
          'Livre',
        );
        engine.failChildren = false;
        controller.retryChildren(root.id);
        await controller.waitForPendingOperations();
        expect(
          controller.visibleEntries.map((entry) => entry.node.name).toList(),
          containsAll([PermanentRoots.defaultName, 'Maison', 'Livre']),
        );
      } finally {
        controller.dispose();
        await controller.waitForPendingOperations();
        await database.close();
      }
    },
  );

  test('création unique sous Inventaire via le contrôleur', () async {
    final database = InventoryDatabase(NativeDatabase.memory());
    final engine = InventoryEngine(database);
    final controller = InventoryTreeController(engine);
    try {
      final root = await engine.goodsRoot();
      final created = await controller.createNodeAt(
        name: 'Salon',
        type: NodeType.location,
        parentId: root.id,
      );
      expect(created.parentId, root.id);
      final again = await controller.createNodeAt(
        name: 'Salon 2',
        type: NodeType.location,
        parentId: root.id,
      );
      expect(again.id, isNot(created.id));
      final children = await engine.getChildren(root.id);
      expect(children.map((n) => n.name), containsAll(['Salon', 'Salon 2']));
    } finally {
      controller.dispose();
      await controller.waitForPendingOperations();
      await database.close();
    }
  });
}

class _ControlledEngine extends InventoryEngine {
  _ControlledEngine(super.database);

  Completer<void>? holdChildren;
  Completer<void>? childrenCaptured;
  Completer<void>? holdRoots;
  Completer<void>? rootsCaptured;
  Completer<void>? holdCreation;
  Completer<void>? creationCommitted;
  bool failCreation = false;
  bool failRoots = false;
  bool failChildren = false;
  int creationCalls = 0;

  @override
  Future<List<InventoryNode>> getRootLocations({
    InventorySpace space = InventorySpace.goods,
  }) async {
    if (failRoots) {
      throw const InventoryException(InventoryErrorCode.storageFailure);
    }
    final roots = await super.getRootLocations(space: space);
    final hold = holdRoots;
    if (hold != null) {
      holdRoots = null;
      rootsCaptured?.complete();
      await hold.future;
    }
    return roots;
  }

  @override
  Future<List<InventoryNode>> getChildren(String parentId) async {
    if (failChildren) {
      throw const InventoryException(InventoryErrorCode.storageFailure);
    }
    final children = await super.getChildren(parentId);
    final hold = holdChildren;
    if (hold != null) {
      holdChildren = null;
      childrenCaptured?.complete();
      await hold.future;
    }
    return children;
  }

  @override
  Future<InventoryNode> createNode({
    required String name,
    required NodeType type,
    InventorySpace space = InventorySpace.goods,
    String? parentId,
    String? condition,
    int? quantity,
    NodeValuation? valuation,
    int? stockReference,
    int? targetPriceCents,
    String? barcodeRef,
    String? purchaseDate,
    int? purchasePriceCents,
    String? purchasePlace,
    ItemObjective objective = ItemObjective.none,
    String? photoRelPath,
    String? iconKey,
    bool awaitingSheetConsultation = false,
    StockLevel? stockLevel,
    List<NodeDocumentWrite> documents = const [],
  }) async {
    creationCalls++;
    if (failCreation) {
      throw const InventoryException(InventoryErrorCode.storageFailure);
    }
    final hold = holdCreation;
    if (hold != null) await hold.future;
    final result = await super.createNode(
      name: name,
      type: type,
      space: space,
      parentId: parentId,
      condition: condition,
      quantity: quantity,
      valuation: valuation,
      stockReference: stockReference,
      targetPriceCents: targetPriceCents,
      barcodeRef: barcodeRef,
      purchaseDate: purchaseDate,
      purchasePriceCents: purchasePriceCents,
      purchasePlace: purchasePlace,
      objective: objective,
      photoRelPath: photoRelPath,
      iconKey: iconKey,
      awaitingSheetConsultation: awaitingSheetConsultation,
      stockLevel: stockLevel,
      documents: documents,
    );
    creationCommitted?.complete();
    return result;
  }
}
