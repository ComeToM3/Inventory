import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:path/path.dart' as p;

void main() {
  final fixedNow = DateTime.utc(2026, 12, 4, 19);

  test('export/restore du schéma courant conserve ids et relations', () async {
    final temp = Directory.systemTemp.createTempSync('inventory_c2_bk_');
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
      name: 'Cuisine',
      type: NodeType.location,
      parentId: root.id,
    );
    final item = await engine.createNode(
      name: 'Tasse',
      type: NodeType.item,
      parentId: room.id,
      quantity: 2,
      valuation: const FinancialValuation(500),
      barcodeRef: '123',
      purchasePlace: 'Magasin',
    );

    expect(
      (await sourceDb.customSelect('PRAGMA foreign_key_check').get()),
      isEmpty,
    );

    final exporter = BackupExporter(
      sourceDb,
      clock: () => fixedNow,
      temporaryDirectory: () async => temp,
    );
    final bytes = await exporter.buildFileBytes();

    final targetEngine = InventoryEngine(
      targetDb,
      clock: () => fixedNow,
      generateId: () =>
          '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}',
    );
    await targetEngine.ensurePermanentRoot();

    final restorer = BackupRestorer(
      targetDb,
      temporaryDirectory: () async =>
          Directory(p.join(temp.path, 'restore'))..createSync(),
    );
    final prepared = await restorer.prepare(bytes);
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final restored = await targetDb.select(targetDb.nodes).get();
    final restoredItem = restored.singleWhere((n) => n.name == 'Tasse');
    expect(restoredItem.id, item.id);
    expect(restoredItem.parentId, room.id);
    expect(restoredItem.barcodeRef, '123');
    expect(restoredItem.purchasePlace, 'Magasin');
    expect(restoredItem.financialValueCents, 500);
    expect(restored.any((n) => n.id == PermanentRoots.goodsId), isTrue);
    expect(
      await targetDb.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });
}
