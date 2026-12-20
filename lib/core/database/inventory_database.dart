import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../profiles/inventory_profile.dart';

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
    'CHECK (id <> parent_id)',
    'CHECK (length(name) > 0)',
    "CHECK (space IN ('goods', 'stock', 'to_buy'))",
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

/// Supporting documents attached to a goods item (M4.2-B). Files stay on disk.
@DataClassName('NodeDocumentRow')
@TableIndex(
  name: 'node_documents_node_idx',
  columns: {#inventoryId, #nodeId, #sortIndex},
)
class NodeDocuments extends Table {
  TextColumn get id => text()();

  TextColumn get inventoryId =>
      text().references(Inventories, #id, onDelete: KeyAction.restrict)();

  TextColumn get nodeId => text()();

  /// Original display name when available.
  TextColumn get displayName => text()();

  /// Relative path under app support (`documents/….ext`).
  TextColumn get relPath => text()();

  TextColumn get mimeType => text()();

  IntColumn get byteSize => integer()();

  IntColumn get sortIndex => integer().withDefault(const Constant(0))();

  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (inventory_id, node_id) '
        'REFERENCES nodes (inventory_id, id) ON DELETE CASCADE',
    'CHECK (length(display_name) > 0)',
    'CHECK (length(rel_path) > 0)',
    'CHECK (typeof(byte_size) = \'integer\' AND byte_size > 0)',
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
    NodeDocuments,
  ],
)
class InventoryDatabase extends _$InventoryDatabase {
  InventoryDatabase([QueryExecutor? executor, String name = 'inventory'])
    : super(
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
    : super(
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

  static const _defaultInventoryId = '00000000-0000-4000-8000-000000000001';

  static const _verificationId = 1;

  @override
  int get schemaVersion => 25;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createReminderUniquenessIndexes();
      await _insertDefaultInventory();
    },
    onUpgrade: (m, from, to) async {
      // V3-ARCH-04-C2: intermediate development upgrades below 20 are abandoned.
      // Official continuity for those is backup restore into the current schema.
      if (from < 20) {
        await _recreateCurrentSchema(m);
        return;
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
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Drop every business table and rebuild the current Drift schema.
  Future<void> _recreateCurrentSchema(Migrator m) async {
    await customStatement('PRAGMA foreign_keys = OFF');
    for (final name in const [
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
    await _insertDefaultInventory();
    await customStatement('PRAGMA foreign_keys = ON');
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
