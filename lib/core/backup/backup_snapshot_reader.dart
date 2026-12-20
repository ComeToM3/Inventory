import 'dart:io';

import 'package:drift/drift.dart';

import '../database/inventory_database.dart';
import 'backup_contract.dart';
import 'backup_media.dart';

/// Reads a transactionally consistent business snapshot for export.
class BackupSnapshotReader {
  BackupSnapshotReader(this._db, {this.mediaRoot});

  final InventoryDatabase _db;

  /// Media root of the profile being read. Defaults to the active profile.
  final Directory? mediaRoot;

  /// Reads SQLite business data. Media bytes are resolved only via
  /// [readWithMediaFiles] (export path).
  Future<BackupSnapshot> read() async {
    final packed = await _readRows();
    return packed.snapshot;
  }

  /// Snapshot plus open media files for progressive encode.
  Future<
    ({
      BackupSnapshot snapshot,
      List<({BackupMediaManifestEntry entry, File file})> media,
    })
  >
  readWithMediaFiles() async {
    final packed = await _readRows();
    final media = await BackupMedia.collectReferenced(
      photoRelPaths: [
        for (final node in packed.snapshot.nodes)
          node['photo_rel_path'] as String?,
      ],
      documentRelPaths: [
        for (final doc in packed.snapshot.documents) doc['rel_path']! as String,
      ],
      root: mediaRoot,
    );
    final snapshot = packed.snapshot.withMediaFiles([
      for (final item in media) item.entry,
    ]);
    return (snapshot: snapshot, media: media);
  }

  Future<
    ({
      BackupSnapshot snapshot,
      List<({BackupMediaManifestEntry entry, File file})> media,
    })
  >
  _readRows() async {
    try {
      final rows = await _db.transaction(() async {
        final inventory = await _db.select(_db.inventories).getSingleOrNull();
        if (inventory == null) {
          throw const BackupException(BackupErrorCode.snapshotFailed);
        }

        final nodes = await (_db.select(
          _db.nodes,
        )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
        final stockMovements =
            await (_db.select(_db.stockMovements)..orderBy([
                  (row) => OrderingTerm.asc(row.createdAt),
                  (row) => OrderingTerm.asc(row.id),
                ]))
                .get();
        final purchaseEvents =
            await (_db.select(_db.purchaseEvents)..orderBy([
                  (row) => OrderingTerm.asc(row.createdAt),
                  (row) => OrderingTerm.asc(row.id),
                ]))
                .get();
        final preferences = await (_db.select(
          _db.appPreferences,
        )..orderBy([(row) => OrderingTerm.asc(row.key)])).get();
        Future<List<Map<String, Object?>>> plainRows(
          String table,
          List<String> columns,
        ) async => [
          for (final row
              in await _db
                  .customSelect(
                    'SELECT ${columns.join(', ')} FROM $table ORDER BY id',
                  )
                  .get())
            Map<String, Object?>.of(row.data),
        ];
        final documents = await plainRows('documents', backupDocumentColumns);
        final documentLinks = await plainRows(
          'document_links',
          backupDocumentLinkColumns,
        );
        final acquisitions = await plainRows(
          'acquisitions',
          backupAcquisitionColumns,
        );
        final acquisitionLines = await plainRows(
          'acquisition_lines',
          backupAcquisitionLineColumns,
        );
        final acquisitionFieldStates = await plainRows(
          'acquisition_field_states',
          backupAcquisitionFieldStateColumns,
        );
        final actions = await (_db.select(
          _db.inventoryActions,
        )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();
        final reminders = await (_db.select(
          _db.reminders,
        )..orderBy([(row) => OrderingTerm.asc(row.id)])).get();

        if (nodes.length > backupMaxNodes) {
          throw const BackupException(BackupErrorCode.limitExceeded);
        }

        return (
          inventory: inventory,
          nodes: nodes,
          stockMovements: stockMovements,
          purchaseEvents: purchaseEvents,
          preferences: preferences,
          documents: documents,
          documentLinks: documentLinks,
          acquisitions: acquisitions,
          acquisitionLines: acquisitionLines,
          acquisitionFieldStates: acquisitionFieldStates,
          actions: actions,
          reminders: reminders,
        );
      });

      final snapshot = BackupSnapshot(
        inventory: {
          'id': rows.inventory.id,
          'singleton_key': rows.inventory.singletonKey,
          'created_at': rows.inventory.createdAt,
          'updated_at': rows.inventory.updatedAt,
        },
        nodes: [
          for (final node in rows.nodes)
            {
              'id': node.id,
              'inventory_id': node.inventoryId,
              'parent_id': node.parentId,
              'space': node.space,
              'name': node.name,
              'node_type': node.nodeType,
              'quantity': node.quantity,
              // Historical backup shape (schema données ≥ 3); not persisted.
              'description': null,
              'condition': node.condition,
              'value_mode': node.valueMode,
              'financial_value_cents': node.financialValueCents,
              'sentimental_value': node.sentimentalValue,
              'stock_unit': node.stockUnit,
              'unit_cost_cents': null,
              'stock_reference': node.stockReference,
              'desired_quantity': node.desiredQuantity,
              'target_price_cents': node.targetPriceCents,
              'sibling_order': node.siblingOrder,
              // Obsolete flag kept as false for schema-4 JSON compatibility.
              'show_advanced': false,
              'barcode_ref': node.barcodeRef,
              'purchase_date': node.purchaseDate,
              'purchase_price_cents': node.purchasePriceCents,
              'purchase_place': node.purchasePlace,
              'objective': node.objective,
              'photo_rel_path': node.photoRelPath,
              'icon_key': node.iconKey,
              'status': node.status,
              'withdrawal_reason': node.withdrawalReason,
              'withdrawn_at': node.withdrawnAt,
              'created_at': node.createdAt,
              'updated_at': node.updatedAt,
              'awaiting_sheet_consultation': node.awaitingSheetConsultation,
              'host_node_id': node.hostNodeId,
            },
        ],
        // Categories removed from live schema (V3-ARCH-04); keep empty arrays
        // so historical backup JSON shape (données 3/4) remains valid.
        categories: const [],
        nodeCategories: const [],
        stockMovements: [
          for (final row in rows.stockMovements)
            {
              'id': row.id,
              'inventory_id': row.inventoryId,
              'node_id': row.nodeId,
              'movement_type': row.movementType,
              'delta_quarters': row.deltaQuarters,
              'balance_after_quarters': row.balanceAfterQuarters,
              'unit': row.unit,
              'created_at': row.createdAt,
            },
        ],
        purchaseEvents: [
          for (final row in rows.purchaseEvents)
            {
              'id': row.id,
              'inventory_id': row.inventoryId,
              'need_node_id': row.needNodeId,
              'event_type': row.eventType,
              'quantity': row.quantity,
              'target_price_cents': row.targetPriceCents,
              'paid_price_cents': row.paidPriceCents,
              'destination_space': row.destinationSpace,
              'destination_node_id': row.destinationNodeId,
              'destination_parent_id': row.destinationParentId,
              'created_at': row.createdAt,
            },
        ],
        appPreferences: [
          for (final row in rows.preferences)
            if (row.key != 'show_advanced_by_default')
              {'key': row.key, 'value': row.value},
        ],
        documents: rows.documents,
        documentLinks: rows.documentLinks,
        acquisitions: rows.acquisitions,
        acquisitionLines: rows.acquisitionLines,
        acquisitionFieldStates: rows.acquisitionFieldStates,
        actions: [
          for (final row in rows.actions)
            {
              'id': row.id,
              'inventory_id': row.inventoryId,
              'target_node_id': row.targetNodeId,
              'title': row.title,
              'origin': row.origin,
              'notes': row.notes,
              'created_at': row.createdAt,
              'updated_at': row.updatedAt,
              'awaiting_sheet_consultation': row.awaitingSheetConsultation,
            },
        ],
        reminders: [
          for (final row in rows.reminders)
            {
              'id': row.id,
              'inventory_id': row.inventoryId,
              'node_id': row.nodeId,
              'action_id': row.actionId,
              'interval_days': row.intervalDays,
              'enabled': row.enabled,
              'anchor_at': row.anchorAt,
              'snooze_until': row.snoozeUntil,
              'acknowledged_occurrence_at': row.acknowledgedOccurrenceAt,
              'reminder_hour': row.reminderHour,
              'reminder_minute': row.reminderMinute,
              'created_at': row.createdAt,
              'updated_at': row.updatedAt,
            },
        ],
        mediaFiles: const [],
      );
      return (
        snapshot: snapshot,
        media: <({BackupMediaManifestEntry entry, File file})>[],
      );
    } on BackupException {
      rethrow;
    } on Exception {
      throw const BackupException(BackupErrorCode.snapshotFailed);
    }
  }
}
