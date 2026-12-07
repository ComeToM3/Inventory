/// Generates the V4-05-C6 representative demo `.invbackup` via InventoryEngine.
///
/// Coverage: Biens, Stock, À acheter, Actions (manual + objective, notes).
/// Reminders **only on Actions** (V4-05-C6) with multi-state week anchors.
///
/// Run: `flutter test tool/seed_v4_05_c6_demo_inventory_test.dart`
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import 'package:path/path.dart' as p;

void main() {
  test('seed V4-05-C6 demo inventory and write invbackup', () async {
    final outDir = Directory(p.join('dist', 'android', 'demo-v4-05-c6'));
    outDir.createSync(recursive: true);
    final dbPath = p.join(outDir.path, 'inventory-demo.sqlite');
    final backupPath = p.join(
      outDir.path,
      'inventory-v4-05-c6-demo-reference.invbackup',
    );
    final dbFile = File(dbPath);
    if (dbFile.existsSync()) dbFile.deleteSync();

    var now = DateTime.now();
    final database = InventoryDatabase(NativeDatabase(dbFile));
    final engine = InventoryEngine(database, clock: () => now);
    addTearDown(database.close);

    await _buildDemo(engine, setNow: (value) => now = value);

    final exporter = BackupExporter(
      database,
      temporaryDirectory: () async => outDir,
    );
    final bytes = await exporter.buildFileBytes();
    await File(backupPath).writeAsBytes(bytes, flush: true);

    final actions = await engine.listActions();
    final reminders = await engine.listReminders();
    final bell = await engine.listBellReminders();
    expect(actions.length, greaterThanOrEqualTo(8));
    expect(actions.any((a) => a.hasNotes), isTrue);
    expect(actions.any((a) => a.origin != ActionOrigin.manual), isTrue);
    expect(reminders.length, greaterThanOrEqualTo(6));
    expect(reminders.every((r) => r.actionId != null), isTrue);
    expect(reminders.every((r) => r.nodeId == null), isTrue);
    expect(bell, isNotEmpty);
    expect(File(backupPath).existsSync(), isTrue);
    // ignore: avoid_print
    print(
      'Wrote $backupPath (${bytes.length} bytes); '
      'actions=${actions.length} reminders=${reminders.length} '
      'bell=${bell.length}',
    );
  });
}

Future<void> _buildDemo(
  InventoryEngine engine, {
  required void Function(DateTime) setNow,
}) async {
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
    valuation: const SentimentalValuation(4),
  );
  final ordinateur = await engine.createNode(
    name: 'Ordinateur',
    type: NodeType.item,
    parentId: chambre.id,
    valuation: const FinancialValuation(45000),
    objective: ItemObjective.sell,
  );
  final vendreOrdinateur =
      (await engine.listActionsForTarget(ordinateur.id)).single;
  final cuisine = await engine.createNode(
    name: 'Cuisine',
    type: NodeType.location,
    parentId: appartement.id,
  );
  final cafetiere = await engine.createNode(
    name: 'Cafetière',
    type: NodeType.item,
    parentId: cuisine.id,
    valuation: const FinancialValuation(8900),
    objective: ItemObjective.repair,
  );
  final album = await engine.createNode(
    name: 'Album photos',
    type: NodeType.item,
    parentId: chambre.id,
    valuation: const SentimentalValuation(5),
  );
  final garage = await engine.createNode(
    name: 'Garage',
    type: NodeType.location,
    parentId: appartement.id,
  );
  final voiture = await engine.createNode(
    name: 'Voiture',
    type: NodeType.item,
    parentId: garage.id,
    valuation: const FinancialValuation(250000),
  );

  final gardeManger = await engine.createNode(
    name: 'Garde-manger',
    type: NodeType.location,
    space: InventorySpace.stock,
    parentId: stockRoot.id,
  );
  final cafe = await engine.createNode(
    name: 'Café',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: gardeManger.id,
  );
  final farine = await engine.createNode(
    name: 'Farine',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: gardeManger.id,
  );
  final riz = await engine.createNode(
    name: 'Riz',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: gardeManger.id,
  );
  final huile = await engine.createNode(
    name: 'Huile',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: gardeManger.id,
  );
  final salleDeBain = await engine.createNode(
    name: 'Salle de bain',
    type: NodeType.location,
    space: InventorySpace.stock,
    parentId: stockRoot.id,
  );
  final savon = await engine.createNode(
    name: 'Savon',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: salleDeBain.id,
  );
  final dentifrice = await engine.createNode(
    name: 'Dentifrice',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: salleDeBain.id,
  );

  await engine.setStockLevel(cafe.id, StockLevel.half);
  await engine.setStockLevel(farine.id, StockLevel.full);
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

  final changerCordes = await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Changer les cordes',
    notes: 'Commander le jeu 012–053 ; vérifier le sillet.',
  );
  final nettoyer = await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Nettoyer la guitare',
    notes: 'Attendre un week-end sans humidité.',
  );
  final detartrer = await engine.createAction(
    targetNodeId: cafetiere.id,
    title: 'Détartrer',
    notes: 'Vinaigre blanc + cycle à vide.',
  );
  final pneus = await engine.createAction(
    targetNodeId: voiture.id,
    title: 'Vérifier les pneus',
  );
  final huileAction = await engine.createAction(
    targetNodeId: voiture.id,
    title: "Changer l'huile",
  );
  final sauvegarder = await engine.createAction(
    targetNodeId: ordinateur.id,
    title: 'Sauvegarder les fichiers',
    notes: 'Disque externe dans le tiroir du bureau.',
  );
  final rangerAlbum = await engine.createAction(
    targetNodeId: album.id,
    title: 'Numériser l’album',
  );
  final inventaireStock = await engine.createAction(
    targetNodeId: cafetiere.id,
    title: 'Vérifier le stock de café',
    notes: 'Intention Stock portée par une action (C6).',
  );

  // Stock levels without node reminders (C6). Products remain for space coverage.
  await engine.setStockLevel(farine.id, StockLevel.empty);
  assert(cafe.id.isNotEmpty);
  assert(riz.id.isNotEmpty && huile.id.isNotEmpty);
  assert(savon.id.isNotEmpty && dentifrice.id.isNotEmpty);
  assert(cordes.id.isNotEmpty);

  final realNow = DateTime.now();

  // Bell-relevant (past first due).
  setNow(realNow.subtract(const Duration(days: 20)));
  await engine.configureActionReminder(
    nettoyer.id,
    intervalDays: 14,
    enabled: true,
  );
  setNow(realNow.subtract(const Duration(days: 16)));
  await engine.configureActionReminder(
    sauvegarder.id,
    intervalDays: 7,
    enabled: true,
  );
  setNow(realNow.subtract(const Duration(days: 12)));
  await engine.configureActionReminder(
    inventaireStock.id,
    intervalDays: 3,
    enabled: true,
  );
  setNow(realNow.subtract(const Duration(days: 10)));
  await engine.configureActionReminder(
    changerCordes.id,
    intervalDays: 7,
    enabled: true,
  );

  // Future / varied intervals for a week of observation.
  setNow(realNow);
  await engine.configureActionReminder(
    pneus.id,
    intervalDays: 7,
    enabled: true,
  );
  await engine.configureActionReminder(
    rangerAlbum.id,
    intervalDays: 7,
    enabled: true,
  );
  await engine.configureActionReminder(
    detartrer.id,
    intervalDays: 1,
    enabled: true,
  );
  await engine.configureActionReminder(
    huileAction.id,
    intervalDays: 2,
    enabled: true,
  );
  await engine.configureActionReminder(
    vendreOrdinateur.id,
    intervalDays: 30,
    enabled: false,
  );
}
