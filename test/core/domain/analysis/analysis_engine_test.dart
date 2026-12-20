import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/analysis/acquisition_aggregator.dart';
import 'package:inventory/core/domain/analysis/analysis_integrity.dart';
import 'package:inventory/core/domain/analysis/analysis_records.dart';
import 'package:inventory/core/domain/analysis/decimal_amount.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/domain/purchase_models.dart';
import 'package:inventory/core/environment/environment_catalog.dart';

/// V5-DEV-02 — Analyse operations in the engine: reprise (idempotent,
/// atomic, non-destructive), S-12 continuity, hosting, history, error
/// deletion, field corrections, documents, profile independence.
void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  late String home;
  var clock = DateTime.utc(2026, 3, 10, 15);

  setUp(() async {
    clock = DateTime.utc(2026, 3, 10, 15);
    db = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(db, clock: () => clock);
    final root = await engine.ensurePermanentRoot(space: InventorySpace.goods);
    home = (await engine.createNode(
      name: 'Maison',
      type: NodeType.location,
      parentId: root.id,
    )).id;
  });

  tearDown(() => db.close());

  Future<String> good(
    String name, {
    int quantity = 1,
    String? purchaseDate,
    int? purchasePriceCents,
    String? purchasePlace,
  }) async => (await engine.createNode(
    name: name,
    type: NodeType.item,
    parentId: home,
    quantity: quantity,
    purchaseDate: purchaseDate,
    purchasePriceCents: purchasePriceCents,
    purchasePlace: purchasePlace,
  )).id;

  /// Need of [desired] bought [bought] into Biens before V5-DEV-04: only the
  /// V4 event remains, as in a base that the reprise has not seen yet (the
  /// acquisition and journal key now written by `acquireNeed` are removed).
  Future<({String need, String good})> buy(
    String name, {
    int desired = 1,
    int bought = 1,
    int? paid,
  }) async {
    final toBuyRoot = await engine.ensurePermanentRoot(space: InventorySpace.toBuy);
    final need = await engine.createNode(
      name: name,
      type: NodeType.item,
      space: InventorySpace.toBuy,
      parentId: toBuyRoot.id,
      quantity: desired,
    );
    final journalBefore = await (db.select(db.appPreferences)
          ..where((p) => p.key.equals(InventoryAnalysisOperations.repriseJournalKey)))
        .getSingleOrNull();
    await engine.acquireNeed(
      need.id,
      quantity: bought,
      destinationSpace: InventorySpace.goods,
      destinationParentId: home,
      paidPriceCents: paid,
      paidPriceScope: PaidPriceScope.total,
    );
    final event = await (db.select(db.purchaseEvents)
          ..where((e) => e.needNodeId.equals(need.id)))
        .getSingle();
    await (db.delete(db.acquisitions)..where((a) => a.sourceRef.equals(event.id))).go();
    if (journalBefore == null) {
      await (db.delete(db.appPreferences)
            ..where((p) => p.key.equals(InventoryAnalysisOperations.repriseJournalKey)))
          .go();
    } else {
      await db.into(db.appPreferences).insertOnConflictUpdate(journalBefore);
    }
    return (need: need.id, good: event.destinationNodeId!);
  }

  Future<List<AcquisitionRow>> acquisitions() =>
      db.select(db.acquisitions).get();

  Future<List<Map<String, Object?>>> sources() async => [
    for (final row in await db.customSelect(
      'SELECT * FROM purchase_events ORDER BY id',
    ).get())
      row.data,
    for (final row in await db.customSelect(
      'SELECT id, purchase_date, purchase_price_cents, purchase_place, '
      'financial_value_cents FROM nodes ORDER BY id',
    ).get())
      row.data,
  ];

  Future<AcquisitionAggregator> aggregator() async =>
      AcquisitionAggregator(await engine.loadAnalysisProjection());

  group('reprise', () {
    test('À acheter et anciens champs repris ; sources intactes ; '
        'idempotente', () async {
      final bought = await buy('Frigo', paid: 89999);
      final lamp = await good(
        'Lampe',
        purchaseDate: '2024-05-01',
        purchasePriceCents: 2500,
        purchasePlace: 'IKEA',
      );
      await good('Chaise');
      final before = await sources();

      final report = await engine.runAcquisitionReprise();
      expect(report.toBuyCreated, 1);
      expect(report.legacyCreated, 1);

      final rows = await acquisitions();
      final toBuy = rows.singleWhere((a) => a.origin == 'to_buy');
      expect(toBuy.acquiredOn, isNotNull);
      expect(toBuy.currency, 'CAD');
      expect(toBuy.totalAmount, isNull);
      final legacy = rows.singleWhere((a) => a.origin == 'legacy_fields');
      expect([legacy.sourceRef, legacy.acquiredOn, legacy.supplier],
          [lamp, '2024-05-01', 'IKEA']);
      final lines = await db.select(db.acquisitionLines).get();
      expect(
        lines.map((l) => (l.subjectNodeId, l.lineAmount, l.quantityValue)).toSet(),
        {(bought.good, 89999, 1), (lamp, 2500, null)},
      );
      expect(await sources(), before, reason: 'I9 : sources jamais modifiées');

      final again = await engine.runAcquisitionReprise();
      expect([again.toBuyCreated, again.legacyCreated], [0, 0]);
      expect(again.alreadyProcessed, 2);
      expect(await acquisitions(), hasLength(2));
      final journal = (await engine.readRepriseJournal())!;
      expect(journal['processed'], containsAll(['to_buy:${toBuy.sourceRef}', 'legacy_fields:$lamp']));
      expect(journal['first_run'], isA<Map<String, Object?>>());
    });

    test('bien retiré : achat repris, compté dans l’historique', () async {
      final bought = await buy('Vélo', paid: 30000);
      await engine.withdrawItem(bought.good, WithdrawalReason.sale);
      await engine.runAcquisitionReprise();
      final agg = await aggregator();
      expect(agg.activeSpending().total.isEmpty, isTrue);
      expect(agg.historicalSpending().total['CAD']!.value, DecimalAmount.parse('300'));
      expect(agg.projection.isMember(bought.good), isFalse);
    });

    test('paire indistincte : comptée une fois ; résolue en deux achats', () async {
      final bought = await buy('Four', paid: 50000);
      await (db.update(db.nodes)..where((n) => n.id.equals(bought.good))).write(
        const NodesCompanion(purchasePriceCents: Value(50000)),
      );
      final report = await engine.runAcquisitionReprise();
      expect(report.pairsFlagged, 1);
      final legacy = (await acquisitions()).singleWhere((a) => a.origin == 'legacy_fields');
      expect(legacy.reviewState, 'to_review');
      expect(legacy.duplicateOfId, isNotNull);
      var agg = await aggregator();
      expect(agg.ownCost(bought.good)['CAD']!.value, DecimalAmount.parse('500'));

      await engine.confirmDistinctAcquisition(legacy.id);
      agg = await aggregator();
      expect(agg.ownCost(bought.good)['CAD']!.value, DecimalAmount.parse('1000'));
    });

    test('prix pour plusieurs unités : valeur gardée, portée incertaine', () async {
      final bought = await buy('Verres', desired: 6, bought: 6, paid: 3000);
      await engine.runAcquisitionReprise();
      final state = (await db.select(db.acquisitionFieldStates).get()).single;
      expect(state.state, 'uncertain');
      expect(state.field, 'line_amount');
      expect(jsonDecode(state.detail!)['reason'], 'paid_price_scope_unknown');
      final cost = (await aggregator()).ownCost(bought.good)['CAD']!;
      expect(cost.value, DecimalAmount.parse('30'));
      expect(cost.uncertain, isTrue);
    });

    test('achat supprimé par l’utilisateur : jamais recréé', () async {
      await buy('Grille-pain', paid: 2999);
      await engine.runAcquisitionReprise();
      await engine.deleteAcquisition((await acquisitions()).single.id);
      final report = await engine.runAcquisitionReprise();
      expect(report.toBuyCreated, 0);
      expect(await acquisitions(), isEmpty);
    });

    test('nouvelle source après une première reprise : reprise incrémentale', () async {
      await engine.runAcquisitionReprise();
      await buy('Bouilloire', paid: 4000);
      expect((await engine.runAcquisitionReprise()).toBuyCreated, 1);
    });

    test('échec pendant la reprise : rien d’écrit ; reprise suivante complète', () async {
      await buy('Frigo', paid: 1000);
      await good('Lampe', purchasePriceCents: 500);
      await db.customStatement(
        'CREATE TRIGGER inject_failure BEFORE INSERT ON acquisition_lines '
        "WHEN (SELECT count(*) FROM acquisition_lines) >= 1 "
        "BEGIN SELECT RAISE(ABORT, 'injected'); END",
      );
      await expectLater(
        engine.runAcquisitionReprise(),
        throwsA(isA<InventoryException>()),
      );
      expect(await acquisitions(), isEmpty);
      expect(await db.select(db.acquisitionLines).get(), isEmpty);
      expect(await engine.readRepriseJournal(), isNull);

      await db.customStatement('DROP TRIGGER inject_failure');
      final report = await engine.runAcquisitionReprise();
      expect([report.toBuyCreated, report.legacyCreated], [1, 1]);
    });

    test('indépendance des profils : chaque base a sa reprise', () async {
      final otherDb = InventoryDatabase(NativeDatabase.memory());
      addTearDown(otherDb.close);
      final other = InventoryEngine(otherDb);
      await other.ensurePermanentRoot(space: InventorySpace.goods);
      await buy('Frigo', paid: 1000);
      await engine.runAcquisitionReprise();
      expect(await otherDb.select(otherDb.acquisitions).get(), isEmpty);
      expect(await other.readRepriseJournal(), isNull);
      expect((await other.runAcquisitionReprise()).toBuyCreated, 0);
      expect(await acquisitions(), hasLength(1));
    });
  });

  group('continuité S-12', () {
    test('suppression d’un besoin partiellement acquis : l’achat survit', () async {
      final bought = await buy('Ampoules', desired: 4, bought: 2, paid: 1200);
      await engine.deleteNodePermanently(bought.need);
      expect(await db.select(db.purchaseEvents).get(), isEmpty);
      final row = (await acquisitions()).single;
      expect(row.origin, 'to_buy');
      final line = (await db.select(db.acquisitionLines).get()).single;
      expect(line.subjectNodeId, bought.good);
      expect(line.lineAmount, 1200);
      expect((await engine.runAcquisitionReprise()).toBuyCreated, 0);
    });

    test('échec de la reprise du besoin : suppression annulée, événements '
        'conservés', () async {
      final bought = await buy('Piles', desired: 4, bought: 1, paid: 500);
      await db.customStatement(
        'CREATE TRIGGER inject_failure BEFORE INSERT ON acquisitions '
        "BEGIN SELECT RAISE(ABORT, 'injected'); END",
      );
      await expectLater(
        engine.deleteNodePermanently(bought.need),
        throwsA(isA<InventoryException>()),
      );
      expect(await db.select(db.purchaseEvents).get(), hasLength(1));
      expect((await engine.getNode(bought.need)).status, NodeStatus.active);
    });
  });

  group('opérations', () {
    test('achat manuel multi-éléments : décimales, devise, ligne non '
        'attribuée ; corrections tracées', () async {
      final tv = await good('Télé');
      final stand = await good('Meuble télé');
      final id = await engine.createAcquisition(
        AcquisitionDraft(
          acquiredOn: '2026-12-01',
          supplier: 'Boutique',
          currency: 'usd',
          total: DecimalAmount.parse('1100.005'),
          lines: [
            AcquisitionLineDraft(subjectNodeId: tv, lineAmount: DecimalAmount.parse('800')),
            AcquisitionLineDraft(
              subjectNodeId: stand,
              quantity: DecimalAmount.parse('2.5'),
              quantityUnit: 'm',
              unitAmount: DecimalAmount.parse('100.002'),
            ),
            AcquisitionLineDraft(description: 'Livraison', lineAmount: DecimalAmount.parse('50')),
          ],
        ),
      );
      final row = (await acquisitions()).single;
      expect([row.currency, row.amountScale, row.totalAmount], ['USD', 3, 1100005]);
      final agg = await aggregator();
      expect(agg.ownCost(stand)['USD']!.value, DecimalAmount.parse('250.005'));
      expect(agg.ownCost(stand)['USD']!.computed, isTrue);
      final root = agg.activeSpending();
      expect(root.total['USD']!.value, DecimalAmount.parse('1100.005'));
      expect(root.unattributedLines['USD']!.value, DecimalAmount.parse('50'));
      expect(root.nonVentilated['USD']!.value, DecimalAmount.parse('0'));
      expect(root.total['CAD'], isNull);

      // A manual value changed: no state. A reprised one: user_corrected.
      final lines = await (db.select(db.acquisitionLines)
            ..orderBy([(l) => OrderingTerm.asc(l.sortIndex)]))
          .get();
      await engine.updateAcquisition(
        id,
        AcquisitionDraft(
          acquiredOn: '2026-12-02',
          currency: 'USD',
          total: DecimalAmount.parse('1100.005'),
          lines: [
            AcquisitionLineDraft(
              existingLineId: lines.first.id,
              subjectNodeId: tv,
              lineAmount: DecimalAmount.parse('850'),
            ),
          ],
        ),
      );
      expect(await db.select(db.acquisitionFieldStates).get(), isEmpty);
      expect(await db.select(db.acquisitionLines).get(), hasLength(1));

      final bought = await buy('Radio', desired: 2, bought: 2, paid: 4000);
      await engine.runAcquisitionReprise();
      final reprised = (await acquisitions()).singleWhere((a) => a.origin == 'to_buy');
      final line = (await (db.select(db.acquisitionLines)
            ..where((l) => l.acquisitionId.equals(reprised.id)))
          .get()).single;
      await engine.updateAcquisition(
        reprised.id,
        AcquisitionDraft(
          acquiredOn: reprised.acquiredOn,
          lines: [
            AcquisitionLineDraft(
              existingLineId: line.id,
              subjectNodeId: bought.good,
              quantity: DecimalAmount.parse('2'),
              lineAmount: DecimalAmount.parse('80'),
            ),
          ],
        ),
      );
      final state = (await (db.select(db.acquisitionFieldStates)
            ..where((s) => s.acquisitionId.equals(reprised.id)))
          .get()).single;
      expect(state.state, 'user_corrected');
      final detail = jsonDecode(state.detail!) as Map;
      expect(detail['original'], '40.00');
      expect(detail['previous_state'], 'uncertain');
    });

    test('valeurs refusées : devise, date, précision, quantité, sujet', () async {
      final stockRoot = await engine.ensurePermanentRoot(space: InventorySpace.stock);
      Future<void> refused(AcquisitionDraft draft, InventoryErrorCode code) =>
          expectLater(
            engine.createAcquisition(draft),
            throwsA(isA<InventoryException>().having((e) => e.code, 'code', code)),
          );
      await refused(const AcquisitionDraft(currency: 'CA'), InventoryErrorCode.invalidAcquisitionData);
      await refused(const AcquisitionDraft(acquiredOn: '2026-02-30'), InventoryErrorCode.invalidAcquisitionData);
      await refused(
        AcquisitionDraft(total: DecimalAmount.parse('1.0000001')),
        InventoryErrorCode.invalidAcquisitionData,
      );
      await refused(
        AcquisitionDraft(lines: [AcquisitionLineDraft(quantity: DecimalAmount.parse('0'))]),
        InventoryErrorCode.invalidAcquisitionData,
      );
      await refused(
        AcquisitionDraft(lines: [AcquisitionLineDraft(subjectNodeId: stockRoot.id)]),
        InventoryErrorCode.invalidAcquisitionSubject,
      );
      expect(await acquisitions(), isEmpty);
    });

    test('rattachement ; retrait du bien : élément replacé dans Services ; '
        'contrôle d’intégrité vide', () async {
      final car = await good('Voiture');
      final insurance = await engine.createAnalysisItem('Assurance', hostNodeId: car);
      final subscription = await engine.createAnalysisItem('Abonnement');
      await engine.createAcquisition(
        AcquisitionDraft(
          total: DecimalAmount.parse('1200'),
          lines: [AcquisitionLineDraft(subjectNodeId: insurance, lineAmount: DecimalAmount.parse('1200'))],
        ),
      );
      var projection = await engine.loadAnalysisProjection();
      expect(projection.projectedParentOf(insurance), car);
      expect(projection.hostGoodIds, {car});
      expect(
        (await engine.getNode(subscription)).parentId,
        InventoryAnalysisOperations.servicesGroupId,
      );

      await engine.withdrawItem(car, WithdrawalReason.sale);
      final moved = await (db.select(db.nodes)..where((n) => n.id.equals(insurance))).getSingle();
      expect(moved.hostNodeId, isNull);
      expect(moved.parentId, InventoryAnalysisOperations.servicesGroupId);
      projection = await engine.loadAnalysisProjection();
      expect(checkAnalysisIntegrity(projection.snapshot), isEmpty);
      final agg = AcquisitionAggregator(projection);
      expect(
        agg.branchCost(InventoryAnalysisOperations.servicesGroupId)['CAD']!.value,
        DecimalAmount.parse('1200'),
      );
      await expectLater(
        engine.hostAnalysisItem(insurance, car),
        throwsA(isA<InventoryException>().having(
          (e) => e.code, 'code', InventoryErrorCode.invalidAnalysisHost,
        )),
      );
    });

    test('Analyse hors propagation d’environnement ; création de nœuds '
        'Analyse par createNode toujours refusée', () async {
      await engine.constituteEnvironment({UsageContext.personal});
      Future<int> outsideAnalysis() async => (await db.select(db.nodes).get())
          .where((n) => n.space != 'analysis')
          .length;
      Future<List<String>> preferences() async => [
        for (final row in await db.select(db.appPreferences).get())
          '${row.key}=${row.value}',
      ]..sort();
      final before = await outsideAnalysis();
      final environment = await preferences();
      final group = await engine.createAnalysisGroup('Abonnements');
      final sub = await engine.createAnalysisGroup('Logiciels', parentId: group);
      final kitchen = await engine.createAnalysisGroup('Cuisine', parentId: group);
      await engine.createAnalysisItem('Streaming', parentId: sub);
      await engine.moveAnalysisNode(sub, null);
      await engine.moveAnalysisNode(kitchen, null);
      expect(await outsideAnalysis(), before);
      expect(await preferences(), environment);
      await expectLater(
        engine.createNode(name: 'X', type: NodeType.item, space: InventorySpace.analysis, parentId: group),
        throwsA(isA<InventoryException>()),
      );
    });

    test('terminer un élément : historique, achats conservés', () async {
      final item = await engine.createAnalysisItem('Garantie');
      await engine.createAcquisition(
        AcquisitionDraft(
          total: DecimalAmount.parse('99'),
          lines: [AcquisitionLineDraft(subjectNodeId: item, lineAmount: DecimalAmount.parse('99'))],
        ),
      );
      await engine.endAnalysisItem(item);
      final row = await (db.select(db.nodes)..where((n) => n.id.equals(item))).getSingle();
      expect([row.status, row.withdrawalReason, row.parentId], ['withdrawn', 'ended', null]);
      final agg = await aggregator();
      expect(agg.historicalSpending().total['CAD']!.value, DecimalAmount.parse('99'));
      expect(await acquisitions(), hasLength(1));
      // Existing withdrawn-goods readers ignore Analyse.
      expect(await engine.getWithdrawnItems(), isEmpty);
    });

    test('suppression pour erreur d’un bien : lignes et achats sans ligne '
        'retirés, documents conservés, rattachements replacés', () async {
      final a = await good('A');
      final b = await good('B');
      final hosted = await engine.createAnalysisItem('Garantie', hostNodeId: a);
      final shared = await engine.createAcquisition(
        AcquisitionDraft(
          total: DecimalAmount.parse('30'),
          lines: [
            AcquisitionLineDraft(subjectNodeId: a, lineAmount: DecimalAmount.parse('10')),
            AcquisitionLineDraft(subjectNodeId: b, lineAmount: DecimalAmount.parse('20')),
          ],
        ),
      );
      final alone = await engine.createAcquisition(
        AcquisitionDraft(lines: [AcquisitionLineDraft(subjectNodeId: a, lineAmount: DecimalAmount.parse('5'))]),
      );
      await engine.syncNodeDocuments(b, documents: const [
        NodeDocumentWrite(displayName: 'f.pdf', relPath: 'documents/f.pdf', mimeType: 'application/pdf', byteSize: 3),
      ]);
      final document = (await db.select(db.documents).getSingle()).id;
      await engine.linkDocument(document, acquisitionId: alone);
      await engine.qualifyDocument(document, DocumentQualification.purchaseProof);

      await engine.deleteNodePermanently(a);
      expect((await acquisitions()).map((r) => r.id), [shared]);
      expect((await db.select(db.acquisitionLines).get()).map((l) => l.subjectNodeId), [b]);
      expect(await db.select(db.documents).get(), hasLength(1), reason: 'I7');
      final links = await db.select(db.documentLinks).get();
      expect(links.map((l) => l.nodeId), [b]);
      final rehosted = await (db.select(db.nodes)..where((n) => n.id.equals(hosted))).getSingle();
      expect(rehosted.parentId, InventoryAnalysisOperations.servicesGroupId);
      final agg = await aggregator();
      expect(agg.activeSpending().nonVentilated['CAD']!.value, DecimalAmount.parse('10'));
    });

    test('documents : dissocier ne supprime rien ; suppression explicite '
        'retire les liens ; appartenance par preuve d’achat', () async {
      final a = await good('A');
      await engine.syncNodeDocuments(a, documents: const [
        NodeDocumentWrite(displayName: 'f.pdf', relPath: 'documents/f.pdf', mimeType: 'application/pdf', byteSize: 3),
      ]);
      final document = (await db.select(db.documents).getSingle()).id;
      expect((await engine.loadAnalysisProjection()).isMember(a), isFalse);
      await engine.qualifyDocument(document, DocumentQualification.purchaseProof);
      expect((await engine.loadAnalysisProjection()).isMember(a), isTrue);
      final link = (await db.select(db.documentLinks).getSingle()).id;
      await engine.unlinkDocument(link);
      expect(await db.select(db.documents).get(), hasLength(1));
      expect((await engine.loadAnalysisProjection()).isMember(a), isFalse);
      await engine.linkDocument(document, nodeId: a);
      expect(await engine.deleteDocument(document), 'documents/f.pdf');
      expect(await db.select(db.documentLinks).get(), isEmpty);
      expect(await db.select(db.documents).get(), isEmpty);
    });
  });

  test('ancêtre permanent : id Services hors des racines', () {
    expect(PermanentRoots.isPermanentId(InventoryAnalysisOperations.servicesGroupId), isFalse);
  });
}
