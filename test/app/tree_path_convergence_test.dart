import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_inline_sheet.dart';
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
        (0, true, true), // racine
        (1, true, true), // A : un seul enfant emplacement
        (2, true, true), // B
        (3, true, true), // C : deux enfants → ligne propre
        (4, false, false),
        (4, false, false),
      ]);
      expect(runs[1].start, 1);
      expect(runs[1].end, 3);
      expect(runs[1].isPath, isTrue);
      expect(runs.where((r) => r.isPath).length, 1);
      expect(runs.length, 5);
    });

    test('OUV-10 : la racine garde sa ligne ; ses descendants se condensent',
        () {
      // Racine à un seul enfant replié : plus de chaîne « racine › A ».
      expect(
        condense([(0, true, true), (1, false, true)])
            .where((r) => r.isPath),
        isEmpty,
      );
      final runs = condense([
        (0, true, true),
        (1, true, true),
        (2, false, true),
      ]);
      expect(runs.first.isPath, isFalse, reason: 'racine seule');
      expect(runs[1].isPath, isTrue, reason: 'A › B');
    });

    test('chaîne de longueur 1 : ligne ordinaire', () {
      final runs = condense([
        (1, true, true),
        (2, true, false), // contenant affiché : ligne propre
        (3, false, false),
      ]);
      expect(runs.every((r) => !r.isPath), isTrue);
      expect(runs.length, 3);
    });

    test('une ligne exclue (état de travail) coupe la chaîne', () {
      final rows = [
        (1, true, true),
        (2, true, true),
        (3, false, true),
      ];
      expect(condense(rows).single.isPath, isTrue);
      final split = condense(rows, excluded: {1});
      expect(split.where((r) => r.isPath), isEmpty);
    });

    test('frères : pas de chaîne entre deux nœuds de même profondeur', () {
      final runs = condense([
        (1, false, true),
        (1, false, true),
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

    /// ZZ Site › ZZ Étage › ZZ Aile (chaîne de trois) puis ZZ Pièce.
    Future<void> seedLongChain(WidgetTester tester) async {
      await tester.runAsync(() async {
        final site = await engine.createUnderRoot(
          name: 'ZZ Site',
          type: NodeType.location,
        );
        final floor = await engine.createUnderRoot(
          name: 'ZZ Étage',
          type: NodeType.location,
          parentId: site.id,
        );
        final wing = await engine.createUnderRoot(
          name: 'ZZ Aile',
          type: NodeType.location,
          parentId: floor.id,
        );
        final room = await engine.createUnderRoot(
          name: 'ZZ Pièce',
          type: NodeType.location,
          parentId: wing.id,
        );
        for (final name in ['ZZ Lampe', 'ZZ Vase']) {
          await engine.createUnderRoot(
            name: name,
            type: NodeType.item,
            parentId: room.id,
          );
        }
      });
    }

    Future<void> tapEmptyBelow(WidgetTester tester) async {
      final last = tester.getBottomLeft(treeText('ZZ Vase')).dy;
      await tester.tapAt(Offset(200, last + 70));
      await pumpFrames(tester);
    }

    testWidgets(
        'OUV-10 : la racine garde sa ligne, son compteur et son + ; les '
        'descendants restent condensés', (tester) async {
      await seedLongChain(tester);
      await pumpNavigation(tester);

      expect(inPath('Inventaire'), findsNothing);
      expect(treeText('Inventaire (1)'), findsOneWidget);
      expect(inPath('ZZ Site'), findsOneWidget);
      expect(inPath('ZZ Aile (1)'), findsOneWidget);

      final rootRow = tester.getRect(treeText('Inventaire (1)'));
      final rootAdd = find.byWidgetPredicate(
        (w) =>
            w is TreeTrailingButton &&
            w.semanticsLabel == AppStrings.add &&
            w.onPressed != null,
      );
      final onRootLine = rootAdd.evaluate().where((e) {
        final box = e.renderObject! as RenderBox;
        final center = box.localToGlobal(box.size.center(Offset.zero));
        return (center.dy - rootRow.center.dy).abs() < 20;
      });
      expect(onRootLine.length, 1, reason: '+ de la racine accessible');

      // Racine à un seul enfant replié : jamais « Inventaire › ZZ Site ».
      final screen = tester.widget<InventoryTreeScreen>(
        find.byType(InventoryTreeScreen).first,
      );
      final site = screen.controller.visibleEntries
          .firstWhere((e) => e.node.name == 'ZZ Site')
          .node;
      screen.controller.collapse(site);
      await pumpFrames(tester);
      expect(pathRow(), findsNothing);
      expect(treeText('Inventaire (1)'), findsOneWidget);
      expect(treeText('ZZ Site (1)'), findsOneWidget);

      await tester.tap(find.byWidget(onRootLine.first.widget));
      await pumpFrames(tester, 20);
      expect(find.textContaining('Emplacement'), findsWidgets,
          reason: 'création ouverte depuis la racine');

      await disposeNavigation(tester);
    });

    testWidgets(
        'Surfaces tactiles : hauteur de ligne, moitiés de séparateur et '
        'espace final attribués sans ambiguïté', (tester) async {
      await seedLongChain(tester);
      await pumpNavigation(tester);

      final row = tester.getRect(pathRow());
      final site = tester.getRect(inPath('ZZ Site'));
      final separator = tester.getRect(
        find.descendant(of: pathRow(), matching: find.text(' › ')).first,
      );
      expect(row.top + 3, lessThan(site.top), reason: 'hors du texte');

      // Au-dessus du texte de ZZ Site, dans sa bande de ligne.
      await tester.tapAt(Offset(site.center.dx, row.top + 3));
      await pumpFrames(tester);
      expect(inPath('ZZ Site'), findsNothing);
      expect(inPath('ZZ Étage'), findsOneWidget, reason: 'ZZ Site révélé');
      await tapEmptyBelow(tester);
      expect(inPath('ZZ Site'), findsOneWidget, reason: 'recondensé');

      // Moitié gauche du séparateur : segment précédent.
      await tester.tapAt(Offset(separator.left + 2, row.bottom - 3));
      await pumpFrames(tester);
      expect(inPath('ZZ Étage'), findsOneWidget, reason: 'ZZ Site révélé');
      expect(inPath('ZZ Site'), findsNothing);
      await tapEmptyBelow(tester);

      // Moitié droite : segment suivant.
      await tester.tapAt(Offset(separator.right - 2, row.center.dy));
      await pumpFrames(tester);
      expect(pathRow(), findsNothing, reason: 'ZZ Étage révélé');
      await tapEmptyBelow(tester);
      expect(pathRow(), findsOneWidget);

      // Espace libre après le dernier segment : nœud le plus profond. ZZ Site
      // révélé d'abord, pour que « ZZ Étage › ZZ Aile » laisse de la place.
      await tester.tap(inPath('ZZ Site'));
      await pumpFrames(tester);
      final shortRow = tester.getRect(pathRow());
      final wing = tester.getRect(inPath('ZZ Aile'));
      final zoneC = shortRow.right - TreeHierarchy.actionColumnWidth - 4;
      expect(wing.right, lessThan(zoneC - 4), reason: 'espace libre');
      final trailingX = (wing.right + zoneC) / 2;
      await tester.tapAt(Offset(trailingX, shortRow.center.dy));
      await pumpFrames(tester);
      expect(inPath('ZZ Aile'), findsNothing, reason: 'ZZ Aile révélé');
      expect(inPath('ZZ Site'), findsOneWidget);
      expect(inPath('ZZ Étage'), findsOneWidget);

      await disposeNavigation(tester);
    });

    testWidgets(
        'Segment révélé : consultation par appui moyen et balayage individuels',
        (tester) async {
      await seedChain(tester);
      await pumpNavigation(tester);

      await tester.tap(inPath('ZZ Étage'));
      await pumpFrames(tester);
      expect(pathRow(), findsNothing);

      await mediumPress(tester, treeText('ZZ Étage (1)'));
      expect(find.byType(InventoryInlineSheet), findsOneWidget);

      await tester.drag(treeText('ZZ Étage (1)'), const Offset(260, 0));
      await pumpFrames(tester);
      for (final label in [AppStrings.rename, AppStrings.delete]) {
        expect(
          find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == label,
          ),
          findsOneWidget,
          reason: label,
        );
      }

      await disposeNavigation(tester);
    });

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
      // ZZ Site, seul au-dessus, ne forme plus de chaîne avec la racine.
      expect(pathRow(), findsNothing);
      expect(treeText('ZZ Site (1)'), findsOneWidget);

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
