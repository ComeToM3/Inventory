import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/domain/analysis/acquisition_aggregator.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/permanent_roots.dart';

/// One visible row of the Analyse tree.
sealed class AnalysisTreeRow {
  const AnalysisTreeRow({required this.depth});

  final int depth;
}

final class AnalysisNodeRow extends AnalysisTreeRow {
  const AnalysisNodeRow({
    required this.node,
    required this.role,
    required super.depth,
    required this.hasChildren,
  });

  final InventoryNode node;
  final AnalysisRole role;
  final bool hasChildren;
}

/// « À traiter »: documents associated with nothing, at the head of Analyse.
final class AnalysisPendingRow extends AnalysisTreeRow {
  const AnalysisPendingRow({required super.depth, required this.count});

  final int count;
}

/// Read-only projection of the acquisition heritage (V5-DEV-03, step E3).
///
/// Every figure comes from one [AnalysisView] read in a single transaction;
/// nothing is stored. Source writes only mark the view stale: it is reloaded
/// at once while Analyse is shown, otherwise on the next activation.
class AnalysisTreeController extends ChangeNotifier {
  AnalysisTreeController(this._engine) {
    _subscription = _engine.watchAnalysisSources().listen(
      (_) => _onSourcesChanged(),
    );
  }

  final InventoryEngine _engine;
  late final StreamSubscription<void> _subscription;

  InventoryEngine get engine => _engine;

  AnalysisView? _view;
  final _expanded = <String>{};
  final _seen = <String>{};
  final _branchCosts = <String, CurrencyTotals>{};
  var _defaultsApplied = false;
  var _rootEnsured = false;
  var _loading = false;
  var _error = false;
  var _stale = true;
  var _active = false;
  var _reloadQueued = false;
  var _disposed = false;

  AnalysisView? get view => _view;
  bool get loading => _loading;
  bool get hasError => _error;

  /// A source changed since the last successful read.
  bool get isStale => _stale;

  /// Analyse is the visible space: a stale view is reloaded at once.
  void setActive(bool active) {
    _active = active;
    if (active && _stale) unawaited(reload());
  }

  void _onSourcesChanged() {
    if (_disposed) return;
    _stale = true;
    if (_active) unawaited(reload());
  }

  Future<void> reload() async {
    if (_disposed) return;
    if (_loading) {
      _reloadQueued = true;
      return;
    }
    _loading = true;
    _error = false;
    _stale = false;
    notifyListeners();
    try {
      // Same initialization as the other spaces: the space ensures its
      // permanent root once; a read never writes (S-57). Ensuring on every
      // reload would rewrite the root and retrigger this reload.
      if (!_rootEnsured) {
        await _engine.ensurePermanentRoot(space: InventorySpace.analysis);
        _rootEnsured = true;
      }
      final view = await _engine.loadAnalysisView();
      if (_disposed) return;
      _view = view;
      _branchCosts.clear();
      if (_defaultsApplied) {
        _expanded.removeWhere((id) => !view.nodes.containsKey(id));
        // Structure that just appeared opens like at first display, so a
        // newly visible good is not hidden behind a closed ancestor.
        for (final id in view.nodes.keys) {
          if (_seen.contains(id)) continue;
          final role = view.roleOf(id);
          if (role == AnalysisRole.ancestor || role == AnalysisRole.grouping) {
            _expanded.add(id);
          }
        }
      } else {
        _applyDefaultExpansion(view);
        _defaultsApplied = true;
      }
      _seen
        ..clear()
        ..addAll(view.nodes.keys);
    } catch (_) {
      if (_disposed) return;
      // An unreadable heritage is never shown as a complete one.
      _view = null;
      _branchCosts.clear();
      _error = true;
    }
    _loading = false;
    notifyListeners();
    if (_reloadQueued) {
      _reloadQueued = false;
      unawaited(reload());
    }
  }

  /// Default consultation: the root and the structure (Biens ancestors and
  /// own groupings) open, so that every acquisition subject is in sight.
  void _applyDefaultExpansion(AnalysisView view) {
    _expanded
      ..clear()
      ..add(view.rootId);
    void walk(String id) {
      for (final child in view.childrenOf(id)) {
        final role = view.roleOf(child.id);
        if (role == AnalysisRole.ancestor || role == AnalysisRole.grouping) {
          _expanded.add(child.id);
          walk(child.id);
        }
      }
    }

    walk(view.rootId);
  }

  /// Runs the reprise again after a failure, then reloads. Returns whether
  /// it succeeded.
  Future<bool> retryReprise() async {
    try {
      await _engine.runAcquisitionReprise();
    } catch (_) {
      await reload();
      return false;
    }
    await reload();
    return true;
  }

  List<AnalysisTreeRow> get visibleRows {
    final view = _view;
    if (view == null) return const [];
    final root = view.nodes[view.rootId];
    if (root == null) return const [];
    final rows = <AnalysisTreeRow>[];
    void walk(InventoryNode node, int depth) {
      final kids = view.childrenOf(node.id);
      final pending = node.id == view.rootId
          ? view.pendingDocuments.length
          : 0;
      rows.add(
        AnalysisNodeRow(
          node: node,
          role: view.roleOf(node.id),
          depth: depth,
          hasChildren: kids.isNotEmpty || pending > 0,
        ),
      );
      if (!_expanded.contains(node.id)) return;
      if (pending > 0) {
        rows.add(AnalysisPendingRow(depth: depth + 1, count: pending));
      }
      for (final child in kids) {
        walk(child, depth + 1);
      }
    }

    walk(root, 0);
    return rows;
  }

  bool isExpanded(String nodeId) => _expanded.contains(nodeId);

  bool hasExpandableContent(String nodeId) {
    final view = _view;
    if (view == null) return false;
    return view.childrenOf(nodeId).isNotEmpty ||
        (nodeId == view.rootId && view.pendingDocuments.isNotEmpty);
  }

  void toggleExpanded(String nodeId) {
    if (!_expanded.remove(nodeId)) _expanded.add(nodeId);
    notifyListeners();
  }

  void expand(String nodeId) {
    if (_expanded.add(nodeId)) notifyListeners();
  }

  /// Visible children in Analyse; same counter contract as the other spaces.
  List<InventoryNode>? cachedChildren(String nodeId) =>
      _view?.childrenOf(nodeId);

  int? directChildCount(String nodeId) => _view?.childrenOf(nodeId).length;

  bool isPermanentRoot(String id) => PermanentRoots.isPermanentId(id);

  /// Own cost plus visible descendants, per currency (cached per view).
  CurrencyTotals branchCost(String nodeId) {
    final view = _view;
    if (view == null) return CurrencyTotals();
    return _branchCosts.putIfAbsent(
      nodeId,
      () => view.aggregator.branchCost(nodeId),
    );
  }

  CurrencyTotals ownCost(String nodeId) =>
      _view?.aggregator.ownCost(nodeId) ?? CurrencyTotals();

  void resetAfterRestore() {
    _view = null;
    _expanded.clear();
    _seen.clear();
    _branchCosts.clear();
    _defaultsApplied = false;
    _rootEnsured = false;
    _stale = true;
    unawaited(reload());
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
