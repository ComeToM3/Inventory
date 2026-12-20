import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/analysis/analysis_records.dart';
import 'package:inventory/core/domain/analysis/decimal_amount.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/purchase_models.dart';

/// V5-DEV-04 — acquisition path and documentary heritage in the engine:
/// conservation of originals (S-10), purchases from À acheter (S-48, S-13),
/// single source of truth (S-49), qualification and membership, the
/// acquisition sheet transaction, deletion consequences (S-50).
void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  late String home;
  var seq = 0;

  setUp(() async {
    db = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(db, clock: () => DateTime.utc(2026, 12, 20, 15));
    final root = await engine.ensurePermanentRoot(space: InventorySpace.goods);
    home = (await engine.createNode(
      name: 'Maison',
      type: NodeType.location,
      parentId: root.id,
    )).id;
  });

  tearDown(() => db.close());

  Future<String> good(String name) async => (await engine.createNode(
    name: name,
    type: NodeType.item,
    parentId: home,
  )).id;

  NodeDocumentWrite doc(String name, [DocumentQualification? q]) =>
      NodeDocumentWrite(
        displayName: name,
        relPath: 'documents/${seq++}-$name',
        mimeType: 'application/pdf',
        byteSize: 10,
        qualification: q,
      );

  NodeDocumentWrite keep(NodeDocument d, [DocumentQualification? q]) =>
      NodeDocumentWrite(
        existingId: d.id,
        displayName: d.displayName,
        relPath: d.relPath,
        mimeType: d.mimeType,
        byteSize: d.byteSize,
        qualification: q,
      );

  Future<List<DocumentRow>> documents() => db.select(db.documents).get();
  Future<List<AcquisitionRow>> acquisitions() =>
      db.select(db.acquisitions).get();

  Future<Set<String>> pendingIds() async => {
    for (final d in (await engine.loadAnalysisView()).pendingDocuments) d.id,
  };

  Future<bool> member(String id) async =>
      (await engine.loadAnalysisProjection()).isMember(id);

  group('conservation des originaux (S-10, I7)', () {
    test(
      'dissociation par la fiche : l’original reste, « À traiter »',
      () async {
        final lamp = await good('Lampe');
        await engine.syncNodeDocuments(lamp, documents: [doc('facture.pdf')]);
        final kept = (await engine.listNodeDocuments(lamp)).single;
        await engine.syncNodeDocuments(lamp, documents: const []);

        expect(await engine.listNodeDocuments(lamp), isEmpty);
        expect((await documents()).single.id, kept.id);
        expect(await pendingIds(), {kept.id});
      },
    );

    test(
      'lien multiple : dissocier d’un bien garde l’autre association',
      () async {
        final lamp = await good('Lampe');
        final desk = await good('Bureau');
        await engine.syncNodeDocuments(lamp, documents: [doc('facture.pdf')]);
        final shared = (await engine.listNodeDocuments(lamp)).single;
        await engine.linkDocument(shared.id, nodeId: desk);
        await engine.syncNodeDocuments(lamp, documents: const []);

        expect((await engine.listNodeDocuments(desk)).single.id, shared.id);
        expect(await pendingIds(), isEmpty);
      },
    );

    test('suppression d’erreur d’un bien et suppression d’une acquisition : '
        'aucun original supprimé', () async {
      final lamp = await good('Lampe');
      await engine.syncNodeDocuments(lamp, documents: [doc('notice.pdf')]);
      final acquisition = await engine.saveAcquisition(
        draft: AcquisitionDraft(
          lines: [AcquisitionLineDraft(subjectNodeId: lamp)],
        ),
        documents: [doc('recu.pdf', DocumentQualification.purchaseProof)],
      );
      final chair = await good('Chaise');
      final other = await engine.saveAcquisition(
        draft: AcquisitionDraft(
          lines: [AcquisitionLineDraft(subjectNodeId: chair)],
        ),
        documents: [doc('ticket.pdf')],
      );
      expect(acquisition, isNot(other));

      await engine.deleteNodePermanently(lamp);
      expect(await documents(), hasLength(3));
      expect((await acquisitions()).map((a) => a.id), [other]);

      await engine.deleteAcquisition(other);
      expect(await documents(), hasLength(3));
      expect(await pendingIds(), hasLength(3));
    });

    test(
      'suppression explicite : seule voie de suppression définitive',
      () async {
        final lamp = await good('Lampe');
        await engine.syncNodeDocuments(lamp, documents: [doc('facture.pdf')]);
        final d = (await engine.listNodeDocuments(lamp)).single;
        final relPath = await engine.deleteDocument(d.id);

        expect(relPath, d.relPath);
        expect(await documents(), isEmpty);
        expect(await db.select(db.documentLinks).get(), isEmpty);
      },
    );
  });

  group('achat depuis À acheter (S-48, S-13)', () {
    Future<String> need(String name, int desired) async {
      final root = await engine.ensurePermanentRoot(
        space: InventorySpace.toBuy,
      );
      return (await engine.createNode(
        name: name,
        type: NodeType.item,
        space: InventorySpace.toBuy,
        parentId: root.id,
        quantity: desired,
      )).id;
    }

    Future<AcquisitionLineRow> lineOf(AcquisitionRow a) => (db.select(
      db.acquisitionLines,
    )..where((l) => l.acquisitionId.equals(a.id))).getSingle();

    test('prix unitaire et prix total explicites, jamais déduits', () async {
      final chairs = await need('Chaises', 3);
      await engine.acquireNeed(
        chairs,
        quantity: 3,
        destinationSpace: InventorySpace.goods,
        destinationParentId: home,
        paidPriceCents: 4500,
        paidPriceScope: PaidPriceScope.unit,
      );
      final bought =
          (await db.select(db.purchaseEvents).getSingle()).destinationNodeId!;
      final unit = (await acquisitions()).single;
      expect(unit.origin, 'to_buy');
      expect(unit.acquiredOn, '2026-12-20');
      final unitLine = await lineOf(unit);
      expect(unitLine.subjectNodeId, bought);
      expect(
        [unitLine.quantityValue, unitLine.unitAmount, unitLine.lineAmount],
        [3, 4500, null],
      );
      expect(await member(bought), isTrue);

      final mugs = await need('Tasses', 4);
      await engine.acquireNeed(
        mugs,
        quantity: 4,
        destinationSpace: InventorySpace.goods,
        destinationParentId: home,
        paidPriceCents: 2000,
        paidPriceScope: PaidPriceScope.total,
      );
      final total = (await acquisitions()).singleWhere((a) => a.id != unit.id);
      final totalLine = await lineOf(total);
      expect([totalLine.unitAmount, totalLine.lineAmount], [null, 2000]);
    });

    test('quantité 1 : le prix payé est le montant de la ligne', () async {
      final lamp = await need('Lampe', 1);
      await engine.acquireNeed(
        lamp,
        quantity: 1,
        destinationSpace: InventorySpace.goods,
        destinationParentId: home,
        paidPriceCents: 3999,
      );
      final line = await lineOf((await acquisitions()).single);
      expect([line.unitAmount, line.lineAmount], [null, 3999]);
    });

    test('portée manquante : refus, rien n’est écrit', () async {
      final chairs = await need('Chaises', 3);
      await expectLater(
        engine.acquireNeed(
          chairs,
          quantity: 2,
          destinationSpace: InventorySpace.goods,
          destinationParentId: home,
          paidPriceCents: 4500,
        ),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.paidPriceScopeRequired,
          ),
        ),
      );
      expect(await acquisitions(), isEmpty);
      expect(await db.select(db.purchaseEvents).get(), isEmpty);
      expect((await engine.getNode(chairs)).quantity, 3);
    });

    test(
      'achat partiel vers Biens : une acquisition ; reste vers Stock : '
      'aucune (Stock hors Analyse) ; achat complet : une acquisition',
      () async {
        final chairs = await need('Chaises', 3);
        await engine.acquireNeed(
          chairs,
          quantity: 1,
          destinationSpace: InventorySpace.goods,
          destinationParentId: home,
          paidPriceCents: 4500,
        );
        expect(await acquisitions(), hasLength(1));

        final stockRoot = await engine.ensurePermanentRoot(
          space: InventorySpace.stock,
        );
        final shelf = await engine.createNode(
          name: 'Réserve',
          type: NodeType.location,
          space: InventorySpace.stock,
          parentId: stockRoot.id,
        );
        final rest = await engine.acquireNeed(
          chairs,
          quantity: 2,
          destinationSpace: InventorySpace.stock,
          destinationParentId: shelf.id,
          paidPriceCents: 800,
        );
        expect(rest.status, NodeStatus.acquired);
        expect(await acquisitions(), hasLength(1));

        final lamp = await need('Lampe', 2);
        await engine.acquireNeed(
          lamp,
          quantity: 2,
          destinationSpace: InventorySpace.goods,
          destinationParentId: home,
        );
        expect(await acquisitions(), hasLength(2));
        expect((await engine.getNode(lamp)).status, NodeStatus.acquired);
      },
    );

    test('reprise ultérieure : aucun doublon ; supprimée, pas de '
        'résurrection ; traçabilité conservée', () async {
      final lamp = await need('Lampe', 1);
      await engine.acquireNeed(
        lamp,
        quantity: 1,
        destinationSpace: InventorySpace.goods,
        destinationParentId: home,
        paidPriceCents: 3999,
      );
      var view = await engine.loadAnalysisView();
      expect(
        view.repriseCompleted,
        isFalse,
        reason: 'le journal ne liste que la source traitée',
      );

      var report = await engine.runAcquisitionReprise();
      expect(report.toBuyCreated, 0);
      expect(await acquisitions(), hasLength(1));
      view = await engine.loadAnalysisView();
      expect(view.repriseCompleted, isTrue);

      final acquisition = (await acquisitions()).single;
      await engine.deleteAcquisition(acquisition.id);
      report = await engine.runAcquisitionReprise();
      expect(report.toBuyCreated, 0);
      expect(await acquisitions(), isEmpty);
      expect(
        await db.select(db.purchaseEvents).get(),
        hasLength(1),
        reason: 'l’événement V4 reste la trace de l’achat',
      );
    });
  });

  test(
    'S-49 : les anciens champs d’achat ne sont plus écrits par la fiche',
    () async {
      final lamp = (await engine.createNode(
        name: 'Lampe',
        type: NodeType.item,
        parentId: home,
        purchaseDate: '2024-05-01',
        purchasePriceCents: 2500,
        purchasePlace: 'IKEA',
      )).id;
      await engine.runAcquisitionReprise();
      final before = await acquisitions();
      await engine.updateAndOptionallyMove(
        lamp,
        name: 'Lampe de bureau',
        quantity: 1,
        isItem: true,
        move: false,
      );
      final row = await (db.select(
        db.nodes,
      )..where((n) => n.id.equals(lamp))).getSingle();
      expect(
        [row.purchaseDate, row.purchasePriceCents, row.purchasePlace],
        ['2024-05-01', 2500, 'IKEA'],
        reason: 'sources de reprise figées',
      );
      expect(await acquisitions(), before);
    },
  );

  group('qualification et appartenance (R1)', () {
    test('preuve d’achat ajoutée par la fiche : appartenance immédiate ; '
        'requalifiée, le bien sort', () async {
      final lamp = await good('Lampe');
      expect(await member(lamp), isFalse);
      await engine.syncNodeDocuments(
        lamp,
        documents: [doc('recu.pdf', DocumentQualification.purchaseProof)],
      );
      expect(await member(lamp), isTrue);

      final d = (await engine.listNodeDocuments(lamp)).single;
      expect(d.qualification, DocumentQualification.purchaseProof);
      await engine.syncNodeDocuments(
        lamp,
        documents: [keep(d, DocumentQualification.other)],
      );
      expect(await member(lamp), isFalse);
      expect(
        (await engine.listNodeDocuments(lamp)).single.qualification,
        DocumentQualification.other,
      );
    });

    test('document sans choix : non qualifié, aucune inférence', () async {
      final lamp = await good('Lampe');
      await engine.syncNodeDocuments(lamp, documents: [doc('facture.pdf')]);
      final d = (await engine.listNodeDocuments(lamp)).single;
      expect(d.qualification, DocumentQualification.unqualified);
      expect(await member(lamp), isFalse);
      await engine.syncNodeDocuments(lamp, documents: [keep(d)]);
      expect(
        (await engine.listNodeDocuments(lamp)).single.qualification,
        DocumentQualification.unqualified,
      );
    });

    test('sortie d’Analyse calculée avant validation', () async {
      final lamp = await good('Lampe');
      await engine.syncNodeDocuments(
        lamp,
        documents: [doc('recu.pdf', DocumentQualification.purchaseProof)],
      );
      final d = (await engine.listNodeDocuments(lamp)).single;
      final projection = await engine.loadAnalysisProjection();
      final link = projection.snapshot.links.single;
      expect(projection.goodsLeavingWith(removedLinkIds: {link.id}), {lamp});
      expect(
        projection.goodsLeavingWith(
          requalified: {d.id: DocumentQualification.other},
        ),
        {lamp},
      );
      expect(projection.goodsLeavingWith(removedDocumentIds: {d.id}), {lamp});
      expect(
        projection.goodsLeavingWith(
          removedLinkIds: {link.id},
          newProofGoodIds: {lamp},
        ),
        isEmpty,
      );

      await engine.saveAcquisition(
        draft: AcquisitionDraft(
          lines: [AcquisitionLineDraft(subjectNodeId: lamp)],
        ),
      );
      final withAcquisition = await engine.loadAnalysisProjection();
      expect(
        withAcquisition.goodsLeavingWith(
          removedLinkIds: {withAcquisition.snapshot.links.single.id},
        ),
        isEmpty,
        reason: 'l’acquisition maintient l’appartenance',
      );
    });
  });

  group('fiche d’acquisition : une transaction', () {
    test(
      'création, documents nouveaux et « À traiter », puis modification',
      () async {
        final lamp = await good('Lampe');
        final desk = await good('Bureau');
        await engine.syncNodeDocuments(lamp, documents: [doc('vieux.pdf')]);
        final old = (await engine.listNodeDocuments(lamp)).single;
        await engine.syncNodeDocuments(lamp, documents: const []);
        expect(await pendingIds(), {old.id});

        final id = await engine.saveAcquisition(
          draft: AcquisitionDraft(
            acquiredOn: '2026-12-01',
            supplier: 'Magasin',
            currency: 'EUR',
            total: DecimalAmount.parse('120.50'),
            lines: [
              AcquisitionLineDraft(
                subjectNodeId: lamp,
                lineAmount: DecimalAmount.parse('80'),
              ),
              AcquisitionLineDraft(
                subjectNodeId: desk,
                lineAmount: DecimalAmount.parse('40.5'),
              ),
            ],
          ),
          documents: [
            keep(old, DocumentQualification.purchaseProof),
            doc('facture.pdf', DocumentQualification.purchaseProof),
          ],
        );
        var view = await engine.loadAnalysisView();
        expect(view.documentsOfAcquisition(id), hasLength(2));
        expect(view.pendingDocuments, isEmpty);
        expect(view.acquisitionsOf(lamp).single.currency, 'EUR');
        expect(view.otherSubjectsOf(id, lamp), {desk});

        await engine.saveAcquisition(
          acquisitionId: id,
          draft: AcquisitionDraft(
            acquiredOn: '2026-12-01',
            supplier: 'Magasin',
            currency: 'EUR',
            lines: [
              AcquisitionLineDraft(
                subjectNodeId: lamp,
                lineAmount: DecimalAmount.parse('80'),
              ),
            ],
          ),
        );
        view = await engine.loadAnalysisView();
        expect(view.documentsOfAcquisition(id), isEmpty);
        expect(
          view.pendingDocuments,
          hasLength(2),
          reason: 'documents dissociés conservés',
        );
        expect(view.acquisitionsOf(desk), isEmpty);
      },
    );

    test('élément invalide : rien n’est écrit', () async {
      final lamp = await good('Lampe');
      await expectLater(
        engine.saveAcquisition(
          draft: AcquisitionDraft(
            lines: [
              AcquisitionLineDraft(subjectNodeId: lamp),
              AcquisitionLineDraft(subjectNodeId: home),
            ],
          ),
          documents: [doc('facture.pdf')],
        ),
        throwsA(isA<InventoryException>()),
      );
      expect(await acquisitions(), isEmpty);
      expect(await documents(), isEmpty);
    });

    test(
      'correction d’une acquisition reprise : valeur d’origine conservée',
      () async {
        final lamp = (await engine.createNode(
          name: 'Lampe',
          type: NodeType.item,
          parentId: home,
          purchaseDate: '2024-05-01',
          purchasePriceCents: 2500,
          purchasePlace: 'IKEA',
        )).id;
        await engine.runAcquisitionReprise();
        final view = await engine.loadAnalysisView();
        final acquisition = view.acquisitionsOf(lamp).single;
        final line = view.snapshot.linesByAcquisition[acquisition.id]!.single;
        await engine.saveAcquisition(
          acquisitionId: acquisition.id,
          draft: AcquisitionDraft(
            acquiredOn: acquisition.acquiredOn,
            supplier: 'IKEA Montréal',
            lines: [
              AcquisitionLineDraft(
                existingLineId: line.id,
                subjectNodeId: lamp,
                quantity: line.quantity,
                unitAmount: acquisition.amount(line.unitAmount),
                lineAmount: acquisition.amount(line.lineAmount),
              ),
            ],
          ),
        );
        final after = await engine.loadAnalysisView();
        final state = after.snapshot.stateOf(
          acquisition.id,
          null,
          AcquisitionField.supplier,
        );
        expect(state?.state, FieldStateKind.userCorrected);
        expect(state?.provenance, AcquisitionOrigin.legacyFields);
        expect(state?.detail?['original'], 'IKEA');
      },
    );
  });

  test('conséquences d’une suppression d’erreur lues avant confirmation '
      '(S-50)', () async {
    final lamp = await good('Lampe');
    final desk = await good('Bureau');
    await engine.saveAcquisition(
      draft: AcquisitionDraft(
        lines: [AcquisitionLineDraft(subjectNodeId: lamp)],
      ),
      documents: [doc('recu.pdf')],
    );
    await engine.saveAcquisition(
      draft: AcquisitionDraft(
        lines: [
          AcquisitionLineDraft(subjectNodeId: lamp),
          AcquisitionLineDraft(subjectNodeId: desk),
        ],
      ),
    );
    await engine.syncNodeDocuments(lamp, documents: [doc('notice.pdf')]);
    final notice = (await engine.listNodeDocuments(lamp)).single;
    await engine.linkDocument(notice.id, nodeId: desk);
    await engine.createAnalysisItem('Garantie', hostNodeId: lamp);
    final before = await db.select(db.acquisitions).get();

    final impact = await engine.readDeletionImpact(lamp);
    expect(impact.removedAcquisitions, 1);
    expect(impact.sharedAcquisitions, 1);
    expect(impact.keptDocuments, 2);
    expect(impact.documentsToPending, 1);
    expect(impact.rehostedElements, 1);
    expect(
      await db.select(db.acquisitions).get(),
      before,
      reason: 'lecture sans écriture',
    );

    await engine.deleteNodePermanently(lamp);
    expect(await acquisitions(), hasLength(1));
    expect(await documents(), hasLength(2));
    expect(await pendingIds(), hasLength(1));
  });

  test('isolement des profils : deux bases indépendantes', () async {
    final other = InventoryDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final otherEngine = InventoryEngine(other);
    final lamp = await good('Lampe');
    await engine.saveAcquisition(
      draft: AcquisitionDraft(
        lines: [AcquisitionLineDraft(subjectNodeId: lamp)],
      ),
      documents: [doc('recu.pdf')],
    );
    final view = await otherEngine.loadAnalysisView();
    expect(view.snapshot.acquisitions, isEmpty);
    expect(view.snapshot.documents, isEmpty);
  });
}
