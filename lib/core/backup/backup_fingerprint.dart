import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import '../database/inventory_database.dart';
import 'backup_snapshot_reader.dart';

/// Content fingerprint of a profile's informational patrimoine.
///
/// Used only to tell whether a later backup is still current. It is not a
/// substitute for checking that the backup file itself is available.
Future<String> backupFingerprint(
  InventoryDatabase database, {
  Directory? mediaRoot,
}) async {
  final packed = await BackupSnapshotReader(
    database,
    mediaRoot: mediaRoot,
  ).readWithMediaFiles();
  final snapshot = packed.snapshot;
  final payload = {
    'inventory': snapshot.inventory,
    'nodes': snapshot.nodes,
    'categories': snapshot.categories,
    'node_categories': snapshot.nodeCategories,
    'stock_movements': snapshot.stockMovements,
    'purchase_events': snapshot.purchaseEvents,
    'app_preferences': snapshot.appPreferences,
    'documents': snapshot.documents,
    'document_links': snapshot.documentLinks,
    'acquisitions': snapshot.acquisitions,
    'acquisition_lines': snapshot.acquisitionLines,
    'acquisition_field_states': snapshot.acquisitionFieldStates,
    'actions': snapshot.actions,
    'reminders': snapshot.reminders,
    'media_files': [for (final entry in snapshot.mediaFiles) entry.toJson()],
  };
  return sha256
      .convert(utf8.encode(jsonEncode(payload, toEncodable: _encode)))
      .toString();
}

Object? _encode(Object? value) {
  if (value is DateTime) return value.toUtc().toIso8601String();
  return value;
}
