import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/environment/environment_preferences.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/environment/environment_catalog.dart';
import 'package:path/path.dart' as p;

import '../helpers/engine_fixtures.dart';

/// V4-REF-17/19 — orientation facultative (ENV-01) : persistance, sauvegarde.
void main() {
  late InventoryDatabase database;

  setUp(() {
    database = InventoryDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('première utilisation : non répondue, sans contexte', () async {
    final prefs = EnvironmentPreferences(database);
    await prefs.load();
    expect(prefs.isLoaded, isTrue);
    expect(prefs.answered, isFalse);
    expect(prefs.contexts, isEmpty);
  });

  test('« sans orientation » est une réponse mémorisée', () async {
    await EnvironmentPreferences(database).setContexts(const {});
    final reloaded = EnvironmentPreferences(database);
    await reloaded.load();
    expect(reloaded.answered, isTrue);
    expect(reloaded.contexts, isEmpty);
  });

  test('contextes multiples mémorisés et modifiables', () async {
    final prefs = EnvironmentPreferences(database);
    await prefs.setContexts({
      UsageContext.business,
      UsageContext.personal,
    });
    var reloaded = EnvironmentPreferences(database);
    await reloaded.load();
    expect(reloaded.contexts, {
      UsageContext.personal,
      UsageContext.business,
    });
    await reloaded.setContexts({UsageContext.business});
    reloaded = EnvironmentPreferences(database);
    await reloaded.load();
    expect(reloaded.contexts, {UsageContext.business});
  });

  test('V4-REF-20 : familles retirées déjà déclarées conservées, jamais '
      'ajoutées', () async {
    await database
        .into(database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(
            key: EnvironmentPreferences.keyContexts,
            value: EnvironmentPreferences.serialize({
              UsageContext.personal,
              UsageContext.professional,
            }),
          ),
        );
    final prefs = EnvironmentPreferences(database);
    await prefs.load();
    await prefs.setContexts({
      UsageContext.business,
      UsageContext.organization,
    });
    final reloaded = EnvironmentPreferences(database);
    await reloaded.load();
    expect(reloaded.contexts, {
      UsageContext.business,
      UsageContext.professional,
    });
  });

  test('valeur inconnue ignorée sans échec', () {
    expect(
      EnvironmentPreferences.parse('personal,future_family,,organization'),
      {UsageContext.personal, UsageContext.organization},
    );
    expect(EnvironmentPreferences.serialize(const {}), '');
  });

  test('changer d’orientation ne touche ni données ni emplacements', () async {
    final engine = InventoryEngine(database);
    final root = await engine.goodsRoot();
    final cellar = await engine.createNode(
      name: 'Cave',
      type: NodeType.location,
      parentId: root.id,
    );
    final before = await database.select(database.nodes).get();
    final prefs = EnvironmentPreferences(database);
    await prefs.setContexts({UsageContext.personal});
    await prefs.setContexts({UsageContext.organization});
    await prefs.setContexts(const {});
    final after = await database.select(database.nodes).get();
    expect(after.length, before.length);
    expect(after.any((n) => n.id == cellar.id && n.name == 'Cave'), isTrue);
  });

  test('sauvegarde et restauration : orientation, structure et liens',
      () async {
    final temp = Directory.systemTemp.createTempSync('inventory_env_bk_');
    final target = InventoryDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await target.close();
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final engine = InventoryEngine(database);
    await engine.constituteEnvironment({UsageContext.personal});
    final house = (await engine.getChildren(PermanentRoots.stockId))
        .singleWhere((n) => n.name == 'Maison ou appartement');
    final kitchen = (await engine.getChildren(house.id))
        .singleWhere((n) => n.name == 'Cuisine');
    final fridge = (await engine.getChildren(kitchen.id))
        .singleWhere((n) => n.name == 'Réfrigérateur');
    await engine.createNode(
      name: 'Beurre',
      type: NodeType.item,
      space: InventorySpace.stock,
      parentId: fridge.id,
    );
    // Key of V4-REF-18, no longer read: carried by the backup, harmless.
    await database
        .into(database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(
            key: 'environment.stock_suggestions',
            value: 'hidden',
          ),
        );
    final source = EnvironmentPreferences(database);
    await source.setContexts({
      UsageContext.personal,
      UsageContext.business,
    });

    final bytes = await BackupExporter(
      database,
      temporaryDirectory: () async => temp,
    ).buildFileBytes();

    await InventoryEngine(target).goodsRoot();
    final restorer = BackupRestorer(
      target,
      temporaryDirectory: () async =>
          Directory(p.join(temp.path, 'restore'))..createSync(),
    );
    final prepared = await restorer.prepare(bytes);
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final restored = EnvironmentPreferences(target);
    await restored.load();
    expect(restored.answered, isTrue);
    expect(restored.contexts, {
      UsageContext.personal,
      UsageContext.business,
    });
    final nodes = await target.select(target.nodes).get();
    final fridges = nodes.where((n) => n.name == 'Réfrigérateur').toList();
    expect({for (final n in fridges) n.space}, {'goods', 'stock', 'to_buy'});
    expect(fridges, hasLength(3), reason: 'un par espace, aucun doublon');
    expect(fridges.every((n) => n.awaitingSheetConsultation), isTrue);
    expect(
      {for (final n in fridges) n.nodeType},
      {NodeType.itemContainer.storageValue},
    );
    final goodsFridge = fridges.singleWhere((n) => n.space == 'goods');
    final goodsKitchen = nodes.singleWhere((n) => n.id == goodsFridge.parentId);
    expect(goodsKitchen.name, 'Cuisine');
    final goodsHouse = nodes.singleWhere((n) => n.id == goodsKitchen.parentId);
    expect(goodsHouse.name, 'Maison ou appartement');
    expect(goodsHouse.parentId, PermanentRoots.goodsId);
    expect(
      (await InventoryEngine(target).constituteEnvironment({
        UsageContext.personal,
      })).changed,
      isFalse,
    );
  });
}
