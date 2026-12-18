import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_tree_screen.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import '../helpers/engine_fixtures.dart';

/// V4-REF-14 — compactage commun des chemins (D09-01), identité des branches
/// au déploiement (D09-02) et protection des brouillons masqués.
void main() {
  group('TreePathCompaction (socle commun)', () {
    // depth, expanded, passThrough
    List<TreePathRun> condense(
      List<(int, bool, bool)> rows, {
      Set<int> excluded = const {},
    }) {
      int depthOf(int i) => rows[i].$1;
      return TreePathCompaction.condense(
        rowCount: rows.length,
        depthOf: depthOf,
        canJoin: (i) =>
            !excluded.contains(i) &&
            !TreePathCompaction.mustStandAlone(
              index: i,
              rowCount: rows.length,
              depthOf: depthOf,
              isExpanded: (k) => rows[k].$2,
              isPassThrough: (k) => rows[k].$3,
            ),
      );
    }

    test('chaîne parent → enfant ≥ 2 condensée ; ligne propre conservée', () {
      final runs = condense([
        (0, true, true), // A : un seul enfant emplacement
        (1, true, true), // B
        (2, true, true), // C : deux enfants → ligne propre
        (3, false, false),
        (3, false, false),
      ]);
      expect(runs.first.start, 0);
      expect(runs.first.end, 2);
      expect(runs.first.isPath, isTrue);
      expect(runs.skip(1).every((r) => !r.isPath), isTrue);
      expect(runs.length, 4);
    });

    test('chaîne de longueur 1 : ligne ordinaire', () {
      final runs = condense([
        (0, true, true),
        (1, true, false), // contenant affiché : ligne propre
        (2, false, false),
      ]);
      expect(runs.every((r) => !r.isPath), isTrue);
      expect(runs.length, 3);
    });

    test('une ligne exclue (état de travail) coupe la chaîne', () {
      final rows = [
        (0, true, true),
        (1, true, true),
        (2, false, true),
      ];
      expect(condense(rows).single.isPath, isTrue);
      final split = condense(rows, excluded: {1});
      expect(split.where((r) => r.isPath), isEmpty);
    });

    test('frères : pas de chaîne entre deux nœuds de même profondeur', () {
      final runs = condense([
        (0, false, true),
        (0, false, true),
      ]);
      expect(runs.where((r) => r.isPath), isEmpty);
    });
  });

  group('Arborescences matérielles', () {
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

    Future<void> pumpNavigation(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 1.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MainNavigationScreen(engine: engine, database: database),
        ),
      );
      await pumpFrames(tester, 20);
    }

    Future<void> disposeNavigation(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpFrames(tester);
    }

    Finder pathRow() => find.byType(TreePathRow);

    Finder inPath(String text) => find.descendant(
          of: pathRow(),
          matching: find.textContaining(text, findRichText: true),
        );

    Finder treeText(String text) =>
        find.textContaining(text, findRichText: true);

    Finder quickRow() => find.byType(TreeQuickEntryRow);

    Finder quickField() =>
        find.descendant(of: quickRow(), matching: find.byType(TextField));

    Future<void> tripleTap(WidgetTester tester, Finder target) async {
      for (var i = 0; i < 3; i++) {
        await tester.tap(target, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await pumpFrames(tester);
    }

    Future<void> mediumPress(WidgetTester tester, Finder target) async {
      final gesture = await tester.startGesture(tester.getCenter(target));
      await tester.pump(
        TreeGesturePolicy.mediumPress + const Duration(milliseconds: 40),
      );
      await gesture.up();
      await pumpFrames(tester);
    }

    /// Inventaire › ZZ Site › ZZ Étage (chaîne) puis ZZ Pièce (deux biens).
    Future<
        ({
          InventoryNode site,
          InventoryNode floor,
          InventoryNode room,
          InventoryNode vase,
        })> seedChain(WidgetTester tester) async {
      final seeded = await tester.runAsync(() async {
        final site = await engine.createUnderRoot(
          name: 'ZZ Site',
          type: NodeType.location,
        );
        final floor = await engine.createUnderRoot(
          name: 'ZZ Étage',
          type: NodeType.location,
          parentId: site.id,
        );
        final room = await engine.createUnderRoot(
          name: 'ZZ Pièce',
          type: NodeType.location,
          parentId: floor.id,
        );
        await engine.createUnderRoot(
          name: 'ZZ Lampe',
          type: NodeType.item,
          parentId: room.id,
        );
        final vase = await engine.createUnderRoot(
          name: 'ZZ Vase',
          type: NodeType.item,
          parentId: room.id,
        );
        return (site: site, floor: floor, room: room, vase: vase);
      });
      return seeded!;
    }

    testWidgets(
        'D09-01 Biens : chaîne condensée, segment révélé, recondensation par '
        'un tap dans le vide ; hiérarchie enregistrée inchangée',
        (tester) async {
      final seeded = await seedChain(tester);
      await pumpNavigation(tester);

      expect(pathRow(), findsOneWidget);
      expect(inPath('ZZ Site'), findsOneWidget);
      expect(inPath('ZZ Étage (1)'), findsOneWidget, reason: 'compteur');
      expect(inPath('ZZ Pièce'), findsNothing, reason: 'ligne propre');
      expect(treeText('ZZ Pièce (2)'), findsOneWidget);

      await tester.tap(inPath('ZZ Étage'));
      await pumpFrames(tester);
      expect(inPath('ZZ Étage'), findsNothing, reason: 'segment révélé');
      expect(treeText('ZZ Étage (1)'), findsOneWidget);
      expect(inPath('ZZ Site'), findsOneWidget);

      final last = tester.getBottomLeft(treeText('ZZ Vase')).dy;
      await tester.tapAt(Offset(200, last + 70));
      await pumpFrames(tester);
      expect(inPath('ZZ Étage'), findsOneWidget, reason: 'recondensé');

      final floor = await tester.runAsync(
        () => engine.getNode(seeded.floor.id),
      );
      expect(floor!.parentId, seeded.site.id);

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-01 Biens : création rapide dans un contexte compacté ; le '
        'brouillon modifié garde sa ligne hôte visible', (tester) async {
      await seedChain(tester);
      await pumpNavigation(tester);

      await tester.tap(inPath('ZZ Étage'));
      await pumpFrames(tester);
      await tripleTap(tester, treeText('ZZ Étage (1)'));
      expect(quickRow(), findsOneWidget);

      await tester.enterText(quickField(), 'ZZ Grenier');
      await pumpFrames(tester);
      final last = tester.getBottomLeft(quickRow()).dy;
      await tester.tapAt(Offset(200, last + 70));
      await pumpFrames(tester);

      expect(quickRow(), findsOneWidget);
      expect(
        tester.widget<TextField>(quickField()).controller!.text,
        'ZZ Grenier',
      );
      expect(inPath('ZZ Étage'), findsNothing, reason: 'hôte non condensé');

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-01 Biens : déplacement par dépôt sur un segment condensé',
        (tester) async {
      final seeded = await seedChain(tester);
      await pumpNavigation(tester);

      final gesture = await tester.startGesture(
        tester.getCenter(treeText('ZZ Vase')),
      );
      await tester.pump(
        TreeGesturePolicy.longPress + const Duration(milliseconds: 100),
      );
      await gesture.moveTo(tester.getCenter(inPath('ZZ Site')));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveTo(tester.getCenter(inPath('ZZ Site')));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await pumpFrames(tester, 20);

      final vase = await tester.runAsync(
        () => engine.getNode(seeded.vase.id),
      );
      expect(vase!.parentId, seeded.site.id);

      await disposeNavigation(tester);
    });

    testWidgets(
        'TAC-09.4 : un brouillon modifié masqué par une actualisation est '
        'révélé, jamais fermé', (tester) async {
      final seeded = await seedChain(tester);
      await pumpNavigation(tester);

      await tripleTap(tester, treeText('ZZ Lampe'));
      expect(quickRow(), findsOneWidget);
      await tester.enterText(quickField(), 'ZZ Coussin');
      await pumpFrames(tester);

      final screen = tester.widget<InventoryTreeScreen>(
        find.byType(InventoryTreeScreen).first,
      );
      screen.controller.collapse(seeded.room);
      await pumpFrames(tester);
      expect(quickRow(), findsNothing, reason: 'masqué');

      expect(inPath('ZZ Pièce'), findsNothing, reason: 'hôte non condensé');

      await mediumPress(tester, treeText('ZZ Pièce'));
      expect(quickRow(), findsOneWidget, reason: 'révélé');
      expect(
        tester.widget<TextField>(quickField()).controller!.text,
        'ZZ Coussin',
      );

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-02 À acheter : une branche déployée garde titre et compteur',
        (tester) async {
      await tester.runAsync(() async {
        final root = await engine.ensurePermanentRoot(
          space: InventorySpace.toBuy,
        );
        final shop = await engine.createUnderRoot(
          name: 'ZZ Épicerie',
          type: NodeType.location,
          space: InventorySpace.toBuy,
          parentId: root.id,
        );
        for (final name in ['ZZ Café', 'ZZ Thé']) {
          await engine.createUnderRoot(
            name: name,
            type: NodeType.item,
            space: InventorySpace.toBuy,
            parentId: shop.id,
            quantity: 1,
          );
        }
      });
      await pumpNavigation(tester);
      await tester.tap(
        find.widgetWithText(NavigationDestination, AppStrings.spaceToBuy),
      );
      await pumpFrames(tester, 20);

      expect(treeText('ZZ Épicerie (2)'), findsOneWidget);
      expect(treeText('ZZ Café'), findsOneWidget, reason: 'déployée');

      await disposeNavigation(tester);
    });
  });
}
