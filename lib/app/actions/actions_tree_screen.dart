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
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_compact_roulette.dart';
import '../inventory_messages.dart';
import '../inventory_node_leading.dart';
import '../inventory_ui.dart';
import '../reminders/reminder_config_panel.dart'
    show ReminderConsultationLabel;
import '../tree/tree.dart';
import 'actions_tree_controller.dart';

/// Actions projection — shared tree shell + Action specializations (V4-03-C4).
class ActionsTreeScreen extends StatefulWidget {
  const ActionsTreeScreen({
    super.key,
    required this.controller,
    this.onOpenFullCreate,
    this.onOpenFullEdit,
  });

  final ActionsTreeController controller;

  /// `+` → full creation sheet (not quick create).
  final ValueChanged<InventoryNode>? onOpenFullCreate;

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
  final _rowKeys = <String, GlobalKey>{};

  List<ActionsTargetOption> _rouletteTargets = const [];
  var _rouletteIndex = 0;

  Timer? _pendingNavTimer;
  Timer? _pressArmTimer;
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
    _pressArmTimer?.cancel();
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
    _pressArmTimer?.cancel();
    _ix.setPressArmed(false);
    final closeQuick = _ix.clearTransientUi();
    if (closeQuick) {
      _rouletteTargets = const [];
      _rouletteIndex = 0;
      _renameController.clear();
    }
    if (mounted) setState(() {});
  }

  void _armPressForDrag() {
    _pressArmTimer?.cancel();
    _pressArmTimer = Timer(TreeGesturePolicy.scrollArmDelay, () {
      if (!mounted) return;
      _ix.setPressArmed(true);
    });
  }

  void _disarmPressForDrag() {
    _pressArmTimer?.cancel();
    _pressArmTimer = null;
    _ix.setPressArmed(false);
  }

  void _cancelPendingNav() {
    _pendingNavTimer?.cancel();
    _pendingNavTimer = null;
    _ix.clearPendingNav();
  }

  Future<void> _onBranchPress(InventoryNode node, Duration held) async {
    if (held >= TreeGesturePolicy.longPress) return;
    if (held >= TreeGesturePolicy.mediumPress) {
      // Branches: no secondary sheet in Actions (material info lives in Biens).
      if (_ix.quickCreateOpen && !_ix.draftNonEmpty) {
        setState(_closeQuick);
      }
      return;
    }
    await _onShortTap(node);
  }

  void _onActionMediumHold(InventoryAction action) {
    // Open sub-line at threshold (during hold) — before OEM a11y bubbles (C7).
    if (_ix.swipeNodeId != null) _ix.closeSwipe();
    if (_ix.quickCreateOpen) _closeQuick();
    _ix.toggleInfo(action.id);
  }

  Future<void> _onActionPress(InventoryAction action, Duration held) async {
    if (held >= TreeGesturePolicy.longPress) return;
    if (_ix.swipeNodeId != null) {
      _ix.closeSwipe();
    }
    if (held >= TreeGesturePolicy.mediumPress) {
      // Medium already handled by onMediumHold when wired; keep for safety.
      if (_ix.quickCreateOpen) _closeQuick();
      if (!_ix.infoOpenFor(action.id)) _ix.toggleInfo(action.id);
      return;
    }
    if (_ix.quickCreateOpen) {
      _closeQuick();
    }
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
    final now = DateTime.now();
    if (!_ix.sameTapTarget(node.id, now)) {
      _cancelPendingNav();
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
          unawaited(widget.controller.toggleExpanded(node.id));
        });
      }
      return;
    }

    _ix.incrementTap(now);
    _cancelPendingNav();
    if (_ix.tapCount < 3) return;
    _ix.resetTapSequence();
    await _openLocationRoulette(node);
  }

  bool _isLocationContext(InventoryNode node) =>
      node.type == NodeType.location ||
      widget.controller.isPermanentRoot(node.id);

  Future<void> _openLocationRoulette(InventoryNode context) async {
    if (_ix.quickSaving) return;
    if (!_isLocationContext(context)) return;
    if (_ix.quickParentId == context.id && _ix.quickCreateOpen) return;

    final targets = await widget.controller.loadHierarchicalTargets(context);
    if (!mounted) return;
    if (targets.isEmpty) {
      showInventoryMessage(this.context, AppStrings.actionsNeedGoods);
      return;
    }

    _ix.closeSwipe();
    _ix.openQuickCreate(
      parentId: context.id,
      type: NodeType.location,
      anchorId: context.id,
      placement: TreeQuickPlacement.firstChildOfParent,
    );
    setState(() {
      _rouletteTargets = targets;
      _rouletteIndex = 0;
    });
  }

  /// From a Biens fiche: create immediately for the known target (no roulette).
  Future<void> openQuickCreateForTarget(InventoryNode target) async {
    if (_ix.quickSaving) return;
    _ix.setQuickSaving(true);
    try {
      await widget.controller.createActionForGoods(target);
      if (!mounted) return;
      _ix.setQuickSaving(false);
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
    _rouletteTargets = const [];
    _rouletteIndex = 0;
  }

  Future<void> _confirmRoulette() async {
    if (!_ix.quickCreateOpen || _ix.quickSaving) return;
    if (_rouletteTargets.isEmpty) return;
    final target = _rouletteTargets[
            _rouletteIndex.clamp(0, _rouletteTargets.length - 1)]
        .node;

    _ix.setQuickSaving(true);
    try {
      await widget.controller.createActionForGoods(target);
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

  Future<void> _cycleActionReminder(String actionId) async {
    final reminder = widget.controller.reminderForAction(actionId);
    if (reminder == null) return;
    try {
      await widget.controller.engine.cycleReminderInterval(reminder.id);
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
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.hasError && controller.visibleRows.isEmpty) {
      return Center(
        child: TextButton(
          onPressed: () => unawaited(controller.reload()),
          child: const Text(AppStrings.retry),
        ),
      );
    }

    final rows = controller.visibleRows;
    if (rows.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            AppStrings.actionsNeedGoods,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final slots = <_ActionsSlot>[];
    for (final row in rows) {
      switch (row) {
        case ActionsBranchRow(:final node, :final depth):
          slots.add(_BranchSlot(node: node, depth: depth));
          if (_ix.quickCreateOpen && _ix.quickParentId == node.id) {
            slots.add(_RouletteSlot(depth: depth + 1, parentId: node.id));
          }
        case ActionsLeafRow(:final action, :final depth):
          slots.add(_LeafSlot(action: action, depth: depth));
      }
    }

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

        final children = <Widget>[];
        for (var index = 0; index < slots.length; index++) {
          final slot = slots[index];
          final nextDepth =
              index + 1 < slots.length ? slots[index + 1].depth : null;
          final guide = TreeHierarchy.guideForDepth(
            slot.depth,
            nextDepth,
            drawDescentStem: nextDepth != null && nextDepth > slot.depth,
          );

          switch (slot) {
            case _BranchSlot(:final node, :final depth):
              children.add(
                KeyedSubtree(
                  key: _rowKeyFor('branch-${node.id}'),
                  child: _ActionsBranchRow(
                    node: node,
                    depth: depth,
                    guide: guide,
                    loading: controller.isLoadingChildren(node.id),
                    onPress: (held) => unawaited(_onBranchPress(node, held)),
                    onAdd: widget.onOpenFullCreate == null
                        ? null
                        : () => widget.onOpenFullCreate!(node),
                  ),
                ),
              );
            case _RouletteSlot(:final depth, :final parentId):
              children.add(
                KeyedSubtree(
                  key: _rowKeyFor('roulette-$parentId'),
                  child: _ActionsRouletteRow(
                    depth: depth,
                    guide: guide,
                    saving: _ix.quickSaving,
                    rouletteTargets: _rouletteTargets,
                    rouletteIndex: _rouletteIndex,
                    onRouletteChanged: (i) =>
                        setState(() => _rouletteIndex = i),
                    onConfirm: () => unawaited(_confirmRoulette()),
                    onClose: () {
                      if (_ix.quickSaving) return;
                      setState(_closeQuick);
                    },
                  ),
                ),
              );
            case _LeafSlot(:final action, :final depth):
              final renaming = _ix.quickRenameId == action.id;
              final infoOpen = _ix.infoOpenFor(action.id) && !renaming;
              final reminder =
                  widget.controller.reminderForAction(action.id);
              // Active reminder only — no N🔔 when absent or disabled (C7).
              final activeReminder =
                  reminder != null && reminder.enabled ? reminder : null;
              children.add(
                KeyedSubtree(
                  key: _rowKeyFor('action-${action.id}'),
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
                        onPress: (held) =>
                            unawaited(_onActionPress(action, held)),
                        onMediumHold: () => _onActionMediumHold(action),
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
                        onReminderTrailingTap: () =>
                            unawaited(_cycleActionReminder(action.id)),
                      ),
                      if (infoOpen)
                        _ActionsInfoStrip(
                          depth: depth,
                          guide: guide,
                          action: action,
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
                ),
              );
          }
        }

        final lockScroll = _ix.pressArmed || _ix.rowSwipeActive;
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _armPressForDrag(),
          onPointerUp: (_) => _disarmPressForDrag(),
          onPointerCancel: (_) => _disarmPressForDrag(),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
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

final class _RouletteSlot extends _ActionsSlot {
  const _RouletteSlot({required super.depth, required this.parentId});
  final String parentId;
}

final class _LeafSlot extends _ActionsSlot {
  const _LeafSlot({required this.action, required super.depth});
  final InventoryAction action;
}

class _ActionsBranchRow extends StatelessWidget {
  const _ActionsBranchRow({
    required this.node,
    required this.depth,
    required this.guide,
    required this.loading,
    required this.onPress,
    required this.onAdd,
  });

  final InventoryNode node;
  final int depth;
  final TreeHierarchyGuideData guide;
  final bool loading;
  final ValueChanged<Duration> onPress;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    // No LongPressDraggable here: drag from Actions is not authorized, and a
    // zero-drag LongPressDraggable still armed OEM / Material long-press chrome
    // that competed with medium-press consultation (C7).
    final pressBody = Semantics(
      container: true,
      label: inventoryDisplayName(node.name),
      excludeSemantics: true,
      child: TreeRowPressDetector(
        onPress: onPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TreeHierarchyGutter(
                  depth: depth,
                  guide: guide,
                  attachmentColor: treeGuideAccentForTitle(
                    inventoryTitleColorForNode(node),
                  ),
                  icon: InventoryNodeLeading(node: node),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        inventoryDisplayName(node.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: inventoryTitleColorForNode(node),
                        ),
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
          SizedBox(
            width: TreeHierarchy.actionColumnWidth,
            child: onAdd == null
                ? null
                : Center(
                    child: TreeTrailingButton(
                      semanticsLabel: AppStrings.addAction,
                      onPressed: onAdd,
                      child: const TreeStrokePlusIcon(),
                    ),
                  ),
          ),
        ],
      ),
    );

    return row;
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
    final fromObjective = action.origin != ActionOrigin.manual;
    final titleStyle = const TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 15,
      color: InventoryColors.titleAction,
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
                TreeHierarchyGutter(
                  depth: depth,
                  guide: guide,
                  attachmentColor: treeGuideAccentForTitle(
                    InventoryColors.titleAction,
                  ),
                  icon: ExcludeSemantics(
                    child: Icon(
                      fromObjective ? Icons.flag : Icons.flag_outlined,
                      size: InventoryNodeLeading.size,
                      color: InventoryColors.titleAction,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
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
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.cancel,
                onPressed: onCancelRename,
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: InventoryColors.petroleum,
                ),
              ),
            ),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.save,
                onPressed: onCommitRename,
                child: const Icon(
                  Icons.check,
                  size: 18,
                  color: InventoryColors.mintDeep,
                ),
              ),
            ),
          ] else ...[
            if (reminder != null)
              SizedBox(
                width: TreeHierarchy.reminderColumnWidth,
                child: ReminderFrequencyTrailing(
                  intervalDays: reminder!.intervalDays,
                  effective: reminder!.enabled,
                  onPressed: onReminderTrailingTap,
                ),
              ),
            // Align with Biens/Stock Zone C (+ column), not Zone B (price).
            const SizedBox(width: TreeHierarchy.actionColumnWidth),
          ],
        ],
      ),
    );

    if (renaming) return row;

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

class _ActionsInfoStrip extends StatelessWidget {
  const _ActionsInfoStrip({
    required this.depth,
    required this.guide,
    required this.action,
    required this.onEdit,
    required this.engine,
    required this.hasReminderTrailing,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final InventoryAction action;
  final VoidCallback onEdit;
  final InventoryEngine engine;
  final bool hasReminderTrailing;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: InventoryColors.mutedText,
        );
    final notes = action.notes?.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    Text(
                      AppStrings.actionOriginLabel(action.origin),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                    if (notes != null && notes.isNotEmpty)
                      Text(
                        notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    ReminderConsultationLabel(
                      engine: engine,
                      actionId: action.id,
                    ),
                  ],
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
    );
  }
}

class _ActionsRouletteRow extends StatelessWidget {
  const _ActionsRouletteRow({
    required this.depth,
    required this.guide,
    required this.saving,
    required this.rouletteTargets,
    required this.rouletteIndex,
    required this.onRouletteChanged,
    required this.onConfirm,
    required this.onClose,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final bool saving;
  final List<ActionsTargetOption> rouletteTargets;
  final int rouletteIndex;
  final ValueChanged<int> onRouletteChanged;
  final VoidCallback onConfirm;
  final VoidCallback onClose;

  static const _rouletteHeight = 34.0;
  static const _rouletteItemExtent = 17.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                  color: InventoryColors.titleAction,
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: _rouletteHeight + 12,
                child: Center(
                  child: SizedBox(
                    height: _rouletteHeight,
                    child: InventoryCompactRoulette(
                      itemCount: rouletteTargets.length,
                      selectedIndex:
                          rouletteIndex.clamp(0, rouletteTargets.length - 1),
                      enabled: !saving,
                      showChrome: false,
                      viewportHeight: _rouletteHeight,
                      itemExtent: _rouletteItemExtent,
                      semanticsLabel: AppStrings.actionTargetLabel,
                      labelForIndex: (index) =>
                          rouletteTargets[index].pathLabel,
                      onSelectedIndexChanged: onRouletteChanged,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.cancel,
                onPressed: saving ? null : onClose,
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: InventoryColors.petroleum,
                ),
              ),
            ),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              child: TreeTrailingButton(
                semanticsLabel: AppStrings.addAction,
                onPressed: saving ? null : onConfirm,
                child: const Icon(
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
