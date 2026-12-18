import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;

import '../database/inventory_database.dart';
import 'action_models.dart';
import 'inventory_exception.dart';
import 'inventory_models.dart';
import 'inventory_name.dart';
import 'permanent_roots.dart';
import 'purchase_models.dart';
import 'reminder_models.dart';
import 'reminder_policy.dart';
import 'stock_quantity.dart';
import 'system_locations.dart';
import 'title_orthography.dart';
import 'uuid_generator.dart';

/// Optional OS reconciliation after reminder domain mutations (outside SQLite).
typedef ReminderScheduleHook = Future<void> Function(
  ReminderScheduleRequest request,
);

class ReminderScheduleRequest {
  const ReminderScheduleRequest({
    this.reconcileIds = const [],
    this.cancelIds = const [],
    this.reconcileAll = false,
    this.cancelAll = false,
  });

  final List<String> reconcileIds;
  final List<String> cancelIds;
  final bool reconcileAll;
  final bool cancelAll;
}

/// Single entry point for every inventory change. Each public operation runs
/// in one SQLite transaction: a domain or SQL failure leaves data unchanged.
class InventoryEngine {
  InventoryEngine(
    this._db, {
    DateTime Function()? clock,
    String Function()? generateId,
    ReminderScheduleHook? onReminderSchedule,
  }) : _clock = clock ?? DateTime.now,
       _generateId = generateId ?? generateUuidV4,
       _onReminderSchedule = onReminderSchedule;

  static const defaultItemQuantity = 1;
  static const maxNameLength = InventoryName.maxLength;
  static const _sqliteConstraintResultCode = 19;

  final InventoryDatabase _db;
  final DateTime Function() _clock;
  final String Function() _generateId;
  final ReminderScheduleHook? _onReminderSchedule;

  /// Presentation surfaces (bell pill, etc.) — no métier effect.
  void Function()? onReminderSurfaceChanged;

  // Hierarchy reads.

  Future<InventoryNode> getNode(String nodeId) =>
      _run(() async => _toNode(await _requireNode(nodeId)));

  /// Active root locations. Defaults to [InventorySpace.goods] so V1 callers
  /// keep seeing the Biens hierarchy after migration.
  Future<List<InventoryNode>> getRootLocations({
    InventorySpace space = InventorySpace.goods,
  }) => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.nodes)
              ..where(
                (node) =>
                    node.inventoryId.equals(inventoryId) &
                    node.parentId.isNull() &
                    node.space.equals(space.storageValue) &
                    node.nodeType.equals(NodeType.location.storageValue) &
                    node.status.equals(NodeStatus.active.storageValue),
              )
              ..orderBy(_bySiblingOrder))
            .get();
    return rows.map(_toNode).toList();
  });

  /// Ensures the permanent root location for [space] exists and is the sole
  /// active root. Existing orphan roots are reparented under it (ids kept).
  /// Idempotent across launches; does not rename an already-present root.
  Future<InventoryNode> ensurePermanentRoot({
    InventorySpace space = InventorySpace.goods,
  }) => _run(() => _ensurePermanentRoot(space));

  Future<List<InventoryNode>> getChildren(String parentId) => _run(() async {
    final parent = await _requireNode(parentId);
    _requireActive(parent);
    final rows =
        await (_db.select(_db.nodes)
              ..where(
                (node) =>
                    node.inventoryId.equals(parent.inventoryId) &
                    node.parentId.equals(parentId) &
                    node.status.equals(NodeStatus.active.storageValue),
              )
              ..orderBy(_bySiblingOrder))
            .get();
    final nodes = rows.map(_toNode).toList();
    if (parentId != PermanentRoots.goodsId) return nodes;
    // V4-ACT-03: hide empty « À classer » under Inventaire.
    final visible = <InventoryNode>[];
    for (final node in nodes) {
      if (SystemLocations.isUnfiledGoodsId(node.id) &&
          !await _hasActiveChildren(node.id)) {
        continue;
      }
      visible.add(node);
    }
    return visible;
  });

  /// Ensures the system « À classer » location under Inventaire (V4-ACT-03).
  ///
  /// Idempotent: stable id, fixed name, sibling order 0 when present.
  Future<InventoryNode> ensureUnfiledGoodsLocation() =>
      _run(_ensureUnfiledGoodsLocation);

  /// Parent id for automatic goods creation without a chosen location (ACT-05).
  Future<String> resolveAutomaticGoodsParentId() => _run(() async {
    final location = await _ensureUnfiledGoodsLocation();
    return location.id;
  });

  /// Active goods item / item_container whose uniqueness key matches [name].
  Future<InventoryNode?> findGoodsNameConflict(
    String name, {
    String? excludingNodeId,
  }) => _run(
    () => _findGoodsNameConflict(name, excludingNodeId: excludingNodeId),
  );

  /// All active goods items / item_containers matching [name] (V4-ACT-05).
  ///
  /// Used by the future Action sheet to propose an explicit association or
  /// refuse a duplicate. Never auto-associates. Historical twins are listed
  /// without mutation.
  Future<List<GoodsNameMatch>> listGoodsNameMatches(String name) =>
      _run(() => _listGoodsNameMatches(name));

  /// Clears [InventoryNode.awaitingSheetConsultation] permanently (V4-ACT-05 §3.8).
  Future<InventoryNode> markNodeSheetConsulted(String nodeId) => _run(() async {
    final row = await _requireNode(nodeId);
    if (!row.awaitingSheetConsultation) return _toNode(row);
    await _writeNode(
      nodeId,
      const NodesCompanion(awaitingSheetConsultation: Value(false)),
    );
    return _toNode(await _requireNode(nodeId));
  });

  /// Clears [InventoryAction.awaitingSheetConsultation] permanently.
  Future<InventoryAction> markActionSheetConsulted(String actionId) =>
      _run(() async {
        final row = await _requireAction(actionId);
        if (!row.awaitingSheetConsultation) return _toAction(row);
        await (_db.update(
          _db.inventoryActions,
        )..where((a) => a.id.equals(actionId))).write(
          const InventoryActionsCompanion(
            awaitingSheetConsultation: Value(false),
          ),
        );
        return _toAction(await _requireAction(actionId));
      });

  /// Ancestors ordered from the root location to the direct parent.
  Future<List<InventoryNode>> getAncestors(String nodeId) => _run(() async {
    final node = await _requireNode(nodeId);
    _requireActive(node);
    final chain = await _validatedChain(node);
    return chain.skip(1).toList().reversed.map(_toNode).toList();
  });

  /// Full physical path ordered from the root location to [nodeId].
  Future<List<InventoryNode>> getPath(String nodeId) => _run(() async {
    final node = await _requireNode(nodeId);
    _requireActive(node);
    final chain = await _validatedChain(node);
    return chain.reversed.map(_toNode).toList();
  });

  /// Financial totals for each [nodeIds] root: own financial value (items) plus
  /// every active financial descendant. Independent of UI expansion. Sentimental
  /// values are ignored. Overflow is reported per root without wrapping.
  Future<Map<String, SubtreeFinancialTotal>> getSubtreeFinancialTotals(
    Iterable<String> nodeIds,
  ) => _run(() async {
    final ids = [
      ...{...nodeIds},
    ];
    if (ids.isEmpty) return {};

    final inventoryId = await _requireInventoryId();
    final valuesSql = ids.map((_) => '(?)').join(', ');
    final variables = <Variable>[
      for (final id in ids) Variable.withString(id),
      Variable.withString(inventoryId),
      Variable.withString(inventoryId),
    ];

    final rows = await _db
        .customSelect(
          '''
      WITH RECURSIVE
      roots(root_id) AS (VALUES $valuesSql),
      tree(root_id, id, visited) AS (
        SELECT r.root_id, n.id, '|' || hex(CAST(n.id AS BLOB)) || '|'
        FROM roots AS r
        JOIN nodes AS n ON n.id = r.root_id
        WHERE n.inventory_id = ? AND n.status = 'active'
        UNION ALL
        SELECT t.root_id, child.id,
               t.visited || hex(CAST(child.id AS BLOB)) || '|'
        FROM tree AS t
        JOIN nodes AS child ON child.parent_id = t.id
        WHERE child.inventory_id = ?
          AND child.status = 'active'
          AND instr(
            t.visited,
            '|' || hex(CAST(child.id AS BLOB)) || '|'
          ) = 0
      )
      SELECT t.root_id AS root_id,
             n.financial_value_cents AS unit_cents,
             n.quantity AS quantity
      FROM tree AS t
      JOIN nodes AS n ON n.id = t.id
      WHERE n.value_mode = 'financial'
        AND n.financial_value_cents IS NOT NULL
        AND n.quantity IS NOT NULL
        AND n.node_type IN ('item', 'item_container')
      ''',
          variables: variables,
          readsFrom: {_db.nodes},
        )
        .get();

    final contributions = <String, List<({int unit, int quantity})>>{
      for (final id in ids) id: <({int unit, int quantity})>[],
    };
    for (final row in rows) {
      final rootId = row.read<String>('root_id');
      final list = contributions[rootId];
      if (list == null) continue;
      list.add((
        unit: row.read<int>('unit_cents'),
        quantity: row.read<int>('quantity'),
      ));
    }

    final result = <String, SubtreeFinancialTotal>{};
    for (final id in ids) {
      final items = contributions[id] ?? const [];
      if (items.isEmpty) {
        result[id] = const SubtreeFinancialNone();
        continue;
      }
      try {
        var sum = 0;
        for (final item in items) {
          final line = FinancialValuation(
            item.unit,
          ).totalForQuantity(item.quantity);
          sum = _addCents(sum, line);
        }
        result[id] = SubtreeFinancialAmount(sum);
      } on InventoryException catch (error) {
        if (error.code != InventoryErrorCode.financialTotalOverflow) rethrow;
        result[id] = const SubtreeFinancialOverflow();
      }
    }
    return result;
  });

  /// Finds active nodes using intersecting filters. A branch includes its
  /// descendants, not the branch node itself.
  Future<InventorySearchResponse> searchNodes(
    InventorySearchCriteria criteria,
  ) => _run(() async {
    final inventoryId = await _requireInventoryId();
    final branchId = criteria.branchId;
    List<InventoryNode>? branchPath;
    if (branchId != null) {
      final branch = await _requireNode(branchId);
      if (branch.inventoryId != inventoryId) {
        throw const InventoryException(InventoryErrorCode.inventoryMismatch);
      }
      _requireActive(branch);
      if (!_nodeType(branch).canContain) {
        throw const InventoryException(InventoryErrorCode.parentCannotContain);
      }
      if (InventorySpace.parse(branch.space) != criteria.space) {
        throw const InventoryException(InventoryErrorCode.spaceMismatch);
      }
      branchPath = (await _validatedChain(
        branch,
      )).reversed.map(_toNode).toList();
    }
    final variables = <Variable>[];
    final branchCte = branchId == null
        ? ''
        : '''
          descendants(id) AS (
            SELECT id FROM nodes
            WHERE inventory_id = ? AND parent_id = ? AND status = 'active'
              AND space = ?
            UNION
            SELECT child.id FROM nodes AS child
            JOIN descendants AS d ON child.parent_id = d.id
            WHERE child.inventory_id = ? AND child.status = 'active'
              AND child.space = ?
          ),
        ''';
    if (branchId != null) {
      variables.addAll([
        Variable.withString(inventoryId),
        Variable.withString(branchId),
        Variable.withString(criteria.space.storageValue),
        Variable.withString(inventoryId),
        Variable.withString(criteria.space.storageValue),
      ]);
    }
    final filters = <String>[
      'n.inventory_id = ?',
      "n.status = 'active'",
      'n.space = ?',
    ];
    variables.add(Variable.withString(inventoryId));
    variables.add(Variable.withString(criteria.space.storageValue));
    final name = criteria.name.trim();
    Set<String>? displayMatchIds;
    if (name.isNotEmpty) {
      displayMatchIds = await _idsMatchingDisplayName(
        inventoryId: inventoryId,
        space: criteria.space,
        query: name,
      );
      if (displayMatchIds.isEmpty) {
        filters.add('moor_contains(n.name, ?, 0) = 1');
        variables.add(Variable.withString(name));
      } else {
        final placeholders = List.filled(
          displayMatchIds.length,
          '?',
        ).join(', ');
        filters.add(
          '(moor_contains(n.name, ?, 0) = 1 OR n.id IN ($placeholders))',
        );
        variables.add(Variable.withString(name));
        for (final id in displayMatchIds) {
          variables.add(Variable.withString(id));
        }
      }
    }
    if (criteria.type case final type?) {
      filters.add('n.node_type = ?');
      variables.add(Variable.withString(type.storageValue));
    }
    if (branchId != null) {
      filters.add('n.id IN (SELECT id FROM descendants)');
    }
    variables.add(Variable.withString(inventoryId));

    final rows = await _db
        .customSelect(
          '''
      WITH RECURSIVE
      $branchCte
      matches AS (
        SELECT n.id, n.name, n.node_type, n.quantity, n.parent_id,
               n.value_mode, n.financial_value_cents, n.sentimental_value
        FROM nodes AS n
        WHERE ${filters.join(' AND ')}
      ),
      paths(target_id, parent_id, node_type, full_path, visited) AS (
        SELECT m.id, m.parent_id, m.node_type, m.name,
               '|' || hex(CAST(m.id AS BLOB)) || '|'
        FROM matches AS m
        UNION ALL
        SELECT p.target_id, parent.parent_id, parent.node_type,
               parent.name || ' → ' || p.full_path,
               p.visited || hex(CAST(parent.id AS BLOB)) || '|'
        FROM paths AS p
        JOIN nodes AS parent ON parent.id = p.parent_id
          AND parent.inventory_id = ?
        WHERE parent.status = 'active'
          AND parent.node_type IN ('location', 'item_container')
          AND instr(p.visited, '|' || hex(CAST(parent.id AS BLOB)) || '|') = 0
      )
      SELECT m.id, m.name, m.node_type, m.quantity, p.full_path,
             m.value_mode, m.financial_value_cents, m.sentimental_value
      FROM matches AS m
      LEFT JOIN paths AS p ON p.target_id = m.id
        AND p.parent_id IS NULL AND p.node_type = 'location'
      ORDER BY m.name COLLATE NOCASE, m.id
      ''',
          variables: variables,
          readsFrom: {_db.nodes},
        )
        .get();
    final results = <InventorySearchResult>[];
    for (final row in rows) {
      final id = row.read<String>('id');
      // Hide empty system « À classer » from search (same rule as getChildren).
      if (SystemLocations.isUnfiledGoodsId(id) &&
          !await _hasActiveChildren(id)) {
        continue;
      }
      final path = row.readNullable<String>('full_path');
      if (path == null) {
        throw const InventoryException(InventoryErrorCode.invalidHierarchy);
      }
      final type = _parse(
        NodeType.values,
        (value) => value.storageValue,
        row.read<String>('node_type'),
      );
      results.add(
        InventorySearchResult(
          nodeId: id,
          name: row.read<String>('name'),
          type: type,
          quantity: row.readNullable<int>('quantity'),
          path: path,
          valuation: type.isItem
              ? _valuationFromColumns(
                  row.readNullable<String>('value_mode'),
                  row.readNullable<int>('financial_value_cents'),
                  row.readNullable<int>('sentimental_value'),
                )
              : null,
        ),
      );
    }
    return InventorySearchResponse(results: results, branchPath: branchPath);
  });

  /// Minimal history of withdrawn items, most recent first.
  Future<List<InventoryNode>> getWithdrawnItems({
    InventorySpace space = InventorySpace.goods,
  }) => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.nodes)
              ..where(
                (node) =>
                    node.inventoryId.equals(inventoryId) &
                    node.space.equals(space.storageValue) &
                    node.status.equals(NodeStatus.withdrawn.storageValue),
              )
              ..orderBy([
                (node) => OrderingTerm.desc(node.withdrawnAt),
                (node) => OrderingTerm.asc(node.id),
              ]))
            .get();
    return rows.map(_toNode).toList();
  });

  // Node writes.

  /// Creates a node. Item types default to quantity 1 with no price set.
  /// Defaults to [InventorySpace.goods] for V1 callers.
  ///
  /// Stock products always start at [StockLevel.full]. Optional
  /// [stockReference] is a simple total hint (not a unit of measure).
  ///
  /// To-buy needs store [quantity] as remaining and [desiredQuantity] as the
  /// wished count (both start equal). Optional [targetPriceCents] is a unit
  /// target, not a paid price or goods valuation.

  Future<InventoryNode> createNode({
    required String name,
    required NodeType type,
    InventorySpace space = InventorySpace.goods,
    String? parentId,
    String? condition,
    int? quantity,
    NodeValuation? valuation,
    int? stockReference,
    int? targetPriceCents,
    String? barcodeRef,
    String? purchaseDate,
    int? purchasePriceCents,
    String? purchasePlace,
    ItemObjective objective = ItemObjective.none,
    String? photoRelPath,
    String? iconKey,
    bool awaitingSheetConsultation = false,
  }) => _run(() async {
    final normalizedName = InventoryName.normalizeForStorage(name);
    final isStock = space == InventorySpace.stock;
    final isToBuy = space == InventorySpace.toBuy;
    final isStockProduct = isStock && type == NodeType.item;
    final isStockContainer = isStock && type == NodeType.itemContainer;
    final isToBuyNeed = isToBuy && type == NodeType.item;

    if (isStock || isToBuy) {
      if (valuation != null) {
        throw const InventoryException(InventoryErrorCode.requiresItem);
      }
    }
    if (isStock) {
      if (!isStockProduct && quantity != null) {
        throw const InventoryException(InventoryErrorCode.requiresItem);
      }
      if (!isStockProduct && stockReference != null) {
        throw const InventoryException(InventoryErrorCode.requiresItem);
      }
    } else if (isToBuy) {
      if (!isToBuyNeed && (quantity != null || targetPriceCents != null)) {
        throw const InventoryException(InventoryErrorCode.requiresItem);
      }
      if (stockReference != null) {
        throw const InventoryException(InventoryErrorCode.requiresItem);
      }
    } else if (!type.isItem && (quantity != null || valuation != null)) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    if (isStockProduct && stockReference != null && stockReference < 1) {
      throw const InventoryException(InventoryErrorCode.invalidQuantity);
    }
    if (targetPriceCents != null &&
        (!isToBuyNeed || targetPriceCents < 0)) {
      throw const InventoryException(InventoryErrorCode.invalidFinancialValue);
    }
    final isGoodsItem = space == InventorySpace.goods && type.isItem;
    if (!isGoodsItem &&
        (barcodeRef != null ||
            purchaseDate != null ||
            purchasePriceCents != null ||
            purchasePlace != null ||
            photoRelPath != null ||
            objective != ItemObjective.none)) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    if (isGoodsItem) {
      _validateGoodsAdvanced(
        purchaseDate: purchaseDate,
        purchasePriceCents: purchasePriceCents,
      );
    }

    final int? itemQuantity;
    final int? desiredQuantity;
    final NodeValuation? itemValuation;
    if (isStockProduct) {
      itemQuantity = StockLevel.full.storageQuarters;
      desiredQuantity = null;
      itemValuation = null;
    } else if (isToBuyNeed) {
      itemQuantity = quantity ?? defaultItemQuantity;
      desiredQuantity = itemQuantity;
      itemValuation = null;
      _validateQuantity(itemQuantity);
    } else if (isStockContainer ||
        type == NodeType.location ||
        (isToBuy && type == NodeType.itemContainer)) {
      itemQuantity = null;
      desiredQuantity = null;
      itemValuation = null;
    } else {
      itemQuantity = type.isItem ? (quantity ?? defaultItemQuantity) : null;
      desiredQuantity = null;
      itemValuation = type.isItem ? valuation : null;
      if (itemQuantity != null) _validateQuantity(itemQuantity);
      if (itemValuation != null) _validateValuation(itemValuation);
      if (itemQuantity != null && itemValuation != null) {
        _validateFinancialTotal(itemValuation, itemQuantity);
      }
    }

    final inventoryId = await _requireInventoryId();
    // Permanent root is the only parentId-null location; all creates nest under
    // an existing containment node (typically the permanent root).
    if (parentId == null) {
      throw const InventoryException(InventoryErrorCode.parentRequired);
    }
    await _requireValidParent(parentId, inventoryId, childSpace: space);
    _rejectGoodsSimpleUnderPermanentRoot(
      space: space,
      type: type,
      parentId: parentId,
    );
    await _requireUniqueGoodsName(
      space: space,
      type: type,
      name: normalizedName,
    );

    final id = _generateId();
    final now = _timestamp();
    final siblingOrder = await _nextSiblingOrder(
      inventoryId: inventoryId,
      space: space,
      parentId: parentId,
    );
    await _db
        .into(_db.nodes)
        .insert(
          NodesCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            parentId: Value(parentId),
            space: Value(space.storageValue),
            name: normalizedName,
            nodeType: type.storageValue,
            quantity: Value(itemQuantity),
            condition: Value(_normalizeOptional(condition)),
            valueMode: Value(_valueMode(itemValuation)),
            financialValueCents: Value(_financialCents(itemValuation)),
            sentimentalValue: Value(_sentimentalRating(itemValuation)),
            stockUnit: Value(isStockProduct ? stockUnitSentinel : null),
            stockReference: Value(isStockProduct ? stockReference : null),
            desiredQuantity: Value(desiredQuantity),
            targetPriceCents: Value(isToBuyNeed ? targetPriceCents : null),
            siblingOrder: Value(siblingOrder),
            barcodeRef: Value(
              isGoodsItem ? _normalizeOptional(barcodeRef) : null,
            ),
            purchaseDate: Value(isGoodsItem ? purchaseDate : null),
            purchasePriceCents: Value(isGoodsItem ? purchasePriceCents : null),
            purchasePlace: Value(
              isGoodsItem ? _normalizeOptional(purchasePlace) : null,
            ),
            objective: Value(
              isGoodsItem ? objective.storageValue : ItemObjective.none.storageValue,
            ),
            photoRelPath: Value(
              isGoodsItem ? _normalizeOptional(photoRelPath) : null,
            ),
            iconKey: Value(_normalizeOptional(iconKey)),
            awaitingSheetConsultation: Value(awaitingSheetConsultation),
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (isStockProduct) {
      await _insertStockMovement(
        inventoryId: inventoryId,
        nodeId: id,
        type: StockMovementType.initial,
        deltaQuarters: StockLevel.full.storageQuarters,
        balanceAfterQuarters: StockLevel.full.storageQuarters,
        unit: stockUnitSentinel,
        createdAt: now,
      );
    }
    if (isGoodsItem && objective != ItemObjective.none) {
      await _ensureObjectiveAction(id, objective);
    }
    return _toNode(await _requireNode(id));
  });

  /// Replaces general properties and an optional item quantity atomically.
  Future<InventoryNode> updateDetails(
    String nodeId, {
    required String name,
    String? condition,
    int? quantity,
    String? iconKey,
  }) async {
    final outcome = await _run(() async {
      final node = await _requireNode(nodeId);
      _requireActive(node);
      final normalizedName = InventoryName.normalizeForStorage(
        name,
        existingStored: node.name,
      );
      if (quantity != null) {
        // The outer transaction also rolls back this quantity if the text fails.
        await updateQuantity(nodeId, quantity);
      }
      await _writeNode(
        nodeId,
        NodesCompanion(
          name: Value(normalizedName),
          condition: Value(_normalizeOptional(condition)),
          iconKey: Value(_normalizeOptional(iconKey)),
        ),
      );
      return (
        node: _toNode(await _requireNode(nodeId)),
        schedule: normalizedName == node.name
            ? null
            : await _reconcileRemindersTargeting(nodeId),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  Future<InventoryNode> updateQuantity(String nodeId, int quantity) =>
      _run(() async {
        final node = await _requireActiveItem(nodeId);
        final space = InventorySpace.parse(node.space);
        if (space == InventorySpace.stock || space == InventorySpace.toBuy) {
          // Stock: movements only. To-buy: [updateToBuyNeed].
          throw const InventoryException(InventoryErrorCode.invalidQuantity);
        }
        _validateQuantity(quantity);
        final valuation = _toValuation(node);
        if (valuation != null) {
          _validateFinancialTotal(valuation, quantity);
        }
        await _writeNode(node.id, NodesCompanion(quantity: Value(quantity)));
        return _toNode(await _requireNode(nodeId));
      });

  /// Updates an active to-buy need (name, parent, remaining qty, target price).
  Future<InventoryNode> updateToBuyNeed(
    String nodeId, {
    required String name,
    String? parentId,
    required int remainingQuantity,
    int? targetPriceCents,
    String? iconKey,
  }) => _run(() async {
    final node = await _requireToBuyNeed(nodeId);
    final normalizedName = InventoryName.normalizeForStorage(
      name,
      existingStored: node.name,
    );
    _validateQuantity(remainingQuantity);
    if (targetPriceCents != null && targetPriceCents < 0) {
      throw const InventoryException(InventoryErrorCode.invalidFinancialValue);
    }
    var desired = node.desiredQuantity!;
    if (desired == node.quantity) {
      // Never partially acquired: keep desired aligned with remaining.
      desired = remainingQuantity;
    } else if (remainingQuantity > desired) {
      desired = remainingQuantity;
    }
    if (parentId != node.parentId) {
      await _writeMove(nodeId, parentId);
    }
    await _writeNode(
      nodeId,
      NodesCompanion(
        name: Value(normalizedName),
        quantity: Value(remainingQuantity),
        desiredQuantity: Value(desired),
        targetPriceCents: Value(targetPriceCents),
        iconKey: Value(_normalizeOptional(iconKey)),
      ),
    );
    return _toNode(await _requireNode(nodeId));
  });

  /// Records a purchase against an active need and places goods/stock.
  ///
  /// Stock destination never converts purchase count into Stock levels
  /// (M2.1-C / D03 explicit link). Paid price is ledger-only (D06).
  Future<InventoryNode> acquireNeed(
    String needId, {
    required int quantity,
    required InventorySpace destinationSpace,
    String? destinationParentId,
    String? existingStockProductId,
    StockAcquireMode stockMode = StockAcquireMode.createNew,
    int? paidPriceCents,
    NodeValuation? goodsValuation,
  }) async {
    final outcome = await _run(() async {
    final need = await _requireToBuyNeed(needId);
    if (quantity < 1 || quantity > need.quantity!) {
      throw const InventoryException(
        InventoryErrorCode.invalidPurchaseQuantity,
      );
    }
    if (paidPriceCents != null && paidPriceCents < 0) {
      throw const InventoryException(InventoryErrorCode.invalidFinancialValue);
    }
    if (destinationSpace != InventorySpace.goods &&
        destinationSpace != InventorySpace.stock) {
      throw const InventoryException(
        InventoryErrorCode.invalidPurchaseDestination,
      );
    }

    final inventoryId = need.inventoryId;
    final now = _timestamp();
    late final String destinationNodeId;
    String? resolvedParentId = destinationParentId;

    if (destinationSpace == InventorySpace.goods) {
      if (goodsValuation != null) {
        _validateValuation(goodsValuation);
        _validateFinancialTotal(goodsValuation, quantity);
      }
      if (destinationParentId == null) {
        throw const InventoryException(InventoryErrorCode.parentRequired);
      }
      await _requireValidParent(
        destinationParentId,
        inventoryId,
        childSpace: InventorySpace.goods,
      );
      _rejectGoodsSimpleUnderPermanentRoot(
        space: InventorySpace.goods,
        type: NodeType.item,
        parentId: destinationParentId,
      );
      await _requireUniqueGoodsName(
        space: InventorySpace.goods,
        type: NodeType.item,
        name: need.name,
      );
      destinationNodeId = _generateId();
      final goodsOrder = await _nextSiblingOrder(
        inventoryId: inventoryId,
        space: InventorySpace.goods,
        parentId: destinationParentId,
      );
      await _db
          .into(_db.nodes)
          .insert(
            NodesCompanion.insert(
              id: destinationNodeId,
              inventoryId: inventoryId,
              parentId: Value(destinationParentId),
              space: Value(InventorySpace.goods.storageValue),
              name: need.name,
              nodeType: NodeType.item.storageValue,
              quantity: Value(quantity),
              condition: const Value(null),
              valueMode: Value(_valueMode(goodsValuation)),
              financialValueCents: Value(_financialCents(goodsValuation)),
              sentimentalValue: Value(_sentimentalRating(goodsValuation)),
              stockUnit: const Value(null),
              stockReference: const Value(null),
              desiredQuantity: const Value(null),
              targetPriceCents: const Value(null),
              siblingOrder: Value(goodsOrder),
              objective: Value(ItemObjective.none.storageValue),
              awaitingSheetConsultation: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      if (stockMode == StockAcquireMode.createNew) {
        if (existingStockProductId != null) {
          throw const InventoryException(
            InventoryErrorCode.invalidPurchaseDestination,
          );
        }
        if (destinationParentId == null) {
          throw const InventoryException(InventoryErrorCode.parentRequired);
        }
        await _requireValidParent(
          destinationParentId,
          inventoryId,
          childSpace: InventorySpace.stock,
        );
        destinationNodeId = _generateId();
        final stockOrder = await _nextSiblingOrder(
          inventoryId: inventoryId,
          space: InventorySpace.stock,
          parentId: destinationParentId,
        );
        await _db
            .into(_db.nodes)
            .insert(
              NodesCompanion.insert(
                id: destinationNodeId,
                inventoryId: inventoryId,
                parentId: Value(destinationParentId),
                space: Value(InventorySpace.stock.storageValue),
                name: need.name,
                nodeType: NodeType.item.storageValue,
                quantity: Value(StockLevel.full.storageQuarters),
                  condition: const Value(null),
                valueMode: const Value(null),
                financialValueCents: const Value(null),
                sentimentalValue: const Value(null),
                stockUnit: const Value(stockUnitSentinel),
                stockReference: const Value(null),
                desiredQuantity: const Value(null),
                targetPriceCents: const Value(null),
                siblingOrder: Value(stockOrder),
                awaitingSheetConsultation: const Value(true),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await _insertStockMovement(
          inventoryId: inventoryId,
          nodeId: destinationNodeId,
          type: StockMovementType.initial,
          deltaQuarters: StockLevel.full.storageQuarters,
          balanceAfterQuarters: StockLevel.full.storageQuarters,
          unit: stockUnitSentinel,
          createdAt: now,
        );
      } else {
        final productId = existingStockProductId;
        if (productId == null) {
          throw const InventoryException(
            InventoryErrorCode.invalidPurchaseDestination,
          );
        }
        final product = await _requireStockProduct(productId);
        if (product.inventoryId != inventoryId) {
          throw const InventoryException(InventoryErrorCode.inventoryMismatch);
        }
        destinationNodeId = product.id;
        resolvedParentId = product.parentId;
        if (stockMode == StockAcquireMode.resetToFull) {
          final oldQ =
              StockLevel.fromStoredQuarters(product.quantity!).storageQuarters;
          final newQ = StockLevel.full.storageQuarters;
          if (oldQ != newQ) {
            await _writeNode(
              product.id,
              NodesCompanion(quantity: Value(newQ)),
            );
            await _insertStockMovement(
              inventoryId: inventoryId,
              nodeId: product.id,
              type: StockMovementType.correct,
              deltaQuarters: newQ - oldQ,
              balanceAfterQuarters: newQ,
              unit: stockUnitSentinel,
              createdAt: now,
            );
            await _applyStockLevelReminderSideEffects(
              nodeId: product.id,
              oldQuarters: oldQ,
              newQuarters: newQ,
            );
          }
        }
      }
    }

    final remaining = need.quantity! - quantity;
    final complete = remaining == 0;
    ReminderScheduleRequest? schedule;
    if (complete) {
      schedule = await _deleteReminderForNodeId(needId);
    }
    await _writeNode(
      needId,
      NodesCompanion(
        quantity: Value(remaining),
        status: Value(
          complete
              ? NodeStatus.acquired.storageValue
              : NodeStatus.active.storageValue,
        ),
        parentId: complete ? const Value(null) : const Value.absent(),
      ),
    );
    await _insertPurchaseEvent(
      inventoryId: inventoryId,
      needNodeId: needId,
      type: PurchaseEventType.acquire,
      quantity: quantity,
      targetPriceCents: need.targetPriceCents,
      paidPriceCents: paidPriceCents,
      destinationSpace: destinationSpace,
      destinationNodeId: destinationNodeId,
      destinationParentId: resolvedParentId,
      createdAt: now,
    );
    return (
      node: _toNode(await _requireNode(needId)),
      schedule: schedule,
    );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Abandons an active to-buy need (D04). No goods/stock are created.
  Future<InventoryNode> abandonNeed(String needId) async {
    final outcome = await _run(() async {
    final need = await _requireToBuyNeed(needId);
    final remaining = need.quantity!;
    final now = _timestamp();
    final schedule = await _deleteReminderForNodeId(needId);
    await _writeNode(
      needId,
      NodesCompanion(
        status: Value(NodeStatus.abandoned.storageValue),
        parentId: const Value(null),
      ),
    );
    await _insertPurchaseEvent(
      inventoryId: need.inventoryId,
      needNodeId: needId,
      type: PurchaseEventType.abandon,
      quantity: remaining,
      targetPriceCents: need.targetPriceCents,
      paidPriceCents: null,
      destinationSpace: null,
      destinationNodeId: null,
      destinationParentId: null,
      createdAt: now,
    );
    return (
      node: _toNode(await _requireNode(needId)),
      schedule: schedule,
    );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Purchase / abandon ledger for À acheter (space-isolated).
  Future<List<PurchaseLedgerEntryNamed>> getRecentPurchaseEvents({
    int limit = 80,
  }) => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows = await _db
        .customSelect(
          '''
SELECT e.id, e.need_node_id, e.event_type, e.quantity,
       e.target_price_cents, e.paid_price_cents, e.destination_space,
       e.destination_node_id, e.destination_parent_id, e.created_at,
       n.name AS need_name
FROM purchase_events e
INNER JOIN nodes n
  ON n.inventory_id = e.inventory_id AND n.id = e.need_node_id
WHERE e.inventory_id = ?
  AND n.space = 'to_buy'
ORDER BY e.created_at DESC, e.id DESC
LIMIT ?
''',
          variables: [
            Variable.withString(inventoryId),
            Variable.withInt(limit),
          ],
          readsFrom: {_db.purchaseEvents, _db.nodes},
        )
        .get();
    return [
      for (final row in rows)
        PurchaseLedgerEntryNamed(
          entry: PurchaseLedgerEntry(
            id: row.read<String>('id'),
            needNodeId: row.read<String>('need_node_id'),
            type: PurchaseEventType.parse(row.read<String>('event_type')),
            quantity: row.read<int>('quantity'),
            targetPriceCents: row.readNullable<int>('target_price_cents'),
            paidPriceCents: row.readNullable<int>('paid_price_cents'),
            destinationSpace: () {
              final raw = row.readNullable<String>('destination_space');
              return raw == null ? null : InventorySpace.parse(raw);
            }(),
            destinationNodeId: row.readNullable<String>('destination_node_id'),
            destinationParentId:
                row.readNullable<String>('destination_parent_id'),
            createdAt: _parseDate(row.read<String>('created_at')),
          ),
          needName: row.read<String>('need_name'),
        ),
    ];
  });

  /// Updates Stock product name, parent, and optional reference quantity.
  Future<InventoryNode> updateStockProduct(
    String nodeId, {
    required String name,
    String? parentId,
    int? stockReference,
    String? iconKey,
  }) => _run(() async {
    final node = await _requireStockProduct(nodeId);
    final normalizedName = InventoryName.normalizeForStorage(
      name,
      existingStored: node.name,
    );
    if (stockReference != null && stockReference < 1) {
      throw const InventoryException(InventoryErrorCode.invalidQuantity);
    }
    if (parentId != node.parentId) {
      await _writeMove(nodeId, parentId);
    }
    await _writeNode(
      nodeId,
      NodesCompanion(
        name: Value(normalizedName),
        stockReference: Value(stockReference),
        stockUnit: const Value(stockUnitSentinel),
        iconKey: Value(_normalizeOptional(iconKey)),
      ),
    );
    return _toNode(await _requireNode(nodeId));
  });

  /// Cycles the visual Stock level: 1 → 3/4 → 2/4 → 1/4 → 0 → 1.
  Future<InventoryNode> cycleStockLevel(String nodeId) async {
    final outcome = await _run(() async {
      final node = await _requireStockProduct(nodeId);
      final current = StockLevel.fromStoredQuarters(node.quantity!);
      final next = current.next;
      final oldQ = current.storageQuarters;
      final newQ = next.storageQuarters;
      await _writeNode(nodeId, NodesCompanion(quantity: Value(newQ)));
      await _insertStockMovement(
        inventoryId: node.inventoryId,
        nodeId: nodeId,
        type: StockMovementType.correct,
        deltaQuarters: newQ - oldQ,
        balanceAfterQuarters: newQ,
        unit: stockUnitSentinel,
        createdAt: _timestamp(),
      );
      final schedule = await _applyStockLevelReminderSideEffects(
        nodeId: nodeId,
        oldQuarters: oldQ,
        newQuarters: newQ,
      );
      return (
        node: _toNode(await _requireNode(nodeId)),
        schedule: schedule,
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Sets an explicit Stock level (used by tests / rare corrections).
  Future<InventoryNode> setStockLevel(String nodeId, StockLevel level) async {
    final outcome = await _run(() async {
      final node = await _requireStockProduct(nodeId);
      final oldQ = StockLevel.fromStoredQuarters(node.quantity!).storageQuarters;
      final newQ = level.storageQuarters;
      if (oldQ == newQ) {
        return (
          node: _toNode(node),
          schedule: const ReminderScheduleRequest(),
        );
      }
      await _writeNode(nodeId, NodesCompanion(quantity: Value(newQ)));
      await _insertStockMovement(
        inventoryId: node.inventoryId,
        nodeId: nodeId,
        type: StockMovementType.correct,
        deltaQuarters: newQ - oldQ,
        balanceAfterQuarters: newQ,
        unit: stockUnitSentinel,
        createdAt: _timestamp(),
      );
      final schedule = await _applyStockLevelReminderSideEffects(
        nodeId: nodeId,
        oldQuarters: oldQ,
        newQuarters: newQ,
      );
      return (
        node: _toNode(await _requireNode(nodeId)),
        schedule: schedule,
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  Future<List<StockLedgerEntry>> getStockMovements(String nodeId) =>
      _run(() async {
        final node = await _requireStockProduct(nodeId);
        final rows =
            await (_db.select(_db.stockMovements)
                  ..where(
                    (row) =>
                        row.inventoryId.equals(node.inventoryId) &
                        row.nodeId.equals(nodeId),
                  )
                  ..orderBy([
                    (row) => OrderingTerm.desc(row.createdAt),
                    (row) => OrderingTerm.desc(row.id),
                  ]))
                .get();
        return rows.map(_toStockLedgerEntry).toList(growable: false);
      });

  /// Recent Stock ledger rows with product names (space-isolated).
  Future<List<StockLedgerEntryNamed>> getRecentStockMovements({
    int limit = 80,
  }) => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows = await _db
        .customSelect(
          '''
SELECT m.id, m.node_id, m.movement_type, m.delta_quarters,
       m.balance_after_quarters, m.unit, m.created_at, n.name AS product_name
FROM stock_movements m
INNER JOIN nodes n
  ON n.inventory_id = m.inventory_id AND n.id = m.node_id
WHERE m.inventory_id = ?
  AND n.space = 'stock'
ORDER BY m.created_at DESC, m.id DESC
LIMIT ?
''',
          variables: [
            Variable.withString(inventoryId),
            Variable.withInt(limit),
          ],
          readsFrom: {_db.stockMovements, _db.nodes},
        )
        .get();
    return [
      for (final row in rows)
        StockLedgerEntryNamed(
          entry: StockLedgerEntry(
            id: row.read<String>('id'),
            nodeId: row.read<String>('node_id'),
            type: StockMovementType.parse(row.read<String>('movement_type')),
            deltaQuarters: row.read<int>('delta_quarters'),
            balanceAfterQuarters: row.read<int>('balance_after_quarters'),
            unit: row.read<String>('unit'),
            createdAt: _parseDate(row.read<String>('created_at')),
          ),
          productName: row.read<String>('product_name'),
        ),
    ];
  });

  Future<void> _insertStockMovement({
    required String inventoryId,
    required String nodeId,
    required StockMovementType type,
    required int deltaQuarters,
    required int balanceAfterQuarters,
    required String unit,
    required String createdAt,
  }) {
    return _db
        .into(_db.stockMovements)
        .insert(
          StockMovementsCompanion.insert(
            id: _generateId(),
            inventoryId: inventoryId,
            nodeId: nodeId,
            movementType: type.storageValue,
            deltaQuarters: deltaQuarters,
            balanceAfterQuarters: balanceAfterQuarters,
            unit: unit,
            createdAt: createdAt,
          ),
        );
  }

  Future<void> _insertPurchaseEvent({
    required String inventoryId,
    required String needNodeId,
    required PurchaseEventType type,
    required int quantity,
    required int? targetPriceCents,
    required int? paidPriceCents,
    required InventorySpace? destinationSpace,
    required String? destinationNodeId,
    required String? destinationParentId,
    required String createdAt,
  }) {
    return _db
        .into(_db.purchaseEvents)
        .insert(
          PurchaseEventsCompanion.insert(
            id: _generateId(),
            inventoryId: inventoryId,
            needNodeId: needNodeId,
            eventType: type.storageValue,
            quantity: quantity,
            targetPriceCents: Value(targetPriceCents),
            paidPriceCents: Value(paidPriceCents),
            destinationSpace: Value(destinationSpace?.storageValue),
            destinationNodeId: Value(destinationNodeId),
            destinationParentId: Value(destinationParentId),
            createdAt: createdAt,
          ),
        );
  }

  Future<Node> _requireToBuyNeed(String nodeId) async {
    final node = await _requireActiveItem(nodeId);
    if (InventorySpace.parse(node.space) != InventorySpace.toBuy ||
        _nodeType(node) != NodeType.item) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    if (node.desiredQuantity == null || node.quantity == null) {
      throw const InventoryException(InventoryErrorCode.invalidStoredData);
    }
    return node;
  }

  Future<Node> _requireStockProduct(String nodeId) async {
    final node = await _requireActiveItem(nodeId);
    if (InventorySpace.parse(node.space) != InventorySpace.stock ||
        _nodeType(node) != NodeType.item) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    if (node.stockUnit == null || node.quantity == null) {
      throw const InventoryException(InventoryErrorCode.invalidStoredData);
    }
    return node;
  }

  /// Sets the single active valuation; the other mode is always cleared.
  Future<InventoryNode> setValuation(String nodeId, NodeValuation? valuation) =>
      _run(() async {
        final node = await _requireActiveItem(nodeId);
        if (InventorySpace.parse(node.space) != InventorySpace.goods) {
          throw const InventoryException(InventoryErrorCode.requiresItem);
        }
        if (valuation != null) {
          _validateValuation(valuation);
          _validateFinancialTotal(valuation, node.quantity!);
        }
        await _writeNode(
          node.id,
          NodesCompanion(
            valueMode: Value(_valueMode(valuation)),
            financialValueCents: Value(_financialCents(valuation)),
            sentimentalValue: Value(_sentimentalRating(valuation)),
          ),
        );
        return _toNode(await _requireNode(nodeId));
      });

  /// Saves item fields and optional valuation in one transaction.
  Future<InventoryNode> updateItemDetails(
    String nodeId, {
    required String name,
    String? condition,
    required int quantity,
    NodeValuation? valuation,
  }) async {
    final outcome = await _run(() async {
      final before = await _requireNode(nodeId);
      await _writeItemDetails(
        nodeId,
        name: name,
        condition: condition,
        quantity: quantity,
        valuation: valuation,
      );
      final after = await _requireNode(nodeId);
      return (
        node: _toNode(after),
        schedule: after.name == before.name
            ? null
            : await _reconcileRemindersTargeting(nodeId),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Moves [nodeId] with all its descendants by changing only its parent.
  /// A null [newParentId] is accepted only for a location becoming a root.
  /// Places the node at the end of the destination sibling list.
  Future<InventoryNode> moveNode(String nodeId, String? newParentId) =>
      _run(() async {
        if (SystemLocations.isSystemId(nodeId)) {
          throw const InventoryException(
            InventoryErrorCode.systemLocationProtected,
          );
        }
        final node = await _requireNode(nodeId);
        _requireActive(node);
        final space = InventorySpace.parse(node.space);
        final resolvedParentId =
            newParentId ?? PermanentRoots.idFor(space);
        await _writeMove(nodeId, resolvedParentId);
        final order = await _nextSiblingOrder(
          inventoryId: node.inventoryId,
          space: space,
          parentId: resolvedParentId,
          excludingId: nodeId,
        );
        await _writeNode(
          nodeId,
          NodesCompanion(siblingOrder: Value(order)),
        );
        return _toNode(await _requireNode(nodeId));
      });

  /// Persists a new manual order for active siblings under [parentId].
  /// [orderedIds] must be a permutation of the current active siblings.
  Future<void> reorderSiblings({
    required InventorySpace space,
    String? parentId,
    required List<String> orderedIds,
  }) => _run(() async {
    if (orderedIds.isEmpty) {
      throw const InventoryException(InventoryErrorCode.invalidHierarchy);
    }
    final inventoryId = await _requireInventoryId();
    final current = await _activeSiblingRows(
      inventoryId: inventoryId,
      space: space,
      parentId: parentId,
    );
    if (current.length != orderedIds.length) {
      throw const InventoryException(InventoryErrorCode.invalidHierarchy);
    }
    final currentIds = {for (final row in current) row.id};
    if (currentIds.length != orderedIds.length ||
        !orderedIds.every(currentIds.contains)) {
      throw const InventoryException(InventoryErrorCode.invalidHierarchy);
    }
    for (final row in current) {
      if (InventorySpace.parse(row.space) != space) {
        throw const InventoryException(InventoryErrorCode.spaceMismatch);
      }
    }
    // Pin « À classer » first under Inventaire when it is among siblings.
    var order = List<String>.from(orderedIds);
    if (space == InventorySpace.goods &&
        parentId == PermanentRoots.goodsId &&
        order.contains(SystemLocations.unfiledGoodsId)) {
      order = [
        SystemLocations.unfiledGoodsId,
        ...order.where((id) => id != SystemLocations.unfiledGoodsId),
      ];
    }
    for (var i = 0; i < order.length; i++) {
      await _writeNode(
        order[i],
        NodesCompanion(siblingOrder: Value(i)),
      );
    }
  });

  Future<int> _nextSiblingOrder({
    required String inventoryId,
    required InventorySpace space,
    required String? parentId,
    String? excludingId,
  }) async {
    final rows = await _activeSiblingRows(
      inventoryId: inventoryId,
      space: space,
      parentId: parentId,
    );
    var maxOrder = -1;
    for (final row in rows) {
      if (row.id == excludingId) continue;
      if (row.siblingOrder > maxOrder) maxOrder = row.siblingOrder;
    }
    return maxOrder + 1;
  }

  Future<List<Node>> _activeSiblingRows({
    required String inventoryId,
    required InventorySpace space,
    required String? parentId,
  }) {
    final query = _db.select(_db.nodes)
      ..where(
        (node) =>
            node.inventoryId.equals(inventoryId) &
            node.space.equals(space.storageValue) &
            node.status.equals(NodeStatus.active.storageValue) &
            (parentId == null
                ? node.parentId.isNull()
                : node.parentId.equals(parentId)),
      )
      ..orderBy(_bySiblingOrder);
    return query.get();
  }

  /// Updates fields and optionally moves / converts item kind in one
  /// transaction so a failed step never leaves a partial update committed.
  Future<InventoryNode> updateAndOptionallyMove(
    String nodeId, {
    required String name,
    String? condition,
    int? quantity,
    NodeValuation? valuation,
    required bool isItem,
    NodeType? itemKind,
    String? newParentId,
    required bool move,
    String? barcodeRef,
    String? purchaseDate,
    int? purchasePriceCents,
    String? purchasePlace,
    ItemObjective? objective,
    String? photoRelPath,
    String? iconKey,
  }) async {
    final outcome = await _run(() async {
      final before = await _requireNode(nodeId);
      final previousObjective = InventorySpace.parse(before.space) ==
                  InventorySpace.goods &&
              _nodeType(before).isItem
          ? ItemObjective.parse(before.objective)
          : ItemObjective.none;
      ReminderScheduleRequest? schedule;
      if (itemKind != null) {
        await _writeItemKind(nodeId, itemKind);
      }
      if (isItem) {
        final nextObjective = objective ?? ItemObjective.none;
        await _writeItemDetails(
          nodeId,
          name: name,
          condition: condition,
          quantity: quantity!,
          valuation: valuation,
          writeAdvanced: true,
          barcodeRef: barcodeRef,
          purchaseDate: purchaseDate,
          purchasePriceCents: purchasePriceCents,
          purchasePlace: purchasePlace,
          objective: nextObjective,
          photoRelPath: photoRelPath,
          iconKey: iconKey,
        );
        if (InventorySpace.parse(before.space) == InventorySpace.goods &&
            _nodeType(before).isItem) {
          schedule = await _syncObjectiveActions(
            nodeId,
            previousObjective,
            nextObjective,
          );
        }
      } else {
        final node = await _requireNode(nodeId);
        _requireActive(node);
        final normalizedName = InventoryName.normalizeForStorage(
          name,
          existingStored: node.name,
        );
        await _writeNode(
          nodeId,
          NodesCompanion(
            name: Value(normalizedName),
            condition: Value(_normalizeOptional(condition)),
            iconKey: Value(_normalizeOptional(iconKey)),
          ),
        );
      }
      if (move) {
        await _writeMove(nodeId, newParentId);
      }
      final after = await _requireNode(nodeId);
      if (after.name != before.name) {
        schedule = _mergeSchedules(
          schedule,
          await _reconcileRemindersTargeting(nodeId),
        );
      }
      return (node: _toNode(after), schedule: schedule);
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Converts an active item between [NodeType.item] and
  /// [NodeType.itemContainer] without changing id, valuation or children.
  Future<InventoryNode> convertItemKind(String nodeId, NodeType target) =>
      _run(() async {
        await _writeItemKind(nodeId, target);
        return _toNode(await _requireNode(nodeId));
      });

  /// Renames any active non-permanent node in place (id / parent / order kept).
  Future<InventoryNode> renameNode(String nodeId, String name) async {
    final outcome = await _run(() async {
      if (PermanentRoots.isPermanentId(nodeId)) {
        throw const InventoryException(
          InventoryErrorCode.permanentRootProtected,
        );
      }
      if (SystemLocations.isSystemId(nodeId)) {
        throw const InventoryException(
          InventoryErrorCode.systemLocationProtected,
        );
      }
      final node = await _requireNode(nodeId);
      _requireActive(node);
      final normalizedName = InventoryName.normalizeForStorage(
        name,
        existingStored: node.name,
      );
      await _requireUniqueGoodsName(
        space: InventorySpace.parse(node.space),
        type: _nodeType(node),
        name: normalizedName,
        excludingNodeId: nodeId,
        existingStoredName: node.name,
      );
      await _writeNode(
        nodeId,
        NodesCompanion(name: Value(normalizedName)),
      );
      final renamed = _toNode(await _requireNode(nodeId));
      // V4-12: refresh OS notification copy when this goods node is a reminder target.
      return (
        node: renamed,
        schedule: await _reconcileRemindersTargeting(nodeId),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Goods only: ordinary location → item-container, keeping id and children.
  Future<InventoryNode> convertLocationToItemContainer(String nodeId) =>
      _run(() async {
        if (PermanentRoots.isPermanentId(nodeId)) {
          throw const InventoryException(
            InventoryErrorCode.permanentRootProtected,
          );
        }
        if (SystemLocations.isSystemId(nodeId)) {
          throw const InventoryException(
            InventoryErrorCode.systemLocationProtected,
          );
        }
        final node = await _requireNode(nodeId);
        _requireActive(node);
        if (InventorySpace.parse(node.space) != InventorySpace.goods) {
          throw const InventoryException(InventoryErrorCode.spaceMismatch);
        }
        if (_nodeType(node) != NodeType.location) {
          throw const InventoryException(InventoryErrorCode.invalidHierarchy);
        }
        await _requireUniqueGoodsName(
          space: InventorySpace.goods,
          type: NodeType.itemContainer,
          name: node.name,
          excludingNodeId: nodeId,
          existingStoredName: node.name,
        );
        // Defaults for newly applicable item fields; leave valuation empty.
        await _writeNode(
          nodeId,
          NodesCompanion(
            nodeType: Value(NodeType.itemContainer.storageValue),
            quantity: const Value(1),
            objective: Value(ItemObjective.none.storageValue),
          ),
        );
        return _toNode(await _requireNode(nodeId));
      });

  Future<void> _writeItemKind(String nodeId, NodeType target) async {
    if (target != NodeType.item && target != NodeType.itemContainer) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    if (SystemLocations.isSystemId(nodeId)) {
      throw const InventoryException(
        InventoryErrorCode.systemLocationProtected,
      );
    }
    final node = await _requireActiveItem(nodeId);
    final current = _nodeType(node);
    if (current == target) return;
    if (!target.canContain) {
      await _requireNoChildren(node);
    }
    if (target == NodeType.item) {
      _rejectGoodsSimpleUnderPermanentRoot(
        space: InventorySpace.parse(node.space),
        type: NodeType.item,
        parentId: node.parentId ?? PermanentRoots.goodsId,
      );
    }
    // Becoming an item/container can collide with an existing unique name.
    await _requireUniqueGoodsName(
      space: InventorySpace.parse(node.space),
      type: target,
      name: node.name,
      excludingNodeId: nodeId,
      existingStoredName: node.name,
    );
    await _writeNode(
      nodeId,
      NodesCompanion(nodeType: Value(target.storageValue)),
    );
  }

  Future<void> _writeItemDetails(
    String nodeId, {
    required String name,
    String? condition,
    required int quantity,
    NodeValuation? valuation,
    bool writeAdvanced = false,
    String? barcodeRef,
    String? purchaseDate,
    int? purchasePriceCents,
    String? purchasePlace,
    ItemObjective objective = ItemObjective.none,
    String? photoRelPath,
    String? iconKey,
  }) async {
    final node = await _requireActiveItem(nodeId);
    final space = InventorySpace.parse(node.space);
    if (space == InventorySpace.stock) {
      throw const InventoryException(InventoryErrorCode.invalidQuantity);
    }
    final normalizedName = InventoryName.normalizeForStorage(
      name,
      existingStored: node.name,
    );
    await _requireUniqueGoodsName(
      space: space,
      type: _nodeType(node),
      name: normalizedName,
      excludingNodeId: nodeId,
      existingStoredName: node.name,
    );
    _validateQuantity(quantity);
    if (valuation != null) {
      _validateValuation(valuation);
      _validateFinancialTotal(valuation, quantity);
    }
    final writeGoodsAdvanced = writeAdvanced && space == InventorySpace.goods;
    if (writeGoodsAdvanced) {
      _validateGoodsAdvanced(
        purchaseDate: purchaseDate,
        purchasePriceCents: purchasePriceCents,
      );
    }
    await _writeNode(
      nodeId,
      NodesCompanion(
        name: Value(normalizedName),
        condition: Value(_normalizeOptional(condition)),
        quantity: Value(quantity),
        valueMode: Value(_valueMode(valuation)),
        financialValueCents: Value(_financialCents(valuation)),
        sentimentalValue: Value(_sentimentalRating(valuation)),
        barcodeRef: writeGoodsAdvanced
            ? Value(_normalizeOptional(barcodeRef))
            : const Value.absent(),
        purchaseDate:
            writeGoodsAdvanced ? Value(purchaseDate) : const Value.absent(),
        purchasePriceCents: writeGoodsAdvanced
            ? Value(purchasePriceCents)
            : const Value.absent(),
        purchasePlace: writeGoodsAdvanced
            ? Value(_normalizeOptional(purchasePlace))
            : const Value.absent(),
        objective: writeGoodsAdvanced
            ? Value(objective.storageValue)
            : const Value.absent(),
        photoRelPath: writeGoodsAdvanced
            ? Value(_normalizeOptional(photoRelPath))
            : const Value.absent(),
        iconKey: Value(_normalizeOptional(iconKey)),
      ),
    );
  }

  Future<void> _writeMove(String nodeId, String? newParentId) async {
    final node = await _requireNode(nodeId);
    _requireActive(node);
    if (PermanentRoots.isPermanentId(nodeId)) {
      throw const InventoryException(InventoryErrorCode.permanentRootProtected);
    }
    if (SystemLocations.isSystemId(nodeId)) {
      throw const InventoryException(
        InventoryErrorCode.systemLocationProtected,
      );
    }
    final space = InventorySpace.parse(node.space);
    // Null destination = nest under the permanent root (sole true root).
    final resolvedParentId =
        newParentId ?? PermanentRoots.idFor(space);
    if (resolvedParentId == nodeId) {
      throw const InventoryException(InventoryErrorCode.cycleDetected);
    }
    await _requireValidParent(
      resolvedParentId,
      node.inventoryId,
      childSpace: space,
      movingNodeId: nodeId,
    );
    _rejectGoodsSimpleUnderPermanentRoot(
      space: space,
      type: _nodeType(node),
      parentId: resolvedParentId,
    );
    // Ordinary moves never change space; cross-space transfers are later ops.
    await _writeNode(
      nodeId,
      NodesCompanion(parentId: Value(resolvedParentId)),
    );
  }

  /// Biens only: permanent Inventaire holds locations and containers, not
  /// simple items. Existing simple items under Inventaire remain readable.
  void _rejectGoodsSimpleUnderPermanentRoot({
    required InventorySpace space,
    required NodeType type,
    required String parentId,
  }) {
    if (space != InventorySpace.goods) return;
    if (type != NodeType.item) return;
    if (!PermanentRoots.isPermanentId(parentId)) return;
    throw const InventoryException(
      InventoryErrorCode.permanentRootRejectsSimpleItem,
    );
  }

  bool _isGoodsNameUniquenessSubject(InventorySpace space, NodeType type) =>
      space == InventorySpace.goods &&
      (type == NodeType.item || type == NodeType.itemContainer);

  Future<bool> _hasActiveChildren(String parentId) async {
    final row =
        await (_db.select(_db.nodes)
              ..where(
                (node) =>
                    node.parentId.equals(parentId) &
                    node.status.equals(NodeStatus.active.storageValue),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<InventoryNode?> _findGoodsNameConflict(
    String name, {
    String? excludingNodeId,
  }) async {
    final matches = await _listGoodsNameMatches(
      name,
      excludingNodeId: excludingNodeId,
    );
    return matches.isEmpty ? null : matches.first.node;
  }

  Future<List<GoodsNameMatch>> _listGoodsNameMatches(
    String name, {
    String? excludingNodeId,
  }) async {
    final key = InventoryName.uniquenessKey(name);
    if (key.isEmpty) return const [];
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.nodes)..where(
              (node) =>
                  node.inventoryId.equals(inventoryId) &
                  node.space.equals(InventorySpace.goods.storageValue) &
                  node.status.equals(NodeStatus.active.storageValue) &
                  (node.nodeType.equals(NodeType.item.storageValue) |
                      node.nodeType.equals(
                        NodeType.itemContainer.storageValue,
                      )),
            ))
            .get();
    final matches = <GoodsNameMatch>[];
    for (final row in rows) {
      if (excludingNodeId != null && row.id == excludingNodeId) continue;
      if (InventoryName.uniquenessKey(row.name) != key) continue;
      final node = _toNode(row);
      String? parentName;
      final parentId = row.parentId;
      if (parentId != null) {
        final parent = await (_db.select(
          _db.nodes,
        )..where((n) => n.id.equals(parentId))).getSingleOrNull();
        parentName = parent?.name;
      }
      final chain = await _validatedChain(row);
      final pathLabels = chain.reversed.map((n) => n.name).toList();
      matches.add(
        GoodsNameMatch(
          node: node,
          parentName: parentName,
          pathLabels: pathLabels,
        ),
      );
    }
    return matches;
  }

  /// Refuses a colliding goods / item_container name (V4-ACT-03).
  ///
  /// Historical duplicates: an already-unique subject may keep its name even
  /// if twins exist. Entering the uniqueness set (e.g. location → container)
  /// always checks. Changing toward another twin is refused.
  Future<void> _requireUniqueGoodsName({
    required InventorySpace space,
    required NodeType type,
    required String name,
    String? excludingNodeId,
    String? existingStoredName,
  }) async {
    if (!_isGoodsNameUniquenessSubject(space, type)) return;
    if (excludingNodeId != null &&
        existingStoredName != null &&
        InventoryName.uniquenessKey(name) ==
            InventoryName.uniquenessKey(existingStoredName)) {
      final self = await _requireNode(excludingNodeId);
      if (_isGoodsNameUniquenessSubject(
        InventorySpace.parse(self.space),
        _nodeType(self),
      )) {
        return;
      }
    }
    final conflict = await _findGoodsNameConflict(
      name,
      excludingNodeId: excludingNodeId,
    );
    if (conflict == null) return;
    String? locationLabel;
    final parentId = conflict.parentId;
    if (parentId != null) {
      final parent = await (_db.select(
        _db.nodes,
      )..where((n) => n.id.equals(parentId))).getSingleOrNull();
      locationLabel = parent?.name;
    }
    throw InventoryException(
      InventoryErrorCode.duplicateGoodsName,
      conflictNode: conflict,
      conflictLocationLabel: locationLabel,
    );
  }

  Future<InventoryNode> _ensureUnfiledGoodsLocation() async {
    await _ensurePermanentRoot(InventorySpace.goods);
    final existing = await (_db.select(
      _db.nodes,
    )..where((n) => n.id.equals(SystemLocations.unfiledGoodsId)))
        .getSingleOrNull();
    if (existing != null) {
      // Keep system invariants without touching user children.
      await _writeNode(
        SystemLocations.unfiledGoodsId,
        NodesCompanion(
          inventoryId: Value(existing.inventoryId),
          parentId: const Value(PermanentRoots.goodsId),
          space: Value(InventorySpace.goods.storageValue),
          name: const Value(SystemLocations.unfiledGoodsName),
          nodeType: Value(NodeType.location.storageValue),
          status: Value(NodeStatus.active.storageValue),
          siblingOrder: const Value(0),
          withdrawalReason: const Value(null),
          withdrawnAt: const Value(null),
        ),
      );
      await _bumpSiblingsAfterUnfiled();
      return _toNode(await _requireNode(SystemLocations.unfiledGoodsId));
    }
    final inventoryId = await _requireInventoryId();
    final now = _timestamp();
    await _bumpSiblingsAfterUnfiled();
    await _db
        .into(_db.nodes)
        .insert(
          NodesCompanion.insert(
            id: SystemLocations.unfiledGoodsId,
            inventoryId: inventoryId,
            parentId: const Value(PermanentRoots.goodsId),
            space: Value(InventorySpace.goods.storageValue),
            name: SystemLocations.unfiledGoodsName,
            nodeType: NodeType.location.storageValue,
            quantity: const Value(null),
            condition: const Value(null),
            valueMode: const Value(null),
            financialValueCents: const Value(null),
            sentimentalValue: const Value(null),
            stockUnit: const Value(null),
            stockReference: const Value(null),
            desiredQuantity: const Value(null),
            targetPriceCents: const Value(null),
            siblingOrder: const Value(0),
            objective: Value(ItemObjective.none.storageValue),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return _toNode(await _requireNode(SystemLocations.unfiledGoodsId));
  }

  /// Ensures every Inventaire child other than « À classer » has order ≥ 1.
  Future<void> _bumpSiblingsAfterUnfiled() async {
    final inventoryId = await _requireInventoryId();
    final siblings = await _activeSiblingRows(
      inventoryId: inventoryId,
      space: InventorySpace.goods,
      parentId: PermanentRoots.goodsId,
    );
    var next = 1;
    for (final row in siblings) {
      if (row.id == SystemLocations.unfiledGoodsId) {
        if (row.siblingOrder != 0) {
          await _writeNode(
            row.id,
            const NodesCompanion(siblingOrder: Value(0)),
          );
        }
        continue;
      }
      if (row.siblingOrder != next) {
        await _writeNode(
          row.id,
          NodesCompanion(siblingOrder: Value(next)),
        );
      }
      next += 1;
    }
  }

  /// Withdraws an empty item from the active inventory while keeping its
  /// reason and date as minimal history (D07).
  Future<InventoryNode> withdrawItem(
    String nodeId,
    WithdrawalReason reason,
  ) async {
    final outcome = await _run(() async {
      final node = await _requireActiveItem(nodeId);
      await _requireNoChildren(node);
      await _requireNoActionsInSubtree(nodeId);
      final schedule = await _deleteReminderForNodeId(nodeId);
      await _writeNode(
        nodeId,
        NodesCompanion(
          status: Value(NodeStatus.withdrawn.storageValue),
          withdrawalReason: Value(reason.storageValue),
          withdrawnAt: Value(_timestamp()),
          parentId: const Value(null),
        ),
      );
      return (
        node: _toNode(await _requireNode(nodeId)),
        schedule: schedule,
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.node;
  }

  /// Permanently deletes an active node created by mistake, without history.
  /// Returns relative paths of supporting documents that must be deleted on disk.
  Future<List<String>> deleteNodePermanently(String nodeId) async {
    final outcome = await _run(() async {
      if (PermanentRoots.isPermanentId(nodeId)) {
        throw const InventoryException(InventoryErrorCode.permanentRootProtected);
      }
      if (SystemLocations.isSystemId(nodeId)) {
        throw const InventoryException(
          InventoryErrorCode.systemLocationProtected,
        );
      }
      final node = await _requireNode(nodeId);
      _requireActive(node);
      await _requireNoChildren(node);
      await _requireNoActionsInSubtree(nodeId);
      final docs = await _documentRowsForNode(nodeId);
      final paths = [for (final doc in docs) doc.relPath];
      final schedule = await _deleteReminderForNodeId(nodeId);
      await (_db.delete(_db.nodes)..where((row) => row.id.equals(nodeId))).go();
      return (paths: paths, schedule: schedule);
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.paths;
  }

  // --- V4 Actions -----------------------------------------------------------

  Future<List<InventoryAction>> listActions() => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.inventoryActions)
              ..where((row) => row.inventoryId.equals(inventoryId))
              ..orderBy([
                (row) => OrderingTerm.asc(row.title),
                (row) => OrderingTerm.asc(row.createdAt),
              ]))
            .get();
    return rows.map(_toAction).toList();
  });

  Future<List<InventoryAction>> listActionsForTarget(String targetNodeId) =>
      _run(() async {
        final inventoryId = await _requireInventoryId();
        final rows =
            await (_db.select(_db.inventoryActions)
                  ..where(
                    (row) =>
                        row.inventoryId.equals(inventoryId) &
                        row.targetNodeId.equals(targetNodeId),
                  )
                  ..orderBy([
                    (row) => OrderingTerm.asc(row.title),
                    (row) => OrderingTerm.asc(row.createdAt),
                  ]))
                .get();
        return rows.map(_toAction).toList();
      });

  Future<InventoryAction> getAction(String actionId) => _run(() async {
    return _toAction(await _requireAction(actionId));
  });

  Future<bool> nodeOrSubtreeHasActions(String nodeId) => _run(() async {
    final ids = await _subtreeNodeIds(nodeId);
    if (ids.isEmpty) return false;
    final row =
        await (_db.select(_db.inventoryActions)
              ..where((action) => action.targetNodeId.isIn(ids))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  });

  /// Creates a manual (or objective-origin) action on an admissible goods node.
  ///
  /// [awaitingSheetConsultation] defaults to false (fiche Action presented).
  /// Pass true for rapid / sister creations without a full sheet (V4-ACT-05 §3.8).
  Future<InventoryAction> createAction({
    required String targetNodeId,
    required String title,
    ActionOrigin origin = ActionOrigin.manual,
    String? notes,
    bool awaitingSheetConsultation = false,
  }) => _run(() async {
    await _requireAdmissibleActionTarget(targetNodeId);
    if (origin != ActionOrigin.manual) {
      final existing = await _findActionByOrigin(targetNodeId, origin);
      if (existing != null) return _toAction(existing);
    }
    return _insertAction(
      targetNodeId: targetNodeId,
      title: title,
      origin: origin,
      notes: notes,
      awaitingSheetConsultation: awaitingSheetConsultation,
    );
  });

  /// Creates a goods context node and a manual action in one transaction.
  ///
  /// Prefer [createActionWithNewSimpleGoods] for the ACT-05 Action sheet path
  /// (name-only item + optional parent → « À classer »).
  Future<({InventoryNode node, InventoryAction action})>
  createActionWithNewGoodsContext({
    required String contextName,
    required NodeType contextType,
    required String parentId,
    required String actionTitle,
    bool goodsAwaitingSheetConsultation = true,
    bool actionAwaitingSheetConsultation = false,
  }) => _run(() async {
    if (contextType != NodeType.location &&
        contextType != NodeType.item &&
        contextType != NodeType.itemContainer) {
      throw const InventoryException(InventoryErrorCode.invalidActionTarget);
    }
    final node = await _createGoodsContextNode(
      name: contextName,
      type: contextType,
      parentId: parentId,
      awaitingSheetConsultation: goodsAwaitingSheetConsultation,
    );
    final action = await _insertAction(
      targetNodeId: node.id,
      title: actionTitle,
      origin: ActionOrigin.manual,
      awaitingSheetConsultation: actionAwaitingSheetConsultation,
    );
    return (node: node, action: action);
  });

  /// Atomic Bien–Action create for a new simple goods item (V4-ACT-05).
  ///
  /// - [goodsName] alone creates the item (quantity default, no valuation).
  /// - [parentId] null → [resolveAutomaticGoodsParentId] (« À classer »).
  /// - Uniqueness: same rule as V4-ACT-03 (refuse duplicates).
  /// - Goods pose §3.8; action does not when created via presented Action sheet.
  Future<({InventoryNode node, InventoryAction action})>
  createActionWithNewSimpleGoods({
    required String goodsName,
    String? parentId,
    required String actionTitle,
    String? actionNotes,
    bool actionAwaitingSheetConsultation = false,
  }) => _run(() async {
    final resolvedParent =
        parentId ?? (await _ensureUnfiledGoodsLocation()).id;
    final node = await _createGoodsContextNode(
      name: goodsName,
      type: NodeType.item,
      parentId: resolvedParent,
      awaitingSheetConsultation: true,
    );
    final action = await _insertAction(
      targetNodeId: node.id,
      title: actionTitle,
      origin: ActionOrigin.manual,
      notes: actionNotes,
      awaitingSheetConsultation: actionAwaitingSheetConsultation,
    );
    return (node: node, action: action);
  });

  Future<InventoryAction> renameAction(String actionId, String title) =>
      updateAction(actionId, title: title);

  /// Updates title and/or optional notes (V4-05-C4). Pass [clearNotes] to remove.
  Future<InventoryAction> updateAction(
    String actionId, {
    String? title,
    String? notes,
    bool clearNotes = false,
  }) async {
    final outcome = await _run(() async {
      final row = await _requireAction(actionId);
      final now = _timestamp();
      final companion = InventoryActionsCompanion(
        updatedAt: Value(now),
        title: title == null
            ? const Value.absent()
            : Value(
                InventoryName.normalizeForStorage(
                  title,
                  existingStored: row.title,
                ),
              ),
        notes: clearNotes
            ? const Value(null)
            : notes == null
            ? const Value.absent()
            : Value(_normalizeActionNotes(notes)),
      );
      await (_db.update(
        _db.inventoryActions,
      )..where((action) => action.id.equals(actionId))).write(companion);
      final updated = _toAction(await _requireAction(actionId));
      ReminderScheduleRequest? schedule;
      if (title != null) {
        final reminder =
            await (_db.select(_db.reminders)
                  ..where((r) => r.actionId.equals(actionId)))
                .getSingleOrNull();
        if (reminder != null && reminder.enabled) {
          // Content-only OS refresh; timing still derived from unchanged métier fields.
          schedule = ReminderScheduleRequest(reconcileIds: [reminder.id]);
        }
      }
      return (action: updated, schedule: schedule);
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.action;
  }

  Future<void> deleteAction(String actionId) async {
    final schedule = await _run(() async {
      // Capture reminder id before CASCADE deletes the row.
      final reminder = await (_db.select(
        _db.reminders,
      )..where((row) => row.actionId.equals(actionId))).getSingleOrNull();
      await _requireAction(actionId);
      await (_db.delete(
        _db.inventoryActions,
      )..where((action) => action.id.equals(actionId))).go();
      if (reminder == null) return null;
      return ReminderScheduleRequest(cancelIds: [reminder.id]);
    });
    await _emitReminderSchedule(schedule);
  }

  Future<InventoryNode> _createGoodsContextNode({
    required String name,
    required NodeType type,
    required String parentId,
    bool awaitingSheetConsultation = false,
  }) async {
    final normalizedName = InventoryName.normalizeForStorage(name);
    final inventoryId = await _requireInventoryId();
    await _requireValidParent(
      parentId,
      inventoryId,
      childSpace: InventorySpace.goods,
    );
    _rejectGoodsSimpleUnderPermanentRoot(
      space: InventorySpace.goods,
      type: type,
      parentId: parentId,
    );
    await _requireUniqueGoodsName(
      space: InventorySpace.goods,
      type: type,
      name: normalizedName,
    );
    final quantity = type.isItem ? defaultItemQuantity : null;
    final id = _generateId();
    final now = _timestamp();
    final siblingOrder = await _nextSiblingOrder(
      inventoryId: inventoryId,
      space: InventorySpace.goods,
      parentId: parentId,
    );
    await _db
        .into(_db.nodes)
        .insert(
          NodesCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            parentId: Value(parentId),
            space: Value(InventorySpace.goods.storageValue),
            name: normalizedName,
            nodeType: type.storageValue,
            quantity: Value(quantity),
            condition: const Value(null),
            valueMode: const Value(null),
            financialValueCents: const Value(null),
            sentimentalValue: const Value(null),
            stockUnit: const Value(null),
            stockReference: const Value(null),
            desiredQuantity: const Value(null),
            targetPriceCents: const Value(null),
            siblingOrder: Value(siblingOrder),
            objective: Value(ItemObjective.none.storageValue),
            awaitingSheetConsultation: Value(awaitingSheetConsultation),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return _toNode(await _requireNode(id));
  }

  /// Keeps the objective-origin action aligned with the goods objective (V4-13).
  ///
  /// - Same objective → no-op (no duplication; no recreate after manual delete).
  /// - Objective → Aucun → remove the previous objective-origin action.
  /// - Change of objective → update that action in place (notes / id / reminder
  ///   preserved); create only when none exists for the previous origin.
  /// - Manual actions are never touched.
  ///
  /// Returns the OS schedule work for reminders removed by CASCADE (cancel) or
  /// whose notification title changed (reconcile).
  Future<ReminderScheduleRequest?> _syncObjectiveActions(
    String nodeId,
    ItemObjective previous,
    ItemObjective next,
  ) async {
    if (previous == next) return null;
    final previousOrigin = ActionOrigin.forObjective(previous);
    final nextOrigin = ActionOrigin.forObjective(next);

    if (nextOrigin == null) {
      if (previousOrigin == null) return null;
      final removed =
          await (_db.select(_db.inventoryActions)..where(
                (row) =>
                    row.targetNodeId.equals(nodeId) &
                    row.origin.equals(previousOrigin.storageValue),
              ))
              .get();
      final cancelIds = [
        for (final action in removed) ...await _reminderIdsForAction(action.id),
      ];
      await (_db.delete(_db.inventoryActions)..where(
            (row) =>
                row.targetNodeId.equals(nodeId) &
                row.origin.equals(previousOrigin.storageValue),
          ))
          .go();
      return cancelIds.isEmpty
          ? null
          : ReminderScheduleRequest(cancelIds: cancelIds);
    }

    if (previousOrigin != null) {
      final existing = await _findActionByOrigin(nodeId, previousOrigin);
      if (existing != null) {
        final cancelIds = <String>[];
        final conflict = await _findActionByOrigin(nodeId, nextOrigin);
        if (conflict != null && conflict.id != existing.id) {
          cancelIds.addAll(await _reminderIdsForAction(conflict.id));
          await (_db.delete(_db.inventoryActions)
                ..where((row) => row.id.equals(conflict.id)))
              .go();
        }
        final now = _timestamp();
        await (_db.update(_db.inventoryActions)
              ..where((row) => row.id.equals(existing.id)))
            .write(
              InventoryActionsCompanion(
                origin: Value(nextOrigin.storageValue),
                title: Value(
                  InventoryName.normalizeForStorage(
                    _titleForObjective(next),
                    existingStored: existing.title,
                  ),
                ),
                updatedAt: Value(now),
              ),
            );
        final reconcileIds = await _reminderIdsForAction(
          existing.id,
          enabledOnly: true,
        );
        return cancelIds.isEmpty && reconcileIds.isEmpty
            ? null
            : ReminderScheduleRequest(
                reconcileIds: reconcileIds,
                cancelIds: cancelIds,
              );
      }
    }

    await _ensureObjectiveAction(nodeId, next);
    return null;
  }

  Future<List<String>> _reminderIdsForAction(
    String actionId, {
    bool enabledOnly = false,
  }) async {
    final reminder = await (_db.select(
      _db.reminders,
    )..where((r) => r.actionId.equals(actionId))).getSingleOrNull();
    if (reminder == null || (enabledOnly && !reminder.enabled)) return const [];
    return [reminder.id];
  }

  /// Enabled reminders whose notification body shows [nodeId]'s name.
  Future<ReminderScheduleRequest?> _reconcileRemindersTargeting(
    String nodeId,
  ) async {
    final actionRows = await (_db.select(
      _db.inventoryActions,
    )..where((a) => a.targetNodeId.equals(nodeId))).get();
    final reconcileIds = [
      for (final action in actionRows)
        ...await _reminderIdsForAction(action.id, enabledOnly: true),
    ];
    return reconcileIds.isEmpty
        ? null
        : ReminderScheduleRequest(reconcileIds: reconcileIds);
  }

  static ReminderScheduleRequest? _mergeSchedules(
    ReminderScheduleRequest? a,
    ReminderScheduleRequest? b,
  ) {
    if (a == null) return b;
    if (b == null) return a;
    return ReminderScheduleRequest(
      reconcileIds: {...a.reconcileIds, ...b.reconcileIds}.toList(),
      cancelIds: {...a.cancelIds, ...b.cancelIds}.toList(),
      reconcileAll: a.reconcileAll || b.reconcileAll,
      cancelAll: a.cancelAll || b.cancelAll,
    );
  }

  Future<void> _ensureObjectiveAction(
    String nodeId,
    ItemObjective objective,
  ) async {
    final origin = ActionOrigin.forObjective(objective);
    if (origin == null) return;
    final existing = await _findActionByOrigin(nodeId, origin);
    if (existing != null) return;
    await _insertAction(
      targetNodeId: nodeId,
      title: _titleForObjective(objective),
      origin: origin,
      // §3.8: objective → action without Action sheet presentation.
      awaitingSheetConsultation: true,
    );
  }

  Future<InventoryAction> _insertAction({
    required String targetNodeId,
    required String title,
    required ActionOrigin origin,
    String? notes,
    bool awaitingSheetConsultation = false,
  }) async {
    final normalized = InventoryName.normalizeForStorage(title);
    final inventoryId = await _requireInventoryId();
    final target = await _requireNode(targetNodeId);
    if (target.inventoryId != inventoryId) {
      throw const InventoryException(InventoryErrorCode.inventoryMismatch);
    }
    final id = _generateId();
    final now = _timestamp();
    final normalizedNotes = _normalizeActionNotes(notes);
    await _db
        .into(_db.inventoryActions)
        .insert(
          InventoryActionsCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            targetNodeId: targetNodeId,
            title: normalized,
            origin: origin.storageValue,
            notes: Value(normalizedNotes),
            awaitingSheetConsultation: Value(awaitingSheetConsultation),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return _toAction(await _requireAction(id));
  }

  /// Blank / whitespace-only notes are stored as null.
  static String? _normalizeActionNotes(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    // Soft ceiling — mémoire libre, pas un document.
    if (trimmed.length > 2000) {
      return trimmed.substring(0, 2000);
    }
    return trimmed;
  }

  Future<void> _requireAdmissibleActionTarget(String nodeId) async {
    final node = await _requireNode(nodeId);
    _requireActive(node);
    if (InventorySpace.parse(node.space) != InventorySpace.goods) {
      throw const InventoryException(InventoryErrorCode.invalidActionTarget);
    }
    final type = _nodeType(node);
    if (type != NodeType.location &&
        type != NodeType.item &&
        type != NodeType.itemContainer) {
      throw const InventoryException(InventoryErrorCode.invalidActionTarget);
    }
  }

  Future<void> _requireNoActionsInSubtree(String nodeId) async {
    final ids = await _subtreeNodeIds(nodeId);
    if (ids.isEmpty) return;
    final hit =
        await (_db.select(_db.inventoryActions)
              ..where((action) => action.targetNodeId.isIn(ids))
              ..limit(1))
            .getSingleOrNull();
    if (hit != null) {
      throw const InventoryException(InventoryErrorCode.nodeHasActions);
    }
  }

  Future<List<String>> _subtreeNodeIds(String rootId) async {
    final ids = <String>[rootId];
    final queue = <String>[rootId];
    while (queue.isNotEmpty) {
      final parentId = queue.removeAt(0);
      final children = await (_db.select(
        _db.nodes,
      )..where((node) => node.parentId.equals(parentId))).get();
      for (final child in children) {
        if (child.status != NodeStatus.active.storageValue) continue;
        ids.add(child.id);
        queue.add(child.id);
      }
    }
    return ids;
  }

  Future<InventoryActionRow> _requireAction(String actionId) async {
    final row = await (_db.select(
      _db.inventoryActions,
    )..where((action) => action.id.equals(actionId))).getSingleOrNull();
    if (row == null) {
      throw const InventoryException(InventoryErrorCode.actionNotFound);
    }
    return row;
  }

  Future<InventoryActionRow?> _findActionByOrigin(
    String targetNodeId,
    ActionOrigin origin,
  ) {
    return (_db.select(_db.inventoryActions)
          ..where(
            (row) =>
                row.targetNodeId.equals(targetNodeId) &
                row.origin.equals(origin.storageValue),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  static String _titleForObjective(ItemObjective objective) =>
      switch (objective) {
        ItemObjective.sell => 'Vendre',
        ItemObjective.donate => 'Donner',
        ItemObjective.repair => 'Réparer',
        ItemObjective.none => '',
      };

  static InventoryAction _toAction(InventoryActionRow row) => InventoryAction(
    id: row.id,
    targetNodeId: row.targetNodeId,
    title: row.title,
    origin: ActionOrigin.parse(row.origin),
    notes: row.notes,
    createdAt: DateTime.parse(row.createdAt),
    updatedAt: DateTime.parse(row.updatedAt),
    awaitingSheetConsultation: row.awaitingSheetConsultation,
  );

  // --- Reminders (V4-04) ---------------------------------------------------

  Future<InventoryReminder?> getReminderForNode(String nodeId) => _run(() async {
    final row = await (_db.select(
      _db.reminders,
    )..where((r) => r.nodeId.equals(nodeId))).getSingleOrNull();
    return row == null ? null : _toReminder(row);
  });

  Future<InventoryReminder?> getReminderForAction(String actionId) =>
      _run(() async {
        final row = await (_db.select(
          _db.reminders,
        )..where((r) => r.actionId.equals(actionId))).getSingleOrNull();
        return row == null ? null : _toReminder(row);
      });

  Future<InventoryReminder?> getReminder(String reminderId) => _run(() async {
    final row = await (_db.select(
      _db.reminders,
    )..where((r) => r.id.equals(reminderId))).getSingleOrNull();
    return row == null ? null : _toReminder(row);
  });

  Future<List<InventoryReminder>> listReminders() => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.reminders)
              ..where((r) => r.inventoryId.equals(inventoryId))
              ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
            .get();
    return rows.map(_toReminder).toList(growable: false);
  });

  /// Due, unacknowledged attention entries for the transversal bell (V4-RAP-04-C2).
  ///
  /// One entry per reminder. No age ceiling (G). Does not use sticky
  /// [ReminderPolicy.isBellRelevant]. Sorted: today first, then previous,
  /// newest occurrence first within each group.
  Future<List<BellReminderEntry>> listBellReminders() => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.reminders)
              ..where((r) => r.inventoryId.equals(inventoryId))
              ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
            .get();
    final now = _clock();
    final out = <BellReminderEntry>[];
    for (final row in rows) {
      final reminder = _toReminder(row);
      final schedulable = await _isReminderEffectivelySchedulable(row.id);
      if (!ReminderPolicy.needsAttention(
        anchorAt: reminder.anchorAt,
        intervalDays: reminder.intervalDays,
        enabled: reminder.enabled,
        effectivelySchedulable: schedulable,
        snoozeUntil: reminder.snoozeUntil,
        acknowledgedOccurrenceAt: reminder.acknowledgedOccurrenceAt,
        now: now,
        hour: reminder.reminderHour,
        minute: reminder.reminderMinute,
      )) {
        continue;
      }
      final occurrence = ReminderPolicy.latestDueOccurrenceAt(
        anchorAt: reminder.anchorAt,
        intervalDays: reminder.intervalDays,
        enabled: reminder.enabled,
        effectivelySchedulable: schedulable,
        snoozeUntil: reminder.snoozeUntil,
        now: now,
        hour: reminder.reminderHour,
        minute: reminder.reminderMinute,
      );
      if (occurrence == null) continue;
      final entry = await _bellEntryFor(reminder, occurrenceDue: occurrence);
      if (entry != null) out.add(entry);
    }
    out.sort((a, b) {
      final aToday =
          ReminderPolicy.drawerOccurrenceAgeDays(
            occurrenceDue: a.occurrenceDue,
            now: now,
          ) ==
          0;
      final bToday =
          ReminderPolicy.drawerOccurrenceAgeDays(
            occurrenceDue: b.occurrenceDue,
            now: now,
          ) ==
          0;
      if (aToday != bToday) return aToday ? -1 : 1;
      return b.occurrenceDue.compareTo(a.occurrenceDue);
    });
    return List.unmodifiable(out);
  });

  /// Labels for Android notification content (same source as the bell).
  Future<ReminderNotificationPresentation?> reminderNotificationPresentation(
    String reminderId,
  ) => _run(() async {
    final row =
        await (_db.select(_db.reminders)
              ..where((r) => r.id.equals(reminderId)))
            .getSingleOrNull();
    if (row == null) return null;
    final reminder = _toReminder(row);
    final schedulable = await _isReminderEffectivelySchedulable(row.id);
    final occurrence =
        ReminderPolicy.latestDueOccurrenceAt(
          anchorAt: reminder.anchorAt,
          intervalDays: reminder.intervalDays,
          enabled: reminder.enabled,
          effectivelySchedulable: schedulable,
          snoozeUntil: reminder.snoozeUntil,
          now: _clock(),
          hour: reminder.reminderHour,
          minute: reminder.reminderMinute,
        ) ??
        ReminderPolicy.firstDueAfterActivation(
          anchorAt: reminder.anchorAt,
          intervalDays: reminder.intervalDays,
          hour: reminder.reminderHour,
          minute: reminder.reminderMinute,
        );
    final entry = await _bellEntryFor(reminder, occurrenceDue: occurrence);
    if (entry == null) return null;
    return ReminderNotificationPresentation(
      title: entry.title,
      body: entry.subtitle,
    );
  });

  /// Earliest instant when bell membership may change (enter attention / leave snooze).
  ///
  /// Used to refresh the AppBar pill without polling. Null when nothing pending.
  /// Leave-by-age (former J3) is no longer a membership transition (V4-RAP-04-C2).
  Future<DateTime?> nextBellRelevanceTransitionAt() => _run(() async {
    final inventoryId = await _requireInventoryId();
    final rows =
        await (_db.select(_db.reminders)
              ..where((r) => r.inventoryId.equals(inventoryId)))
            .get();
    final now = _clock();
    DateTime? soonest;
    void consider(DateTime? candidate) {
      if (candidate == null || !candidate.isAfter(now)) return;
      if (soonest == null || candidate.isBefore(soonest!)) {
        soonest = candidate;
      }
    }

    for (final row in rows) {
      final reminder = _toReminder(row);
      final schedulable = await _isReminderEffectivelySchedulable(row.id);
      if (!reminder.enabled || !schedulable) continue;

      final snooze = reminder.snoozeUntil;
      if (snooze != null && now.isBefore(snooze)) {
        consider(snooze);
        continue;
      }

      if (ReminderPolicy.needsAttention(
        anchorAt: reminder.anchorAt,
        intervalDays: reminder.intervalDays,
        enabled: reminder.enabled,
        effectivelySchedulable: schedulable,
        snoozeUntil: reminder.snoozeUntil,
        acknowledgedOccurrenceAt: reminder.acknowledgedOccurrenceAt,
        now: now,
        hour: reminder.reminderHour,
        minute: reminder.reminderMinute,
      )) {
        // Membership leaves only on acknowledge / snooze / disable / delete.
        continue;
      }

      consider(
        ReminderPolicy.nextDue(
          anchorAt: reminder.anchorAt,
          intervalDays: reminder.intervalDays,
          enabled: reminder.enabled,
          effectivelySchedulable: schedulable,
          snoozeUntil: reminder.snoozeUntil,
          now: now,
          hour: reminder.reminderHour,
          minute: reminder.reminderMinute,
        ),
      );
    }
    return soonest;
  });

  Future<BellReminderEntry?> _bellEntryFor(
    InventoryReminder reminder, {
    required DateTime occurrenceDue,
  }) async {
    if (reminder.actionId != null) {
      final action = await (_db.select(
        _db.inventoryActions,
      )..where((a) => a.id.equals(reminder.actionId!))).getSingleOrNull();
      if (action == null) return null;
      final target = await (_db.select(
        _db.nodes,
      )..where((n) => n.id.equals(action.targetNodeId))).getSingleOrNull();
      if (target == null) return null;
      return BellReminderEntry(
        reminder: reminder,
        title: action.title,
        subtitle: target.name,
        space: BellReminderEntry.spaceActions,
        actionId: action.id,
        nodeId: target.id,
        actionOrigin: ActionOrigin.parse(action.origin),
        actionNotes: action.notes,
        occurrenceDue: occurrenceDue,
      );
    }
    final node = await (_db.select(
      _db.nodes,
    )..where((n) => n.id.equals(reminder.nodeId!))).getSingleOrNull();
    if (node == null) return null;
    final space = InventorySpace.parse(node.space);
    return BellReminderEntry(
      reminder: reminder,
      title: node.name,
      subtitle: switch (space) {
        InventorySpace.goods => 'Biens',
        InventorySpace.stock => 'Stock',
        InventorySpace.toBuy => 'À acheter',
      },
      space: space.storageValue,
      nodeId: node.id,
      occurrenceDue: occurrenceDue,
    );
  }

  /// Creates or updates the single reminder for a node. Defaults: 7 days, enabled.
  Future<InventoryReminder> configureNodeReminder(
    String nodeId, {
    int? intervalDays,
    bool? enabled,
  }) async {
    final outcome = await _run(() async {
      await _requireAdmissibleReminderNode(nodeId);
      final existing = await (_db.select(
        _db.reminders,
      )..where((r) => r.nodeId.equals(nodeId))).getSingleOrNull();
      if (existing == null) {
        final created = await _insertReminder(
          nodeId: nodeId,
          actionId: null,
          intervalDays: intervalDays ?? ReminderDefaults.initialIntervalDays,
          enabled: enabled ?? true,
        );
        return (
          reminder: created,
          schedule: ReminderScheduleRequest(reconcileIds: [created.id]),
        );
      }
      final updated = await _mutateReminderRow(
        existing,
        intervalDays: intervalDays,
        enabled: enabled,
      );
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(
          reconcileIds: updated.enabled ? [updated.id] : const [],
          cancelIds: updated.enabled ? const [] : [updated.id],
        ),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  /// Creates or updates the single reminder for an action.
  Future<InventoryReminder> configureActionReminder(
    String actionId, {
    int? intervalDays,
    bool? enabled,
    int? reminderHour,
    int? reminderMinute,
  }) async {
    final outcome = await _run(() async {
      await _requireAction(actionId);
      final existing = await (_db.select(
        _db.reminders,
      )..where((r) => r.actionId.equals(actionId))).getSingleOrNull();
      if (existing == null) {
        final created = await _insertReminder(
          nodeId: null,
          actionId: actionId,
          intervalDays: intervalDays ?? ReminderDefaults.initialIntervalDays,
          enabled: enabled ?? true,
          reminderHour: reminderHour ?? ReminderDefaults.morningHour,
          reminderMinute: reminderMinute ?? ReminderDefaults.morningMinute,
        );
        return (
          reminder: created,
          schedule: ReminderScheduleRequest(reconcileIds: [created.id]),
        );
      }
      final updated = await _mutateReminderRow(
        existing,
        intervalDays: intervalDays,
        enabled: enabled,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      );
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(
          reconcileIds: updated.enabled ? [updated.id] : const [],
          cancelIds: updated.enabled ? const [] : [updated.id],
        ),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  Future<InventoryReminder> setReminderInterval(
    String reminderId,
    int intervalDays,
  ) async {
    final outcome = await _run(() async {
      final row = await _requireReminder(reminderId);
      _requireConfigurableReminder(row);
      final updated = await _mutateReminderRow(
        row,
        intervalDays: intervalDays,
      );
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(
          reconcileIds: updated.enabled ? [updated.id] : const [],
          cancelIds: updated.enabled ? const [] : [updated.id],
        ),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  /// Cycles interval through [ReminderDefaults.quickCycleDays] (V4-05-C5).
  Future<InventoryReminder> cycleReminderInterval(String reminderId) async {
    final current = await getReminder(reminderId);
    if (current == null) {
      throw const InventoryException(InventoryErrorCode.reminderNotFound);
    }
    return setReminderInterval(
      reminderId,
      ReminderDefaults.nextQuickCycleDays(current.intervalDays),
    );
  }

  Future<InventoryReminder> setReminderEnabled(
    String reminderId,
    bool enabled,
  ) async {
    final outcome = await _run(() async {
      final row = await _requireReminder(reminderId);
      _requireConfigurableReminder(row);
      final updated = await _mutateReminderRow(row, enabled: enabled);
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(
          reconcileIds: updated.enabled ? [updated.id] : const [],
          cancelIds: updated.enabled ? const [] : [updated.id],
        ),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  /// One-shot same-day snooze in minutes; does not change [intervalDays] or [anchorAt].
  ///
  /// Refuses durations that would cross local midnight (V4-RAP-04-C1 §4.6).
  /// Legacy day-based [InventoryReminder.snoozeUntil] values already stored are
  /// left untouched until they expire — this API only writes new minute reports.
  Future<InventoryReminder> snoozeReminder(
    String reminderId, {
    int snoozeMinutes = ReminderDefaults.initialSnoozeMinutes,
  }) async {
    final outcome = await _run(() async {
      final row = await _requireReminder(reminderId);
      _requireConfigurableReminder(row);
      if (!row.enabled) {
        throw const InventoryException(InventoryErrorCode.invalidReminderTarget);
      }
      final until = ReminderPolicy.snoozeUntilFromMinutes(
        now: _clock(),
        snoozeMinutes: snoozeMinutes,
      );
      final now = _timestamp();
      await (_db.update(
        _db.reminders,
      )..where((r) => r.id.equals(reminderId))).write(
        RemindersCompanion(
          snoozeUntil: Value(until.toIso8601String()),
          updatedAt: Value(now),
        ),
      );
      final updated = _toReminder(await _requireReminder(reminderId));
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(reconcileIds: [updated.id]),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  /// Acknowledges the current due attention for [reminderId] (Consulter / Vu).
  ///
  /// Does not change recurrence ([intervalDays], [anchorAt]) nor clear an
  /// active snooze. No-op when there is no unacknowledged due occurrence.
  Future<InventoryReminder> acknowledgeReminderAttention(
    String reminderId,
  ) async {
    final outcome = await _run(() async {
      final row = await _requireReminder(reminderId);
      final reminder = _toReminder(row);
      final schedulable = await _isReminderEffectivelySchedulable(reminderId);
      final now = _clock();
      final occurrence = ReminderPolicy.latestDueOccurrenceAt(
        anchorAt: reminder.anchorAt,
        intervalDays: reminder.intervalDays,
        enabled: reminder.enabled,
        effectivelySchedulable: schedulable,
        snoozeUntil: reminder.snoozeUntil,
        now: now,
        hour: reminder.reminderHour,
        minute: reminder.reminderMinute,
      );
      if (occurrence == null) {
        return (
          reminder: reminder,
          schedule: const ReminderScheduleRequest(),
        );
      }
      final ack = reminder.acknowledgedOccurrenceAt;
      if (ack != null && !occurrence.isAfter(ack)) {
        return (
          reminder: reminder,
          schedule: const ReminderScheduleRequest(),
        );
      }
      final stamp = _timestamp();
      await (_db.update(
        _db.reminders,
      )..where((r) => r.id.equals(reminderId))).write(
        RemindersCompanion(
          acknowledgedOccurrenceAt: Value(occurrence.toIso8601String()),
          updatedAt: Value(stamp),
        ),
      );
      final updated = _toReminder(await _requireReminder(reminderId));
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(reconcileIds: [updated.id]),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  /// Acknowledges attention for the reminder attached to [actionId], if any.
  Future<InventoryReminder?> acknowledgeReminderAttentionForAction(
    String actionId,
  ) async {
    final reminder = await getReminderForAction(actionId);
    if (reminder == null) return null;
    return acknowledgeReminderAttention(reminder.id);
  }

  /// Applies an absolute same-day snooze written by a native notification action.
  ///
  /// Used when Flutter drains a pending intervention whose SQLite write failed.
  /// Refuses overnight values; does not change [intervalDays] or [anchorAt].
  Future<InventoryReminder> applyReminderSnoozeUntil(
    String reminderId,
    DateTime snoozeUntil,
  ) async {
    final outcome = await _run(() async {
      final row = await _requireReminder(reminderId);
      _requireConfigurableReminder(row);
      if (!row.enabled) {
        throw const InventoryException(InventoryErrorCode.invalidReminderTarget);
      }
      final now = _clock();
      final localUntil =
          snoozeUntil.isUtc ? snoozeUntil.toLocal() : snoozeUntil;
      final localNow = now.isUtc ? now.toLocal() : now;
      if (localUntil.year != localNow.year ||
          localUntil.month != localNow.month ||
          localUntil.day != localNow.day ||
          !localUntil.isAfter(localNow)) {
        throw const InventoryException(InventoryErrorCode.invalidReminderSnooze);
      }
      final stamp = _timestamp();
      await (_db.update(
        _db.reminders,
      )..where((r) => r.id.equals(reminderId))).write(
        RemindersCompanion(
          snoozeUntil: Value(localUntil.toIso8601String()),
          updatedAt: Value(stamp),
        ),
      );
      final updated = _toReminder(await _requireReminder(reminderId));
      return (
        reminder: updated,
        schedule: ReminderScheduleRequest(reconcileIds: [updated.id]),
      );
    });
    await _emitReminderSchedule(outcome.schedule);
    return outcome.reminder;
  }

  Future<void> deleteReminder(String reminderId) async {
    final schedule = await _run(() async {
      await _requireReminder(reminderId);
      await (_db.delete(
        _db.reminders,
      )..where((r) => r.id.equals(reminderId))).go();
      return ReminderScheduleRequest(cancelIds: [reminderId]);
    });
    await _emitReminderSchedule(schedule);
  }

  /// Whether the reminder is effectively schedulable right now.
  Future<bool> isReminderEffectivelySchedulable(String reminderId) =>
      _run(() => _isReminderEffectivelySchedulable(reminderId));

  /// Whether the reminder currently needs attention (due, unacknowledged, not snoozed).
  Future<bool> reminderNeedsAttention(String reminderId) => _run(() async {
    final row = await _requireReminder(reminderId);
    final reminder = _toReminder(row);
    final schedulable = await _isReminderEffectivelySchedulable(reminderId);
    return ReminderPolicy.needsAttention(
      anchorAt: reminder.anchorAt,
      intervalDays: reminder.intervalDays,
      enabled: reminder.enabled,
      effectivelySchedulable: schedulable,
      snoozeUntil: reminder.snoozeUntil,
      acknowledgedOccurrenceAt: reminder.acknowledgedOccurrenceAt,
      now: _clock(),
      hour: reminder.reminderHour,
      minute: reminder.reminderMinute,
    );
  });

  Future<DateTime?> nextDueForReminder(String reminderId) => _run(() async {
    final row = await _requireReminder(reminderId);
    final schedulable = await _isReminderEffectivelySchedulable(reminderId);
    return ReminderPolicy.nextDue(
      anchorAt: DateTime.parse(row.anchorAt),
      intervalDays: row.intervalDays,
      enabled: row.enabled,
      effectivelySchedulable: schedulable,
      snoozeUntil: row.snoozeUntil == null
          ? null
          : DateTime.parse(row.snoozeUntil!),
      now: _clock(),
      hour: row.reminderHour,
      minute: row.reminderMinute,
    );
  });

  Future<void> reconcileAllReminderSchedules() async {
    await _emitReminderSchedule(
      const ReminderScheduleRequest(reconcileAll: true),
    );
  }

  Future<ReminderScheduleRequest?> _applyStockLevelReminderSideEffects({
    required String nodeId,
    required int oldQuarters,
    required int newQuarters,
  }) async {
    // V4-05-C6: node reminders are never scheduled. Keep any legacy row, but
    // ensure OS planning stays cancelled when stock level changes.
    final reminder = await (_db.select(
      _db.reminders,
    )..where((r) => r.nodeId.equals(nodeId))).getSingleOrNull();
    if (reminder == null) return null;
    final _ = (oldQuarters, newQuarters);
    return ReminderScheduleRequest(cancelIds: [reminder.id]);
  }

  Future<ReminderScheduleRequest?> _deleteReminderForNodeId(String nodeId) async {
    final row = await (_db.select(
      _db.reminders,
    )..where((r) => r.nodeId.equals(nodeId))).getSingleOrNull();
    if (row == null) return null;
    await (_db.delete(
      _db.reminders,
    )..where((r) => r.id.equals(row.id))).go();
    return ReminderScheduleRequest(cancelIds: [row.id]);
  }

  Future<InventoryReminder> _insertReminder({
    required String? nodeId,
    required String? actionId,
    required int intervalDays,
    required bool enabled,
    int reminderHour = ReminderDefaults.morningHour,
    int reminderMinute = ReminderDefaults.morningMinute,
  }) async {
    if (intervalDays < 1 ||
        reminderHour < 0 ||
        reminderHour > 23 ||
        reminderMinute < 0 ||
        reminderMinute > 59) {
      throw const InventoryException(InventoryErrorCode.invalidReminderInterval);
    }
    if ((nodeId == null) == (actionId == null)) {
      throw const InventoryException(InventoryErrorCode.invalidReminderTarget);
    }
    final inventoryId = await _requireInventoryId();
    if (nodeId != null) {
      final clash = await (_db.select(
        _db.reminders,
      )..where((r) => r.nodeId.equals(nodeId))).getSingleOrNull();
      if (clash != null) {
        throw const InventoryException(InventoryErrorCode.reminderAlreadyExists);
      }
    } else {
      final clash = await (_db.select(
        _db.reminders,
      )..where((r) => r.actionId.equals(actionId!))).getSingleOrNull();
      if (clash != null) {
        throw const InventoryException(InventoryErrorCode.reminderAlreadyExists);
      }
    }
    final id = _generateId();
    final nowClock = _clock();
    final now = _timestamp();
    await _db
        .into(_db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: id,
            inventoryId: inventoryId,
            nodeId: Value(nodeId),
            actionId: Value(actionId),
            intervalDays: intervalDays,
            enabled: enabled,
            anchorAt: nowClock.toIso8601String(),
            snoozeUntil: const Value(null),
            reminderHour: Value(reminderHour),
            reminderMinute: Value(reminderMinute),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return _toReminder(await _requireReminder(id));
  }

  Future<InventoryReminder> _mutateReminderRow(
    ReminderRow row, {
    int? intervalDays,
    bool? enabled,
    int? reminderHour,
    int? reminderMinute,
  }) async {
    final nextInterval = intervalDays ?? row.intervalDays;
    final nextHour = reminderHour ?? row.reminderHour;
    final nextMinute = reminderMinute ?? row.reminderMinute;
    if (nextInterval < 1 ||
        nextHour < 0 ||
        nextHour > 23 ||
        nextMinute < 0 ||
        nextMinute > 59) {
      throw const InventoryException(InventoryErrorCode.invalidReminderInterval);
    }
    final nextEnabled = enabled ?? row.enabled;
    final intervalChanged = nextInterval != row.intervalDays;
    final enabledChanged = nextEnabled != row.enabled;
    final reactivating = !row.enabled && nextEnabled;
    final deactivating = row.enabled && !nextEnabled;
    // D4: changing only hour/minute preserves anchor_at (does not reset cycle).
    final resetAnchor = intervalChanged || reactivating;
    final nowClock = _clock();
    final now = _timestamp();
    await (_db.update(
      _db.reminders,
    )..where((r) => r.id.equals(row.id))).write(
      RemindersCompanion(
        intervalDays: Value(nextInterval),
        enabled: Value(nextEnabled),
        reminderHour: Value(nextHour),
        reminderMinute: Value(nextMinute),
        anchorAt: resetAnchor
            ? Value(nowClock.toIso8601String())
            : const Value.absent(),
        snoozeUntil: (deactivating || resetAnchor)
            ? const Value(null)
            : const Value.absent(),
        acknowledgedOccurrenceAt: (deactivating || resetAnchor)
            ? const Value(null)
            : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
    // Silence unused warning when only timestamps change.
    if (!intervalChanged && !enabledChanged) {
      // no-op path still refreshes updatedAt above when called with same values
    }
    return _toReminder(await _requireReminder(row.id));
  }

  Future<void> _requireAdmissibleReminderNode(String nodeId) async {
    await _requireNode(nodeId);
    // V4-05-C6: node reminders (Biens / Stock / À acheter) are not configurable.
    // Legacy rows may remain in SQLite; use Actions for new reminders.
    throw const InventoryException(InventoryErrorCode.invalidReminderTarget);
  }

  /// Mutating interval / enable / snooze is allowed for action reminders only.
  void _requireConfigurableReminder(ReminderRow row) {
    if (row.actionId == null) {
      throw const InventoryException(InventoryErrorCode.invalidReminderTarget);
    }
  }

  Future<ReminderRow> _requireReminder(String reminderId) async {
    final row = await (_db.select(
      _db.reminders,
    )..where((r) => r.id.equals(reminderId))).getSingleOrNull();
    if (row == null) {
      throw const InventoryException(InventoryErrorCode.reminderNotFound);
    }
    return row;
  }

  Future<bool> _isReminderEffectivelySchedulable(String reminderId) async {
    final row = await _requireReminder(reminderId);
    if (!row.enabled) return false;
    if (row.actionId != null) {
      final action = await (_db.select(
        _db.inventoryActions,
      )..where((a) => a.id.equals(row.actionId!))).getSingleOrNull();
      if (action == null) return false;
      final target = await (_db.select(
        _db.nodes,
      )..where((n) => n.id.equals(action.targetNodeId))).getSingleOrNull();
      return target != null &&
          target.status == NodeStatus.active.storageValue;
    }
    final node = await (_db.select(
      _db.nodes,
    )..where((n) => n.id.equals(row.nodeId!))).getSingleOrNull();
    if (node == null || node.status != NodeStatus.active.storageValue) {
      return false;
    }
    // V4-05-C6: legacy node reminders (any space) stay in SQLite but are never
    // scheduled — no silent delete, no auto-conversion to Actions.
    final _ = InventorySpace.parse(node.space);
    return false;
  }

  static InventoryReminder _toReminder(ReminderRow row) => InventoryReminder(
    id: row.id,
    inventoryId: row.inventoryId,
    nodeId: row.nodeId,
    actionId: row.actionId,
    intervalDays: row.intervalDays,
    enabled: row.enabled,
    anchorAt: DateTime.parse(row.anchorAt),
    snoozeUntil: row.snoozeUntil == null
        ? null
        : DateTime.parse(row.snoozeUntil!),
    acknowledgedOccurrenceAt: row.acknowledgedOccurrenceAt == null
        ? null
        : DateTime.parse(row.acknowledgedOccurrenceAt!),
    reminderHour: row.reminderHour,
    reminderMinute: row.reminderMinute,
    createdAt: DateTime.parse(row.createdAt),
    updatedAt: DateTime.parse(row.updatedAt),
  );

  Future<void> _emitReminderSchedule(ReminderScheduleRequest? request) async {
    if (request == null) return;
    if (!request.reconcileAll &&
        !request.cancelAll &&
        request.reconcileIds.isEmpty &&
        request.cancelIds.isEmpty) {
      return;
    }
    final hook = _onReminderSchedule;
    if (hook != null) {
      try {
        await hook(request);
      } on Exception {
        // Domain remains source of truth; OS retry on next reconcile.
      }
    }
    // Bell pill / presentation surfaces — independent of OS delivery.
    onReminderSurfaceChanged?.call();
  }

  Future<InventoryNode> _ensurePermanentRoot(InventorySpace space) async {
    final inventoryId = await _requireInventoryId();
    final rootId = PermanentRoots.idFor(space);
    final now = _timestamp();
    final existing = await (_db.select(
      _db.nodes,
    )..where((node) => node.id.equals(rootId))).getSingleOrNull();

    if (existing == null) {
      await _db
          .into(_db.nodes)
          .insert(
            NodesCompanion.insert(
              id: rootId,
              inventoryId: inventoryId,
              parentId: const Value(null),
              space: Value(space.storageValue),
              name: PermanentRoots.defaultName,
              nodeType: NodeType.location.storageValue,
              quantity: const Value(null),
              condition: const Value(null),
              valueMode: const Value(null),
              financialValueCents: const Value(null),
              sentimentalValue: const Value(null),
              stockUnit: const Value(null),
              stockReference: const Value(null),
              desiredQuantity: const Value(null),
              targetPriceCents: const Value(null),
              siblingOrder: const Value(0),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      // Keep custom name; restore root invariants if a backup drifted.
      await _writeNode(
        rootId,
        NodesCompanion(
          inventoryId: Value(inventoryId),
          parentId: const Value(null),
          space: Value(space.storageValue),
          nodeType: Value(NodeType.location.storageValue),
          status: Value(NodeStatus.active.storageValue),
          withdrawalReason: const Value(null),
          withdrawnAt: const Value(null),
        ),
      );
    }

    final orphans =
        await (_db.select(_db.nodes)
              ..where(
                (node) =>
                    node.inventoryId.equals(inventoryId) &
                    node.parentId.isNull() &
                    node.space.equals(space.storageValue) &
                    node.nodeType.equals(NodeType.location.storageValue) &
                    node.status.equals(NodeStatus.active.storageValue) &
                    node.id.isNotValue(rootId),
              )
              ..orderBy(_bySiblingOrder))
            .get();

    var order = 0;
    for (final orphan in orphans) {
      order += 1;
      await _writeNode(
        orphan.id,
        NodesCompanion(
          parentId: Value(rootId),
          siblingOrder: Value(order),
        ),
      );
    }

    return _toNode(await _requireNode(rootId));
  }

  Future<List<NodeDocument>> listNodeDocuments(String nodeId) => _run(() async {
    await _requireNode(nodeId);
    final rows = await _documentRowsForNode(nodeId);
    return [for (final row in rows) _toDocument(row)];
  });

  /// Whether the node has at least one supporting document (no payload load).
  Future<bool> nodeHasDocuments(String nodeId) => _run(() async {
    await _requireNode(nodeId);
    final rows =
        await (_db.select(_db.nodeDocuments)
              ..where((doc) => doc.nodeId.equals(nodeId))
              ..limit(1))
            .get();
    return rows.isNotEmpty;
  });

  /// Replaces the document set for a goods item. Returns relative paths that
  /// were removed and should be deleted from disk by the caller.
  Future<List<String>> syncNodeDocuments(
    String nodeId, {
    required List<NodeDocumentWrite> documents,
  }) => _run(() async {
    final node = await _requireActiveItem(nodeId);
    if (InventorySpace.parse(node.space) != InventorySpace.goods) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    final inventoryId = node.inventoryId;
    final existing = await _documentRowsForNode(nodeId);
    final keepIds = <String>{
      for (final doc in documents)
        if (doc.existingId != null) doc.existingId!,
    };
    final removedPaths = <String>[];
    for (final row in existing) {
      if (!keepIds.contains(row.id)) {
        removedPaths.add(row.relPath);
        await (_db.delete(
          _db.nodeDocuments,
        )..where((doc) => doc.id.equals(row.id))).go();
      }
    }
    final existingById = {for (final row in existing) row.id: row};
    final now = _timestamp();
    for (var i = 0; i < documents.length; i++) {
      final spec = documents[i];
      final existingId = spec.existingId;
      if (existingId != null) {
        final row = existingById[existingId];
        if (row == null) {
          throw const InventoryException(InventoryErrorCode.nodeNotFound);
        }
        if (row.sortIndex != i) {
          await (_db.update(
            _db.nodeDocuments,
          )..where((doc) => doc.id.equals(existingId))).write(
            NodeDocumentsCompanion(sortIndex: Value(i)),
          );
        }
        continue;
      }
      await _db
          .into(_db.nodeDocuments)
          .insert(
            NodeDocumentsCompanion.insert(
              id: _generateId(),
              inventoryId: inventoryId,
              nodeId: nodeId,
              displayName: spec.displayName.trim(),
              relPath: spec.relPath,
              mimeType: spec.mimeType,
              byteSize: spec.byteSize,
              sortIndex: Value(i),
              createdAt: now,
            ),
          );
    }
    return removedPaths;
  });

  Future<List<NodeDocumentRow>> _documentRowsForNode(String nodeId) {
    return (_db.select(_db.nodeDocuments)
          ..where((doc) => doc.nodeId.equals(nodeId))
          ..orderBy([
            (doc) => OrderingTerm(
              expression: doc.sortIndex,
              mode: OrderingMode.asc,
            ),
            (doc) => OrderingTerm(expression: doc.createdAt),
          ]))
        .get();
  }

  static NodeDocument _toDocument(NodeDocumentRow row) {
    return NodeDocument(
      id: row.id,
      nodeId: row.nodeId,
      displayName: row.displayName,
      relPath: row.relPath,
      mimeType: row.mimeType,
      byteSize: row.byteSize,
      sortIndex: row.sortIndex,
      createdAt: _parseDate(row.createdAt),
    );
  }

  // Transaction and error boundary.

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await _db.transaction(action);
    } on InventoryException {
      rethrow;
    } on DriftRemoteException catch (error) {
      // Production uses a Drift background isolate; SQLite failures arrive wrapped.
      throw _mapStorageFailure(error.remoteCause, fallback: error);
    } on SqliteException catch (error) {
      throw _mapSqliteException(error);
    } on CouldNotRollBackException catch (error) {
      throw InventoryException(InventoryErrorCode.storageFailure, cause: error);
    }
  }

  InventoryException _mapStorageFailure(
    Object cause, {
    required Object fallback,
  }) {
    if (cause is SqliteException) return _mapSqliteException(cause);
    return InventoryException(
      InventoryErrorCode.storageFailure,
      cause: fallback,
    );
  }

  InventoryException _mapSqliteException(SqliteException error) =>
      InventoryException(
        error.resultCode == _sqliteConstraintResultCode
            ? InventoryErrorCode.constraintViolation
            : InventoryErrorCode.storageFailure,
        cause: error,
      );

  /// Active names whose original or corrected display form contains [query].
  Future<Set<String>> _idsMatchingDisplayName({
    required String inventoryId,
    required InventorySpace space,
    required String query,
  }) async {
    final rows = await _db
        .customSelect(
          '''
      SELECT id, name FROM nodes
      WHERE inventory_id = ? AND status = 'active' AND space = ?
      ''',
          variables: [
            Variable.withString(inventoryId),
            Variable.withString(space.storageValue),
          ],
          readsFrom: {_db.nodes},
        )
        .get();
    final ortho = TitleOrthography.instance;
    final ids = <String>{};
    for (final row in rows) {
      final id = row.read<String>('id');
      final nodeName = row.read<String>('name');
      if (ortho.matchesQuery(nodeName, query)) {
        ids.add(id);
      }
    }
    return ids;
  }

  // Validation helpers.

  Future<String> _requireInventoryId() async {
    final inventory = await _db.select(_db.inventories).getSingleOrNull();
    if (inventory == null) {
      throw const InventoryException(InventoryErrorCode.inventoryUnavailable);
    }
    return inventory.id;
  }

  Future<Node?> _findNode(String nodeId) => (_db.select(
    _db.nodes,
  )..where((node) => node.id.equals(nodeId))).getSingleOrNull();

  Future<Node> _requireNode(String nodeId) async {
    final node = await _findNode(nodeId);
    if (node == null) {
      throw const InventoryException(InventoryErrorCode.nodeNotFound);
    }
    return node;
  }

  void _requireActive(Node node) {
    if (node.status != NodeStatus.active.storageValue) {
      throw const InventoryException(InventoryErrorCode.nodeInactive);
    }
  }

  Future<Node> _requireActiveItem(String nodeId) async {
    final node = await _requireNode(nodeId);
    _requireActive(node);
    if (!_nodeType(node).isItem) {
      throw const InventoryException(InventoryErrorCode.requiresItem);
    }
    return node;
  }

  Future<void> _requireNoChildren(Node node) async {
    final child =
        await (_db.select(_db.nodes)
              ..where((row) => row.parentId.equals(node.id))
              ..limit(1))
            .getSingleOrNull();
    if (child != null) {
      throw const InventoryException(InventoryErrorCode.nodeHasChildren);
    }
  }

  /// Checks that [parentId] can receive a child of [inventoryId] and that its
  /// existing chain is sound. When moving, [movingNodeId] must not be found
  /// among the parent and its ancestors. [childSpace] must match the parent.
  Future<void> _requireValidParent(
    String parentId,
    String inventoryId, {
    required InventorySpace childSpace,
    String? movingNodeId,
  }) async {
    final parent = await _findNode(parentId);
    if (parent == null) {
      throw const InventoryException(InventoryErrorCode.parentNotFound);
    }
    if (parent.inventoryId != inventoryId) {
      throw const InventoryException(InventoryErrorCode.inventoryMismatch);
    }
    if (parent.status != NodeStatus.active.storageValue) {
      throw const InventoryException(InventoryErrorCode.parentInactive);
    }
    if (!_nodeType(parent).canContain) {
      throw const InventoryException(InventoryErrorCode.parentCannotContain);
    }
    if (InventorySpace.parse(parent.space) != childSpace) {
      throw const InventoryException(InventoryErrorCode.spaceMismatch);
    }
    await _validatedChain(parent, movingNodeId: movingNodeId);
  }

  /// Returns [node] followed by its ancestors up to the root. Every ancestor
  /// must be active, in the same inventory and able to contain; the chain
  /// must end at an active root location without looping.
  Future<List<Node>> _validatedChain(Node node, {String? movingNodeId}) async {
    final chain = <Node>[];
    final visited = <String>{};
    Node current = node;
    while (true) {
      if (current.id == movingNodeId) {
        throw const InventoryException(InventoryErrorCode.cycleDetected);
      }
      if (!visited.add(current.id) ||
          current.inventoryId != node.inventoryId ||
          current.status != NodeStatus.active.storageValue ||
          (chain.isNotEmpty && !_nodeType(current).canContain)) {
        throw const InventoryException(InventoryErrorCode.invalidHierarchy);
      }
      chain.add(current);
      final parentId = current.parentId;
      if (parentId == null) {
        if (!_nodeType(current).canBeRoot) {
          throw const InventoryException(InventoryErrorCode.invalidHierarchy);
        }
        return chain;
      }
      final parent = await _findNode(parentId);
      if (parent == null) {
        throw const InventoryException(InventoryErrorCode.invalidHierarchy);
      }
      current = parent;
    }
  }

  Future<void> _writeNode(String nodeId, NodesCompanion changes) =>
      (_db.update(_db.nodes)..where((node) => node.id.equals(nodeId))).write(
        changes.copyWith(updatedAt: Value(_timestamp())),
      );

  static String? _normalizeOptional(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  static void _validateQuantity(int quantity) {
    if (quantity < 1) {
      throw const InventoryException(InventoryErrorCode.invalidQuantity);
    }
  }

  static StockLedgerEntry _toStockLedgerEntry(StockMovement row) =>
      StockLedgerEntry(
        id: row.id,
        nodeId: row.nodeId,
        type: StockMovementType.parse(row.movementType),
        deltaQuarters: row.deltaQuarters,
        balanceAfterQuarters: row.balanceAfterQuarters,
        unit: row.unit,
        createdAt: _parseDate(row.createdAt),
      );

  static void _validateFinancialTotal(NodeValuation valuation, int quantity) {
    if (valuation is FinancialValuation) {
      valuation.totalForQuantity(quantity);
    }
  }

  static void _validateValuation(NodeValuation valuation) {
    switch (valuation) {
      case FinancialValuation(:final unitCents) when unitCents < 0:
        throw const InventoryException(
          InventoryErrorCode.invalidFinancialValue,
        );
      case SentimentalValuation(:final rating)
          when rating < SentimentalValuation.minRating ||
              rating > SentimentalValuation.maxRating:
        throw const InventoryException(
          InventoryErrorCode.invalidSentimentalValue,
        );
      case FinancialValuation() || SentimentalValuation():
        return;
    }
  }

  static String? _valueMode(NodeValuation? valuation) => switch (valuation) {
    FinancialValuation() => 'financial',
    SentimentalValuation() => 'sentimental',
    null => null,
  };

  static int? _financialCents(NodeValuation? valuation) =>
      valuation is FinancialValuation ? valuation.unitCents : null;

  static int? _sentimentalRating(NodeValuation? valuation) =>
      valuation is SentimentalValuation ? valuation.rating : null;

  String _timestamp() => _clock().toUtc().toIso8601String();

  static List<OrderClauseGenerator<$NodesTable>> get _bySiblingOrder => [
    (node) => OrderingTerm.asc(node.siblingOrder),
    (node) => OrderingTerm.asc(node.id),
  ];

  // Mapping from storage rows; unknown stored values are reported, never
  // silently replaced.

  static NodeType _nodeType(Node node) =>
      _parse(NodeType.values, (type) => type.storageValue, node.nodeType);

  static InventoryNode _toNode(Node node) {
    final type = _nodeType(node);
    final space = InventorySpace.parse(node.space);
    final isStockProduct = space == InventorySpace.stock && type == NodeType.item;
    final isToBuyNeed = space == InventorySpace.toBuy && type == NodeType.item;
    final carriesQuantity =
        ((space == InventorySpace.goods || space == InventorySpace.toBuy) &&
            type.isItem) ||
        isStockProduct;
    return InventoryNode(
      id: node.id,
      parentId: node.parentId,
      space: space,
      name: node.name,
      type: type,
      condition: node.condition,
      quantity: carriesQuantity ? node.quantity : null,
      valuation: space == InventorySpace.goods && type.isItem
          ? _valuationFromColumns(
              node.valueMode,
              node.financialValueCents,
              node.sentimentalValue,
            )
          : null,
      stockUnit: isStockProduct ? node.stockUnit : null,
      stockReference: isStockProduct ? node.stockReference : null,
      desiredQuantity: isToBuyNeed ? node.desiredQuantity : null,
      targetPriceCents: isToBuyNeed ? node.targetPriceCents : null,
      siblingOrder: node.siblingOrder,
      barcodeRef: space == InventorySpace.goods && type.isItem
          ? node.barcodeRef
          : null,
      purchaseDate: space == InventorySpace.goods && type.isItem
          ? node.purchaseDate
          : null,
      purchasePriceCents: space == InventorySpace.goods && type.isItem
          ? node.purchasePriceCents
          : null,
      purchasePlace: space == InventorySpace.goods && type.isItem
          ? node.purchasePlace
          : null,
      objective: space == InventorySpace.goods && type.isItem
          ? ItemObjective.parse(node.objective)
          : ItemObjective.none,
      photoRelPath: space == InventorySpace.goods && type.isItem
          ? node.photoRelPath
          : null,
      iconKey: node.iconKey,
      status: _parse(
        NodeStatus.values,
        (status) => status.storageValue,
        node.status,
      ),
      withdrawalReason: node.withdrawalReason == null
          ? null
          : _parse<WithdrawalReason>(
              WithdrawalReason.values,
              (reason) => reason.storageValue,
              node.withdrawalReason!,
            ),
      withdrawnAt: node.withdrawnAt == null
          ? null
          : _parseDate(node.withdrawnAt!),
      createdAt: _parseDate(node.createdAt),
      updatedAt: _parseDate(node.updatedAt),
      awaitingSheetConsultation: node.awaitingSheetConsultation,
    );
  }


  static void _validateGoodsAdvanced({
    String? purchaseDate,
    int? purchasePriceCents,
  }) {
    if (purchasePriceCents != null && purchasePriceCents < 0) {
      throw const InventoryException(InventoryErrorCode.invalidFinancialValue);
    }
    if (purchaseDate != null) {
      final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(purchaseDate);
      if (match == null) {
        throw const InventoryException(InventoryErrorCode.invalidStoredData);
      }
      final year = int.parse(match.group(1)!);
      final month = int.parse(match.group(2)!);
      final day = int.parse(match.group(3)!);
      final parsed = DateTime(year, month, day);
      if (parsed.year != year || parsed.month != month || parsed.day != day) {
        throw const InventoryException(InventoryErrorCode.invalidStoredData);
      }
    }
  }

  static NodeValuation? _toValuation(Node node) => _valuationFromColumns(
    node.valueMode,
    node.financialValueCents,
    node.sentimentalValue,
  );

  static NodeValuation? _valuationFromColumns(
    String? valueMode,
    int? financialCents,
    int? sentimentalValue,
  ) {
    switch (valueMode) {
      case 'financial' when financialCents != null:
        return FinancialValuation(financialCents);
      case 'sentimental' when sentimentalValue != null:
        return SentimentalValuation(sentimentalValue);
      case null:
        return null;
      default:
        throw const InventoryException(InventoryErrorCode.invalidStoredData);
    }
  }

  static int _addCents(int left, int right) {
    const maxInt64 = 0x7FFFFFFFFFFFFFFF;
    if (right > 0 && left > maxInt64 - right) {
      throw const InventoryException(InventoryErrorCode.financialTotalOverflow);
    }
    return left + right;
  }

  static T _parse<T>(
    List<T> values,
    String Function(T value) storageValue,
    String raw,
  ) {
    for (final value in values) {
      if (storageValue(value) == raw) return value;
    }
    throw const InventoryException(InventoryErrorCode.invalidStoredData);
  }

  static DateTime _parseDate(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) {
      throw const InventoryException(InventoryErrorCode.invalidStoredData);
    }
    return date;
  }
}
