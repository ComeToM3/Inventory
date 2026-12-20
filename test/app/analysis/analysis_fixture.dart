import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/analysis/decimal_amount.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';

import '../../helpers/engine_fixtures.dart';

/// Ids of the V5-DEV-03 reference heritage.
class AnalysisSeed {
  AnalysisSeed(this.ids);

  final Map<String, String> ids;

  String operator [](String name) => ids[name]!;
}

DecimalAmount amount(String text) => DecimalAmount.parse(text);

/// Reference heritage (V5-DEV-03 §3.3 to §3.8):
///
/// ```text
/// Inventaire
/// ├─ Maison
/// │  ├─ Salon
/// │  │  ├─ Lampe         A1 100,00 + part de A2 30,00 ; document
/// │  │  ├─ Chaise        sans acquisition : absente
/// │  │  ├─ Vase          part de A2 50,00 ; retiré (A2 mixte, total 90)
/// │  │  └─ Tapis         anciens champs, 30 $ × 2 : montant à vérifier
/// │  ├─ Bureau
/// │  │  └─ Ordinateur    A3 1 200,00 USD
/// │  │     └─ Antivirus  élément rattaché, A4 sans montant
/// │  ├─ Garage           seulement Pelle, sans acquisition : absent
/// │  └─ Cuisine
/// │     └─ Table         sans acquisition, porte Abonnement
/// │        └─ Abonnement A5 20,00
/// └─ Logiciels           regroupement d'Analyse
///    └─ Suite            A6 540,00
/// ```
/// Plus one document associated with nothing (« À traiter »).
Future<AnalysisSeed> seedAnalysisHeritage(
  InventoryEngine engine,
  InventoryDatabase db,
) async {
  final ids = <String, String>{};
  Future<String> node(
    String name,
    NodeType type,
    String? parent, {
    int? quantity,
    int? purchasePriceCents,
  }) async {
    final created = await engine.createUnderRoot(
      name: name,
      type: type,
      parentId: parent,
      quantity: quantity,
      purchasePriceCents: purchasePriceCents,
    );
    return ids[name] = created.id;
  }

  final maison = await node('Maison', NodeType.location, null);
  final salon = await node('Salon', NodeType.location, maison);
  await node('Lampe', NodeType.item, salon);
  await node('Chaise', NodeType.item, salon);
  await node('Vase', NodeType.item, salon);
  await node(
    'Tapis',
    NodeType.item,
    salon,
    quantity: 2,
    purchasePriceCents: 3000,
  );
  final bureau = await node('Bureau', NodeType.location, maison);
  await node('Ordinateur', NodeType.item, bureau);
  final garage = await node('Garage', NodeType.location, maison);
  await node('Pelle', NodeType.item, garage);
  final cuisine = await node('Cuisine', NodeType.location, maison);
  await node('Table', NodeType.item, cuisine);

  ids['Antivirus'] = await engine.createAnalysisItem(
    'Antivirus',
    hostNodeId: ids['Ordinateur'],
  );
  ids['Abonnement'] = await engine.createAnalysisItem(
    'Abonnement',
    hostNodeId: ids['Table'],
  );
  ids['Logiciels'] = await engine.createAnalysisGroup('Logiciels');
  ids['Suite'] = await engine.createAnalysisItem(
    'Suite',
    parentId: ids['Logiciels'],
  );

  ids['A1'] = await engine.createAcquisition(
    AcquisitionDraft(
      acquiredOn: '2024-05-01',
      supplier: 'IKEA',
      total: amount('100.00'),
      lines: [
        AcquisitionLineDraft(
          subjectNodeId: ids['Lampe'],
          lineAmount: amount('100.00'),
        ),
      ],
    ),
  );
  ids['A2'] = await engine.createAcquisition(
    AcquisitionDraft(
      acquiredOn: '2024-06-10',
      supplier: 'Marché',
      total: amount('90.00'),
      lines: [
        AcquisitionLineDraft(
          subjectNodeId: ids['Vase'],
          lineAmount: amount('50.00'),
        ),
        AcquisitionLineDraft(
          subjectNodeId: ids['Lampe'],
          lineAmount: amount('30.00'),
        ),
      ],
    ),
  );
  ids['A3'] = await engine.createAcquisition(
    AcquisitionDraft(
      acquiredOn: '2025-01-15',
      currency: 'USD',
      total: amount('1200.00'),
      lines: [
        AcquisitionLineDraft(
          subjectNodeId: ids['Ordinateur'],
          lineAmount: amount('1200.00'),
        ),
      ],
    ),
  );
  ids['A4'] = await engine.createAcquisition(
    AcquisitionDraft(
      lines: [
        AcquisitionLineDraft(
          subjectNodeId: ids['Antivirus'],
          description: 'Licence',
        ),
      ],
    ),
  );
  ids['A5'] = await engine.createAcquisition(
    AcquisitionDraft(
      acquiredOn: '2025-02-01',
      lines: [
        AcquisitionLineDraft(
          subjectNodeId: ids['Abonnement'],
          lineAmount: amount('20.00'),
        ),
      ],
    ),
  );
  ids['A6'] = await engine.createAcquisition(
    AcquisitionDraft(
      acquiredOn: '2025-03-01',
      lines: [
        AcquisitionLineDraft(
          subjectNodeId: ids['Suite'],
          lineAmount: amount('540.00'),
        ),
      ],
    ),
  );
  await engine.withdrawItem(ids['Vase']!, WithdrawalReason.breakage);
  await engine.runAcquisitionReprise();

  await engine.syncNodeDocuments(
    ids['Lampe']!,
    documents: const [
      NodeDocumentWrite(
        displayName: 'facture-lampe.pdf',
        relPath: 'documents/facture-lampe.pdf',
        mimeType: 'application/pdf',
        byteSize: 2048,
      ),
    ],
  );
  await engine.syncNodeDocuments(
    ids['Table']!,
    documents: const [
      NodeDocumentWrite(
        displayName: 'recu.jpg',
        relPath: 'documents/recu.jpg',
        mimeType: 'image/jpeg',
        byteSize: 1024,
      ),
    ],
  );
  final orphan = await (db.select(
    db.documentLinks,
  )..where((l) => l.nodeId.equals(ids['Table']!))).getSingle();
  await engine.unlinkDocument(orphan.id);
  ids['pendingDocument'] = orphan.documentId;
  return AnalysisSeed(ids);
}
