import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  late InventoryDatabase database;
  late InventoryEngine engine;

  setUp(() {
    database = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('ensurePermanentRoot est idempotent et seule racine active', () async {
    final a = await engine.goodsRoot();
    final b = await engine.goodsRoot();
    expect(a.id, PermanentRoots.goodsId);
    expect(b.id, a.id);
    expect(a.parentId, isNull);
    expect(a.type, NodeType.location);
    final roots = await engine.getRootLocations();
    expect(roots, hasLength(1));
    expect(roots.single.id, PermanentRoots.goodsId);
  });

  test('identifiant stable après renommage et déplacement', () async {
    final root = await engine.goodsRoot();
    final room = await engine.createUnderRoot(
      name: 'Salon',
      type: NodeType.location,
      parentId: root.id,
    );
    final box = await engine.createUnderRoot(
      name: 'Coffre',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final item = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      parentId: box.id,
      quantity: 1,
      valuation: const FinancialValuation(1000),
      iconKey: 'lamp',
    );
    final id = item.id;

    final renamed = await engine.renameNode(id, 'Lampe bureau');
    expect(renamed.id, id);
    expect(renamed.iconKey, 'lamp');

    final other = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
      parentId: root.id,
    );
    final movedBox = await engine.moveNode(box.id, other.id);
    expect(movedBox.id, box.id);
    final afterMove = await engine.getNode(id);
    expect(afterMove.id, id);
    expect(afterMove.parentId, box.id);
    expect(afterMove.iconKey, 'lamp');
    expect(nodeNames(await engine.getPath(id)).first, PermanentRoots.defaultName);
  });

  test('protection racine permanente et frontières d’espace', () async {
    final goods = await engine.goodsRoot();
    final stock = await engine.stockRoot();

    await expectLater(
      engine.deleteNodePermanently(goods.id),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.permanentRootProtected,
        ),
      ),
    );

    final kitchen = await engine.createUnderRoot(
      name: 'Cuisine',
      type: NodeType.location,
      space: InventorySpace.stock,
      parentId: stock.id,
    );
    await expectLater(
      engine.moveNode(kitchen.id, goods.id),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.spaceMismatch,
        ),
      ),
    );
  });

    test('schéma courant : base propre sans tables catégories / show_advanced', () async {
    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
        )
        .get();
    final names = tables.map((r) => r.read<String>('name')).toSet();
    expect(names.contains('nodes'), isTrue);
    expect(names.contains('node_documents'), isFalse);
    expect(names.contains('documents'), isTrue);
    expect(names.contains('categories'), isFalse);
    expect(names.contains('node_categories'), isFalse);
    // Schéma Drift courant (dérive documentée : l’attendu 21 était obsolète).
    expect(database.schemaVersion, 26);

    final cols = await database
        .customSelect('PRAGMA table_info(app_preferences)')
        .get();
    final colNames = cols.map((r) => r.read<String>('name')).toSet();
    expect(colNames.contains('show_advanced'), isFalse);
  });
}
