import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/inventory_name.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/domain/system_locations.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  late Directory directory;
  late String path;
  late InventoryDatabase database;
  late InventoryEngine engine;
  late InventoryNode root;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('inventory_act03_');
    path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    database = InventoryDatabase(NativeDatabase(File(path)));
    engine = InventoryEngine(database, clock: () => DateTime.utc(2026, 12, 14));
    root = await engine.goodsRoot();
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  group('InventoryName.uniquenessKey (R5)', () {
    test('neutralise casse, accents et espaces', () {
      expect(
        InventoryName.uniquenessKey('  Café  '),
        InventoryName.uniquenessKey('cafe'),
      );
      expect(
        InventoryName.uniquenessKey('Guitare'),
        InventoryName.uniquenessKey('guitare'),
      );
    });

    test('préserve des noms réellement distincts', () {
      expect(
        InventoryName.uniquenessKey('Guitare'),
        isNot(InventoryName.uniquenessKey('Guitare électrique')),
      );
    });
  });

  group('Unicité biens / biens-contenants', () {
    test('refuse un doublon entre emplacements différents', () async {
      final room = await engine.createNode(
        name: 'Chambre',
        type: NodeType.location,
        parentId: root.id,
      );
      final garage = await engine.createNode(
        name: 'Garage',
        type: NodeType.location,
        parentId: root.id,
      );
      await engine.createNode(
        name: 'Guitare',
        type: NodeType.item,
        parentId: room.id,
      );

      await expectLater(
        engine.createNode(
          name: 'guitaré',
          type: NodeType.itemContainer,
          parentId: garage.id,
        ),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.duplicateGoodsName,
          ),
        ),
      );
    });

    test('refuse un renommage vers un nom existant', () async {
      final room = await engine.createNode(
        name: 'Salon',
        type: NodeType.location,
        parentId: root.id,
      );
      await engine.createNode(
        name: 'Lampe',
        type: NodeType.item,
        parentId: room.id,
      );
      final other = await engine.createNode(
        name: 'Vase',
        type: NodeType.item,
        parentId: room.id,
      );

      await expectLater(
        engine.renameNode(other.id, 'lampe'),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.duplicateGoodsName,
          ),
        ),
      );
    });

    test('accepte des noms distincts et les emplacements homonymes', () async {
      final a = await engine.createNode(
        name: 'Bureau',
        type: NodeType.location,
        parentId: root.id,
      );
      await engine.createNode(
        name: 'Bureau',
        type: NodeType.location,
        parentId: root.id,
      );
      await engine.createNode(
        name: 'Chaise',
        type: NodeType.item,
        parentId: a.id,
      );
      await engine.createNode(
        name: 'Chaise de bureau',
        type: NodeType.item,
        parentId: a.id,
      );
    });

    test('préserve les doublons historiques sans fusion', () async {
      final room = await engine.createNode(
        name: 'Cave',
        type: NodeType.location,
        parentId: root.id,
      );
      final a = await engine.createNode(
        name: 'Jarre A',
        type: NodeType.item,
        parentId: room.id,
      );
      final b = await engine.createNode(
        name: 'Jarre B',
        type: NodeType.item,
        parentId: room.id,
      );
      // Historical coexisting duplicates — raw UPDATE, no domain auto-fix.
      await (database.update(database.nodes)
            ..where((n) => n.id.equals(a.id)))
          .write(const NodesCompanion(name: Value('Jarre')));
      await (database.update(database.nodes)
            ..where((n) => n.id.equals(b.id)))
          .write(const NodesCompanion(name: Value('Jarre')));

      final kept = await engine.renameNode(a.id, 'Jarre');
      expect(kept.name, 'Jarre');
      final children = await engine.getChildren(room.id);
      expect(children.where((n) => n.name == 'Jarre').length, 2);

      await expectLater(
        engine.createNode(
          name: 'Jarre',
          type: NodeType.item,
          parentId: room.id,
        ),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.duplicateGoodsName,
          ),
        ),
      );
    });

    test('Stock et À acheter restent hors règle', () async {
      final stockRoot = await engine.stockRoot();
      final toBuyRoot = await engine.toBuyRoot();
      await engine.createNode(
        name: 'Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: stockRoot.id,
      );
      await engine.createNode(
        name: 'Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: stockRoot.id,
      );
      await engine.createNode(
        name: 'Riz',
        type: NodeType.item,
        space: InventorySpace.toBuy,
        parentId: toBuyRoot.id,
      );
    });
  });

  group('Emplacement système À classer', () {
    test('identité, ordre, visibilité et protections', () async {
      final childrenEmpty = await engine.getChildren(root.id);
      expect(
        childrenEmpty.any(SystemLocations.isUnfiledGoodsNode),
        isFalse,
      );

      final unfiled = await engine.ensureUnfiledGoodsLocation();
      expect(unfiled.id, SystemLocations.unfiledGoodsId);
      expect(unfiled.name, SystemLocations.unfiledGoodsName);
      expect(unfiled.parentId, PermanentRoots.goodsId);
      expect(unfiled.siblingOrder, 0);

      // Still empty → hidden under Inventaire.
      final stillHidden = await engine.getChildren(root.id);
      expect(
        stillHidden.any((n) => n.id == SystemLocations.unfiledGoodsId),
        isFalse,
      );

      final item = await engine.createNode(
        name: 'Objet à classer',
        type: NodeType.item,
        parentId: unfiled.id,
      );

      final visible = await engine.getChildren(root.id);
      expect(visible.first.id, SystemLocations.unfiledGoodsId);
      expect(visible.first.siblingOrder, 0);

      await expectLater(
        engine.renameNode(unfiled.id, 'Autre'),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.systemLocationProtected,
          ),
        ),
      );
      await expectLater(
        engine.moveNode(unfiled.id, root.id),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.systemLocationProtected,
          ),
        ),
      );
      await expectLater(
        engine.deleteNodePermanently(unfiled.id),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.systemLocationProtected,
          ),
        ),
      );
      await expectLater(
        engine.convertLocationToItemContainer(unfiled.id),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.systemLocationProtected,
          ),
        ),
      );

      final room = await engine.createNode(
        name: 'Salon',
        type: NodeType.location,
        parentId: root.id,
      );
      await engine.moveNode(item.id, room.id);

      final afterMove = await engine.getChildren(root.id);
      expect(
        afterMove.any((n) => n.id == SystemLocations.unfiledGoodsId),
        isFalse,
      );

      final parentId = await engine.resolveAutomaticGoodsParentId();
      expect(parentId, SystemLocations.unfiledGoodsId);
      final reappeared = await engine.getChildren(root.id);
      // Still empty until a child is placed again — resolve ensure does not
      // force visibility without content.
      expect(
        reappeared.any((n) => n.id == SystemLocations.unfiledGoodsId),
        isFalse,
      );

      await engine.createNode(
        name: 'Nouveau',
        type: NodeType.item,
        parentId: parentId,
      );
      final shown = await engine.getChildren(root.id);
      expect(shown.first.id, SystemLocations.unfiledGoodsId);
    });

    test('reorder pin « À classer » en tête', () async {
      final unfiled = await engine.ensureUnfiledGoodsLocation();
      await engine.createNode(
        name: 'X',
        type: NodeType.item,
        parentId: unfiled.id,
      );
      final a = await engine.createNode(
        name: 'A',
        type: NodeType.location,
        parentId: root.id,
      );
      final b = await engine.createNode(
        name: 'B',
        type: NodeType.location,
        parentId: root.id,
      );

      await engine.reorderSiblings(
        space: InventorySpace.goods,
        parentId: root.id,
        orderedIds: [a.id, b.id, unfiled.id],
      );
      final ordered = await engine.getChildren(root.id);
      expect(ordered.map((n) => n.id).toList(), [unfiled.id, a.id, b.id]);
    });
  });
}
