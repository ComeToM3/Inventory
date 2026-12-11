import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/actions_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  late Directory directory;
  late InventoryDatabase database;
  late InventoryEngine engine;
  late ActionsTreeController controller;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('inventory_actions_c5_');
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    database = InventoryDatabase(NativeDatabase(File(path)));
    engine = InventoryEngine(
      database,
      clock: () => DateTime.utc(2026, 3, 5, 12),
    );
    controller = ActionsTreeController(engine);
    await engine.goodsRoot();
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
    await directory.delete(recursive: true);
  });

  test('projection : emplacements visibles, biens sans action absents', () async {
    final home = await engine.createUnderRoot(
      name: 'Appartement',
      type: NodeType.location,
    );
    final room = await engine.createUnderRoot(
      name: 'Chambre de Joh',
      type: NodeType.location,
      parentId: home.id,
    );
    final support = await engine.createUnderRoot(
      name: 'Support',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final guitar = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: support.id,
    );
    await engine.createUnderRoot(
      name: 'Manteau',
      type: NodeType.item,
      parentId: room.id,
    );

    await controller.reload();
    var names = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((row) => row.node.name)
        .toSet();

    expect(names.contains('Chambre de Joh'), isTrue);
    expect(names.contains('Appartement'), isTrue);
    expect(names.contains('Guitare'), isFalse);
    expect(names.contains('Support'), isFalse);
    expect(names.contains('Manteau'), isFalse);

    final roulette = await controller.loadHierarchicalTargets(room);
    expect(
      roulette.map((o) => o.node.name).toSet(),
      {'Guitare', 'Support', 'Manteau'},
    );
    expect(
      roulette.map((o) => o.pathLabel).toSet(),
      containsAll(['Support', 'Support › Guitare', 'Manteau']),
    );

    await controller.createActionForGoods(guitar);

    names = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((row) => row.node.name)
        .toSet();
    expect(names.contains('Guitare'), isTrue);
    expect(names.contains('Support'), isTrue); // ancestor only
    expect(names.contains('Manteau'), isFalse);

    final leaves = controller.visibleRows.whereType<ActionsLeafRow>().toList();
    expect(leaves, hasLength(1));
    expect(leaves.single.action.title, 'Guitare');
    expect(leaves.single.action.targetNodeId, guitar.id);

    // Support projected without its own action leaf.
    final supportLeaves = controller.visibleRows
        .whereType<ActionsLeafRow>()
        .where((row) => row.action.targetNodeId == support.id);
    expect(supportLeaves, isEmpty);

    await controller.deleteAction(leaves.single.action.id);
    names = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((row) => row.node.name)
        .toSet();
    expect(names.contains('Chambre de Joh'), isTrue);
    expect(names.contains('Guitare'), isFalse);
    expect(names.contains('Support'), isFalse);
    expect(controller.visibleRows.whereType<ActionsLeafRow>(), isEmpty);

    final rouletteAfter = await controller.loadRouletteTargets(room);
    expect(rouletteAfter.map((n) => n.name), contains('Guitare'));
    expect((await engine.getNode(guitar.id)).name, 'Guitare');
  });

  test('V4-11 / C1: actions repliées ; déploiement progressif ; préservation', () async {
    final home = await engine.createUnderRoot(
      name: 'Appartement',
      type: NodeType.location,
    );
    final room = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
      parentId: home.id,
    );
    final support = await engine.createUnderRoot(
      name: 'Support',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final guitar = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: support.id,
    );
    await engine.createAction(targetNodeId: guitar.id, title: 'Accorder');
    await engine.createAction(targetNodeId: room.id, title: 'Ranger');

    await controller.reload();
    expect(
      controller.visibleRows.whereType<ActionsLeafRow>(),
      isEmpty,
      reason: 'intentions repliées à l’affichage initial',
    );
    expect(controller.isExpanded(support.id), isFalse);
    expect(
      controller.visibleRows
          .whereType<ActionsBranchRow>()
          .any((row) => row.node.id == support.id),
      isTrue,
      reason: 'contenant direct visible sous emplacement ouvert',
    );
    expect(
      controller.visibleRows
          .whereType<ActionsBranchRow>()
          .any((row) => row.node.id == guitar.id),
      isFalse,
      reason: 'pas de déploiement automatique jusqu’au bien porteur',
    );

    await controller.toggleExpanded(support.id);
    expect(
      controller.visibleRows
          .whereType<ActionsBranchRow>()
          .any((row) => row.node.id == guitar.id),
      isTrue,
    );
    expect(controller.visibleRows.whereType<ActionsLeafRow>(), isEmpty);

    await controller.toggleExpanded(guitar.id);
    expect(
      controller.visibleRows
          .whereType<ActionsLeafRow>()
          .map((row) => row.action.title),
      ['Accorder'],
    );

    await controller.toggleExpanded(room.id); // révèle actions d’emplacement
    expect(
      controller.visibleRows
          .whereType<ActionsLeafRow>()
          .map((row) => row.action.title)
          .toSet(),
      {'Accorder', 'Ranger'},
    );

    await controller.reload();
    expect(controller.isExpanded(support.id), isTrue);
    expect(controller.isExpanded(guitar.id), isTrue);
    expect(controller.actionsRevealed(guitar.id), isTrue);
    expect(controller.actionsRevealed(room.id), isTrue);
    expect(controller.visibleRows.whereType<ActionsLeafRow>(), hasLength(2));
  });

  test('sélection hiérarchique : contenant = cible et porte d’accès', () async {
    final room = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
    );
    final outer = await engine.createUnderRoot(
      name: 'Coffre',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final inner = await engine.createUnderRoot(
      name: 'Boîte',
      type: NodeType.itemContainer,
      parentId: outer.id,
    );
    final jewel = await engine.createUnderRoot(
      name: 'Bijou',
      type: NodeType.item,
      parentId: inner.id,
    );

    await controller.reload();

    final fromRoom = await controller.loadHierarchicalTargets(room);
    expect(
      fromRoom.map((o) => o.node.id).toList(),
      [outer.id, inner.id, jewel.id],
    );

    final fromOuter = await controller.loadHierarchicalTargets(
      outer,
      includeScope: true,
    );
    expect(
      fromOuter.map((o) => o.node.id).toList(),
      [outer.id, inner.id, jewel.id],
    );

    await controller.createActionForGoods(outer);
    await controller.createActionForGoods(jewel);

    final leaves = controller.visibleRows.whereType<ActionsLeafRow>().toList();
    expect(leaves.map((l) => l.action.targetNodeId).toSet(), {
      outer.id,
      jewel.id,
    });
    final branchNames = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((r) => r.node.name)
        .toSet();
    expect(branchNames.contains('Boîte'), isTrue);
    expect(branchNames.contains('Bijou'), isTrue);
  });
}
