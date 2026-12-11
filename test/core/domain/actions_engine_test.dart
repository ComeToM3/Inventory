import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  late Directory directory;
  late String path;
  late InventoryDatabase database;
  late InventoryEngine engine;
  late InventoryNode home;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('inventory_actions_');
    path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    database = InventoryDatabase(NativeDatabase(File(path)));
    engine = InventoryEngine(
      database,
      clock: () => DateTime.utc(2026, 3, 5, 12),
    );
    await engine.goodsRoot();
    home = await engine.createUnderRoot(
      name: 'Appartement',
      type: NodeType.location,
    );
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test('associe plusieurs actions au même bien et refuse les orphelines',
      () async {
    final guitar = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: home.id,
    );

    final a1 = await engine.createAction(
      targetNodeId: guitar.id,
      title: 'Apprendre une chanson',
    );
    final a2 = await engine.createAction(
      targetNodeId: guitar.id,
      title: 'Changer les cordes',
    );
    final onLocation = await engine.createAction(
      targetNodeId: home.id,
      title: 'Faire le ménage',
    );

    expect(a1.targetNodeId, guitar.id);
    expect(a2.origin, ActionOrigin.manual);
    expect(onLocation.targetNodeId, home.id);

    final forGuitar = await engine.listActionsForTarget(guitar.id);
    expect(forGuitar.map((a) => a.title), [
      'Apprendre une chanson',
      'Changer les cordes',
    ]);

    await expectLater(
      engine.createAction(targetNodeId: 'missing', title: 'X'),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.nodeNotFound,
        ),
      ),
    );
  });

  test('objectifs : création, anti-doublon, changement et retrait manuel',
      () async {
    final item = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: home.id,
    );

    await engine.updateAndOptionallyMove(
      item.id,
      name: item.name,
      condition: item.condition,
      quantity: 1,
      valuation: item.valuation,
      isItem: true,
      newParentId: item.parentId,
      move: false,
      objective: ItemObjective.repair,
    );

    var actions = await engine.listActionsForTarget(item.id);
    expect(actions, hasLength(1));
    expect(actions.single.title, 'Réparer');
    expect(actions.single.origin, ActionOrigin.objectiveRepair);

    await engine.updateAndOptionallyMove(
      item.id,
      name: item.name,
      condition: item.condition,
      quantity: 1,
      valuation: item.valuation,
      isItem: true,
      newParentId: item.parentId,
      move: false,
      objective: ItemObjective.repair,
    );
    actions = await engine.listActionsForTarget(item.id);
    expect(actions, hasLength(1));
    final repairId = actions.single.id;

    final manual = await engine.createAction(
      targetNodeId: item.id,
      title: 'Réparer',
    );
    expect(manual.origin, ActionOrigin.manual);
    expect(manual.id, isNot(repairId));

    // Enrich the objective action, then change objective — same id / notes.
    await engine.updateAction(repairId, notes: 'Attendre le printemps');
    await engine.updateAndOptionallyMove(
      item.id,
      name: item.name,
      condition: item.condition,
      quantity: 1,
      valuation: item.valuation,
      isItem: true,
      newParentId: item.parentId,
      move: false,
      objective: ItemObjective.sell,
    );
    actions = await engine.listActionsForTarget(item.id);
    expect(actions.map((a) => a.origin).toSet(), {
      ActionOrigin.manual,
      ActionOrigin.objectiveSell,
    });
    expect(
      actions.any((a) => a.origin == ActionOrigin.objectiveRepair),
      isFalse,
    );

    final sell =
        actions.firstWhere((a) => a.origin == ActionOrigin.objectiveSell);
    expect(sell.id, repairId);
    expect(sell.title, 'Vendre');
    expect(sell.notes, 'Attendre le printemps');
    await engine.deleteAction(sell.id);

    final afterManualDelete = await engine.getNode(item.id);
    expect(afterManualDelete.objective, ItemObjective.sell);
    actions = await engine.listActionsForTarget(item.id);
    expect(
      actions.any((a) => a.origin == ActionOrigin.objectiveSell),
      isFalse,
    );

    await engine.updateAndOptionallyMove(
      item.id,
      name: item.name,
      condition: item.condition,
      quantity: 1,
      valuation: item.valuation,
      isItem: true,
      newParentId: item.parentId,
      move: false,
      objective: ItemObjective.sell,
    );
    actions = await engine.listActionsForTarget(item.id);
    expect(
      actions.any((a) => a.origin == ActionOrigin.objectiveSell),
      isFalse,
    );

    await engine.updateAndOptionallyMove(
      item.id,
      name: item.name,
      condition: item.condition,
      quantity: 1,
      valuation: item.valuation,
      isItem: true,
      newParentId: item.parentId,
      move: false,
      objective: ItemObjective.none,
    );
    final remaining = await engine.listActionsForTarget(item.id);
    expect(remaining.map((a) => a.id), [manual.id]);
  });

  test('refuse withdraw/delete tant que des actions existent dans le sous-arbre',
      () async {
    final room = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
      parentId: home.id,
    );
    final coat = await engine.createUnderRoot(
      name: 'Manteau',
      type: NodeType.item,
      parentId: room.id,
    );
    await engine.createAction(targetNodeId: coat.id, title: 'Nettoyer');

    await expectLater(
      engine.withdrawItem(coat.id, WithdrawalReason.loss),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.nodeHasActions,
        ),
      ),
    );
    await expectLater(
      engine.deleteNodePermanently(coat.id),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.nodeHasActions,
        ),
      ),
    );
    // Ancestor with only one child still blocked by actions in subtree once
    // children-empty is satisfied — empty room after moving is not needed;
    // room has a child so nodeHasChildren wins first. Verify subtree helper.
    expect(await engine.nodeOrSubtreeHasActions(room.id), isTrue);
    expect(await engine.nodeOrSubtreeHasActions(home.id), isTrue);

    final actions = await engine.listActionsForTarget(coat.id);
    await engine.deleteAction(actions.single.id);
    expect(await engine.nodeOrSubtreeHasActions(room.id), isFalse);
    await engine.withdrawItem(coat.id, WithdrawalReason.loss);
  });

  test('création combinée contexte + action reste atomique', () async {
    final created = await engine.createActionWithNewGoodsContext(
      contextName: 'Lampe',
      contextType: NodeType.item,
      parentId: home.id,
      actionTitle: 'Changer l’ampoule',
    );
    expect(created.node.name, 'Lampe');
    expect(created.action.targetNodeId, created.node.id);
    expect(await engine.listActions(), hasLength(1));
  });

  test('création initiale avec objectif produit une action sans rappel', () async {
    final node = await engine.createUnderRoot(
      name: 'Chaise',
      type: NodeType.item,
      parentId: home.id,
      objective: ItemObjective.donate,
    );
    final actions = await engine.listActionsForTarget(node.id);
    expect(actions, hasLength(1));
    expect(actions.single.origin, ActionOrigin.objectiveDonate);
    expect(actions.single.title, 'Donner');
  });
}
