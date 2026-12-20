import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_codec.dart';
import 'package:inventory/core/backup/backup_contract.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:path/path.dart' as p;

import '../../helpers/engine_fixtures.dart';

/// V4-07: schema 7 round-trip — actions (notes), reminders (anchor/snooze/off).
void main() {
  final fixedNow = DateTime(2026, 12, 6, 15, 0);

  test('sauvegarde schéma 7 restaure notes, snooze et rappel désactivé', () async {
    final temp = Directory.systemTemp.createTempSync('inventory_v4_bk_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final sourceDb = InventoryDatabase(NativeDatabase.memory());
    final targetDb = InventoryDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await sourceDb.close();
      await targetDb.close();
    });

    var seq = 400;
    String nextId() =>
        '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}';

    var now = fixedNow;
    final source = InventoryEngine(
      sourceDb,
      clock: () => now,
      generateId: nextId,
    );
    final root = await source.goodsRoot();
    final room = await source.createNode(
      name: 'Cuisine',
      type: NodeType.location,
      parentId: root.id,
    );
    final item = await source.createNode(
      name: 'Cafetière',
      type: NodeType.item,
      parentId: room.id,
      objective: ItemObjective.repair,
    );
    final repair = (await source.listActionsForTarget(item.id)).single;
    final manual = await source.createAction(
      targetNodeId: item.id,
      title: 'Détartrer',
      notes: 'Vinaigre blanc + cycle à vide.',
    );
    final active = await source.configureActionReminder(
      manual.id,
      intervalDays: 30,
      enabled: true,
    );
    await source.snoozeReminder(active.id, snoozeMinutes: 30);
    final paused = await source.configureActionReminder(
      repair.id,
      intervalDays: 14,
      enabled: false,
    );

    final exporter = BackupExporter(
      sourceDb,
      clock: () => fixedNow.toUtc(),
      temporaryDirectory: () async => temp,
    );
    final bytes = await exporter.buildFileBytes();
    final decoded = BackupCodec.decodeAndVerify(bytes);
    expect(decoded.header.dataSchemaVersion, backupDataSchemaVersion);
    expect(backupDataSchemaVersion, 11);

    final target = InventoryEngine(
      targetDb,
      clock: () => now,
      generateId: nextId,
    );
    await target.goodsRoot();

    final restorer = BackupRestorer(
      targetDb,
      temporaryDirectory: () async =>
          Directory(p.join(temp.path, 'restore'))..createSync(),
    );
    final prepared = await restorer.prepare(bytes);
    expect(prepared.snapshot.actions, hasLength(2));
    expect(prepared.snapshot.reminders, hasLength(2));
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final restoredManual =
        (await target.listActionsForTarget(item.id)).firstWhere(
      (a) => a.id == manual.id,
    );
    expect(restoredManual.notes, 'Vinaigre blanc + cycle à vide.');
    expect(restoredManual.origin, ActionOrigin.manual);

    final restoredActive = await target.getReminderForAction(manual.id);
    expect(restoredActive?.id, active.id);
    expect(restoredActive?.intervalDays, 30);
    expect(restoredActive?.enabled, isTrue);
    expect(restoredActive?.snoozeUntil, isNotNull);
    expect(restoredActive?.anchorAt, isNotNull);

    final restoredPaused = await target.getReminderForAction(repair.id);
    expect(restoredPaused?.id, paused.id);
    expect(restoredPaused?.enabled, isFalse);
    expect(restoredPaused?.intervalDays, 14);

    // Compatibility: older schema shape without notes still accepted on decode
    // path is covered by schema min…current in codec; here export is current.
    expect(await target.listReminders(), hasLength(2));
  });
}
