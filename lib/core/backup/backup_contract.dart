/// Shared Inventory backup contract.
///
/// [backupFormatVersion] is the `.invbackup` framing version (independent of
/// the SQLite Drift schemaVersion). [backupDataSchemaVersion] is the payload
/// version a reader is expected to understand. Schema 4 keeps the schema 3
/// JSON shape.
library;

const backupMagic = 'INVENTORY-BACKUP';
const backupFormatId = 'inventory-backup';

/// Current export framing. Imports accept [backupMinFormatVersion] through this.
const backupFormatVersion = 2;
const backupMinFormatVersion = 1;

/// Current export schema.
/// Schema 1 = V1 (no `space`); schema 2 = nodes include `space`;
/// schema 3 = V2 fields + stock/purchase/prefs/documents + media manifest.
/// Schema 4 = the same JSON shape as schema 3. Raised so a V2 reader rejects
/// the file in the header, before restore.
/// Schema 5 = schema 4 + `actions` (V4 intentions).
/// Schema 6 = schema 5 + `reminders` (V4 transversal memory).
/// Schema 7 = schema 6 + optional `notes` on actions (V4-05-C4).
/// Schema 8 = schema 7 + optional `reminder_hour` / `reminder_minute` on reminders (V4-RAP-01).
/// Schema 9 = schema 8 + optional `awaiting_sheet_consultation` on nodes and actions (V4-ACT-05).
/// Schema 10 = schema 9 + optional `acknowledged_occurrence_at` on reminders (V4-RAP-04-C2).
/// Schema 11 = schema 10 − `node_documents` + `documents`, `document_links`,
/// `acquisitions`, `acquisition_lines`, `acquisition_field_states`, and
/// `host_node_id` on nodes (V5-DEV-01; `analysis` space).
/// Imports accept 1–11.
const backupDataSchemaVersion = 11;
const backupMinDataSchemaVersion = 1;
const backupFileExtension = 'invbackup';
const backupMimeType = 'application/octet-stream';

/// Soft safety ceiling (not the former hard 32 MiB product limit).
const backupMaxFileBytes = 512 * 1024 * 1024;
const backupMaxHeaderBytes = 4 * 1024;
const backupMaxNodes = 100000;
const backupMaxJsonDepth = 8;
const backupMaxMediaFiles = 50000;

enum BackupExportOutcome { verified, writtenUnverified, failed, cancelled }

class BackupException implements Exception {
  const BackupException(this.code, [this.message]);

  final BackupErrorCode code;
  final String? message;

  @override
  String toString() => 'BackupException(${code.name})';
}

enum BackupErrorCode {
  invalidMagic,
  invalidHeader,
  unsupportedVersion,
  lengthMismatch,
  checksumMismatch,
  trailingData,
  malformedPayload,
  limitExceeded,
  snapshotFailed,
  serializationFailed,
  destinationUnavailable,
  writeFailed,
  verificationFailed,
  invalidBusinessData,
  mediaMissing,
  restoreFailed,
  restoreBlocked,
  databaseUnreliable,
  sourceUnavailable,
}

enum BackupRestoreOutcome {
  success,
  cancelled,
  rejected,
  failed,
}

class BackupRestoreSummary {
  const BackupRestoreSummary({
    required this.createdAtUtc,
    required this.nodeCount,
    required this.withdrawnCount,
    this.environmentContexts,
  });

  final String createdAtUtc;
  final int nodeCount;
  final int withdrawnCount;

  /// Stored orientation of the backed-up inventory (`environment.contexts`),
  /// null when it had none: lets the restore name a different usage (D8).
  final String? environmentContexts;
}

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.outcome,
    this.summary,
    this.errorCode,
  });

  final BackupRestoreOutcome outcome;
  final BackupRestoreSummary? summary;
  final BackupErrorCode? errorCode;
}

enum RestorationJournalStatus {
  /// Durable intent recorded; active inventory not replaced yet.
  pending('pending'),

  /// SQLite business data replaced; media activation not confirmed.
  dbReady('db_ready'),

  /// SQLite and media (when any) verified together.
  committed('committed');

  const RestorationJournalStatus(this.storageValue);
  final String storageValue;
}

class RestorationRecoveryState {
  const RestorationRecoveryState({
    required this.status,
    required this.operationId,
    required this.messageKind,
  });

  final RestorationJournalStatus status;
  final String operationId;
  final RestorationRecoveryMessage messageKind;
}

enum RestorationRecoveryMessage {
  /// pending: previous inventory kept, restore not applied.
  notApplied,

  /// committed: restore finished before UI confirmation.
  completed,

  /// inventory cannot be verified; block normal use.
  unreliable,
}

class BackupHeader {
  const BackupHeader({
    required this.formatId,
    required this.formatVersion,
    required this.dataSchemaVersion,
    required this.createdAtUtc,
    required this.payloadLength,
    required this.payloadSha256,
  });

  final String formatId;
  final int formatVersion;
  final int dataSchemaVersion;
  final String createdAtUtc;
  final int payloadLength;
  final String payloadSha256;
}

/// Manifest entry for a media file embedded after the JSON payload (format 2).
class BackupMediaManifestEntry {
  const BackupMediaManifestEntry({
    required this.relPath,
    required this.byteSize,
    required this.sha256,
  });

  final String relPath;
  final int byteSize;
  final String sha256;

  Map<String, Object?> toJson() => {
        'rel_path': relPath,
        'byte_size': byteSize,
        'sha256': sha256,
      };

  static BackupMediaManifestEntry fromJson(Map<String, Object?> raw) {
    final relPath = raw['rel_path'];
    final byteSize = raw['byte_size'];
    final digest = raw['sha256'];
    if (relPath is! String ||
        byteSize is! int ||
        digest is! String ||
        byteSize < 0) {
      throw const BackupException(BackupErrorCode.malformedPayload);
    }
    return BackupMediaManifestEntry(
      relPath: relPath,
      byteSize: byteSize,
      sha256: digest,
    );
  }
}

/// Columns of the data 11 tables, in export order (JSON keys = SQL names).
const backupDocumentColumns = [
  'id',
  'inventory_id',
  'rel_path',
  'display_name',
  'mime_type',
  'byte_size',
  'content_sha256',
  'qualification',
  'origin',
  'source_ref',
  'created_at',
  'updated_at',
];
const backupDocumentLinkColumns = [
  'id',
  'inventory_id',
  'document_id',
  'node_id',
  'acquisition_id',
  'sort_index',
  'created_at',
];
const backupAcquisitionColumns = [
  'id',
  'inventory_id',
  'acquired_on',
  'supplier',
  'reference',
  'currency',
  'amount_scale',
  'subtotal_amount',
  'tax_amount',
  'fees_amount',
  'total_amount',
  'origin',
  'source_ref',
  'review_state',
  'duplicate_of_id',
  'created_at',
  'updated_at',
];
const backupAcquisitionLineColumns = [
  'id',
  'inventory_id',
  'acquisition_id',
  'subject_node_id',
  'description',
  'reference',
  'quantity_value',
  'quantity_scale',
  'quantity_unit',
  'unit_amount',
  'line_amount',
  'line_tax',
  'sort_index',
  'created_at',
  'updated_at',
];
const backupAcquisitionFieldStateColumns = [
  'id',
  'inventory_id',
  'acquisition_id',
  'line_id',
  'field',
  'state',
  'provenance',
  'detail',
];

class BackupSnapshot {
  const BackupSnapshot({
    required this.inventory,
    required this.nodes,
    required this.categories,
    required this.nodeCategories,
    this.stockMovements = const [],
    this.purchaseEvents = const [],
    this.appPreferences = const [],
    this.documents = const [],
    this.documentLinks = const [],
    this.acquisitions = const [],
    this.acquisitionLines = const [],
    this.acquisitionFieldStates = const [],
    this.actions = const [],
    this.reminders = const [],
    this.mediaFiles = const [],
  });

  final Map<String, Object?> inventory;
  final List<Map<String, Object?>> nodes;
  final List<Map<String, Object?>> categories;
  final List<Map<String, Object?>> nodeCategories;
  final List<Map<String, Object?>> stockMovements;
  final List<Map<String, Object?>> purchaseEvents;
  final List<Map<String, Object?>> appPreferences;

  /// Shared documents, linked or not. Data < 11 `node_documents` rows are
  /// converted on import.
  final List<Map<String, Object?>> documents;
  final List<Map<String, Object?>> documentLinks;
  final List<Map<String, Object?>> acquisitions;
  final List<Map<String, Object?>> acquisitionLines;
  final List<Map<String, Object?>> acquisitionFieldStates;
  final List<Map<String, Object?>> actions;
  final List<Map<String, Object?>> reminders;
  final List<BackupMediaManifestEntry> mediaFiles;

  BackupSnapshot withMediaFiles(List<BackupMediaManifestEntry> media) =>
      BackupSnapshot(
        inventory: inventory,
        nodes: nodes,
        categories: categories,
        nodeCategories: nodeCategories,
        stockMovements: stockMovements,
        purchaseEvents: purchaseEvents,
        appPreferences: appPreferences,
        documents: documents,
        documentLinks: documentLinks,
        acquisitions: acquisitions,
        acquisitionLines: acquisitionLines,
        acquisitionFieldStates: acquisitionFieldStates,
        actions: actions,
        reminders: reminders,
        mediaFiles: media,
      );

  /// Whether this snapshot, read back from SQLite, holds as many rows of
  /// each persisted table as [source].
  bool hasPersistedCountsOf(BackupSnapshot source) {
    final mine = _persistedCounts;
    final expected = source._persistedCounts;
    for (var i = 0; i < mine.length; i++) {
      if (mine[i] != expected[i]) return false;
    }
    return true;
  }

  /// Categories and `show_advanced_by_default` are never re-persisted.
  List<int> get _persistedCounts => [
    nodes.length,
    stockMovements.length,
    purchaseEvents.length,
    appPreferences
        .where((row) => row['key'] != 'show_advanced_by_default')
        .length,
    documents.length,
    documentLinks.length,
    acquisitions.length,
    acquisitionLines.length,
    acquisitionFieldStates.length,
    actions.length,
    reminders.length,
  ];
}

class BackupFile {
  const BackupFile({
    required this.header,
    required this.payloadBytes,
    required this.jsonUtf8,
    required this.bytes,
    this.mediaBlobs = const [],
  });

  final BackupHeader header;

  /// Entire framed payload (hashed by [BackupHeader.payloadSha256]).
  final List<int> payloadBytes;

  /// JSON portion of the payload (format 1: equals [payloadBytes]).
  final List<int> jsonUtf8;

  final List<int> bytes;

  /// In-memory media blobs for format 2 (empty when staged on disk).
  final List<List<int>> mediaBlobs;
}

class BackupExportResult {
  const BackupExportResult({
    required this.outcome,
    this.displayName,
    this.errorCode,
  });

  final BackupExportOutcome outcome;
  final String? displayName;
  final BackupErrorCode? errorCode;

  bool get isSuccess =>
      outcome == BackupExportOutcome.verified ||
      outcome == BackupExportOutcome.writtenUnverified;
}
