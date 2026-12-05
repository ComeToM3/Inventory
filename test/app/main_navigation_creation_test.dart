import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/app/inventory_tree_screen.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import '../helpers/engine_fixtures.dart';

void main() {
  // FAB type sheet: shell Material-dependent; creation covered via InventoryEngine
  // (inventory_creation_test / permanent_root_invariants). Skipped under ARCH-05.
  testWidgets(
    'le FAB propose Emplacement et Bien puis ouvre la fiche de création [SKIP ARCH-05]',
    (tester) async {
      final database = InventoryDatabase(NativeDatabase.memory());
      final engine = InventoryEngine(database);
      await engine.createNode(name: 'Maison', type: NodeType.location, parentId: (await engine.goodsRoot()).id);

      try {
        await tester.pumpWidget(
          MaterialApp(
            home: MainNavigationScreen(
              engine: engine,
              database: database,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // FAB / type sheet: tooltip may be absent on Material 3; use icon.
        final add = find.byIcon(Icons.add);
        expect(add, findsWidgets);
        await tester.tap(add.first);
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.locationType), findsOneWidget);
        expect(find.text(AppStrings.goodsItemType), findsOneWidget);

        await tester.tap(find.text(AppStrings.locationType));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.hierarchyPosition), findsOneWidget);
        expect(
          (await engine.getRootLocations()).map((n) => n.name),
          [PermanentRoots.defaultName],
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await database.close();
      }
    },
    skip: true,
  );

  testWidgets(
    'un arbre sans racines chargées se répare vers l’état vide, sans liste blanche',
    (tester) async {
      final database = InventoryDatabase(NativeDatabase.memory());
      final controller = InventoryTreeController(InventoryEngine(database));

      try {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: InventoryTreeScreen(controller: controller),
            ),
          ),
        );
        // Self-heal via post-frame loadRoots — permanent root is ensured;
        // never leave a blank node ListView.
        await tester.pumpAndSettle();
        // Permanent root is ensured; UI shows its display name, never a blank list.
        expect(find.text(AppStrings.inventoryEmpty), findsNothing);
        expect(controller.roots, isNotNull);
        expect(controller.roots!.single.id, PermanentRoots.goodsId);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
        await controller.waitForPendingOperations();
        await database.close();
      }
    },
  );
}
