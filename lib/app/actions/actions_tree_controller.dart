import 'package:flutter/foundation.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/inventory_name.dart';
import '../../core/domain/permanent_roots.dart';
import '../../core/domain/reminder_models.dart';

/// One selectable material target for action creation (V4-03-C5).
class ActionsTargetOption {
  const ActionsTargetOption({
    required this.node,
    required this.depth,
    required this.pathLabel,
  });

  final InventoryNode node;

  /// Depth relative to the selection scope (0 = direct child or included scope).
  final int depth;

  /// Display label with path separators for nested goods (e.g. `Support › Guitare`).
  final String pathLabel;
}

/// One visible row in the Actions projection (branch = goods node, leaf = action).
sealed class ActionsTreeRow {
  const ActionsTreeRow({required this.depth});

  final int depth;
}

final class ActionsBranchRow extends ActionsTreeRow {
  const ActionsBranchRow({
    required this.node,
    required super.depth,
    required this.hasChildren,
  });

  final InventoryNode node;
  final bool hasChildren;
}

final class ActionsLeafRow extends ActionsTreeRow {
  const ActionsLeafRow({
    required this.action,
    required this.target,
    required super.depth,
  });

  final InventoryAction action;
  final InventoryNode target;
}

/// Actions projection (V4-03-C2).
///
/// Visibility ≠ roulette availability:
/// - Locations are always projectable (creation entry points).
/// - Items / containers appear only when they carry actions (or are ancestors
///   required by a visible action path).
/// - Roulette always reads real Biens children, including goods not projected.
class ActionsTreeController extends ChangeNotifier {
  ActionsTreeController(this._engine);

  final InventoryEngine _engine;

  InventoryEngine get engine => _engine;

  final _expanded = <String>{};

  /// Nodes whose action leaves are shown. Distinct from [_expanded] so default
  /// location browsing can stay open without unfolding intentions (V4-11).
  final _actionsRevealed = <String>{};
  final _children = <String, List<InventoryNode>>{};
  final _childRequests = <String, Future<void>>{};
  var _loading = false;
  var _error = false;
  var _disposed = false;

  /// After the first successful load, reloads preserve expansion / reveal (V4-11).
  var _defaultsApplied = false;
  List<InventoryNode>? _roots;
  final _actionsByTarget = <String, List<InventoryAction>>{};
  final _nodesById = <String, InventoryNode>{};
  final _remindersByActionId = <String, InventoryReminder>{};

  /// Node ids that may appear as branches in the Actions projection.
  final _projectedIds = <String>{};

  bool get loading => _loading;
  bool get hasError => _error;

  bool isExpanded(String nodeId) => _expanded.contains(nodeId);

  bool actionsRevealed(String nodeId) => _actionsRevealed.contains(nodeId);

  bool isLoadingChildren(String nodeId) => _childRequests.containsKey(nodeId);

  /// Direct material children (Biens), independent of Actions projection (V4-12).
  int? directMaterialChildCount(String nodeId) => _children[nodeId]?.length;

  /// Ensures material children are cached for title counters without expanding.
  Future<void> ensureDirectMaterialChildCounts(
    Iterable<String> nodeIds,
  ) async {
    if (_disposed) return;
    final missing = [
      for (final id in nodeIds)
        if (!_children.containsKey(id)) id,
    ];
    if (missing.isEmpty) return;
    for (final id in missing) {
      await _loadChildren(id);
    }
    if (!_disposed) notifyListeners();
  }

  /// Branch can reveal projected goods children and/or action leaves.
  bool hasExpandableContent(String nodeId) {
    if ((_actionsByTarget[nodeId] ?? const []).isNotEmpty) return true;
    return _projectedChildren(nodeId).isNotEmpty;
  }

  InventoryNode? nodeById(String id) => _nodesById[id];

  List<InventoryAction> actionsFor(String targetNodeId) =>
      _actionsByTarget[targetNodeId] ?? const [];

  InventoryReminder? reminderForAction(String actionId) =>
      _remindersByActionId[actionId];

  /// Material targets under [scope], depth-first (V4-03-C5).
  ///
  /// Includes every `item` / `item_container` descendant. Nested **locations**
  /// are skipped (they remain separate creation entry points). Independent of
  /// Actions projection visibility — reads the real Biens tree.
  ///
  /// When [includeScope] is true and [scope] is itself item/container, [scope]
  /// is listed first (container as target **and** gateway to descendants).
  Future<List<ActionsTargetOption>> loadHierarchicalTargets(
    InventoryNode scope, {
    bool includeScope = false,
  }) async {
    final out = <ActionsTargetOption>[];
    final scopeIsMaterial = scope.type == NodeType.item ||
        scope.type == NodeType.itemContainer;

    if (includeScope && scopeIsMaterial) {
      out.add(
        ActionsTargetOption(
          node: scope,
          depth: 0,
          pathLabel: InventoryName.display(scope.name),
        ),
      );
    } else if (!scopeIsMaterial &&
        scope.type != NodeType.location &&
        !PermanentRoots.isPermanentId(scope.id)) {
      return const [];
    }

    Future<void> walk(
      String parentId,
      int depth,
      String prefix,
    ) async {
      await _loadChildren(parentId, force: true);
      if (_disposed) return;
      for (final child in _children[parentId] ?? const <InventoryNode>[]) {
        if (child.type == NodeType.location) continue;
        if (child.type != NodeType.item &&
            child.type != NodeType.itemContainer) {
          continue;
        }
        final name = InventoryName.display(child.name);
        final label = prefix.isEmpty ? name : '$prefix › $name';
        out.add(
          ActionsTargetOption(node: child, depth: depth, pathLabel: label),
        );
        if (child.type == NodeType.itemContainer) {
          await walk(child.id, depth + 1, label);
        }
      }
    }

    final startDepth = includeScope && scopeIsMaterial ? 1 : 0;
    final prefix = includeScope && scopeIsMaterial
        ? InventoryName.display(scope.name)
        : '';
    await walk(scope.id, startDepth, prefix);
    return out;
  }

  /// Convenience: hierarchical targets as nodes (tests / simple callers).
  Future<List<InventoryNode>> loadRouletteTargets(InventoryNode context) async {
    final options = await loadHierarchicalTargets(context);
    return [for (final option in options) option.node];
  }

  List<ActionsTreeRow> get visibleRows {
    final roots = _roots;
    if (roots == null) return const [];

    final rows = <ActionsTreeRow>[];
    void walk(InventoryNode node, int depth) {
      if (!_projectedIds.contains(node.id)) return;
      _nodesById[node.id] = node;
      final kids = _projectedChildren(node.id);
      final leaves = _actionsByTarget[node.id] ?? const [];
      rows.add(
        ActionsBranchRow(
          node: node,
          depth: depth,
          hasChildren: kids.isNotEmpty || leaves.isNotEmpty,
        ),
      );
      if (!_expanded.contains(node.id)) return;
      for (final child in kids) {
        walk(child, depth + 1);
      }
      if (!_actionsRevealed.contains(node.id)) return;
      for (final action in leaves) {
        rows.add(
          ActionsLeafRow(action: action, target: node, depth: depth + 1),
        );
      }
    }

    for (final root in roots) {
      walk(root, 0);
    }
    return rows;
  }

  List<InventoryNode> _projectedChildren(String parentId) {
    final kids = _children[parentId];
    if (kids == null) return const [];
    return [
      for (final child in kids)
        if (_projectedIds.contains(child.id)) child,
    ];
  }

  Future<void> reload() async {
    if (_disposed) return;
    _loading = true;
    _error = false;
    notifyListeners();
    try {
      final preserveExpansion = _defaultsApplied;
      final savedExpanded =
          preserveExpansion ? Set<String>.from(_expanded) : null;
      final savedRevealed =
          preserveExpansion ? Set<String>.from(_actionsRevealed) : null;

      await _engine.ensurePermanentRoot(space: InventorySpace.goods);
      final roots =
          await _engine.getRootLocations(space: InventorySpace.goods);

      if (_disposed) return;
      _roots = roots;
      _nodesById
        ..clear()
        ..addEntries(roots.map((n) => MapEntry(n.id, n)));
      _children.clear();

      for (final root in roots) {
        await _loadChildren(root.id);
      }

      if (!preserveExpansion) {
        // Default consultation: locations open for material browsing; action
        // leaves stay hidden until the user reveals them on a host.
        _expanded.clear();
        _actionsRevealed.clear();
        for (final root in roots) {
          _expanded.add(root.id);
        }
        await _expandLocationLayers(roots);
        await _refreshActionsAndProjection();
        _defaultsApplied = true;
      } else {
        _expanded
          ..clear()
          ..addAll(savedExpanded!);
        _actionsRevealed
          ..clear()
          ..addAll(savedRevealed!);
        await _refreshActionsAndProjection();
        for (final id in List<String>.from(_expanded)) {
          if (!_nodesById.containsKey(id) && !_projectedIds.contains(id)) {
            _expanded.remove(id);
            _actionsRevealed.remove(id);
            continue;
          }
          await _loadChildren(id);
        }
        _actionsRevealed.removeWhere(
          (id) => !_expanded.contains(id) && !_projectedIds.contains(id),
        );
      }

      if (_disposed) return;
      _loading = false;
      notifyListeners();
    } catch (_) {
      if (_disposed) return;
      _loading = false;
      _error = true;
      notifyListeners();
    }
  }

  Future<void> _expandLocationLayers(List<InventoryNode> roots) async {
    final queue = <InventoryNode>[
      for (final root in roots) ...(_children[root.id] ?? const []),
    ];
    while (queue.isNotEmpty) {
      final node = queue.removeAt(0);
      if (node.type != NodeType.location) continue;
      _expanded.add(node.id);
      await _loadChildren(node.id);
      queue.addAll(_children[node.id] ?? const []);
    }
  }

  Future<void> toggleExpanded(String nodeId) async {
    if (_expanded.contains(nodeId)) {
      // Already open for browsing: first tap reveals folded actions if any.
      if (!_actionsRevealed.contains(nodeId) &&
          (_actionsByTarget[nodeId] ?? const []).isNotEmpty) {
        _actionsRevealed.add(nodeId);
        notifyListeners();
        return;
      }
      _expanded.remove(nodeId);
      _actionsRevealed.remove(nodeId);
      notifyListeners();
      return;
    }
    _expanded.add(nodeId);
    if ((_actionsByTarget[nodeId] ?? const []).isNotEmpty) {
      _actionsRevealed.add(nodeId);
    }
    notifyListeners();
    await _loadChildren(nodeId);
    _recomputeProjectedIds();
    notifyListeners();
  }

  Future<void> ensureExpanded(String nodeId) async {
    if (!_expanded.contains(nodeId)) {
      _expanded.add(nodeId);
    }
    // Intentional open (création, navigation) : révéler les actions du nœud.
    _actionsRevealed.add(nodeId);
    await _loadChildren(nodeId);
    _recomputeProjectedIds();
    if (!_disposed) notifyListeners();
  }

  Future<void> _loadChildren(String parentId, {bool force = false}) async {
    if (_disposed) return;
    if (!force && _children.containsKey(parentId)) return;
    final existing = _childRequests[parentId];
    if (existing != null) {
      await existing;
      if (!force || _children.containsKey(parentId)) return;
    }
    final future = () async {
      try {
        final kids = await _engine.getChildren(parentId);
        if (_disposed) return;
        _children[parentId] = kids;
        for (final child in kids) {
          _nodesById[child.id] = child;
        }
      } finally {
        _childRequests.remove(parentId);
      }
    }();
    _childRequests[parentId] = future;
    await future;
  }

  /// Refreshes actions / projection caches without opening material ancestors
  /// (V4-11-C1). Consultation opens nodes level-by-level; creation still uses
  /// [ensureExpanded].
  Future<void> _refreshActionsAndProjection() async {
    final actions = await _engine.listActions();
    final reminders = await _engine.listReminders();
    final actionsByTarget = <String, List<InventoryAction>>{};
    for (final action in actions) {
      (actionsByTarget[action.targetNodeId] ??= []).add(action);
    }
    final remindersByAction = <String, InventoryReminder>{};
    for (final reminder in reminders) {
      final actionId = reminder.actionId;
      if (actionId != null) remindersByAction[actionId] = reminder;
    }
    if (_disposed) return;
    _actionsByTarget
      ..clear()
      ..addAll(actionsByTarget);
    _remindersByActionId
      ..clear()
      ..addAll(remindersByAction);

    for (final targetId in actionsByTarget.keys) {
      final path = await _engine.getPath(targetId);
      for (final node in path) {
        _nodesById[node.id] = node;
        if (node.parentId != null) {
          await _loadChildren(node.parentId!);
        }
        await _loadChildren(node.id);
      }
    }
    _recomputeProjectedIds();
  }

  void _recomputeProjectedIds() {
    final next = <String>{};

    // All locations currently known in the cached goods tree.
    void walkLocations(InventoryNode node) {
      if (node.type == NodeType.location ||
          PermanentRoots.isPermanentId(node.id)) {
        next.add(node.id);
      }
      for (final child in _children[node.id] ?? const <InventoryNode>[]) {
        walkLocations(child);
      }
    }

    for (final root in _roots ?? const <InventoryNode>[]) {
      walkLocations(root);
    }

    // Action targets + ancestors required for faithful paths.
    for (final targetId in _actionsByTarget.keys) {
      next.add(targetId);
      var current = _nodesById[targetId];
      while (current?.parentId != null) {
        next.add(current!.parentId!);
        current = _nodesById[current.parentId!];
      }
    }

    _projectedIds
      ..clear()
      ..addAll(next);
  }

  Future<void> reloadActionsOnly() async {
    if (_disposed) return;
    await _refreshActionsAndProjection();
    if (!_disposed) notifyListeners();
  }

  /// Creates an action. Default [title] is the goods stored name (C2).
  Future<InventoryAction> createActionForGoods(
    InventoryNode target, {
    String? title,
    String? notes,
  }) async {
    final created = await _engine.createAction(
      targetNodeId: target.id,
      title: title ?? target.name,
      notes: notes,
    );
    final path = await _engine.getPath(target.id);
    for (final node in path) {
      await ensureExpanded(node.id);
    }
    await reloadActionsOnly();
    _nodesById[target.id] = target;
    notifyListeners();
    return created;
  }

  Future<InventoryAction> renameAction(String actionId, String title) async {
    final renamed = await _engine.renameAction(actionId, title);
    await reloadActionsOnly();
    return renamed;
  }

  Future<InventoryAction> updateAction(
    String actionId, {
    String? title,
    String? notes,
    bool clearNotes = false,
  }) async {
    final updated = await _engine.updateAction(
      actionId,
      title: title,
      notes: notes,
      clearNotes: clearNotes,
    );
    await reloadActionsOnly();
    return updated;
  }

  Future<void> deleteAction(String actionId) async {
    await _engine.deleteAction(actionId);
    await reloadActionsOnly();
  }

  bool isPermanentRoot(String id) => PermanentRoots.isPermanentId(id);

  void resetAfterRestore() {
    _expanded.clear();
    _actionsRevealed.clear();
    _children.clear();
    _childRequests.clear();
    _actionsByTarget.clear();
    _nodesById.clear();
    _projectedIds.clear();
    _remindersByActionId.clear();
    _roots = null;
    _defaultsApplied = false;
    reload();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
