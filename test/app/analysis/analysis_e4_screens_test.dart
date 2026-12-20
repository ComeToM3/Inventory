import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/analysis/acquisition_consultation.dart';
import 'package:inventory/app/analysis/acquisition_editor_screen.dart';
import 'package:inventory/app/analysis/analysis_subject_screen.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_dialog.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/purchase_acquire_screen.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/analysis/analysis_records.dart';
import 'package:inventory/core/domain/analysis/decimal_amount.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';

import '../../helpers/engine_fixtures.dart';
import 'visual_proof.dart';

/// V5-DEV-04 — Analyse made operable: « Analyse » from Biens, the
/// acquisition sheet, the live acquisition screen, deletion consequences,
/// the paid price scope of a purchase.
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

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(home: home),
      ),
    );
    await pumpFrames(tester, 20);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester);
  }

  /// Maison › Lampe with one acquisition (IKEA, 100,00 $) carrying a
  /// purchase proof, and Chaise without anything.
  Future<({String lamp, String chair, String acquisition})> seed(
    WidgetTester tester,
  ) async => (await tester.runAsync(() async {
    final home = await engine.createUnderRoot(
      name: 'Maison',
      type: NodeType.location,
    );
    final lamp = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      parentId: home.id,
    );
    final chair = await engine.createUnderRoot(
      name: 'Chaise',
      type: NodeType.item,
      parentId: home.id,
    );
    final acquisition = await engine.saveAcquisition(
      draft: AcquisitionDraft(
        acquiredOn: '2024-05-01',
        supplier: 'IKEA',
        lines: [
          AcquisitionLineDraft(
            subjectNodeId: lamp.id,
            lineAmount: DecimalAmount.parse('100'),
          ),
        ],
      ),
      documents: const [
        NodeDocumentWrite(
          displayName: 'recu.pdf',
          relPath: 'documents/recu.pdf',
          mimeType: 'application/pdf',
          byteSize: 10,
          qualification: DocumentQualification.purchaseProof,
        ),
      ],
    );
    await engine.runAcquisitionReprise();
    // The space ensures its permanent root when first shown (V5-DEV-05);
    // done here so that « writes nothing » measures the screens themselves.
    await engine.ensurePermanentRoot(space: InventorySpace.analysis);
    return (lamp: lamp.id, chair: chair.id, acquisition: acquisition);
  }))!;

  Future<List<int>> counts(WidgetTester tester) async => (await tester.runAsync(
    () async => [
      (await database.select(database.acquisitions).get()).length,
      (await database.select(database.acquisitionLines).get()).length,
      (await database.select(database.documents).get()).length,
      (await database.select(database.documentLinks).get()).length,
      (await database.select(database.nodes).get()).length,
    ],
  ))!;

  Finder swipeIcon(IconData icon) => find
      .descendant(of: find.byType(TreeSwipeRow), matching: find.byIcon(icon))
      .hitTestable();

  Finder inDialog(String text) => find.descendant(
    of: find.byType(InventoryDialog),
    matching: find.text(text),
  );

  testWidgets('Biens : « Analyse » au balayage RTL ouvre acquisitions et '
      'documents du bien sans écrire ; retour dans le contexte Biens', (
    tester,
  ) async {
    await seed(tester);
    await pumpApp(
      tester,
      MainNavigationScreen(engine: engine, database: database),
    );
    expect(find.text('Lampe'), findsOneWidget);
    final before = await counts(tester);

    await tester.drag(find.text('Lampe'), const Offset(-300, 0));
    await pumpFrames(tester);
    expect(swipeIcon(Icons.insights_outlined), findsOneWidget);
    await tester.tap(swipeIcon(Icons.insights_outlined));
    await pumpFrames(tester);

    expect(find.byType(AnalysisSubjectScreen), findsOneWidget);
    expect(
      find.text(
        '${AppStrings.analysisPosition} : Inventaire › Maison',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('${AppStrings.analysisAcquisitions} (1)'), findsOneWidget);
    expect(find.textContaining('IKEA'), findsOneWidget);
    expect(find.text(AppStrings.analysisOpenGoodSheet), findsOneWidget);
    expect(await counts(tester), before, reason: 'ouverture sans écriture');

    await tester.pageBack();
    await pumpFrames(tester);
    expect(find.text('· ${AppStrings.spaceGoods}'), findsOneWidget);
    expect(find.text('Lampe'), findsOneWidget);
    await dispose(tester);
  });

  testWidgets('bien sans acquisition : présenté hors Analyse, sans montant '
      'fictif', (tester) async {
    final ids = await seed(tester);
    await pumpApp(
      tester,
      AnalysisSubjectScreen(engine: engine, nodeId: ids.chair),
    );
    expect(find.text(AppStrings.analysisNotMember), findsOneWidget);
    expect(find.text('${AppStrings.analysisAcquisitions} (0)'), findsOneWidget);
    expect(find.textContaining('0,00'), findsNothing);
    await dispose(tester);
  });

  testWidgets('fiche d’acquisition : préremplie pour le bien ; Annuler '
      'n’écrit rien ; Enregistrer valide et la consultation se met à jour', (
    tester,
  ) async {
    final ids = await seed(tester);
    await pumpApp(
      tester,
      AnalysisSubjectScreen(engine: engine, nodeId: ids.lamp),
    );
    final before = await counts(tester);

    await tester.tap(find.text(AppStrings.analysisNewAcquisition));
    await pumpFrames(tester);
    expect(find.byType(AcquisitionEditorScreen), findsOneWidget);
    expect(
      find.text('${AppStrings.analysisLineSubject} : Lampe'),
      findsOneWidget,
    );
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.analysisSupplier),
      'Quincaillerie',
    );
    await pumpFrames(tester, 4);
    await tester.tap(find.text(AppStrings.cancel).last);
    await pumpFrames(tester);
    expect(inDialog(AppStrings.discard), findsOneWidget);
    await tester.tap(inDialog(AppStrings.discard));
    await pumpFrames(tester);
    expect(find.byType(AcquisitionEditorScreen), findsNothing);
    expect(await counts(tester), before, reason: 'annulation sans écriture');

    await tester.tap(find.text(AppStrings.analysisNewAcquisition));
    await pumpFrames(tester);
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.analysisSupplier),
      'Quincaillerie',
    );
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.analysisLineAmount),
      '12,50',
    );
    await pumpFrames(tester, 4);
    await tester.tap(find.text(AppStrings.save));
    await pumpFrames(tester, 20);

    expect(find.byType(AcquisitionConsultationScreen), findsOneWidget);
    expect(
      find.text(
        '${AppStrings.analysisSupplier} : Quincaillerie',
        findRichText: true,
      ),
      findsOneWidget,
    );
    final saved = (await tester.runAsync(
      () => database.select(database.acquisitions).get(),
    ))!;
    expect(saved, hasLength(2));
    final line = (await tester.runAsync(
      () => (database.select(
        database.acquisitionLines,
      )..where((l) => l.lineAmount.equals(1250))).getSingle(),
    ))!;
    expect(line.subjectNodeId, ids.lamp);

    await tester.pageBack();
    await pumpFrames(tester);
    expect(
      find.text('${AppStrings.analysisAcquisitions} (2)'),
      findsOneWidget,
      reason: 'actualisation immédiate',
    );
    await dispose(tester);
  });

  testWidgets('montant invalide : message, rien n’est écrit', (tester) async {
    final ids = await seed(tester);
    final view = (await tester.runAsync(engine.loadAnalysisView))!;
    await pumpApp(
      tester,
      AcquisitionEditorScreen(
        engine: engine,
        view: view,
        subjectNodeId: ids.lamp,
      ),
    );
    final before = await counts(tester);
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.analysisLineAmount),
      '12,5,0',
    );
    await tester.tap(find.text(AppStrings.save));
    await pumpFrames(tester);
    expect(find.text(AppStrings.analysisAmountInvalid), findsOneWidget);
    expect(await counts(tester), before);
    await dispose(tester);
  });

  testWidgets('suppression d’une acquisition : conséquences affichées, '
      'annulable ; confirmée, le document est conservé', (tester) async {
    final ids = await seed(tester);
    final view = (await tester.runAsync(engine.loadAnalysisView))!;
    await pumpApp(
      tester,
      AcquisitionConsultationScreen(
        engine: engine,
        view: view,
        acquisitionId: ids.acquisition,
      ),
    );
    final before = await counts(tester);

    await tester.tap(find.text(AppStrings.delete));
    await pumpFrames(tester);
    expect(inDialog(AppStrings.analysisDeleteAcquisitionTitle), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(InventoryDialog),
        matching: find.textContaining('« Lampe » n’aura plus'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(InventoryDialog),
        matching: find.textContaining('Son document est conservé'),
      ),
      findsOneWidget,
    );
    await tester.tap(inDialog(AppStrings.cancel));
    await pumpFrames(tester);
    expect(await counts(tester), before);

    await tester.tap(find.text(AppStrings.delete));
    await pumpFrames(tester);
    await tester.tap(inDialog(AppStrings.delete));
    await pumpFrames(tester);
    final after = await counts(tester);
    expect(after[0], before[0] - 1);
    expect(after[2], before[2], reason: 'l’original reste');
    final pending = (await tester.runAsync(
      engine.loadAnalysisView,
    ))!.pendingDocuments;
    expect(pending.single.displayName, 'recu.pdf');
    await dispose(tester);
  });

  testWidgets('suppression d’erreur d’un bien : conséquences dans Analyse '
      'avant confirmation (S-50)', (tester) async {
    await seed(tester);
    await pumpApp(
      tester,
      MainNavigationScreen(engine: engine, database: database),
    );
    final before = await counts(tester);
    await tester.drag(find.text('Lampe'), const Offset(300, 0));
    await pumpFrames(tester);
    await tester.tap(swipeIcon(Icons.delete_outline));
    await pumpFrames(tester);
    expect(
      find.descendant(
        of: find.byType(InventoryDialog),
        matching: find.textContaining('Son acquisition sera supprimée.'),
      ),
      findsOneWidget,
    );
    await tester.tap(inDialog(AppStrings.cancel));
    await pumpFrames(tester);
    expect(await counts(tester), before);
    await dispose(tester);
  });

  testWidgets('achat de plusieurs biens avec prix : portée du prix demandée', (
    tester,
  ) async {
    final need = (await tester.runAsync(() async {
      await engine.goodsRoot();
      return engine.createUnderRoot(
        name: 'Chaises',
        type: NodeType.item,
        space: InventorySpace.toBuy,
        quantity: 3,
      );
    }))!;
    final toBuy = InventoryTreeController(engine, space: InventorySpace.toBuy);
    final goods = InventoryTreeController(engine);
    final stock = InventoryTreeController(engine, space: InventorySpace.stock);
    addTearDown(() {
      toBuy.dispose();
      goods.dispose();
      stock.dispose();
    });
    await pumpApp(
      tester,
      PurchaseAcquireScreen(
        toBuyController: toBuy,
        goodsController: goods,
        stockController: stock,
        need: need,
        initialDestination: InventorySpace.goods,
      ),
    );
    expect(find.text(AppStrings.paidPriceScope), findsNothing);
    final price = find.byType(TextField).last;
    await tester.ensureVisible(price);
    await tester.enterText(price, '45');
    await pumpFrames(tester, 4);
    expect(find.text(AppStrings.paidPriceScope), findsOneWidget);
    expect(find.text(AppStrings.paidPriceUnit), findsOneWidget);
    expect(find.text(AppStrings.paidPriceTotal), findsOneWidget);
    await dispose(tester);
  });

  testWidgets(
    'preuve visuelle E4 (rendu réel des polices) — hors suite courante',
    (tester) async {
      await loadMaterialFonts();
      final ids = await seed(tester);
      await tester.runAsync(
        () => engine.addDocument(
          const NodeDocumentWrite(
            displayName: 'notice-lampe.pdf',
            relPath: 'documents/notice-lampe.pdf',
            mimeType: 'application/pdf',
            byteSize: 2048,
            qualification: DocumentQualification.other,
          ),
          nodeId: ids.lamp,
        ),
      );
      final proof = visualProofDir!;
      await pumpApp(
        tester,
        AnalysisSubjectScreen(engine: engine, nodeId: ids.lamp),
      );
      await captureBoundary(tester, boundaryKey, '$proof/e4-bien-analyse.png');

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await pumpFrames(tester);
      await captureBoundary(
        tester,
        boundaryKey,
        '$proof/e4-actions-document.png',
      );
      await tester.tapAt(const Offset(20, 20));
      await pumpFrames(tester);

      await tester.tap(find.text(AppStrings.analysisNewAcquisition));
      await pumpFrames(tester);
      await captureBoundary(
        tester,
        boundaryKey,
        '$proof/e4-fiche-acquisition.png',
      );
      await tester.pageBack();
      await pumpFrames(tester);

      await tester.tap(find.textContaining('IKEA'));
      await pumpFrames(tester);
      await captureBoundary(
        tester,
        boundaryKey,
        '$proof/e4-acquisition-consultation.png',
      );
      await dispose(tester);
    },
    skip: visualProofDir == null,
  );
}
