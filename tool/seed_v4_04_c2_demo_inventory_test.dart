/// Generates the V4-04-C2 demo `.invbackup` via InventoryEngine.
///
/// Run: `flutter test tool/seed_v4_04_c2_demo_inventory_test.dart`
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import 'package:path/path.dart' as p;

void main() {
  test('seed V4-04-C2 demo inventory and write invbackup', () async {
    final outDir = Directory(p.join('dist', 'android', 'demo-v4-04-c2'));
    outDir.createSync(recursive: true);
    final dbPath = p.join(outDir.path, 'inventory-demo.sqlite');
    final backupPath = p.join(
      outDir.path,
      'inventory-v4-04-c2-demo-reference.invbackup',
    );
    final dbFile = File(dbPath);
    if (dbFile.existsSync()) dbFile.deleteSync();

    final database = InventoryDatabase(NativeDatabase(dbFile));
    final engine = InventoryEngine(database);
    addTearDown(database.close);

    await _buildDemo(engine);

    final exporter = BackupExporter(
      database,
      temporaryDirectory: () async => outDir,
    );
    final bytes = await exporter.buildFileBytes();
    await File(backupPath).writeAsBytes(bytes, flush: true);

    final actions = await engine.listActions();
    final reminders = await engine.listReminders();
    expect(actions.length, 5);
    expect(reminders.length, 7);
    expect(File(backupPath).existsSync(), isTrue);
    // ignore: avoid_print
    print('Wrote $backupPath (${bytes.length} bytes)');
  });
}

Future<void> _buildDemo(InventoryEngine engine) async {
  final goodsRoot = await engine.ensurePermanentRoot(
    space: InventorySpace.goods,
  );
  final stockRoot = await engine.ensurePermanentRoot(
    space: InventorySpace.stock,
  );
  final toBuyRoot = await engine.ensurePermanentRoot(
    space: InventorySpace.toBuy,
  );

  final appartement = await engine.createNode(
    name: 'Appartement',
    type: NodeType.location,
    parentId: goodsRoot.id,
  );
  final chambre = await engine.createNode(
    name: 'Chambre',
    type: NodeType.location,
    parentId: appartement.id,
  );
  final support = await engine.createNode(
    name: 'Support',
    type: NodeType.itemContainer,
    parentId: chambre.id,
  );
  final guitare = await engine.createNode(
    name: 'Guitare',
    type: NodeType.item,
    parentId: support.id,
    valuation: const FinancialValuation(65000),
  );
  final ordinateur = await engine.createNode(
    name: 'Ordinateur',
    type: NodeType.item,
    parentId: chambre.id,
    valuation: const FinancialValuation(90000),
  );
  final cuisineGoods = await engine.createNode(
    name: 'Cuisine',
    type: NodeType.location,
    parentId: appartement.id,
  );
  final cafetiere = await engine.createNode(
    name: 'Cafetière',
    type: NodeType.item,
    parentId: cuisineGoods.id,
    valuation: const FinancialValuation(7000),
  );
  await engine.createNode(
    name: 'Poêle en fonte',
    type: NodeType.item,
    parentId: cuisineGoods.id,
    valuation: const SentimentalValuation(3),
  );

  final voiture = await engine.createNode(
    name: 'Voiture',
    type: NodeType.location,
    parentId: goodsRoot.id,
  );
  final coffre = await engine.createNode(
    name: 'Coffre',
    type: NodeType.location,
    parentId: voiture.id,
  );
  final trousse = await engine.createNode(
    name: 'Trousse à outils',
    type: NodeType.itemContainer,
    parentId: coffre.id,
  );
  await engine.createNode(
    name: 'Tournevis',
    type: NodeType.item,
    parentId: trousse.id,
    quantity: 3,
  );

  final cuisineStock = await engine.createNode(
    name: 'Cuisine',
    type: NodeType.location,
    space: InventorySpace.stock,
    parentId: stockRoot.id,
  );
  final cafe = await engine.createNode(
    name: 'Café',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: cuisineStock.id,
  );
  final riz = await engine.createNode(
    name: 'Riz',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: cuisineStock.id,
  );
  final huile = await engine.createNode(
    name: "Huile d'olive",
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: cuisineStock.id,
  );
  final farine = await engine.createNode(
    name: 'Farine',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: cuisineStock.id,
  );
  final sdb = await engine.createNode(
    name: 'Salle de bain',
    type: NodeType.location,
    space: InventorySpace.stock,
    parentId: stockRoot.id,
  );
  final savon = await engine.createNode(
    name: 'Savon',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: sdb.id,
  );
  final dentifrice = await engine.createNode(
    name: 'Dentifrice',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: sdb.id,
  );

  await engine.setStockLevel(cafe.id, StockLevel.half);
  await engine.setStockLevel(riz.id, StockLevel.full);
  await engine.setStockLevel(huile.id, StockLevel.quarter);
  await engine.setStockLevel(savon.id, StockLevel.half);
  await engine.setStockLevel(dentifrice.id, StockLevel.quarter);

  final appartementBuy = await engine.createNode(
    name: 'Appartement',
    type: NodeType.location,
    space: InventorySpace.toBuy,
    parentId: toBuyRoot.id,
  );
  final cordes = await engine.createNode(
    name: 'Cordes de guitare',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
    quantity: 1,
    targetPriceCents: 1500,
  );
  await engine.createNode(
    name: 'Lampe de bureau',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
    quantity: 1,
    targetPriceCents: 3500,
  );
  await engine.createNode(
    name: 'Serviettes',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
    quantity: 2,
    targetPriceCents: 750,
  );

  await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Changer les cordes',
  );
  final nettoyer = await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Nettoyer la guitare',
  );
  await engine.createAction(
    targetNodeId: cafetiere.id,
    title: 'Détartrer',
  );
  final pneus = await engine.createAction(
    targetNodeId: voiture.id,
    title: 'Vérifier les pneus',
  );
  await engine.createAction(
    targetNodeId: voiture.id,
    title: "Changer l'huile",
  );

  await engine.configureNodeReminder(ordinateur.id, enabled: true);
  await engine.configureNodeReminder(
    cafe.id,
    intervalDays: 3,
    enabled: true,
  );
  await engine.configureNodeReminder(farine.id, enabled: true);
  await engine.setStockLevel(farine.id, StockLevel.empty);
  await engine.configureNodeReminder(savon.id, enabled: false);
  await engine.configureNodeReminder(cordes.id, enabled: true);
  await engine.configureActionReminder(
    nettoyer.id,
    intervalDays: 14,
    enabled: true,
  );
  await engine.configureActionReminder(
    pneus.id,
    intervalDays: 7,
    enabled: true,
  );
}
