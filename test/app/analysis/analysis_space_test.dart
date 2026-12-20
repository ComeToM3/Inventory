import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/analysis/acquisition_consultation.dart';
import 'package:inventory/app/analysis/analysis_history_screen.dart';
import 'package:inventory/app/analysis/analysis_tree_screen.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';

import '../../helpers/engine_fixtures.dart';
import 'analysis_fixture.dart';
import 'visual_proof.dart';

/// V5-DEV-03 — Analyse as the fifth destination of the main navigation,
/// rendered on the shared tree base, read-only, with its consultations.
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

  Finder destination(String label) =>
      find.widgetWithText(NavigationDestination, label);

  Future<void> openSpace(WidgetTester tester, String label) async {
    await tester.tap(destination(label));
    await pumpFrames(tester);
  }

  Finder inAnalysis(Finder matching) =>
      find.descendant(of: find.byType(AnalysisTreeScreen), matching: matching);

  Future<void> mediumHold(WidgetTester tester, Finder target) async {
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(
      TreeGesturePolicy.mediumPress + const Duration(milliseconds: 50),
    );
    await gesture.up();
    await pumpFrames(tester);
  }

  testWidgets('cinq destinations, Analyse à droite d’Actions ; les quatre '
      'espaces existants restent atteignables', (tester) async {
    await engine.goodsRoot();
    await pumpNavigation(tester);

    final labels = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();
    expect(labels, [
      AppStrings.spaceGoods,
      AppStrings.spaceStock,
      AppStrings.spaceToBuy,
      AppStrings.spaceActions,
      AppStrings.spaceAnalysis,
    ]);

    for (final label in [
      AppStrings.spaceStock,
      AppStrings.spaceToBuy,
      AppStrings.spaceActions,
      AppStrings.spaceAnalysis,
      AppStrings.spaceGoods,
    ]) {
      await openSpace(tester, label);
      expect(find.text('· $label'), findsOneWidget, reason: label);
    }
    await disposeNavigation(tester);
  });

  testWidgets('balayage de la barre : Actions → Analyse → Biens (circulaire)',
      (tester) async {
    await engine.goodsRoot();
    await pumpNavigation(tester);
    await openSpace(tester, AppStrings.spaceActions);
    final bar = find.byType(NavigationBar);
    Future<void> swipeLeft() async {
      await tester.flingFrom(
        tester.getCenter(bar),
        const Offset(-300, 0),
        1500,
      );
      await pumpFrames(tester);
    }

    await swipeLeft();
    expect(find.text('· ${AppStrings.spaceAnalysis}'), findsOneWidget);
    await swipeLeft();
    expect(find.text('· ${AppStrings.spaceGoods}'), findsOneWidget);
    await disposeNavigation(tester);
  });

  testWidgets('Analyse : pas de recherche ; « Ajouter » et l’historique '
      'sont disponibles', (tester) async {
    final seed = await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    expect(find.byIcon(Icons.search), findsOneWidget, reason: 'Biens');

    await openSpace(tester, AppStrings.spaceAnalysis);
    expect(find.byIcon(Icons.search), findsNothing);
    expect(inAnalysis(find.byType(Checkbox)), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await pumpFrames(tester, 4);
    expect(find.text(AppStrings.add), findsOneWidget);
    expect(find.text(AppStrings.history), findsOneWidget);
    await tester.tap(find.text(AppStrings.history));
    await pumpFrames(tester);
    expect(find.byType(AnalysisHistoryScreen), findsOneWidget);
    expect(find.textContaining(AppStrings.analysisCumulativeTotal),
        findsWidgets);
    await tester.pageBack();
    await pumpFrames(tester);
    expect(seed['A1'], isNotEmpty);
    await disposeNavigation(tester);
  });

  testWidgets('arbre projeté : ancêtres ouverts, valeurs de branche en zone B, '
      'consultation du nœud puis de l’acquisition', (tester) async {
    final seed = await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    await openSpace(tester, AppStrings.spaceAnalysis);

    // Count suffix only when the node has visible children.
    for (final title in [
      'Maison (3)',
      'Salon (2)',
      'Lampe',
      'Tapis',
      'Ordinateur (1)',
      'Table (1)',
      'Logiciels (1)',
    ]) {
      expect(inAnalysis(find.text(title)), findsOneWidget, reason: title);
    }
    for (final hidden in ['Chaise', 'Garage', 'Pelle', 'Vase']) {
      expect(inAnalysis(find.textContaining(hidden)), findsNothing,
          reason: hidden);
    }
    expect(inAnalysis(find.text('130 \$')), findsOneWidget);
    expect(inAnalysis(find.text('30 \$?')), findsOneWidget);
    expect(inAnalysis(find.text('720 \$+?…')), findsOneWidget);
    expect(inAnalysis(find.textContaining(AppStrings.analysisPending)),
        findsOneWidget);

    await tester.tap(inAnalysis(find.text('Lampe')));
    await pumpFrames(tester);
    expect(
      inAnalysis(find.text(
        '${AppStrings.analysisOwnCost} : 130,00 \$',
        findRichText: true,
      )),
      findsOneWidget,
    );
    expect(inAnalysis(find.text('${AppStrings.analysisAcquisitions} (2)')),
        findsOneWidget);
    expect(inAnalysis(find.textContaining('facture-lampe.pdf')),
        findsOneWidget);

    final mixed = inAnalysis(find.textContaining('10/06/2024'));
    expect(mixed, findsOneWidget);
    await tester.ensureVisible(mixed);
    await tester.tap(mixed);
    await pumpFrames(tester);
    expect(find.byType(AcquisitionConsultationScreen), findsOneWidget);
    expect(find.text('${AppStrings.analysisLines} (2)'), findsOneWidget);
    expect(find.textContaining('Vase'), findsWidgets,
        reason: 'la ligne historique reste lisible dans l’acquisition');
    await tester.pageBack();
    await pumpFrames(tester);

    // A medium hold consults an expandable row without folding it.
    await mediumHold(tester, inAnalysis(find.text('Inventaire (2)')));
    expect(inAnalysis(find.text('Maison (3)')), findsOneWidget);
    expect(
      inAnalysis(find.textContaining(
        AppStrings.analysisCumulativeTotal,
        findRichText: true,
      )),
      findsOneWidget,
    );

    // Read-only: no acquisition, node or link was written by consulting.
    expect(await database.select(database.acquisitions).get(), hasLength(7));
    expect(seed['Lampe'], isNotEmpty);
    await disposeNavigation(tester);
  });

  testWidgets('patrimoine vide : message propre, sans donnée fictive',
      (tester) async {
    await engine.goodsRoot();
    await engine.runAcquisitionReprise();
    await pumpNavigation(tester);
    await openSpace(tester, AppStrings.spaceAnalysis);
    expect(find.text('Inventaire'), findsWidgets);
    expect(find.text(InventoryAnalysisOperations.servicesGroupName), findsNothing);
    expect(find.textContaining('0,00'), findsNothing);
    await disposeNavigation(tester);
  });

  testWidgets('actualisation visible : renommage dans Biens reflété dans '
      'Analyse sans redémarrage', (tester) async {
    final seed = await seedAnalysisHeritage(engine, database);
    await pumpNavigation(tester);
    await openSpace(tester, AppStrings.spaceAnalysis);
    expect(inAnalysis(find.text('Lampe')), findsOneWidget);
    await openSpace(tester, AppStrings.spaceGoods);
    await tester.runAsync(() => engine.renameNode(seed['Lampe'], 'Liseuse'));
    await pumpFrames(tester);
    await openSpace(tester, AppStrings.spaceAnalysis);
    expect(inAnalysis(find.text('Liseuse')), findsOneWidget);
    expect(inAnalysis(find.text('Lampe')), findsNothing);
    await disposeNavigation(tester);
  });

  final proofDir = visualProofDir;
  testWidgets(
    'preuve visuelle (rendu réel des polices) — hors suite courante',
    (tester) async {
      await loadMaterialFonts();
      final seed = await seedAnalysisHeritage(engine, database);
      await pumpNavigation(tester);
      await openSpace(tester, AppStrings.spaceAnalysis);
      await captureBoundary(tester, boundaryKey, '$proofDir/analyse-arbre.png');

      await tester.tap(inAnalysis(find.text('Lampe')));
      await pumpFrames(tester);
      await captureBoundary(tester, boundaryKey, '$proofDir/analyse-consultation-noeud.png');

      await mediumHold(tester, inAnalysis(find.text('Inventaire (2)')));
      await captureBoundary(tester, boundaryKey, '$proofDir/analyse-consultation-racine.png');

      final lamp = inAnalysis(find.text('Lampe'));
      await tester.ensureVisible(lamp);
      await pumpFrames(tester, 4);
      await tester.tap(lamp);
      await pumpFrames(tester);
      final mixed = inAnalysis(find.textContaining('10/06/2024'));
      await tester.ensureVisible(mixed);
      await tester.tap(mixed);
      await pumpFrames(tester);
      await captureBoundary(tester, boundaryKey, '$proofDir/analyse-acquisition-mixte.png');
      expect(seed['A2'], isNotEmpty);
      await disposeNavigation(tester);
    },
    skip: proofDir == null,
  );
}
