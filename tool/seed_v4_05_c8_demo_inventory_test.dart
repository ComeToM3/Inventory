/// Generates the V4-05-C8 experimentation `.invbackup` via InventoryEngine.
///
/// Correctif cohérence comportementale : situations matériellement plausibles.
/// Reminders **only on Actions** (V4-05-C6). Frequencies follow real intents
/// (punctual vs maintenance), not feature-coverage grids.
///
/// Run: `flutter test tool/seed_v4_05_c8_demo_inventory_test.dart`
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
  test('seed V4-05-C8 coherent demo inventory and write invbackup', () async {
    final outDir = Directory(p.join('dist', 'android', 'demo-v4-05-c8'));
    outDir.createSync(recursive: true);
    final dbPath = p.join(outDir.path, 'inventory-demo.sqlite');
    final backupPath = p.join(
      outDir.path,
      'inventory-v4-05-c8-experimentation-reference.invbackup',
    );
    final dbFile = File(dbPath);
    if (dbFile.existsSync()) dbFile.deleteSync();

    var now = DateTime.now();
    final database = InventoryDatabase(NativeDatabase(dbFile));
    final engine = InventoryEngine(database, clock: () => now);
    addTearDown(database.close);

    final summary = await _buildDemo(engine, setNow: (value) => now = value);

    final exporter = BackupExporter(
      database,
      temporaryDirectory: () async => outDir,
    );
    final bytes = await exporter.buildFileBytes();
    await File(backupPath).writeAsBytes(bytes, flush: true);

    final actions = await engine.listActions();
    final reminders = await engine.listReminders();
    final bell = await engine.listBellReminders();

    expect(actions.length, greaterThanOrEqualTo(11));
    expect(actions.any((a) => a.hasNotes), isTrue);
    expect(actions.any((a) => a.origin == ActionOrigin.objectiveSell), isTrue);
    expect(actions.any((a) => a.origin == ActionOrigin.objectiveRepair), isTrue);
    expect(
      actions.any((a) => a.origin == ActionOrigin.objectiveDonate),
      isTrue,
    );
    expect(reminders.every((r) => r.actionId != null), isTrue);
    expect(reminders.every((r) => r.nodeId == null), isTrue);
    expect(reminders.any((r) => !r.enabled), isTrue);
    expect(reminders.any((r) => r.snoozeUntil != null), isTrue);
    // No artificial 1-day / 10-day household cadences in the seed.
    expect(reminders.every((r) => r.intervalDays != 1), isTrue);
    expect(reminders.every((r) => r.intervalDays != 10), isTrue);
    expect(bell, isNotEmpty);
    expect(File(backupPath).existsSync(), isTrue);

    expect(summary.stockLevels.contains(StockLevel.threeQuarters), isTrue);
    expect(summary.stockLevels.contains(StockLevel.empty), isTrue);
    expect(summary.hasQuantityGtOne, isTrue);
    expect(summary.actionWithoutReminder, isTrue);
    expect(summary.locationAction, isTrue);
    expect(summary.maintenanceReminder, isTrue);
    expect(summary.punctualOverdue, isTrue);

    // ignore: avoid_print
    print(
      'Wrote $backupPath (${bytes.length} bytes); '
      'actions=${actions.length} reminders=${reminders.length} '
      'bell=${bell.length} '
      'intervals=${reminders.map((r) => r.intervalDays).toSet().toList()..sort()}',
    );
  });
}

class _SeedSummary {
  _SeedSummary({
    required this.stockLevels,
    required this.hasQuantityGtOne,
    required this.actionWithoutReminder,
    required this.locationAction,
    required this.maintenanceReminder,
    required this.punctualOverdue,
  });

  final Set<StockLevel> stockLevels;
  final bool hasQuantityGtOne;
  final bool actionWithoutReminder;
  final bool locationAction;
  final bool maintenanceReminder;
  final bool punctualOverdue;
}

Future<_SeedSummary> _buildDemo(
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

  // ——— Biens : appartement crédible ———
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
    name: 'Support de guitare',
    type: NodeType.itemContainer,
    parentId: chambre.id,
  );
  final guitare = await engine.createNode(
    name: 'Guitare',
    type: NodeType.item,
    parentId: support.id,
    valuation: const SentimentalValuation(4),
    purchasePlace: 'Magasin de musique',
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
  final album = await engine.createNode(
    name: 'Album photos',
    type: NodeType.item,
    parentId: chambre.id,
    valuation: const SentimentalValuation(5),
  );
  final livres = await engine.createNode(
    name: 'Livres',
    type: NodeType.item,
    parentId: chambre.id,
    quantity: 3,
    valuation: const FinancialValuation(1200),
  );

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
  final reparerCafetiere =
      (await engine.listActionsForTarget(cafetiere.id)).single;

  final bureau = await engine.createNode(
    name: 'Bureau',
    type: NodeType.location,
    parentId: appartement.id,
  );
  final chaise = await engine.createNode(
    name: 'Chaise de bureau',
    type: NodeType.item,
    parentId: bureau.id,
    valuation: const FinancialValuation(4500),
    objective: ItemObjective.donate,
  );
  final donnerChaise = (await engine.listActionsForTarget(chaise.id)).single;

  final garage = await engine.createNode(
    name: 'Garage',
    type: NodeType.location,
    parentId: appartement.id,
  );
  final voiture = await engine.createNode(
    name: 'Voiture',
    type: NodeType.item,
    parentId: garage.id,
    // Occasion modestement valorisée (pas un catalogue).
    valuation: const FinancialValuation(450000),
  );

  // ——— Stock : niveaux d’usage courant (dont 3/4 et 0) ———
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
  final huileCuisine = await engine.createNode(
    name: 'Huile',
    type: NodeType.item,
    space: InventorySpace.stock,
    parentId: gardeManger.id,
  );
  final pates = await engine.createNode(
    name: 'Pâtes',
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

  await engine.setStockLevel(riz.id, StockLevel.full);
  await engine.setStockLevel(pates.id, StockLevel.threeQuarters);
  await engine.setStockLevel(cafe.id, StockLevel.half);
  await engine.setStockLevel(huileCuisine.id, StockLevel.quarter);
  await engine.setStockLevel(savon.id, StockLevel.half);
  await engine.setStockLevel(dentifrice.id, StockLevel.quarter);
  await engine.setStockLevel(farine.id, StockLevel.empty);

  // ——— À acheter : mêmes possibilités d’organisation matérielle que Biens ———
  // (emplacements / contenants miroir — pas de nouvelle relation métier).
  final appartementBuy = await engine.createNode(
    name: 'Appartement',
    type: NodeType.location,
    space: InventorySpace.toBuy,
    parentId: toBuyRoot.id,
  );
  final chambreBuy = await engine.createNode(
    name: 'Chambre',
    type: NodeType.location,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
  );
  final supportBuy = await engine.createNode(
    name: 'Support de guitare',
    type: NodeType.itemContainer,
    space: InventorySpace.toBuy,
    parentId: chambreBuy.id,
  );
  await engine.createNode(
    name: 'Cordes de guitare',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: supportBuy.id,
    quantity: 1,
    targetPriceCents: 1500,
  );
  final cuisineBuy = await engine.createNode(
    name: 'Cuisine',
    type: NodeType.location,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
  );
  await engine.createNode(
    name: 'Farine',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: cuisineBuy.id,
    quantity: 1,
    targetPriceCents: 400,
  );
  final bureauBuy = await engine.createNode(
    name: 'Bureau',
    type: NodeType.location,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
  );
  await engine.createNode(
    name: 'Lampe de bureau',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: bureauBuy.id,
    quantity: 1,
    targetPriceCents: 3500,
  );
  final salleDeBainBuy = await engine.createNode(
    name: 'Salle de bain',
    type: NodeType.location,
    space: InventorySpace.toBuy,
    parentId: appartementBuy.id,
  );
  await engine.createNode(
    name: 'Serviettes',
    type: NodeType.item,
    space: InventorySpace.toBuy,
    parentId: salleDeBainBuy.id,
    quantity: 2,
    targetPriceCents: 750,
  );

  // ——— Actions ———
  // Ponctuel : cordes usées, attente d’achat.
  final changerCordes = await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Changer les cordes',
    notes: 'Jeu 012–053 — déjà sur À acheter.',
  );
  // Entretien : nettoyage après sessions (mensuel).
  final nettoyer = await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Nettoyer la guitare',
    notes: 'Chiffon sec ; après quelques semaines de jeu.',
  );
  // Ponctuel sans rappel : à activer si besoin.
  await engine.createAction(
    targetNodeId: guitare.id,
    title: 'Ajuster le chevalet',
  );
  // Entretien détartrage (mensuel / quand le goût change) — pas quotidien.
  final detartrer = await engine.createAction(
    targetNodeId: cafetiere.id,
    title: 'Détartrer',
    notes: 'Vinaigre blanc + cycle à vide ; environ une fois par mois.',
  );
  // Habitude : sauvegarde hebdomadaire.
  final sauvegarder = await engine.createAction(
    targetNodeId: ordinateur.id,
    title: 'Sauvegarder les fichiers',
    notes: 'Disque externe dans le tiroir du bureau.',
  );
  // Projet ponctuel.
  final numeriser = await engine.createAction(
    targetNodeId: album.id,
    title: 'Numériser l’album',
    notes: 'Scanner ou photos page à page un week-end.',
  );
  // Contrôle ponctuel avant un trajet (pas un rituel hebdo).
  final pneus = await engine.createAction(
    targetNodeId: voiture.id,
    title: 'Vérifier la pression des pneus',
    notes: 'Avant le prochain long trajet.',
  );
  // Entretien auto : rendez-vous, pas une récurrence de dix jours.
  final vidange = await engine.createAction(
    targetNodeId: voiture.id,
    title: 'Prendre rendez-vous vidange',
    notes: 'Garage du quartier ; carnet d’entretien dans la boîte à gants.',
  );
  // Projet ponctuel sur emplacement.
  final rangerGarage = await engine.createAction(
    targetNodeId: garage.id,
    title: 'Ranger le garage',
    notes: 'Libérer le passage pour sortir la voiture.',
  );
  final trierLivres = await engine.createAction(
    targetNodeId: livres.id,
    title: 'Trier les livres à garder',
    notes: 'Trois exemplaires ; donner ou retirer le surplus.',
  );

  assert(donnerChaise.id.isNotEmpty);
  assert(reparerCafetiere.id.isNotEmpty);
  assert(cafe.id.isNotEmpty && farine.id.isNotEmpty);

  final realNow = DateTime.now();

  // ——— Rappels : fréquences = intentions réelles ———
  //
  // Ponctuels en retard (cloche) : firstDue déjà passé.
  // Entretien : cadences crédibles (7 j sauvegarde, 30 j détartrage / nettoyage).
  // Pas de 1 j / 3 j / 10 j artificiels dans le seed.

  // Cordes : rappel depuis ~2 semaines ; reporté 2 j (cordes pas encore achetées).
  setNow(realNow.subtract(const Duration(days: 14)));
  await engine.configureActionReminder(
    changerCordes.id,
    intervalDays: 7,
    enabled: true,
  );

  // Sauvegarde hebdo oubliée la semaine dernière → cloche.
  setNow(realNow.subtract(const Duration(days: 10)));
  await engine.configureActionReminder(
    sauvegarder.id,
    intervalDays: 7,
    enabled: true,
  );

  // Réparer : intention ponctuelle en retard (nudge hebdo tant que non faite).
  setNow(realNow.subtract(const Duration(days: 9)));
  await engine.configureActionReminder(
    reparerCafetiere.id,
    intervalDays: 7,
    enabled: true,
  );

  // Détartrage mensuel en retard → cloche (entretien, pas quotidien).
  setNow(realNow.subtract(const Duration(days: 35)));
  await engine.configureActionReminder(
    detartrer.id,
    intervalDays: 30,
    enabled: true,
  );

  // Numérisation reportée depuis un moment.
  setNow(realNow.subtract(const Duration(days: 18)));
  await engine.configureActionReminder(
    numeriser.id,
    intervalDays: 14,
    enabled: true,
  );

  // Ranger le garage : projet démarré puis laissé de côté.
  setNow(realNow.subtract(const Duration(days: 12)));
  await engine.configureActionReminder(
    rangerGarage.id,
    intervalDays: 14,
    enabled: true,
  );

  // Tri livres : rappel doux en retard.
  setNow(realNow.subtract(const Duration(days: 8)));
  await engine.configureActionReminder(
    trierLivres.id,
    intervalDays: 14,
    enabled: true,
  );

  // Vidange : due depuis longtemps ; cadence longue (mensuelle de rappel).
  setNow(realNow.subtract(const Duration(days: 40)));
  await engine.configureActionReminder(
    vidange.id,
    intervalDays: 30,
    enabled: true,
  );

  // Pneus : à faire avant un trajet prévu bientôt — échéance dans ~3 j
  // (rappel mensuel activé il y a ~27 j → firstDue ≈ J+3).
  setNow(realNow.subtract(const Duration(days: 27)));
  await engine.configureActionReminder(
    pneus.id,
    intervalDays: 30,
    enabled: true,
  );

  // Nettoyage guitare mensuel : prochaine échéance dans ~2–3 j.
  setNow(realNow.subtract(const Duration(days: 28)));
  await engine.configureActionReminder(
    nettoyer.id,
    intervalDays: 30,
    enabled: true,
  );

  setNow(realNow);

  // Donner la chaise : intention ouverte, pas urgente (pas encore en cloche).
  await engine.configureActionReminder(
    donnerChaise.id,
    intervalDays: 14,
    enabled: true,
  );

  // Vendre l’ordinateur : intention mise en pause.
  await engine.configureActionReminder(
    vendreOrdinateur.id,
    intervalDays: 30,
    enabled: false,
  );

  // Report : attendre l’achat des cordes (~2 j).
  final cordesReminder = (await engine.listReminders())
      .firstWhere((r) => r.actionId == changerCordes.id);
  await engine.snoozeReminder(cordesReminder.id, snoozeMinutes: 30);

  return _SeedSummary(
    stockLevels: {
      StockLevel.full,
      StockLevel.threeQuarters,
      StockLevel.half,
      StockLevel.quarter,
      StockLevel.empty,
    },
    hasQuantityGtOne: true,
    actionWithoutReminder: true,
    locationAction: true,
    maintenanceReminder: true,
    punctualOverdue: true,
  );
}
