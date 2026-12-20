import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:path/path.dart' as p;

/// V5-DEV-01 — schema 25 → 26 migration on a base produced by the `v5-base`
/// engine (`test/fixtures/v25/inventory_v25.sqlite`, generated through the
/// public engine API before this mandate).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final fixture = File(p.join('test', 'fixtures', 'v25', 'inventory_v25.sqlite'));

  late Directory dir;
  late String path;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('inventory_v26_');
    path = p.join(dir.path, 'inventory.sqlite');
    await fixture.copy(path);
  });

  tearDown(() async {
    InventoryDatabase.debugAvailableBytes = null;
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  InventoryDatabase open(String file, {MigrationProbe? probe}) {
    // Foreign keys enforced from the start: the migration must not rely on
    // the SQLite default to avoid cascades while rebuilding `nodes`.
    final executor = NativeDatabase(
      File(file),
      setup: (raw) => raw.execute('PRAGMA foreign_keys = ON'),
    );
    return probe == null
        ? InventoryDatabase(executor)
        : InventoryDatabase.probed(executor, probe);
  }

  const preservedTables = [
    'inventories',
    'nodes',
    'purchase_events',
    'stock_movements',
    'actions',
    'reminders',
    'app_preferences',
    'restoration_journal_entries',
    'local_verification_entries',
  ];

  Future<Map<String, List<Map<String, Object?>>>> businessRows(String file) =>
      readRaw(file, (db) {
        return {
          for (final table in preservedTables)
            table: [
              for (final row in rows(db, 'SELECT * FROM $table ORDER BY rowid'))
                {...row}..remove('host_node_id'),
            ],
        };
      });

  Future<void> expectIntactV25(String file, Map<String, Object?> original) async {
    final state = await readRaw(file, (db) {
      return {
        'version': rows(db, 'PRAGMA user_version').single['user_version'],
        'tables': {
          for (final row in rows(
            db,
            "SELECT name FROM sqlite_master WHERE type = 'table'",
          ))
            row['name'],
        },
        'node_documents': rows(db, 'SELECT * FROM node_documents ORDER BY id'),
        'integrity': rows(db, 'PRAGMA integrity_check').single.values.single,
      };
    });
    expect(state['version'], 25);
    final tables = state['tables']! as Set;
    expect(tables.contains('node_documents'), isTrue);
    expect(tables.contains('documents'), isFalse);
    expect(tables.contains('tmp_for_copy_nodes'), isFalse);
    expect(state['node_documents'], original['node_documents']);
    expect(state['integrity'], 'ok');
    expect(await businessRows(file), original['business']);
  }

  Future<Map<String, Object?>> v25State(String file) async => {
    'node_documents': await readRaw(
      file,
      (db) => rows(db, 'SELECT * FROM node_documents ORDER BY id'),
    ),
    'business': await businessRows(file),
  };

  test('migration 25 → 26 : données conservées, documents repris, '
      'version écrite avec les données', () async {
    final original = await v25State(path);
    final legacyDocs = original['node_documents']! as List<Map<String, Object?>>;
    expect(legacyDocs, hasLength(4));

    final db = open(path);
    try {
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        26,
      );
    } finally {
      await db.close();
    }

    expect(await businessRows(path), original['business']);
    final after = await readRaw(path, (db) {
      return {
        'documents': rows(db, 'SELECT * FROM documents ORDER BY id'),
        'links': rows(db, 'SELECT * FROM document_links ORDER BY id'),
        'tables': {
          for (final row in rows(
            db,
            "SELECT name FROM sqlite_master WHERE type = 'table'",
          ))
            row['name'],
        },
        'hosts': rows(db, 'SELECT host_node_id FROM nodes'),
        'fk': rows(db, 'PRAGMA foreign_key_check'),
        'integrity': rows(db, 'PRAGMA integrity_check').single.values.single,
      };
    });
    expect((after['tables']! as Set).contains('node_documents'), isFalse);
    expect(after['fk'], isEmpty);
    expect(after['integrity'], 'ok');
    expect(
      (after['hosts']! as List<Map<String, Object?>>).every(
        (row) => row['host_node_id'] == null,
      ),
      isTrue,
    );

    final documents = after['documents']! as List<Map<String, Object?>>;
    final links = after['links']! as List<Map<String, Object?>>;
    expect(documents, hasLength(4));
    expect(links, hasLength(4));
    for (final legacy in legacyDocs) {
      final document = documents.singleWhere((d) => d['id'] == legacy['id']);
      expect(document['rel_path'], legacy['rel_path']);
      expect(document['display_name'], legacy['display_name']);
      expect(document['mime_type'], legacy['mime_type']);
      expect(document['byte_size'], legacy['byte_size']);
      expect(document['created_at'], legacy['created_at']);
      expect(document['qualification'], 'unqualified');
      expect(document['origin'], 'migration');
      expect(document['content_sha256'], isNull);
      final link = links.singleWhere((l) => l['id'] == legacy['id']);
      expect(link['document_id'], legacy['id']);
      expect(link['node_id'], legacy['node_id']);
      expect(link['acquisition_id'], isNull);
      expect(link['sort_index'], legacy['sort_index']);
    }

    // Recovery copy of the schema 25 base, taken before the migration.
    final copy = p.join(dir.path, 'inventory${InventoryDatabase.preV26CopySuffix}');
    expect(File(copy).existsSync(), isTrue);
    expect(File('$copy.part').existsSync(), isFalse);
    await expectIntactV25(copy, original);
  });

  test('copie de sûreté interrompue (fichier .part) : remplacée par une '
      'copie complète, jamais prise pour une copie achevée', () async {
    final original = await v25State(path);
    final copy = p.join(dir.path, 'inventory${InventoryDatabase.preV26CopySuffix}');
    await File('$copy.part').writeAsBytes(List.filled(100, 7));

    final db = open(path);
    try {
      await db.customSelect('SELECT 1').get();
    } finally {
      await db.close();
    }

    expect(File('$copy.part').existsSync(), isFalse);
    await expectIntactV25(copy, original);
  });

  test('fichier partagé par deux anciennes lignes : un document, deux liens ; '
      'retirer un lien conserve le document encore référencé', () async {
    final legacy = await readRaw(
      path,
      (db) => rows(db, 'SELECT * FROM node_documents ORDER BY created_at, id'),
    );
    final first = legacy.first;
    final otherNode = legacy.firstWhere((d) => d['node_id'] != first['node_id']);
    const sharedRowId = '00000000-0000-4000-8000-0000000000d1';
    await writeRaw(path, (db) {
      db.execute(
        'INSERT INTO node_documents (id, inventory_id, node_id, display_name, '
        'rel_path, mime_type, byte_size, sort_index, created_at) '
        "VALUES ('$sharedRowId', '${first['inventory_id']}', "
        "'${otherNode['node_id']}', 'copie.pdf', '${first['rel_path']}', "
        "'${first['mime_type']}', ${first['byte_size']}, 5, "
        "'2099-01-01T00:00:00.000Z')",
      );
    });

    final db = open(path);
    final engine = InventoryEngine(db);
    try {
      final documents = await db.select(db.documents).get();
      final links = await db.select(db.documentLinks).get();
      expect(documents, hasLength(4));
      expect(links, hasLength(5));
      final shared = links.where((l) => l.documentId == first['id']).toList();
      expect(shared.map((l) => l.nodeId).toSet(), {
        first['node_id'],
        otherNode['node_id'],
      });
      expect(shared.singleWhere((l) => l.nodeId == otherNode['node_id']).id,
          sharedRowId);

      final otherDocs = await engine.listNodeDocuments(
        otherNode['node_id']! as String,
      );
      expect(otherDocs.map((d) => d.id), contains(first['id']));

      // Remove the shared document from the second node only.
      await engine.syncNodeDocuments(
        otherNode['node_id']! as String,
        documents: [
          for (final doc in otherDocs)
            if (doc.id != first['id'])
              NodeDocumentWrite(
                existingId: doc.id,
                displayName: doc.displayName,
                relPath: doc.relPath,
                mimeType: doc.mimeType,
                byteSize: doc.byteSize,
              ),
        ],
      );
      expect(
        (await engine.listNodeDocuments(first['node_id']! as String)).map(
          (d) => d.id,
        ),
        contains(first['id']),
      );
      expect(
        await (db.select(db.documents)
              ..where((d) => d.id.equals(first['id']! as String)))
            .getSingleOrNull(),
        isNotNull,
      );

      // Last link removed: the original is kept, unlinked, for « À traiter »
      // (I7, V5-DEV-04 — formerly released with its file, S-10).
      final firstDocs = await engine.listNodeDocuments(
        first['node_id']! as String,
      );
      await engine.syncNodeDocuments(
        first['node_id']! as String,
        documents: [
          for (final doc in firstDocs)
            if (doc.id != first['id'])
              NodeDocumentWrite(
                existingId: doc.id,
                displayName: doc.displayName,
                relPath: doc.relPath,
                mimeType: doc.mimeType,
                byteSize: doc.byteSize,
              ),
        ],
      );
      expect(await db.select(db.documents).get(), hasLength(4));
      expect(
        (await db.select(db.documentLinks).get()).where(
          (l) => l.documentId == first['id'],
        ),
        isEmpty,
      );
    } finally {
      await db.close();
    }
  });

  test('schéma migré identique au schéma d’une base neuve', () async {
    final migrated = open(path);
    await migrated.customSelect('SELECT 1').get();
    await migrated.close();

    final freshPath = p.join(dir.path, 'fresh.sqlite');
    final fresh = open(freshPath);
    try {
      expect(
        (await fresh.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        26,
      );
      expect(await fresh.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    } finally {
      await fresh.close();
    }

    expect(await readRaw(path, schemaShape), await readRaw(freshPath, schemaShape));
  });

  for (final journal in const ['delete', 'wal']) {
    for (final stage in MigrationStage.values) {
      test('interruption à l’étape ${stage.name} (journal $journal) : état '
          'disque au moment de la coupure resté en 25, reprise ensuite', () async {
        if (journal == 'wal') {
          await writeRaw(path, (db) => db.execute('PRAGMA journal_mode = WAL'));
        }
        final original = await v25State(path);
        final crash = p.join(dir.path, 'crash', 'inventory.sqlite');
        await Directory(p.dirname(crash)).create();
        var logBytes = 0;

        final db = open(
          path,
          probe: (reached, database) async {
            if (reached != stage) return;
            // Disk state at the instant of a power cut: base file plus its
            // rollback journal or write-ahead log, as they are now. The WAL
            // index (-shm) is rebuilt from the log on open.
            for (final suffix in const ['', '-journal', '-wal']) {
              final source = File('$path$suffix');
              if (!source.existsSync()) continue;
              source.copySync('$crash$suffix');
              if (suffix.isNotEmpty) logBytes += source.lengthSync();
            }
            throw const _Interrupted();
          },
        );
        await expectLater(
          db.customSelect('SELECT 1').get(),
          throwsA(isA<_Interrupted>()),
        );
        await db.close();
        // Rollback journal (the application's mode): past the first stage,
        // the interrupted transaction has already written its journal, so
        // the copy is a genuine mid-transaction disk state. In WAL mode the
        // uncommitted pages may still be in memory only.
        if (journal == 'delete' && stage != MigrationStage.started) {
          expect(logBytes, greaterThan(0));
        }

        // Crash copy: SQLite recovers it on open to the schema 25 state.
        await expectIntactV25(crash, original);
        // Live file after the rollback: schema 25, unchanged.
        await expectIntactV25(path, original);

        // Replay: the next launch migrates normally.
        final retry = open(path);
        try {
          expect(
            (await retry.customSelect('PRAGMA user_version').getSingle())
                .read<int>('user_version'),
            26,
          );
          expect(await retry.select(retry.documentLinks).get(), hasLength(4));
        } finally {
          await retry.close();
        }
        expect(await businessRows(path), original['business']);
      });
    }
  }

  test('échec réel (référence documentaire orpheline) : migration annulée, '
      'base en 25, exception de migration exposée', () async {
    await writeRaw(path, (db) {
      db.execute('PRAGMA foreign_keys = OFF');
      db.execute(
        'INSERT INTO node_documents (id, inventory_id, node_id, display_name, '
        'rel_path, mime_type, byte_size, sort_index, created_at) '
        "SELECT '00000000-0000-4000-8000-0000000000e1', id, "
        "'00000000-0000-4000-8000-0000000000ff', 'perdu.pdf', "
        "'documents/perdu.pdf', 'application/pdf', 3, 0, "
        "'2024-01-01T00:00:00.000Z' FROM inventories",
      );
    });
    final original = await v25State(path);

    final db = open(path);
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(isA<SchemaMigrationException>()),
    );
    await db.close();
    await expectIntactV25(path, original);
  });

  test('restauration inachevée (db_ready) : migration refusée, base en 25',
      () async {
    await writeRaw(path, (db) {
      db.execute(
        'INSERT INTO restoration_journal_entries '
        '(operation_id, status, created_at) VALUES '
        "('op-1', 'db_ready', '2026-12-20T00:00:00.000Z')",
      );
    });
    final original = await v25State(path);

    final db = open(path);
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(
        isA<SchemaMigrationException>().having(
          (error) => error.userMessage,
          'userMessage',
          SchemaMigrationMessages.restore,
        ),
      ),
    );
    await db.close();
    await expectIntactV25(path, original);
    expect(
      File(p.join(dir.path, 'inventory${InventoryDatabase.preV26CopySuffix}'))
          .existsSync(),
      isFalse,
    );
  });

  test('espace insuffisant : migration refusée avant la copie, base en 25',
      () async {
    final original = await v25State(path);
    InventoryDatabase.debugAvailableBytes = (_) async => 0;

    final db = open(path);
    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(
        isA<SchemaMigrationException>().having(
          (error) => error.userMessage,
          'userMessage',
          SchemaMigrationMessages.space,
        ),
      ),
    );
    await db.close();
    await expectIntactV25(path, original);
    expect(
      File(p.join(dir.path, 'inventory${InventoryDatabase.preV26CopySuffix}'))
          .existsSync(),
      isFalse,
    );
  });

  test('journal pending : la migration reste possible, restauration non appliquée',
      () async {
    await writeRaw(path, (db) {
      db.execute(
        'INSERT INTO restoration_journal_entries '
        '(operation_id, status, created_at) VALUES '
        "('op-2', 'pending', '2026-12-20T00:00:00.000Z')",
      );
    });
    final db = open(path);
    try {
      expect(
        (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
          'user_version',
        ),
        26,
      );
    } finally {
      await db.close();
    }
  });

  test('profils indépendants : l’échec de l’un laisse l’autre migré', () async {
    final enterpriseDir = Directory(p.join(dir.path, 'enterprise'))
      ..createSync();
    final enterprise = p.join(enterpriseDir.path, 'inventory.sqlite');
    await fixture.copy(enterprise);
    final enterpriseOriginal = await v25State(enterprise);

    final failing = open(
      enterprise,
      probe: (stage, _) async {
        if (stage == MigrationStage.documentsCopied) {
          throw const _Interrupted();
        }
      },
    );
    final domestic = open(path);
    try {
      await expectLater(
        failing.customSelect('SELECT 1').get(),
        throwsA(isA<_Interrupted>()),
      );
      expect(await domestic.select(domestic.documents).get(), hasLength(4));
    } finally {
      await failing.close();
      await domestic.close();
    }
    await expectIntactV25(enterprise, enterpriseOriginal);
    expect(
      await readRaw(path, (db) => rows(db, 'PRAGMA user_version')),
      [
        {'user_version': 26},
      ],
    );
  });

  group('base neuve en schéma 26', () {
    late InventoryDatabase db;
    late InventoryEngine engine;

    setUp(() {
      db = open(p.join(dir.path, 'new.sqlite'));
      engine = InventoryEngine(db);
    });

    tearDown(() => db.close());

    Future<String> inventoryId() async =>
        (await db.select(db.inventories).getSingle()).id;

    Future<void> insertAnalysisItem({
      required String id,
      required String parentId,
      String? hostId,
      String extra = '',
      String extraValues = '',
    }) async {
      await db.customStatement(
        'INSERT INTO nodes (id, inventory_id, parent_id, space, name, '
        'node_type, quantity, value_mode, financial_value_cents, host_node_id, '
        'created_at, updated_at$extra) VALUES (?, ?, ?, \'analysis\', ?, '
        '\'item\', NULL, NULL, NULL, ?, \'t\', \'t\'$extraValues)',
        [id, await inventoryId(), parentId, 'Élément $id', hostId],
      );
    }

    test('éléments immatériels, rattachement et terminaison', () async {
      final root = await engine.ensurePermanentRoot(
        space: InventorySpace.analysis,
      );
      expect(root.id, PermanentRoots.analysisId);
      final home = await engine.createNode(
        name: 'Maison',
        type: NodeType.location,
        parentId: (await engine.ensurePermanentRoot(
          space: InventorySpace.goods,
        )).id,
      );
      final good = await engine.createNode(
        name: 'Ordinateur',
        type: NodeType.item,
        parentId: home.id,
      );
      const hosted = '00000000-0000-4000-8000-0000000000a1';
      await insertAnalysisItem(id: hosted, parentId: root.id, hostId: good.id);
      // A hosted element sits directly under the Analyse root.
      await expectLater(
        insertAnalysisItem(
          id: '00000000-0000-4000-8000-0000000000a2',
          parentId: hosted,
          hostId: good.id,
        ),
        throwsA(isA<SqliteException>()),
      );
      // A good cannot be hosted, nor carry quantities in Analyse.
      await expectLater(
        db.customStatement(
          'UPDATE nodes SET host_node_id = ? WHERE id = ?',
          [good.id, home.id],
        ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.customStatement(
          'UPDATE nodes SET quantity = 1 WHERE id = ?',
          [hosted],
        ),
        throwsA(isA<SqliteException>()),
      );
      // The host cannot be deleted while it hosts an element.
      await expectLater(
        db.customStatement('DELETE FROM nodes WHERE id = ?', [good.id]),
        throwsA(isA<SqliteException>()),
      );
      // Ended element: withdrawn, reason `ended`, detached.
      await db.customStatement(
        "UPDATE nodes SET status = 'withdrawn', withdrawal_reason = 'ended', "
        "withdrawn_at = '2026-12-19', parent_id = NULL, host_node_id = NULL "
        'WHERE id = ?',
        [hosted],
      );
      // `createNode` does not write Analyse nodes before their mandate.
      await expectLater(
        engine.createNode(
          name: 'Abonnement',
          type: NodeType.item,
          space: InventorySpace.analysis,
          parentId: root.id,
        ),
        throwsA(
          isA<InventoryException>().having(
            (e) => e.code,
            'code',
            InventoryErrorCode.spaceMismatch,
          ),
        ),
      );
      // Environment propagation ignores Analyse.
      expect(InventorySpace.environmentSpaces, isNot(contains(InventorySpace.analysis)));
    });

    test('achat : quantités fractionnaires, devise et précision d’origine, '
        'états et provenance, liens documentaires multiples', () async {
      final inv = await inventoryId();
      final room = await engine.createNode(
        name: 'Bureau',
        type: NodeType.location,
        parentId: (await engine.ensurePermanentRoot(
          space: InventorySpace.goods,
        )).id,
      );
      final good = await engine.createNode(
        name: 'Lampe',
        type: NodeType.item,
        parentId: room.id,
      );
      await db.customStatement(
        'INSERT INTO acquisitions (id, inventory_id, acquired_on, supplier, '
        'currency, amount_scale, subtotal_amount, tax_amount, total_amount, '
        "origin, created_at, updated_at) VALUES ('acq1', ?, '2026-12-01', "
        "'Quincaillerie', 'USD', 3, 18225, -500, 17725, 'manual', '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z')",
        [inv],
      );
      // 1.25 kg at 14.580 USD: exact decimal quantity, independent of goods.
      await db.customStatement(
        'INSERT INTO acquisition_lines (id, inventory_id, acquisition_id, '
        'subject_node_id, description, quantity_value, quantity_scale, '
        'quantity_unit, unit_amount, line_amount, sort_index, created_at, '
        "updated_at) VALUES ('line1', ?, 'acq1', ?, 'Vis', 125, 2, 'kg', "
        "14580, 18225, 0, '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z')",
        [inv, good.id],
      );
      await db.customStatement(
        'INSERT INTO acquisition_field_states (id, inventory_id, '
        'acquisition_id, line_id, field, state, provenance, detail) VALUES '
        "('st1', ?, 'acq1', 'line1', 'unit_amount', 'user_corrected', "
        "'document', '{\"original\":14590}')",
        [inv],
      );
      final line = await (db.select(db.acquisitionLines)
            ..where((l) => l.id.equals('line1')))
          .getSingle();
      expect([line.quantityValue, line.quantityScale, line.quantityUnit], [
        125,
        2,
        'kg',
      ]);
      final acquisition = await db.select(db.acquisitions).getSingle();
      expect([acquisition.currency, acquisition.amountScale], ['USD', 3]);
      expect(acquisition.taxAmount, -500);
      // Same field twice → rejected; invalid scale or JSON → rejected.
      await expectLater(
        db.customStatement(
          'INSERT INTO acquisition_field_states (id, inventory_id, '
          'acquisition_id, line_id, field, state, provenance) VALUES '
          "('st2', ?, 'acq1', 'line1', 'unit_amount', 'uncertain', 'engine')",
          [inv],
        ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.customStatement(
          "UPDATE acquisition_lines SET quantity_scale = 7 WHERE id = 'line1'",
        ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.customStatement(
          "UPDATE acquisition_field_states SET detail = '{' WHERE id = 'st1'",
        ),
        throwsA(isA<SqliteException>()),
      );

      // One document linked to the good and to the acquisition; another
      // document without any link.
      await db.customStatement(
        'INSERT INTO documents (id, inventory_id, rel_path, display_name, '
        "mime_type, byte_size, qualification, origin, created_at, updated_at) "
        "VALUES ('doc1', ?, 'documents/f.pdf', 'f.pdf', 'application/pdf', 10, "
        "'purchase_proof', 'import', '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z'), ('doc2', ?, 'documents/g.pdf', "
        "'g.pdf', 'application/pdf', 10, 'unqualified', 'import', '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z')",
        [inv, inv],
      );
      await db.customStatement(
        'INSERT INTO document_links (id, inventory_id, document_id, node_id, '
        "acquisition_id, sort_index, created_at) VALUES ('l1', ?, 'doc1', ?, "
        "NULL, 0, '2026-12-01T00:00:00.000Z'), ('l2', ?, 'doc1', NULL, 'acq1', 0, '2026-12-01T00:00:00.000Z')",
        [inv, good.id, inv],
      );
      expect((await engine.listNodeDocuments(good.id)).single.id, 'doc1');
      // Same pair twice, or both targets at once → rejected.
      await expectLater(
        db.customStatement(
          'INSERT INTO document_links (id, inventory_id, document_id, node_id, '
          "sort_index, created_at) VALUES ('l3', ?, 'doc1', ?, 1, '2026-12-01T00:00:00.000Z')",
          [inv, good.id],
        ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.customStatement(
          'INSERT INTO document_links (id, inventory_id, document_id, node_id, '
          "acquisition_id, sort_index, created_at) VALUES ('l4', ?, 'doc2', ?, "
          "'acq1', 0, '2026-12-01T00:00:00.000Z')",
          [inv, good.id],
        ),
        throwsA(isA<SqliteException>()),
      );
      // A referenced document cannot be deleted.
      await expectLater(
        db.customStatement("DELETE FROM documents WHERE id = 'doc1'"),
        throwsA(isA<SqliteException>()),
      );

      // Deleting the good keeps the document still linked to the purchase,
      // but the purchase line pins its subject first (RESTRICT). The engine
      // releases the line itself (V5-DEV-02, covered by the Analyse tests).
      await expectLater(
        db.customStatement('DELETE FROM nodes WHERE id = ?', [good.id]),
        throwsA(isA<SqliteException>()),
      );
      await db.customStatement(
        "UPDATE acquisition_lines SET subject_node_id = NULL WHERE id = 'line1'",
      );
      await engine.deleteNodePermanently(good.id);
      final remaining = await db.select(db.documentLinks).get();
      expect(remaining.single.id, 'l2');
      expect(await db.select(db.documents).get(), hasLength(2));

      // Deleting the purchase cascades to its lines and states only after
      // its document links are gone.
      await db.customStatement("DELETE FROM document_links WHERE id = 'l2'");
      await db.customStatement("DELETE FROM acquisitions WHERE id = 'acq1'");
      expect(await db.select(db.acquisitionLines).get(), isEmpty);
      expect(await db.select(db.acquisitionFieldStates).get(), isEmpty);
      expect(await db.select(db.documents).get(), hasLength(2));
    });

    test('signal de doublon : remis à nul quand l’achat désigné disparaît', () async {
      final inv = await inventoryId();
      for (final id in ['a', 'b']) {
        await db.customStatement(
          'INSERT INTO acquisitions (id, inventory_id, origin, created_at, '
          "updated_at) VALUES (?, ?, 'manual', '2026-12-01T00:00:00.000Z', '2026-12-01T00:00:00.000Z')",
          [id, inv],
        );
      }
      await db.customStatement(
        "UPDATE acquisitions SET duplicate_of_id = 'a' WHERE id = 'b'",
      );
      await db.customStatement("DELETE FROM acquisitions WHERE id = 'a'");
      final b = await db.select(db.acquisitions).getSingle();
      expect(b.duplicateOfId, isNull);
      expect(b.inventoryId, inv);
    });
  });
}

class _Interrupted implements Exception {
  const _Interrupted();
}

List<Map<String, Object?>> rows(dynamic db, String sql) => [
  for (final row in db.select(sql) as Iterable)
    Map<String, Object?>.from(row as Map),
];

/// Reads a SQLite file without running any Drift migration nor writing its
/// version: queries run in the connection setup, before version handling.
Future<T> readRaw<T>(String file, T Function(dynamic db) read) async {
  late T result;
  var version = 0;
  final executor = NativeDatabase(
    File(file),
    setup: (db) {
      result = read(db);
      version = db.userVersion;
    },
  );
  await executor.ensureOpen(_RawUser(() => version));
  await executor.close();
  return result;
}

Future<void> writeRaw(String file, void Function(dynamic db) write) =>
    readRaw<void>(file, write);

class _RawUser implements QueryExecutorUser {
  _RawUser(this._version);

  final int Function() _version;

  @override
  int get schemaVersion => _version();

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}

/// Tables, columns, foreign keys and indexes, independent of declaration
/// order and of automatic index names.
Map<String, Object?> schemaShape(dynamic db) {
  final shape = <String, Object?>{};
  final tables = [
    for (final row in rows(
      db,
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    ))
      row['name']! as String,
  ];
  for (final table in tables) {
    final columns = {
      for (final c in rows(db, 'PRAGMA table_info($table)'))
        c['name']: [c['type'], c['notnull'], c['dflt_value'], c['pk']],
    };
    final foreignKeys = [
      for (final fk in rows(db, 'PRAGMA foreign_key_list($table)'))
        '${fk['table']}:${fk['from']}->${fk['to']}:${fk['on_delete']}',
    ]..sort();
    final indexes = [
      for (final index in rows(db, 'PRAGMA index_list($table)'))
        [
          if (!(index['name']! as String).startsWith('sqlite_autoindex'))
            index['name'],
          index['unique'],
          index['origin'],
          index['partial'],
          [
            for (final c in rows(db, "PRAGMA index_xinfo('${index['name']}')"))
              if (c['key'] == 1) c['name'] ?? c['cid'],
          ],
        ].join('|'),
    ]..sort();
    shape[table] = {'columns': columns, 'fks': foreignKeys, 'indexes': indexes};
  }
  return shape;
}
