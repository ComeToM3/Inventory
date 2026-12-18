/// Builds a blank Inventory DB: permanent Inventaire roots only, no demo data.
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

import '../test/helpers/qualification_output.dart';

void main() {
  test('prepare blank inventory sqlite with permanent roots only', () async {
    final out = qualificationOutputFile(
      'docs/rapport-v4/_v4-16/inventory-blank-roots.sqlite',
    );
    if (out.existsSync()) out.deleteSync();

    final database = InventoryDatabase(NativeDatabase(out));
    addTearDown(database.close);
    final engine = InventoryEngine(database);

    for (final space in InventorySpace.values) {
      await engine.ensurePermanentRoot(space: space);
    }

    final actions = await engine.listActions();
    final reminders = await engine.listReminders();
    expect(actions, isEmpty);
    expect(reminders, isEmpty);

    final rows = await database.customSelect('SELECT space, name, parent_id FROM nodes').get();
    expect(rows.length, InventorySpace.values.length);
    for (final row in rows) {
      expect(row.read<String>('name'), PermanentRoots.defaultName);
      expect(row.read<String?>('parent_id'), isNull);
    }

    // ignore: avoid_print
    print('BLANK_OK path=${out.path} roots=${rows.length}');
  });
}
