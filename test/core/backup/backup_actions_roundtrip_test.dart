import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_contract.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:path/path.dart' as p;
import '../../helpers/engine_fixtures.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 3, 5, 15);

  test('sauvegarde schéma 6 conserve actions et rappels', () async {
    final temp = Directory.systemTemp.createTempSync('inventory_actions_bk_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final sourceDb = InventoryDatabase(NativeDatabase.memory());
    final targetDb = InventoryDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await sourceDb.close();
      await targetDb.close();
    });

    var seq = 200;
    String nextId() =>
        '00000000-0000-4000-8000-${(seq++).toString().padLeft(12, '0')}';

    final source = InventoryEngine(
      sourceDb,
      clock: () => fixedNow,
      generateId: nextId,
    );
    final root = await source.goodsRoot();
    final room = await source.createNode(
      name: 'Salon',
      type: NodeType.location,
      parentId: root.id,
    );
    final item = await source.createNode(
      name: 'Guitare',
      type: NodeType.item,
      parentId: room.id,
      objective: ItemObjective.sell,
    );
    final objectiveAction =
        (await source.listActionsForTarget(item.id)).single;
    await source.renameAction(objectiveAction.id, 'Mettre en vente');
    final manual = await source.createAction(
      targetNodeId: item.id,
      title: 'Vendre',
    );
    await source.deleteAction(objectiveAction.id);
    final actionReminder = await source.configureActionReminder(manual.id);

    // Objective remains without corresponding origin action (manual delete).
    expect((await source.getNode(item.id)).objective, ItemObjective.sell);
    expect(
      (await source.listActionsForTarget(item.id))
          .map((a) => (a.id, a.title, a.origin)),
      [(manual.id, 'Vendre', ActionOrigin.manual)],
    );

    final exporter = BackupExporter(
      sourceDb,
      clock: () => fixedNow,
      temporaryDirectory: () async => temp,
    );
    final bytes = await exporter.buildFileBytes();

    final target = InventoryEngine(
      targetDb,
      clock: () => fixedNow,
      generateId: nextId,
    );
    await target.goodsRoot();

    final restorer = BackupRestorer(
      targetDb,
      temporaryDirectory: () async =>
          Directory(p.join(temp.path, 'restore'))..createSync(),
    );
    final prepared = await restorer.prepare(bytes);
    expect(prepared.snapshot.actions, hasLength(1));
    expect(prepared.snapshot.reminders, hasLength(1));
    expect(backupDataSchemaVersion, greaterThanOrEqualTo(6));
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final restoredItem = await target.getNode(item.id);
    expect(restoredItem.objective, ItemObjective.sell);
    final restoredActions = await target.listActionsForTarget(item.id);
    expect(restoredActions, hasLength(1));
    expect(restoredActions.single.id, manual.id);
    expect(restoredActions.single.title, 'Vendre');
    expect(restoredActions.single.origin, ActionOrigin.manual);

    expect(await target.getReminderForNode(item.id), isNull);
    final restoredActionReminder =
        await target.getReminderForAction(manual.id);
    expect(restoredActionReminder?.id, actionReminder.id);
  });
}
