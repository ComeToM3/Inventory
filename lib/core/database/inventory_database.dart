import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../profiles/inventory_profile.dart';
import 'migration_preconditions.dart';

part 'inventory_database.g.dart';

class Inventories extends Table {
  TextColumn get id => text()();

  IntColumn get singletonKey =>
      integer().withDefault(const Constant(1)).unique()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (singleton_key = 1)'];
}

@TableIndex(name: 'nodes_parent_idx', columns: {#inventoryId, #parentId})
@TableIndex(
  name: 'nodes_active_name_idx',
  columns: {#inventoryId, #status, #name},
)
class Nodes extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get parentId => text().nullable()();

  /// Inventory space: goods (Biens), stock, or to_buy (À acheter).
  TextColumn get space =>
      text().withDefault(const Constant('goods'))();

  TextColumn get name => text()();

  TextColumn get nodeType => text()();

  /// Goods: piece count. Stock products: level storage 0/1/2/3/4 (V4-04-C2).
  IntColumn get quantity =>
      integer().nullable().withDefault(const Constant(1))();

  TextColumn get condition => text().nullable()();

  TextColumn get valueMode =>
      text().nullable().withDefault(const Constant('financial'))();

  IntColumn get financialValueCents =>
      integer().nullable().withDefault(const Constant(0))();

  IntColumn get sentimentalValue => integer().nullable()();

  /// Internal Stock sentinel / legacy unit label; null outside stock products.
  TextColumn get stockUnit => text().nullable()();

  /// Optional conceptual total for a Stock product (e.g. 10).
  IntColumn get stockReference => integer().nullable()();

  /// To-buy: wished quantity; null outside to-buy needs.
  IntColumn get desiredQuantity => integer().nullable()();

  /// To-buy: optional target unit price in CAD cents.
  IntColumn get targetPriceCents => integer().nullable()();

  /// Manual display order among active siblings (same parent + space).
  IntColumn get siblingOrder =>
      integer().withDefault(const Constant(0))();

  /// Optional barcode / reference (goods; preserved, UI saisie hors périmètre).
  TextColumn get barcodeRef => text().nullable()();

  /// Optional purchase date as `yyyy-MM-dd` (goods only).
  TextColumn get purchaseDate => text().nullable()();

  /// Optional amount paid in CAD cents (independent of valuation).
  IntColumn get purchasePriceCents => integer().nullable()();

  /// Optional seller / place of purchase.
  TextColumn get purchasePlace => text().nullable()();

  /// Goods objective: none | sell | repair.
  TextColumn get objective =>
      text().withDefault(const Constant('none'))();

  /// Relative path to the optional main photo WebP (`photos/….webp`).
  TextColumn get photoRelPath => text().nullable()();

  /// Manual icon catalog key; null = resolve automatically from the name.
  TextColumn get iconKey => text().nullable()();

  TextColumn get status => text().withDefault(const Constant('active'))();

  TextColumn get withdrawalReason => text().nullable()();

  TextColumn get withdrawnAt => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  /// V4-ACT-05 / §3.8: true until the first full sheet open for this node.
  /// Existing rows migrate to false (not arbitrarily "unconsulted").
  BoolColumn get awaitingSheetConsultation =>
      boolean().withDefault(const Constant(false))();

  /// V5 Analyse: good hosting an immaterial element (`analysis` item whose
  /// parent is the Analyse root). That the host is a good is checked by the
  /// engine and backup validation.
  TextColumn get hostNodeId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {inventoryId, id},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, parent_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE RESTRICT',
    'FOREIGN KEY (inventory_id, host_node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE RESTRICT',
    'CHECK (id <> parent_id)',
    'CHECK (length(name) > 0)',
    "CHECK (space IN ('goods', 'stock', 'to_buy', 'analysis'))",
    '''
    CHECK (
      host_node_id IS NULL
      OR (
        space = 'analysis'
        AND node_type = 'item'
        AND host_node_id <> id
        AND parent_id = '00000000-0000-4000-8000-000000000013'
      )
    )
    ''',
    "CHECK (node_type IN ('location', 'item', 'item_container'))",
    "CHECK (status IN ('active', 'withdrawn', 'acquired', 'abandoned'))",
    '''
    CHECK (
      (
        node_type = 'location'
        AND quantity IS NULL
        AND value_mode IS NULL
        AND financial_value_cents IS NULL
        AND sentimental_value IS NULL
        AND stock_unit IS NULL
        AND stock_reference IS NULL
        AND desired_quantity IS NULL
        AND target_price_cents IS NULL
      )
      OR
      (
        space = 'goods'
        AND node_type IN ('item', 'item_container')
        AND typeof(quantity) = 'integer'
        AND quantity >= 1
        AND stock_unit IS NULL
        AND stock_reference IS NULL
        AND desired_quantity IS NULL
        AND target_price_cents IS NULL
        AND (
          (
            value_mode IS NULL
            AND financial_value_cents IS NULL
            AND sentimental_value IS NULL
          )
          OR
          (
            value_mode = 'financial'
            AND typeof(financial_value_cents) = 'integer'
            AND financial_value_cents >= 0
            AND sentimental_value IS NULL
          )
          OR
          (
            value_mode = 'sentimental'
            AND financial_value_cents IS NULL
            AND typeof(sentimental_value) = 'integer'
            AND sentimental_value BETWEEN 1 AND 5
          )
        )
      )
      OR
      (
        space = 'to_buy'
        AND node_type = 'item_container'
        AND quantity IS NULL
        AND value_mode IS NULL
        AND financial_value_cents IS NULL
        AND sentimental_value IS NULL
        AND stock_unit IS NULL
        AND stock_reference IS NULL
        AND desired_quantity IS NULL
        AND target_price_cents IS NULL
      )
      OR
      (
        space = 'to_buy'
        AND node_type = 'item'
        AND typeof(quantity) = 'integer'
        AND quantity >= 0
        AND typeof(desired_quantity) = 'integer'
        AND desired_quantity >= 1
        AND desired_quantity >= quantity
        AND stock_unit IS NULL
        AND stock_reference IS NULL
        AND value_mode IS NULL
        AND financial_value_cents IS NULL
        AND sentimental_value IS NULL
        AND (
          target_price_cents IS NULL
          OR (
            typeof(target_price_cents) = 'integer'
            AND target_price_cents >= 0
          )
        )
      )
      OR
      (
        space = 'stock'
        AND node_type = 'item_container'
        AND quantity IS NULL
        AND value_mode IS NULL
        AND financial_value_cents IS NULL
        AND sentimental_value IS NULL
        AND stock_unit IS NULL
        AND stock_reference IS NULL
        AND desired_quantity IS NULL
        AND target_price_cents IS NULL
      )
      OR
      (
        space = 'stock'
        AND node_type = 'item'
        AND typeof(quantity) = 'integer'
        AND quantity IN (0, 1, 2, 3, 4)
        AND stock_unit IS NOT NULL
        AND length(stock_unit) > 0
        AND value_mode IS NULL
        AND financial_value_cents IS NULL
        AND sentimental_value IS NULL
        AND desired_quantity IS NULL
        AND target_price_cents IS NULL
        AND (
          stock_reference IS NULL
          OR (
            typeof(stock_reference) = 'integer'
            AND stock_reference >= 1
          )
        )
      )
      OR
      (
        space = 'analysis'
        AND node_type = 'item'
        AND quantity IS NULL
        AND value_mode IS NULL
        AND financial_value_cents IS NULL
        AND sentimental_value IS NULL
        AND stock_unit IS NULL
        AND stock_reference IS NULL
        AND desired_quantity IS NULL
        AND target_price_cents IS NULL
      )
    )
    ''',
    '''
    CHECK (
      (
        status = 'active'
        AND (parent_id IS NOT NULL OR node_type = 'location')
        AND withdrawal_reason IS NULL
        AND withdrawn_at IS NULL
      )
      OR
      (
        status = 'withdrawn'
        AND space = 'goods'
        AND node_type IN ('item', 'item_container')
        AND parent_id IS NULL
        AND withdrawal_reason IN ('loss', 'donation', 'breakage', 'sale')
        AND withdrawn_at IS NOT NULL
      )
      OR
      (
        status = 'withdrawn'
        AND space = 'analysis'
        AND node_type = 'item'
        AND parent_id IS NULL
        AND host_node_id IS NULL
        AND withdrawal_reason = 'ended'
        AND withdrawn_at IS NOT NULL
      )
      OR
      (
        status IN ('acquired', 'abandoned')
        AND space = 'to_buy'
        AND node_type = 'item'
        AND parent_id IS NULL
        AND withdrawal_reason IS NULL
        AND withdrawn_at IS NULL
      )
    )
    ''',
  ];
}

@TableIndex(
  name: 'purchase_events_need_idx',
  columns: {#inventoryId, #needNodeId, #createdAt},
)
class PurchaseEvents extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get needNodeId => text()();

  TextColumn get eventType => text()();

  IntColumn get quantity => integer()();

  IntColumn get targetPriceCents => integer().nullable()();

  IntColumn get paidPriceCents => integer().nullable()();

  TextColumn get destinationSpace => text().nullable()();

  TextColumn get destinationNodeId => text().nullable()();

  TextColumn get destinationParentId => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, need_node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE CASCADE',
    "CHECK (event_type IN ('acquire', 'abandon'))",
    "CHECK (typeof(quantity) = 'integer' AND quantity >= 0)",
    '''
    CHECK (
      paid_price_cents IS NULL
      OR (typeof(paid_price_cents) = 'integer' AND paid_price_cents >= 0)
    )
    ''',
    '''
    CHECK (
      target_price_cents IS NULL
      OR (typeof(target_price_cents) = 'integer' AND target_price_cents >= 0)
    )
    ''',
    '''
    CHECK (
      (
        event_type = 'abandon'
        AND destination_space IS NULL
        AND destination_node_id IS NULL
      )
      OR
      (
        event_type = 'acquire'
        AND destination_space IN ('goods', 'stock')
        AND destination_node_id IS NOT NULL
      )
    )
    ''',
  ];
}

@TableIndex(
  name: 'stock_movements_node_idx',
  columns: {#inventoryId, #nodeId, #createdAt},
)
class StockMovements extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get nodeId => text()();

  TextColumn get movementType => text()();

  IntColumn get deltaQuarters => integer()();

  IntColumn get balanceAfterQuarters => integer()();

  TextColumn get unit => text()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE CASCADE',
    "CHECK (movement_type IN ('initial', 'supply', 'consume', 'correct'))",
    'CHECK (typeof(delta_quarters) = \'integer\')',
    'CHECK (typeof(balance_after_quarters) = \'integer\')',
    'CHECK (balance_after_quarters >= 0)',
    'CHECK (length(unit) > 0)',
  ];
}

/// Intentions linked to goods nodes (V4 Actions). Projection only — not a space.
@DataClassName('InventoryActionRow')
@TableIndex(name: 'actions_target_idx', columns: {#inventoryId, #targetNodeId})
@TableIndex(
  name: 'actions_origin_idx',
  columns: {#inventoryId, #targetNodeId, #origin},
)
class InventoryActions extends Table {
  @override
  String get tableName => 'actions';

  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get targetNodeId => text()();

  TextColumn get title => text()();

  /// manual | objective_sell | objective_donate | objective_repair
  TextColumn get origin => text()();

  /// Optional free-text précisions (V4-05-C4).
  TextColumn get notes => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  /// V4-ACT-05 / §3.8: true until the first full Action sheet open.
  BoolColumn get awaitingSheetConsultation =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, target_node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE RESTRICT',
    'CHECK (length(title) > 0)',
    "CHECK (origin IN ('manual', 'objective_sell', 'objective_donate', "
        "'objective_repair'))",
  ];
}

/// Periodic memory configs (V4-04). Target is node XOR action.
@DataClassName('ReminderRow')
@TableIndex(name: 'reminders_enabled_idx', columns: {#inventoryId, #enabled})
@TableIndex(name: 'reminders_node_idx', columns: {#inventoryId, #nodeId})
@TableIndex(name: 'reminders_action_idx', columns: {#inventoryId, #actionId})
class Reminders extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get nodeId => text().nullable()();

  TextColumn get actionId => text().nullable()();

  IntColumn get intervalDays => integer()();

  BoolColumn get enabled => boolean()();

  TextColumn get anchorAt => text()();

  TextColumn get snoozeUntil => text().nullable()();

  /// Occurrence due instant last acknowledged (V4-RAP-04-C2); null = never.
  TextColumn get acknowledgedOccurrenceAt => text().nullable()();

  IntColumn get reminderHour => integer().withDefault(const Constant(8))();

  IntColumn get reminderMinute => integer().withDefault(const Constant(0))();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE CASCADE',
    'FOREIGN KEY (action_id) REFERENCES actions (id) ON DELETE CASCADE',
    'CHECK ((node_id IS NULL) != (action_id IS NULL))',
    'CHECK (typeof(interval_days) = \'integer\' AND interval_days >= 1)',
    'CHECK (typeof(reminder_hour) = \'integer\' AND reminder_hour BETWEEN 0 AND 23)',
    'CHECK (typeof(reminder_minute) = \'integer\' AND reminder_minute BETWEEN 0 AND 59)',
  ];
}

class LocalVerificationEntries extends Table {
  IntColumn get id => integer()();

  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key/value app settings persisted with the inventory (backup-ready later).
class AppPreferences extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Original document of the profile's shared heritage (V5). The file stays
/// on disk under `documents/`; a document may have zero, one or several
/// links. Rows migrated from `node_documents` keep their identifiers.
@DataClassName('DocumentRow')
class Documents extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  /// Relative path under the profile root (`documents/….ext`).
  TextColumn get relPath => text().unique()();

  /// Original display name when available.
  TextColumn get displayName => text()();

  TextColumn get mimeType => text()();

  IntColumn get byteSize => integer()();

  /// Lowercase hex SHA-256 of the file; null until computed (migrated rows).
  TextColumn get contentSha256 => text().nullable()();

  /// purchase_proof | other | unqualified
  TextColumn get qualification =>
      text().withDefault(const Constant('unqualified'))();

  /// fiche | import | share | migration | restore
  TextColumn get origin => text()();

  /// Unique with [origin] when present (idempotent reception).
  TextColumn get sourceRef => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {inventoryId, id},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (length(display_name) > 0)',
    'CHECK (length(rel_path) > 0)',
    'CHECK (typeof(byte_size) = \'integer\' AND byte_size > 0)',
    '''
    CHECK (
      content_sha256 IS NULL
      OR (
        length(content_sha256) = 64
        AND content_sha256 NOT GLOB '*[^0-9a-f]*'
      )
    )
    ''',
    "CHECK (qualification IN ('purchase_proof', 'other', 'unqualified'))",
    "CHECK (origin IN ('fiche', 'import', 'share', 'migration', 'restore'))",
  ];
}

/// Association of a document with exactly one target: a node (good or
/// Analyse element) or an acquisition.
@DataClassName('DocumentLinkRow')
class DocumentLinks extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get documentId => text()();

  TextColumn get nodeId => text().nullable()();

  TextColumn get acquisitionId => text().nullable()();

  IntColumn get sortIndex => integer().withDefault(const Constant(0))();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, document_id) '
        'REFERENCES documents (inventory_id, id) ON DELETE RESTRICT',
    'FOREIGN KEY (inventory_id, node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE RESTRICT',
    'FOREIGN KEY (inventory_id, acquisition_id) '
        'REFERENCES acquisitions (inventory_id, id) ON DELETE RESTRICT',
    'CHECK ((node_id IS NULL) != (acquisition_id IS NULL))',
  ];
}

/// One purchase transaction (V5 Analyse). Amounts are signed integers in
/// units of 10^-[amountScale] of [currency]; absent stays null, never 0.
@DataClassName('AcquisitionRow')
class Acquisitions extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  /// Local date `yyyy-MM-dd`.
  TextColumn get acquiredOn => text().nullable()();

  TextColumn get supplier => text().nullable()();

  TextColumn get reference => text().nullable()();

  /// ISO 4217 code.
  TextColumn get currency => text().withDefault(const Constant('CAD'))();

  /// Decimal places of every amount of this acquisition and its lines.
  IntColumn get amountScale => integer().withDefault(const Constant(2))();

  IntColumn get subtotalAmount => integer().nullable()();

  IntColumn get taxAmount => integer().nullable()();

  IntColumn get feesAmount => integer().nullable()();

  IntColumn get totalAmount => integer().nullable()();

  /// manual | document | to_buy | legacy_fields | engine
  TextColumn get origin => text()();

  TextColumn get sourceRef => text().nullable()();

  /// confirmed | to_review | proposed
  TextColumn get reviewState =>
      text().withDefault(const Constant('confirmed'))();

  TextColumn get duplicateOfId => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {inventoryId, id},
  ];

  @override
  List<String> get customConstraints => [
    // Single-column on purpose: a composite SET NULL would null inventory_id.
    'FOREIGN KEY (duplicate_of_id) '
        'REFERENCES acquisitions (id) ON DELETE SET NULL',
    'CHECK (duplicate_of_id IS NULL OR duplicate_of_id <> id)',
    '''
    CHECK (
      acquired_on IS NULL
      OR acquired_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'
    )
    ''',
    "CHECK (length(currency) = 3 AND currency NOT GLOB '*[^A-Z]*')",
    'CHECK (typeof(amount_scale) = \'integer\' AND amount_scale BETWEEN 0 AND 6)',
    'CHECK (subtotal_amount IS NULL OR typeof(subtotal_amount) = \'integer\')',
    'CHECK (tax_amount IS NULL OR typeof(tax_amount) = \'integer\')',
    'CHECK (fees_amount IS NULL OR typeof(fees_amount) = \'integer\')',
    'CHECK (total_amount IS NULL OR typeof(total_amount) = \'integer\')',
    "CHECK (origin IN ('manual', 'document', 'to_buy', 'legacy_fields', "
        "'engine'))",
    "CHECK (review_state IN ('confirmed', 'to_review', 'proposed'))",
  ];
}

/// What an acquisition concerns. The quantity is the exact decimal found on
/// the commercial document ([quantityValue] × 10^-[quantityScale], optional
/// unit), independent of the goods piece count.
@DataClassName('AcquisitionLineRow')
class AcquisitionLines extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get acquisitionId => text()();

  /// Good or Analyse element; null for an unattributed line.
  TextColumn get subjectNodeId => text().nullable()();

  TextColumn get description => text().nullable()();

  TextColumn get reference => text().nullable()();

  IntColumn get quantityValue => integer().nullable()();

  IntColumn get quantityScale => integer().nullable()();

  TextColumn get quantityUnit => text().nullable()();

  /// In the acquisition's currency and scale.
  IntColumn get unitAmount => integer().nullable()();

  IntColumn get lineAmount => integer().nullable()();

  IntColumn get lineTax => integer().nullable()();

  IntColumn get sortIndex => integer().withDefault(const Constant(0))();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {inventoryId, id},
    {acquisitionId, id},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, acquisition_id) '
        'REFERENCES acquisitions (inventory_id, id) ON DELETE CASCADE',
    'FOREIGN KEY (inventory_id, subject_node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE RESTRICT',
    '''
    CHECK (
      (
        quantity_value IS NULL
        AND quantity_scale IS NULL
        AND quantity_unit IS NULL
      )
      OR (
        typeof(quantity_value) = 'integer'
        AND typeof(quantity_scale) = 'integer'
        AND quantity_scale BETWEEN 0 AND 6
        AND (quantity_unit IS NULL OR length(quantity_unit) > 0)
      )
    )
    ''',
    'CHECK (unit_amount IS NULL OR typeof(unit_amount) = \'integer\')',
    'CHECK (line_amount IS NULL OR typeof(line_amount) = \'integer\')',
    'CHECK (line_tax IS NULL OR typeof(line_tax) = \'integer\')',
  ];
}

/// State and provenance of an acquisition field when they differ from
/// "established, entered by the user". [lineId] null: field of the
/// acquisition itself.
@DataClassName('AcquisitionFieldStateRow')
class AcquisitionFieldStates extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get acquisitionId => text()();

  TextColumn get lineId => text().nullable()();

  TextColumn get field => text()();

  /// uncertain | user_corrected | proposed
  TextColumn get state => text()();

  /// Same values as [Acquisitions.origin].
  TextColumn get provenance => text()();

  /// JSON object (original value, reason) or null.
  TextColumn get detail => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, acquisition_id) '
        'REFERENCES acquisitions (inventory_id, id) ON DELETE CASCADE',
    'FOREIGN KEY (acquisition_id, line_id) '
        'REFERENCES acquisition_lines (acquisition_id, id) ON DELETE CASCADE',
    'CHECK (length(field) > 0)',
    "CHECK (state IN ('uncertain', 'user_corrected', 'proposed'))",
    "CHECK (provenance IN ('manual', 'document', 'to_buy', 'legacy_fields', "
        "'engine'))",
    'CHECK (detail IS NULL OR json_valid(detail))',
  ];
}

/// Internal restore journal; never exported. At most one row is kept by the
/// application (`pending` → `db_ready` → `committed`).
class RestorationJournalEntries extends Table {
  TextColumn get operationId => text()();

  TextColumn get status => text()();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {operationId};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('pending', 'db_ready', 'committed'))",
  ];
}

@DriftDatabase(
  tables: [
    Inventories,
    Nodes,
    InventoryActions,
    Reminders,
    LocalVerificationEntries,
    RestorationJournalEntries,
    StockMovements,
    PurchaseEvents,
    AppPreferences,
    Documents,
    DocumentLinks,
    Acquisitions,
    AcquisitionLines,
    AcquisitionFieldStates,
  ],
)
class InventoryDatabase extends _$InventoryDatabase {
  InventoryDatabase([QueryExecutor? executor, String name = 'inventory'])
    : migrationProbe = null,
      super(
        executor ??
            driftDatabase(
              name: name,
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  /// Base of [profile], in its own storage root. Opening creates the file
  /// when absent: callers check presence first unless creating the profile.
  InventoryDatabase.forProfile(InventoryProfile profile)
    : migrationProbe = null,
      super(
        driftDatabase(
          name: ProfileStorage.databaseName,
          native: DriftNativeOptions(
            databaseDirectory: () => ProfileStorage.rootFor(
              profile,
              create: true,
            ),
          ),
        ),
      );

  /// Interruption qualification of the schema 26 migration.
  @visibleForTesting
  InventoryDatabase.probed(super.executor, MigrationProbe this.migrationProbe);

  /// Called at each stage of the schema 26 migration, inside its transaction.
  final MigrationProbe? migrationProbe;

  /// Overrides the free-space measure. Tests inject a shortfall or a success.
  @visibleForTesting
  static Future<int?> Function(String directory)? debugAvailableBytes;

  static const _defaultInventoryId = '00000000-0000-4000-8000-000000000001';

  static const _verificationId = 1;

  /// Suffix of the file copy taken before the schema 26 migration, next to
  /// the base. Transitional: to be retired once V5 is qualified on device.
  static const preV26CopySuffix = '.pre-v26.sqlite';

  @override
  int get schemaVersion => 26;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createReminderUniquenessIndexes();
      await _createSchema26Indexes();
      await _insertDefaultInventory();
    },
    onUpgrade: (m, from, to) async {
      // V3-ARCH-04-C2: intermediate development upgrades below 20 are abandoned.
      // Official continuity for those is backup restore into the current schema.
      if (from < 20) {
        await _recreateCurrentSchema(m);
        return;
      }
      if (from < 26) {
        await _assertSchema26Preconditions();
        await _copyBeforeSchema26();
        await _verifySchema26Copy();
      }
      // V4-04-C2: Stock levels admit storage value 3 (3/4); preserve rows.
      if (from < 21) {
        await m.alterTable(TableMigration(nodes));
      }
      // V4-05-C4: optional action notes / précisions.
      if (from < 22) {
        await m.addColumn(inventoryActions, inventoryActions.notes);
      }
      // V4-RAP-01: customizable desired reminder hour/minute (default 08:00).
      if (from < 23) {
        await m.addColumn(reminders, reminders.reminderHour);
        await m.addColumn(reminders, reminders.reminderMinute);
      }
      // V4-ACT-05: fiche non consultée (default false — historical = consulted).
      if (from < 24) {
        await m.addColumn(nodes, nodes.awaitingSheetConsultation);
        await m.addColumn(
          inventoryActions,
          inventoryActions.awaitingSheetConsultation,
        );
      }
      // V4-RAP-04-C2: attention acknowledgement (null = never acknowledged).
      // Legacy snooze_until values (day-based) are preserved until they expire.
      if (from < 25) {
        await m.addColumn(reminders, reminders.acknowledgedOccurrenceAt);
      }
      // V5-DEV-01: Analyse foundations and shared documents.
      if (from < 26) {
        await _migrateToSchema26(m);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Drop every business table and rebuild the current Drift schema.
  Future<void> _recreateCurrentSchema(Migrator m) async {
    await customStatement('PRAGMA foreign_keys = OFF');
    for (final name in const [
      'acquisition_field_states',
      'document_links',
      'acquisition_lines',
      'acquisitions',
      'documents',
      'reminders',
      'actions',
      'node_documents',
      'stock_movements',
      'purchase_events',
      'node_categories',
      'categories',
      'nodes',
      'app_preferences',
      'restoration_journal_entries',
      'local_verification_entries',
      'inventories',
    ]) {
      await customStatement('DROP TABLE IF EXISTS $name');
    }
    await m.createAll();
    await _createReminderUniquenessIndexes();
    await _createSchema26Indexes();
    await _insertDefaultInventory();
    await customStatement('PRAGMA foreign_keys = ON');
  }

  /// Refuses the schema 26 migration when the source cannot be trusted,
  /// a restore is unfinished, the directory is not writable, or the volume
  /// cannot hold the safety copy. The base is left unchanged.
  ///
  /// A `pending` or `committed` journal does not block: the first means the
  /// restore was not applied, the second means it finished and still awaits
  /// acknowledgement. Only `db_ready` is incompatible, because the database
  /// was replaced and the media step is not finished.
  ///
  /// Read-only opening when migration is deferred is not implemented: a
  /// refusal keeps the schema 25 file and the application reports the cause.
  Future<void> _assertSchema26Preconditions() async {
    final path = await _mainDatabasePath();
    if (path == null) return;

    final integrity = await customSelect('PRAGMA integrity_check').get();
    if (integrity.length != 1 ||
        integrity.single.read<String>('integrity_check') != 'ok') {
      throw const SchemaMigrationException(
        'integrity check failed',
        userMessage: SchemaMigrationMessages.integrity,
      );
    }
    final foreignKeys = await customSelect('PRAGMA foreign_key_check').get();
    if (foreignKeys.isNotEmpty) {
      throw const SchemaMigrationException(
        'foreign key check failed',
        userMessage: SchemaMigrationMessages.integrity,
      );
    }

    final journal = await customSelect(
      'SELECT status FROM restoration_journal_entries',
    ).get();
    if (journal.any((row) => row.read<String>('status') == 'db_ready')) {
      throw const SchemaMigrationException(
        'restore unfinished',
        userMessage: SchemaMigrationMessages.restore,
      );
    }

    final directory = p.dirname(path);
    final probe = File(p.join(directory, '.inventory-write-probe'));
    try {
      probe.writeAsStringSync('ok', flush: true);
      probe.deleteSync();
    } on FileSystemException {
      throw const SchemaMigrationException(
        'directory not writable',
        userMessage: SchemaMigrationMessages.write,
      );
    }

    final measure = debugAvailableBytes ?? availableBytesOnVolume;
    final available = await measure(directory);
    if (available != null) {
      final baseBytes = File(path).lengthSync();
      if (available < schema26CopyBudget(baseBytes)) {
        throw const SchemaMigrationException(
          'insufficient space',
          userMessage: SchemaMigrationMessages.space,
        );
      }
    }
  }

  Future<String?> _mainDatabasePath() async {
    final main = (await customSelect('PRAGMA database_list').get()).firstWhere(
      (row) => row.read<String>('name') == 'main',
    );
    final file = main.read<String>('file');
    if (file.isEmpty) return null;
    return file;
  }

  /// The safety copy must exist and pass an integrity check before any
  /// schema change. A copy left by an earlier attempt is verified again.
  Future<void> _verifySchema26Copy() async {
    final path = await _mainDatabasePath();
    if (path == null) return;
    final copy = p.join(
      p.dirname(path),
      '${p.basenameWithoutExtension(path)}$preV26CopySuffix',
    );
    final file = File(copy);
    if (!file.existsSync() || file.lengthSync() == 0) {
      throw const SchemaMigrationException(
        'safety copy missing',
        userMessage: SchemaMigrationMessages.copy,
      );
    }
    final healthy = await _sqliteFileHealthy(copy);
    if (!healthy) {
      throw const SchemaMigrationException(
        'safety copy unreliable',
        userMessage: SchemaMigrationMessages.copy,
      );
    }
  }

  Future<bool> _sqliteFileHealthy(String file) async {
    var healthy = false;
    final executor = NativeDatabase(
      File(file),
      setup: (raw) {
        final integrity = raw.select('PRAGMA integrity_check');
        healthy =
            integrity.length == 1 &&
            integrity.first.values.first == 'ok';
      },
    );
    try {
      await executor.ensureOpen(_RawSchemaUser());
      return healthy;
    } on Exception {
      return false;
    } finally {
      await executor.close();
    }
  }

  /// File copy of the schema 25 base, kept for recovery. Taken once: a copy
  /// left by an interrupted attempt already holds the same schema 25 state,
  /// since the migration either commits entirely or leaves the base intact.
  /// Written under a temporary name and renamed once complete, so that an
  /// interrupted copy is never taken for a finished one.
  Future<void> _copyBeforeSchema26() async {
    final file = await _mainDatabasePath();
    if (file == null) return;
    final copy = p.join(
      p.dirname(file),
      '${p.basenameWithoutExtension(file)}$preV26CopySuffix',
    );
    if (File(copy).existsSync()) return;
    final partial = File('$copy.part');
    if (partial.existsSync()) partial.deleteSync();
    await customStatement(
      "VACUUM INTO '${partial.path.replaceAll("'", "''")}'",
    );
    partial.renameSync(copy);
  }

  /// One explicit transaction: new tables, `nodes` rebuild, documents
  /// carried over from `node_documents`, checks and `user_version`. Drift
  /// writes the version only after `onUpgrade`, outside any transaction, so
  /// the version is set here to commit with the data.
  ///
  /// `PRAGMA foreign_keys` is a no-op inside a transaction: it is switched
  /// off and verified before, otherwise dropping the old `nodes` during the
  /// rebuild would cascade into dependent tables.
  Future<void> _migrateToSchema26(Migrator m) async {
    await customStatement('PRAGMA foreign_keys = OFF');
    final enforced = await customSelect('PRAGMA foreign_keys').getSingle();
    if (enforced.read<int>('foreign_keys') != 0) {
      throw const SchemaMigrationException('foreign keys still enforced');
    }
    await transaction(() async {
      await _probe(MigrationStage.started);
      await m.createTable(documents);
      await m.createTable(acquisitions);
      await m.createTable(acquisitionLines);
      await m.createTable(acquisitionFieldStates);
      await m.createTable(documentLinks);
      await m.alterTable(TableMigration(nodes, newColumns: [nodes.hostNodeId]));
      await _createSchema26Indexes();
      await _probe(MigrationStage.nodesRebuilt);
      await _carryOverNodeDocuments();
      await _probe(MigrationStage.documentsCopied);
      await customStatement('DROP TABLE node_documents');
      final violations = await customSelect('PRAGMA foreign_key_check').get();
      if (violations.isNotEmpty) {
        throw SchemaMigrationException(
          'foreign key violations: ${violations.length}',
        );
      }
      final integrity = await customSelect('PRAGMA integrity_check').get();
      if (integrity.length != 1 ||
          integrity.single.read<String>('integrity_check') != 'ok') {
        throw const SchemaMigrationException('integrity check failed');
      }
      await customStatement('PRAGMA user_version = 26');
      await _probe(MigrationStage.beforeCommit);
    });
  }

  /// One document per distinct file (earliest row keeps its id), one link
  /// per former row (same id, node and order). Several former rows on the
  /// same file are the same original, never a merge of distinct files.
  Future<void> _carryOverNodeDocuments() async {
    const firstForPath = '(SELECT f.id FROM node_documents f '
        'WHERE f.rel_path = d.rel_path ORDER BY f.created_at, f.id LIMIT 1)';
    await customStatement(
      'INSERT INTO documents (id, inventory_id, rel_path, display_name, '
      'mime_type, byte_size, content_sha256, qualification, origin, '
      'source_ref, created_at, updated_at) '
      'SELECT d.id, d.inventory_id, d.rel_path, d.display_name, d.mime_type, '
      "d.byte_size, NULL, 'unqualified', 'migration', NULL, d.created_at, "
      'd.created_at FROM node_documents d WHERE d.id = $firstForPath',
    );
    await customStatement(
      'INSERT INTO document_links (id, inventory_id, document_id, node_id, '
      'acquisition_id, sort_index, created_at) '
      'SELECT d.id, d.inventory_id, $firstForPath, d.node_id, NULL, '
      'd.sort_index, d.created_at FROM node_documents d',
    );
    final counts = await customSelect(
      'SELECT (SELECT COUNT(*) FROM node_documents) AS rows_before, '
      '(SELECT COUNT(DISTINCT rel_path) FROM node_documents) AS files_before, '
      '(SELECT COUNT(*) FROM document_links) AS links_after, '
      '(SELECT COUNT(*) FROM documents) AS documents_after',
    ).getSingle();
    if (counts.read<int>('links_after') != counts.read<int>('rows_before') ||
        counts.read<int>('documents_after') !=
            counts.read<int>('files_before')) {
      throw const SchemaMigrationException('document count mismatch');
    }
  }

  Future<void> _probe(MigrationStage stage) async {
    final probe = migrationProbe;
    if (probe != null) await probe(stage, this);
  }

  Future<void> _createReminderUniquenessIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS reminders_node_uidx '
      'ON reminders (inventory_id, node_id) WHERE node_id IS NOT NULL',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS reminders_action_uidx '
      'ON reminders (inventory_id, action_id) WHERE action_id IS NOT NULL',
    );
  }

  /// Indexes of the schema 26 tables (partial ones cannot be declared).
  Future<void> _createSchema26Indexes() async {
    for (final statement in const [
      'CREATE UNIQUE INDEX IF NOT EXISTS documents_source_uidx '
          'ON documents (origin, source_ref) WHERE source_ref IS NOT NULL',
      'CREATE INDEX IF NOT EXISTS document_links_document_idx '
          'ON document_links (inventory_id, document_id)',
      'CREATE INDEX IF NOT EXISTS document_links_node_idx '
          'ON document_links (inventory_id, node_id, sort_index) '
          'WHERE node_id IS NOT NULL',
      'CREATE INDEX IF NOT EXISTS document_links_acquisition_idx '
          'ON document_links (inventory_id, acquisition_id, sort_index) '
          'WHERE acquisition_id IS NOT NULL',
      'CREATE UNIQUE INDEX IF NOT EXISTS document_links_node_uidx '
          'ON document_links (document_id, node_id) WHERE node_id IS NOT NULL',
      'CREATE UNIQUE INDEX IF NOT EXISTS document_links_acquisition_uidx '
          'ON document_links (document_id, acquisition_id) '
          'WHERE acquisition_id IS NOT NULL',
      'CREATE UNIQUE INDEX IF NOT EXISTS acquisitions_source_uidx '
          'ON acquisitions (origin, source_ref) WHERE source_ref IS NOT NULL',
      'CREATE INDEX IF NOT EXISTS acquisition_lines_acquisition_idx '
          'ON acquisition_lines (inventory_id, acquisition_id, sort_index)',
      'CREATE INDEX IF NOT EXISTS acquisition_lines_subject_idx '
          'ON acquisition_lines (inventory_id, subject_node_id) '
          'WHERE subject_node_id IS NOT NULL',
      'CREATE UNIQUE INDEX IF NOT EXISTS acquisition_field_states_uidx '
          "ON acquisition_field_states (acquisition_id, ifnull(line_id, ''), "
          'field)',
      'CREATE INDEX IF NOT EXISTS nodes_host_idx '
          'ON nodes (inventory_id, host_node_id) WHERE host_node_id IS NOT NULL',
    ]) {
      await customStatement(statement);
    }
  }

  Future<void> _insertDefaultInventory() {
    final now = DateTime.now().toUtc().toIso8601String();
    return into(inventories).insert(
      InventoriesCompanion.insert(
        id: _defaultInventoryId,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<String?> readVerificationValue() async {
    final entry = await (select(
      localVerificationEntries,
    )..where((entry) => entry.id.equals(_verificationId))).getSingleOrNull();
    return entry?.value;
  }

  Future<void> saveVerificationValue(String value) async {
    await into(localVerificationEntries).insertOnConflictUpdate(
      LocalVerificationEntriesCompanion(
        id: const Value(_verificationId),
        value: Value(value),
      ),
    );
  }
}

/// Stages of the schema 26 migration, all inside its single transaction.
enum MigrationStage { started, nodesRebuilt, documentsCopied, beforeCommit }

typedef MigrationProbe =
    Future<void> Function(MigrationStage stage, InventoryDatabase database);

/// The schema 26 migration could not complete; the base stays at 25.
class SchemaMigrationException implements Exception {
  const SchemaMigrationException(this.message, {this.userMessage});

  final String message;

  /// French sentence for the opening screen, when the refusal has one.
  final String? userMessage;

  @override
  String toString() => 'SchemaMigrationException: $message';
}

/// User-facing causes. Kept beside the exception so the database layer does
/// not depend on presentation strings; the application maps them.
abstract final class SchemaMigrationMessages {
  static const integrity = 'integrity';
  static const restore = 'restore';
  static const space = 'space';
  static const write = 'write';
  static const copy = 'copy';
}

class _RawSchemaUser implements QueryExecutorUser {
  @override
  int get schemaVersion => 25;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
