import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/actions_tree_controller.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';

import '../../helpers/engine_fixtures.dart';

void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  final fixedNow = DateTime.utc(2026, 12, 15, 16);
  var seq = 900;

  setUp(() {
    db = InventoryDatabase(NativeDatabase.memory());
    seq = 900;
    engine = InventoryEngine(
      db,
      clock: () => fixedNow,
      generateId: () =>
          '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}',
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('leveur nœud : markSheetConsulted via contrôleur arbre', () async {
    final tree = InventoryTreeController(engine, space: InventorySpace.goods);
    addTearDown(tree.dispose);
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Salon',
      type: NodeType.location,
      parentId: root.id,
    );
    final created = await tree.createNodeAt(
      name: 'Lampe',
      type: NodeType.item,
      parentId: room.id,
      awaitingSheetConsultation: true,
    );
    expect(created.awaitingSheetConsultation, isTrue);

    final cleared = await tree.markSheetConsulted(created.id);
    expect(cleared.awaitingSheetConsultation, isFalse);
    expect(
      (await engine.getNode(created.id)).awaitingSheetConsultation,
      isFalse,
    );
  });

  test('leveur action : markSheetConsulted via contrôleur Actions', () async {
    final actions = ActionsTreeController(engine);
    addTearDown(actions.dispose);
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Atelier',
      type: NodeType.location,
      parentId: root.id,
    );
    final tool = await engine.createUnderRoot(
      name: 'Perceuse',
      type: NodeType.item,
      parentId: room.id,
    );
    final sister = await actions.createActionForGoods(
      tool,
      title: 'Affûter',
      awaitingSheetConsultation: true,
    );
    expect(sister.awaitingSheetConsultation, isTrue);

    final cleared = await actions.markSheetConsulted(sister.id);
    expect(cleared.awaitingSheetConsultation, isFalse);
  });

  test('objectif pose sur action ; fiche non présentée sur bien', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
      parentId: root.id,
    );
    final chair = await engine.createUnderRoot(
      name: 'Chaise',
      type: NodeType.item,
      parentId: room.id,
      objective: ItemObjective.sell,
    );
    expect(chair.awaitingSheetConsultation, isFalse);
    final action = (await engine.listActionsForTarget(chair.id)).single;
    expect(action.awaitingSheetConsultation, isTrue);
  });

  test('création fiche (défaut) ne pose pas l’indicateur', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Cuisine',
      type: NodeType.location,
      parentId: root.id,
    );
    final pot = await engine.createUnderRoot(
      name: 'Casserole',
      type: NodeType.item,
      parentId: room.id,
    );
    expect(pot.awaitingSheetConsultation, isFalse);
  });
}
