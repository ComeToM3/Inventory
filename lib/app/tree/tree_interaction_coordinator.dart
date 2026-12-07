import 'package:flutter/foundation.dart';

import '../../core/domain/inventory_models.dart';
import 'tree_geometry_policy.dart';
import 'tree_gesture_policy.dart';
import 'tree_interaction_session.dart';

/// Centralizes transient interaction transitions for the inventory tree
/// (V3-ARCH-02 Option C / V3-ARCH-03).
///
/// Owns presentation-session state only. Does not issue Engine commands.
/// Flutter controllers (text, focus, scroll) remain in the host screen.
class TreeInteractionCoordinator extends ChangeNotifier {
  TreeInteractionSession _session = const TreeInteractionSession();

  TreeInteractionSession get session => _session;

  // --- Queries -------------------------------------------------------------

  bool get quickOpen => _session.quickOpen;
  bool get quickCreateOpen => _session.quickCreateOpen;
  bool get quickRenameOpen => _session.quickRenameOpen;
  bool get draftNonEmpty => _session.draftNonEmpty;
  bool get quickDraftBlocks =>
      _session.quickCreateOpen && _session.draftNonEmpty;
  bool get blocksSpaceSwipe => _session.blocksSpaceSwipe;
  bool get infoOpen => _session.infoOpen;
  bool get valuationEditing => _session.valuationEditing;
  bool get reminderEditing => _session.reminderEditing;
  String? get reminderTargetId => _session.reminderTargetId;
  bool get reminderTargetIsAction => _session.reminderTargetIsAction;
  bool get isDragging => _session.isDragging;
  bool get pressArmed => _session.pressArmed;
  bool get moving => _session.moving;
  String? get infoOpenId => _session.infoOpenId;
  String? get swipeNodeId => _session.swipeNodeId;
  double get swipeOffset => _session.swipeOffset;
  bool get rowSwipeActive => _session.rowSwipeActive;
  bool get pointerOnSwipeable => _session.pointerOnSwipeable;
  String? get quickParentId => _session.quickParentId;
  NodeType? get quickType => _session.quickType;
  String? get quickAnchorId => _session.quickAnchorId;
  TreeQuickPlacement? get quickPlacement => _session.quickPlacement;
  String? get quickRenameId => _session.quickRenameId;
  int get quickCents => _session.quickCents;
  bool get quickSaving => _session.quickSaving;
  String? get valuationNodeId => _session.valuationNodeId;
  int get valuationCents => _session.valuationCents;
  bool get valuationIsSentimental => _session.valuationIsSentimental;
  bool get valuationSaving => _session.valuationSaving;
  String? get draggingId => _session.draggingId;
  String? get tapNodeId => _session.tapNodeId;
  int get tapCount => _session.tapCount;
  DateTime? get tapAt => _session.tapAt;
  String? get pendingNavNodeId => _session.pendingNavNodeId;

  bool infoOpenFor(String id) => _session.infoOpenFor(id);

  bool holdTreeAnchor({required bool treeViewportShrunk}) =>
      TreeGeometryPolicy.holdTreeAnchor(
        quickOpen: quickOpen,
        infoOpen: infoOpen,
        valuationEditing: valuationEditing,
        reminderEditing: reminderEditing,
        dragging: isDragging,
        treeViewportShrunk: treeViewportShrunk,
      );

  // --- Draft sync (host owns TextEditingController) ------------------------

  void syncDraftFromText(String raw) {
    final next = raw.trim().isNotEmpty;
    if (next == _session.draftNonEmpty) return;
    _session = _session.copyWith(draftNonEmpty: next);
    notifyListeners();
  }

  // --- Transient clear (tap empty / space change) --------------------------

  /// Returns whether the quick field must be closed by the host (controllers).
  /// Non-empty create draft is preserved; rename always closes.
  /// Valuation is left alone (host may manage it separately).
  bool clearTransientUi() {
    final closeQuick = _session.quickRenameOpen ||
        (_session.quickCreateOpen && !_session.draftNonEmpty);
    if (!_session.infoOpen &&
        !_session.swipeOpen &&
        !_session.reminderEditing &&
        !closeQuick) {
      return false;
    }
    var next = _session.clearedInfo().clearedSwipe().clearedReminder();
    if (closeQuick) {
      next = next.clearedQuick();
    }
    _session = next;
    notifyListeners();
    return closeQuick;
  }

  /// Search / detail / cloche entry: open consultation info for [nodeId].
  /// Closes swipe, valuation and reminder editor (consultation ≠ configuration).
  void openDetailInfo(String nodeId) {
    _session = _session
        .clearedSwipe()
        .clearedValuation()
        .clearedReminder()
        .copyWith(infoOpenId: nodeId);
    notifyListeners();
  }

  void closeInfoFor(String nodeId) {
    if (_session.infoOpenId != nodeId) return;
    _session = _session.clearedInfo();
    notifyListeners();
  }

  void closeAllForSpaceChange() {
    _session = const TreeInteractionSession();
    notifyListeners();
  }

  // --- Info strip ----------------------------------------------------------

  /// Medium-press toggle. Blocks when a non-empty create draft is active.
  /// Closes empty quick / rename; closes swipe.
  bool toggleInfo(String nodeId) {
    if (quickDraftBlocks) return false;
    var next = _session.clearedSwipe().clearedValuation().clearedReminder();
    if (next.quickOpen) {
      next = next.clearedQuick();
    }
    if (next.infoOpenId == nodeId) {
      next = next.clearedInfo();
    } else {
      next = next.copyWith(infoOpenId: nodeId);
    }
    next = next.resetTapSequence();
    _session = next;
    notifyListeners();
    return true;
  }

  /// Opens inline reminder config for a node or action.
  ///
  /// Exclusive with consultation info and swipe/valuation (V4-05-C1): the
  /// editor is a sub-line under the target, not a second concurrent sheet.
  void openReminderEditor(String targetId, {bool isAction = false}) {
    _session = _session
        .clearedSwipe()
        .clearedValuation()
        .clearedInfo()
        .copyWith(
          reminderTargetId: targetId,
          reminderTargetIsAction: isAction,
        );
    notifyListeners();
  }

  void closeReminderEditor() {
    if (!_session.reminderEditing) return;
    _session = _session.clearedReminder();
    notifyListeners();
  }

  void closeInfo() {
    if (!_session.infoOpen) return;
    _session = _session.clearedInfo();
    notifyListeners();
  }

  void clearInfoUnlessInTripleSequence({
    required String tappedNodeId,
    required bool inTripleSequence,
  }) {
    if (inTripleSequence || !_session.infoOpen) return;
    _session = _session.clearedInfo();
    notifyListeners();
  }

  // --- Swipe ---------------------------------------------------------------

  void beginSwipe(String nodeId) {
    final closeQuick = _session.quickRenameOpen ||
        (_session.quickCreateOpen && !_session.draftNonEmpty);
    _session = _session
        .clearedInfo()
        .clearedValuation()
        .clearedReminder()
        .copyWith(
          swipeNodeId: nodeId,
          swipeOffset: 0,
          rowSwipeActive: true,
        );
    if (closeQuick) {
      _session = _session.clearedQuick().copyWith(
            swipeNodeId: nodeId,
            swipeOffset: 0,
            rowSwipeActive: true,
          );
    }
    notifyListeners();
  }

  void updateSwipeOffset(double offset) {
    if (_session.swipeOffset == offset) return;
    _session = _session.copyWith(swipeOffset: offset);
    notifyListeners();
  }

  void settleSwipe({required String? openNodeId, required double offset}) {
    _session = _session.copyWith(
      swipeNodeId: openNodeId,
      clearSwipeNode: openNodeId == null,
      swipeOffset: offset,
      rowSwipeActive: false,
    );
    notifyListeners();
  }

  void closeSwipe() {
    if (!_session.swipeOpen && _session.swipeNodeId == null) return;
    _session = _session.clearedSwipe();
    notifyListeners();
  }

  void setPointerOnSwipeable(bool value) {
    if (_session.pointerOnSwipeable == value) return;
    _session = _session.copyWith(pointerOnSwipeable: value);
    notifyListeners();
  }

  // --- Quick create / rename -----------------------------------------------

  /// Opens create field. Closes info, swipe, valuation. Resets tap sequence.
  void openQuickCreate({
    required String parentId,
    required NodeType type,
    required String anchorId,
    required TreeQuickPlacement placement,
  }) {
    _session = _session
        .clearedInfo()
        .clearedSwipe()
        .clearedValuation()
        .resetTapSequence()
        .copyWith(
          clearQuickRename: true,
          quickParentId: parentId,
          quickType: type,
          quickAnchorId: anchorId,
          quickPlacement: placement,
          quickCents: 0,
          quickSaving: false,
          draftNonEmpty: false,
        );
    notifyListeners();
  }

  void openQuickRename({
    required String nodeId,
    required NodeType type,
  }) {
    _session = _session
        .clearedInfo()
        .clearedSwipe()
        .clearedValuation()
        .resetTapSequence()
        .copyWith(
          clearQuickParent: true,
          clearQuickAnchor: true,
          clearQuickPlacement: true,
          quickRenameId: nodeId,
          quickType: type,
          quickCents: 0,
          quickSaving: false,
          draftNonEmpty: true, // prefilled with existing name
        );
    notifyListeners();
  }

  void closeQuick() {
    if (!_session.quickOpen) return;
    _session = _session.clearedQuick().resetTapSequence();
    notifyListeners();
  }

  void setQuickSaving(bool value) {
    if (_session.quickSaving == value) return;
    _session = _session.copyWith(quickSaving: value);
    notifyListeners();
  }

  void setQuickCents(int cents) {
    if (_session.quickCents == cents) return;
    _session = _session.copyWith(quickCents: cents);
    notifyListeners();
  }

  // --- Valuation -----------------------------------------------------------

  void openValuation({
    required String nodeId,
    int cents = 0,
    bool sentimental = false,
  }) {
    _session = _session
        .clearedInfo()
        .clearedSwipe()
        .clearedQuick()
        .clearedReminder()
        .copyWith(
          valuationNodeId: nodeId,
          valuationCents: cents,
          valuationIsSentimental: sentimental,
          valuationSaving: false,
        );
    notifyListeners();
  }

  void closeValuation() {
    if (!_session.valuationEditing) return;
    _session = _session.clearedValuation();
    notifyListeners();
  }

  void setValuationCents(int cents) {
    if (_session.valuationCents == cents) return;
    _session = _session.copyWith(valuationCents: cents);
    notifyListeners();
  }

  void setValuationSaving(bool value) {
    if (_session.valuationSaving == value) return;
    _session = _session.copyWith(valuationSaving: value);
    notifyListeners();
  }

  // --- Drag ----------------------------------------------------------------

  /// Whether long-press drag may start. Non-empty create draft blocks drag
  /// so the draft is not wiped involuntarily (V3-ARCH-02 risk / ARCH-03).
  bool canStartDrag({required bool nodeAllowsDrag}) {
    if (!nodeAllowsDrag) return false;
    if (_session.moving) return false;
    if (quickDraftBlocks) return false;
    return true;
  }

  void setPressArmed(bool value) {
    if (_session.pressArmed == value) return;
    _session = _session.copyWith(pressArmed: value);
    notifyListeners();
  }

  /// Clears empty quick / rename; preserves non-empty create draft.
  /// Closes info and swipe. Host should only call when [canStartDrag] was true.
  void onDragStarted(String nodeId) {
    final closeQuick = _session.quickRenameOpen ||
        (_session.quickCreateOpen && !_session.draftNonEmpty);
    var next = _session
        .clearedInfo()
        .clearedSwipe()
        .clearedValuation()
        .copyWith(draggingId: nodeId, pressArmed: false);
    if (closeQuick) {
      next = next.clearedQuick().copyWith(
            draggingId: nodeId,
            pressArmed: false,
          );
    }
    _session = next;
    notifyListeners();
  }

  void onDragEnded() {
    if (_session.draggingId == null && !_session.pressArmed) return;
    _session = _session.copyWith(clearDragging: true, pressArmed: false);
    notifyListeners();
  }

  void setMoving(bool value) {
    if (_session.moving == value) return;
    _session = _session.copyWith(moving: value);
    notifyListeners();
  }

  // --- Tap sequence --------------------------------------------------------

  void resetTapSequence() {
    if (_session.tapNodeId == null &&
        _session.tapCount == 0 &&
        _session.tapAt == null &&
        _session.pendingNavNodeId == null) {
      return;
    }
    _session = _session.resetTapSequence();
    notifyListeners();
  }

  void beginTapSequence(String nodeId, DateTime now) {
    _session = _session.copyWith(
      tapNodeId: nodeId,
      tapCount: 1,
      tapAt: now,
      clearPendingNav: true,
    );
    notifyListeners();
  }

  void setPendingNav(String nodeId) {
    _session = _session.copyWith(pendingNavNodeId: nodeId);
    notifyListeners();
  }

  void clearPendingNav() {
    if (_session.pendingNavNodeId == null) return;
    _session = _session.copyWith(clearPendingNav: true);
    notifyListeners();
  }

  void incrementTap(DateTime now) {
    _session = _session.copyWith(
      tapCount: _session.tapCount + 1,
      tapAt: now,
      clearPendingNav: true,
    );
    notifyListeners();
  }

  bool inTripleSequence(String nodeId, DateTime now) {
    return _session.tapNodeId == nodeId &&
        _session.tapAt != null &&
        now.difference(_session.tapAt!) <= TreeGesturePolicy.tripleGap &&
        _session.tapCount >= 1;
  }

  bool sameTapTarget(String nodeId, DateTime now) {
    return _session.tapNodeId == nodeId &&
        _session.tapAt != null &&
        now.difference(_session.tapAt!) <= TreeGesturePolicy.tripleGap;
  }
}
