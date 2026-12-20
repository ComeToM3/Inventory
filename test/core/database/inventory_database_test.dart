import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';

void main() {
  test('conserve la valeur après deux fermetures et réouvertures', () async {
    final directory = await Directory.systemTemp.createTemp(
      'inventory_db_',
    );
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    InventoryDatabase? database;

    try {
      database = InventoryDatabase(NativeDatabase(File(path)));
      await database.saveVerificationValue('kept');
      await database.close();
      database = InventoryDatabase(NativeDatabase(File(path)));
      expect(await database.readVerificationValue(), 'kept');
      await database.close();
      database = InventoryDatabase(NativeDatabase(File(path)));
      expect(await database.readVerificationValue(), 'kept');
    } finally {
      await database?.close();
      await _removeDatabase(path, directory);
    }
  });

  test('schéma courant sans structures obsolètes', () async {
    final directory = await Directory.systemTemp.createTemp(
      'inventory_schema_',
    );
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    InventoryDatabase? database;

    try {
      database = InventoryDatabase(NativeDatabase(File(path)));
      final version = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 26);

      final columns =
          await database.customSelect('PRAGMA table_info(nodes)').get();
      final names = columns.map((row) => row.read<String>('name')).toSet();
      expect(names.contains('show_advanced'), isFalse);
      expect(names.contains('description'), isFalse);
      expect(names.contains('unit_cost_cents'), isFalse);
      expect(names.contains('barcode_ref'), isTrue);
      expect(names.contains('purchase_date'), isTrue);
      expect(names.contains('stock_unit'), isTrue);
      expect(names.contains('condition'), isTrue);
      expect(names.contains('icon_key'), isTrue);

      final tables = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table'",
          )
          .get();
      final tableNames = tables.map((row) => row.read<String>('name')).toSet();
      expect(tableNames.contains('categories'), isFalse);
      expect(tableNames.contains('node_categories'), isFalse);
      expect(tableNames.contains('node_documents'), isFalse);
      expect(tableNames.contains('documents'), isTrue);
      expect(tableNames.contains('document_links'), isTrue);
      expect(tableNames.contains('acquisitions'), isTrue);
      expect(tableNames.contains('stock_movements'), isTrue);
      expect(tableNames.contains('actions'), isTrue);

      expect(
        (await database.customSelect('PRAGMA integrity_check').getSingle())
            .read<String>('integrity_check'),
        'ok',
      );
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      expect(await database.select(database.inventories).get(), hasLength(1));
    } finally {
      await database?.close();
      await _removeDatabase(path, directory);
    }
  });

  test('applique les relations et contraintes SQLite du modèle', () async {
    final directory = await Directory.systemTemp.createTemp(
      'inventory_constraints_',
    );
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    InventoryDatabase? database;

    try {
      database = InventoryDatabase(NativeDatabase(File(path)));
      final inventory = await database.select(database.inventories).getSingle();

      await _insertNode(
        database,
        inventoryId: inventory.id,
        id: 'root',
        type: 'location',
        parentId: null,
        quantity: 0,
        clearQuantity: true,
      );
      await _insertNode(
        database,
        inventoryId: inventory.id,
        id: 'child',
        type: 'item',
        parentId: 'root',
        quantity: 1,
        financialValueCents: 100,
      );

      expect(
        () => database!.into(database.nodes).insert(
              NodesCompanion.insert(
                id: 'orphan',
                inventoryId: inventory.id,
                parentId: const Value('missing'),
                name: 'Orphan',
                nodeType: 'item',
                quantity: const Value(1),
                valueMode: const Value('financial'),
                financialValueCents: const Value(0),
                createdAt: DateTime.now().toUtc().toIso8601String(),
                updatedAt: DateTime.now().toUtc().toIso8601String(),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      await database?.close();
      await _removeDatabase(path, directory);
    }
  });

  test('upgrade depuis un ancien schéma recrée une base propre', () async {
    final directory = await Directory.systemTemp.createTemp(
      'inventory_recreate_',
    );
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    InventoryDatabase? database;

    try {
      database = InventoryDatabase(
        NativeDatabase(
          File(path),
          setup: (raw) {
            raw.execute('''
CREATE TABLE inventories (
  id TEXT NOT NULL PRIMARY KEY,
  name TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)
''');
            raw.execute('''
CREATE TABLE nodes (
  id TEXT NOT NULL PRIMARY KEY,
  inventory_id TEXT NOT NULL,
  parent_id TEXT NULL,
  name TEXT NOT NULL,
  node_type TEXT NOT NULL,
  quantity INTEGER NULL,
  description TEXT NULL,
  show_advanced INTEGER NOT NULL DEFAULT 0,
  unit_cost_cents INTEGER NULL,
  status TEXT NOT NULL DEFAULT 'active',
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
)
''');
            raw.execute(
              "INSERT INTO inventories (id, name, created_at, updated_at) "
              "VALUES ('old', 'Ancien', '2024-01-01T00:00:00.000Z', "
              "'2024-01-01T00:00:00.000Z')",
            );
            raw.execute(
              "INSERT INTO nodes (id, inventory_id, parent_id, name, "
              "node_type, quantity, description, show_advanced, "
              "unit_cost_cents, status, created_at, updated_at) VALUES "
              "('n1', 'old', NULL, 'Legacy', 'item', 1, 'x', 1, 50, "
              "'active', '2024-01-01T00:00:00.000Z', "
              "'2024-01-01T00:00:00.000Z')",
            );
            raw.execute('PRAGMA user_version = 15');
          },
        ),
      );

      expect(
        (await database.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        26,
      );
      expect(await database.select(database.nodes).get(), isEmpty);
      expect(await database.select(database.inventories).get(), hasLength(1));

      final columns =
          await database.customSelect('PRAGMA table_info(nodes)').get();
      final names = columns.map((row) => row.read<String>('name')).toSet();
      expect(names.contains('show_advanced'), isFalse);
      expect(names.contains('description'), isFalse);
      expect(names.contains('unit_cost_cents'), isFalse);
      expect(
        await database.customSelect('PRAGMA foreign_key_check').get(),
        isEmpty,
      );
      expect(
        (await database.customSelect('PRAGMA integrity_check').getSingle())
            .read<String>('integrity_check'),
        'ok',
      );
    } finally {
      await database?.close();
      await _removeDatabase(path, directory);
    }
  });
}

Future<void> _insertNode(
  InventoryDatabase database, {
  required String inventoryId,
  required String id,
  required String type,
  String? parentId,
  int quantity = 1,
  bool clearQuantity = false,
  String valueMode = 'financial',
  int financialValueCents = 0,
}) {
  final isLocation = type == 'location';
  final now = DateTime.now().toUtc().toIso8601String();
  return database.into(database.nodes).insert(
        NodesCompanion.insert(
          id: id,
          inventoryId: inventoryId,
          parentId: Value(parentId),
          name: id,
          nodeType: type,
          quantity: clearQuantity || isLocation
              ? const Value(null)
              : Value(quantity),
          valueMode: isLocation ? const Value(null) : Value(valueMode),
          financialValueCents:
              isLocation ? const Value(null) : Value(financialValueCents),
          createdAt: now,
          updatedAt: now,
        ),
      );
}

Future<void> _removeDatabase(String path, Directory directory) async {
  final file = File(path);
  if (await file.exists()) {
    await file.delete();
  }
  if (await directory.exists()) {
    await directory.delete(recursive: true);
  }
}
