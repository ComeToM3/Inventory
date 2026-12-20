import 'dart:convert';

import '../domain/permanent_roots.dart';
import 'backup_codec.dart';
import 'backup_contract.dart';
import 'backup_media.dart';

final _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

const _nodeTypes = {'location', 'container', 'item', 'item_container'};
const _itemTypes = {'item', 'item_container'};
const _containerTypes = {'location', 'container', 'item_container'};
const _withdrawalReasons = {'loss', 'donation', 'breakage', 'sale'};
const _spaces = {'goods', 'stock', 'to_buy', 'analysis'};
const _documentQualifications = {'purchase_proof', 'other', 'unqualified'};
const _documentOrigins = {'fiche', 'import', 'share', 'migration', 'restore'};
const _acquisitionOrigins = {
  'manual',
  'document',
  'to_buy',
  'legacy_fields',
  'engine',
};
const _reviewStates = {'confirmed', 'to_review', 'proposed'};
const _fieldStates = {'uncertain', 'user_corrected', 'proposed'};
final _datePattern = RegExp(r'^[0-9]{4}-[0-1][0-9]-[0-3][0-9]$');
final _currencyPattern = RegExp(r'^[A-Z]{3}$');
const _activeLike = {'active'};
const _terminalStatuses = {'withdrawn', 'acquired', 'abandoned'};

/// Parses a verified backup file into a typed snapshot and checks business rules.
abstract final class BackupPayload {
  static BackupSnapshot parseVerifiedFile(BackupFile file) {
    final decoded = jsonDecode(utf8.decode(file.jsonUtf8));
    if (decoded is! Map) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    final snapshot = fromJson(
      decoded.cast<String, Object?>(),
      dataSchemaVersion: file.header.dataSchemaVersion,
    );
    _validateMediaConsistency(snapshot, file.mediaBlobs.length);
    return snapshot;
  }

  static BackupSnapshot decodeBytes(List<int> bytes) =>
      parseVerifiedFile(BackupCodec.decodeAndVerify(bytes));

  static BackupSnapshot fromJson(
    Map<String, Object?> payload, {
    int dataSchemaVersion = backupDataSchemaVersion,
  }) {
    final inventoryRaw = payload['inventory'];
    final nodesRaw = payload['nodes'];
    final categoriesRaw = payload['categories'];
    final associationsRaw = payload['node_categories'];
    if (inventoryRaw is! Map ||
        nodesRaw is! List ||
        categoriesRaw is! List ||
        associationsRaw is! List) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }

    final inventory = _stringKeyed(inventoryRaw);
    final nodes = [
      for (final row in nodesRaw)
        if (row is Map)
          _stringKeyed(row)
        else
          throw const BackupException(BackupErrorCode.malformedPayload),
    ];
    for (final row in categoriesRaw) {
      if (row is! Map) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
    }
    for (final row in associationsRaw) {
      if (row is! Map) {
        throw const BackupException(BackupErrorCode.malformedPayload);
      }
    }

    final stockMovements = _optionalMapList(payload['stock_movements']);
    final purchaseEvents = _optionalMapList(payload['purchase_events']);
    final appPreferences = _optionalMapList(payload['app_preferences']);
    final actions = dataSchemaVersion >= 5
        ? _optionalMapList(payload['actions'])
        : const <Map<String, Object?>>[];
    if (dataSchemaVersion >= 5 && payload['actions'] is! List) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    final reminders = dataSchemaVersion >= 6
        ? _optionalMapList(payload['reminders'])
        : const <Map<String, Object?>>[];
    if (dataSchemaVersion >= 6 && payload['reminders'] is! List) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    final mediaFiles = <BackupMediaManifestEntry>[];
    final mediaRaw = payload['media_files'];
    if (mediaRaw is List) {
      for (final row in mediaRaw) {
        if (row is! Map) {
          throw const BackupException(BackupErrorCode.malformedPayload);
        }
        mediaFiles.add(
          BackupMediaManifestEntry.fromJson(row.cast<String, Object?>()),
        );
      }
    } else if (dataSchemaVersion >= 3) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }

    final documents = dataSchemaVersion >= 11
        ? _optionalMapList(payload['documents'])
        : <Map<String, Object?>>[];
    final documentLinks = dataSchemaVersion >= 11
        ? _optionalMapList(payload['document_links'])
        : <Map<String, Object?>>[];
    if (dataSchemaVersion < 11) {
      convertNodeDocuments(
        _optionalMapList(payload['node_documents']),
        mediaFiles: mediaFiles,
        documents: documents,
        links: documentLinks,
      );
    }

    final normalizedNodes = [
      for (final node in nodes)
        normalizeLegacyNode(
          Map<String, Object?>.from(node),
          dataSchemaVersion: dataSchemaVersion,
        ),
    ];
    final snapshot = BackupSnapshot(
      inventory: inventory,
      nodes: normalizedNodes,
      categories: const [],
      nodeCategories: const [],
      stockMovements: stockMovements,
      purchaseEvents: purchaseEvents,
      appPreferences: appPreferences,
      documents: documents,
      documentLinks: documentLinks,
      acquisitions: _optionalMapList(payload['acquisitions']),
      acquisitionLines: _optionalMapList(payload['acquisition_lines']),
      acquisitionFieldStates: _optionalMapList(
        payload['acquisition_field_states'],
      ),
      actions: actions,
      reminders: reminders,
      mediaFiles: mediaFiles,
    );
    validateBusinessRules(snapshot, requireMedia: true);
    return snapshot;
  }

  /// Data < 11 `node_documents`: one document per distinct file, the
  /// earliest row (creation, then id) keeping its id, as in the schema 26
  /// migration; one link per former row (same id, node and order). The
  /// digest comes from the verified media manifest.
  static void convertNodeDocuments(
    List<Map<String, Object?>> rows, {
    required List<BackupMediaManifestEntry> mediaFiles,
    required List<Map<String, Object?>> documents,
    required List<Map<String, Object?>> links,
  }) {
    final digests = {for (final entry in mediaFiles) entry.relPath: entry.sha256};
    final earliest = [...rows]
      ..sort((a, b) {
        final byDate = '${a['created_at']}'.compareTo('${b['created_at']}');
        return byDate != 0 ? byDate : '${a['id']}'.compareTo('${b['id']}');
      });
    final documentIdByPath = <Object?, Object?>{};
    for (final row in earliest) {
      documentIdByPath.putIfAbsent(row['rel_path'], () => row['id']);
    }
    for (final row in rows) {
      final relPath = row['rel_path'];
      final documentId = documentIdByPath[relPath];
      if (documentId == row['id']) {
        documents.add({
          'id': row['id'],
          'inventory_id': row['inventory_id'],
          'rel_path': relPath,
          'display_name': row['display_name'],
          'mime_type': row['mime_type'],
          'byte_size': row['byte_size'],
          'content_sha256': digests[relPath],
          'qualification': 'unqualified',
          'origin': 'restore',
          'source_ref': null,
          'created_at': row['created_at'],
          'updated_at': row['created_at'],
        });
      }
      links.add({
        'id': row['id'],
        'inventory_id': row['inventory_id'],
        'document_id': documentId,
        'node_id': row['node_id'],
        'acquisition_id': null,
        'sort_index': row['sort_index'] ?? 0,
        'created_at': row['created_at'],
      });
    }
  }

  /// Maps legacy Contenant rows, clears abandoned fields, and ensures `space`.
  /// V1 backups (no `space`) and blank values become `goods`.
  ///
  /// A financial valuation of 0 $ is an explicit state (« aucune » ≠ 0 $) and
  /// is kept, except in V1 payloads ([dataSchemaVersion] 1): there, 0 $ was
  /// the creation default before DEV-17 and stands for « not valued ».
  static Map<String, Object?> normalizeLegacyNode(
    Map<String, Object?> node, {
    required int dataSchemaVersion,
  }) {
    final type = node['node_type'];
    node['description'] = null;
    if (type == 'container') {
      node['node_type'] = 'item_container';
      node['quantity'] = 1;
      node['value_mode'] = null;
      node['financial_value_cents'] = null;
      node['sentimental_value'] = null;
    } else if (dataSchemaVersion < 2 &&
        (type == 'item' || type == 'item_container')) {
      if (node['value_mode'] == 'financial' &&
          node['financial_value_cents'] == 0) {
        node['value_mode'] = null;
        node['financial_value_cents'] = null;
        node['sentimental_value'] = null;
      }
    }
    final space = node['space'];
    if (space == null || (space is String && space.isEmpty)) {
      node['space'] = 'goods';
    }
    node.putIfAbsent('stock_unit', () => null);
    node.putIfAbsent('unit_cost_cents', () => null);
    node.putIfAbsent('stock_reference', () => null);
    node.putIfAbsent('desired_quantity', () => null);
    node.putIfAbsent('target_price_cents', () => null);
    node.putIfAbsent('sibling_order', () => 0);
    node.putIfAbsent('show_advanced', () => false);
    node.putIfAbsent('barcode_ref', () => null);
    node.putIfAbsent('purchase_date', () => null);
    node.putIfAbsent('purchase_price_cents', () => null);
    node.putIfAbsent('purchase_place', () => null);
    node.putIfAbsent('objective', () => 'none');
    node.putIfAbsent('photo_rel_path', () => null);
    node.putIfAbsent('icon_key', () => null);
    // V4-ACT-05: pre-schema-9 backups → historical = already consulted.
    node.putIfAbsent('awaiting_sheet_consultation', () => false);
    node.putIfAbsent('host_node_id', () => null);
    return node;
  }

  static void validateBusinessRules(
    BackupSnapshot snapshot, {
    bool requireMedia = false,
  }) {
    final inventory = snapshot.inventory;
    final inventoryId = inventory['id'];
    final singleton = inventory['singleton_key'];
    _requireUuid(inventoryId);
    if (singleton != 1) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
    _requireNonEmptyString(inventory['created_at']);
    _requireNonEmptyString(inventory['updated_at']);

    final nodeIds = <String>{};
    final nodesById = <String, Map<String, Object?>>{};
    for (final node in snapshot.nodes) {
      final id = node['id'];
      _requireUuid(id);
      if (id is! String || !nodeIds.add(id)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (node['inventory_id'] != inventoryId) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      nodesById[id] = node;
      _validateNode(node);
    }

    for (final row in snapshot.stockMovements) {
      _requireUuid(row['id']);
      if (row['inventory_id'] != inventoryId) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final nodeId = row['node_id'];
      if (nodeId is! String || !nodeIds.contains(nodeId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['movement_type']);
      _requireNonEmptyString(row['unit']);
      _requireNonEmptyString(row['created_at']);
      if (row['delta_quarters'] is! int ||
          row['balance_after_quarters'] is! int) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    for (final row in snapshot.purchaseEvents) {
      _requireUuid(row['id']);
      if (row['inventory_id'] != inventoryId) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final needId = row['need_node_id'];
      if (needId is! String || !nodeIds.contains(needId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['event_type']);
      _requireNonEmptyString(row['created_at']);
      if (row['quantity'] is! int) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    for (final row in snapshot.appPreferences) {
      _requireNonEmptyString(row['key']);
      if (row['value'] is! String) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    final documentIds = <String>{};
    final documentPaths = <String>{};
    final documentSources = <String>{};
    for (final row in snapshot.documents) {
      _requireNewId(row, documentIds, inventoryId);
      final relPath = row['rel_path'];
      if (relPath is! String ||
          !BackupMedia.isSafeRelPath(relPath) ||
          !documentPaths.add(relPath)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['display_name']);
      _requireNonEmptyString(row['mime_type']);
      final size = row['byte_size'];
      if (size is! int || size <= 0) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final digest = row['content_sha256'];
      if (digest != null && (digest is! String || !_isHexSha256(digest))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireIn(row['qualification'], _documentQualifications);
      _requireIn(row['origin'], _documentOrigins);
      _requireUniqueSource(row, documentSources);
      _requireNonEmptyString(row['created_at']);
      _requireNonEmptyString(row['updated_at']);
    }

    final acquisitionIds = <String>{};
    final acquisitionSources = <String>{};
    for (final row in snapshot.acquisitions) {
      _requireNewId(row, acquisitionIds, inventoryId);
      final acquiredOn = row['acquired_on'];
      if (acquiredOn != null &&
          (acquiredOn is! String || !_datePattern.hasMatch(acquiredOn))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _optionalString(row['supplier']);
      _optionalString(row['reference']);
      final currency = row['currency'];
      if (currency is! String || !_currencyPattern.hasMatch(currency)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final scale = row['amount_scale'];
      if (scale is! int || scale < 0 || scale > 6) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      for (final key in const [
        'subtotal_amount',
        'tax_amount',
        'fees_amount',
        'total_amount',
      ]) {
        _optionalInt(row[key]);
      }
      _requireIn(row['origin'], _acquisitionOrigins);
      _requireIn(row['review_state'], _reviewStates);
      _requireUniqueSource(row, acquisitionSources);
      _requireNonEmptyString(row['created_at']);
      _requireNonEmptyString(row['updated_at']);
    }
    for (final row in snapshot.acquisitions) {
      final duplicateOf = row['duplicate_of_id'];
      if (duplicateOf != null &&
          (duplicateOf is! String ||
              duplicateOf == row['id'] ||
              !acquisitionIds.contains(duplicateOf))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    final lineIds = <String>{};
    final lineAcquisition = <String, String>{};
    for (final row in snapshot.acquisitionLines) {
      final id = _requireNewId(row, lineIds, inventoryId);
      final acquisitionId = row['acquisition_id'];
      if (acquisitionId is! String || !acquisitionIds.contains(acquisitionId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      lineAcquisition[id] = acquisitionId;
      final subject = row['subject_node_id'];
      if (subject != null &&
          (subject is! String || !nodesById.containsKey(subject))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _optionalString(row['description']);
      _optionalString(row['reference']);
      final value = row['quantity_value'];
      final scale = row['quantity_scale'];
      final unit = row['quantity_unit'];
      if (value == null) {
        if (scale != null || unit != null) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      } else if (value is! int ||
          scale is! int ||
          scale < 0 ||
          scale > 6 ||
          (unit != null && (unit is! String || unit.isEmpty))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _optionalInt(row['unit_amount']);
      _optionalInt(row['line_amount']);
      _optionalInt(row['line_tax']);
      if (row['sort_index'] is! int) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['created_at']);
      _requireNonEmptyString(row['updated_at']);
    }

    final stateIds = <String>{};
    final stateKeys = <String>{};
    for (final row in snapshot.acquisitionFieldStates) {
      _requireNewId(row, stateIds, inventoryId);
      final acquisitionId = row['acquisition_id'];
      if (acquisitionId is! String || !acquisitionIds.contains(acquisitionId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final lineId = row['line_id'];
      if (lineId != null &&
          (lineId is! String || lineAcquisition[lineId] != acquisitionId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final field = row['field'];
      _requireNonEmptyString(field);
      if (!stateKeys.add('$acquisitionId|${lineId ?? ''}|$field')) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireIn(row['state'], _fieldStates);
      _requireIn(row['provenance'], _acquisitionOrigins);
      final detail = row['detail'];
      if (detail != null) {
        if (detail is! String) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        try {
          jsonDecode(detail);
        } on FormatException {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      }
    }

    final linkIds = <String>{};
    final linkPairs = <String>{};
    for (final row in snapshot.documentLinks) {
      _requireNewId(row, linkIds, inventoryId);
      final documentId = row['document_id'];
      if (documentId is! String || !documentIds.contains(documentId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final nodeId = row['node_id'];
      final acquisitionId = row['acquisition_id'];
      if ((nodeId == null) == (acquisitionId == null)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (nodeId != null &&
          (nodeId is! String || !nodesById.containsKey(nodeId))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (acquisitionId != null &&
          (acquisitionId is! String ||
              !acquisitionIds.contains(acquisitionId))) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final target = nodeId == null ? 'a:$acquisitionId' : 'n:$nodeId';
      if (!linkPairs.add('$documentId|$target')) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (row['sort_index'] is! int) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['created_at']);
    }

    for (final node in snapshot.nodes) {
      final hostId = node['host_node_id'];
      if (hostId == null) continue;
      final host = hostId is String ? nodesById[hostId] : null;
      if (host == null ||
          hostId == node['id'] ||
          node['space'] != 'analysis' ||
          node['node_type'] != 'item' ||
          node['status'] != 'active' ||
          node['parent_id'] != PermanentRoots.analysisId ||
          host['space'] != 'goods' ||
          !_itemTypes.contains(host['node_type']) ||
          host['status'] != 'active') {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    const actionOrigins = {
      'manual',
      'objective_sell',
      'objective_donate',
      'objective_repair',
    };
    final actionIds = <String>{};
    for (final row in snapshot.actions) {
      _requireUuid(row['id']);
      if (!actionIds.add(row['id']! as String)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (row['inventory_id'] != inventoryId) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final targetId = row['target_node_id'];
      if (targetId is! String || !nodeIds.contains(targetId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final target = nodesById[targetId]!;
      if (target['space'] != 'goods' ||
          !_activeLike.contains(target['status'])) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['title']);
      final origin = row['origin'];
      if (origin is! String || !actionOrigins.contains(origin)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final notes = row['notes'];
      if (notes != null && notes is! String) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      row.putIfAbsent('awaiting_sheet_consultation', () => false);
      final awaiting = row['awaiting_sheet_consultation'];
      if (awaiting is! bool && awaiting != 0 && awaiting != 1) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['created_at']);
      _requireNonEmptyString(row['updated_at']);
    }

    final seenNodeReminder = <String>{};
    final seenActionReminder = <String>{};
    for (final row in snapshot.reminders) {
      _requireUuid(row['id']);
      if (row['inventory_id'] != inventoryId) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final nodeId = row['node_id'];
      final actionId = row['action_id'];
      final hasNode = nodeId is String && nodeId.isNotEmpty;
      final hasAction = actionId is String && actionId.isNotEmpty;
      if (hasNode == hasAction) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (hasNode) {
        final id = nodeId;
        if (!nodeIds.contains(id) || !seenNodeReminder.add(id)) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      } else {
        final id = actionId as String;
        if (!actionIds.contains(id) || !seenActionReminder.add(id)) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      }
      final interval = row['interval_days'];
      if (interval is! int || interval < 1) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final enabled = row['enabled'];
      if (enabled is! bool && enabled != 0 && enabled != 1) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['anchor_at']);
      final snooze = row['snooze_until'];
      if (snooze != null && snooze is! String) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (snooze is String && snooze.trim().isEmpty) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final acknowledged = row['acknowledged_occurrence_at'];
      if (acknowledged != null && acknowledged is! String) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (acknowledged is String && acknowledged.trim().isEmpty) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final hour = row['reminder_hour'];
      if (hour != null && (hour is! int || hour < 0 || hour > 23)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final minute = row['reminder_minute'];
      if (minute != null && (minute is! int || minute < 0 || minute > 59)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      _requireNonEmptyString(row['created_at']);
      _requireNonEmptyString(row['updated_at']);
    }

    final mediaPaths = <String>{};
    for (final entry in snapshot.mediaFiles) {
      BackupMedia.assertSafeRelPath(entry.relPath);
      if (entry.byteSize <= 0 || !_isHexSha256(entry.sha256)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (!mediaPaths.add(entry.relPath)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    for (final node in snapshot.nodes) {
      final photo = node['photo_rel_path'];
      if (photo != null) {
        if (photo is! String || !BackupMedia.isSafeRelPath(photo)) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        if (requireMedia && !mediaPaths.contains(photo)) {
          throw const BackupException(BackupErrorCode.mediaMissing);
        }
      }
    }
    for (final path in documentPaths) {
      if (requireMedia && !mediaPaths.contains(path)) {
        throw const BackupException(BackupErrorCode.mediaMissing);
      }
    }
    if (requireMedia) {
      for (final path in mediaPaths) {
        final referenced = documentPaths.contains(path) ||
            snapshot.nodes.any((node) => node['photo_rel_path'] == path);
        if (!referenced) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      }
    }

    for (final node in snapshot.nodes) {
      final parentId = node['parent_id'];
      final status = node['status'];
      if (_terminalStatuses.contains(status)) {
        if (parentId != null) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        continue;
      }
      if (parentId == null) {
        if (node['node_type'] != 'location') {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        continue;
      }
      if (parentId is! String ||
          parentId == node['id'] ||
          !nodesById.containsKey(parentId)) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      final parent = nodesById[parentId]!;
      if (!_activeLike.contains(parent['status']) ||
          !_containerTypes.contains(parent['node_type'])) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (parent['space'] != node['space']) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    for (final node in snapshot.nodes) {
      if (!_activeLike.contains(node['status'])) continue;
      final seen = <String>{};
      var current = node['id'] as String;
      while (true) {
        if (!seen.add(current)) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        final parentId = nodesById[current]?['parent_id'];
        if (parentId == null) break;
        if (parentId is! String || !nodesById.containsKey(parentId)) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        current = parentId;
      }
      final root = nodesById[current]!;
      if (root['parent_id'] != null || root['node_type'] != 'location') {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }
  }

  /// Same key as `EnvironmentPreferences.keyContexts` (application layer).
  static const environmentContextsKey = 'environment.contexts';

  static BackupRestoreSummary summaryFor(
    BackupFile file,
    BackupSnapshot snapshot,
  ) {
    final withdrawn = snapshot.nodes
        .where((node) => node['status'] == 'withdrawn')
        .length;
    String? contexts;
    for (final row in snapshot.appPreferences) {
      if (row['key'] == environmentContextsKey) contexts = '${row['value']}';
    }
    return BackupRestoreSummary(
      createdAtUtc: file.header.createdAtUtc,
      nodeCount: snapshot.nodes.length,
      withdrawnCount: withdrawn,
      environmentContexts: contexts,
    );
  }

  static void _validateMediaConsistency(
    BackupSnapshot snapshot,
    int mediaBlobCount,
  ) {
    if (snapshot.mediaFiles.length != mediaBlobCount) {
      throw const BackupException(BackupErrorCode.mediaMissing);
    }
  }

  static void _validateNode(Map<String, Object?> node) {
    final type = node['node_type'];
    final status = node['status'];
    final name = node['name'];
    final space = node['space'];
    if (type is! String || !_nodeTypes.contains(type)) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
    if (status is! String ||
        (status != 'active' &&
            status != 'withdrawn' &&
            status != 'acquired' &&
            status != 'abandoned')) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
    if (space is! String || !_spaces.contains(space)) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
    _requireNonEmptyString(name);
    _requireNonEmptyString(node['created_at']);
    _requireNonEmptyString(node['updated_at']);
    _optionalString(node['description']);
    _optionalString(node['condition']);
    _optionalString(node['stock_unit']);
    _optionalString(node['barcode_ref']);
    _optionalString(node['purchase_date']);
    _optionalString(node['purchase_place']);
    _optionalString(node['objective']);
    _optionalString(node['photo_rel_path']);
    _optionalString(node['icon_key']);
    final awaiting = node['awaiting_sheet_consultation'];
    if (awaiting != null &&
        awaiting is! bool &&
        awaiting != 0 &&
        awaiting != 1) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }

    _optionalString(node['host_node_id']);
    final isItem = _itemTypes.contains(type);
    final quantity = node['quantity'];
    final valueMode = node['value_mode'];
    final financial = node['financial_value_cents'];
    final sentimental = node['sentimental_value'];
    final reason = node['withdrawal_reason'];
    final withdrawnAt = node['withdrawn_at'];

    if (space == 'goods') {
      if (!isItem) {
        if (quantity != null ||
            valueMode != null ||
            financial != null ||
            sentimental != null) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      } else {
        if (quantity is! int || quantity < 1) {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
        if (valueMode == null) {
          if (financial != null || sentimental != null) {
            throw const BackupException(BackupErrorCode.invalidBusinessData);
          }
        } else if (valueMode == 'financial') {
          if (financial is! int || financial < 0 || sentimental != null) {
            throw const BackupException(BackupErrorCode.invalidBusinessData);
          }
        } else if (valueMode == 'sentimental') {
          if (sentimental is! int ||
              sentimental < 1 ||
              sentimental > 5 ||
              financial != null) {
            throw const BackupException(BackupErrorCode.invalidBusinessData);
          }
        } else {
          throw const BackupException(BackupErrorCode.invalidBusinessData);
        }
      }
    }

    if (space == 'analysis') {
      if (type != 'location' && type != 'item') {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
      if (quantity != null ||
          valueMode != null ||
          financial != null ||
          sentimental != null) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }

    if (status == 'active') {
      if (reason != null || withdrawnAt != null) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    } else if (status == 'withdrawn') {
      final validReason = space == 'analysis'
          ? type == 'item' && reason == 'ended'
          : space == 'goods' &&
                isItem &&
                reason is String &&
                _withdrawalReasons.contains(reason);
      if (!validReason || withdrawnAt is! String || withdrawnAt.isEmpty) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    } else if (status == 'acquired' || status == 'abandoned') {
      if (!isItem || space != 'to_buy' || reason != null || withdrawnAt != null) {
        throw const BackupException(BackupErrorCode.invalidBusinessData);
      }
    }
  }

  static List<Map<String, Object?>> _optionalMapList(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    return [
      for (final row in raw)
        if (row is Map)
          _stringKeyed(row)
        else
          throw const BackupException(BackupErrorCode.malformedPayload),
    ];
  }

  static Map<String, Object?> _stringKeyed(Map<dynamic, dynamic> raw) =>
      raw.map((key, value) => MapEntry(key.toString(), value));

  static void _requireUuid(Object? value) {
    if (value is! String || !_uuidPattern.hasMatch(value)) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
  }

  static void _requireNonEmptyString(Object? value) {
    if (value is! String || value.isEmpty) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
  }

  /// Checks a row's id (UUID, unique in [seen]) and inventory; returns the id.
  static String _requireNewId(
    Map<String, Object?> row,
    Set<String> seen,
    Object? inventoryId,
  ) {
    final id = row['id'];
    _requireUuid(id);
    if (!seen.add(id! as String) || row['inventory_id'] != inventoryId) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
    return id as String;
  }

  static void _requireIn(Object? value, Set<String> allowed) {
    if (value is! String || !allowed.contains(value)) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
  }

  /// `source_ref` is null or non-empty, and unique with `origin`.
  static void _requireUniqueSource(Map<String, Object?> row, Set<String> seen) {
    final source = row['source_ref'];
    if (source == null) return;
    if (source is! String ||
        source.isEmpty ||
        !seen.add('${row['origin']}|$source')) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
  }

  static void _optionalInt(Object? value) {
    if (value != null && value is! int) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
  }

  static void _optionalString(Object? value) {
    if (value != null && value is! String) {
      throw const BackupException(BackupErrorCode.invalidBusinessData);
    }
  }

  static bool _isHexSha256(String value) =>
      value.length == 64 && RegExp(r'^[0-9a-f]+$').hasMatch(value);
}
