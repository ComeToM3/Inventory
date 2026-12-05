import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../core/domain/inventory_exception.dart';
import '../core/domain/inventory_models.dart';
import '../core/domain/inventory_name.dart';
import '../core/domain/permanent_roots.dart';
import '../core/domain/stock_quantity.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'inventory_compact_roulette.dart';
import 'inventory_creation_screen.dart';
import 'inventory_inline_sheet.dart';
import 'inventory_messages.dart';
import 'inventory_node_leading.dart';
import 'inventory_tree_controller.dart';
import 'inventory_ui.dart';
import 'inventory_valuation_field.dart'
    show financialMaxStepIndex, financialStepCents;
import 'purchase_acquire_screen.dart';
import 'tree/tree.dart';

/// Compact hierarchy indent: siblings share an axis; children sit slightly right.
/// Must keep each child icon to the right of its parent icon center.
const _indentPerLevel = 22.0;
const _maxVisualIndent = 66.0;
const _iconTextGap = 8.0;
const _hierarchyStrokeWidth = 1.0;
const _branchToIconGap = 1.0;
/// Perceptible but sober branch color (stronger than surface outline).
const _hierarchyStrokeColor = Color(0xFF8A9695);
/// Zone B — financial / heart / stock level (centered axis).
const _priceColumnWidth = 56.0;
/// Zone C — `+` add / edit pencil (centered axis, 40 dp touch).
const _actionColumnWidth = 40.0;
/// Heart glyph size in the valuation column (stroke thickened in painter).
const _heartGlyphSize = 20.0;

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

int _leadingSwipeCount(InventoryNode node) =>
    TreeGesturePolicy.leadingSwipeCount(node);

int _trailingSwipeCount(InventoryNode node) =>
    TreeGesturePolicy.trailingSwipeCount(node);

bool _valuationEditable(InventoryNode node) =>
    TreeGesturePolicy.valuationEditable(node);

double _indentForDepth(int depth) =>
    (depth * _indentPerLevel).clamp(0.0, _maxVisualIndent);

double _hierarchyWidthForDepth(int depth) =>
    _indentForDepth(depth) + InventoryNodeLeading.size + _iconTextGap;

/// Secondary info leading: one hierarchy step (parent→child), not icon+gap.
double _secondaryLeadingWidth(int depth) {
  final step = _indentForDepth(depth) + _indentPerLevel;
  final paintNeed = _iconCenterX(depth) + _hierarchyStrokeWidth;
  return math.max(step, paintNeed);
}

/// Horizontal axis of the leading icon for a node rendered at [depth].
double _iconCenterX(int depth) =>
    _indentForDepth(depth) + (InventoryNodeLeading.size / 2);

/// Stop the elbow just before the child icon edge.
double _branchConnectorEndX(int depth) =>
    math.max(0.0, _indentForDepth(depth) - _branchToIconGap);

class _HierarchyGuideData {
  const _HierarchyGuideData({
    required this.depth,
    required this.continuesBelow,
    required this.drawDescentStem,
    this.passThrough = false,
  });

  final int depth;
  final List<bool> continuesBelow;
  /// True when this row has at least one visible descendant under it.
  final bool drawDescentStem;
  /// Secondary / spacer strip: vertical stems only, no elbow.
  final bool passThrough;

  _HierarchyGuideData get asPassThrough => _HierarchyGuideData(
        depth: depth,
        continuesBelow: continuesBelow,
        drawDescentStem: drawDescentStem,
        passThrough: true,
      );
}

_HierarchyGuideData _guideForDepth(
  int depth,
  int? nextDepth, {
  bool drawDescentStem = false,
}) {
  return _HierarchyGuideData(
    depth: depth,
    continuesBelow: [
      for (var level = 0; level < depth; level++)
        nextDepth != null && nextDepth > level,
    ],
    drawDescentStem: drawDescentStem,
  );
}

class InventoryTreeScreen extends StatefulWidget {
  const InventoryTreeScreen({
    super.key,
    required this.controller,
    this.onAddRoot,
    this.onAddChild,
    this.onEditNode,
    this.goodsController,
    this.stockController,
  });

  final InventoryTreeController controller;
  final VoidCallback? onAddRoot;
  final ValueChanged<InventoryNode>? onAddChild;

  /// When set, edit is handled by the parent (keeps bottom navigation visible).
  final ValueChanged<InventoryNode>? onEditNode;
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
  /// Drag payload (node object); session id lives in [_ix].
  InventoryNode? _dragging;
  String? _hoverTargetId;
  OrganizeDropKind? _hoverKind;
  var _hoverRoot = false;
  Timer? _expandTimer;
  Timer? _scrollTimer;
  Timer? _pressArmTimer;
  int _scrollDirection = 0;
  final _rowKeys = <String, GlobalKey>{};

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
  bool get _valuationSaving => _ix.valuationSaving;
  set _valuationSaving(bool v) => _ix.setValuationSaving(v);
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

  bool get _quickDraft => _ix.quickOpen && _ix.draftNonEmpty;

  /// Child-height changes must not recenter a short tree (V3-STAB-01).
  /// Keyboard resize keeps [_restingTreeViewport], so the slot stays put too.
  bool get _holdTreeAnchor => _ix.holdTreeAnchor(
        treeViewportShrunk: _treeViewportShrunk,
      );

  bool _infoOpen(String id) => _ix.infoOpenFor(id);

  @override
  void initState() {
    super.initState();
    _ix.addListener(_onInteractionChanged);
    _quickName.addListener(_syncDraftFromField);
  }

  void _onInteractionChanged() {
    if (mounted) setState(() {});
  }

  void _syncDraftFromField() {
    _ix.syncDraftFromText(_quickName.text);
  }

  GlobalKey _rowKeyFor(String id) =>
      _rowKeys.putIfAbsent(id, GlobalKey.new);

  double? _rowYInList(String nodeId) {
    final listBox = _listKey.currentContext?.findRenderObject() as RenderBox?;
    final rowBox =
        _rowKeys[nodeId]?.currentContext?.findRenderObject() as RenderBox?;
    if (listBox == null || rowBox == null || !rowBox.hasSize) return null;
    return rowBox.localToGlobal(Offset.zero, ancestor: listBox).dy;
  }

  void _correctRowY(String nodeId, double yBefore) {
    if (!_scrollController.hasClients) return;
    final yAfter = _rowYInList(nodeId);
    if (yAfter == null) return;
    final delta = yAfter - yBefore;
    if (delta.abs() < 0.5) return;
    final pos = _scrollController.position;
    final target = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    if ((target - pos.pixels).abs() < 0.5) return;
    pos.jumpTo(target);
  }

  /// Keeps the main row at the same list-local Y across expand/collapse layout.
  Future<void> _runKeepingRowY(
    String nodeId,
    Future<void> Function() action,
  ) async {
    final yBefore = _rowYInList(nodeId);
    await action();
    if (!mounted || yBefore == null) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _correctRowY(nodeId, yBefore);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _correctRowY(nodeId, yBefore);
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

  /// Closes info / swipe; closes empty quick-add only (never wipe typed text).
  void clearTransientUi() {
    if (!mounted) return;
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
    final closeQuick = _ix.quickRenameOpen ||
        (_ix.quickCreateOpen && !_ix.draftNonEmpty);
    if (closeQuick) {
      _quickFocus.unfocus();
      _quickName.clear();
    }
    _ix.resetTapSequence();
    _ix.onDragStarted(node.id);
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
    final closeQuick = _ix.quickRenameOpen ||
        (_ix.quickCreateOpen && !_ix.draftNonEmpty);
    if (closeQuick) {
      _quickFocus.unfocus();
      _quickName.clear();
    }
    _ix.resetTapSequence();
    _ix.beginSwipe(node.id);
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
    return showDialog<WithdrawalReason>(
      context: context,
      builder: (context) {
        WithdrawalReason? selected;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(AppStrings.chooseWithdrawalReason),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final reason in WithdrawalReason.values)
                    ListTile(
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
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(AppStrings.cancel),
                ),
                FilledButton(
                  onPressed: selected == null
                      ? null
                      : () => Navigator.pop(context, selected),
                  child: const Text(AppStrings.continueAction),
                ),
              ],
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.confirmWithdraw),
        content: Text(
          '${AppStrings.withdrawConfirmation}\n\n'
          '« ${inventoryDisplayName(node.name)} » · '
          '${AppStrings.labelForWithdrawalReason(reason)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.withdraw),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.confirmDelete),
        content: Text(
          '${AppStrings.deleteConfirmation}\n\n'
          '« ${inventoryDisplayName(node.name)} »',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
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
          InventoryErrorCode.permanentRootProtected =>
            AppStrings.permanentRootProtected,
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

  /// À acheter swipe: opens the purchase confirmation (edit when the goods /
  /// stock controllers are unavailable).
  Future<void> _acquireFromSwipe(InventoryNode node) async {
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
        ),
      ),
    );
    if (!mounted || ok != true) return;
    clearPhase(node.id);
    showInventoryMessage(context, AppStrings.purchaseSuccess);
  }

  Future<void> _abandonFromSwipe(InventoryNode node) async {
    _closeSwipe();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.abandonNeedConfirmTitle),
        content: const Text(AppStrings.abandonNeedConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.abandonNeed),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await widget.controller.abandonNeed(node.id);
      if (!mounted) return;
      clearPhase(node.id);
      showInventoryMessage(context, AppStrings.abandonSuccess);
    } catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.saveError);
    }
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
    if (PermanentRoots.isPermanentId(node.id) || node.parentId == null) {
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
    // Another creation must not wipe a draft already on screen.
    if (_quickDraft) return;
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
    if (_quickKey.currentContext == null) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_quickOpen) return;
    }
    final context = _quickKey.currentContext;
    final box = context?.findRenderObject() as RenderBox?;
    if (context == null ||
        box == null ||
        !box.hasSize ||
        box.size.height < 1 ||
        box.size.width < 1) {
      _closeQuickAdd();
      return;
    }
    _ensureQuickFieldVisible();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_quickOpen) return;
    if (_quickKey.currentContext == null) {
      _closeQuickAdd();
      return;
    }
    _quickFocus.requestFocus();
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
    _quickName
      ..text = node.name
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: node.name.length,
      );
    _ix.openQuickRename(nodeId: node.id, type: node.type);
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
          InventoryErrorCode.nameTooLong => _quickAddError(error),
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
    _ix.resetTapSequence();
    final valuation = node.valuation;
    _ix.openValuation(
      nodeId: node.id,
      cents: valuation is FinancialValuation ? valuation.unitCents : 0,
    );
  }

  Future<void> _confirmValuation() async {
    final id = _valuationNodeId;
    if (id == null || _valuationSaving) return;
    final current = widget.controller.findCachedNode(id)?.valuation;
    if (current is FinancialValuation && current.unitCents == _valuationCents) {
      _closeValuation();
      return;
    }
    setState(() => _valuationSaving = true);
    var saved = false;
    try {
      await widget.controller.updateItemValuation(
        id,
        FinancialValuation(_valuationCents),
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
        InventoryErrorCode.permanentRootRejectsSimpleItem =>
          AppStrings.permanentRootRejectsSimpleItem,
        _ => AppStrings.creationError,
      };

  Future<void> _toggleChildren(InventoryNode node) async {
    if (_moving || _dragging != null || !node.type.canContain) return;
    // Collapsing the parent would drop the open field and its text.
    if (_quickDraft &&
        _quickParentId == node.id &&
        widget.controller.isExpanded(node.id)) {
      return;
    }
    await _runKeepingRowY(node.id, () async {
      _ix.closeInfo();
      _ix.closeSwipe();
      if (_quickParentId == node.id &&
          widget.controller.isExpanded(node.id)) {
        _quickFocus.unfocus();
        _quickName.clear();
        _ix.closeQuick();
      }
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
      if (_quickDraft) return;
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
    if (PermanentRoots.isPermanentId(node.id)) return;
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
            return _CenteredMessage(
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
          return _CenteredMessage(
            message: AppStrings.inventoryReadError,
            action: TextButton(
              onPressed: controller.loadRoots,
              child: const Text(AppStrings.retry),
            ),
          );
        }
        if (roots.isEmpty) {
          return _CenteredMessage(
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
        controller.ensureSubtreeTotals([
          for (final entry in entries)
            if (entry.node.type.canContain) entry.node.id,
        ]);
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
                  String? quickAfterId;
                  _HierarchyGuideData? quickGuide;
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
                      final nextDepth = visualIndex + 1 < entries.length
                          ? entries[visualIndex + 1].depth
                          : null;
                      // Same geometry as a real sibling row (elbow + stems).
                      quickGuide = _guideForDepth(
                        quickDepth,
                        nextDepth,
                        drawDescentStem:
                            nextDepth != null && nextDepth > quickDepth,
                      );
                    }
                  }
                  final rows = <Widget>[
                    for (var index = 0; index < entries.length; index++) ...[
                      () {
                        final entry = entries[index];
                        final followingDepth = index + 1 < entries.length
                            ? entries[index + 1].depth
                            : null;
                        // Account for the native quick-add sibling between rows.
                        final nextDepth = entry.node.id == quickAfterId
                            ? quickDepth
                            : followingDepth;
                        final guide = _guideForDepth(
                          entry.depth,
                          nextDepth,
                          drawDescentStem: nextDepth != null &&
                              nextDepth > entry.depth,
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
                          onSwipeWithdraw:
                              swipeable && _swipeHasWithdraw(entry.node)
                                  ? () => unawaited(
                                        _withdrawFromSwipe(entry.node),
                                      )
                                  : null,
                          onSwipeAcquire:
                              swipeable && _swipeHasPurchase(entry.node)
                                  ? () => unawaited(
                                        _acquireFromSwipe(entry.node),
                                      )
                                  : null,
                          onSwipeAbandon:
                              swipeable && _swipeHasPurchase(entry.node)
                                  ? () => unawaited(
                                        _abandonFromSwipe(entry.node),
                                      )
                                  : null,
                          valuationEditing: _valuationNodeId == entry.node.id,
                          valuationCents: _valuationCents,
                          valuationSaving: _valuationSaving,
                          // Financial price only; hearts stay display-only.
                          onValuationTap: _valuationEditable(entry.node)
                              ? () => _openValuation(entry.node)
                              : null,
                          onValuationChanged: (cents) =>
                              setState(() => _valuationCents = cents),
                          onValuationConfirm: () =>
                              unawaited(_confirmValuation()),
                          onValuationCancel: _closeValuation,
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
                          onHoverLeave: (targetId) {
                            if (_hoverTargetId == targetId) {
                              _expandTimer?.cancel();
                              setState(() {
                                _hoverTargetId = null;
                                _hoverKind = null;
                              });
                            }
                          },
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
                      }(),
                      if (entries[index].node.id == quickAfterId)
                        _QuickAddRow(
                          key: _quickKey,
                          depth: quickDepth,
                          guide: quickGuide ?? _guideForDepth(quickDepth, null),
                          type: quickType ?? NodeType.item,
                          space: controller.space,
                          priceColumnWidth: MediaQuery.textScalerOf(context)
                              .scale(_priceColumnWidth),
                          controller: _quickName,
                          focusNode: _quickFocus,
                          saving: _quickSaving,
                          cents: _quickCents,
                          onCentsChanged: (cents) {
                            setState(() => _quickCents = cents);
                          },
                          onSubmit: () => unawaited(_submitQuickAdd()),
                          onClose: _closeQuickAdd,
                        ),
                    ],
                  ];
                  // Scroll lock while drag is armed / swipe active. Inflated
                  // touchSlop must NOT wrap row swipes (ARCH-04-C3): it lived on
                  // this MediaQuery and forced HorizontalDrag to wait ~56 px,
                  // so slow finger swipes lost to LongPressDraggable.
                  final lockScroll =
                      dragging != null || _pressArmed || _rowSwipeActive;
                  return Listener(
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
                              // Initial center once. Later child-height changes
                              // keep that top so a short tree does not jump.
                              child: _RestingTreeAlign(
                                allowRecenter: !_holdTreeAnchor,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: rows,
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

/// Centers a short tree on the first layout and when the resting slot
/// changes (rotation). A later change of the child's height keeps the same
/// top, so opening a field, info, or branch does not pull the anchor up.
/// Recentering on a slot change is skipped while an interaction or the
/// keyboard holds the anchor.
class _RestingTreeAlign extends SingleChildRenderObjectWidget {
  const _RestingTreeAlign({
    required this.allowRecenter,
    required super.child,
  });

  final bool allowRecenter;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderRestingTreeAlign(allowRecenter: allowRecenter);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderRestingTreeAlign renderObject,
  ) {
    renderObject.allowRecenter = allowRecenter;
  }
}

class _RenderRestingTreeAlign extends RenderShiftedBox {
  _RenderRestingTreeAlign({required this._allowRecenter}) : super(null);

  bool _allowRecenter;
  double? _childTop;
  double? _slotHeight;

  set allowRecenter(bool value) {
    if (_allowRecenter == value) return;
    _allowRecenter = value;
    markNeedsLayout();
  }

  Size _slotSize(BoxConstraints constraints, Size childSize) {
    final width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : childSize.width;
    final height = math.max(constraints.minHeight, childSize.height);
    return constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(constraints.loosen());
    return _slotSize(constraints, childSize);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      _childTop = null;
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    // At least the resting slot, never an infinite width in a ScrollView.
    size = _slotSize(constraints, child.size);
    final centered = math.max(0.0, (size.height - child.size.height) / 2);
    final slot = constraints.minHeight;
    final slotChanged =
        _slotHeight != null && (slot - _slotHeight!).abs() > 1;
    if (_childTop == null || (slotChanged && _allowRecenter)) {
      _childTop = centered;
    }
    _slotHeight = slot;
    final maxTop = math.max(0.0, size.height - child.size.height);
    final top = _childTop!.clamp(0.0, maxTop);
    _childTop = top;
    final dx = (size.width - child.size.width) / 2;
    (child.parentData! as BoxParentData).offset = Offset(dx, top);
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
          child: const Text(
            AppStrings.dropToRoot,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: InventoryColors.petroleumDark,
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
    this.onSwipeWithdraw,
    this.onSwipeDelete,
    this.onSwipeAcquire,
    this.onSwipeAbandon,
    this.valuationEditing = false,
    this.valuationCents = 0,
    this.valuationSaving = false,
    this.onValuationTap,
    this.onValuationChanged,
    this.onValuationConfirm,
    this.onValuationCancel,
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
  final VoidCallback? onSwipeWithdraw;
  final VoidCallback? onSwipeDelete;
  final VoidCallback? onSwipeAcquire;
  final VoidCallback? onSwipeAbandon;
  final bool valuationEditing;
  final int valuationCents;
  final bool valuationSaving;
  final VoidCallback? onValuationTap;
  final ValueChanged<int>? onValuationChanged;
  final VoidCallback? onValuationConfirm;
  final VoidCallback? onValuationCancel;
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
    final onSwipeWithdraw = widget.onSwipeWithdraw;
    final onSwipeDelete = widget.onSwipeDelete;
    final onSwipeAcquire = widget.onSwipeAcquire;
    final onSwipeAbandon = widget.onSwipeAbandon;
    final valuationEditing = widget.valuationEditing;
    final onValuationTap = widget.onValuationTap;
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
    final pathLabel = widget.pathLabel;
    final node = entry.node;
    final depth = entry.depth;
    final guide = widget.guide;
    final expanded = controller.isExpanded(node.id);
    final loading = expanded && controller.isLoadingChildren(node.id);
    final error = expanded && controller.hasChildError(node.id);
    final indent = _indentForDepth(depth);
    final childCount = controller.loadedChildCount(node.id);
    final price = inventoryListPrice(node);
    final sentimentalRating = node.valuation is SentimentalValuation
        ? (node.valuation! as SentimentalValuation).rating
        : null;
    final branchTotal = node.type.canContain
        ? inventorySubtreeTotalLabel(
            controller.subtreeFinancialTotal(node.id),
          )
        : '';
    // Goods / À acheter: × N on main line from stored quantity (not Stock level).
    final quantity = node.quantity ?? 1;
    final showQuantityOnLine =
        node.type.isItem && !node.isStockProduct && quantity > 1;
    // Branch financial total under containers only (not the detail sub-line).
    final subtitle = error
        ? AppStrings.branchReadError
        : branchTotal.isNotEmpty
        ? branchTotal
        : '';
    final isDragSource = dragging?.id == node.id;
    final activeKind =
        hoverTargetId == node.id ? hoverKind : null;
    final nestHighlight = activeKind == OrganizeDropKind.nest;
    final insertBefore = activeKind == OrganizeDropKind.reorderBefore;
    final insertAfter = activeKind == OrganizeDropKind.reorderAfter;

    final textScaler = MediaQuery.textScalerOf(context);
    final priceColumnWidth = textScaler.scale(_priceColumnWidth);
    const actionColumnWidth = _actionColumnWidth;

    final dragChild = Material(
      color: nestHighlight ? InventoryColors.mintSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: Semantics(
        container: true,
        label: inventoryDisplayName(node.name),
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
                  }
                }
              : null,
          onPointerUp: enabled && dragging == null
              ? (event) {
                  if (event.pointer != _pressPointer) return;
                  final started = _pressStartedAt;
                  _pressPointer = null;
                  _pressOrigin = null;
                  _pressStartedAt = null;
                  if (started == null) return;
                  final held = DateTime.now().difference(started);
                  // Long-press belongs to LongPressDraggable — not info/triple.
                  if (held >= _gestureLongPress) return;
                  onRowPress(held);
                }
              : null,
          onPointerCancel: (event) {
            if (event.pointer != _pressPointer) return;
            _pressPointer = null;
            _pressOrigin = null;
            _pressStartedAt = null;
          },
          child: Padding(
            // Horizontal only: vertical pad lives on the text so the hierarchy
            // gutter can paint edge-to-edge and keep stems continuous.
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: _hierarchyWidthForDepth(depth),
                    // Height is bounded by IntrinsicHeight + stretch (safe expand).
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _HierarchyGuidePainter(
                              guide: guide,
                              connectorEndX: _branchConnectorEndX(depth),
                              iconRadius: InventoryNodeLeading.size / 2,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(left: indent),
                            child: InventoryNodeLeading(node: node),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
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
                                    fontSize: 15,
                                    color: inventoryTitleColor(node.type),
                                  ),
                                ),
                                if (showQuantityOnLine)
                                  TextSpan(
                                    text: ' ${AppStrings.quantity(quantity)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: inventoryTitleColor(node.type),
                                    ),
                                  ),
                                if (childCount != null && node.type.canContain)
                                  TextSpan(
                                    text:
                                        ' ${AppStrings.contentCount(childCount)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                      color: InventoryColors.mutedText,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (error)
                            const Text(
                              AppStrings.branchReadError,
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            )
                          else if (subtitle.isNotEmpty && subtitle != price)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color:
                                    controller.subtreeFinancialTotal(node.id)
                                        is SubtreeFinancialOverflow
                                    ? Colors.redAccent
                                    : InventoryColors.mutedText,
                                fontSize: 12.5,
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
                !PermanentRoots.isPermanentId(node.id);
            // Elevated touchSlop only around drag: ScrollView must not win the
            // arena before long-press. Kept off _TreeSwipeRow (ARCH-04-C3).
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
                    SizedBox(
                      width: priceColumnWidth,
                      child: valuationEditing
                          ? Center(
                              child: SizedBox(
                                height: _QuickAddRow._rouletteHeight,
                                child: InventoryCompactRoulette(
                                  itemCount: financialMaxStepIndex + 1,
                                  selectedIndex:
                                      (widget.valuationCents ~/
                                              financialStepCents)
                                          .clamp(0, financialMaxStepIndex),
                                  enabled: !widget.valuationSaving,
                                  showChrome: false,
                                  viewportHeight: _QuickAddRow._rouletteHeight,
                                  itemExtent: _QuickAddRow._rouletteItemExtent,
                                  semanticsLabel: AppStrings.financialMode,
                                  semanticsValue: AppStrings.listPrice(
                                    widget.valuationCents,
                                  ),
                                  labelForIndex: (index) => AppStrings.listPrice(
                                    index * financialStepCents,
                                  ),
                                  onSelectedIndexChanged: (index) => widget
                                      .onValuationChanged
                                      ?.call(index * financialStepCents),
                                ),
                              ),
                            )
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onValuationTap != null &&
                                      enabled &&
                                      dragging == null &&
                                      !showLevel &&
                                      sentimentalRating == null
                                  ? onValuationTap
                                  : null,
                              child: Center(
                                child: showLevel
                                    ? _TrailingCircleButton(
                                        onPressed: enabled && dragging == null
                                            ? onCycleStockLevel
                                            : null,
                                        child: Text(
                                          level.label,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                            color:
                                                InventoryColors.petroleumDark,
                                          ),
                                        ),
                                      )
                                    : sentimentalRating != null
                                    ? SentimentalHeartIndicator(
                                        rating: sentimentalRating,
                                        size: _heartGlyphSize,
                                      )
                                    : price.isNotEmpty
                                        ? Text(
                                            price,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  InventoryColors.petroleumDark,
                                            ),
                                          )
                                        // shrink: expand() breaks the scroll
                                        // Column (unbounded max height).
                                        : const SizedBox.shrink(),
                              ),
                            ),
                    ),
                    SizedBox(
                      width: actionColumnWidth,
                      child: valuationEditing
                          ? Row(
                              children: [
                                Expanded(
                                  child: _ValuationEditButton(
                                    tooltip: AppStrings.save,
                                    icon: Icons.check,
                                    color: InventoryColors.mintDeep,
                                    onPressed: widget.valuationSaving
                                        ? null
                                        : widget.onValuationConfirm,
                                  ),
                                ),
                                Expanded(
                                  child: _ValuationEditButton(
                                    tooltip: AppStrings.cancel,
                                    icon: Icons.close,
                                    color: InventoryColors.petroleum,
                                    onPressed: widget.valuationSaving
                                        ? null
                                        : widget.onValuationCancel,
                                  ),
                                ),
                              ],
                            )
                          : showAdd
                          ? Center(
                              child: _TrailingCircleButton(
                                // No Tooltip: long-press bubbles competed with
                                // medium-press info (V3-STAB-01-C3 / ARCH-04-C1).
                                // Semantics keep the accessible name without a
                                // visual bubble. Opening the sub-line stays on
                                // the row-body Listener for every type.
                                semanticsLabel: AppStrings.add,
                                onPressed: enabled &&
                                        dragging == null
                                    ? () => onAddChild(node)
                                    : null,
                                child: const _TreeStrokePlusIcon(),
                              ),
                            )
                          : null,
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
                // LTR panel: Renommer, [Retirer], Supprimer.
                final leading = <_SwipeAction>[
                  _SwipeAction(
                    semanticsLabel: AppStrings.rename,
                    icon: Icons.edit_outlined,
                    onPressed: onSwipeRename,
                  ),
                  if (onSwipeWithdraw != null)
                    _SwipeAction(
                      semanticsLabel: AppStrings.withdrawFromInventory,
                      icon: Icons.logout,
                      onPressed: onSwipeWithdraw,
                    ),
                  _SwipeAction(
                    semanticsLabel: AppStrings.deleteNode,
                    icon: Icons.delete_outline,
                    onPressed: onSwipeDelete,
                  ),
                ];
                // RTL panel: objectives (goods items) or Acheter / Abandonner.
                final trailing = <_SwipeAction>[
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
                      (
                        ItemObjective.none,
                        AppStrings.objectiveNone,
                        Icons.block_outlined,
                      ),
                    ])
                      _SwipeAction(
                        semanticsLabel: label,
                        icon: icon,
                        selected: node.objective == objective,
                        onPressed: () => onSwipeObjective(objective),
                      ),
                  ],
                  if (onSwipeAcquire != null)
                    _SwipeAction(
                      semanticsLabel: AppStrings.purchaseAction,
                      icon: Icons.shopping_cart_outlined,
                      onPressed: onSwipeAcquire,
                    ),
                  if (onSwipeAbandon != null)
                    _SwipeAction(
                      semanticsLabel: AppStrings.abandonNeed,
                      icon: Icons.remove_shopping_cart_outlined,
                      onPressed: onSwipeAbandon,
                    ),
                ];
                return _TreeSwipeRow(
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
        if (infoOpen)
          Padding(
            // Same horizontal inset as the main row; leading = one hierarchy step.
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: _secondaryLeadingWidth(depth),
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _HierarchyGuidePainter(
                          guide: guide.asPassThrough,
                          connectorEndX: _branchConnectorEndX(depth),
                          iconRadius: InventoryNodeLeading.size / 2,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InventoryInlineSheet(
                      node: node,
                      pathLabel: pathLabel,
                      onEdit: onEdit,
                      showEditButton: false,
                      loadHasDocuments: node.space == InventorySpace.goods &&
                              node.type.isItem
                          ? () => controller.nodeHasDocuments(node.id)
                          : null,
                    ),
                  ),
                  SizedBox(width: priceColumnWidth),
                  SizedBox(
                    width: actionColumnWidth,
                    height: 34,
                    child: onEdit == null
                        ? null
                        : Center(
                            child: _TrailingCircleButton(
                              semanticsLabel: AppStrings.edit,
                              onPressed: onEdit,
                              child: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: InventoryColors.petroleum,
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

/// Trailing tree control (`+`, Stock level, edit) — no circle chrome.
///
/// No [Tooltip]: long-press bubbles are abandoned for tree controls
/// (V3-ARCH-04-C1). Accessible names use [Semantics] only.
class _TrailingCircleButton extends StatelessWidget {
  const _TrailingCircleButton({
    required this.child,
    this.onPressed,
    this.semanticsLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    Widget button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: _actionColumnWidth,
          height: 40,
          child: Center(child: child),
        ),
      ),
    );
    final label = semanticsLabel;
    if (label != null) {
      button = Semantics(
        label: label,
        button: true,
        enabled: onPressed != null,
        child: button,
      );
    }
    return button;
  }
}

/// Plus mark drawn with stroke weight comparable to financial amounts / heart.
class _TreeStrokePlusIcon extends StatelessWidget {
  const _TreeStrokePlusIcon();

  static const _size = 18.0;
  static const _stroke = 2.2;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: CustomPaint(
        painter: _TreeStrokePlusPainter(
          color: InventoryColors.mintDeep,
          strokeWidth: _stroke,
        ),
      ),
    );
  }
}

class _TreeStrokePlusPainter extends CustomPainter {
  const _TreeStrokePlusPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final arm = size.shortestSide * 0.38;
    canvas.drawLine(Offset(cx - arm, cy), Offset(cx + arm, cy), paint);
    canvas.drawLine(Offset(cx, cy - arm), Offset(cx, cy + arm), paint);
  }

  @override
  bool shouldRepaint(covariant _TreeStrokePlusPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (action case final button?) ...[
              const SizedBox(height: 16),
              button,
            ],
          ],
        );
        if (constraints.maxHeight > 480) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                content,
                const SizedBox(height: 48),
              ],
            ),
          );
        }
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: content,
          ),
        );
      },
    );
  }
}

/// One swipe panel button (accessible label, icon only — no Tooltip).
class _SwipeAction {
  const _SwipeAction({
    required this.semanticsLabel,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String semanticsLabel;
  final IconData icon;
  final VoidCallback onPressed;
  final bool selected;
}

/// Horizontal swipe on a tree row: overlays actions; row geometry stays fixed.
/// Panel width = action count × [_swipeActionSlot]. Swiping never executes.
class _TreeSwipeRow extends StatelessWidget {
  const _TreeSwipeRow({
    required this.offset,
    required this.enabled,
    required this.leading,
    required this.trailing,
    this.onPointerDown,
    this.onPointerUp,
    required this.onSwipeStart,
    required this.onSwipeUpdate,
    required this.onSwipeEnd,
    required this.child,
  });

  final double offset;
  final bool enabled;
  /// Revealed by a left-to-right swipe (offset > 0).
  final List<_SwipeAction> leading;
  /// Revealed by a right-to-left swipe (offset < 0).
  final List<_SwipeAction> trailing;
  final VoidCallback? onPointerDown;
  final VoidCallback? onPointerUp;
  final VoidCallback onSwipeStart;
  final ValueChanged<double> onSwipeUpdate;
  final VoidCallback onSwipeEnd;
  final Widget child;

  Widget _panel({
    required List<_SwipeAction> actions,
    required double visible,
    required bool atLeft,
  }) {
    final extent = actions.length * _swipeActionSlot;
    return Positioned(
      left: atLeft ? 0 : null,
      right: atLeft ? null : 0,
      top: 0,
      bottom: 0,
      width: visible,
      child: ClipRect(
        child: OverflowBox(
          alignment: atLeft ? Alignment.centerLeft : Alignment.centerRight,
          minWidth: extent,
          maxWidth: extent,
          child: SizedBox(
            width: extent,
            child: ColoredBox(
              color: InventoryColors.chipFill,
              child: Row(
                children: [
                  for (final action in actions)
                    _SwipeActionButton(
                      semanticsLabel: action.semanticsLabel,
                      icon: action.icon,
                      selected: action.selected,
                      onPressed: enabled ? action.onPressed : null,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leadingExtent = leading.length * _swipeActionSlot;
    final trailingExtent = trailing.length * _swipeActionSlot;
    final leadingWidth = offset > 0 ? offset.clamp(0.0, leadingExtent) : 0.0;
    final trailingWidth =
        offset < 0 ? (-offset).clamp(0.0, trailingExtent) : 0.0;
    return Listener(
      onPointerDown: enabled ? (_) => onPointerDown?.call() : null,
      onPointerUp: (_) => onPointerUp?.call(),
      onPointerCancel: (_) => onPointerUp?.call(),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: enabled ? (_) => onSwipeStart() : null,
        onHorizontalDragUpdate: enabled
            ? (details) => onSwipeUpdate(details.delta.dx)
            : null,
        onHorizontalDragEnd: enabled ? (_) => onSwipeEnd() : null,
        onHorizontalDragCancel: enabled ? onSwipeEnd : null,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Main row stays put (hierarchy, icon, title, columns).
            ColoredBox(
              color: InventoryColors.surface,
              child: child,
            ),
            if (leadingWidth > 0)
              _panel(actions: leading, visible: leadingWidth, atLeft: true),
            if (trailingWidth > 0)
              _panel(actions: trailing, visible: trailingWidth, atLeft: false),
          ],
        ),
      ),
    );
  }
}

/// Compact check / cancel control for the inline valuation edit (action column).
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
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 40,
          child: Center(child: Icon(icon, size: 18, color: color)),
        ),
      ),
    );
  }
}

class _SwipeActionButton extends StatelessWidget {
  const _SwipeActionButton({
    required this.semanticsLabel,
    required this.icon,
    required this.onPressed,
    this.selected = false,
  });

  final String semanticsLabel;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _swipeActionSlot,
      child: Semantics(
        label: semanticsLabel,
        button: true,
        enabled: onPressed != null,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Center(
            child: Icon(
              icon,
              size: 20,
              color: selected
                  ? InventoryColors.mintDeep
                  : InventoryColors.petroleum,
            ),
          ),
        ),
      ),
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

  static const _rouletteHeight = 34.0;
  static const _rouletteItemExtent = 17.0;

  bool get _showFinancialRoulette =>
      !rename && space == InventorySpace.goods && type.isItem;

  @override
  Widget build(BuildContext context) {
    final indent = _indentForDepth(depth);
    final priceScaled = priceColumnWidth;
    return Padding(
      // Match ordinary rows so branch axes stay continuous.
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _hierarchyWidthForDepth(depth),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _HierarchyGuidePainter(
                        guide: guide,
                        connectorEndX: _branchConnectorEndX(depth),
                        iconRadius: InventoryNodeLeading.size / 2,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: indent),
                      child: ListenableBuilder(
                        listenable: controller,
                        builder: (context, _) {
                          return Icon(
                            inventoryIconForName(
                              name: controller.text,
                              type: type,
                              manualKey: manualIconKey,
                            ),
                            size: InventoryNodeLeading.size,
                            color: InventoryColors.petroleum,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    inputDecorationTheme: const InputDecorationTheme(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: !saving,
                    textInputAction: TextInputAction.done,
                    maxLength: InventoryName.maxLength,
                    cursorColor: inventoryTitleColor(type),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      height: 1.2,
                      color: inventoryTitleColor(type),
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      isCollapsed: true,
                      hintText: AppStrings.nodeName,
                      hintStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.2,
                        color: inventoryTitleColor(type).withValues(alpha: 0.35),
                      ),
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                    // Override default next-focus so Suivant cannot chain submits.
                    onEditingComplete: () {},
                    onSubmitted: (_) => onSubmit(),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: priceScaled,
              // Stretch fills the row height: tactile zone = whole price cell
              // (not a centered 34 dp island). Visual type style unchanged.
              // Fixed height: stretch+ListWheel under IntrinsicHeight stalled
              // layout when the quick field opened in Biens (V3-STAB-01-C2).
              child: _showFinancialRoulette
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
            ),
            SizedBox(
              width: _actionColumnWidth,
              child: Center(
                child: _TrailingCircleButton(
                  semanticsLabel: AppStrings.finishEntry,
                  onPressed: saving ? null : onClose,
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: InventoryColors.petroleum,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HierarchyGuidePainter extends CustomPainter {
  const _HierarchyGuidePainter({
    required this.guide,
    required this.connectorEndX,
    required this.iconRadius,
  });

  final _HierarchyGuideData guide;
  final double connectorEndX;
  final double iconRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0) return;
    final centerY = size.height / 2;
    final paint = Paint()
      ..color = _hierarchyStrokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _hierarchyStrokeWidth
      ..strokeCap = StrokeCap.square
      ..isAntiAlias = true;

    if (guide.passThrough) {
      // Keep ancestor / descent stems unbroken across secondary info strips.
      for (var level = 0; level < guide.depth; level++) {
        if (guide.continuesBelow[level]) {
          final x = _iconCenterX(level);
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
      }
      if (guide.drawDescentStem) {
        final x = _iconCenterX(guide.depth);
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      return;
    }

    for (var level = 0; level < guide.depth; level++) {
      // Align vertical stems on the parent icon axis at that depth.
      final x = _iconCenterX(level);
      final continues = guide.continuesBelow[level];
      if (level < guide.depth - 1) {
        if (continues) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        continue;
      }
      // Elbow parent → this icon: vertical from row top to icon axis, then
      // horizontal to the child icon edge. Continue down only for later siblings.
      canvas.drawLine(Offset(x, 0), Offset(x, centerY), paint);
      if (continues) {
        canvas.drawLine(Offset(x, centerY), Offset(x, size.height), paint);
      }
      if (connectorEndX > x) {
        canvas.drawLine(
          Offset(x, centerY),
          Offset(connectorEndX, centerY),
          paint,
        );
      }
    }

    // Descent from this row's own icon bottom to the next visible child.
    if (guide.drawDescentStem) {
      final x = _iconCenterX(guide.depth);
      final startY = (centerY + iconRadius).clamp(0.0, size.height);
      if (startY < size.height) {
        canvas.drawLine(Offset(x, startY), Offset(x, size.height), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HierarchyGuidePainter oldDelegate) {
    return oldDelegate.guide.depth != guide.depth ||
        oldDelegate.guide.drawDescentStem != guide.drawDescentStem ||
        oldDelegate.guide.passThrough != guide.passThrough ||
        oldDelegate.connectorEndX != connectorEndX ||
        oldDelegate.iconRadius != iconRadius ||
        !_sameBoolList(
          oldDelegate.guide.continuesBelow,
          guide.continuesBelow,
        );
  }
}

bool _sameBoolList(List<bool> a, List<bool> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) return false;
  }
  return true;
}
