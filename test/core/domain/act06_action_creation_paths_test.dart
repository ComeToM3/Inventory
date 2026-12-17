import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/actions_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/system_locations.dart';

import '../../helpers/engine_fixtures.dart';

void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  late ActionsTreeController controller;
  final fixedNow = DateTime.utc(2026, 12, 14, 22);
  var seq = 700;

  setUp(() {
    db = InventoryDatabase(NativeDatabase.memory());
    seq = 700;
    engine = InventoryEngine(
      db,
      clock: () => fixedNow,
      generateId: () =>
          '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}',
    );
    controller = ActionsTreeController(engine);
  });

  tearDown(() async {
    controller.dispose();
    await db.close();
  });

  test('loadAllAdmissibleGoodsTargets traverse emplacements', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Salon',
      type: NodeType.location,
      parentId: root.id,
    );
    final lamp = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      parentId: room.id,
    );

    final options = await controller.loadAllAdmissibleGoodsTargets();
    final ids = options.map((o) => o.node.id).toSet();
    expect(ids.contains(room.id), isTrue);
    expect(ids.contains(lamp.id), isTrue);
    expect(
      options.any((o) => o.node.id == lamp.id && o.depth > 0),
      isTrue,
    );
  });

  test('création action sur bien existant sans préremplir le titre', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Bureau',
      type: NodeType.location,
      parentId: root.id,
    );
    final desk = await engine.createUnderRoot(
      name: 'Bureau',
      type: NodeType.item,
      parentId: room.id,
    );

    final action = await controller.createActionForGoods(
      desk,
      title: 'Ranger',
    );
    expect(action.title, 'Ranger');
    expect(action.targetNodeId, desk.id);
    expect(action.awaitingSheetConsultation, isFalse);
    expect((await engine.getNode(desk.id)).objective, ItemObjective.none);
  });

  test('création transactionnelle bien + action via contrôleur', () async {
    final created = await controller.createActionWithNewSimpleGoods(
      goodsName: 'Tournevis',
      actionTitle: 'Acheter embouts',
    );
    expect(created.node.parentId, SystemLocations.unfiledGoodsId);
    expect(created.node.awaitingSheetConsultation, isTrue);
    expect(created.action.awaitingSheetConsultation, isFalse);
    expect(created.action.title, 'Acheter embouts');

    final leaves =
        controller.visibleRows.whereType<ActionsLeafRow>().toList();
    expect(leaves.any((l) => l.action.id == created.action.id), isTrue);
  });

  test('conflit de nom refuse la création partielle', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Cave',
      type: NodeType.location,
      parentId: root.id,
    );
    await engine.createUnderRoot(
      name: 'Scie',
      type: NodeType.item,
      parentId: room.id,
    );

    await expectLater(
      controller.createActionWithNewSimpleGoods(
        goodsName: 'scie',
        actionTitle: 'Affûter',
      ),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.duplicateGoodsName,
        ),
      ),
    );
    expect(await engine.listActions(), isEmpty);
  });

  test('sœur : awaitingSheetConsultation posé', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Garage',
      type: NodeType.location,
      parentId: root.id,
    );
    final bike = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: room.id,
    );
    await controller.createActionForGoods(bike, title: 'Gonfler');
    final sister = await controller.createActionForGoods(
      bike,
      title: 'Graisser',
      awaitingSheetConsultation: true,
    );
    expect(sister.awaitingSheetConsultation, isTrue);
    expect(sister.targetNodeId, bike.id);
    expect((await engine.getNode(bike.id)).objective, ItemObjective.none);
  });

  test('listGoodsNameMatches pour association explicite', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Entrée',
      type: NodeType.location,
      parentId: root.id,
    );
    final coat = await engine.createUnderRoot(
      name: 'Manteau',
      type: NodeType.item,
      parentId: room.id,
    );
    final matches = await engine.listGoodsNameMatches('manteau');
    expect(matches.single.node.id, coat.id);
    expect(matches.single.parentName, 'Entrée');
  });
}
