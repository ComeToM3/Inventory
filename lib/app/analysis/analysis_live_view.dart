import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/inventory_engine.dart';

/// Current [AnalysisView] for a screen opened over a space (acquisition,
/// element, document): read at once, then again after every committed write
/// to the Analyse sources, wherever it comes from (V5-DEV-04 §3.9).
class AnalysisLiveView extends ChangeNotifier {
  AnalysisLiveView(this.engine, {AnalysisView? initial}) : _view = initial {
    _subscription = engine.watchAnalysisSources().listen((_) => reload());
    unawaited(reload());
  }

  final InventoryEngine engine;
  late final StreamSubscription<void> _subscription;
  AnalysisView? _view;
  var _error = false;
  var _loading = false;
  var _queued = false;
  var _disposed = false;

  AnalysisView? get view => _view;
  bool get hasError => _error;

  Future<void> reload() async {
    if (_disposed) return;
    if (_loading) {
      _queued = true;
      return;
    }
    _loading = true;
    try {
      final view = await engine.loadAnalysisView();
      if (_disposed) return;
      _view = view;
      _error = false;
    } catch (_) {
      if (_disposed) return;
      _error = true;
    }
    _loading = false;
    notifyListeners();
    if (_queued) {
      _queued = false;
      unawaited(reload());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
