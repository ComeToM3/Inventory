import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_dialog.dart';
import 'package:inventory/app/inventory_inline_sheet.dart';
import 'package:inventory/app/analysis/analysis_tree_screen.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';

import 'analysis_fixture.dart';
import 'visual_proof.dart';

/// V5-DEV-05 — organisation of Analyse and the acquisition indicator in Biens.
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

  final boundaryKey = GlobalKey();

  Future<void> pumpNavigation(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          home: MainNavigationScreen(engine: engine, database: database),
        ),
      ),
    );
    await pumpFrames(tester, 20);
  }

  Future<void> disposeNavigation(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester);
  }

  Future<void> openAnalysis(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(NavigationDestination, AppStrings.spaceAnalysis));
    await pumpFrames(tester);
  }

  Future<void> mediumHold(WidgetTester tester, Finder target) async {
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(
      TreeGesturePolicy.mediumPress + const Duration(milliseconds: 50),
    );
    await gesture.up();
    await pumpFrames(tester);
  }

  Finder inAnalysis(Finder matching) =>
      find.descendant(of: find.byType(AnalysisTreeScreen), matching: matching);

  testWidgets('sous-ligne Biens : indicateur d’acquisition distinct des documents, '
      'absent pour un hôte sans acquisition propre', (tester) async {
    final seed = await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    // Locations start expanded in Biens; a tap would fold them.
    final lamp = find.text('Lampe');
    expect(lamp, findsWidgets);
    await tester.ensureVisible(lamp.first);
    await mediumHold(tester, lamp.first);
    expect(find.byType(InventoryInlineSheet), findsOneWidget);
    expect(find.bySemanticsLabel(AppStrings.acquisitionIndicator), findsOneWidget);
    expect(find.bySemanticsLabel(AppStrings.documentsIndicator), findsOneWidget);

    await mediumHold(tester, lamp.first);
    final table = find.text('Table');
    expect(table, findsWidgets);
    await tester.ensureVisible(table.first);
    await pumpFrames(tester, 4);
    // Table hosts Abonnement and has no acquisition of its own.
    await mediumHold(tester, table.first);
    expect(find.bySemanticsLabel(AppStrings.acquisitionIndicator), findsNothing);
    expect(seed['Table'], isNotEmpty);
    await disposeNavigation(tester);
  });

  testWidgets('création d’un élément sous un regroupement, sans écrire à l’annulation',
      (tester) async {
    await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    await openAnalysis(tester);
    expect(inAnalysis(find.text('Logiciels (1)')), findsOneWidget);
    final before = (await tester.runAsync(
      () => database.select(database.nodes).get(),
    ))!.length;

    final logiciels = inAnalysis(find.text('Logiciels (1)'));
    final add = find.descendant(
      of: find.ancestor(of: logiciels, matching: find.byType(DragTarget<String>)),
      matching: find.byType(TreeTrailingButton),
    );
    await tester.tap(add);
    await pumpFrames(tester, 4);
    expect(find.text(AppStrings.analysisElement), findsOneWidget);
    await tester.tap(find.text(AppStrings.cancel));
    await pumpFrames(tester, 4);
    expect(
      (await tester.runAsync(() => database.select(database.nodes).get()))!.length,
      before,
    );

    await tester.tap(add);
    await pumpFrames(tester, 4);
    await tester.tap(find.text(AppStrings.analysisElement));
    await pumpFrames(tester, 4);
    expect(find.byType(TreeQuickEntryRow), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Suite bureautique');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);
    final created = (await tester.runAsync(
      () => (database.select(database.nodes)
            ..where((n) => n.name.equals('Suite bureautique')))
          .getSingle(),
    ))!;
    final logicielsId = (await tester.runAsync(
      () => (database.select(database.nodes)
            ..where((n) => n.name.equals('Logiciels')))
          .getSingle(),
    ))!;
    expect(created.parentId, logicielsId.id);
    expect(inAnalysis(find.text('Suite Bureautique')), findsOneWidget);
    expect(inAnalysis(find.text('Logiciels (2)')), findsOneWidget);
    final after = (await tester.runAsync(
      () => database.select(database.nodes).get(),
    ))!.length;
    expect(after, before + 1);
    await disposeNavigation(tester);
  });

  testWidgets('terminer un élément : confirmation, sortie de l’arbre, historique',
      (tester) async {
    await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    await openAnalysis(tester);
    final suite = inAnalysis(find.text('Suite'));
    await tester.ensureVisible(suite);
    await tester.drag(suite, const Offset(280, 0));
    await pumpFrames(tester);
    expect(find.bySemanticsLabel(AppStrings.finishEntry), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(AppStrings.finishEntry));
    await pumpFrames(tester);
    expect(find.byType(InventoryDialog), findsOneWidget);
    await tester.tap(find.text(AppStrings.cancel));
    await pumpFrames(tester);
    expect(inAnalysis(find.text('Suite')), findsOneWidget);

    await tester.drag(inAnalysis(find.text('Suite')), const Offset(280, 0));
    await pumpFrames(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.finishEntry));
    await pumpFrames(tester);
    await tester.tap(find.text(AppStrings.finishEntry).last);
    await pumpFrames(tester);
    expect(inAnalysis(find.text('Suite')), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await pumpFrames(tester, 4);
    await tester.tap(find.text(AppStrings.history));
    await pumpFrames(tester);
    expect(find.textContaining('Suite'), findsWidgets);
    await disposeNavigation(tester);
  });

  testWidgets('suppression d’un élément : conséquences, document conservé',
      (tester) async {
    final seed = await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    await openAnalysis(tester);
    final suite = inAnalysis(find.text('Suite'));
    await tester.drag(suite, const Offset(320, 0));
    await pumpFrames(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.delete));
    await pumpFrames(tester);
    expect(find.textContaining('conserv'), findsWidgets);
    await tester.tap(find.text(AppStrings.cancel));
    await pumpFrames(tester);
    expect(
      (await tester.runAsync(() => engine.getNode(seed['Suite'])))!.isActive,
      isTrue,
    );
    await disposeNavigation(tester);
  });

  testWidgets('renommage d’un bien depuis Analyse : identité commune dans Biens',
      (tester) async {
    await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    await openAnalysis(tester);
    final lamp = inAnalysis(find.text('Lampe'));
    await tester.ensureVisible(lamp);
    await tester.drag(lamp, const Offset(240, 0));
    await pumpFrames(tester);
    await tester.tap(find.bySemanticsLabel(AppStrings.rename));
    await pumpFrames(tester, 4);
    expect(find.byType(TreeQuickEntryRow), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Liseuse');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);
    expect(inAnalysis(find.text('Liseuse')), findsOneWidget);
    await tester.tap(find.widgetWithText(NavigationDestination, AppStrings.spaceGoods));
    await pumpFrames(tester);
    expect(find.text('Liseuse'), findsWidgets);
    expect(find.text('Lampe'), findsNothing);
    await disposeNavigation(tester);
  });

  final proofDir = visualProofDir;
  testWidgets(
    'preuve visuelle E5 (rendu réel des polices) — hors suite courante',
    (tester) async {
      await loadMaterialFonts();
      await seedAnalysisHeritage(engine, database);
      await pumpNavigation(tester);
      await mediumHold(tester, find.text('Lampe').first);
      await captureBoundary(tester, boundaryKey, '$proofDir/e5-indicateur-biens.png');

      await openAnalysis(tester);
      await captureBoundary(tester, boundaryKey, '$proofDir/e5-arbre-analyse.png');
      await tester.drag(inAnalysis(find.text('Suite')), const Offset(280, 0));
      await pumpFrames(tester);
      expect(find.bySemanticsLabel(AppStrings.finishEntry), findsOneWidget);
      await captureBoundary(tester, boundaryKey, '$proofDir/e5-balayage-element.png');
      await disposeNavigation(tester);
    },
    skip: proofDir == null,
  );
}
