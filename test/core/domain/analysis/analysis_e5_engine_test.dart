import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/analysis/analysis_records.dart';
import 'package:inventory/core/domain/analysis/decimal_amount.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

/// V5-DEV-05 — organisation of Analyse: initial destinations, Services on
/// first need, hosting, moves from Analyse, termination, deletion keeping
/// documents, the acquisition indicator, a read that writes nothing.
void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  late String home;

  setUp(() async {
    db = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(db, clock: () => DateTime.utc(2026, 12, 20, 16));
    final root = await engine.ensurePermanentRoot(space: InventorySpace.goods);
    home = (await engine.createNode(
      name: 'Maison',
      type: NodeType.location,
      parentId: root.id,
    )).id;
  });

  tearDown(() => db.close());

  Future<String> good(String name, {String? parent}) async =>
      (await engine.createNode(
        name: name,
        type: NodeType.item,
        parentId: parent ?? home,
      )).id;

  Future<int> nodeCount() async => (await db.select(db.nodes).get()).length;

  test('une lecture d’Analyse n’écrit pas la racine (S-57)', () async {
    final before = await nodeCount();
    final view = await engine.loadAnalysisView();
    expect(view.nodes[PermanentRoots.analysisId], isNull);
    expect(await nodeCount(), before);
    await engine.ensurePermanentRoot(space: InventorySpace.analysis);
    expect(await nodeCount(), before + 1);
    await engine.loadAnalysisView();
    expect(await nodeCount(), before + 1);
  });

  test('élément sans position : Services créé au premier besoin, pas avant',
      () async {
    await engine.ensurePermanentRoot(space: InventorySpace.analysis);
    expect(
      await (db.select(db.nodes)
            ..where((n) => n.id.equals(InventoryAnalysisOperations.servicesGroupId)))
          .getSingleOrNull(),
      isNull,
    );
    final hosting = await engine.createAnalysisItem('Suite', parentId: PermanentRoots.analysisId);
    expect(
      (await engine.getNode(hosting)).parentId,
      PermanentRoots.analysisId,
    );
    final service = await engine.createAnalysisItem('Hébergement web');
    final services = await engine.getNode(
      InventoryAnalysisOperations.servicesGroupId,
    );
    expect(services.name, 'Services');
    expect((await engine.getNode(service)).parentId, services.id);
    final again = await engine.createAnalysisItem('Abonnement');
    expect((await engine.getNode(again)).parentId, services.id);
    expect(
      (await db.select(db.nodes).get())
          .where((n) => n.id == InventoryAnalysisOperations.servicesGroupId),
      hasLength(1),
    );
  });

  test('rattachement, changement d’hôte, détachement ; l’hôte déplacé emporte l’élément',
      () async {
    final computer = await good('Ordinateur');
    final phone = await good('Téléphone');
    final office = (await engine.createNode(
      name: 'Bureau',
      type: NodeType.location,
      parentId: home,
    )).id;
    final suite = await engine.createAnalysisItem('Suite', hostNodeId: computer);
    expect((await (db.select(db.nodes)..where((n) => n.id.equals(suite))).getSingle()).hostNodeId, computer);
    await engine.hostAnalysisItem(suite, phone);
    expect((await (db.select(db.nodes)..where((n) => n.id.equals(suite))).getSingle()).hostNodeId, phone);
    await engine.moveAnalysisNode(suite, null);
    expect((await (db.select(db.nodes)..where((n) => n.id.equals(suite))).getSingle()).hostNodeId, isNull);
    await engine.hostAnalysisItem(suite, computer);
    await engine.moveNode(computer, office);
    final view = await engine.loadAnalysisView();
    expect(view.projection.projectedParentOf(suite), computer);
    expect(view.projection.projectedParentOf(computer), office);
    expect(await engine.nodeHasAcquisitionInfo(computer), isFalse);
  });

  test('déplacement depuis Analyse : bien selon Biens, refus sans écriture',
      () async {
    final lamp = await good('Lampe');
    await engine.createAcquisition(
      AcquisitionDraft(
        total: DecimalAmount.parse('40'),
        lines: [
          AcquisitionLineDraft(
            subjectNodeId: lamp,
            lineAmount: DecimalAmount.parse('40'),
          ),
        ],
      ),
    );
    final office = (await engine.createNode(
      name: 'Bureau',
      type: NodeType.location,
      parentId: home,
    )).id;
    await engine.ensurePermanentRoot(space: InventorySpace.analysis);
    final group = await engine.createAnalysisGroup('Logiciels');
    await engine.moveFromAnalysis(lamp, office);
    expect((await engine.getNode(lamp)).parentId, office);
    await engine.renameNode(lamp, 'Lampe de bureau');
    expect((await engine.getNode(lamp)).name, 'Lampe de bureau');

    final before = await nodeCount();
    await expectLater(
      engine.moveFromAnalysis(lamp, group),
      throwsA(isA<InventoryException>()),
    );
    expect((await engine.getNode(lamp)).parentId, office);
    expect(await nodeCount(), before);

    final service = await engine.createAnalysisItem('Antivirus', parentId: group);
    await engine.moveFromAnalysis(service, lamp);
    expect((await (db.select(db.nodes)..where((n) => n.id.equals(service))).getSingle()).hostNodeId, lamp);
    await engine.moveFromAnalysis(service, group);
    expect((await (db.select(db.nodes)..where((n) => n.id.equals(service))).getSingle()).hostNodeId, isNull);
    expect((await engine.getNode(service)).parentId, group);
  });

  test('indicateur : acquisition propre, pas un hôte ni un ancêtre', () async {
    final computer = await good('Ordinateur');
    await engine.createAnalysisItem('Suite', hostNodeId: computer);
    expect(await engine.nodeHasAcquisitionInfo(computer), isFalse);
    expect(await engine.nodeHasAcquisitionInfo(home), isFalse);
    await engine.createAcquisition(
      AcquisitionDraft(
        lines: [AcquisitionLineDraft(subjectNodeId: computer)],
      ),
    );
    expect(await engine.nodeHasAcquisitionInfo(computer), isTrue);
  });

  test('terminaison : historique, acquisitions conservées ; suppression garde les documents',
      () async {
    final item = await engine.createAnalysisItem('Abonnement');
    final acquisition = await engine.createAcquisition(
      AcquisitionDraft(
        total: DecimalAmount.parse('12'),
        lines: [
          AcquisitionLineDraft(
            subjectNodeId: item,
            lineAmount: DecimalAmount.parse('12'),
          ),
        ],
      ),
    );
    await engine.addDocument(
      const NodeDocumentWrite(
        displayName: 'facture.pdf',
        relPath: 'documents/facture.pdf',
        mimeType: 'application/pdf',
        byteSize: 4,
        qualification: DocumentQualification.other,
      ),
      nodeId: item,
    );
    await engine.endAnalysisItem(item);
    final ended = await (db.select(db.nodes)..where((n) => n.id.equals(item)))
        .getSingle();
    expect(ended.withdrawalReason, 'ended');
    expect(await db.select(db.acquisitions).get(), hasLength(1));
    expect(await db.select(db.documents).get(), hasLength(1));

    final other = await engine.createAnalysisItem('Licence');
    await engine.createAcquisition(
      AcquisitionDraft(
        lines: [AcquisitionLineDraft(subjectNodeId: other)],
      ),
    );
    await engine.addDocument(
      const NodeDocumentWrite(
        displayName: 'licence.pdf',
        relPath: 'documents/licence.pdf',
        mimeType: 'application/pdf',
        byteSize: 4,
      ),
      nodeId: other,
    );
    final impact = await engine.readDeletionImpact(other);
    expect(impact.removedAcquisitions, 1);
    expect(impact.keptDocuments, 1);
    await engine.deleteNodePermanently(other);
    expect(
      await (db.select(db.nodes)..where((n) => n.id.equals(other)))
          .getSingleOrNull(),
      isNull,
    );
    final kept = await db.select(db.documents).get();
    expect(kept.map((d) => d.displayName), contains('licence.pdf'));
    expect(
      (await db.select(db.documentLinks).get())
          .where((l) => l.nodeId == other),
      isEmpty,
    );
    expect(acquisition, isNotEmpty);

    final hosted = await engine.createAnalysisItem('Hébergement');
    await engine.createAcquisition(
      AcquisitionDraft(
        total: DecimalAmount.parse('8'),
        lines: [
          AcquisitionLineDraft(
            subjectNodeId: hosted,
            lineAmount: DecimalAmount.parse('8'),
          ),
        ],
      ),
    );
    await engine.createAcquisition(
      AcquisitionDraft(
        total: DecimalAmount.parse('9'),
        lines: [
          AcquisitionLineDraft(
            subjectNodeId: hosted,
            lineAmount: DecimalAmount.parse('9'),
          ),
        ],
      ),
    );
    final view = await engine.loadAnalysisView();
    expect(view.acquisitionsOf(hosted), hasLength(2));
    final sole = await engine.createAnalysisItem('Licence seule');
    await engine.addDocument(
      const NodeDocumentWrite(
        displayName: 'seule.pdf',
        relPath: 'documents/seule.pdf',
        mimeType: 'application/pdf',
        byteSize: 4,
      ),
      nodeId: sole,
    );
    await engine.deleteNodePermanently(sole);
    final pending = await engine.loadAnalysisView();
    expect(
      pending.pendingDocuments.map((d) => d.displayName),
      contains('seule.pdf'),
    );
  });

  test('regroupement vide supprimable ; regroupement non vide refusé sans écriture',
      () async {
    await engine.ensurePermanentRoot(space: InventorySpace.analysis);
    final empty = await engine.createAnalysisGroup('Archives');
    await engine.deleteNodePermanently(empty);
    expect(
      await (db.select(db.nodes)..where((n) => n.id.equals(empty)))
          .getSingleOrNull(),
      isNull,
    );

    final group = await engine.createAnalysisGroup('Logiciels');
    final item = await engine.createAnalysisItem('Suite', parentId: group);
    await expectLater(
      engine.deleteNodePermanently(group),
      throwsA(isA<InventoryException>()),
    );
    expect((await engine.getNode(item)).parentId, group);
  });

  test('retrait d’un bien hôte replace l’élément dans Services, sans le supprimer',
      () async {
    final computer = await good('Ordinateur');
    final suite = await engine.createAnalysisItem('Suite', hostNodeId: computer);
    await engine.withdrawItem(computer, WithdrawalReason.sale);
    final placed = await (db.select(db.nodes)..where((n) => n.id.equals(suite))).getSingle();
    expect(placed.hostNodeId, isNull);
    expect(placed.parentId, InventoryAnalysisOperations.servicesGroupId);
    expect(placed.status, NodeStatus.active.storageValue);
  });

  test('profils : un élément d’un profil reste invisible dans l’autre', () async {
    final item = await engine.createAnalysisItem('Hébergement');
    final otherDb = InventoryDatabase(NativeDatabase.memory());
    addTearDown(otherDb.close);
    final other = InventoryEngine(otherDb);
    await other.ensurePermanentRoot(space: InventorySpace.goods);
    final view = await other.loadAnalysisView();
    expect(view.names[item], isNull);
  });
}
