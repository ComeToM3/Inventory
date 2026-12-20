import 'package:drift/drift.dart';

import '../database/inventory_database.dart';
import 'backup_contract.dart';
import 'backup_media.dart';

/// Shared insert/delete helpers for candidate validation and active replacement.
abstract final class BackupDataWriter {
  static Future<void> clearBusinessData(InventoryDatabase database) async {
    await database.delete(database.reminders).go();
    await database.delete(database.inventoryActions).go();
    await database.delete(database.documentLinks).go();
    await database.delete(database.acquisitionFieldStates).go();
    await database.delete(database.acquisitionLines).go();
    await database.delete(database.acquisitions).go();
    await database.delete(database.documents).go();
    await database.delete(database.stockMovements).go();
    await database.delete(database.purchaseEvents).go();
    // Delete nodes child-before-parent to satisfy ON DELETE RESTRICT parents.
    final nodes = await database.select(database.nodes).get();
    final rows = [
      for (final node in nodes)
        {
          'id': node.id,
          'parent_id': node.parentId,
          'host_node_id': node.hostNodeId,
        },
    ];
    for (final id in parentBeforeChildOrder(rows).reversed) {
      await (database.delete(
        database.nodes,
      )..where((row) => row.id.equals(id))).go();
    }
    await database.delete(database.inventories).go();
    await database.delete(database.appPreferences).go();
  }

  static Future<void> insertSnapshot(
    InventoryDatabase database,
    BackupSnapshot snapshot,
  ) async {
    final inventory = snapshot.inventory;
    await database
        .into(database.inventories)
        .insert(
          InventoriesCompanion.insert(
            id: inventory['id']! as String,
            singletonKey: Value(inventory['singleton_key']! as int),
            createdAt: inventory['created_at']! as String,
            updatedAt: inventory['updated_at']! as String,
          ),
        );

    // Historical categories in backups are ignored (tables removed V3-ARCH-04).

    for (final nodeId in parentBeforeChildOrder(snapshot.nodes)) {
      final node = snapshot.nodes.firstWhere((row) => row['id'] == nodeId);
      await database
          .into(database.nodes)
          .insert(
            NodesCompanion.insert(
              id: node['id']! as String,
              inventoryId: node['inventory_id']! as String,
              parentId: Value(node['parent_id'] as String?),
              space: Value(_stringOr(node['space'], 'goods')),
              name: node['name']! as String,
              nodeType: node['node_type']! as String,
              quantity: Value(node['quantity'] as int?),
              condition: Value(node['condition'] as String?),
              valueMode: Value(node['value_mode'] as String?),
              financialValueCents: Value(node['financial_value_cents'] as int?),
              sentimentalValue: Value(node['sentimental_value'] as int?),
              stockUnit: Value(node['stock_unit'] as String?),
              stockReference: Value(node['stock_reference'] as int?),
              desiredQuantity: Value(node['desired_quantity'] as int?),
              targetPriceCents: Value(node['target_price_cents'] as int?),
              siblingOrder: Value((node['sibling_order'] as int?) ?? 0),
              barcodeRef: Value(node['barcode_ref'] as String?),
              purchaseDate: Value(node['purchase_date'] as String?),
              purchasePriceCents: Value(node['purchase_price_cents'] as int?),
              purchasePlace: Value(node['purchase_place'] as String?),
              objective: Value(_stringOr(node['objective'], 'none')),
              photoRelPath: Value(node['photo_rel_path'] as String?),
              iconKey: Value(node['icon_key'] as String?),
              status: Value(_stringOr(node['status'], 'active')),
              withdrawalReason: Value(node['withdrawal_reason'] as String?),
              withdrawnAt: Value(node['withdrawn_at'] as String?),
              awaitingSheetConsultation: Value(
                _boolOr(node['awaiting_sheet_consultation'], false),
              ),
              hostNodeId: Value(node['host_node_id'] as String?),
              createdAt: node['created_at']! as String,
              updatedAt: node['updated_at']! as String,
            ),
          );
    }

    for (final row in snapshot.stockMovements) {
      await database
          .into(database.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              id: row['id']! as String,
              inventoryId: row['inventory_id']! as String,
              nodeId: row['node_id']! as String,
              movementType: row['movement_type']! as String,
              deltaQuarters: row['delta_quarters']! as int,
              balanceAfterQuarters: row['balance_after_quarters']! as int,
              unit: row['unit']! as String,
              createdAt: row['created_at']! as String,
            ),
          );
    }

    for (final row in snapshot.purchaseEvents) {
      await database
          .into(database.purchaseEvents)
          .insert(
            PurchaseEventsCompanion.insert(
              id: row['id']! as String,
              inventoryId: row['inventory_id']! as String,
              needNodeId: row['need_node_id']! as String,
              eventType: row['event_type']! as String,
              quantity: row['quantity']! as int,
              targetPriceCents: Value(row['target_price_cents'] as int?),
              paidPriceCents: Value(row['paid_price_cents'] as int?),
              destinationSpace: Value(row['destination_space'] as String?),
              destinationNodeId: Value(row['destination_node_id'] as String?),
              destinationParentId:
                  Value(row['destination_parent_id'] as String?),
              createdAt: row['created_at']! as String,
            ),
          );
    }

    for (final row in snapshot.appPreferences) {
      final key = row['key']! as String;
      if (key == 'show_advanced_by_default') continue;
      await database
          .into(database.appPreferences)
          .insert(
            AppPreferencesCompanion.insert(
              key: key,
              value: row['value']! as String,
            ),
          );
    }

    for (final row in snapshot.documents) {
      BackupMedia.assertSafeRelPath(row['rel_path']! as String);
      await _insertRow(database, 'documents', backupDocumentColumns, row);
    }
    // Duplicate signals are restored once every acquisition exists.
    for (final row in snapshot.acquisitions) {
      await _insertRow(database, 'acquisitions', backupAcquisitionColumns, {
        ...row,
        'duplicate_of_id': null,
      });
    }
    for (final row in snapshot.acquisitions) {
      final duplicateOf = row['duplicate_of_id'];
      if (duplicateOf == null) continue;
      await database.customStatement(
        'UPDATE acquisitions SET duplicate_of_id = ? WHERE id = ?',
        [duplicateOf, row['id']],
      );
    }
    for (final row in snapshot.acquisitionLines) {
      await _insertRow(
        database,
        'acquisition_lines',
        backupAcquisitionLineColumns,
        row,
      );
    }
    for (final row in snapshot.acquisitionFieldStates) {
      await _insertRow(
        database,
        'acquisition_field_states',
        backupAcquisitionFieldStateColumns,
        row,
      );
    }
    for (final row in snapshot.documentLinks) {
      await _insertRow(
        database,
        'document_links',
        backupDocumentLinkColumns,
        row,
      );
    }

    for (final row in snapshot.actions) {
      final notesRaw = row['notes'];
      final notes = notesRaw is String && notesRaw.trim().isNotEmpty
          ? notesRaw
          : null;
      await database
          .into(database.inventoryActions)
          .insert(
            InventoryActionsCompanion.insert(
              id: row['id']! as String,
              inventoryId: row['inventory_id']! as String,
              targetNodeId: row['target_node_id']! as String,
              title: row['title']! as String,
              origin: row['origin']! as String,
              notes: Value(notes),
              awaitingSheetConsultation: Value(
                _boolOr(row['awaiting_sheet_consultation'], false),
              ),
              createdAt: row['created_at']! as String,
              updatedAt: row['updated_at']! as String,
            ),
          );
    }

    for (final row in snapshot.reminders) {
      final enabledRaw = row['enabled'];
      final enabled = enabledRaw is bool
          ? enabledRaw
          : enabledRaw == 1 || enabledRaw == '1' || enabledRaw == true;
      await database
          .into(database.reminders)
          .insert(
            RemindersCompanion.insert(
              id: row['id']! as String,
              inventoryId: row['inventory_id']! as String,
              nodeId: Value(row['node_id'] as String?),
              actionId: Value(row['action_id'] as String?),
              intervalDays: row['interval_days']! as int,
              enabled: enabled,
              anchorAt: row['anchor_at']! as String,
              snoozeUntil: Value(row['snooze_until'] as String?),
              acknowledgedOccurrenceAt: Value(
                row['acknowledged_occurrence_at'] as String?,
              ),
              reminderHour: Value((row['reminder_hour'] as int?) ?? 8),
              reminderMinute: Value((row['reminder_minute'] as int?) ?? 0),
              createdAt: row['created_at']! as String,
              updatedAt: row['updated_at']! as String,
            ),
          );
    }
  }

  /// Insertion order where a node follows its parent and its host good.
  static List<String> parentBeforeChildOrder(List<Map<String, Object?>> nodes) {
    final byId = {
      for (final node in nodes) node['id']! as String: node,
    };
    final remaining = byId.keys.toSet();
    final ordered = <String>[];
    while (remaining.isNotEmpty) {
      final ready =
          remaining.where((id) {
            final parentId = byId[id]!['parent_id'];
            final hostId = byId[id]!['host_node_id'];
            return (parentId == null || !remaining.contains(parentId)) &&
                (hostId == null || !remaining.contains(hostId));
          }).toList()
            ..sort();
      if (ready.isEmpty) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      ordered.addAll(ready);
      remaining.removeAll(ready);
    }
    return ordered;
  }

  /// Columns of the data 11 tables carry plain SQL values (text, integer,
  /// null) under their SQL names.
  static Future<void> _insertRow(
    InventoryDatabase database,
    String table,
    List<String> columns,
    Map<String, Object?> row,
  ) {
    return database.customStatement(
      'INSERT INTO $table (${columns.join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final column in columns) row[column]],
    );
  }

  static String _stringOr(Object? value, String fallback) =>
      value is String && value.isNotEmpty ? value : fallback;

  static bool _boolOr(Object? value, bool fallback) {
    if (value is bool) return value;
    if (value == 1 || value == '1') return true;
    if (value == 0 || value == '0') return false;
    return fallback;
  }
}
