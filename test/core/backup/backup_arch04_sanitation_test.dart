import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_codec.dart';
import 'package:inventory/core/backup/backup_contract.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_payload.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:path/path.dart' as p;

void main() {
  final fixedNow = DateTime.utc(2026, 12, 4, 18);

  test(
    'ARCH-04: export/restore ignore show_advanced et préservent achat/barcode',
    () async {
      final temp = Directory.systemTemp.createTempSync('inventory_arch04_bk_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final sourceDb = InventoryDatabase(NativeDatabase.memory());
      final targetDb = InventoryDatabase(NativeDatabase.memory());
      addTearDown(() async {
        await sourceDb.close();
        await targetDb.close();
      });

      var seq = 100;
      final engine = InventoryEngine(
        sourceDb,
        clock: () => fixedNow,
        generateId: () =>
            '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}',
      );

      final root = await engine.ensurePermanentRoot();
      final room = await engine.createNode(
        name: 'Bureau',
        type: NodeType.location,
        parentId: root.id,
      );
      final lamp = await engine.createNode(
        name: 'Lampe',
        type: NodeType.item,
        parentId: room.id,
        quantity: 1,
        valuation: const FinancialValuation(2500),
        barcodeRef: '0123456789012',
        purchaseDate: '2024-06-01',
        purchasePriceCents: 1999,
        purchasePlace: 'Quincaillerie',
      );

      await sourceDb.customStatement(
        "INSERT OR REPLACE INTO app_preferences (key, value) "
        "VALUES ('show_advanced_by_default', '1')",
      );
      await sourceDb.customStatement(
        "INSERT OR REPLACE INTO app_preferences (key, value) "
        "VALUES ('keep_me', 'yes')",
      );

      final exporter = BackupExporter(
        sourceDb,
        clock: () => fixedNow,
        temporaryDirectory: () async => temp,
      );
      final bytes = await exporter.buildFileBytes();
      final decoded = BackupCodec.decodeAndVerify(bytes);
      final payload =
          jsonDecode(utf8.decode(decoded.jsonUtf8)) as Map<String, dynamic>;

      expect(payload['categories'], isEmpty);
      expect(payload['node_categories'], isEmpty);
      final lampJson = (payload['nodes'] as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((n) => n['name'] == 'Lampe');
      expect(lampJson['description'], isNull);
      expect(lampJson['show_advanced'], isFalse);
      expect(lampJson['barcode_ref'], '0123456789012');
      expect(lampJson['purchase_date'], '2024-06-01');
      expect(lampJson['purchase_price_cents'], 1999);
      expect(lampJson['purchase_place'], 'Quincaillerie');

      final prefs = (payload['app_preferences'] as List)
          .cast<Map<String, dynamic>>();
      expect(
        prefs.any((p) => p['key'] == 'show_advanced_by_default'),
        isFalse,
      );
      expect(
        prefs.any((p) => p['key'] == 'keep_me' && p['value'] == 'yes'),
        isTrue,
      );

      final snapshot = BackupPayload.decodeBytes(bytes);
      final legacyNodes = [
        for (final node in snapshot.nodes)
          {
            ...node,
            'description': 'ignored-legacy',
            'show_advanced': true,
          },
      ];
      final legacy = BackupSnapshot(
        inventory: snapshot.inventory,
        nodes: legacyNodes,
        categories: [
          {
            'id': '00000000-0000-4000-8000-000000000099',
            'inventory_id': snapshot.inventory['id']! as String,
            'name': 'Ancienne',
            'created_at': fixedNow.toIso8601String(),
            'updated_at': fixedNow.toIso8601String(),
          },
        ],
        nodeCategories: const [],
        stockMovements: snapshot.stockMovements,
        purchaseEvents: snapshot.purchaseEvents,
        appPreferences: [
          ...snapshot.appPreferences,
          {'key': 'show_advanced_by_default', 'value': '1'},
        ],
        documents: snapshot.documents,
        documentLinks: snapshot.documentLinks,
        mediaFiles: snapshot.mediaFiles,
      );
      final legacyBytes = BackupCodec.encodeFile(
        legacy,
        createdAtUtc: fixedNow,
      );

      final targetEngine = InventoryEngine(
        targetDb,
        clock: () => fixedNow,
        generateId: () =>
            '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}',
      );
      await targetEngine.ensurePermanentRoot();
      await targetEngine.createNode(
        name: 'Ancien',
        type: NodeType.location,
        parentId: PermanentRoots.goodsId,
      );

      final restorer = BackupRestorer(
        targetDb,
        temporaryDirectory: () async =>
            Directory(p.join(temp.path, 'restore'))..createSync(),
      );
      final prepared = await restorer.prepare(legacyBytes);
      expect(prepared.summary.nodeCount, greaterThanOrEqualTo(3));
      await restorer.apply(prepared.snapshot);
      await restorer.acknowledgeJournal();

      final restored = await targetDb.select(targetDb.nodes).get();
      final restoredLamp = restored.singleWhere((n) => n.name == 'Lampe');
      expect(restoredLamp.id, lamp.id);
      expect(restoredLamp.barcodeRef, '0123456789012');
      expect(restoredLamp.purchaseDate, '2024-06-01');
      expect(restoredLamp.purchasePriceCents, 1999);
      expect(restoredLamp.purchasePlace, 'Quincaillerie');
      expect(restoredLamp.financialValueCents, 2500);

      final cols =
          await targetDb.customSelect('PRAGMA table_info(nodes)').get();
      expect(
        cols.any((r) => r.read<String>('name') == 'show_advanced'),
        isFalse,
      );
      expect(
        cols.any((r) => r.read<String>('name') == 'description'),
        isFalse,
      );

      final restoredPrefs =
          await targetDb.select(targetDb.appPreferences).get();
      expect(
        restoredPrefs.any((p) => p.key == 'show_advanced_by_default'),
        isFalse,
      );
      expect(
        restoredPrefs.any((p) => p.key == 'keep_me' && p.value == 'yes'),
        isTrue,
      );

      final tables = await targetDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type='table'",
          )
          .get();
      final tableNames = tables.map((r) => r.read<String>('name')).toSet();
      expect(tableNames.contains('categories'), isFalse);
      expect(tableNames.contains('node_categories'), isFalse);
    },
  );
}
