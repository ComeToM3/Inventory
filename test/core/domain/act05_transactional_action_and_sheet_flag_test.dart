import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_contract.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/system_locations.dart';
import 'package:path/path.dart' as p;

import '../../helpers/engine_fixtures.dart';

void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  final fixedNow = DateTime.utc(2026, 12, 14, 21);
  var seq = 500;

  setUp(() {
    db = InventoryDatabase(NativeDatabase.memory());
    seq = 500;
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

  test('création action sur bien existant admissible', () async {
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

    final action = await engine.createAction(
      targetNodeId: lamp.id,
      title: 'Changer l’ampoule',
    );

    expect(action.targetNodeId, lamp.id);
    expect(action.origin, ActionOrigin.manual);
    expect(action.awaitingSheetConsultation, isFalse);
    expect((await engine.getNode(lamp.id)).awaitingSheetConsultation, isFalse);
  });

  test(
    'création transactionnelle bien simple + action → À classer',
    () async {
      final created = await engine.createActionWithNewSimpleGoods(
        goodsName: 'Tournevis',
        actionTitle: 'Ranger',
      );

      expect(created.node.name, 'Tournevis');
      expect(created.node.type, NodeType.item);
      expect(created.node.parentId, SystemLocations.unfiledGoodsId);
      expect(created.node.awaitingSheetConsultation, isTrue);
      expect(created.action.targetNodeId, created.node.id);
      expect(created.action.awaitingSheetConsultation, isFalse);
      expect(await engine.listActions(), hasLength(1));
    },
  );

  test('création transactionnelle avec parent explicite', () async {
    final root = await engine.goodsRoot();
    final box = await engine.createUnderRoot(
      name: 'Boîte outils',
      type: NodeType.itemContainer,
      parentId: root.id,
    );

    final created = await engine.createActionWithNewSimpleGoods(
      goodsName: 'Marteau',
      parentId: box.id,
      actionTitle: 'Emprunter',
    );

    expect(created.node.parentId, box.id);
    expect(created.action.targetNodeId, created.node.id);
  });

  test('refus doublon lors de création Bien–Action', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Atelier',
      type: NodeType.location,
      parentId: root.id,
    );
    await engine.createUnderRoot(
      name: 'Perceuse',
      type: NodeType.item,
      parentId: room.id,
    );

    await expectLater(
      engine.createActionWithNewSimpleGoods(
        goodsName: 'perceuse',
        actionTitle: 'Réparer',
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
    final underRoom = await engine.getChildren(room.id);
    expect(underRoom.where((n) => n.type.isItem), hasLength(1));
    final unfiled = await engine.ensureUnfiledGoodsLocation();
    expect(await engine.getChildren(unfiled.id), isEmpty);
  });

  test('aucune création partielle si titre d’action invalide', () async {
    await expectLater(
      engine.createActionWithNewSimpleGoods(
        goodsName: 'Clé Allen',
        actionTitle: '   ',
      ),
      throwsA(isA<InventoryException>()),
    );
    expect(await engine.listActions(), isEmpty);
    final unfiled = await engine.ensureUnfiledGoodsLocation();
    final under = await engine.getChildren(unfiled.id);
    expect(under, isEmpty);
  });

  test('listGoodsNameMatches expose identité et contexte', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Garage',
      type: NodeType.location,
      parentId: root.id,
    );
    final item = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: room.id,
    );

    final matches = await engine.listGoodsNameMatches('velo');
    expect(matches, hasLength(1));
    expect(matches.single.node.id, item.id);
    expect(matches.single.parentName, 'Garage');
    expect(matches.single.pathLabels, contains('Vélo'));
    expect(matches.single.pathLabels, contains('Garage'));
  });

  test('objectif pose awaiting sur l’action, pas association silencieuse', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Séjour',
      type: NodeType.location,
      parentId: root.id,
    );
    final chair = await engine.createUnderRoot(
      name: 'Chaise',
      type: NodeType.item,
      parentId: room.id,
      objective: ItemObjective.sell,
    );
    final actions = await engine.listActionsForTarget(chair.id);
    expect(actions.single.awaitingSheetConsultation, isTrue);
    expect(chair.awaitingSheetConsultation, isFalse);
  });

  test('cycle de vie fiche non consultée nœud et action', () async {
    final created = await engine.createActionWithNewSimpleGoods(
      goodsName: 'Scie',
      actionTitle: 'Affûter',
      actionAwaitingSheetConsultation: true,
    );
    expect(created.node.awaitingSheetConsultation, isTrue);
    expect(created.action.awaitingSheetConsultation, isTrue);

    final clearedNode = await engine.markNodeSheetConsulted(created.node.id);
    expect(clearedNode.awaitingSheetConsultation, isFalse);
    final againNode = await engine.markNodeSheetConsulted(created.node.id);
    expect(againNode.awaitingSheetConsultation, isFalse);

    final clearedAction =
        await engine.markActionSheetConsulted(created.action.id);
    expect(clearedAction.awaitingSheetConsultation, isFalse);
  });

  test('éléments antérieurs migrés restent consultés (défaut false)', () async {
    // New DB schema 24: insert without flag → default false.
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Cave',
      type: NodeType.location,
      parentId: root.id,
    );
    final node = await engine.createUnderRoot(
      name: 'Ancien',
      type: NodeType.item,
      parentId: room.id,
    );
    expect(node.awaitingSheetConsultation, isFalse);
  });

  test('sauvegarde / restauration conserve awaiting_sheet_consultation', () async {
    final temp = Directory.systemTemp.createTempSync('inventory_act05_bk_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final created = await engine.createActionWithNewSimpleGoods(
      goodsName: 'Lime',
      actionTitle: 'Nettoyer',
      actionAwaitingSheetConsultation: true,
    );
    expect(created.node.awaitingSheetConsultation, isTrue);
    expect(created.action.awaitingSheetConsultation, isTrue);

    final exporter = BackupExporter(
      db,
      clock: () => fixedNow,
      temporaryDirectory: () async => temp,
    );
    final bytes = await exporter.buildFileBytes();
    expect(backupDataSchemaVersion, 10);

    final targetDb = InventoryDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await targetDb.close();
    });
    final target = InventoryEngine(
      targetDb,
      clock: () => fixedNow,
      generateId: () =>
          '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}',
    );
    await target.goodsRoot();

    final restorer = BackupRestorer(
      targetDb,
      temporaryDirectory: () async =>
          Directory(p.join(temp.path, 'restore'))..createSync(),
    );
    final prepared = await restorer.prepare(bytes);
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final restoredNode = await target.getNode(created.node.id);
    final restoredAction = await target.getAction(created.action.id);
    expect(restoredNode.awaitingSheetConsultation, isTrue);
    expect(restoredAction.awaitingSheetConsultation, isTrue);
    expect(restoredNode.parentId, SystemLocations.unfiledGoodsId);
    expect(restoredAction.targetNodeId, restoredNode.id);
  });

  test('« À classer » reste sans pose d’indicateur', () async {
    final unfiled = await engine.ensureUnfiledGoodsLocation();
    expect(unfiled.awaitingSheetConsultation, isFalse);
  });
}
