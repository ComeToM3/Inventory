import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/analysis/acquisition_aggregator.dart';
import 'package:inventory/core/domain/analysis/acquisition_reprise.dart';
import 'package:inventory/core/domain/analysis/analysis_integrity.dart';
import 'package:inventory/core/domain/analysis/analysis_projection.dart';
import 'package:inventory/core/domain/analysis/analysis_records.dart';
import 'package:inventory/core/domain/analysis/decimal_amount.dart';

/// V5-DEV-02 — pure rules of Analyse: exact amounts, aggregation without
/// double counting, membership and projection, reprise planning, integrity.
void main() {
  const goodsRoot = 'goods-root';
  const analysisRoot = 'analysis-root';

  AnalysisNodeRecord node(
    String id, {
    AnalysisNodeSpace space = AnalysisNodeSpace.goods,
    bool location = false,
    bool container = false,
    String? parent,
    String? host,
    bool active = true,
  }) => AnalysisNodeRecord(
    id: id,
    space: space,
    isLocation: location,
    canContain: location || container,
    parentId: parent,
    hostNodeId: host,
    isActive: active,
    withdrawnAt: active ? null : DateTime.utc(2026),
    ended: !active && space == AnalysisNodeSpace.analysis,
  );

  AcquisitionRecord acquisition(
    String id, {
    String currency = 'CAD',
    int scale = 2,
    int? subtotal,
    int? tax,
    int? fees,
    int? total,
    String? on,
    ReviewState review = ReviewState.confirmed,
    String? duplicateOf,
  }) => AcquisitionRecord(
    id: id,
    acquiredOn: on,
    supplier: null,
    reference: null,
    currency: currency,
    amountScale: scale,
    subtotal: subtotal,
    tax: tax,
    fees: fees,
    total: total,
    origin: AcquisitionOrigin.manual,
    sourceRef: null,
    reviewState: review,
    duplicateOfId: duplicateOf,
  );

  var lineSeq = 0;
  AcquisitionLineRecord line(
    String acquisitionId,
    String? subject, {
    int? amount,
    int? unit,
    int? quantity,
    int quantityScale = 0,
    int? tax,
  }) => AcquisitionLineRecord(
    id: 'l${lineSeq++}',
    acquisitionId: acquisitionId,
    subjectNodeId: subject,
    description: null,
    reference: null,
    quantityValue: quantity,
    quantityScale: quantity == null ? null : quantityScale,
    quantityUnit: null,
    unitAmount: unit,
    lineAmount: amount,
    lineTax: tax,
    sortIndex: lineSeq,
  );

  List<AnalysisNodeRecord> baseNodes() => [
    node(goodsRoot, location: true),
    node(analysisRoot, space: AnalysisNodeSpace.analysis, location: true),
    node('maison', location: true, parent: goodsRoot),
    node('cuisine', location: true, parent: 'maison'),
    node('frigo', parent: 'cuisine'),
    node('four', parent: 'cuisine'),
    node('meuble', container: true, parent: 'maison'),
    node('lampe', parent: 'meuble'),
    node('velo', parent: 'maison', active: false),
    node('garage', location: true, parent: goodsRoot),
  ];

  AcquisitionAggregator aggregate({
    List<AnalysisNodeRecord>? nodes,
    required List<AcquisitionRecord> acquisitions,
    required List<AcquisitionLineRecord> lines,
    List<FieldStateRecord> states = const [],
    List<DocumentRecord> documents = const [],
    List<DocumentLinkRecord> links = const [],
  }) => AcquisitionAggregator(
    AnalysisProjection(
      AnalysisSnapshot(
        nodes: nodes ?? baseNodes(),
        acquisitions: acquisitions,
        lines: lines,
        fieldStates: states,
        documents: documents,
        links: links,
      ),
      goodsRootId: goodsRoot,
      analysisRootId: analysisRoot,
    ),
  );

  DecimalAmount d(String text) => DecimalAmount.parse(text);

  group('montants exacts', () {
    test('somme et produit sans arrondi, échelles mêlées', () {
      expect(d('0.1') + d('0.2'), d('0.3'));
      expect((d('2.750') * d('12.99')).toString(), '35.72250');
      expect(d('1.005').toIntAtScale(2), isNull);
      expect(d('1.50').toIntAtScale(2), 150);
      expect(d('-3.25').toString(), '-3.25');
      expect(d('9223372036854775807').toIntAtScale(0), isNotNull);
      expect(d('9223372036854775808').toIntAtScale(0), isNull);
    });
  });

  group('agrégation', () {
    test('achat sur plusieurs éléments : chaque ligne une seule fois, '
        'non ventilé gardé à part et jamais réparti', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', total: 11500)],
        lines: [line('a', 'frigo', amount: 6000), line('a', 'four', amount: 4000)],
      );
      expect(agg.ownCost('frigo')['CAD']!.value, d('60'));
      expect(agg.ownCost('four')['CAD']!.value, d('40'));
      expect(agg.branchCost('cuisine')['CAD']!.value, d('100'));
      expect(agg.branchCost('maison')['CAD']!.value, d('100'));
      final root = agg.activeSpending();
      expect(root.total['CAD']!.value, d('115'));
      expect(root.activeLines['CAD']!.value, d('100'));
      expect(root.nonVentilated['CAD']!.value, d('15'));
      expect(root.nonVentilated['CAD']!.computed, isTrue);
      expect(root.acquisitionIds, ['a']);
    });

    test('achat mixte actif et historique : contributions distinguées, '
        'achat compté une fois dans l’actif', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', total: 30000)],
        lines: [line('a', 'frigo', amount: 20000), line('a', 'velo', amount: 10000)],
      );
      final active = agg.activeSpending();
      expect(active.total['CAD']!.value, d('300'));
      expect(active.activeLines['CAD']!.value, d('200'));
      expect(active.historicalLines['CAD']!.value, d('100'));
      expect(agg.historicalSpending().acquisitionIds, isEmpty);
      expect(agg.cumulativeSpending().total['CAD']!.value, d('300'));
      expect(agg.branchCost('maison')['CAD']!.value, d('200'));
      expect(agg.ownCost('velo')['CAD']!.value, d('100'));
    });

    test('achat d’un bien retiré : historique seulement', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', total: 5000)],
        lines: [line('a', 'velo', amount: 5000)],
      );
      expect(agg.activeSpending().total.isEmpty, isTrue);
      expect(agg.historicalSpending().total['CAD']!.value, d('50'));
    });

    test('devises séparées, jamais converties ; CAD en tête', () {
      final agg = aggregate(
        acquisitions: [
          acquisition('usd', currency: 'USD', total: 1000),
          acquisition('cad', total: 2000),
          acquisition('eur', currency: 'EUR', scale: 3, total: 1500),
        ],
        lines: [
          line('usd', 'frigo', amount: 1000),
          line('cad', 'frigo', amount: 2000),
          line('eur', 'four', amount: 1500),
        ],
      );
      final cost = agg.branchCost('cuisine');
      expect(cost.currencies, ['CAD', 'EUR', 'USD']);
      expect(cost['USD']!.value, d('10'));
      expect(cost['CAD']!.value, d('20'));
      expect(cost['EUR']!.value, d('1.5'));
    });

    test('absent n’est jamais 0 : somme partielle marquée incomplète', () {
      final agg = aggregate(
        acquisitions: [acquisition('a'), acquisition('b', total: 900)],
        lines: [line('a', 'frigo'), line('b', 'frigo', amount: 900)],
      );
      final own = agg.ownCost('frigo')['CAD']!;
      expect(own.value, d('9'));
      expect(own.incomplete, isTrue);
      final onlyAbsent = aggregate(
        acquisitions: [acquisition('a')],
        lines: [line('a', 'frigo')],
      );
      expect(onlyAbsent.ownCost('frigo')['CAD']!.value, isNull);
      expect(onlyAbsent.ownCost('frigo')['CAD']!.incomplete, isTrue);
      expect(onlyAbsent.activeSpending().total['CAD']!.value, isNull);
    });

    test('quantité décimale × prix unitaire : calculé, exact', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', scale: 3)],
        lines: [line('a', 'lampe', quantity: 2750, quantityScale: 3, unit: 12990)],
      );
      final own = agg.ownCost('lampe')['CAD']!;
      expect(own.value, d('35.7225'));
      expect(own.computed, isTrue);
      expect(own.incomplete, isFalse);
    });

    test('taxe de ligne ajoutée ; sous-total sans taxe connue : incomplet', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', subtotal: 1000)],
        lines: [line('a', 'frigo', amount: 1000, tax: 150)],
      );
      expect(agg.ownCost('frigo')['CAD']!.value, d('11.5'));
      final total = agg.activeSpending().total['CAD']!;
      expect(total.value, d('10'));
      expect(total.incomplete, isTrue);
      expect(total.computed, isTrue);
      expect(agg.activeSpending().nonVentilated.isEmpty, isTrue);
    });

    test('remboursement et remise : montants négatifs conservés', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', total: 7000)],
        lines: [
          line('a', 'frigo', amount: 8000),
          line('a', null, amount: -1000),
        ],
      );
      final root = agg.activeSpending();
      expect(root.total['CAD']!.value, d('70'));
      expect(root.unattributedLines['CAD']!.value, d('-10'));
      expect(root.nonVentilated['CAD']!.value, d('0'));
    });

    test('incertitude conservée jusqu’aux agrégats', () {
      final agg = aggregate(
        acquisitions: [acquisition('a')],
        lines: [line('a', 'frigo', amount: 4000, quantity: 2)],
        states: [
          FieldStateRecord(
            acquisitionId: 'a',
            lineId: 'l${lineSeq - 1}',
            field: AcquisitionField.lineAmount,
            state: FieldStateKind.uncertain,
            provenance: AcquisitionOrigin.toBuy,
            detail: const {'reason': repriseReasonPriceScope},
          ),
        ],
      );
      expect(agg.ownCost('frigo')['CAD']!.uncertain, isTrue);
      expect(agg.branchCost('maison')['CAD']!.uncertain, isTrue);
      expect(agg.activeSpending().total['CAD']!.uncertain, isTrue);
      expect(agg.ownCost('frigo')['CAD']!.value, d('40'));
    });

    test('doublon possible compté une fois ; achat proposé exclu', () {
      final agg = aggregate(
        acquisitions: [
          acquisition('event', total: 5000),
          acquisition(
            'legacy',
            total: 5000,
            review: ReviewState.toReview,
            duplicateOf: 'event',
          ),
          acquisition('engine', total: 999, review: ReviewState.proposed),
        ],
        lines: [
          line('event', 'frigo', amount: 5000),
          line('legacy', 'frigo', amount: 5000),
          line('engine', 'four', amount: 999),
        ],
      );
      expect(agg.ownCost('frigo')['CAD']!.value, d('50'));
      expect(agg.cumulativeSpending().acquisitionIds, ['event']);
      expect(agg.ownCost('four').isEmpty, isTrue);
      expect(agg.projection.isMember('four'), isFalse);
    });

    test('doublon désigné disparu : l’achat restant est compté', () {
      final agg = aggregate(
        acquisitions: [
          acquisition('legacy', total: 5000, review: ReviewState.toReview),
        ],
        lines: [line('legacy', 'frigo', amount: 5000)],
      );
      expect(agg.ownCost('frigo')['CAD']!.value, d('50'));
    });

    test('période inclusive ; achats sans date à part', () {
      final agg = aggregate(
        acquisitions: [
          acquisition('nov', total: 100, on: '2026-11-30'),
          acquisition('dec', total: 200, on: '2026-12-01'),
          acquisition('none', total: 400),
        ],
        lines: [
          line('nov', 'frigo', amount: 100),
          line('dec', 'frigo', amount: 200),
          line('none', 'frigo', amount: 400),
        ],
      );
      expect(
        agg.cumulativeSpending(from: '2026-12-01', to: '2026-12-31')
            .total['CAD']!
            .value,
        d('2'),
      );
      expect(
        agg.cumulativeSpending(to: '2026-11-30').total['CAD']!.value,
        d('1'),
      );
      expect(agg.undatedSpending().total['CAD']!.value, d('4'));
      expect(agg.cumulativeSpending().total['CAD']!.value, d('7'));
    });

    test('achat sans ligne attribuée : non affecté', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', total: 2500)],
        lines: [line('a', null, amount: 2500)],
      );
      expect(agg.unassignedSpending().total['CAD']!.value, d('25'));
      expect(agg.activeSpending().total.isEmpty, isTrue);
    });
  });

  group('appartenance et projection', () {
    test('bien avec achat ou preuve d’achat ; ancêtres sans coût propre', () {
      final agg = aggregate(
        acquisitions: [acquisition('a', total: 100)],
        lines: [line('a', 'lampe', amount: 100)],
        documents: const [
          DocumentRecord(
            id: 'doc',
            relPath: 'documents/f.pdf',
            qualification: DocumentQualification.purchaseProof,
            contentSha256: null,
          ),
          DocumentRecord(
            id: 'other',
            relPath: 'documents/o.pdf',
            qualification: DocumentQualification.other,
            contentSha256: null,
          ),
        ],
        links: const [
          DocumentLinkRecord(id: 'k1', documentId: 'doc', nodeId: 'frigo', acquisitionId: null),
          DocumentLinkRecord(id: 'k2', documentId: 'other', nodeId: 'four', acquisitionId: null),
        ],
      );
      final projection = agg.projection;
      expect(projection.admissibleGoodIds, {'lampe', 'frigo'});
      expect(projection.ancestorIds, {'meuble', 'maison', 'cuisine'});
      expect(projection.isVisible('garage'), isFalse);
      expect(projection.isVisible('four'), isFalse);
      expect(projection.projectedParentOf('maison'), analysisRoot);
      expect(projection.projectedParentOf('lampe'), 'meuble');
      expect(agg.ownCost('meuble').isEmpty, isTrue);
      expect(agg.branchCost('maison')['CAD']!.value, d('1'));
    });

    test('élément rattaché : sous son bien ; hôte sans achat = ancêtre', () {
      final nodes = [
        ...baseNodes(),
        node('garantie', space: AnalysisNodeSpace.analysis, parent: analysisRoot, host: 'four'),
        node('services', space: AnalysisNodeSpace.analysis, location: true, parent: analysisRoot),
        node('assurance', space: AnalysisNodeSpace.analysis, parent: 'services'),
      ];
      final agg = aggregate(
        nodes: nodes,
        acquisitions: [acquisition('g', total: 3000), acquisition('s', total: 1000)],
        lines: [line('g', 'garantie', amount: 3000), line('s', 'assurance', amount: 1000)],
      );
      final projection = agg.projection;
      expect(projection.isMember('four'), isFalse);
      expect(projection.hostGoodIds, {'four'});
      expect(projection.projectedParentOf('garantie'), 'four');
      expect(projection.projectedParentOf('four'), 'cuisine');
      expect(agg.branchCost('cuisine')['CAD']!.value, d('30'));
      expect(agg.branchCost('services')['CAD']!.value, d('10'));
      expect(agg.activeSpending().total['CAD']!.value, d('40'));
    });

    test('changement qui fait sortir un bien : calculé avant la décision', () {
      AnalysisProjection projectionWith(DocumentQualification q) =>
          aggregate(
            acquisitions: const [],
            lines: const [],
            documents: [
              DocumentRecord(id: 'doc', relPath: 'x', qualification: q, contentSha256: null),
            ],
            links: const [
              DocumentLinkRecord(id: 'k', documentId: 'doc', nodeId: 'frigo', acquisitionId: null),
            ],
          ).projection;
      expect(
        AnalysisProjection.goodsLeaving(
          projectionWith(DocumentQualification.purchaseProof),
          projectionWith(DocumentQualification.other),
        ),
        {'frigo'},
      );
    });
  });

  group('planification de la reprise', () {
    RepriseEventSource event(
      String id, {
      String type = 'acquire',
      String? space = 'goods',
      String? good,
      int quantity = 1,
      int? paid,
      String at = '2026-03-10T15:00:00.000Z',
    }) => RepriseEventSource(
      id: id,
      eventType: type,
      quantity: quantity,
      paidPriceCents: paid,
      destinationSpace: space,
      destinationNodeId: good,
      createdAt: at,
    );

    RepriseLegacySource legacy(
      String good, {
      String? date,
      int? price,
      String? place,
      int quantity = 1,
    }) => RepriseLegacySource(
      nodeId: good,
      purchaseDate: date,
      purchasePriceCents: price,
      purchasePlace: place,
      quantity: quantity,
    );

    test('événements : biens actifs et retirés repris ; Stock, abandon et '
        'bien disparu comptés sans achat', () {
      final plan = planAcquisitionReprise(
        events: [
          event('e1', good: 'frigo', paid: 89999),
          event('e2', good: 'velo'),
          event('e3', space: 'stock', good: 'riz'),
          event('e4', type: 'abandon', space: null),
          event('e5', good: 'disparu'),
        ],
        legacy: const [],
        processedKeys: const {},
        existingKeys: const {},
        goodIds: const {'frigo', 'velo'},
      );
      expect(plan.acquisitions.map((p) => p.sourceRef), ['e1', 'e2']);
      final first = plan.acquisitions.first;
      expect(first.lineAmount, 89999);
      expect(first.quantityValue, 1);
      expect(first.uncertainStates, isEmpty);
      expect(plan.report.stockEvents, 1);
      expect(plan.report.eventsWithoutGood, 1);
    });

    test('prix payé pour une quantité > 1 : valeur conservée, portée '
        'incertaine', () {
      final plan = planAcquisitionReprise(
        events: [event('e1', good: 'frigo', quantity: 3, paid: 1200)],
        legacy: [legacy('four', price: 500, quantity: 2)],
        processedKeys: const {},
        existingKeys: const {},
        goodIds: const {'frigo', 'four'},
      );
      for (final p in plan.acquisitions) {
        expect(p.uncertainStates.single.field, AcquisitionField.lineAmount);
        expect(p.uncertainStates.single.detail['reason'], repriseReasonPriceScope);
      }
      expect(plan.acquisitions.first.lineAmount, 1200);
      expect(plan.acquisitions.last.quantityValue, isNull);
    });

    test('paire indistincte : achat ancien à vérifier désignant l’événement', () {
      final plan = planAcquisitionReprise(
        events: [event('e1', good: 'frigo', paid: 5000)],
        legacy: [legacy('frigo', price: 5000, date: '2026-03-10', place: 'Costco')],
        processedKeys: const {},
        existingKeys: const {},
        goodIds: const {'frigo'},
      );
      final old = plan.acquisitions.last;
      expect(old.origin, AcquisitionOrigin.legacyFields);
      expect(old.reviewState, ReviewState.toReview);
      expect(old.duplicateOfToBuySourceRef, 'e1');
      expect(old.supplier, 'Costco');
      expect(plan.report.pairsFlagged, 1);
    });

    test('montants ou dates différents : deux achats distincts, aucune fusion', () {
      for (final source in [
        legacy('frigo', price: 4999),
        legacy('frigo', date: '2025-01-01'),
      ]) {
        final plan = planAcquisitionReprise(
          events: [event('e1', good: 'frigo', paid: 5000)],
          legacy: [source],
          processedKeys: const {},
          existingKeys: const {},
          goodIds: const {'frigo'},
        );
        expect(plan.acquisitions, hasLength(2));
        expect(plan.acquisitions.last.reviewState, ReviewState.confirmed);
        expect(plan.acquisitions.last.duplicateOfToBuySourceRef, isNull);
      }
    });

    test('paire détectée contre un achat déjà repris dont l’événement a '
        'disparu', () {
      final plan = planAcquisitionReprise(
        events: const [],
        legacy: [legacy('frigo', price: 5000)],
        processedKeys: const {'to_buy:e1'},
        existingKeys: const {'to_buy:e1'},
        goodIds: const {'frigo'},
        existingToBuy: const [
          ExistingToBuyAcquisition(
            sourceRef: 'e1',
            goodId: 'frigo',
            acquiredOn: '2026-03-10',
            amountCents: 5000,
          ),
        ],
      );
      expect(plan.acquisitions.single.duplicateOfToBuySourceRef, 'e1');
    });

    test('date invalide : non reconstruite, valeur d’origine gardée', () {
      final plan = planAcquisitionReprise(
        events: const [],
        legacy: [legacy('frigo', date: '2026-02-30', place: '  ')],
        processedKeys: const {},
        existingKeys: const {},
        goodIds: const {'frigo'},
      );
      final p = plan.acquisitions.single;
      expect(p.acquiredOn, isNull);
      expect(p.supplier, isNull);
      expect(p.lineAmount, isNull);
      expect(p.uncertainStates.single.detail['original'], '2026-02-30');
    });

    test('sources déjà traitées ou présentes : rien à refaire', () {
      final plan = planAcquisitionReprise(
        events: [event('e1', good: 'frigo')],
        legacy: [legacy('frigo', price: 1), legacy('four')],
        processedKeys: const {'to_buy:e1'},
        existingKeys: const {'legacy_fields:frigo'},
        goodIds: const {'frigo', 'four'},
      );
      expect(plan.acquisitions, isEmpty);
      expect(plan.report.alreadyProcessed, 2);
    });
  });

  group('intégrité', () {
    test('rattachement vers un bien inactif et parent traversant détectés', () {
      final snapshot = AnalysisSnapshot(
        nodes: [
          ...baseNodes(),
          node('g', space: AnalysisNodeSpace.analysis, parent: analysisRoot, host: 'velo'),
          node('x', space: AnalysisNodeSpace.analysis, parent: 'maison'),
        ],
        acquisitions: [acquisition('a', duplicateOf: 'a')],
        lines: [line('a', 'cuisine')],
        fieldStates: const [],
        documents: const [],
        links: const [],
      );
      final kinds = checkAnalysisIntegrity(snapshot).map((v) => v.kind).toSet();
      expect(kinds, {
        AnalysisViolationKind.hostNotActiveGood,
        AnalysisViolationKind.crossSpaceParent,
        AnalysisViolationKind.invalidLineSubject,
        AnalysisViolationKind.selfDuplicate,
      });
      expect(
        checkAnalysisIntegrity(
          AnalysisSnapshot(
            nodes: baseNodes(),
            acquisitions: const [],
            lines: const [],
            fieldStates: const [],
            documents: const [],
            links: const [],
          ),
        ),
        isEmpty,
      );
    });
  });
}
