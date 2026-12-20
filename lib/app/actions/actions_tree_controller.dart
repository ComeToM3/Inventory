import 'package:flutter/foundation.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_exception.dart';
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

/// One action leaf hosted under a branch (V4-ACT-04).
typedef ActionsHostedLeaf = ({InventoryAction action, InventoryNode target});

/// Actions projection (V4-03-C2, revised V4-ACT-04).
///
/// Visibility ≠ roulette availability:
/// - Locations are always projectable (creation entry points), subject to
///   engine visibility (e.g. empty « À classer » hidden).
/// - Action leaves hang under the **parent** of the associated goods node.
/// - Goods appear as branches only when they host leaves or are ancestors /
///   containers required by a visible path — not solely to carry their own
///   actions.
/// - Roulette always reads real Biens children, including goods not projected.
class ActionsTreeController extends ChangeNotifier {
  ActionsTreeController(this._engine);

  final InventoryEngine _engine;

  InventoryEngine get engine => _engine;

  final _expanded = <String>{};

  /// Nodes whose hosted action leaves are shown. Distinct from [_expanded] so
  /// default location browsing can stay open without unfolding intentions
  /// (V4-11).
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
  final _hostedByParent = <String, List<ActionsHostedLeaf>>{};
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
  ///
  /// Same contract name as [InventoryTreeController.directChildCount] so the
  /// four spaces share one counter API (V4-UX-04).
  int? directChildCount(String nodeId) => _children[nodeId]?.length;

  /// Cached material children for [nodeId] (null if not loaded yet).
  List<InventoryNode>? cachedChildren(String nodeId) => _children[nodeId];

  /// Ensures material children are cached for title counters without expanding.
  Future<void> ensureDirectChildCounts(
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

  /// Branch can reveal projected goods children and/or hosted action leaves.
  bool hasExpandableContent(String nodeId) {
    if (hostedActions(nodeId).isNotEmpty) return true;
    return _projectedChildren(nodeId).isNotEmpty;
  }

  InventoryNode? nodeById(String id) => _nodesById[id];

  /// Actions whose métier target is [targetNodeId] (association inchangée).
  List<InventoryAction> actionsFor(String targetNodeId) =>
      _actionsByTarget[targetNodeId] ?? const [];

  /// Action leaves hosted under [hostId] (parent of associated goods).
  List<ActionsHostedLeaf> hostedActions(String hostId) =>
      _hostedByParent[hostId] ?? const [];

  InventoryReminder? reminderForAction(String actionId) =>
      _remindersByActionId[actionId];

  /// Host branch id for a target goods node (V4-ACT-04).
  static String hostIdForTarget(InventoryNode target) =>
      target.parentId ?? target.id;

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

  /// Full Biens walk for FAB / free Action sheet (V4-ACT-06).
  ///
  /// Includes locations (context only) and admissible item / item_container
  /// nodes. Depth mirrors the real tree so [InventoryHierarchyStepSelector]
  /// can show parent + selection.
  Future<List<ActionsTargetOption>> loadAllAdmissibleGoodsTargets() async {
    final root =
        await _engine.ensurePermanentRoot(space: InventorySpace.goods);
    final out = <ActionsTargetOption>[];

    Future<void> walk(String parentId, int depth, String prefix) async {
      await _loadChildren(parentId, force: true);
      if (_disposed) return;
      for (final child in _children[parentId] ?? const <InventoryNode>[]) {
        final isLocation = child.type == NodeType.location;
        final isMaterial = child.type == NodeType.item ||
            child.type == NodeType.itemContainer;
        if (!isLocation && !isMaterial) continue;
        final name = InventoryName.display(child.name);
        final label = prefix.isEmpty ? name : '$prefix › $name';
        out.add(
          ActionsTargetOption(node: child, depth: depth, pathLabel: label),
        );
        if (child.type.canContain) {
          await walk(child.id, depth + 1, label);
        }
      }
    }

    await walk(root.id, 0, '');
    return out;
  }

  List<ActionsTreeRow> get visibleRows {
    final roots = _roots;
    if (roots == null) return const [];

    final rows = <ActionsTreeRow>[];
    void walk(InventoryNode node, int depth) {
      if (!_projectedIds.contains(node.id)) return;
      _nodesById[node.id] = node;
      final kids = _projectedChildren(node.id);
      final leaves = hostedActions(node.id);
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
      for (final leaf in leaves) {
        rows.add(
          ActionsLeafRow(
            action: leaf.action,
            target: leaf.target,
            depth: depth + 1,
          ),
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
      if (preserveExpansion) {
        // Refresh loaded levels in place: clearing first let intermediate
        // rebuilds show a shortened tree (scroll / draft rows lost, D09-35).
        final loadedParents = _children.keys.toList(growable: false);
        _roots = roots;
        for (final root in roots) {
          _nodesById[root.id] = root;
        }
        for (final parentId in loadedParents) {
          try {
            await _loadChildren(parentId, force: true);
          } on InventoryException {
            // Parent deleted meanwhile: its level is pruned below.
            _children.remove(parentId);
          }
        }
        for (final root in roots) {
          await _loadChildren(root.id);
        }
        if (_disposed) return;
        _pruneUnreachableNodes();
      } else {
        _roots = roots;
        _nodesById
          ..clear()
          ..addEntries(roots.map((n) => MapEntry(n.id, n)));
        _children.clear();
        for (final root in roots) {
          await _loadChildren(root.id);
        }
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

  /// Drops cached nodes / levels no longer reachable from the roots (deleted
  /// or moved away). Action target paths are re-added by the projection.
  void _pruneUnreachableNodes() {
    final reachable = <String>{};
    final queue = <String>[for (final root in _roots ?? const []) root.id];
    while (queue.isNotEmpty) {
      final id = queue.removeLast();
      if (!reachable.add(id)) continue;
      for (final child in _children[id] ?? const <InventoryNode>[]) {
        queue.add(child.id);
      }
    }
    _children.removeWhere((parentId, _) => !reachable.contains(parentId));
    _nodesById.removeWhere((id, _) => !reachable.contains(id));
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

  /// Whether [toggleExpanded] on [nodeId] would collapse it (not merely
  /// reveal its folded hosted actions).
  bool toggleCollapses(String nodeId) =>
      _expanded.contains(nodeId) &&
      (_actionsRevealed.contains(nodeId) || hostedActions(nodeId).isEmpty);

  /// Whether [nodeId] is the host of the leaves of [targetId] or one of the
  /// host's ancestors (collapsing it hides those leaves).
  bool hostsLeavesOf(String nodeId, String targetId) {
    final target = _nodesById[targetId];
    if (target == null) return false;
    String? current = hostIdForTarget(target);
    while (current != null) {
      if (current == nodeId) return true;
      current = _nodesById[current]?.parentId;
    }
    return false;
  }

  Future<void> toggleExpanded(String nodeId) async {
    if (_expanded.contains(nodeId)) {
      // Already open for browsing: first tap reveals folded hosted actions.
      if (!_actionsRevealed.contains(nodeId) &&
          hostedActions(nodeId).isNotEmpty) {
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
    if (hostedActions(nodeId).isNotEmpty) {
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
    _rebuildHostedIndex();
    _recomputeProjectedIds();
  }

  void _rebuildHostedIndex() {
    _hostedByParent.clear();
    for (final entry in _actionsByTarget.entries) {
      final target = _nodesById[entry.key];
      if (target == null) continue;
      final hostId = hostIdForTarget(target);
      final bucket = _hostedByParent.putIfAbsent(hostId, () => []);
      for (final action in entry.value) {
        bucket.add((action: action, target: target));
      }
    }
    for (final hostId in _hostedByParent.keys.toList(growable: false)) {
      final leaves = _hostedByParent[hostId]!;
      final childOrder = <String, int>{};
      final kids = _children[hostId];
      if (kids != null) {
        for (var i = 0; i < kids.length; i++) {
          childOrder[kids[i].id] = i;
        }
      }
      leaves.sort((a, b) {
        final oa = childOrder[a.target.id] ?? 1 << 20;
        final ob = childOrder[b.target.id] ?? 1 << 20;
        if (oa != ob) return oa.compareTo(ob);
        final byTitle = a.action.title.compareTo(b.action.title);
        if (byTitle != 0) return byTitle;
        return a.action.createdAt.compareTo(b.action.createdAt);
      });
    }
  }

  void _recomputeProjectedIds() {
    final next = <String>{};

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

    // Host of each action + ancestors — not the target solely for its actions.
    for (final targetId in _actionsByTarget.keys) {
      final target = _nodesById[targetId];
      if (target == null) continue;
      final hostId = hostIdForTarget(target);
      next.add(hostId);
      var current = _nodesById[hostId];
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

  /// Creates an action on an existing goods node (V4-ACT-06).
  ///
  /// [title] is required for manual sheet / sister paths (no silent goods-name
  /// prefill). Legacy callers may omit it — falls back to the goods name.
  Future<InventoryAction> createActionForGoods(
    InventoryNode target, {
    String? title,
    String? notes,
    bool awaitingSheetConsultation = false,
    ActionReminderDraft? reminder,
  }) async {
    final created = await _engine.createAction(
      targetNodeId: target.id,
      title: title ?? target.name,
      notes: notes,
      awaitingSheetConsultation: awaitingSheetConsultation,
      reminder: reminder,
    );
    await _revealHostForTarget(target);
    await reloadActionsOnly();
    _nodesById[target.id] = target;
    notifyListeners();
    return created;
  }

  /// Transactional simple goods + action (V4-ACT-05 / ACT-06 sheet + mode).
  Future<({InventoryNode node, InventoryAction action})>
  createActionWithNewSimpleGoods({
    required String goodsName,
    String? parentId,
    required String actionTitle,
    String? actionNotes,
    ActionReminderDraft? reminder,
  }) async {
    final created = await _engine.createActionWithNewSimpleGoods(
      goodsName: goodsName,
      parentId: parentId,
      actionTitle: actionTitle,
      actionNotes: actionNotes,
      reminder: reminder,
    );
    // Full reload: new goods + « À classer » may be absent from the prior tree.
    await reload();
    await _revealHostForTarget(created.node);
    _nodesById[created.node.id] = created.node;
    notifyListeners();
    return created;
  }

  Future<void> _revealHostForTarget(InventoryNode target) async {
    final hostId = hostIdForTarget(target);
    final path = await _engine.getPath(target.id);
    for (final node in path) {
      if (node.id == target.id && target.parentId != null) continue;
      await ensureExpanded(node.id);
    }
    await ensureExpanded(hostId);
  }

  /// V4-ACT-07 / §3.8 — clear unconsulted flag on first full Action sheet open.
  Future<InventoryAction> markSheetConsulted(String actionId) async {
    final saved = await _engine.markActionSheetConsulted(actionId);
    await reloadActionsOnly();
    return saved;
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
    ActionReminderDraft? reminder,
    bool removeReminder = false,
  }) async {
    final updated = await _engine.updateAction(
      actionId,
      title: title,
      notes: notes,
      clearNotes: clearNotes,
      reminder: reminder,
      removeReminder: removeReminder,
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
    _hostedByParent.clear();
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
