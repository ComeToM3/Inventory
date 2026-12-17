import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/inventory_name.dart';
import '../../core/domain/reminder_models.dart';
import '../appearance/appearance_scope.dart';
import '../appearance/chromatic_harmony.dart';
import '../appearance/tree_zone_surface.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_inline_sheet.dart';
import '../inventory_messages.dart';
import '../inventory_node_leading.dart';
import '../inventory_ui.dart';
import '../reminders/reminder_interval_edit_trailing.dart';
import '../tree/tree.dart';
import 'action_consultation_body.dart';
import 'actions_tree_controller.dart';

/// Actions projection — shared tree shell + Action specializations (V4-03-C4).
class ActionsTreeScreen extends StatefulWidget {
  const ActionsTreeScreen({
    super.key,
    required this.controller,
    this.onOpenFullEdit,
  });

  final ActionsTreeController controller;

  /// Sub-line pencil / enrichment → full edit sheet.
  final void Function(InventoryAction action, InventoryNode? target)?
      onOpenFullEdit;

  @override
  State<ActionsTreeScreen> createState() => ActionsTreeScreenState();
}

class ActionsTreeScreenState extends State<ActionsTreeScreen> {
  final _renameController = TextEditingController();
  final _renameFocus = FocusNode();
  final _scrollController = ScrollController();
  final _ix = TreeInteractionCoordinator();
  final _listKey = GlobalKey();
  var _reminderEditDays = ReminderDefaults.initialIntervalDays;
  var _reminderEditInitialDays = ReminderDefaults.initialIntervalDays;
  final _rowKeys = <String, GlobalKey>{};
  late final _rowAnchor = TreeRowYAnchor(
    scrollController: _scrollController,
    listKey: _listKey,
    rowKeys: _rowKeys,
  );

  /// Sister quick-create after this action leaf (V4-ACT-06).
  String? _sisterAfterActionId;
  String? _sisterTargetNodeId;

  /// Path segment temporarily shown as a normal branch (V4-08-C2).
  String? _pathRevealId;

  Timer? _pendingNavTimer;
  var _lastImeBottom = 0.0;
  double? _restingTreeViewport;
  var _treeViewportShrunk = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _ix.addListener(_onChanged);
    if (!widget.controller.loading) {
      unawaited(widget.controller.reload());
    }
  }

  @override
  void didUpdateWidget(covariant ActionsTreeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    _pendingNavTimer?.cancel();
    widget.controller.removeListener(_onChanged);
    _ix.removeListener(_onChanged);
    _ix.dispose();
    _scrollController.dispose();
    _renameController.dispose();
    _renameFocus.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  bool get blocksSpaceSwipe => _ix.blocksSpaceSwipe;

  bool get _holdTreeAnchor => _ix.holdTreeAnchor(
        treeViewportShrunk: _treeViewportShrunk,
      );

  GlobalKey _rowKeyFor(String id) => _rowKeys.putIfAbsent(id, GlobalKey.new);

  void clearTransientUi() {
    _pendingNavTimer?.cancel();
    _pendingNavTimer = null;
    _pathRevealId = null;
    final closeQuick = _ix.clearTransientUi();
    if (closeQuick) {
      _sisterAfterActionId = null;
      _sisterTargetNodeId = null;
      _renameController.clear();
    }
    if (mounted) setState(() {});
  }

  void _revealPathNode(InventoryNode node) {
    unawaited(
      _rowAnchor.runKeeping(node.id, () async {
        if (!mounted) return;
        setState(() => _pathRevealId = node.id);
      }),
    );
  }

  void _clearPathRevealUnless(String? keepId) {
    if (_pathRevealId == null) return;
    if (keepId != null && _pathRevealId == keepId) return;
    final anchor = _pathRevealId!;
    unawaited(
      _rowAnchor.runKeeping(anchor, () async {
        if (!mounted) return;
        setState(() => _pathRevealId = null);
      }),
    );
  }

  // Actions refuse organize drag (V4-UX-04): do not arm pressArmed — that
  // flag only exists to lock scroll while a LongPressDraggable can win, and
  // arming it here blocked scrolling without any drag payoff.

  void _cancelPendingNav() {
    _pendingNavTimer?.cancel();
    _pendingNavTimer = null;
    _ix.clearPendingNav();
  }

  void _onBranchMediumHold(InventoryNode node) {
    if (_ix.quickCreateOpen && !_ix.draftNonEmpty) {
      setState(_closeQuick);
    }
    if (_ix.swipeNodeId != null) _ix.closeSwipe();
    unawaited(
      _rowAnchor.runKeeping(node.id, () async {
        _ix.toggleInfo(node.id);
      }),
    );
  }

  Future<void> _onBranchPress(InventoryNode node, Duration held) async {
    if (held >= TreeGesturePolicy.longPress) return;
    if (held >= TreeGesturePolicy.mediumPress) {
      // Medium already handled by onMediumHold when wired; keep for safety.
      if (_ix.quickCreateOpen && !_ix.draftNonEmpty) {
        setState(_closeQuick);
      }
      if (!_ix.infoOpenFor(node.id)) {
        await _rowAnchor.runKeeping(node.id, () async {
          _ix.toggleInfo(node.id);
        });
      }
      return;
    }
    await _onShortTap(node);
  }

  void _onActionMediumHold(InventoryAction action) {
    // Open sub-line at threshold (during hold) — before OEM a11y bubbles (C7).
    _clearPathRevealUnless(null);
    if (_ix.swipeNodeId != null) _ix.closeSwipe();
    if (_ix.quickCreateOpen) _closeQuick();
    unawaited(
      _rowAnchor.runKeeping(action.id, () async {
        _ix.toggleInfo(action.id);
      }),
    );
  }

  Future<void> _onActionPress(InventoryAction action, Duration held) async {
    if (held >= TreeGesturePolicy.longPress) return;
    _clearPathRevealUnless(null);
    if (_ix.swipeNodeId != null) {
      _ix.closeSwipe();
    }
    if (held >= TreeGesturePolicy.mediumPress) {
      // Medium already handled by onMediumHold when wired; keep for safety.
      if (_ix.quickCreateOpen) _closeQuick();
      if (!_ix.infoOpenFor(action.id)) {
        await _rowAnchor.runKeeping(action.id, () async {
          _ix.toggleInfo(action.id);
        });
      }
      return;
    }
    // Short tap — triple sequence for sister create (V4-ACT-06).
    final now = DateTime.now();
    final inTriple = _ix.inTripleSequence(action.id, now);
    _ix.clearInfoUnlessInTripleSequence(
      tappedNodeId: action.id,
      inTripleSequence: inTriple,
    );
    if (!_ix.sameTapTarget(action.id, now)) {
      if (_ix.quickCreateOpen) _closeQuick();
      _ix.beginTapSequence(action.id, now);
      return;
    }
    _ix.incrementTap(now);
    if (_ix.tapCount < 3) return;
    _ix.resetTapSequence();
    await _openSisterQuickCreate(action);
  }

  Future<void> _openSisterQuickCreate(InventoryAction action) async {
    if (_ix.quickSaving) return;
    _ix.closeSwipe();
    _ix.closeInfo();
    _renameController.clear();
    _ix.openQuickCreate(
      parentId: action.targetNodeId,
      type: NodeType.item,
      anchorId: action.id,
      placement: TreeQuickPlacement.afterAnchor,
    );
    setState(() {
      _sisterAfterActionId = action.id;
      _sisterTargetNodeId = action.targetNodeId;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _renameFocus.requestFocus();
    });
  }

  /// LTR reminder slot: activate 7-day reminder (C7). No config panel/dialog.
  Future<void> _activateActionReminder(InventoryAction action) async {
    _ix.closeSwipe();
    final existing = widget.controller.reminderForAction(action.id);
    if (existing != null && existing.enabled) return;
    try {
      await widget.controller.engine.configureActionReminder(
        action.id,
        intervalDays: ReminderDefaults.initialIntervalDays,
        enabled: true,
      );
      await widget.controller.reloadActionsOnly();
      if (mounted) setState(() {});
    } on InventoryException catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    } catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    }
  }

  Future<void> _onShortTap(InventoryNode node) async {
    _clearPathRevealUnless(node.id);
    final now = DateTime.now();
    final inTriple = _ix.inTripleSequence(node.id, now);
    _ix.clearInfoUnlessInTripleSequence(
      tappedNodeId: node.id,
      inTripleSequence: inTriple,
    );
    if (!_ix.sameTapTarget(node.id, now)) {
      _cancelPendingNav();
      if (_ix.quickCreateOpen) _closeQuick();
      _ix.beginTapSequence(node.id, now);
      // Items hosting actions must expand too (not only canContain locations /
      // containers) — otherwise a collapse cannot be undone (C7).
      if (node.type.canContain ||
          widget.controller.hasExpandableContent(node.id)) {
        _ix.setPendingNav(node.id);
        _pendingNavTimer = Timer(TreeGesturePolicy.tripleGap, () {
          if (!mounted) return;
          if (_ix.pendingNavNodeId != node.id) return;
          if (_ix.tapNodeId != node.id || _ix.tapCount != 1) return;
          _ix.resetTapSequence();
          unawaited(
            _rowAnchor.runKeeping(
              node.id,
              () => widget.controller.toggleExpanded(node.id),
            ),
          );
        });
      }
      return;
    }

    _ix.incrementTap(now);
    _cancelPendingNav();
    // V4-ACT-06: no location roulette — third tap resets without create.
    if (_ix.tapCount >= 3) {
      _ix.resetTapSequence();
    }
  }

  /// Contextual navigation from the bell / notification (V4-05) — no métier side effect.
  Future<void> openDetailForAction(String actionId) async {
    clearTransientUi();
    await widget.controller.reload();
    if (!mounted) return;
    InventoryAction? found;
    for (final row in widget.controller.visibleRows) {
      if (row is ActionsLeafRow && row.action.id == actionId) {
        found = row.action;
        break;
      }
    }
    if (found == null) return;
    _ix.closeSwipe();
    if (_ix.quickCreateOpen) _closeQuick();
    _ix.openDetailInfo(actionId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _rowKeys[actionId];
      final ctx = key?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.25,
          duration: const Duration(milliseconds: 220),
        );
      }
    });
  }

  void _closeQuick() {
    _ix.closeQuick();
    _sisterAfterActionId = null;
    _sisterTargetNodeId = null;
    _renameController.clear();
  }

  Future<void> _confirmSisterCreate() async {
    if (!_ix.quickCreateOpen || _ix.quickSaving) return;
    final targetId = _sisterTargetNodeId;
    final title = _renameController.text;
    if (targetId == null) return;
    if (title.trim().isEmpty) {
      showInventoryMessage(context, AppStrings.nameRequired);
      return;
    }
    final target = widget.controller.nodeById(targetId);
    if (target == null) {
      showInventoryMessage(context, AppStrings.actionSaveError);
      return;
    }

    _ix.setQuickSaving(true);
    try {
      await widget.controller.createActionForGoods(
        target,
        title: title,
        awaitingSheetConsultation: true,
      );
      if (!mounted) return;
      setState(_closeQuick);
    } on InventoryException catch (error) {
      if (!mounted) return;
      _ix.setQuickSaving(false);
      showInventoryMessage(context, _createError(error));
    } catch (_) {
      if (!mounted) return;
      _ix.setQuickSaving(false);
      showInventoryMessage(context, AppStrings.actionSaveError);
    }
  }

  String _createError(InventoryException error) => switch (error.code) {
        InventoryErrorCode.emptyName => AppStrings.nameRequired,
        InventoryErrorCode.nameTooLong =>
          AppStrings.nameTooLong(InventoryName.maxLength),
        InventoryErrorCode.invalidActionTarget => AppStrings.actionSaveError,
        _ => AppStrings.actionSaveError,
      };

  void _startReminderIntervalEdit(String actionId, int currentDays) {
    _ix.closeQuick();
    _ix.closeInfo();
    _ix.openReminderEditor(actionId, isAction: true);
    setState(() {
      _reminderEditDays = currentDays;
      _reminderEditInitialDays = currentDays;
    });
  }

  void _cancelReminderIntervalEdit() {
    if (!_ix.reminderEditing) return;
    _ix.closeReminderEditor();
  }

  Future<void> _commitReminderIntervalEdit(String actionId) async {
    final reminder = widget.controller.reminderForAction(actionId);
    final nextDays = _reminderEditDays;
    final initialDays = _reminderEditInitialDays;
    _ix.closeReminderEditor();
    if (reminder == null || nextDays == initialDays) return;
    try {
      await widget.controller.engine.setReminderInterval(reminder.id, nextDays);
      await widget.controller.reloadActionsOnly();
      if (mounted) setState(() {});
    } on InventoryException catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    } catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    }
  }

  Future<void> _commitRename(String actionId) async {
    final title = _renameController.text;
    _ix.closeQuick();
    _renameController.clear();
    try {
      await widget.controller.renameAction(actionId, title);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(context, _renameError(error));
    }
  }

  String _renameError(InventoryException error) => switch (error.code) {
        InventoryErrorCode.emptyName => AppStrings.nameRequired,
        InventoryErrorCode.nameTooLong =>
          AppStrings.nameTooLong(InventoryName.maxLength),
        InventoryErrorCode.actionNotFound => AppStrings.actionUnavailable,
        _ => AppStrings.actionSaveError,
      };

  Future<void> _deleteAction(String actionId) async {
    _ix.closeSwipe();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteActionTitle),
        content: const Text(AppStrings.deleteActionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.controller.deleteAction(actionId);
      if (!mounted) return;
      if (_ix.infoOpenId == actionId) _ix.closeInfo();
      if (_ix.quickRenameId == actionId) {
        _ix.closeQuick();
        _renameController.clear();
      }
    } on InventoryException catch (_) {
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.actionDeleteError);
    }
  }

  void _startQuickRename(InventoryAction action) {
    _ix.closeSwipe();
    _sisterAfterActionId = null;
    _sisterTargetNodeId = null;
    _ix.openQuickRename(nodeId: action.id, type: NodeType.item);
    _renameController.text = action.title;
    _renameController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _renameController.text.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _renameFocus.requestFocus();
    });
  }

  void _openFullEdit(InventoryAction action) {
    _ix.closeSwipe();
    _ix.closeInfo();
    final target = widget.controller.nodeById(action.targetNodeId);
    widget.onOpenFullEdit?.call(action, target);
  }

  void _onSwipePointerDown(String actionId) {
    if (_ix.moving) return;
    _ix.setPointerOnSwipeable(true);
  }

  void _onSwipePointerUp() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_ix.rowSwipeActive || _ix.swipeNodeId != null) return;
      _ix.setPointerOnSwipeable(false);
    });
  }

  void _onSwipeDragStart(String actionId) {
    if (_ix.moving) return;
    if (_ix.quickCreateOpen && !_ix.draftNonEmpty) {
      _closeQuick();
    } else if (_ix.quickRenameOpen) {
      _ix.closeQuick();
      _renameController.clear();
    }
    _ix.beginSwipe(actionId);
  }

  void _onSwipeDragUpdate(String actionId, double dx) {
    if (_ix.swipeNodeId != actionId && !_ix.rowSwipeActive) return;
    // Three LTR slots: rename, delete, activate reminder (C7).
    final maxExtent = TreeGesturePolicy.swipeActionSlot * 3;
    final next = (_ix.swipeOffset + dx).clamp(0.0, maxExtent);
    _ix.updateSwipeOffset(next);
  }

  void _onSwipeDragEnd(String actionId) {
    _ix.setPointerOnSwipeable(false);
    final openExtent = TreeGesturePolicy.swipeActionSlot * 3;
    if (_ix.swipeOffset > openExtent / 2) {
      _ix.settleSwipe(openNodeId: actionId, offset: openExtent);
    } else {
      _ix.settleSwipe(openNodeId: null, offset: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller.loading && controller.visibleRows.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: AppStrings.inventoryLoading,
        ),
      );
    }
    if (controller.hasError && controller.visibleRows.isEmpty) {
      return TreeEmptyMessage(
        message: AppStrings.inventoryReadError,
        action: TextButton(
          onPressed: () => unawaited(controller.reload()),
          child: const Text(AppStrings.retry),
        ),
      );
    }

    final rows = controller.visibleRows;
    if (rows.isEmpty) {
      return const TreeEmptyMessage(message: AppStrings.actionsNeedGoods);
    }

    final slots = _condenseActionsSlots(rows);
    final countIds = <String>{
      for (final slot in slots)
        if (slot is _BranchSlot && slot.node.type.canContain) slot.node.id,
      for (final slot in slots)
        if (slot is _PathSlot)
          for (final n in slot.nodes)
            if (n.type.canContain) n.id,
    };
    unawaited(controller.ensureDirectChildCounts(countIds));
    final appearance = AppearanceScope.colorsOf(context);
    final zoneSpans = TreeZoneLayout.computeEntries(
      entries: [
        for (final slot in slots)
          switch (slot) {
            _BranchSlot(:final node, :final depth) => TreeZoneLayoutEntry(
                zoneNode: node,
                depth: depth,
              ),
            _PathSlot(:final nodes, :final depth) => TreeZoneLayoutEntry(
                zoneNode: nodes.last,
                depth: depth,
                nestBoost: nodes.length - 1,
              ),
            _LeafSlot() || _SisterSlot() => TreeZoneLayoutEntry(
                zoneNode: null,
                depth: slot.depth,
              ),
          },
      ],
      roleFor: (node) => chromaticRoleFor(
        node: node,
        isActionLeaf: false,
        directChildren: controller.cachedChildren(node.id),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(8, 8, 8, 88);
        final imeBottom = MediaQuery.viewInsetsOf(context).bottom;
        final viewportWithInsets = constraints.maxHeight + imeBottom;
        if (imeBottom == 0) {
          final resting = _restingTreeViewport;
          if (resting == null) {
            _restingTreeViewport = constraints.maxHeight;
          } else if (constraints.maxHeight >= resting - 1) {
            _restingTreeViewport = constraints.maxHeight;
          }
        } else {
          _restingTreeViewport = math.max(
            _restingTreeViewport ?? viewportWithInsets,
            viewportWithInsets,
          );
        }
        if (imeBottom != _lastImeBottom) {
          _lastImeBottom = imeBottom;
        }
        final stableViewport = _restingTreeViewport ?? constraints.maxHeight;
        final shrunkNow = constraints.maxHeight + 1 < stableViewport;
        if (_ix.quickOpen && shrunkNow && !_treeViewportShrunk) {
          _treeViewportShrunk = true;
        } else if (!shrunkNow) {
          _treeViewportShrunk = false;
        }

        final slotDepths = [for (final slot in slots) slot.depth];
        Widget buildSlot(int index) {
          final slot = slots[index];
          final followingDepths = slotDepths.sublist(index + 1);
          final guide = TreeHierarchy.guideForDepth(
            slot.depth,
            followingDepths,
          );
          switch (slot) {
            case _PathSlot(:final nodes, :final depth):
              return KeyedSubtree(
                key: _rowKeyFor(
                  'path-${nodes.map((n) => n.id).join('.')}',
                ),
                child: _ActionsPathRow(
                  nodes: nodes,
                  depth: depth,
                  guide: guide,
                  childCountFor: controller.directChildCount,
                  directChildrenFor: controller.cachedChildren,
                  onSegmentTap: _revealPathNode,
                ),
              );
            case _BranchSlot(:final node, :final depth):
              final branchInfoOpen = _ix.infoOpenFor(node.id);
              return KeyedSubtree(
                // Bare id so TreeRowYAnchor / ensureVisible resolve (V4-UX-04).
                key: _rowKeyFor(node.id),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ActionsBranchRow(
                      node: node,
                      depth: depth,
                      guide: guide,
                      loading: controller.isLoadingChildren(node.id),
                      compact: node.type == NodeType.location ||
                          controller.isPermanentRoot(node.id) ||
                          (node.type == NodeType.itemContainer &&
                              controller.actionsFor(node.id).isEmpty),
                      expanded: controller.isExpanded(node.id),
                      childCount: node.type.canContain
                          ? controller.directChildCount(node.id)
                          : null,
                      directChildren: controller.cachedChildren(node.id),
                      onPress: (held) =>
                          unawaited(_onBranchPress(node, held)),
                      onMediumHold: () => _onBranchMediumHold(node),
                    ),
                    if (branchInfoOpen)
                      _ActionsBranchInfoStrip(
                        depth: depth,
                        guide: guide,
                        node: node,
                        engine: controller.engine,
                      ),
                  ],
                ),
              );
            case _SisterSlot(:final depth, :final afterActionId):
              return KeyedSubtree(
                key: _rowKeyFor('sister-$afterActionId'),
                child: _ActionsSisterCreateRow(
                  depth: depth,
                  guide: guide,
                  saving: _ix.quickSaving,
                  controller: _renameController,
                  focusNode: _renameFocus,
                  onConfirm: () => unawaited(_confirmSisterCreate()),
                  onCancel: () {
                    if (_ix.quickSaving) return;
                    setState(_closeQuick);
                  },
                ),
              );
            case _LeafSlot(:final action, :final target, :final depth):
              final renaming = _ix.quickRenameId == action.id;
              final reminderEditing = _ix.reminderTargetId == action.id;
              final infoOpen =
                  _ix.infoOpenFor(action.id) && !renaming && !reminderEditing;
              final reminder =
                  widget.controller.reminderForAction(action.id);
              // Active reminder only — no N🔔 when absent or disabled (C7).
              final activeReminder =
                  reminder != null && reminder.enabled ? reminder : null;
              return KeyedSubtree(
                key: _rowKeyFor(action.id),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ActionsLeafRow(
                      action: action,
                      depth: depth,
                      guide: guide,
                      renaming: renaming,
                      renameController: _renameController,
                      renameFocus: _renameFocus,
                      swipeOffset: _ix.swipeNodeId == action.id
                          ? _ix.swipeOffset
                          : 0,
                      reminder: activeReminder,
                      reminderEditing: reminderEditing,
                      reminderDraftDays: _reminderEditDays,
                      reminderInitialDays: _reminderEditInitialDays,
                      onReminderDraftChanged: (days) =>
                          setState(() => _reminderEditDays = days),
                      onCommitReminderEdit: () =>
                          unawaited(_commitReminderIntervalEdit(action.id)),
                      onCancelReminderEdit: _cancelReminderIntervalEdit,
                      onPress: (held) {
                        if (_ix.reminderEditing) {
                          _cancelReminderIntervalEdit();
                          return;
                        }
                        unawaited(_onActionPress(action, held));
                      },
                      onMediumHold: () {
                        _cancelReminderIntervalEdit();
                        _onActionMediumHold(action);
                      },
                      onCommitRename: () =>
                          unawaited(_commitRename(action.id)),
                      onCancelRename: () {
                        _ix.closeQuick();
                        _renameController.clear();
                      },
                      onSwipePointerDown: () =>
                          _onSwipePointerDown(action.id),
                      onSwipePointerUp: _onSwipePointerUp,
                      onSwipeStart: () => _onSwipeDragStart(action.id),
                      onSwipeUpdate: (dx) =>
                          _onSwipeDragUpdate(action.id, dx),
                      onSwipeEnd: () => _onSwipeDragEnd(action.id),
                      onSwipeRename: () => _startQuickRename(action),
                      onSwipeDelete: () =>
                          unawaited(_deleteAction(action.id)),
                      onSwipeReminder: () =>
                          unawaited(_activateActionReminder(action)),
                      onReminderTrailingTap: activeReminder == null
                          ? null
                          : () => _startReminderIntervalEdit(
                              action.id,
                              activeReminder.intervalDays,
                            ),
                    ),
                    if (infoOpen)
                      _ActionsInfoStrip(
                        depth: depth,
                        guide: guide,
                        action: action,
                        associatedGoodsName: target.name,
                        engine: widget.controller.engine,
                        hasReminderTrailing: activeReminder != null,
                        onEdit: () {
                          if (widget.onOpenFullEdit != null) {
                            _openFullEdit(action);
                          } else {
                            _startQuickRename(action);
                          }
                        },
                      ),
                  ],
                ),
              );
          }
        }

        final lockScroll = _ix.rowSwipeActive;
        final priceColW = MediaQuery.textScalerOf(context)
            .scale(TreeHierarchy.priceColumnWidth);
        return ChromaticMasterFill(
          master: appearance.surface(SurfaceZone.master),
          light: appearance.lightConvergence,
          priceColumnWidth: priceColW,
          trailingContentInset: padding.right,
          child: KeyedSubtree(
            key: _listKey,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is UserScrollNotification &&
                    notification.direction != ScrollDirection.idle) {
                  if (_ix.infoOpen) _ix.closeInfo();
                  if (_ix.swipeNodeId != null) _ix.closeSwipe();
                } else if (_ix.swipeNodeId != null &&
                    notification is ScrollUpdateNotification &&
                    (notification.scrollDelta ?? 0).abs() > 0.5) {
                  _ix.closeSwipe();
                }
                return false;
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: lockScroll
                    ? const NeverScrollableScrollPhysics()
                    : const ClampingScrollPhysics(),
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0.0,
                      stableViewport - padding.vertical,
                    ),
                  ),
                  child: TreeRestingAlign(
                    allowRecenter: !_holdTreeAnchor,
                    child: TreeZoneSurfaceBody(
                      rowCount: slots.length,
                      spans: zoneSpans,
                      colors: appearance,
                      priceColumnWidth: priceColW,
                      rowBuilder: buildSlot,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

sealed class _ActionsSlot {
  const _ActionsSlot({required this.depth});
  final int depth;
}

final class _BranchSlot extends _ActionsSlot {
  const _BranchSlot({required this.node, required super.depth});
  final InventoryNode node;
}

/// Condensed expanded structural ancestors as one path line (V4-08).
final class _PathSlot extends _ActionsSlot {
  const _PathSlot({required this.nodes, required super.depth});
  final List<InventoryNode> nodes;
}

final class _SisterSlot extends _ActionsSlot {
  const _SisterSlot({required super.depth, required this.afterActionId});
  final String afterActionId;
}

final class _LeafSlot extends _ActionsSlot {
  const _LeafSlot({
    required this.action,
    required this.target,
    required super.depth,
  });
  final InventoryAction action;
  final InventoryNode target;
}

extension on ActionsTreeScreenState {
  bool _structuralContext(InventoryNode node) =>
      node.type == NodeType.location ||
      node.type == NodeType.itemContainer ||
      widget.controller.isPermanentRoot(node.id);

  /// Eligible for a condensed path segment (material hierarchy only — V4-11-C1).
  /// Action leaves under descendants do **not** affect this.
  bool _isPathEligible(ActionsBranchRow row) {
    if (!_structuralContext(row.node)) return false;
    // Hosting action leaves (V4-ACT-04) keeps the node on its own line.
    if (widget.controller.hostedActions(row.node.id).isNotEmpty) return false;
    if (row.node.id == _pathRevealId) return false;
    return true;
  }

  bool _hasDirectChildRow(List<ActionsTreeRow> rows, int index) {
    final depth = rows[index].depth;
    final next = index + 1;
    return next < rows.length && rows[next].depth == depth + 1;
  }

  /// Expanded location/container that already shows non-location material
  /// children must leave the path and appear on its own line.
  bool _mustStandAlone(ActionsBranchRow row, List<ActionsTreeRow> rows, int index) {
    if (!widget.controller.isExpanded(row.node.id)) return false;
    if (!_hasDirectChildRow(rows, index)) return false;
    final depth = row.depth;
    for (var i = index + 1; i < rows.length; i++) {
      final next = rows[i];
      if (next.depth <= depth) break;
      if (next.depth != depth + 1) continue;
      if (next is ActionsLeafRow) return true;
      if (next is ActionsBranchRow) {
        final child = next.node;
        if (child.type == NodeType.item ||
            child.type == NodeType.itemContainer) {
          return true;
        }
        // Several location siblings under the same parent → parent stands alone.
        for (var j = i + 1; j < rows.length; j++) {
          final sib = rows[j];
          if (sib.depth <= depth) break;
          if (sib.depth == depth + 1) return true;
        }
      }
      break;
    }
    return false;
  }

  bool _canJoinPath(ActionsBranchRow row, List<ActionsTreeRow> rows, int index) =>
      _isPathEligible(row) && !_mustStandAlone(row, rows, index);

  /// Collapse consecutive path-eligible branches into path rows.
  /// Stand-alone expanded nodes keep their own line; ancestors may stay condensed.
  List<_ActionsSlot> _condenseActionsSlots(List<ActionsTreeRow> rows) {
    final slots = <_ActionsSlot>[];
    var i = 0;
    while (i < rows.length) {
      final row = rows[i];
      if (row is ActionsBranchRow && _canJoinPath(row, rows, i)) {
        final chain = <InventoryNode>[row.node];
        final depth0 = row.depth;
        var j = i + 1;
        while (j < rows.length) {
          final next = rows[j];
          if (next is! ActionsBranchRow) break;
          if (!_canJoinPath(next, rows, j)) break;
          if (next.depth != depth0 + chain.length) break;
          chain.add(next.node);
          j++;
        }
        if (chain.length >= 2) {
          slots.add(_PathSlot(nodes: List.unmodifiable(chain), depth: depth0));
          i = j;
          continue;
        }
      }

      switch (row) {
        case ActionsBranchRow(:final node, :final depth):
          slots.add(_BranchSlot(node: node, depth: depth));
        case ActionsLeafRow(:final action, :final target, :final depth):
          slots.add(
            _LeafSlot(action: action, target: target, depth: depth),
          );
          if (_ix.quickCreateOpen &&
              _sisterAfterActionId == action.id &&
              !_ix.quickRenameOpen) {
            slots.add(
              _SisterSlot(depth: depth, afterActionId: action.id),
            );
          }
      }
      i++;
    }
    return slots;
  }
}

class _ActionsBranchRow extends StatelessWidget {
  const _ActionsBranchRow({
    required this.node,
    required this.depth,
    required this.guide,
    required this.loading,
    required this.compact,
    required this.expanded,
    this.childCount,
    this.directChildren,
    required this.onPress,
    this.onMediumHold,
  });

  final InventoryNode node;
  final int depth;
  final TreeHierarchyGuideData guide;
  final bool loading;
  final bool compact;
  final bool expanded;
  final int? childCount;
  final List<InventoryNode>? directChildren;
  final ValueChanged<Duration> onPress;
  final VoidCallback? onMediumHold;

  @override
  Widget build(BuildContext context) {
    final pad = compact
        ? TreeHierarchy.locationVerticalPadding(expanded: expanded)
        : TreeHierarchy.contentVerticalPadding;
    const fontSize = TreeHierarchy.titleFontSize;
    final appearance = AppearanceScope.colorsOf(context);
    final titleColor = inventoryTitleColorForNode(
      node,
      appearance: appearance,
      directChildren: directChildren,
    );
    final guideAccent = treeGuideAccentForTitle(
      inventoryLegacyTitleColorForNode(node),
    );
    final name = inventoryDisplayName(node.name);
    // No LongPressDraggable here: drag from Actions is not authorized, and a
    // zero-drag LongPressDraggable still armed OEM / Material long-press chrome
    // that competed with medium-press consultation (C7).
    return Semantics(
      container: true,
      label: childCount == null
          ? name
          : '$name ${AppStrings.contentCount(childCount!)}',
      expanded: node.type.canContain ? expanded : null,
      excludeSemantics: true,
      child: TreeRowPressDetector(
        onPress: onPress,
        onMediumHold: onMediumHold,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                    padding: EdgeInsets.symmetric(vertical: pad),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: fontSize,
                                color: titleColor,
                              ),
                            ),
                            if (childCount != null)
                              TextSpan(
                                text:
                                    ' ${AppStrings.contentCount(childCount!)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: fontSize,
                                  color: titleColor,
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                // Reserve Zone C width + shared min height (Biens grammar).
                const SizedBox(
                  width: TreeHierarchy.actionColumnWidth,
                  height: TreeHierarchy.minRowHeight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Condensed ancestors as an interactive path: each segment can be revealed.
class _ActionsPathRow extends StatelessWidget {
  const _ActionsPathRow({
    required this.nodes,
    required this.depth,
    required this.guide,
    required this.childCountFor,
    required this.directChildrenFor,
    required this.onSegmentTap,
  });

  final List<InventoryNode> nodes;
  final int depth;
  final TreeHierarchyGuideData guide;
  final int? Function(String nodeId) childCountFor;
  final List<InventoryNode>? Function(String nodeId) directChildrenFor;
  final ValueChanged<InventoryNode> onSegmentTap;

  @override
  Widget build(BuildContext context) {
    final deepest = nodes.last;
    final appearance = AppearanceScope.colorsOf(context);
    final pathLabel = nodes.map((n) {
      final name = inventoryDisplayName(n.name);
      final count =
          n.type.canContain ? childCountFor(n.id) : null;
      return count == null
          ? name
          : '$name ${AppStrings.contentCount(count)}';
    }).join(' › ');
    final segments = <Widget>[];
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes[i];
      if (i > 0) {
        segments.add(
          Text(
            ' › ',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: TreeHierarchy.titleFontSize,
              color: InventoryColors.mutedText,
            ),
          ),
        );
      }
      final count =
          node.type.canContain ? childCountFor(node.id) : null;
      final color = inventoryTitleColorForNode(
        node,
        appearance: appearance,
        directChildren: directChildrenFor(node.id),
      );
      segments.add(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSegmentTap(node),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: inventoryDisplayName(node.name),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: TreeHierarchy.titleFontSize,
                    color: color,
                  ),
                ),
                if (count != null)
                  TextSpan(
                    text: ' ${AppStrings.contentCount(count)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: TreeHierarchy.titleFontSize,
                      color: color,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreeUnconsultedIndicator(visible: false),
            TreeHierarchyGutter(
              depth: depth,
              guide: guide,
              attachmentColor: treeGuideAccentForTitle(
                inventoryLegacyTitleColorForNode(deepest),
              ),
              icon: InventoryNodeLeading(
                node: deepest,
                color: inventoryTitleColorForNode(
                  deepest,
                  appearance: appearance,
                  directChildren: directChildrenFor(deepest.id),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: TreeHierarchy.contextVerticalPadding,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: segments,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
            ),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      label: pathLabel,
      excludeSemantics: true,
      child: body,
    );
  }
}

class _ActionsLeafRow extends StatelessWidget {
  const _ActionsLeafRow({
    required this.action,
    required this.depth,
    required this.guide,
    required this.renaming,
    required this.renameController,
    required this.renameFocus,
    required this.swipeOffset,
    this.reminder,
    this.reminderEditing = false,
    this.reminderDraftDays = ReminderDefaults.initialIntervalDays,
    this.reminderInitialDays = ReminderDefaults.initialIntervalDays,
    this.onReminderDraftChanged,
    this.onCommitReminderEdit,
    this.onCancelReminderEdit,
    required this.onPress,
    this.onMediumHold,
    required this.onCommitRename,
    required this.onCancelRename,
    required this.onSwipePointerDown,
    required this.onSwipePointerUp,
    required this.onSwipeStart,
    required this.onSwipeUpdate,
    required this.onSwipeEnd,
    required this.onSwipeRename,
    required this.onSwipeDelete,
    required this.onSwipeReminder,
    this.onReminderTrailingTap,
  });

  final InventoryAction action;
  final int depth;
  final TreeHierarchyGuideData guide;
  final bool renaming;
  final TextEditingController renameController;
  final FocusNode renameFocus;
  final double swipeOffset;
  final InventoryReminder? reminder;
  final bool reminderEditing;
  final int reminderDraftDays;
  final int reminderInitialDays;
  final ValueChanged<int>? onReminderDraftChanged;
  final VoidCallback? onCommitReminderEdit;
  final VoidCallback? onCancelReminderEdit;
  final ValueChanged<Duration> onPress;
  final VoidCallback? onMediumHold;
  final VoidCallback onCommitRename;
  final VoidCallback onCancelRename;
  final VoidCallback onSwipePointerDown;
  final VoidCallback onSwipePointerUp;
  final VoidCallback onSwipeStart;
  final ValueChanged<double> onSwipeUpdate;
  final VoidCallback onSwipeEnd;
  final VoidCallback onSwipeRename;
  final VoidCallback onSwipeDelete;
  final VoidCallback? onReminderTrailingTap;
  final VoidCallback onSwipeReminder;

  @override
  Widget build(BuildContext context) {
    final appearance = AppearanceScope.colorsOf(context);
    final titleColor = appearance.title(ChromaticRole.action);
    final titleStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 15,
      color: titleColor,
    );
    // Mirror InventoryTreeScreen: guides stretch edge-to-edge; trailing outside
    // the press detector (cycle C5); Semantics barrier prevents OEM long-press
    // popups from merged reminder content-desc (ARCH-04-C3 / C7).
    final pressBody = Semantics(
      container: true,
      label: inventoryDisplayName(action.title),
      excludeSemantics: true,
      child: TreeRowPressDetector(
        onPress: renaming ? (_) {} : onPress,
        onMediumHold: renaming ? null : onMediumHold,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TreeUnconsultedIndicator(
                  visible: action.awaitingSheetConsultation,
                ),
                TreeHierarchyGutter(
                  depth: depth,
                  guide: guide,
                  attachmentColor: treeGuideAccentForTitle(
                    InventoryColors.titleAction,
                  ),
                  icon: ExcludeSemantics(
                    child: Icon(
                      actionLeadingIcon(action.origin),
                      size: InventoryNodeLeading.size,
                      color: titleColor,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: TreeHierarchy.contentVerticalPadding,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: renaming
                          ? TextField(
                              controller: renameController,
                              focusNode: renameFocus,
                              autofocus: true,
                              textInputAction: TextInputAction.done,
                              style: titleStyle,
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onSubmitted: (_) => onCommitRename(),
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(
                                  InventoryName.maxLength,
                                ),
                              ],
                            )
                          : Text(
                              inventoryDisplayName(action.title),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: titleStyle,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: pressBody),
          if (renaming) ...[
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.cancel,
                onPressed: onCancelRename,
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: InventoryColors.petroleum,
                ),
              ),
            ),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.save,
                onPressed: onCommitRename,
                child: Icon(
                  Icons.check,
                  size: 18,
                  color: InventoryColors.mintDeep,
                ),
              ),
            ),
          ] else if (reminderEditing && reminder != null) ...[
            // ✓ left of bell slot, roulette in reminder column, × in Zone C
            // (same geometry as Biens valuation edit — V4-RAP-01-C1).
            ReminderIntervalEditTrailing(
              draftDays: reminderDraftDays,
              initialDays: reminderInitialDays,
              onDraftChanged: (days) => onReminderDraftChanged?.call(days),
              onConfirm: () => onCommitReminderEdit?.call(),
              onCancel: () => onCancelReminderEdit?.call(),
            ),
          ] else ...[
            if (reminder != null)
              SizedBox(
                width: TreeHierarchy.reminderColumnWidth,
                height: TreeHierarchy.minRowHeight,
                child: ReminderFrequencyTrailing(
                  intervalDays: reminder!.intervalDays,
                  effective: reminder!.enabled,
                  onPressed: onReminderTrailingTap,
                ),
              ),
            // Align with Biens/Stock Zone C (+ column), not Zone B (price).
            const SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
            ),
          ],
        ],
      ),
    );

    if (renaming || reminderEditing) return row;

    final gestureSettings = MediaQuery.gestureSettingsOf(context);
    return MediaQuery(
      // Keep default (not drag) touchSlop around swipe — ARCH-04-C3.
      data: MediaQuery.of(context).copyWith(
        gestureSettings: DeviceGestureSettings(
          touchSlop: gestureSettings.touchSlop ?? kTouchSlop,
        ),
      ),
      child: TreeSwipeRow(
        offset: swipeOffset,
        enabled: true,
        leading: [
          TreeSwipeAction(
            semanticsLabel: AppStrings.edit,
            icon: Icons.edit_outlined,
            onPressed: onSwipeRename,
          ),
          TreeSwipeAction(
            semanticsLabel: AppStrings.delete,
            icon: Icons.delete_outline,
            onPressed: onSwipeDelete,
          ),
          TreeSwipeAction(
            semanticsLabel: AppStrings.reminderActivate,
            icon: Icons.notifications_outlined,
            onPressed: onSwipeReminder,
          ),
        ],
        trailing: const [],
        onPointerDown: onSwipePointerDown,
        onPointerUp: onSwipePointerUp,
        onSwipeStart: onSwipeStart,
        onSwipeUpdate: onSwipeUpdate,
        onSwipeEnd: onSwipeEnd,
        child: row,
      ),
    );
  }
}

/// Material-node consultation under an Actions branch (V4-12).
class _ActionsBranchInfoStrip extends StatelessWidget {
  const _ActionsBranchInfoStrip({
    required this.depth,
    required this.guide,
    required this.node,
    required this.engine,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final InventoryNode node;
  final InventoryEngine engine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreeUnconsultedIndicator(visible: false),
            SizedBox(
              width: TreeHierarchy.secondaryLeadingWidth(depth),
              child: IgnorePointer(
                child: CustomPaint(
                  painter: TreeHierarchyGuidePainter(
                    guide: guide.asPassThrough,
                    connectorEndX: TreeHierarchy.branchConnectorEndX(depth),
                    iconRadius: InventoryNodeLeading.size / 2,
                    attachmentColor: treeGuideAccentForTitle(
                      inventoryLegacyTitleColorForNode(node),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InventoryInlineSheet(
                node: node,
                showEditButton: false,
                loadHasDocuments: node.space == InventorySpace.goods &&
                        node.type.isItem
                    ? () => engine.nodeHasDocuments(node.id)
                    : null,
              ),
            ),
            const SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionsInfoStrip extends StatelessWidget {
  const _ActionsInfoStrip({
    required this.depth,
    required this.guide,
    required this.action,
    required this.associatedGoodsName,
    required this.onEdit,
    required this.engine,
    required this.hasReminderTrailing,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final InventoryAction action;
  final String associatedGoodsName;
  final VoidCallback onEdit;
  final InventoryEngine engine;
  final bool hasReminderTrailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreeUnconsultedIndicator(visible: false),
            SizedBox(
              width: TreeHierarchy.secondaryLeadingWidth(depth),
              child: IgnorePointer(
                child: CustomPaint(
                  painter: TreeHierarchyGuidePainter(
                    guide: guide.asPassThrough,
                    connectorEndX: TreeHierarchy.branchConnectorEndX(depth),
                    iconRadius: InventoryNodeLeading.size / 2,
                    attachmentColor: treeGuideAccentForTitle(
                      InventoryColors.titleAction,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: ActionConsultationBody(
                  engine: engine,
                  actionId: action.id,
                  origin: action.origin,
                  notes: action.notes,
                  associatedGoodsName: associatedGoodsName,
                ),
              ),
            ),
            // Match leaf trailing: [reminder column?] then Zone C edit.
            if (hasReminderTrailing)
              const SizedBox(width: TreeHierarchy.reminderColumnWidth),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: 34,
              child: Center(
                child: TreeTrailingButton(
                  semanticsLabel: AppStrings.edit,
                  onPressed: onEdit,
                  child: Icon(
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
    );
  }
}

/// Inline sister-action title entry (V4-ACT-06 / R3).
class _ActionsSisterCreateRow extends StatelessWidget {
  const _ActionsSisterCreateRow({
    required this.depth,
    required this.guide,
    required this.saving,
    required this.controller,
    required this.focusNode,
    required this.onConfirm,
    required this.onCancel,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final bool saving;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        AppearanceScope.colorsOf(context).title(ChromaticRole.action);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreeUnconsultedIndicator(visible: false),
            TreeHierarchyGutter(
              depth: depth,
              guide: guide,
              attachmentColor: treeGuideAccentForTitle(
                InventoryColors.titleAction,
              ),
              icon: ExcludeSemantics(
                child: Icon(
                  Icons.flag_outlined,
                  size: InventoryNodeLeading.size,
                  color: titleColor,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: TreeHierarchy.contentVerticalPadding,
                ),
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: !saving,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: TreeHierarchy.titleFontSize,
                    color: titleColor,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: AppStrings.actionSisterTitleHint,
                  ),
                  onSubmitted: (_) => onConfirm(),
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(InventoryName.maxLength),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.cancel,
                onPressed: saving ? null : onCancel,
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: InventoryColors.petroleum,
                ),
              ),
            ),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              height: TreeHierarchy.minRowHeight,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.addAction,
                onPressed: saving ? null : onConfirm,
                child: Icon(
                  Icons.check,
                  size: 18,
                  color: InventoryColors.mintDeep,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
