/// One-shot: export a pulled device `inventory.sqlite` to a verified `.invbackup`
/// via [BackupExporter] (same mechanism as Settings → Sauvegarder).
///
/// Usage:
///   flutter test tool/export_device_sqlite_invbackup_test.dart
///
/// Expects env-like paths via constants below (edited by the prep script).
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_codec.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:inventory/core/domain/inventory_engine.dart';

void main() {
  test('export pulled Motorola sqlite to verified invbackup', () async {
    // Paths written by the prep shell (avoids flutter-test env stripping).
    final pathsFile = File('tool/_export_paths.txt');
    expect(pathsFile.existsSync(), isTrue, reason: 'tool/_export_paths.txt');
    final lines = pathsFile
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    expect(lines.length, greaterThanOrEqualTo(2));
    final dbFile = File(lines[0]);
    expect(dbFile.existsSync(), isTrue);
    final outFile = File(lines[1]);
    outFile.parent.createSync(recursive: true);

    final database = InventoryDatabase(NativeDatabase(dbFile));
    addTearDown(database.close);
    final engine = InventoryEngine(database);

    final exporter = BackupExporter(
      database,
      temporaryDirectory: () async => outFile.parent,
    );
    final bytes = await exporter.buildFileBytes();
    BackupCodec.decodeAndVerify(bytes);
    await outFile.writeAsBytes(bytes, flush: true);

    final actions = await engine.listActions();
    final reminders = await engine.listReminders();
    final nodeRows = await database.customSelect(
      'SELECT space, COUNT(*) AS c FROM nodes WHERE status = ? GROUP BY space',
      variables: [Variable.withString('active')],
    ).get();
    final bySpace = {
      for (final row in nodeRows) row.read<String>('space'): row.read<int>('c'),
    };

    // ignore: avoid_print
    print(
      'EXPORT_OK path=${outFile.path} bytes=${bytes.length} '
      'nodes=$bySpace '
      'actions=${actions.length} reminders=${reminders.length}',
    );
  });
}
