import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../core/domain/inventory_exception.dart';
import '../core/domain/inventory_models.dart';
import '../core/domain/inventory_name.dart';
import '../core/domain/permanent_roots.dart';
import '../core/domain/reminder_models.dart';
import '../core/domain/stock_quantity.dart';
import '../core/domain/system_locations.dart';
import 'appearance/appearance_scope.dart';
import 'appearance/chromatic_harmony.dart';
import 'appearance/tree_zone_surface.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'inventory_compact_roulette.dart';
import 'inventory_creation_screen.dart';
import 'inventory_glyph.dart';
import 'inventory_inline_sheet.dart';
import 'inventory_messages.dart';
import 'inventory_node_leading.dart';
import 'inventory_tree_controller.dart';
import 'inventory_ui.dart';
import 'inventory_valuation_field.dart'
    show financialMaxStepIndex, financialStepCents;
import 'purchase_acquire_screen.dart';
import 'reminders/reminder_config_panel.dart';
import 'tree/tree.dart';
import 'inventory_dialog.dart';

/// Hierarchy geometry — shared [TreeHierarchy] (V4-03-C3).
const _priceColumnWidth = TreeHierarchy.priceColumnWidth;
const _actionColumnWidth = TreeHierarchy.actionColumnWidth;
const _heartGlyphSize = TreeHierarchy.heartGlyphSize;

/// Local aliases — single source of truth is [TreeGesturePolicy].
const _expandHoverDelay = TreeGesturePolicy.expandHoverDelay;
const _autoScrollEdge = TreeGesturePolicy.autoScrollEdge;
const _autoScrollStep = TreeGesturePolicy.autoScrollStep;
const _gestureMediumPress = TreeGesturePolicy.mediumPress;
const _gestureLongPress = TreeGesturePolicy.longPress;
const _gestureTripleGap = TreeGesturePolicy.tripleGap;
const _scrollArmDelay = TreeGesturePolicy.scrollArmDelay;
const _dragTouchSlop = TreeGesturePolicy.dragTouchSlop;
const _swipeActionSlot = TreeGesturePolicy.swipeActionSlot;

bool _swipeEnabled(InventoryNode node) =>
    TreeGesturePolicy.swipeEnabled(node);

bool _swipeHasWithdraw(InventoryNode node) =>
    TreeGesturePolicy.swipeHasWithdraw(node);

bool _swipeHasPurchase(InventoryNode node) =>
    TreeGesturePolicy.swipeHasPurchase(node);

bool _reminderEligible(InventoryNode node) =>
    TreeGesturePolicy.reminderEligible(node);

int _leadingSwipeCount(InventoryNode node) =>
    TreeGesturePolicy.leadingSwipeCount(node);

int _trailingSwipeCount(InventoryNode node) =>
    TreeGesturePolicy.trailingSwipeCount(node);

bool _valuationEditable(InventoryNode node) =>
    TreeGesturePolicy.valuationEditable(node);

double _indentForDepth(int depth) => TreeHierarchy.indentForDepth(depth);

double _secondaryLeadingWidth(int depth) =>
    TreeHierarchy.secondaryLeadingWidth(depth);

double _branchConnectorEndX(int depth) =>
    TreeHierarchy.branchConnectorEndX(depth);

typedef _HierarchyGuideData = TreeHierarchyGuideData;

_HierarchyGuideData _guideForDepth(
  int depth,
  List<int> followingDepths, {
  bool? drawDescentStem,
}) =>
    TreeHierarchy.guideForDepth(
      depth,
      followingDepths,
      drawDescentStem: drawDescentStem,
    );

/// Depths of displayed rows (after path compaction) that visually follow
/// [index], including an inline quick-add sibling inserted after [quickSlot]
/// when present (`quickSlot < 0` otherwise).
List<int> _followingDepthsForSlot({
  required List<int> slotDepths,
  required int index,
  required int quickSlot,
  required int quickDepth,
}) {
  final following = <int>[];
  if (index == quickSlot) following.add(quickDepth);
  for (var i = index + 1; i < slotDepths.length; i++) {
    following.add(slotDepths[i]);
    if (i == quickSlot) following.add(quickDepth);
  }
  return following;
}

class InventoryTreeScreen extends StatefulWidget {
  const InventoryTreeScreen({
    super.key,
    required this.controller,
    this.onAddRoot,
    this.onAddChild,
    this.onEditNode,
    this.onCreateAction,
    this.onOpenAnalysis,
    this.goodsController,
    this.stockController,
  });

  final InventoryTreeController controller;
  final VoidCallback? onAddRoot;
  final ValueChanged<InventoryNode>? onAddChild;

  /// When set, edit is handled by the parent (keeps bottom navigation visible).
  final ValueChanged<InventoryNode>? onEditNode;

  /// V4-ACT-06: Biens trailing swipe « Créer une action » (does not change objective).
  final ValueChanged<InventoryNode>? onCreateAction;

  /// V5-DEV-04: Biens trailing swipe « Analyse » — acquisitions and
  /// documents of the good. Opening writes nothing.
  final ValueChanged<InventoryNode>? onOpenAnalysis;
  final InventoryTreeController? goodsController;
  final InventoryTreeController? stockController;

  @override
  State<InventoryTreeScreen> createState() => InventoryTreeScreenState();
}

class InventoryTreeScreenState extends State<InventoryTreeScreen> {
  final _scrollController = ScrollController();
  final _quickName = TextEditingController();
  final _quickFocus = FocusNode();
  final _quickKey = GlobalKey();
  final _ix = TreeInteractionCoordinator();

  /// Tracks IME inset to ensure visibility on open without recentring on close.
  var _lastImeBottom = 0.0;
  /// Body height with keyboard closed. Android often shrinks constraints while
  /// reporting `viewInsets == 0` (inset consumed by resize) — adding insets
  /// alone is not enough to keep Center stable (V3-06-J).
  double? _restingTreeViewport;
  /// True while the tree body is shorter than the resting viewport (IME).
  var _treeViewportShrunk = false;
  Timer? _pendingNavTimer;
  final _listKey = GlobalKey();
  final _rowsKey = GlobalKey();
  final _rowKeys = <String, GlobalKey>{};
  late final _rowAnchor = TreeRowYAnchor(
    scrollController: _scrollController,
    listKey: _listKey,
    rowKeys: _rowKeys,
  );
  /// Drag payload (node object); session id lives in [_ix].
  InventoryNode? _dragging;
  String? _hoverTargetId;
  OrganizeDropKind? _hoverKind;
  var _hoverRoot = false;
  Timer? _expandTimer;
  Timer? _scrollTimer;
  Timer? _pressArmTimer;
  int _scrollDirection = 0;

  // --- Session mirrors (coordinator is source of truth) --------------------
  String? get _quickParentId => _ix.quickParentId;
  NodeType? get _quickType => _ix.quickType;
  int get _quickCents => _ix.quickCents;
  set _quickCents(int v) => _ix.setQuickCents(v);
  String? get _quickAnchorId => _ix.quickAnchorId;
  TreeQuickPlacement? get _quickPlacement => _ix.quickPlacement;
  bool get _quickSaving => _ix.quickSaving;
  set _quickSaving(bool v) => _ix.setQuickSaving(v);
  String? get _quickRenameId => _ix.quickRenameId;
  String? get _valuationNodeId => _ix.valuationNodeId;
  int get _valuationCents => _ix.valuationCents;
  set _valuationCents(int v) => _ix.setValuationCents(v);
  bool get _valuationIsSentimental => _ix.valuationIsSentimental;
  bool get _valuationSaving => _ix.valuationSaving;
  set _valuationSaving(bool v) => _ix.setValuationSaving(v);

  /// Node-id → reminder for trailing (V4-05-C4). Refreshed on demand.
  Map<String, InventoryReminder> _remindersByNodeId = const {};
  String? get _tapNodeId => _ix.tapNodeId;
  int get _tapCount => _ix.tapCount;
  String? get _pendingNavNodeId => _ix.pendingNavNodeId;
  String? get _swipeNodeId => _ix.swipeNodeId;
  double get _swipeOffset => _ix.swipeOffset;
  bool get _rowSwipeActive => _ix.rowSwipeActive;
  set _pointerOnSwipeable(bool v) => _ix.setPointerOnSwipeable(v);
  bool get _moving => _ix.moving;
  set _moving(bool v) => _ix.setMoving(v);
  bool get _pressArmed => _ix.pressArmed;

  /// True while a long-press drag (or its arming) is active (blocks space swipe).
  bool get isDragging => _ix.isDragging || _dragging != null;

  /// Blocks the space-changing horizontal swipe while a row action is engaged.
  bool get blocksSpaceSwipe => _ix.blocksSpaceSwipe || _dragging != null;

  bool get _quickOpen => _ix.quickOpen;

  bool get _quickDraft => _ix.quickDraftBlocks;

  /// Child-height changes must not recenter a short tree (V3-STAB-01).
  /// Keyboard resize keeps [_restingTreeViewport], so the slot stays put too.
  bool get _holdTreeAnchor => _ix.holdTreeAnchor(
        treeViewportShrunk: _treeViewportShrunk,
      );

  bool _infoOpen(String id) => _ix.infoOpenFor(id);

  /// Path segment shown on its own line until an interaction elsewhere
  /// (ARB-05.3, ARB-16.4).
  String? _pathRevealId;

  void _revealPathNode(InventoryNode node) {
    if (_moving || _dragging != null) return;
    _resetTapSequence();
    _closeSwipe();
    unawaited(
      _runKeepingRowY(node.id, () async {
        if (!mounted) return;
        setState(() => _pathRevealId = node.id);
      }),
    );
  }

  /// Visible rows grouped into condensed paths (ARB-05, ARB-16). A row that
  /// carries a transient state (consultation, swipe, valuation, rename,
  /// reminder editor, quick field host, drag source) keeps its own line, so no
  /// compaction hides work in progress (TAC-09.4).
  List<TreePathRun> _condenseEntries(
    List<InventoryTreeEntry> entries, {
    required String? quickAfterId,
  }) {
    final controller = widget.controller;
    int depthOf(int index) => entries[index].depth;
    bool eligible(InventoryNode node) {
      final id = node.id;
      return node.type.canContain &&
          id != _pathRevealId &&
          !_infoOpen(id) &&
          id != _swipeNodeId &&
          id != _valuationNodeId &&
          id != _quickRenameId &&
          id != _quickAnchorId &&
          id != _quickParentId &&
          id != quickAfterId &&
          id != _ix.reminderTargetId &&
          id != _dragging?.id &&
          !controller.isLoadingChildren(id) &&
          !controller.hasChildError(id);
    }

    return TreePathCompaction.condense(
      rowCount: entries.length,
      depthOf: depthOf,
      canJoin: (index) =>
          eligible(entries[index].node) &&
          !TreePathCompaction.mustStandAlone(
            index: index,
            rowCount: entries.length,
            depthOf: depthOf,
            isExpanded: (i) => controller.isExpanded(entries[i].node.id),
            // Only an intermediate location continues a chain.
            isPassThrough: (i) =>
                entries[i].node.type == NodeType.location,
          ),
    );
  }

  /// Moves stay available into a condensed segment: nest only, same rules as
  /// a stand-alone row (`canAcceptDrop`).
  Widget _pathSegmentDropTarget(InventoryNode node, Widget segment) {
    return DragTarget<InventoryNode>(
      onWillAcceptWithDetails: (details) {
        final dragged = details.data;
        final accept = !_moving &&
            dragged.id != node.id &&
            dragged.parentId != node.id &&
            widget.controller.canAcceptDrop(dragged: dragged, target: node);
        if (accept) {
          _setHoverTarget(node, root: false, kind: OrganizeDropKind.nest);
        }
        return accept;
      },
      onLeave: (_) => _onHoverLeave(node.id),
      onAcceptWithDetails: (details) => unawaited(
        _applyOrganizeDrop(
          dragged: details.data,
          target: node,
          kind: OrganizeDropKind.nest,
        ),
      ),
      builder: (context, candidates, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: candidates.isEmpty ? null : InventoryColors.mintSoft,
          borderRadius: BorderRadius.circular(6),
        ),
        child: segment,
      ),
    );
  }

  void _onHoverLeave(String targetId) {
    if (_hoverTargetId != targetId) return;
    _expandTimer?.cancel();
    setState(() {
      _hoverTargetId = null;
      _hoverKind = null;
    });
  }

  /// Recondenses the revealed segment; the touched row [keepId] keeps its Y so
  /// the next taps of a sequence land on it.
  void _clearPathRevealUnless(String? keepId) {
    final revealed = _pathRevealId;
    if (revealed == null || revealed == keepId) return;
    unawaited(
      _runKeepingRowY(keepId ?? revealed, () async {
        if (!mounted) return;
        setState(() => _pathRevealId = null);
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    _ix.addListener(_onInteractionChanged);
    _quickName.addListener(_syncDraftFromField);
    unawaited(_reloadReminders());
  }

  Future<void> _reloadReminders() async {
    final list = await widget.controller.engine.listReminders();
    if (!mounted) return;
    final map = <String, InventoryReminder>{};
    for (final reminder in list) {
      final nodeId = reminder.nodeId;
      if (nodeId != null) map[nodeId] = reminder;
    }
    setState(() => _remindersByNodeId = map);
  }

  void _onInteractionChanged() {
    if (mounted) setState(() {});
  }

  void _syncDraftFromField() {
    _ix.syncDraftFromText(_quickName.text);
  }

  GlobalKey _rowKeyFor(String id) =>
      _rowKeys.putIfAbsent(id, GlobalKey.new);

  /// Keeps the main row at the same list-local Y across expand/collapse layout.
  Future<void> _runKeepingRowY(
    String nodeId,
    Future<void> Function() action,
  ) async {
    await _rowAnchor.runKeeping(nodeId, action);
  }

  /// At most one secondary info line; [keepId] stays open when non-null.
  void _closeInfo({String? keepId, String? keepRowId}) {
    if (!_ix.infoOpen) return;
    if (keepId != null && _ix.infoOpenId == keepId) return;
    void apply() {
      if (!mounted) return;
      if (keepId != null) {
        _ix.openDetailInfo(keepId);
      } else {
        _ix.closeInfo();
      }
    }

    final anchor = keepRowId ?? keepId;
    if (anchor != null) {
      unawaited(_runKeepingRowY(anchor, () async => apply()));
    } else {
      apply();
    }
  }

  void _toggleInfo(String id) {
    unawaited(
      _runKeepingRowY(id, () async {
        _ix.toggleInfo(id);
      }),
    );
  }

  /// Closes info / swipe; closes an unmodified quick field only (never wipe
  /// typed text). Tap on empty tree space and space change (ARB-08, D09-18).
  void clearTransientUi() {
    if (!mounted) return;
    _clearPathRevealUnless(null);
    _ix.syncDraftFromText(_quickName.text);
    final closeQuick = _ix.clearTransientUi();
    if (closeQuick) {
      _quickFocus.unfocus();
      _quickName.clear();
    }
  }

  /// Closes all tree interactions when switching Biens / Stock / À acheter.
  void clearAllForSpaceChange() {
    if (!mounted) return;
    _pendingNavTimer?.cancel();
    _pendingNavTimer = null;
    _quickFocus.unfocus();
    _quickName.clear();
    _ix.closeAllForSpaceChange();
  }

  @override
  void dispose() {
    _expandTimer?.cancel();
    _scrollTimer?.cancel();
    _pressArmTimer?.cancel();
    _pendingNavTimer?.cancel();
    _quickName.removeListener(_syncDraftFromField);
    _ix.removeListener(_onInteractionChanged);
    _ix.dispose();
    _scrollController.dispose();
    _quickName.dispose();
    _quickFocus.dispose();
    super.dispose();
  }

  void _armPressForDrag() {
    if (!_ix.canStartDrag(nodeAllowsDrag: true)) return;
    _pressArmTimer?.cancel();
    _pressArmTimer = Timer(_scrollArmDelay, () {
      if (!mounted || _dragging != null || _moving) return;
      if (!_ix.canStartDrag(nodeAllowsDrag: true)) return;
      _ix.setPressArmed(true);
    });
  }

  void _disarmPressForDrag() {
    _pressArmTimer?.cancel();
    _pressArmTimer = null;
    if (!_pressArmed) return;
    _ix.setPressArmed(false);
  }

  /// Reveals [nodeId] and opens its info sub-line (search entry only).
  Future<void> openDetailFor(String nodeId) async {
    await widget.controller.revealNode(nodeId);
    if (!mounted) return;
    final node = widget.controller.findCachedNode(nodeId);
    if (node == null) return;
    if (node.type.canContain) {
      await widget.controller.expandAndLoadChildren(node);
      if (!mounted) return;
    }
    _ix.openDetailInfo(nodeId);
  }

  void clearPhase(String nodeId) {
    if (!mounted) return;
    _ix.closeInfoFor(nodeId);
  }

  /// After create/edit: close detail info on the mutated node only.
  /// Children expansion of parents is never collapsed here.
  void settleAfterMutation({String? nodeId, String? parentId}) {
    if (!mounted) return;
    if (nodeId == null) return;
    _ix.closeInfoFor(nodeId);
  }

  void _clearDragUi() {
    _expandTimer?.cancel();
    _expandTimer = null;
    _pressArmTimer?.cancel();
    _pressArmTimer = null;
    _stopAutoScroll();
    if (!mounted) return;
    _dragging = null;
    _ix.onDragEnded();
    setState(() {
      _hoverTargetId = null;
      _hoverKind = null;
      _hoverRoot = false;
    });
  }

  void _onDragStarted(InventoryNode node) {
    if (!_ix.canStartDrag(nodeAllowsDrag: true)) {
      // Preserve non-empty create draft — do not wipe or arm drag session.
      return;
    }
    _pressArmTimer?.cancel();
    _pressArmTimer = null;
    _ix.syncDraftFromText(_quickName.text);
    _ix.resetTapSequence();
    if (_ix.onDragStarted(node.id)) {
      _quickFocus.unfocus();
      _quickName.clear();
    }
    setState(() {
      _dragging = node;
      _hoverTargetId = null;
      _hoverKind = null;
      _hoverRoot = false;
    });
  }

  void _closeSwipe() {
    _ix.closeSwipe();
  }

  void _onSwipePointerDown(InventoryNode node) {
    if (!_swipeEnabled(node)) return;
    // Synchronous flag so the space-swipe detector cannot win the same stroke.
    _pointerOnSwipeable = true;
  }

  void _onSwipePointerUp() {
    // Delay clearing so MainNavigation's space-swipe end still sees the block.
    scheduleMicrotask(() {
      if (_rowSwipeActive || _swipeNodeId != null) return;
      _pointerOnSwipeable = false;
    });
  }

  void _onSwipeDragStart(InventoryNode node) {
    if (_moving || _dragging != null || !_swipeEnabled(node)) return;
    _ix.syncDraftFromText(_quickName.text);
    _ix.resetTapSequence();
    if (_ix.beginSwipe(node.id)) {
      _quickFocus.unfocus();
      _quickName.clear();
    }
  }

  void _onSwipeDragUpdate(InventoryNode node, double deltaDx) {
    if (_moving || _dragging != null) return;
    if (_swipeNodeId != node.id) return;
    final next = (_swipeOffset + deltaDx).clamp(
      -_trailingSwipeCount(node) * _swipeActionSlot,
      _leadingSwipeCount(node) * _swipeActionSlot,
    );
    _ix.updateSwipeOffset(next);
  }

  void _onSwipeDragEnd(InventoryNode node) {
    _pointerOnSwipeable = false;
    if (_swipeNodeId != node.id) return;
    final trailing = _trailingSwipeCount(node) * _swipeActionSlot;
    final leading = _leadingSwipeCount(node) * _swipeActionSlot;
    if (trailing > 0 && _swipeOffset <= -trailing / 2) {
      _ix.settleSwipe(openNodeId: node.id, offset: -trailing);
    } else if (leading > 0 && _swipeOffset >= leading / 2) {
      _ix.settleSwipe(openNodeId: node.id, offset: leading);
    } else {
      _ix.settleSwipe(openNodeId: null, offset: 0);
    }
  }

  Future<void> _setSwipeObjective(
    InventoryNode node,
    ItemObjective objective,
  ) async {
    _closeSwipe();
    try {
      await widget.controller.updateItemObjective(node.id, objective);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(
        context,
        switch (error.code) {
          InventoryErrorCode.requiresItem => AppStrings.withdrawNotAllowed,
          InventoryErrorCode.nodeNotFound ||
          InventoryErrorCode.nodeInactive =>
            AppStrings.nodeUnavailable,
          _ => AppStrings.saveError,
        },
      );
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    }
  }

  Future<WithdrawalReason?> _pickWithdrawalReason() {
    return showInventoryDialog<WithdrawalReason>(
      context: context,
      builder: (context) {
        WithdrawalReason? selected;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return InventoryDialog(
              title: AppStrings.chooseWithdrawalReason,
              body: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final reason in WithdrawalReason.values)
                    ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      contentPadding: EdgeInsets.zero,
                      title: Text(AppStrings.labelForWithdrawalReason(reason)),
                      leading: Icon(
                        selected == reason
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected == reason
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outline,
                      ),
                      onTap: () => setDialogState(() => selected = reason),
                    ),
                ],
              ),
              secondary: InventoryDialogAction(
                label: AppStrings.cancel,
                onPressed: () => Navigator.pop(context),
              ),
              primary: InventoryDialogAction(
                label: AppStrings.continueAction,
                onPressed: selected == null
                    ? null
                    : () => Navigator.pop(context, selected),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _withdrawFromSwipe(InventoryNode node) async {
    _closeSwipe();
    final reason = await _pickWithdrawalReason();
    if (!mounted || reason == null) return;
    final confirmed = await confirmInventoryAction(
      context,
      title: AppStrings.confirmWithdraw,
      message: '${AppStrings.withdrawConfirmation}\n\n'
          '« ${inventoryDisplayName(node.name)} » · '
          '${AppStrings.labelForWithdrawalReason(reason)}',
      confirmLabel: AppStrings.withdraw,
    );
    if (!mounted || !confirmed) return;
    try {
      await widget.controller.withdrawItem(node.id, reason);
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.withdrawSuccess);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(
        context,
        switch (error.code) {
          InventoryErrorCode.nodeHasChildren =>
            AppStrings.cannotWithdrawWithChildren,
          InventoryErrorCode.nodeHasActions => AppStrings.nodeHasActionsError,
          InventoryErrorCode.requiresItem => AppStrings.withdrawNotAllowed,
          InventoryErrorCode.nodeNotFound ||
          InventoryErrorCode.nodeInactive =>
            AppStrings.nodeUnavailable,
          _ => AppStrings.withdrawError,
        },
      );
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.withdrawError);
    }
  }

  Future<void> _deleteFromSwipe(InventoryNode node) async {
    _closeSwipe();
    var hasUserDetails = node.hasUserSheetDetails;
    NodeDeletionImpact? impact;
    if (node.space == InventorySpace.goods && node.type.isItem) {
      if (!hasUserDetails) {
        try {
          hasUserDetails = await widget.controller.hasDocuments(node.id);
        } catch (_) {
          hasUserDetails = false;
        }
      }
      // Consequences in Analyse, shown before confirmation (S-50).
      try {
        impact = await widget.controller.readDeletionImpact(node.id);
      } catch (_) {
        impact = null;
      }
      if (!mounted) return;
    }
    final consequences = impact == null || impact.isEmpty
        ? ''
        : '\n\n${AppStrings.deletionImpact(impact)}';
    final confirmed = await confirmInventoryDeletion(
      context,
      title: AppStrings.confirmDelete,
      message: '${AppStrings.deleteConfirmation}\n\n'
          '« ${inventoryDisplayName(node.name)} »$consequences',
      hasUserDetails: hasUserDetails,
    );
    if (!mounted || !confirmed) return;
    try {
      await widget.controller.deleteNodePermanently(node.id);
      if (!mounted) return;
      clearPhase(node.id);
      showInventoryMessage(context, AppStrings.deleteSuccess);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(
        context,
        switch (error.code) {
          InventoryErrorCode.nodeHasChildren =>
            AppStrings.cannotDeleteWithChildren,
          InventoryErrorCode.nodeHasActions => AppStrings.nodeHasActionsError,
          InventoryErrorCode.permanentRootProtected =>
            AppStrings.permanentRootProtected,
          InventoryErrorCode.systemLocationProtected =>
            AppStrings.systemLocationProtected,
          InventoryErrorCode.nodeNotFound ||
          InventoryErrorCode.nodeInactive =>
            AppStrings.nodeUnavailable,
          _ => AppStrings.deleteError,
        },
      );
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.deleteError);
    }
  }

  /// À acheter swipe: opens the purchase confirmation preset on [destination]
  /// (edit when the goods / stock controllers are unavailable).
  Future<void> _acquireFromSwipe(
    InventoryNode node,
    InventorySpace destination,
  ) async {
    _closeSwipe();
    final goods = widget.goodsController;
    final stock = widget.stockController;
    if (goods == null || stock == null) {
      await _openEdit(node);
      return;
    }
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PurchaseAcquireScreen(
          toBuyController: widget.controller,
          goodsController: goods,
          stockController: stock,
          need: node,
          initialDestination: destination,
        ),
      ),
    );
    if (!mounted || ok != true) return;
    clearPhase(node.id);
    showInventoryMessage(context, AppStrings.purchaseSuccess);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final box = _listKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      _stopAutoScroll();
      return;
    }
    final local = box.globalToLocal(details.globalPosition);
    if (local.dy < _autoScrollEdge) {
      _startAutoScroll(-1);
    } else if (local.dy > box.size.height - _autoScrollEdge) {
      _startAutoScroll(1);
    } else {
      _stopAutoScroll();
    }
  }

  void _startAutoScroll(int direction) {
    if (_scrollDirection == direction && _scrollTimer != null) return;
    _scrollDirection = direction;
    _scrollTimer?.cancel();
    // Slower cadence reduces feedback with hover target changes.
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (!_scrollController.hasClients || _dragging == null) {
        _stopAutoScroll();
        return;
      }
      final next = (_scrollController.offset + direction * _autoScrollStep)
          .clamp(0.0, _scrollController.position.maxScrollExtent);
      if (next == _scrollController.offset) {
        _stopAutoScroll();
        return;
      }
      _scrollController.jumpTo(next);
    });
  }

  void _stopAutoScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
    _scrollDirection = 0;
  }

  void _scheduleExpand(InventoryNode target) {
    if (widget.controller.isExpanded(target.id)) return;
    if (_expandTimer != null && _hoverTargetId == target.id) return;
    _expandTimer?.cancel();
    _expandTimer = Timer(_expandHoverDelay, () {
      if (!mounted || _dragging == null) return;
      if (_hoverTargetId != target.id) return;
      widget.controller.expand(target);
    });
  }

  void _setHoverTarget(
    InventoryNode? target, {
    required bool root,
    OrganizeDropKind? kind,
  }) {
    final nextId = target?.id;
    if (_hoverTargetId == nextId &&
        _hoverRoot == root &&
        _hoverKind == kind) {
      if (target != null && kind == OrganizeDropKind.nest) {
        _scheduleExpand(target);
      }
      return;
    }
    _expandTimer?.cancel();
    setState(() {
      _hoverTargetId = nextId;
      _hoverKind = kind;
      _hoverRoot = root;
    });
    if (target != null && kind == OrganizeDropKind.nest) {
      _scheduleExpand(target);
    }
  }

  Future<void> _applyOrganizeDrop({
    required InventoryNode dragged,
    required InventoryNode target,
    required OrganizeDropKind kind,
  }) async {
    switch (kind) {
      case OrganizeDropKind.reorderBefore:
        await _reorderRelative(dragged, anchor: target, after: false);
      case OrganizeDropKind.reorderAfter:
        await _reorderRelative(dragged, anchor: target, after: true);
      case OrganizeDropKind.nest:
        await _commitMove(dragged, target.id);
      case OrganizeDropKind.none:
        _clearDragUi();
    }
  }

  Future<void> _commitMove(InventoryNode dragged, String? newParentId) async {
    _clearDragUi();
    if (_moving) return;
    if (dragged.parentId == newParentId) return;
    setState(() => _moving = true);
    try {
      await widget.controller.moveNode(dragged.id, newParentId);
      // Visible nest/reorder is sufficient confirmation (no layout banner).
    } on InventoryException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        InventoryErrorCode.cycleDetected => AppStrings.cyclicDestination,
        InventoryErrorCode.permanentRootRejectsSimpleItem =>
          AppStrings.permanentRootRejectsSimpleItem,
        InventoryErrorCode.parentNotFound ||
        InventoryErrorCode.parentInactive ||
        InventoryErrorCode.parentCannotContain ||
        InventoryErrorCode.parentRequired ||
        InventoryErrorCode.invalidHierarchy => AppStrings.invalidDestination,
        InventoryErrorCode.nodeNotFound ||
        InventoryErrorCode.nodeInactive => AppStrings.nodeUnavailable,
        _ => AppStrings.moveError,
      };
      showInventoryMessage(context, message);
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.moveError);
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  Future<void> _reorderRelative(
    InventoryNode dragged, {
    required InventoryNode anchor,
    required bool after,
  }) async {
    _clearDragUi();
    if (_moving) return;
    setState(() => _moving = true);
    try {
      if (after) {
        await widget.controller.placeSiblingAfter(
          nodeId: dragged.id,
          afterId: anchor.id,
        );
      } else {
        await widget.controller.placeSiblingBefore(
          nodeId: dragged.id,
          beforeId: anchor.id,
        );
      }
      // Visible order change is sufficient confirmation (V3-06-F).
    } on InventoryException {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.organizeReorderError);
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.organizeReorderError);
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  /// Sibling quick-add: any non-root node. Permanent Inventaire has no sibling.
  /// Goods: no new simple item under Inventaire (same-type sibling blocked).
  bool _quickEligible(InventoryNode node) {
    if (SystemLocations.isProtectedId(node.id) || node.parentId == null) {
      return false;
    }
    if (widget.controller.space == InventorySpace.goods &&
        node.type == NodeType.item &&
        PermanentRoots.isPermanentId(node.parentId!)) {
      return false;
    }
    return true;
  }

  void _cancelPendingNav() {
    _pendingNavTimer?.cancel();
    _pendingNavTimer = null;
    _ix.clearPendingNav();
  }

  void _resetTapSequence() {
    _cancelPendingNav();
    _ix.resetTapSequence();
  }

  Future<void> _openQuickAdd({
    required String parentId,
    required NodeType type,
    required String anchorId,
    required TreeQuickPlacement placement,
  }) async {
    if (_moving || _dragging != null) return;
    final sameTarget = _quickParentId == parentId &&
        _quickType == type &&
        _quickAnchorId == anchorId &&
        _quickPlacement == placement &&
        _quickRenameId == null;
    if (sameTarget) {
      _resetTapSequence();
      await _revealAndFocusQuickField();
      return;
    }
    // Another creation must not wipe a draft already on screen: show it.
    if (_quickDraft) {
      _resetTapSequence();
      await _revealAndFocusQuickField();
      return;
    }
    _resetTapSequence();
    _quickName.clear();
    // RestingTreeAlign already keeps the short-tree top stable. Do not also
    // scroll-correct the anchor here: that fight hid the new field while focus
    // stayed attached and blocked further Biens interactions (V3-STAB-01-C2).
    _ix.openQuickCreate(
      parentId: parentId,
      type: type,
      anchorId: anchorId,
      placement: placement,
    );
    if (!mounted || _quickParentId != parentId) return;
    final parent = widget.controller.findCachedNode(parentId);
    if (parent != null &&
        parent.type.canContain &&
        !widget.controller.isExpanded(parentId)) {
      await _runKeepingRowY(anchorId, () async {
        await widget.controller.expandAndLoadChildren(parent);
      });
    }
    if (!mounted || _quickParentId != parentId) return;
    await _revealAndFocusQuickField();
  }

  /// Focus only when the field has a real size; otherwise drop the open state.
  Future<void> _revealAndFocusQuickField() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_quickOpen) return;
    // Insertion may land on the following frame (parent expand / align).
    if (!_quickFieldLaidOut()) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_quickOpen) return;
    }
    if (!_quickFieldLaidOut()) {
      // A hidden modified draft is shown again, never closed (TAC-09.4);
      // an unmodified field stays disposable.
      _ix.syncDraftFromText(_quickName.text);
      if (!_quickDraft) {
        _closeQuickAdd();
        return;
      }
      await _revealQuickHost();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_quickOpen) return;
      if (!_quickFieldLaidOut()) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || !_quickOpen || !_quickFieldLaidOut()) return;
      }
    }
    _ensureQuickFieldVisible();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_quickOpen || _quickKey.currentContext == null) return;
    _quickFocus.requestFocus();
  }

  bool _quickFieldLaidOut() {
    final box = _quickKey.currentContext?.findRenderObject() as RenderBox?;
    return box != null &&
        box.hasSize &&
        box.size.height >= 1 &&
        box.size.width >= 1;
  }

  /// Expands the branches that hide the quick field (renamed row or create
  /// anchor and parent) without touching other expansion states.
  Future<void> _revealQuickHost() async {
    final controller = widget.controller;
    final renameId = _quickRenameId;
    final anchorId = renameId ?? _quickAnchorId;
    if (anchorId != null) await controller.revealNode(anchorId);
    final parentId = renameId == null ? _quickParentId : null;
    final parent = parentId == null ? null : controller.findCachedNode(parentId);
    if (parent != null) await controller.expandAndLoadChildren(parent);
  }

  void _closeQuickAdd() {
    _quickFocus.unfocus();
    _quickName.clear();
    _resetTapSequence();
    if (!mounted) return;
    _ix.closeQuick();
  }

  /// Rename mode of the quick field: replaces the node's row, prefilled with
  /// the raw stored name. Same single-shot cycle as quick-add.
  void _openQuickRename(InventoryNode node) {
    if (_moving || _dragging != null || !_swipeEnabled(node)) return;
    if (_quickDraft) {
      unawaited(_revealAndFocusQuickField());
      return;
    }
    _quickName
      ..text = node.name
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: node.name.length,
      );
    _ix.openQuickRename(nodeId: node.id, type: node.type, original: node.name);
    unawaited(_revealAndFocusQuickField());
  }

  Future<void> _submitQuickRename() async {
    final id = _quickRenameId;
    if (_quickSaving || id == null) return;
    final name = _quickName.text.trim();
    if (name.isEmpty) return;
    // Unchanged name: close without writing.
    if (widget.controller.findCachedNode(id)?.name == name) {
      _closeQuickAdd();
      return;
    }
    _quickSaving = true;
    if (mounted) setState(() {});
    try {
      await widget.controller.renameNode(id, name);
      if (!mounted) return;
      await _runKeepingRowY(id, () async {
        _closeQuickAdd();
      });
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(
        context,
        switch (error.code) {
          InventoryErrorCode.emptyName ||
          InventoryErrorCode.nameTooLong ||
          InventoryErrorCode.duplicateGoodsName =>
            _quickAddError(error),
          InventoryErrorCode.systemLocationProtected =>
            AppStrings.systemLocationProtected,
          InventoryErrorCode.nodeNotFound ||
          InventoryErrorCode.nodeInactive => AppStrings.nodeUnavailable,
          _ => AppStrings.saveError,
        },
      );
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    } finally {
      _quickSaving = false;
      if (mounted) setState(() {});
    }
  }

  void _closeValuation() {
    _ix.closeValuation();
  }

  /// Opens the inline roulette. Never writes until [_confirmValuation].
  void _openValuation(InventoryNode node) {
    if (_moving || _dragging != null || !_valuationEditable(node)) return;
    // D09-19: never silently destroy a modified quick draft (create or rename).
    if (_quickDraft) {
      unawaited(_revealAndFocusQuickField());
      return;
    }
    if (_quickOpen) _closeQuickAdd();
    _ix.resetTapSequence();
    final valuation = node.valuation;
    if (valuation is SentimentalValuation) {
      _ix.openValuation(
        nodeId: node.id,
        cents: valuation.rating,
        sentimental: true,
      );
      return;
    }
    _ix.openValuation(
      nodeId: node.id,
      cents: valuation is FinancialValuation ? valuation.unitCents : 0,
    );
  }

  Future<void> _confirmValuation() async {
    final id = _valuationNodeId;
    if (id == null || _valuationSaving) return;
    final current = widget.controller.findCachedNode(id)?.valuation;
    final sentimental = _valuationIsSentimental;
    if (sentimental) {
      final rating = _valuationCents.clamp(1, 5);
      if (current is SentimentalValuation && current.rating == rating) {
        _closeValuation();
        return;
      }
    } else if (current is FinancialValuation &&
        current.unitCents == _valuationCents) {
      _closeValuation();
      return;
    }
    setState(() => _valuationSaving = true);
    var saved = false;
    try {
      await widget.controller.updateItemValuation(
        id,
        sentimental
            ? SentimentalValuation(_valuationCents.clamp(1, 5))
            : FinancialValuation(_valuationCents),
      );
      saved = true;
    } on InventoryException catch (error) {
      if (mounted) {
        showInventoryMessage(
          context,
          switch (error.code) {
            InventoryErrorCode.nodeNotFound ||
            InventoryErrorCode.nodeInactive => AppStrings.nodeUnavailable,
            _ => AppStrings.saveError,
          },
        );
      }
    } catch (_) {
      if (mounted) showInventoryMessage(context, AppStrings.saveError);
    } finally {
      if (mounted) {
        _valuationSaving = false;
        if (saved) _ix.closeValuation();
      }
    }
  }

  /// Scroll only when the quick field is outside the *visible* viewport.
  ///
  /// Scaffold already shrinks the body for the IME (`resizeToAvoidBottomInset`),
  /// so [listBox] height is the usable area — do not subtract `viewInsets` again
  /// (that caused unjustified jumps for already-visible fields, V3-06-J).
  void _ensureQuickFieldVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || !_quickOpen) return;
      final target = _quickKey.currentContext;
      final list = _listKey.currentContext;
      if (target == null || !target.mounted || list == null) return;
      final targetBox = target.findRenderObject() as RenderBox?;
      final listBox = list.findRenderObject() as RenderBox?;
      if (targetBox == null ||
          listBox == null ||
          !targetBox.hasSize ||
          !listBox.hasSize) {
        return;
      }
      final position = _scrollController.position;
      final top = targetBox.localToGlobal(Offset.zero, ancestor: listBox).dy;
      final bottom = top + targetBox.size.height;
      const viewportTop = 8.0;
      final viewportBottom = listBox.size.height - 12.0;
      double? targetOffset;
      if (top < viewportTop) {
        targetOffset = position.pixels + (top - viewportTop);
      } else if (bottom > viewportBottom) {
        // Minimal move: just enough to clear the obscured bottom edge.
        targetOffset = position.pixels + (bottom - viewportBottom);
      }
      if (targetOffset == null) return;
      final clamped = targetOffset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if ((clamped - position.pixels).abs() < 1) return;
      position.jumpTo(clamped);
    });
  }

  Future<void> _submitQuickAdd() async {
    if (_quickRenameId != null) return _submitQuickRename();
    final parentId = _quickParentId;
    final anchorId = _quickAnchorId;
    final placement = _quickPlacement;
    if (_quickSaving || parentId == null || anchorId == null || placement == null) {
      return;
    }
    final name = _quickName.text.trim();
    if (name.isEmpty) return;
    // Synchronous guard: setState alone can let a second IME submit through.
    _quickSaving = true;
    if (mounted) setState(() {});
    try {
      final type = _quickType ?? NodeType.item;
      final space = widget.controller.space;
      // Space-aware defaults from type — never copy from the targeted sibling.
      final created = await widget.controller.createNodeAt(
        name: name,
        type: type,
        parentId: parentId,
        quantity: type.isItem && space != InventorySpace.stock ? 1 : null,
        valuation: type.isItem && space == InventorySpace.goods
            ? FinancialValuation(_quickCents)
            : null,
        objective: ItemObjective.none,
        // V4-ACT-05 §3.8: création rapide sans fiche complète.
        awaitingSheetConsultation: true,
      );
      if (!mounted) return;
      switch (placement) {
        case TreeQuickPlacement.afterAnchor:
          final anchor = widget.controller.findCachedNode(anchorId);
          if (anchor != null &&
              anchor.parentId == parentId &&
              created.id != anchor.id) {
            await widget.controller.placeSiblingAfter(
              nodeId: created.id,
              afterId: anchor.id,
            );
          }
        case TreeQuickPlacement.firstChildOfParent:
          final children = await widget.controller.readDestinationChildren(
            parentId,
          );
          InventoryNode? before;
          for (final node in children) {
            if (node.id != created.id) {
              before = node;
              break;
            }
          }
          if (before != null) {
            await widget.controller.placeSiblingBefore(
              nodeId: created.id,
              beforeId: before.id,
            );
          }
      }
      if (!mounted) return;
      // Single-shot cycle: close field + keyboard; keep anchor Y stable.
      await _runKeepingRowY(anchorId, () async {
        _closeQuickAdd();
      });
    } on InventoryException catch (error) {
      if (!mounted) return;
      _quickName
        ..text = name
        ..selection = TextSelection.collapsed(offset: name.length);
      showInventoryMessage(context, _quickAddError(error));
    } catch (_) {
      if (!mounted) return;
      _quickName
        ..text = name
        ..selection = TextSelection.collapsed(offset: name.length);
      showInventoryMessage(context, AppStrings.creationError);
    } finally {
      _quickSaving = false;
      if (mounted) setState(() {});
    }
  }

  String _quickAddError(InventoryException error) => switch (error.code) {
        InventoryErrorCode.emptyName => AppStrings.nameRequired,
        InventoryErrorCode.nameTooLong =>
          AppStrings.nameTooLong(InventoryName.maxLength),
        InventoryErrorCode.duplicateGoodsName => AppStrings.duplicateGoodsName(
            locationLabel: error.conflictLocationLabel,
          ),
        InventoryErrorCode.permanentRootRejectsSimpleItem =>
          AppStrings.permanentRootRejectsSimpleItem,
        _ => AppStrings.creationError,
      };

  /// Whether collapsing [node] would hide the open quick field: [node] is the
  /// create parent, or an ancestor of it or of the renamed row (D09-16).
  bool _collapseHidesQuick(InventoryNode node) {
    if (!_quickOpen || !widget.controller.isExpanded(node.id)) return false;
    final renameId = _quickRenameId;
    var current = renameId != null
        ? widget.controller.findCachedNode(renameId)?.parentId
        : _quickParentId;
    while (current != null) {
      if (current == node.id) return true;
      current = widget.controller.findCachedNode(current)?.parentId;
    }
    return false;
  }

  Future<void> _toggleChildren(InventoryNode node) async {
    if (_moving || _dragging != null || !node.type.canContain) return;
    final hidesQuick = _collapseHidesQuick(node);
    // A modified draft is never hidden: keep the branch open and show it.
    if (hidesQuick && _quickDraft) {
      await _revealAndFocusQuickField();
      return;
    }
    await _runKeepingRowY(node.id, () async {
      _ix.closeInfo();
      _ix.closeSwipe();
      if (hidesQuick) _closeQuickAdd();
      if (widget.controller.isExpanded(node.id)) {
        widget.controller.collapse(node);
        return;
      }
      await widget.controller.expandAndLoadChildren(node);
    });
  }

  /// Short tap / medium press on the row body. `+` and pencil stay apart.
  void _onRowPress(InventoryNode node, Duration held) {
    if (_moving || _dragging != null) return;
    _clearPathRevealUnless(node.id);
    if (_swipeNodeId != null) {
      // Closing the strip must not consume the intended press: close then act.
      _closeSwipe();
    }
    if (held >= _gestureMediumPress) {
      // Secondary info for every type and space (V3-06-D / V3-STAB-01-C3).
      // Opening is independent of photo, documents, objective, or other body
      // content — those only shape InventoryInlineSheet indicators. The
      // action-column pencil remains available even when indicators are empty.
      _ix.syncDraftFromText(_quickName.text);
      if (_quickDraft) {
        unawaited(_revealAndFocusQuickField());
        return;
      }
      if (_quickOpen) _closeQuickAdd();
      _toggleInfo(node.id);
      return;
    }
    // Close open info only on the first tap of a sequence. Closing (and
    // _runKeepingRowY) between taps 2–3 broke triple-click recognition (V3-06-H).
    final now = DateTime.now();
    final inTripleSequence = _ix.inTripleSequence(node.id, now);
    _ix.clearInfoUnlessInTripleSequence(
      tappedNodeId: node.id,
      inTripleSequence: inTripleSequence,
    );
    unawaited(_onShortTap(node));
  }

  Future<void> _onShortTap(InventoryNode node) async {
    if (_moving || _dragging != null) return;
    if (!_quickEligible(node)) {
      _resetTapSequence();
      await _runNavigationTap(node);
      return;
    }

    final now = DateTime.now();
    if (!_ix.sameTapTarget(node.id, now)) {
      _cancelPendingNav();
      _ix.beginTapSequence(node.id, now);
      // Delay expand for any container so a triple-tap can win.
      if (node.type.canContain) {
        _ix.setPendingNav(node.id);
        _pendingNavTimer = Timer(_gestureTripleGap, () {
          if (!mounted) return;
          if (_pendingNavNodeId != node.id) return;
          if (_tapNodeId != node.id || _tapCount != 1) return;
          _resetTapSequence();
          unawaited(_toggleChildren(node));
        });
      }
      return;
    }

    _ix.incrementTap(now);
    _cancelPendingNav();
    if (_tapCount < 3) return;
    _resetTapSequence();
    await _onTripleTap(node);
  }

  Future<void> _runNavigationTap(InventoryNode node) async {
    if (node.type.canContain) {
      await _toggleChildren(node);
    }
  }

  /// Universal triple-tap: create a sibling of the same recorded type.
  Future<void> _onTripleTap(InventoryNode node) async {
    if (SystemLocations.isProtectedId(node.id)) return;
    final parentId = node.parentId;
    if (parentId == null) return;
    await _openQuickAdd(
      parentId: parentId,
      type: node.type,
      anchorId: node.id,
      placement: TreeQuickPlacement.afterAnchor,
    );
  }

  Future<void> _openEdit(InventoryNode node) async {
    // Pencil lives on the info strip — keep it open until edit returns.
    _closeSwipe();
    final external = widget.onEditNode;
    if (external != null) {
      external(node);
      return;
    }
    final saved = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => InventoryCreationScreen(
          controller: widget.controller,
          type: node.type,
          existing: node,
          goodsController: widget.goodsController,
          stockController: widget.stockController,
        ),
      ),
    );
    if (!mounted || saved == null || saved == false) return;
    if (saved == 'deleted' ||
        saved == 'withdrawn' ||
        saved == 'abandoned' ||
        saved == 'acquired') {
      clearPhase(node.id);
    } else {
      settleAfterMutation(nodeId: node.id, parentId: node.parentId);
    }
    // Ordinary edit success is visible in the tree — no snackbar (V3-06-H).
    final message = switch (saved) {
      'withdrawn' => AppStrings.withdrawSuccess,
      'abandoned' => AppStrings.abandonSuccess,
      'acquired' => AppStrings.purchaseSuccess,
      'deleted' => AppStrings.deleteSuccess,
      _ => null,
    };
    if (message != null) showInventoryMessage(context, message);
  }

  Future<void> _cycleStockLevel(InventoryNode node) async {
    if (_moving || _dragging != null || !node.isStockProduct) return;
    try {
      await widget.controller.cycleStockLevel(node.id);
    } on InventoryException {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    }
  }

  /// Direct sentimental cycle (Stock-level style): persist on each tap.
  Future<void> _cycleSentimentalValuation(InventoryNode node) async {
    if (_moving || _dragging != null || !_valuationEditable(node)) return;
    if (_valuationNodeId == node.id) return;
    final current = node.valuation;
    if (current is! SentimentalValuation) return;
    try {
      await widget.controller.updateItemValuation(node.id, current.cycled);
    } on InventoryException {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    }
  }

  String _pathLabelFor(InventoryTreeEntry entry, List<InventoryTreeEntry> all) {
    if (entry.depth == 0) return AppStrings.rootLocation;
    final index = all.indexWhere((e) => e.node.id == entry.node.id);
    if (index <= 0) return AppStrings.rootLocation;
    final parts = <String>[];
    var depth = entry.depth;
    for (var i = index - 1; i >= 0 && depth > 0; i--) {
      final candidate = all[i];
      if (candidate.depth == depth - 1) {
        parts.insert(0, inventoryDisplayName(candidate.node.name));
        depth = candidate.depth;
      }
    }
    return parts.isEmpty ? AppStrings.rootLocation : parts.join(' → ');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final roots = controller.roots;
        if (roots == null) {
          if (controller.rootError) {
            return TreeEmptyMessage(
              message: AppStrings.inventoryReadError,
              action: TextButton(
                onPressed: controller.loadRoots,
                child: const Text(AppStrings.retry),
              ),
            );
          }
          if (!controller.loadingRoots) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final current = widget.controller;
              if (current.roots == null &&
                  !current.loadingRoots &&
                  !current.rootError) {
                current.loadRoots();
              }
            });
          }
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: AppStrings.inventoryLoading,
            ),
          );
        }
        // Hold the spinner until locations expand settles — avoids flashing
        // Inventaire alone then progressive open then delayed center.
        if (!controller.isInitialLocationsExpandDone) {
          return const Center(
            child: CircularProgressIndicator(
              semanticsLabel: AppStrings.inventoryLoading,
            ),
          );
        }
        if (controller.rootError && roots.isEmpty) {
          return TreeEmptyMessage(
            message: AppStrings.inventoryReadError,
            action: TextButton(
              onPressed: controller.loadRoots,
              child: const Text(AppStrings.retry),
            ),
          );
        }
        if (roots.isEmpty) {
          return TreeEmptyMessage(
            message: AppStrings.emptyMessageForSpace(controller.space),
            action: widget.onAddRoot == null
                ? null
                : FilledButton.icon(
                    onPressed: widget.onAddRoot,
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.addRootLocation),
                  ),
          );
        }

        final entries = controller.visibleEntries;
        final containerIds = [
          for (final entry in entries)
            if (entry.node.type.canContain) entry.node.id,
        ];
        controller.ensureSubtreeTotals(containerIds);
        controller.ensureDirectChildCounts(containerIds);
        final appearance = AppearanceScope.colorsOf(context);
        String? quickAfterId;
        var quickDepth = 0;
        final quickParentId = _quickParentId;
        final quickAnchorId = _quickAnchorId;
        final quickType = _quickType;
        if (quickParentId != null &&
            quickAnchorId != null &&
            controller.isExpanded(quickParentId)) {
          final anchorIndex = entries.indexWhere(
            (entry) => entry.node.id == quickAnchorId,
          );
          if (anchorIndex >= 0) {
            final anchor = entries[anchorIndex];
            // Sibling field: same depth as target. When the target is
            // open, place the field after its visible subtree.
            quickDepth = anchor.depth;
            var visualIndex = anchorIndex;
            for (var i = anchorIndex + 1; i < entries.length; i++) {
              if (entries[i].depth <= anchor.depth) break;
              visualIndex = i;
            }
            quickAfterId = entries[visualIndex].node.id;
          }
        }
        final runs = _condenseEntries(entries, quickAfterId: quickAfterId);
        final slotDepths = [
          for (final run in runs) entries[run.start].depth,
        ];
        final slotLastIds = [
          for (final run in runs) entries[run.end - 1].node.id,
        ];
        final quickSlot =
            quickAfterId == null ? -1 : slotLastIds.indexOf(quickAfterId);
        final zoneSpans = TreeZoneLayout.computeEntries(
          entries: [
            for (final run in runs)
              TreeZoneLayoutEntry(
                zoneNode: entries[run.end - 1].node,
                depth: entries[run.start].depth,
                nestBoost: run.length - 1,
              ),
          ],
          roleFor: (node) => chromaticRoleFor(
            node: node,
            isActionLeaf: false,
            directChildren: controller.cachedChildren(node.id),
          ),
        );
        final dragging = _dragging;
        final showRootDrop =
            dragging != null && dragging.type.canBeRoot && !_moving;

        return Column(
          children: [
            if (controller.rootError)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Expanded(child: Text(AppStrings.inventoryReadError)),
                    TextButton(
                      onPressed: controller.loadRoots,
                      child: const Text(AppStrings.retry),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                  const padding = EdgeInsets.fromLTRB(8, 8, 8, 88);
                  final imeBottom = MediaQuery.viewInsetsOf(context).bottom;
                  final viewportWithInsets = constraints.maxHeight + imeBottom;
                  if (imeBottom == 0) {
                    final resting = _restingTreeViewport;
                    if (resting == null) {
                      _restingTreeViewport = constraints.maxHeight;
                    } else if (constraints.maxHeight >= resting - 1) {
                      // Same or larger resting frame (rotation / bars).
                      _restingTreeViewport = constraints.maxHeight;
                    }
                    // Shrinking while ime==0: keep resting (resize-consumed IME).
                  } else {
                    _restingTreeViewport = math.max(
                      _restingTreeViewport ?? viewportWithInsets,
                      viewportWithInsets,
                    );
                  }
                  if (imeBottom != _lastImeBottom) {
                    final previous = _lastImeBottom;
                    _lastImeBottom = imeBottom;
                    if (_quickOpen && imeBottom > previous) {
                      _ensureQuickFieldVisible();
                    }
                  }
                  // Also when body shrank with ime==0 during quick edit.
                  final stableViewport =
                      _restingTreeViewport ?? constraints.maxHeight;
                  final shrunkNow =
                      constraints.maxHeight + 1 < stableViewport;
                  if (_quickOpen && shrunkNow && !_treeViewportShrunk) {
                    _treeViewportShrunk = true;
                    _ensureQuickFieldVisible();
                  } else if (!shrunkNow) {
                    _treeViewportShrunk = false;
                  }
                  // Same geometry as a real sibling row (elbow + stems).
                  final quickGuide = quickSlot < 0
                      ? null
                      : _guideForDepth(
                          quickDepth,
                          slotDepths.sublist(quickSlot + 1),
                        );
                  Widget buildEntryRow(int index) {
                        final entry = entries[runs[index].start];
                        final followingDepths = _followingDepthsForSlot(
                          slotDepths: slotDepths,
                          index: index,
                          quickSlot: quickSlot,
                          quickDepth: quickDepth,
                        );
                        final guide = _guideForDepth(
                          entry.depth,
                          followingDepths,
                        );
                        final swipeable = _swipeEnabled(entry.node);
                        if (_quickRenameId == entry.node.id) {
                          // Rename replaces the row in place (same geometry).
                          return _QuickAddRow(
                            key: _quickKey,
                            depth: entry.depth,
                            guide: guide,
                            type: entry.node.type,
                            space: controller.space,
                            rename: true,
                            manualIconKey: entry.node.iconKey,
                            priceColumnWidth: MediaQuery.textScalerOf(context)
                                .scale(_priceColumnWidth),
                            controller: _quickName,
                            focusNode: _quickFocus,
                            saving: _quickSaving,
                            cents: 0,
                            onCentsChanged: (_) {},
                            onSubmit: () => unawaited(_submitQuickAdd()),
                            onClose: _closeQuickAdd,
                          );
                        }
                        return _TreeItem(
                          key: _rowKeyFor(entry.node.id),
                          entry: entry,
                          guide: guide,
                          pathLabel: _pathLabelFor(entry, entries),
                          controller: controller,
                          infoOpen: _infoOpen(entry.node.id),
                          dragging: dragging,
                          hoverTargetId: _hoverTargetId,
                          hoverKind: _hoverKind,
                          enabled: !_moving,
                          allowDrag: _ix.canStartDrag(nodeAllowsDrag: true),
                          onAddChild: widget.onAddChild == null
                              ? null
                              : (node) {
                                  _closeInfo(keepRowId: node.id);
                                  _closeSwipe();
                                  widget.onAddChild!(node);
                                },
                          onRowPress: (held) => _onRowPress(entry.node, held),
                          swipeOffset: _swipeNodeId == entry.node.id
                              ? _swipeOffset
                              : 0,
                          onSwipePointerDown: swipeable
                              ? () => _onSwipePointerDown(entry.node)
                              : null,
                          onSwipePointerUp:
                              swipeable ? _onSwipePointerUp : null,
                          onSwipeStart: swipeable
                              ? () => _onSwipeDragStart(entry.node)
                              : null,
                          onSwipeUpdate: swipeable
                              ? (dx) => _onSwipeDragUpdate(entry.node, dx)
                              : null,
                          onSwipeEnd: swipeable
                              ? () => _onSwipeDragEnd(entry.node)
                              : null,
                          onSwipeRename: swipeable
                              ? () => _openQuickRename(entry.node)
                              : null,
                          onSwipeDelete: swipeable
                              ? () => unawaited(_deleteFromSwipe(entry.node))
                              : null,
                          onSwipeObjective:
                              swipeable && _swipeHasWithdraw(entry.node)
                                  ? (objective) => unawaited(
                                        _setSwipeObjective(
                                          entry.node,
                                          objective,
                                        ),
                                      )
                                  : null,
                          onSwipeCreateAction:
                              swipeable &&
                                      _swipeHasWithdraw(entry.node) &&
                                      widget.onCreateAction != null
                                  ? () {
                                      _ix.closeSwipe();
                                      widget.onCreateAction!(entry.node);
                                    }
                                  : null,
                          onSwipeAnalysis:
                              swipeable &&
                                      _swipeHasWithdraw(entry.node) &&
                                      widget.onOpenAnalysis != null
                                  ? () {
                                      _ix.closeSwipe();
                                      widget.onOpenAnalysis!(entry.node);
                                    }
                                  : null,
                          onSwipeWithdraw:
                              swipeable && _swipeHasWithdraw(entry.node)
                                  ? () => unawaited(
                                        _withdrawFromSwipe(entry.node),
                                      )
                                  : null,
                          onSwipeAcquire:
                              swipeable && _swipeHasPurchase(entry.node)
                                  ? (destination) => unawaited(
                                        _acquireFromSwipe(
                                          entry.node,
                                          destination,
                                        ),
                                      )
                                  : null,
                          onSwipeReminder: swipeable &&
                                  _reminderEligible(entry.node)
                              ? () {
                                  _closeSwipe();
                                  if (_quickDraft) {
                                    unawaited(_revealAndFocusQuickField());
                                    return;
                                  }
                                  if (_quickOpen) _closeQuickAdd();
                                  _ix.openReminderEditor(entry.node.id);
                                  setState(() {});
                                }
                              : null,
                          reminderEditing: _ix.reminderTargetId ==
                                  entry.node.id &&
                              !_ix.reminderTargetIsAction,
                          onReminderClose: () {
                            _ix.closeReminderEditor();
                            setState(() {});
                          },
                          onReminderChanged: () =>
                              unawaited(_reloadReminders()),
                          // V4-05-C6: never surface node reminders in Stock/À acheter
                          // (legacy rows may remain in SQLite, unschedulable).
                          nodeReminder: _reminderEligible(entry.node)
                              ? _remindersByNodeId[entry.node.id]
                              : null,
                          reminderEffective: false,
                          onReminderTrailingTap: null,
                          valuationEditing: _valuationNodeId == entry.node.id,
                          valuationCents: _valuationCents,
                          valuationIsSentimental: _valuationIsSentimental,
                          valuationSaving: _valuationSaving,
                          onValuationTap: _valuationEditable(entry.node)
                              ? () => _openValuation(entry.node)
                              : null,
                          onValuationChanged: (cents) =>
                              setState(() => _valuationCents = cents),
                          onValuationConfirm: () =>
                              unawaited(_confirmValuation()),
                          onValuationCancel: _closeValuation,
                          onCycleSentimental: _valuationEditable(entry.node) &&
                                  entry.node.valuation is SentimentalValuation
                              ? () => unawaited(
                                    _cycleSentimentalValuation(entry.node),
                                  )
                              : null,
                          onCycleStockLevel: entry.node.isStockProduct
                              ? () => unawaited(_cycleStockLevel(entry.node))
                              : null,
                          onEdit: () => unawaited(_openEdit(entry.node)),
                          onDragStarted: _onDragStarted,
                          onDragUpdate: _onDragUpdate,
                          onDragEnded: _clearDragUi,
                          onHover: (target, kind) => _setHoverTarget(
                            target,
                            root: false,
                            kind: kind,
                          ),
                          onHoverLeave: _onHoverLeave,
                          onAccept: (dragged, target, kind) {
                            unawaited(
                              _applyOrganizeDrop(
                                dragged: dragged,
                                target: target,
                                kind: kind,
                              ),
                            );
                          },
                        );
                  }

                  Widget buildPathRow(int index, TreePathRun run) {
                    final nodes = [
                      for (var k = run.start; k < run.end; k++)
                        entries[k].node,
                    ];
                    return KeyedSubtree(
                      key: _rowKeyFor(
                        'path-${nodes.map((n) => n.id).join('.')}',
                      ),
                      child: TreePathRow(
                        nodes: nodes,
                        depth: slotDepths[index],
                        guide: _guideForDepth(
                          slotDepths[index],
                          _followingDepthsForSlot(
                            slotDepths: slotDepths,
                            index: index,
                            quickSlot: quickSlot,
                            quickDepth: quickDepth,
                          ),
                        ),
                        childCountFor: controller.directChildCount,
                        directChildrenFor: controller.cachedChildren,
                        onSegmentTap: _revealPathNode,
                        wrapSegment: _pathSegmentDropTarget,
                      ),
                    );
                  }

                  // Scroll lock while drag is armed / swipe active. Inflated
                  // touchSlop must NOT wrap row swipes (ARCH-04-C3): it lived on
                  // this MediaQuery and forced HorizontalDrag to wait ~56 px,
                  // so slow finger swipes lost to LongPressDraggable.
                  final lockScroll =
                      dragging != null || _pressArmed || _rowSwipeActive;
                  final priceColW = MediaQuery.textScalerOf(context)
                      .scale(_priceColumnWidth);
                  return ChromaticMasterFill(
                    master: appearance.surface(SurfaceZone.master),
                    light: appearance.lightConvergence,
                    priceColumnWidth: priceColW,
                    trailingContentInset: padding.right,
                    child: Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerDown: (_) => _armPressForDrag(),
                      onPointerUp: (_) {
                        if (_dragging == null) _disarmPressForDrag();
                      },
                      onPointerCancel: (_) {
                        if (_dragging == null) _disarmPressForDrag();
                      },
                      child: KeyedSubtree(
                        key: _listKey,
                        child: NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification is UserScrollNotification &&
                                notification.direction !=
                                    ScrollDirection.idle) {
                              if (_ix.infoOpen) {
                                _closeInfo();
                              }
                              if (_swipeNodeId != null) {
                                _closeSwipe();
                              }
                            } else if (_swipeNodeId != null &&
                                notification is ScrollUpdateNotification &&
                                (notification.scrollDelta ?? 0).abs() > 0.5) {
                              _closeSwipe();
                            }
                            return false;
                          },
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            physics: lockScroll
                                ? const NeverScrollableScrollPhysics()
                                : const ClampingScrollPhysics(),
                            padding: padding,
                            // Adaptive center: minHeight = viewport + Center
                            // ⇒ short trees centered, long trees scroll from top,
                            // scroll extent has no fake top spacer (V3-06-H).
                            child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: math.max(
                                    0.0,
                                    stableViewport - padding.vertical,
                                  ),
                                ),
                                // Initial center once. Later child-height
                                // changes keep that top so a short tree does
                                // not jump.
                                child: TreeEmptySpaceTap(
                                  rowsKey: _rowsKey,
                                  onTapEmpty: clearTransientUi,
                                  child: TreeRestingAlign(
                                    allowRecenter: !_holdTreeAnchor,
                                    child: TreeZoneSurfaceBody(
                                      key: _rowsKey,
                                      rowCount: runs.length,
                                      spans: zoneSpans,
                                      colors: appearance,
                                      priceColumnWidth: priceColW,
                                      rowBuilder: (index) {
                                        final run = runs[index];
                                        if (run.isPath) {
                                          return buildPathRow(index, run);
                                        }
                                        final row = buildEntryRow(index);
                                        if (index != quickSlot) return row;
                                        // Quick sibling stays inside the
                                        // measured entry so zone height
                                        // includes it.
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            row,
                                            _QuickAddRow(
                                              key: _quickKey,
                                              depth: quickDepth,
                                              guide: quickGuide ??
                                                  _guideForDepth(
                                                    quickDepth,
                                                    const [],
                                                  ),
                                              type:
                                                  quickType ?? NodeType.item,
                                              space: controller.space,
                                              priceColumnWidth:
                                                  MediaQuery.textScalerOf(
                                                          context)
                                                      .scale(_priceColumnWidth),
                                              controller: _quickName,
                                              focusNode: _quickFocus,
                                              saving: _quickSaving,
                                              cents: _quickCents,
                                              onCentsChanged: (cents) {
                                                setState(
                                                  () => _quickCents = cents,
                                                );
                                              },
                                              onSubmit: () =>
                                                  unawaited(_submitQuickAdd()),
                                              onClose: _closeQuickAdd,
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  );
                    },
                  ),
                  if (showRootDrop)
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 8,
                      child: _RootDropTarget(
                        highlighted: _hoverRoot,
                        enabled: !_moving,
                        onWillAccept: () {
                          _setHoverTarget(null, root: true);
                          return true;
                        },
                        onLeave: () {
                          if (_hoverRoot) {
                            setState(() => _hoverRoot = false);
                          }
                        },
                        onAccept: (dragged) =>
                            unawaited(_commitMove(dragged, null)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RootDropTarget extends StatelessWidget {
  const _RootDropTarget({
    required this.highlighted,
    required this.enabled,
    required this.onWillAccept,
    required this.onLeave,
    required this.onAccept,
  });

  final bool highlighted;
  final bool enabled;
  final bool Function() onWillAccept;
  final VoidCallback onLeave;
  final ValueChanged<InventoryNode> onAccept;

  @override
  Widget build(BuildContext context) {
    return DragTarget<InventoryNode>(
      onWillAcceptWithDetails: enabled
          ? (details) {
              if (!details.data.type.canBeRoot) return false;
              return onWillAccept();
            }
          : null,
      onLeave: (_) => onLeave(),
      onAcceptWithDetails: enabled
          ? (details) => onAccept(details.data)
          : null,
      builder: (context, candidate, rejected) {
        final active = highlighted || candidate.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: active ? InventoryColors.mintSoft : InventoryColors.chipFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? InventoryColors.mintDeep : InventoryColors.outline,
              width: active ? 2 : 1,
            ),
          ),
          child: Text(
            AppStrings.dropToRoot,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: InventoryColors.strong,
            ),
          ),
        );
      },
    );
  }
}

class _TreeItem extends StatefulWidget {
  const _TreeItem({
    super.key,
    required this.entry,
    required this.guide,
    required this.pathLabel,
    required this.controller,
    required this.infoOpen,
    required this.dragging,
    required this.hoverTargetId,
    required this.hoverKind,
    required this.enabled,
    this.allowDrag = true,
    required this.onRowPress,
    this.swipeOffset = 0,
    this.onSwipePointerDown,
    this.onSwipePointerUp,
    this.onSwipeStart,
    this.onSwipeUpdate,
    this.onSwipeEnd,
    this.onSwipeRename,
    this.onSwipeObjective,
    this.onSwipeCreateAction,
    this.onSwipeAnalysis,
    this.onSwipeWithdraw,
    this.onSwipeDelete,
    this.onSwipeAcquire,
    this.onSwipeReminder,
    this.reminderEditing = false,
    this.onReminderClose,
    this.onReminderChanged,
    this.nodeReminder,
    this.reminderEffective = false,
    this.onReminderTrailingTap,
    this.valuationEditing = false,
    this.valuationCents = 0,
    this.valuationIsSentimental = false,
    this.valuationSaving = false,
    this.onValuationTap,
    this.onValuationChanged,
    this.onValuationConfirm,
    this.onValuationCancel,
    this.onCycleSentimental,
    this.onCycleStockLevel,
    this.onEdit,
    required this.onDragStarted,
    required this.onDragUpdate,
    required this.onDragEnded,
    required this.onHover,
    required this.onHoverLeave,
    required this.onAccept,
    this.onAddChild,
  });

  final InventoryTreeEntry entry;
  final _HierarchyGuideData guide;
  final String pathLabel;
  final InventoryTreeController controller;
  final bool infoOpen;
  final InventoryNode? dragging;
  final String? hoverTargetId;
  final OrganizeDropKind? hoverKind;
  final bool enabled;
  /// False while a non-empty create draft must be preserved (blocks long-press).
  final bool allowDrag;
  final ValueChanged<Duration> onRowPress;
  final double swipeOffset;
  final VoidCallback? onSwipePointerDown;
  final VoidCallback? onSwipePointerUp;
  final VoidCallback? onSwipeStart;
  final ValueChanged<double>? onSwipeUpdate;
  final VoidCallback? onSwipeEnd;
  final VoidCallback? onSwipeRename;
  final ValueChanged<ItemObjective>? onSwipeObjective;
  final VoidCallback? onSwipeCreateAction;
  final VoidCallback? onSwipeAnalysis;
  final VoidCallback? onSwipeWithdraw;
  final VoidCallback? onSwipeDelete;
  final ValueChanged<InventorySpace>? onSwipeAcquire;
  final VoidCallback? onSwipeReminder;
  final bool reminderEditing;
  final VoidCallback? onReminderClose;
  final VoidCallback? onReminderChanged;
  final InventoryReminder? nodeReminder;
  final bool reminderEffective;
  final VoidCallback? onReminderTrailingTap;
  final bool valuationEditing;
  final int valuationCents;
  final bool valuationIsSentimental;
  final bool valuationSaving;
  final VoidCallback? onValuationTap;
  final ValueChanged<int>? onValuationChanged;
  final VoidCallback? onValuationConfirm;
  final VoidCallback? onValuationCancel;
  /// Resting ♥ tap: persist next rating (Stock-style cycle).
  final VoidCallback? onCycleSentimental;
  final VoidCallback? onCycleStockLevel;
  final VoidCallback? onEdit;
  final ValueChanged<InventoryNode> onDragStarted;
  final GestureDragUpdateCallback onDragUpdate;
  final VoidCallback onDragEnded;
  final void Function(InventoryNode target, OrganizeDropKind kind) onHover;
  final ValueChanged<String> onHoverLeave;
  final void Function(
    InventoryNode dragged,
    InventoryNode target,
    OrganizeDropKind kind,
  ) onAccept;
  final ValueChanged<InventoryNode>? onAddChild;

  @override
  State<_TreeItem> createState() => _TreeItemState();
}

class _TreeItemState extends State<_TreeItem> {
  final _rowKey = GlobalKey();
  DateTime? _pressStartedAt;
  int? _pressPointer;
  Offset? _pressOrigin;
  var _mediumHoldFired = false;
  Timer? _mediumTimer;

  void _clearMediumTimer() {
    _mediumTimer?.cancel();
    _mediumTimer = null;
  }

  @override
  void dispose() {
    _clearMediumTimer();
    super.dispose();
  }

  double _verticalRatio(Offset global) {
    final box = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.height <= 0) return 0.5;
    final local = box.globalToLocal(global);
    return (local.dy / box.size.height).clamp(0.0, 1.0);
  }

  OrganizeDropKind _resolve(InventoryNode dragged, Offset global) =>
      widget.controller.resolveOrganizeDrop(
        dragged: dragged,
        target: widget.entry.node,
        verticalRatio: _verticalRatio(global),
      );

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final controller = widget.controller;
    final dragging = widget.dragging;
    final hoverTargetId = widget.hoverTargetId;
    final hoverKind = widget.hoverKind;
    final enabled = widget.enabled;
    final onRowPress = widget.onRowPress;
    final swipeOffset = widget.swipeOffset;
    final onSwipePointerDown = widget.onSwipePointerDown;
    final onSwipePointerUp = widget.onSwipePointerUp;
    final onSwipeStart = widget.onSwipeStart;
    final onSwipeUpdate = widget.onSwipeUpdate;
    final onSwipeEnd = widget.onSwipeEnd;
    final onSwipeRename = widget.onSwipeRename;
    final onSwipeObjective = widget.onSwipeObjective;
    final onSwipeCreateAction = widget.onSwipeCreateAction;
    final onSwipeAnalysis = widget.onSwipeAnalysis;
    final onSwipeWithdraw = widget.onSwipeWithdraw;
    final onSwipeDelete = widget.onSwipeDelete;
    final onSwipeAcquire = widget.onSwipeAcquire;
    final onSwipeReminder = widget.onSwipeReminder;
    final reminderEditing = widget.reminderEditing;
    final nodeReminder = widget.nodeReminder;
    final reminderEffective = widget.reminderEffective;
    final onReminderTrailingTap = widget.onReminderTrailingTap;
    final valuationEditing = widget.valuationEditing;
    final valuationIsSentimental = widget.valuationIsSentimental;
    final onValuationTap = widget.onValuationTap;
    final onCycleSentimental = widget.onCycleSentimental;
    final onCycleStockLevel = widget.onCycleStockLevel;
    final onEdit = widget.onEdit;
    final onDragStarted = widget.onDragStarted;
    final onDragUpdate = widget.onDragUpdate;
    final onDragEnded = widget.onDragEnded;
    final onHover = widget.onHover;
    final onHoverLeave = widget.onHoverLeave;
    final onAccept = widget.onAccept;
    final onAddChild = widget.onAddChild;
    final infoOpen = widget.infoOpen;
    final node = entry.node;
    final depth = entry.depth;
    final guide = widget.guide;
    final expanded = controller.isExpanded(node.id);
    final loading = expanded && controller.isLoadingChildren(node.id);
    final error = expanded && controller.hasChildError(node.id);
    final indent = _indentForDepth(depth);
    final childCount = controller.directChildCount(node.id);
    final price = inventoryListPrice(node);
    final sentimentalRating = node.valuation is SentimentalValuation
        ? (node.valuation! as SentimentalValuation).rating
        : null;
    final branchTotal = node.type.canContain
        ? inventorySubtreeTotalLabel(
            controller.subtreeFinancialTotal(node.id),
          )
        : '';
    // Title carries direct-child count; subtree $ stays on the info sub-line.
    final isLocation = node.type == NodeType.location;
    final showStructureOnInfo = node.type.canContain;
    final structureSubtreeTotal =
        showStructureOnInfo && branchTotal.isNotEmpty ? branchTotal : null;
    final titleChildCount =
        node.type.canContain && childCount != null ? childCount : null;
    // Goods / À acheter: × N on main line from stored quantity (not Stock level).
    final quantity = node.quantity ?? 1;
    final showQuantityOnLine =
        node.type.isItem && !node.isStockProduct && quantity > 1;
    final locationPad = isLocation
        ? TreeHierarchy.locationVerticalPadding(expanded: expanded)
        : TreeHierarchy.contentVerticalPadding;
    const titleFont = TreeHierarchy.titleFontSize;
    final isDragSource = dragging?.id == node.id;
    final activeKind =
        hoverTargetId == node.id ? hoverKind : null;
    final nestHighlight = activeKind == OrganizeDropKind.nest;
    final insertBefore = activeKind == OrganizeDropKind.reorderBefore;
    final insertAfter = activeKind == OrganizeDropKind.reorderAfter;

    final textScaler = MediaQuery.textScalerOf(context);
    final priceColumnWidth = textScaler.scale(_priceColumnWidth);
    const actionColumnWidth = _actionColumnWidth;
    final appearance = AppearanceScope.colorsOf(context);
    final directChildren = controller.cachedChildren(node.id);
    final titleColor = inventoryTitleColorForNode(
      node,
      appearance: appearance,
      directChildren: directChildren,
    );
    final guideAccent = treeGuideAccentForTitle(
      inventoryLegacyTitleColorForNode(node),
    );

    final dragChild = Material(
      color: nestHighlight ? InventoryColors.mintSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: Semantics(
        container: true,
        label: [
          inventoryDisplayName(node.name),
          if (titleChildCount != null) AppStrings.contentCount(titleChildCount),
          if (node.awaitingConfirmation) AppStrings.unconfirmedNode,
        ].join(' '),
        expanded: node.type.canContain ? expanded : null,
        // Exclude child Text/Icon labels so Android does not merge a multi-line
        // content-desc that OEMs may surface as a long-press popup (ARCH-04-C3).
        excludeSemantics: true,
        // Listener (not TapGestureRecognizer): Biens subtree-total rebuilds
        // used to cancel GestureDetector taps mid-sequence (V3-06-J).
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: enabled && dragging == null
              ? (event) {
                  _pressPointer = event.pointer;
                  _pressOrigin = event.position;
                  _pressStartedAt = DateTime.now();
                  _mediumHoldFired = false;
                  _clearMediumTimer();
                  // Open info at medium threshold during hold (C7) — before OEM
                  // long-press accessibility bubbles compete with consultation.
                  _mediumTimer = Timer(_gestureMediumPress, () {
                    if (!mounted ||
                        _pressPointer == null ||
                        _pressStartedAt == null ||
                        _mediumHoldFired) {
                      return;
                    }
                    _mediumHoldFired = true;
                    onRowPress(_gestureMediumPress);
                  });
                }
              : null,
          onPointerMove: enabled && dragging == null
              ? (event) {
                  if (event.pointer != _pressPointer || _pressOrigin == null) {
                    return;
                  }
                  // Same slop as scroll and long-press. A tighter cutoff dropped
                  // real finger taps before any other gesture could claim them.
                  if ((event.position - _pressOrigin!).distance > _dragTouchSlop) {
                    _pressStartedAt = null;
                    _clearMediumTimer();
                  }
                }
              : null,
          onPointerUp: enabled && dragging == null
              ? (event) {
                  if (event.pointer != _pressPointer) return;
                  final started = _pressStartedAt;
                  final mediumHoldFired = _mediumHoldFired;
                  _clearMediumTimer();
                  _pressPointer = null;
                  _pressOrigin = null;
                  _pressStartedAt = null;
                  _mediumHoldFired = false;
                  if (mediumHoldFired || started == null) return;
                  final held = DateTime.now().difference(started);
                  // Long-press belongs to LongPressDraggable — not info/triple.
                  if (held >= _gestureLongPress) return;
                  onRowPress(held);
                }
              : null,
          onPointerCancel: (event) {
            if (event.pointer != _pressPointer) return;
            _clearMediumTimer();
            _pressPointer = null;
            _pressOrigin = null;
            _pressStartedAt = null;
            _mediumHoldFired = false;
          },
          child: Padding(
            // Horizontal only: vertical pad lives on the text so the hierarchy
            // gutter can paint edge-to-edge and keep stems continuous.
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // §3.8 / ACT-07: constant-left slot, then shared gutter.
                  TreeUnconsultedIndicator(
                    visible: node.awaitingSheetConsultation,
                  ),
                  TreeHierarchyGutter(
                    depth: depth,
                    guide: guide,
                    attachmentColor: guideAccent,
                    icon: InventoryNodeLeading(
                      node: node,
                      color: titleColor,
                      directChildren: directChildren,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: locationPad),
                      // Title, icon and (N) stay when a branch opens, in the
                      // four spaces (ARB-06, D09-02).
                      child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: inventoryDisplayName(node.name),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontStyle:
                                              inventoryTitleFontStyle(node),
                                          fontSize: titleFont,
                                          color: titleColor,
                                        ),
                                      ),
                                      if (titleChildCount != null)
                                        TextSpan(
                                          text:
                                              ' ${AppStrings.contentCount(titleChildCount)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: titleFont,
                                            color: titleColor,
                                          ),
                                        ),
                                      if (showQuantityOnLine)
                                        TextSpan(
                                          text:
                                              ' ${AppStrings.quantity(quantity)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: titleFont,
                                            color: titleColor,
                                          ),
                                        ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (error)
                                  Text(
                                    AppStrings.branchReadError,
                                    style: TextStyle(
                                      color: InventoryColors.alert,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
                  if (loading)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: AppStrings.branchLoading,
                        ),
                      ),
                    )
                  else if (error)
                    GestureDetector(
                      onTap: () => controller.retryChildren(node.id),
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(Icons.refresh, size: 22),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // No floating drag chrome: a titled/icon Material overlay read as an info
    // bubble on sustained press (ARCH-04-C3). Source-row fade + drop targets
    // remain via childWhenDragging / DragTarget.
    const feedback = SizedBox.shrink();

    // Screen-wide grid: Zone A (indented, flex) | Zone B (price) | Zone C (+).
    // Indent must not shift B/C — amounts share one X axis at every depth.
    final showLevel = node.isStockProduct && onCycleStockLevel != null;
    final showAdd = node.type.canContain && onAddChild != null;
    final level = node.stockLevel ?? StockLevel.full;

    // Overlay insert marks (no layout height) — prevents list jump on hover.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
        Builder(
          builder: (_) {
            final nesting = nestHighlight;
            final canDrag = enabled &&
                widget.allowDrag &&
                !SystemLocations.isProtectedId(node.id);
            // Elevated touchSlop only around drag: ScrollView must not win the
            // arena before long-press. Kept off TreeSwipeRow (ARCH-04-C3).
            final gestureSettings = MediaQuery.gestureSettingsOf(context);
            final draggable = MediaQuery(
              data: MediaQuery.of(context).copyWith(
                gestureSettings: DeviceGestureSettings(
                  touchSlop: math.max(
                    _dragTouchSlop,
                    gestureSettings.touchSlop ?? kTouchSlop,
                  ),
                ),
              ),
              child: LongPressDraggable<InventoryNode>(
                data: node,
                delay: _gestureLongPress,
                maxSimultaneousDrags: canDrag ? 1 : 0,
                hapticFeedbackOnStart: true,
                rootOverlay: true,
                dragAnchorStrategy: pointerDragAnchorStrategy,
                onDragStarted: () => onDragStarted(node),
                onDragUpdate: onDragUpdate,
                onDragEnd: (_) => onDragEnded(),
                onDraggableCanceled: (_, _) => onDragEnded(),
                feedback: feedback,
                childWhenDragging: Opacity(opacity: 0.35, child: dragChild),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: nesting ? InventoryColors.mintSoft : null,
                    borderRadius: BorderRadius.circular(10),
                    border: nesting
                        ? Border.all(
                            color: InventoryColors.mintDeep,
                            width: 2,
                          )
                        : null,
                  ),
                  child: isDragSource
                      ? Opacity(opacity: 0.85, child: dragChild)
                      : dragChild,
                ),
              ),
            );

            return DragTarget<InventoryNode>(
              onWillAcceptWithDetails: (details) {
                if (!enabled) return false;
                final kind = _resolve(details.data, details.offset);
                if (kind != OrganizeDropKind.none) onHover(node, kind);
                return kind != OrganizeDropKind.none;
              },
              onMove: (details) {
                if (!enabled) return;
                final kind = _resolve(details.data, details.offset);
                if (kind == OrganizeDropKind.none) {
                  onHoverLeave(node.id);
                  return;
                }
                onHover(node, kind);
              },
              onLeave: (_) => onHoverLeave(node.id),
              onAcceptWithDetails: enabled
                  ? (details) {
                      final kind = _resolve(details.data, details.offset);
                      if (kind != OrganizeDropKind.none) {
                        onAccept(details.data, node, kind);
                      }
                    }
                  : null,
              builder: (context, _, _) {
                final row = Row(
                  key: _rowKey,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: draggable),
                    if (nodeReminder != null && !valuationEditing)
                      SizedBox(
                        width: TreeHierarchy.reminderColumnWidth,
                        child: ReminderFrequencyTrailing(
                          intervalDays: nodeReminder.intervalDays,
                          effective: reminderEffective,
                          onPressed: enabled && dragging == null
                              ? onReminderTrailingTap
                              : null,
                        ),
                      ),
                    // D09-15: place ✓ inside Row bounds so Flutter hit-testing
                    // receives taps across its full touch target; Zone B + C
                    // keep fixed width so the value never jumps.
                    if (valuationEditing)
                      SizedBox(
                        width: actionColumnWidth,
                        height: TreeHierarchy.minRowHeight,
                        child: _ValuationEditButton(
                          tooltip: AppStrings.save,
                          icon: Icons.check,
                          color: InventoryColors.mintDeep,
                          onPressed: widget.valuationSaving
                              ? null
                              : widget.onValuationConfirm,
                        ),
                      ),
                    SizedBox(
                      width: priceColumnWidth + actionColumnWidth,
                      height: TreeHierarchy.minRowHeight,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 0,
                            width: priceColumnWidth,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: valuationEditing
                                  ? SizedBox(
                                      height: TreeHierarchy.rouletteHeight,
                                      width: priceColumnWidth,
                                      child: valuationIsSentimental
                                          ? GestureDetector(
                                              behavior:
                                                  HitTestBehavior.opaque,
                                              onTap: widget.valuationSaving
                                                  ? null
                                                  : () {
                                                      final next =
                                                          SentimentalValuation(
                                                        widget.valuationCents
                                                            .clamp(1, 5),
                                                      ).cycled.rating;
                                                      widget
                                                          .onValuationChanged
                                                          ?.call(next);
                                                    },
                                              child: Center(
                                                child:
                                                    SentimentalHeartIndicator(
                                                  rating: widget
                                                      .valuationCents
                                                      .clamp(1, 5),
                                                  size: _heartGlyphSize,
                                                ),
                                              ),
                                            )
                                          : InventoryCompactRoulette(
                                              itemCount:
                                                  financialMaxStepIndex + 1,
                                              selectedIndex: (widget
                                                          .valuationCents ~/
                                                      financialStepCents)
                                                  .clamp(
                                                    0,
                                                    financialMaxStepIndex,
                                                  ),
                                              enabled:
                                                  !widget.valuationSaving,
                                              showChrome: false,
                                              viewportHeight:
                                                  TreeHierarchy.rouletteHeight,
                                              itemExtent: _QuickAddRow
                                                  ._rouletteItemExtent,
                                              semanticsLabel:
                                                  AppStrings.financialMode,
                                              semanticsValue:
                                                  AppStrings.listPrice(
                                                widget.valuationCents,
                                              ),
                                              labelForIndex: (index) =>
                                                  AppStrings.listPrice(
                                                index * financialStepCents,
                                              ),
                                              onSelectedIndexChanged:
                                                  (index) => widget
                                                      .onValuationChanged
                                                      ?.call(
                                                        index *
                                                            financialStepCents,
                                                      ),
                                            ),
                                    )
                                  : showLevel
                                  ? _ValuationValuePress(
                                      enabled:
                                          enabled && dragging == null,
                                      onTap: onCycleStockLevel,
                                      semanticsLabel: level.label,
                                      child: Text(
                                        level.label,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: TreeHierarchy
                                              .characteristicFontSize,
                                          color: InventoryColors.strong,
                                        ),
                                      ),
                                    )
                                  : sentimentalRating != null
                                  ? _ValuationValuePress(
                                      enabled:
                                          enabled && dragging == null,
                                      onTap: onCycleSentimental,
                                      onMediumHold: onValuationTap,
                                      semanticsLabel:
                                          AppStrings.sentimentalRating(
                                        sentimentalRating,
                                      ),
                                      child: ExcludeSemantics(
                                        child: SentimentalHeartIndicator(
                                          rating: sentimentalRating,
                                          size: _heartGlyphSize,
                                        ),
                                      ),
                                    )
                                  : price.isNotEmpty
                                  ? _ValuationValuePress(
                                      enabled: enabled &&
                                          dragging == null &&
                                          onValuationTap != null,
                                      onTap: onValuationTap,
                                      onMediumHold: onValuationTap,
                                      semanticsLabel: price,
                                      child: Text(
                                        price,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: TreeHierarchy
                                              .characteristicFontSize,
                                          color:
                                              InventoryColors.strong,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                          Positioned(
                            left: priceColumnWidth,
                            width: actionColumnWidth,
                            top: 0,
                            bottom: 0,
                            child: valuationEditing
                                ? _ValuationEditButton(
                                    tooltip: AppStrings.cancel,
                                    icon: Icons.close,
                                    color: InventoryColors.accent,
                                    onPressed: widget.valuationSaving
                                        ? null
                                        : widget.onValuationCancel,
                                  )
                                : showAdd
                                ? Center(
                                    child: TreeTrailingButton(
                                      semanticsLabel: AppStrings.add,
                                      onPressed:
                                          enabled && dragging == null
                                          ? () => onAddChild(node)
                                          : null,
                                      child: const TreeStrokePlusIcon(),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                if (onSwipeStart == null ||
                    onSwipeUpdate == null ||
                    onSwipeEnd == null ||
                    onSwipeRename == null ||
                    onSwipeDelete == null) {
                  return row;
                }
                // LTR panel: Renommer, [Retirer], Supprimer, [Rappel].
                final leading = <TreeSwipeAction>[
                  TreeSwipeAction(
                    semanticsLabel: AppStrings.rename,
                    icon: Icons.edit_outlined,
                    onPressed: onSwipeRename,
                  ),
                  if (onSwipeWithdraw != null)
                    TreeSwipeAction(
                      semanticsLabel: AppStrings.withdrawFromInventory,
                      icon: Icons.logout,
                      onPressed: onSwipeWithdraw,
                    ),
                  TreeSwipeAction(
                    semanticsLabel: AppStrings.delete,
                    icon: Icons.delete_outline,
                    onPressed: onSwipeDelete,
                  ),
                  if (onSwipeReminder != null)
                    TreeSwipeAction(
                      semanticsLabel: AppStrings.reminderAction,
                      icon: Icons.notifications_outlined,
                      onPressed: onSwipeReminder,
                    ),
                ];
                // RTL panel: objectives (goods items) or acquisition toward
                // Biens / Stock (needs).
                final trailing = <TreeSwipeAction>[
                  if (onSwipeObjective != null) ...[
                    for (final (objective, label, icon) in [
                      (
                        ItemObjective.sell,
                        AppStrings.objectiveSell,
                        Icons.sell_outlined,
                      ),
                      (
                        ItemObjective.donate,
                        AppStrings.objectiveDonate,
                        Icons.volunteer_activism_outlined,
                      ),
                      (
                        ItemObjective.repair,
                        AppStrings.objectiveRepair,
                        Icons.build_outlined,
                      ),
                    ])
                      TreeSwipeAction(
                        semanticsLabel: label,
                        icon: icon,
                        selected: node.objective == objective,
                        onPressed: () => onSwipeObjective(objective),
                      ),
                    if (onSwipeCreateAction != null)
                      TreeSwipeAction(
                        semanticsLabel: AppStrings.createAction,
                        icon: Icons.flag_outlined,
                        onPressed: onSwipeCreateAction,
                      ),
                    // Same icon as the Analyse navigation destination.
                    if (onSwipeAnalysis != null)
                      TreeSwipeAction(
                        semanticsLabel: AppStrings.analysisCommand,
                        icon: Icons.insights_outlined,
                        onPressed: onSwipeAnalysis,
                      ),
                  ],
                  if (onSwipeAcquire != null) ...[
                    // Same icons as the Biens / Stock navigation destinations.
                    TreeSwipeAction(
                      semanticsLabel: AppStrings.acquireToGoods,
                      icon: Icons.home_outlined,
                      onPressed: () => onSwipeAcquire(InventorySpace.goods),
                    ),
                    TreeSwipeAction(
                      semanticsLabel: AppStrings.acquireToStock,
                      icon: Icons.inventory_2_outlined,
                      onPressed: () => onSwipeAcquire(InventorySpace.stock),
                    ),
                  ],
                ];
                return TreeSwipeRow(
                  offset: swipeOffset,
                  enabled: enabled && dragging == null,
                  leading: leading,
                  trailing: trailing,
                  onPointerDown: onSwipePointerDown,
                  onPointerUp: onSwipePointerUp,
                  onSwipeStart: onSwipeStart,
                  onSwipeUpdate: onSwipeUpdate,
                  onSwipeEnd: onSwipeEnd,
                  child: row,
                );
              },
            );
          },
        ),
        if (infoOpen || reminderEditing)
          Padding(
            // Same horizontal inset as the main row; leading = one hierarchy step.
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const TreeUnconsultedIndicator(visible: false),
                  SizedBox(
                    width: _secondaryLeadingWidth(depth),
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: TreeHierarchyGuidePainter(
                          guide: guide.asPassThrough,
                          connectorEndX: _branchConnectorEndX(depth),
                          iconRadius: InventoryNodeLeading.size / 2,
                          attachmentColor: treeGuideAccentForTitle(
                            inventoryLegacyTitleColorForNode(node),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: reminderEditing
                        ? ReminderConfigPanel(
                            engine: controller.engine,
                            nodeId: node.id,
                            onClose: widget.onReminderClose ?? () {},
                            onChanged: widget.onReminderChanged ?? () {},
                          )
                        : InventoryInlineSheet(
                            node: node,
                            onEdit: onEdit,
                            showEditButton: false,
                            engine: controller.engine,
                            subtreeTotalLabel: structureSubtreeTotal,
                            loadHasDocuments:
                                node.space == InventorySpace.goods &&
                                        node.type.isItem
                                    ? () => controller.nodeHasDocuments(node.id)
                                    : null,
                            loadHasAcquisition:
                                node.space == InventorySpace.goods &&
                                        node.type.isItem
                                    ? () => controller.hasAcquisitionInfo(node.id)
                                    : null,
                          ),
                  ),
                  // Reminder editor owns its trailing confirmations (same
                  // TreeTrailingButton chrome as valuation); keep price/edit
                  // columns only for consultation.
                  if (!reminderEditing) SizedBox(width: priceColumnWidth),
                  if (!reminderEditing)
                    SizedBox(
                      width: actionColumnWidth,
                      height: TreeHierarchy.secondaryRowHeight,
                      child: onEdit == null
                          ? null
                          : Center(
                              child: TreeTrailingButton(
                                semanticsLabel: AppStrings.edit,
                                onPressed: onEdit,
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: InventoryColors.accent,
                                ),
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ),
          ],
        ),
        if (insertBefore)
          Positioned(
            top: -1.5,
            left: indent + InventoryNodeLeading.size / 2 + 4,
            right: priceColumnWidth + actionColumnWidth + 8,
            child: const _InsertIndicatorLine(),
          ),
        if (insertAfter)
          Positioned(
            bottom: infoOpen ? 34 - 1.5 : -1.5,
            left: indent + InventoryNodeLeading.size / 2 + 4,
            right: priceColumnWidth + actionColumnWidth + 8,
            child: const _InsertIndicatorLine(),
          ),
      ],
    );
  }
}

/// Zero-layout insert mark (overlaid; does not shift row Y).
class _InsertIndicatorLine extends StatelessWidget {
  const _InsertIndicatorLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        color: InventoryColors.mintDeep,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}


/// Compact check / cancel control for inline valuation edit (`✓ Valeur ×`).
class _ValuationEditButton extends StatelessWidget {
  const _ValuationEditButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  /// Accessible name only (no visual [Tooltip] — V3-ARCH-04-C1).
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tooltip,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: TreeHierarchy.actionColumnWidth,
          height: TreeHierarchy.minRowHeight,
          child: Center(
            child: Icon(
              icon,
              size: TreeHierarchy.characteristicIconSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

/// Zone B press: short tap vs medium hold, isolated from the row-body Listener.
///
/// Reuses [TreeRowPressDetector] so medium-press on $ / ♥ opens valuation edit
/// without triggering the row info sub-line.
class _ValuationValuePress extends StatelessWidget {
  const _ValuationValuePress({
    required this.enabled,
    required this.child,
    required this.semanticsLabel,
    this.onTap,
    this.onMediumHold,
  });

  final bool enabled;
  final Widget child;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final VoidCallback? onMediumHold;

  @override
  Widget build(BuildContext context) {
    final canTap = enabled && onTap != null;
    final canHold = enabled && onMediumHold != null;
    Widget content = SizedBox(
      width: TreeHierarchy.priceColumnWidth,
      height: TreeHierarchy.minRowHeight,
      child: Center(child: child),
    );
    if (canTap || canHold) {
      content = TreeRowPressDetector(
        onPress: (_) {
          onTap?.call();
        },
        onMediumHold: canHold ? onMediumHold : null,
        child: content,
      );
    }
    return Semantics(
      label: semanticsLabel,
      button: true,
      enabled: canTap || canHold,
      excludeSemantics: true,
      child: content,
    );
  }
}

/// Native sibling row for single-shot quick create (same geometry as tree rows).
class _QuickAddRow extends StatelessWidget {
  const _QuickAddRow({
    super.key,
    required this.depth,
    required this.guide,
    required this.type,
    required this.space,
    required this.priceColumnWidth,
    required this.controller,
    required this.focusNode,
    required this.saving,
    required this.cents,
    required this.onCentsChanged,
    required this.onSubmit,
    required this.onClose,
    this.rename = false,
    this.manualIconKey,
  });

  final int depth;
  final _HierarchyGuideData guide;
  final NodeType type;
  final InventorySpace space;
  /// Rename mode: same field, no financial roulette.
  final bool rename;
  final String? manualIconKey;
  final double priceColumnWidth;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool saving;
  final int cents;
  final ValueChanged<int> onCentsChanged;
  final VoidCallback onSubmit;
  final VoidCallback onClose;

  static const _rouletteHeight = TreeHierarchy.rouletteHeight;
  static const _rouletteItemExtent = 20.0;

  bool get _showFinancialRoulette =>
      !rename && space == InventorySpace.goods && type.isItem;

  @override
  Widget build(BuildContext context) {
    final priceScaled = priceColumnWidth;
    final appearance = AppearanceScope.colorsOf(context);
    final titleColor = inventoryTitleColor(
      type,
      space: space,
      appearance: appearance,
    );
    final legacyColor = inventoryLegacyTitleColor(type, space: space);
    return TreeQuickEntryRow(
      depth: depth,
      guide: guide,
      titleColor: titleColor,
      attachmentColor: treeGuideAccentForTitle(legacyColor),
      hintText: AppStrings.nodeName,
      controller: controller,
      focusNode: focusNode,
      saving: saving,
      onSubmit: onSubmit,
      onClose: onClose,
      icon: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return InventoryGlyph.forName(
            name: controller.text,
            type: type,
            manualKey: manualIconKey,
            size: InventoryNodeLeading.size,
            color: titleColor,
          );
        },
      ),
      slotWidth: priceScaled,
      // Fixed height: stretch+ListWheel under IntrinsicHeight stalled
      // layout when the quick field opened in Biens (V3-STAB-01-C2).
      slot: _showFinancialRoulette
          ? Center(
              child: SizedBox(
                height: _rouletteHeight,
                width: double.infinity,
                child: InventoryCompactRoulette(
                  itemCount: financialMaxStepIndex + 1,
                  selectedIndex: (cents ~/ financialStepCents)
                      .clamp(0, financialMaxStepIndex),
                  enabled: !saving,
                  showChrome: false,
                  viewportHeight: _rouletteHeight,
                  itemExtent: _rouletteItemExtent,
                  semanticsLabel: AppStrings.financialMode,
                  semanticsValue: AppStrings.listPrice(cents),
                  labelForIndex: (index) =>
                      AppStrings.listPrice(index * financialStepCents),
                  onSelectedIndexChanged: (index) =>
                      onCentsChanged(index * financialStepCents),
                ),
              ),
            )
          : null,
    );
  }
}
