import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_creation_screen.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/app/inventory_ui.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import '../helpers/engine_fixtures.dart';

/// V4-REF-15 — fiche Stock : le niveau choisi est validé avec les autres
/// champs, en création comme en modification.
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

  Future<InventoryNode> stockRoot() => engine.stockRoot();

  Future<List<StockMovementType>> movementTypes(String nodeId) async => [
        for (final entry in await engine.getStockMovements(nodeId)) entry.type,
      ];

  group('moteur', () {
    test('création avec niveau : mêmes mouvements que l’ancien enchaînement',
        () async {
      final root = await stockRoot();
      final rice = await engine.createNode(
        name: 'ZZ Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: root.id,
        stockLevel: StockLevel.quarter,
      );
      expect(rice.stockLevel, StockLevel.quarter);
      expect(
        (await movementTypes(rice.id)).toSet(),
        {StockMovementType.initial, StockMovementType.correct},
      );
    });

    test('création au niveau plein : aucun mouvement de correction', () async {
      final root = await stockRoot();
      final rice = await engine.createNode(
        name: 'ZZ Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: root.id,
        stockLevel: StockLevel.full,
      );
      expect(await movementTypes(rice.id), [StockMovementType.initial]);
    });

    test('création refusée : aucun produit', () async {
      final root = await stockRoot();
      await expectLater(
        engine.createNode(
          name: 'ZZ Riz',
          type: NodeType.item,
          space: InventorySpace.stock,
          parentId: root.id,
          stockReference: 0,
          stockLevel: StockLevel.half,
        ),
        throwsA(isA<InventoryException>()),
      );
      expect(await engine.getChildren(root.id), isEmpty);
    });

    test('modification : nom et niveau dans une seule validation', () async {
      final root = await stockRoot();
      final rice = await engine.createNode(
        name: 'ZZ Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: root.id,
      );
      final updated = await engine.updateStockProduct(
        rice.id,
        name: 'ZZ Riz basmati',
        parentId: root.id,
        stockLevel: StockLevel.half,
      );
      expect(updated.name, 'ZZ Riz basmati');
      expect(updated.stockLevel, StockLevel.half);
      expect(
        await movementTypes(rice.id),
        containsAll([StockMovementType.initial, StockMovementType.correct]),
      );
    });

    test('modification refusée : nom et niveau inchangés', () async {
      final root = await stockRoot();
      final rice = await engine.createNode(
        name: 'ZZ Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: root.id,
      );
      await expectLater(
        engine.updateStockProduct(
          rice.id,
          name: 'ZZ Riz basmati',
          parentId: root.id,
          stockReference: 0,
          stockLevel: StockLevel.half,
        ),
        throwsA(isA<InventoryException>()),
      );
      final after = await engine.getNode(rice.id);
      expect(after.name, rice.name);
      expect(after.stockLevel, StockLevel.full);
      expect(await movementTypes(rice.id), [StockMovementType.initial]);
    });
  });

  group('fiche', () {
    late InventoryTreeController controller;

    setUp(() {
      controller = InventoryTreeController(engine, space: InventorySpace.stock);
    });

    tearDown(() {
      controller.dispose();
    });

    Future<void> pumpFrames(WidgetTester tester, [int count = 12]) async {
      for (var i = 0; i < count; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> pumpFiche(WidgetTester tester, Widget fiche) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 1.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: fiche));
      await pumpFrames(tester, 20);
    }

    void chooseLevel(WidgetTester tester, StockLevel level) => tester
        .widget<InventoryStockLevelStepper>(
          find.byType(InventoryStockLevelStepper),
        )
        .onChanged(level);

    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text).last);
      await tester.tap(find.text(text).last);
      await pumpFrames(tester, 20);
    }

    testWidgets('création : le niveau choisi est enregistré avec le produit',
        (tester) async {
      final root = (await tester.runAsync(stockRoot))!;
      await pumpFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          initialParent: root,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Riz');
      chooseLevel(tester, StockLevel.threeQuarters);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.create);

      final children =
          (await tester.runAsync(() => engine.getChildren(root.id)))!;
      expect(children.single.name, 'ZZ Riz');
      expect(children.single.stockLevel, StockLevel.threeQuarters);
    });

    testWidgets('modification : nom et niveau enregistrés ensemble',
        (tester) async {
      final rice = (await tester.runAsync(() async {
        final root = await stockRoot();
        return engine.createNode(
          name: 'ZZ Riz',
          type: NodeType.item,
          space: InventorySpace.stock,
          parentId: root.id,
        );
      }))!;
      await pumpFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: rice,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Riz long');
      chooseLevel(tester, StockLevel.empty);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);

      final after = (await tester.runAsync(() => engine.getNode(rice.id)))!;
      expect(after.name, 'ZZ Riz long');
      expect(after.stockLevel, StockLevel.empty);
    });
  });
}
