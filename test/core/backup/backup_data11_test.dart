import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_codec.dart';
import 'package:inventory/core/backup/backup_contract.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_payload.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/backup/backup_snapshot_reader.dart';
import 'package:inventory/core/backup/restoration_recovery.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.root);
  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;

  @override
  Future<String?> getTemporaryPath() async =>
      Directory(p.join(root.path, 'tmp')).path;
}

/// V5-DEV-01 — backup data 11: shared documents (linked or not), multiple
/// links, acquisitions, Analyse nodes and hosting; imports of data < 11.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const now = '2026-12-19T12:00:00.000Z';
  final fixedNow = DateTime.utc(2026, 12, 19, 12);
  final files = {
    'documents/facture.pdf': '%PDF-1.4 facture'.codeUnits,
    'documents/libre.pdf': '%PDF-1.4 sans lien'.codeUnits,
    'documents/contrat.pdf': '%PDF-1.4 contrat'.codeUnits,
  };
  String digest(String relPath) => sha256.convert(files[relPath]!).toString();

  late Directory root;
  late InventoryDatabase source;
  late InventoryDatabase target;
  var seq = 0;
  String nextId() =>
      '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}';

  setUp(() {
    // Clear of the permanent root ids (…0010 to …0013).
    seq = 1000;
    root = Directory.systemTemp.createTempSync('inv_data11_');
    PathProviderPlatform.instance = _FakePaths(root);
    for (final entry in files.entries) {
      File(p.join(root.path, entry.key))
        ..createSync(recursive: true)
        ..writeAsBytesSync(entry.value);
    }
    source = InventoryDatabase(
      NativeDatabase(File(p.join(root.path, 'source.sqlite'))),
    );
    target = InventoryDatabase(
      NativeDatabase(File(p.join(root.path, 'target.sqlite'))),
    );
  });

  tearDown(() async {
    await source.close();
    await target.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Goods, Analyse structure with a hosted element, two acquisitions (one
  /// signalled as duplicate), lines with a fractional quantity, a field
  /// state, a document linked twice and a document without link.
  Future<({String good, String hosted})> seedSource() async {
    final engine = InventoryEngine(source, clock: () => fixedNow, generateId: nextId);
    final home = await engine.createNode(
      name: 'Bureau',
      type: NodeType.location,
      parentId: (await engine.ensurePermanentRoot(space: InventorySpace.goods)).id,
    );
    final good = await engine.createNode(
      name: 'Ordinateur',
      type: NodeType.item,
      parentId: home.id,
    );
    final analysis = await engine.ensurePermanentRoot(
      space: InventorySpace.analysis,
    );
    final inv = (await source.select(source.inventories).getSingle()).id;
    final grouping = nextId();
    final hosted = nextId();
    final element = nextId();
    await source.customStatement(
      'INSERT INTO nodes (id, inventory_id, parent_id, space, name, node_type, '
      'quantity, value_mode, financial_value_cents, host_node_id, created_at, '
      "updated_at) VALUES (?, ?, ?, 'analysis', 'Abonnements', 'location', "
      'NULL, NULL, NULL, NULL, ?, ?), '
      "(?, ?, ?, 'analysis', 'Garantie', 'item', NULL, NULL, NULL, ?, ?, ?), "
      "(?, ?, ?, 'analysis', 'Logiciel', 'item', NULL, NULL, NULL, NULL, ?, ?)",
      [
        grouping, inv, analysis.id, now, now, //
        hosted, inv, analysis.id, good.id, now, now,
        element, inv, grouping, now, now,
      ],
    );
    await source.customStatement(
      'INSERT INTO acquisitions (id, inventory_id, acquired_on, supplier, '
      'reference, currency, amount_scale, subtotal_amount, tax_amount, '
      'fees_amount, total_amount, origin, source_ref, review_state, '
      "duplicate_of_id, created_at, updated_at) VALUES ('${'a' * 8}-0000-4000-8000-000000000001', "
      "?, '2026-11-30', 'Boutique', 'F-12', 'USD', 3, 1234567, 61728, NULL, "
      "1296295, 'manual', NULL, 'confirmed', NULL, ?, ?), "
      "('${'a' * 8}-0000-4000-8000-000000000002', ?, NULL, NULL, NULL, 'CAD', 2, "
      "NULL, NULL, NULL, -1500, 'document', 'recu-1', 'to_review', "
      "'${'a' * 8}-0000-4000-8000-000000000001', ?, ?)",
      [inv, now, now, inv, now, now],
    );
    await source.customStatement(
      'INSERT INTO acquisition_lines (id, inventory_id, acquisition_id, '
      'subject_node_id, description, reference, quantity_value, quantity_scale, '
      'quantity_unit, unit_amount, line_amount, line_tax, sort_index, '
      "created_at, updated_at) VALUES ('${'b' * 8}-0000-4000-8000-000000000001', ?, "
      "'${'a' * 8}-0000-4000-8000-000000000001', ?, 'Ordinateur', NULL, 1, 0, "
      "NULL, 1200000, 1200000, NULL, 0, ?, ?), ('${'b' * 8}-0000-4000-8000-000000000002', "
      "?, '${'a' * 8}-0000-4000-8000-000000000001', NULL, 'Câble', NULL, 2750, 3, "
      "'m', 12570, 34567, NULL, 1, ?, ?)",
      [inv, good.id, now, now, inv, now, now],
    );
    await source.customStatement(
      'INSERT INTO acquisition_field_states (id, inventory_id, acquisition_id, '
      "line_id, field, state, provenance, detail) VALUES "
      "('${'c' * 8}-0000-4000-8000-000000000001', ?, "
      "'${'a' * 8}-0000-4000-8000-000000000001', "
      "'${'b' * 8}-0000-4000-8000-000000000002', 'quantity_value', 'uncertain', "
      "'engine', '{\"reason\":\"ocr\"}')",
      [inv],
    );
    for (final (id, relPath, qualification) in [
      ('${'d' * 8}-0000-4000-8000-000000000001', 'documents/facture.pdf', 'purchase_proof'),
      ('${'d' * 8}-0000-4000-8000-000000000002', 'documents/libre.pdf', 'unqualified'),
      ('${'d' * 8}-0000-4000-8000-000000000003', 'documents/contrat.pdf', 'other'),
    ]) {
      await source.customStatement(
        'INSERT INTO documents (id, inventory_id, rel_path, display_name, '
        'mime_type, byte_size, content_sha256, qualification, origin, '
        "source_ref, created_at, updated_at) VALUES (?, ?, ?, ?, "
        "'application/pdf', ?, ?, ?, 'import', NULL, ?, ?)",
        [
          id, inv, relPath, p.basename(relPath), files[relPath]!.length,
          digest(relPath), qualification, now, now,
        ],
      );
    }
    await source.customStatement(
      'INSERT INTO document_links (id, inventory_id, document_id, node_id, '
      'acquisition_id, sort_index, created_at) VALUES '
      "('${'e' * 8}-0000-4000-8000-000000000001', ?, '${'d' * 8}-0000-4000-8000-000000000001', ?, NULL, 0, ?), "
      "('${'e' * 8}-0000-4000-8000-000000000002', ?, '${'d' * 8}-0000-4000-8000-000000000001', NULL, "
      "'${'a' * 8}-0000-4000-8000-000000000001', 0, ?), "
      "('${'e' * 8}-0000-4000-8000-000000000003', ?, '${'d' * 8}-0000-4000-8000-000000000003', ?, NULL, 0, ?)",
      [inv, good.id, now, inv, now, inv, hosted, now],
    );
    return (good: good.id, hosted: hosted);
  }

  Future<List<int>> exportSource() => BackupExporter(
    source,
    clock: () => fixedNow,
    temporaryDirectory: () async => Directory(p.join(root.path, 'tmp'))
      ..createSync(recursive: true),
  ).buildFileBytes();

  /// Restore leaves the files of the active profile in place: the target
  /// shares the source's root here, so media checks address that root.
  Future<void> expectSameData11(BackupSnapshot a, BackupSnapshot b) async {
    expect(b.nodes, a.nodes);
    expect(b.documents, a.documents);
    expect(b.documentLinks, a.documentLinks);
    expect(b.acquisitions, a.acquisitions);
    expect(b.acquisitionLines, a.acquisitionLines);
    expect(b.acquisitionFieldStates, a.acquisitionFieldStates);
  }

  test('export 11 puis restauration : modèle, liens multiples, document '
      'sans lien et rattachement restitués à l’identique', () async {
    final seeded = await seedSource();
    final bytes = await exportSource();
    final decoded = BackupCodec.decodeAndVerify(bytes);
    expect(decoded.header.formatVersion, 2);
    expect(decoded.header.dataSchemaVersion, 11);
    final json = jsonDecode(utf8.decode(decoded.jsonUtf8)) as Map;
    expect(json.containsKey('node_documents'), isFalse);
    expect((json['media_files'] as List).map((m) => (m as Map)['rel_path']),
        containsAll(files.keys));

    final restorer = BackupRestorer(target, clock: () => fixedNow);
    final prepared = await restorer.prepare(bytes);
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final before = await BackupSnapshotReader(source).read();
    final after = await BackupSnapshotReader(target).read();
    await expectSameData11(before, after);
    expect(
      after.nodes.singleWhere((n) => n['id'] == seeded.hosted)['host_node_id'],
      seeded.good,
    );
    expect(after.documents.map((d) => d['content_sha256']).toSet(), {
      for (final relPath in files.keys) digest(relPath),
    });
    final lines = after.acquisitionLines;
    expect(
      lines.map((l) => [l['quantity_value'], l['quantity_scale'], l['quantity_unit']]),
      [
        [1, 0, null],
        [2750, 3, 'm'],
      ],
    );
    expect(after.acquisitions.last['duplicate_of_id'], after.acquisitions.first['id']);
    for (final relPath in files.keys) {
      expect(File(p.join(root.path, relPath)).readAsBytesSync(), files[relPath]);
    }
    expect(
      await target.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('interruption de restauration 11 avant db_ready : inventaire '
      'courant conservé, restauration non appliquée', () async {
    await seedSource();
    final bytes = await exportSource();
    final engine = InventoryEngine(target, clock: () => fixedNow, generateId: nextId);
    await engine.createNode(
      name: 'Courant',
      type: NodeType.location,
      parentId: (await engine.ensurePermanentRoot(space: InventorySpace.goods)).id,
    );
    final before = await BackupSnapshotReader(target).read();

    final restorer = BackupRestorer(
      target,
      debugBeforeDbReady: () async => throw Exception('coupure'),
    );
    final prepared = await restorer.prepare(bytes);
    await expectLater(
      () => restorer.apply(prepared.snapshot),
      throwsA(isA<BackupException>()),
    );
    final after = await BackupSnapshotReader(target).read();
    expect(after.nodes, before.nodes);
    expect(after.documents, isEmpty);
    expect(after.acquisitions, isEmpty);
    expect(
      (await RestorationRecovery(target).inspect())?.messageKind,
      RestorationRecoveryMessage.notApplied,
    );
  });

  test('interruption de restauration 11 après db_ready : reprise '
      'complète, documents sans lien compris', () async {
    await seedSource();
    final bytes = await exportSource();
    // Media files are restored through staging: remove the live copies so
    // only a completed activation can bring them back.
    for (final relPath in files.keys) {
      File(p.join(root.path, relPath)).deleteSync();
    }
    final restorer = BackupRestorer(
      target,
      debugAfterDbReady: () async => throw Exception('coupure'),
    );
    final prepared = await restorer.prepare(bytes);
    await expectLater(
      () => restorer.apply(prepared.snapshot),
      throwsA(isA<BackupException>()),
    );
    expect(
      (await RestorationRecovery(target).inspect())?.messageKind,
      RestorationRecoveryMessage.completed,
    );
    for (final relPath in files.keys) {
      expect(File(p.join(root.path, relPath)).readAsBytesSync(), files[relPath]);
    }
    expect(await target.select(target.documents).get(), hasLength(3));
    expect(await target.select(target.documentLinks).get(), hasLength(3));
  });

  group('validation données 11', () {
    Future<BackupSnapshot> exported() async {
      await seedSource();
      return BackupPayload.decodeBytes(await exportSource());
    }

    BackupSnapshot change(
      BackupSnapshot s, {
      List<Map<String, Object?>>? nodes,
      List<Map<String, Object?>>? documents,
      List<Map<String, Object?>>? links,
      List<Map<String, Object?>>? lines,
      List<BackupMediaManifestEntry>? media,
    }) => BackupSnapshot(
      inventory: s.inventory,
      nodes: nodes ?? s.nodes,
      categories: const [],
      nodeCategories: const [],
      appPreferences: s.appPreferences,
      documents: documents ?? s.documents,
      documentLinks: links ?? s.documentLinks,
      acquisitions: s.acquisitions,
      acquisitionLines: lines ?? s.acquisitionLines,
      acquisitionFieldStates: s.acquisitionFieldStates,
      mediaFiles: media ?? s.mediaFiles,
    );

    void expectRejected(BackupSnapshot s, BackupErrorCode code) {
      expect(
        () => BackupPayload.validateBusinessRules(s, requireMedia: true),
        throwsA(isA<BackupException>().having((e) => e.code, 'code', code)),
      );
    }

    test('références et règles d’Analyse contrôlées', () async {
      final s = await exported();
      BackupPayload.validateBusinessRules(s, requireMedia: true);
      final stockRoot = PermanentRoots.stockId;

      // Host that is not a good.
      expectRejected(
        change(s, nodes: [
          for (final n in s.nodes)
            n['host_node_id'] != null ? {...n, 'host_node_id': n['parent_id']} : n,
        ]),
        BackupErrorCode.invalidBusinessData,
      );
      // Analyse node under another space.
      expectRejected(
        change(s, nodes: [
          for (final n in s.nodes)
            n['name'] == 'Abonnements' ? {...n, 'parent_id': stockRoot} : n,
        ]),
        BackupErrorCode.invalidBusinessData,
      );
      // Link to a missing document; same document twice on one node.
      expectRejected(
        change(s, links: [
          ...s.documentLinks,
          {...s.documentLinks.first, 'id': '${'f' * 8}-0000-4000-8000-000000000001',
            'document_id': '${'f' * 8}-0000-4000-8000-000000000009'},
        ]),
        BackupErrorCode.invalidBusinessData,
      );
      expectRejected(
        change(s, links: [
          ...s.documentLinks,
          {...s.documentLinks.first, 'id': '${'f' * 8}-0000-4000-8000-000000000002'},
        ]),
        BackupErrorCode.invalidBusinessData,
      );
      // Fractional quantity without its scale.
      expectRejected(
        change(s, lines: [
          for (final l in s.acquisitionLines) {...l, 'quantity_scale': null},
        ]),
        BackupErrorCode.invalidBusinessData,
      );
      // An unlinked document still requires its file.
      expectRejected(
        change(s, media: [
          for (final m in s.mediaFiles)
            if (m.relPath != 'documents/libre.pdf') m,
        ]),
        BackupErrorCode.mediaMissing,
      );
    });
  });

  group('imports antérieurs à 11', () {
    /// Re-frames a legacy JSON payload (format 2) with media blobs.
    List<int> frame(
      Map<String, Object?> json,
      List<List<int>> blobs,
      int dataVersion,
    ) {
      Uint8List u32(int v) =>
          Uint8List(4)..buffer.asByteData().setUint32(0, v);
      final jsonBytes = utf8.encode(jsonEncode(json));
      final payload = BytesBuilder(copy: false)
        ..add(u32(jsonBytes.length))
        ..add(jsonBytes);
      for (final blob in blobs) {
        payload
          ..add(u32(blob.length))
          ..add(blob);
      }
      final payloadBytes = payload.takeBytes();
      final header = {
        'format_id': backupFormatId,
        'format_version': 2,
        'data_schema_version': dataVersion,
        'created_at_utc': now,
        'payload_length': payloadBytes.length,
        'payload_sha256': sha256.convert(payloadBytes).toString(),
      };
      return [
        ...utf8.encode('$backupMagic\n'),
        ...utf8.encode('${jsonEncode(header)}\n'),
        ...payloadBytes,
      ];
    }

    /// A data < 11 payload: `node_documents` with a file shared by two
    /// rows (two goods), as a V4 base could hold it.
    Future<({Map<String, Object?> json, List<List<int>> blobs, List<String> goods})>
    legacy(int dataVersion) async {
      final engine = InventoryEngine(source, clock: () => fixedNow, generateId: nextId);
      final home = await engine.createNode(
        name: 'Maison',
        type: NodeType.location,
        parentId: (await engine.ensurePermanentRoot(space: InventorySpace.goods)).id,
      );
      final frigo = await engine.createNode(name: 'Frigo', type: NodeType.item, parentId: home.id);
      final four = await engine.createNode(name: 'Four', type: NodeType.item, parentId: home.id);
      final current = await BackupSnapshotReader(source).read();
      final inv = current.inventory['id'];
      Map<String, Object?> row(String id, String node, String relPath, String at, int order) => {
        'id': id,
        'inventory_id': inv,
        'node_id': node,
        'display_name': p.basename(relPath),
        'rel_path': relPath,
        'mime_type': 'application/pdf',
        'byte_size': files[relPath]!.length,
        'sort_index': order,
        'created_at': at,
      };
      final json = <String, Object?>{
        'inventory': current.inventory,
        'nodes': [
          for (final n in current.nodes)
            {...n}
              ..remove('host_node_id')
              ..removeWhere(
                (key, _) => dataVersion < 9 && key == 'awaiting_sheet_consultation',
              ),
        ],
        'categories': const [],
        'node_categories': const [],
        'stock_movements': const [],
        'purchase_events': const [],
        'app_preferences': current.appPreferences,
        'node_documents': [
          row('${'9' * 8}-0000-4000-8000-000000000002', four.id,
              'documents/facture.pdf', '2025-02-01T00:00:00.000Z', 0),
          row('${'9' * 8}-0000-4000-8000-000000000001', frigo.id,
              'documents/facture.pdf', '2025-01-01T00:00:00.000Z', 0),
          row('${'9' * 8}-0000-4000-8000-000000000003', frigo.id,
              'documents/contrat.pdf', '2025-03-01T00:00:00.000Z', 1),
        ],
        if (dataVersion >= 5) 'actions': const [],
        if (dataVersion >= 6) 'reminders': const [],
        'media_files': [
          for (final relPath in ['documents/facture.pdf', 'documents/contrat.pdf'])
            BackupMediaManifestEntry(
              relPath: relPath,
              byteSize: files[relPath]!.length,
              sha256: digest(relPath),
            ).toJson(),
        ],
      };
      return (
        json: json,
        blobs: [files['documents/facture.pdf']!, files['documents/contrat.pdf']!],
        goods: [frigo.id, four.id],
      );
    }

    for (final version in const [3, 9, 10]) {
      test('données $version : documents et liens convertis, identifiants '
          'conservés, aucune fusion de fichiers distincts', () async {
        final l = await legacy(version);
        final restorer = BackupRestorer(target, clock: () => fixedNow);
        final prepared = await restorer.prepare(frame(l.json, l.blobs, version));
        await restorer.apply(prepared.snapshot);
        await restorer.acknowledgeJournal();

        final documents = await target.select(target.documents).get();
        final links = await target.select(target.documentLinks).get();
        expect(documents, hasLength(2));
        expect(links, hasLength(3));
        final shared = documents.singleWhere((d) => d.relPath == 'documents/facture.pdf');
        // Earliest former row keeps its id for the shared file.
        expect(shared.id, '${'9' * 8}-0000-4000-8000-000000000001');
        expect(shared.contentSha256, digest('documents/facture.pdf'));
        expect([shared.origin, shared.qualification], ['restore', 'unqualified']);
        expect(
          links.where((k) => k.documentId == shared.id).map((k) => k.nodeId).toSet(),
          l.goods.toSet(),
        );
        expect(links.map((k) => k.id).toSet(), {
          '${'9' * 8}-0000-4000-8000-000000000001',
          '${'9' * 8}-0000-4000-8000-000000000002',
          '${'9' * 8}-0000-4000-8000-000000000003',
        });
        expect(await target.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
      });
    }

    test('données 1 (V1, sans espace ni médias) toujours importables', () async {
      final current = await BackupSnapshotReader(source).read();
      final inv = current.inventory['id'];
      const keys = {
        'id', 'inventory_id', 'parent_id', 'name', 'node_type', 'quantity',
        'description', 'condition', 'value_mode', 'financial_value_cents',
        'sentimental_value', 'status', 'withdrawal_reason', 'withdrawn_at',
        'created_at', 'updated_at',
      };
      Map<String, Object?> node(String id, String? parent, String name, String type) => {
        for (final key in keys) key: null,
        'id': id,
        'inventory_id': inv,
        'parent_id': parent,
        'name': name,
        'node_type': type,
        'status': 'active',
        'created_at': now,
        'updated_at': now,
        if (type == 'item') ...{'quantity': 1, 'value_mode': 'financial', 'financial_value_cents': 0},
      };
      final json = {
        'inventory': current.inventory,
        'nodes': [
          node(PermanentRoots.goodsId, null, 'Inventaire', 'location'),
          node('${'7' * 8}-0000-4000-8000-000000000001', PermanentRoots.goodsId, 'Garage', 'location'),
          node('${'7' * 8}-0000-4000-8000-000000000002', '${'7' * 8}-0000-4000-8000-000000000001', 'Vélo', 'item'),
        ],
        'categories': const [],
        'node_categories': const [],
      };
      final restorer = BackupRestorer(target, clock: () => fixedNow);
      final prepared = await restorer.prepare(frame(json, const [], 1));
      await restorer.apply(prepared.snapshot);
      final nodes = await target.select(target.nodes).get();
      expect(nodes.map((n) => n.name), containsAll(['Garage', 'Vélo']));
      expect(nodes.every((n) => n.hostNodeId == null), isTrue);
      expect(await target.select(target.documents).get(), isEmpty);
    });

    /// V5-DEV-02 — continuity of the acquisition reprise across restores.
    group('reprise des acquisitions', () {
      Future<void> seedPurchases() async {
        final engine = InventoryEngine(source, clock: () => fixedNow, generateId: nextId);
        final home = await engine.createNode(
          name: 'Maison',
          type: NodeType.location,
          parentId: (await engine.ensurePermanentRoot(space: InventorySpace.goods)).id,
        );
        await engine.createNode(
          name: 'Lampe',
          type: NodeType.item,
          parentId: home.id,
          purchaseDate: '2024-05-01',
          purchasePriceCents: 2500,
          purchasePlace: 'IKEA',
        );
        final need = await engine.createNode(
          name: 'Frigo',
          type: NodeType.item,
          space: InventorySpace.toBuy,
          parentId: (await engine.ensurePermanentRoot(space: InventorySpace.toBuy)).id,
        );
        await engine.acquireNeed(
          need.id,
          quantity: 1,
          destinationSpace: InventorySpace.goods,
          destinationParentId: home.id,
          paidPriceCents: 89999,
        );
      }

      test('données 10 restaurées : reprise complète, sources intactes', () async {
        await seedPurchases();
        final current = await BackupSnapshotReader(source).read();
        final json = <String, Object?>{
          'inventory': current.inventory,
          'nodes': [for (final n in current.nodes) {...n}..remove('host_node_id')],
          'categories': const [],
          'node_categories': const [],
          'stock_movements': const [],
          'purchase_events': current.purchaseEvents,
          // A data 10 backup predates Analyse: no reprise journal.
          'app_preferences': [
            for (final p in current.appPreferences)
              if (p['key'] != InventoryAnalysisOperations.repriseJournalKey) p,
          ],
          'node_documents': const [],
          'actions': const [],
          'reminders': const [],
          'media_files': const [],
        };
        final restorer = BackupRestorer(target, clock: () => fixedNow);
        final prepared = await restorer.prepare(frame(json, const [], 10));
        await restorer.apply(prepared.snapshot);
        await restorer.acknowledgeJournal();
        expect(await target.select(target.acquisitions).get(), isEmpty);

        final engine = InventoryEngine(target, clock: () => fixedNow);
        final report = await engine.runAcquisitionReprise();
        expect([report.toBuyCreated, report.legacyCreated], [1, 1]);
        final after = await BackupSnapshotReader(target).read();
        expect(after.purchaseEvents, current.purchaseEvents);
        expect((await engine.runAcquisitionReprise()).toBuyCreated, 0);
      });

      test('données 11 restaurées : achats et journal rétablis, aucune '
          'reprise en double ni résurrection', () async {
        await seedPurchases();
        final engine = InventoryEngine(source, clock: () => fixedNow, generateId: nextId);
        await engine.runAcquisitionReprise();
        final legacy = (await source.select(source.acquisitions).get())
            .singleWhere((a) => a.origin == 'legacy_fields');
        await engine.deleteAcquisition(legacy.id);
        final bytes = await exportSource();

        final restorer = BackupRestorer(target, clock: () => fixedNow);
        await restorer.apply((await restorer.prepare(bytes)).snapshot);
        await restorer.acknowledgeJournal();
        final restored = InventoryEngine(target, clock: () => fixedNow);
        expect(await restored.readRepriseJournal(), isNotNull);
        final report = await restored.runAcquisitionReprise();
        expect([report.toBuyCreated, report.legacyCreated], [0, 0]);
        final rows = await target.select(target.acquisitions).get();
        expect(rows.map((a) => a.origin), ['to_buy']);
      });
    });
  });
}
