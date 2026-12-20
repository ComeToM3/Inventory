import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_creation_screen.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/purchase_acquire_screen.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import '../helpers/engine_fixtures.dart';

/// V4-REF-16 — balayage gauche d'un besoin À acheter : acquisition vers Biens
/// ou vers Stock (TAC-06 §4, ACH-01) ; « Non acheté » retiré du balayage.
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

  Future<void> pumpFrames(WidgetTester tester, [int count = 12]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpToBuy(WidgetTester tester) async {
    await tester.runAsync(() async {
      await engine.createUnderRoot(
        name: 'ZZ Café',
        type: NodeType.item,
        space: InventorySpace.toBuy,
        quantity: 2,
      );
    });
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MainNavigationScreen(engine: engine, database: database),
      ),
    );
    await pumpFrames(tester, 20);
    await tester.tap(
      find.widgetWithText(NavigationDestination, AppStrings.spaceToBuy),
    );
    await pumpFrames(tester, 20);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester);
  }

  Finder slot(String label) => find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == label,
      );

  Future<void> swipeLeft(WidgetTester tester) async {
    await tester.drag(
      find.textContaining('ZZ Café', findRichText: true).first,
      const Offset(-260, 0),
    );
    await pumpFrames(tester);
  }

  testWidgets('balayage gauche : Acquérir vers Biens et vers Stock seulement',
      (tester) async {
    await pumpToBuy(tester);
    await swipeLeft(tester);

    expect(slot(AppStrings.acquireToGoods), findsOneWidget);
    expect(slot(AppStrings.acquireToStock), findsOneWidget);
    expect(slot(AppStrings.purchaseAction), findsNothing);
    expect(slot(AppStrings.abandonNeed), findsNothing);

    await dispose(tester);
  });

  testWidgets('Acquérir vers Stock ouvre l’acquisition destinée au Stock',
      (tester) async {
    await pumpToBuy(tester);
    await swipeLeft(tester);
    await tester.tap(
      find.descendant(
        of: slot(AppStrings.acquireToStock),
        matching: find.byType(InkWell),
      ),
    );
    await pumpFrames(tester, 20);

    final screen = tester.widget<PurchaseAcquireScreen>(
      find.byType(PurchaseAcquireScreen),
    );
    expect(screen.initialDestination, InventorySpace.stock);
    expect(find.text(AppStrings.stockLinkMode), findsOneWidget);
    expect(find.text(AppStrings.goodsValuationOnPurchase), findsNothing);

    await dispose(tester);
  });

  testWidgets('Acquérir vers Biens ouvre l’acquisition destinée aux Biens',
      (tester) async {
    await pumpToBuy(tester);
    await swipeLeft(tester);
    await tester.tap(
      find.descendant(
        of: slot(AppStrings.acquireToGoods),
        matching: find.byType(InkWell),
      ),
    );
    await pumpFrames(tester, 20);

    final screen = tester.widget<PurchaseAcquireScreen>(
      find.byType(PurchaseAcquireScreen),
    );
    expect(screen.initialDestination, InventorySpace.goods);
    expect(find.text(AppStrings.goodsValuationOnPurchase), findsOneWidget);
    expect(find.text(AppStrings.stockLinkMode), findsNothing);

    await dispose(tester);
  });

  group('fiche du besoin (V4-REF-16-C1, ACH-03)', () {
    Future<void> openNeedFiche(WidgetTester tester) async {
      final need = (await tester.runAsync(
        () => engine.createUnderRoot(
          name: 'ZZ Café',
          type: NodeType.item,
          space: InventorySpace.toBuy,
          quantity: 2,
        ),
      ))!;
      final toBuy = InventoryTreeController(engine, space: InventorySpace.toBuy);
      final goods = InventoryTreeController(engine);
      final stock = InventoryTreeController(engine, space: InventorySpace.stock);
      addTearDown(toBuy.dispose);
      addTearDown(goods.dispose);
      addTearDown(stock.dispose);
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 1.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: InventoryCreationScreen(
            controller: toBuy,
            type: NodeType.item,
            existing: need,
            goodsController: goods,
            stockController: stock,
          ),
        ),
      );
      await pumpFrames(tester, 20);
    }

    Future<PurchaseAcquireScreen> tapCommand(
      WidgetTester tester,
      String label,
    ) async {
      final button = find.widgetWithText(FilledButton, label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await pumpFrames(tester, 20);
      return tester.widget<PurchaseAcquireScreen>(
        find.byType(PurchaseAcquireScreen),
      );
    }

    testWidgets('propose les deux destinations, sans « Acheté »',
        (tester) async {
      await openNeedFiche(tester);
      expect(
        find.widgetWithText(FilledButton, AppStrings.acquireToGoods),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(FilledButton, AppStrings.acquireToStock),
        findsOneWidget,
      );
      expect(find.text(AppStrings.purchaseAction), findsNothing);
      expect(find.text(AppStrings.abandonNeed), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('Acquérir vers Stock ouvre l’acquisition destinée au Stock',
        (tester) async {
      await openNeedFiche(tester);
      final screen = await tapCommand(tester, AppStrings.acquireToStock);
      expect(screen.initialDestination, InventorySpace.stock);
      expect(find.text(AppStrings.stockLinkMode), findsOneWidget);
      await dispose(tester);
    });

    testWidgets('Acquérir vers Biens ouvre l’acquisition destinée aux Biens',
        (tester) async {
      await openNeedFiche(tester);
      final screen = await tapCommand(tester, AppStrings.acquireToGoods);
      expect(screen.initialDestination, InventorySpace.goods);
      expect(find.text(AppStrings.goodsValuationOnPurchase), findsOneWidget);
      await dispose(tester);
    });
  });
}
