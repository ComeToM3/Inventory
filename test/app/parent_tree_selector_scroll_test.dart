import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_parent_field.dart';
import 'package:inventory/app/inventory_thumb_layout.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

import '../helpers/engine_fixtures.dart';

/// V4-14-C10 / V4-17 — step navigation (no internal scroll).
void main() {
  testWidgets(
    'flèches Position avancent / reculent ; limites désactivées',
    (tester) async {
      final database = InventoryDatabase(NativeDatabase.memory());
      final engine = InventoryEngine(database);
      final goods = await engine.goodsRoot();
      final home = await engine.createNode(
        name: 'Maison-C10',
        type: NodeType.location,
        parentId: goods.id,
      );
      final room = await engine.createNode(
        name: 'Chambre-C10',
        type: NodeType.location,
        parentId: home.id,
      );
      await engine.createNode(
        name: 'Bureau-C10',
        type: NodeType.location,
        parentId: home.id,
      );
      final tree = InventoryTreeController(engine);
      InventoryNode? selected = home;

      try {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: InventoryThumbBody(
                children: [
                  StatefulBuilder(
                    builder: (context, setState) {
                      return InventoryParentField(
                        controller: tree,
                        allowRoot: false,
                        selected: selected,
                        showQuickAdd: true,
                        onQuickAdd: () async {},
                        onChanged: (node) {
                          setState(() => selected = node);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );

        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          if (find.textContaining('Maison-C10').evaluate().isNotEmpty) break;
        }
        expect(find.textContaining('Maison-C10'), findsWidgets);

        final field = find.byType(InventoryParentField);
        expect(tester.getSize(field).height, parentTreeRouletteHeight);

        // No internal selector scrollable.
        expect(
          find.descendant(of: field, matching: find.byType(Scrollable)),
          findsNothing,
        );

        await tester.tap(find.bySemanticsLabel(AppStrings.nextHierarchyPosition));
        await tester.pumpAndSettle();
        expect(selected?.id, room.id);
        expect(find.textContaining('Maison-C10'), findsWidgets);

        await tester.tap(find.bySemanticsLabel(AppStrings.nextHierarchyPosition));
        await tester.pumpAndSettle();
        expect(selected?.name, 'Bureau-C10');

        // At last sibling under home… continue to end of list then up disabled.
        while (selected?.id != goods.id) {
          final before = selected?.id;
          await tester.tap(
            find.bySemanticsLabel(AppStrings.previousHierarchyPosition),
          );
          await tester.pumpAndSettle();
          if (selected?.id == before) break;
        }
        expect(selected?.id, goods.id);

        await tester.tap(
          find.bySemanticsLabel(AppStrings.previousHierarchyPosition),
        );
        await tester.pumpAndSettle();
        expect(selected?.id, goods.id);
      } finally {
        tree.dispose();
        await database.close();
      }
    },
  );

  testWidgets(
    'Inventaire maître est centré ; flèche bas quitte la racine',
    (tester) async {
      final database = InventoryDatabase(NativeDatabase.memory());
      final engine = InventoryEngine(database);
      final goods = await engine.goodsRoot();
      final home = await engine.createNode(
        name: 'Maison-C10b',
        type: NodeType.location,
        parentId: goods.id,
      );
      final tree = InventoryTreeController(engine);
      InventoryNode? selected = goods;

      try {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: InventoryThumbBody(
                children: [
                  StatefulBuilder(
                    builder: (context, setState) {
                      return InventoryParentField(
                        controller: tree,
                        allowRoot: false,
                        selected: selected,
                        onChanged: (node) {
                          setState(() => selected = node);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );

        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          if (find
              .textContaining(PermanentRoots.defaultName)
              .evaluate()
              .isNotEmpty) {
            break;
          }
        }

        final field = find.byType(InventoryParentField);
        final fieldTop = tester.getTopLeft(field).dy;
        final inventaire = find.descendant(
          of: field,
          matching: find.textContaining(PermanentRoots.defaultName),
        );
        expect(inventaire, findsWidgets);
        final invCenter = tester.getCenter(inventaire.first).dy;
        final fieldCenter = fieldTop + parentTreeRouletteHeight / 2;
        expect(
          (invCenter - fieldCenter).abs(),
          lessThan(parentTreeRouletteItemExtent),
          reason: 'Inventaire doit être centré dans la surface ~80 dp',
        );

        await tester.tap(find.bySemanticsLabel(AppStrings.nextHierarchyPosition));
        await tester.pumpAndSettle();
        expect(selected?.id, home.id);
        expect(find.textContaining(PermanentRoots.defaultName), findsWidgets);
      } finally {
        tree.dispose();
        await database.close();
      }
    },
  );
}
