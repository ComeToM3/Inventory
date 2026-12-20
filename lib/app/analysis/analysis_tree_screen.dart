import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/domain/analysis/acquisition_aggregator.dart';
import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/permanent_roots.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../appearance/appearance_scope.dart';
import '../appearance/chromatic_harmony.dart';
import '../appearance/tree_zone_surface.dart';
import '../inventory_dialog.dart';
import '../inventory_messages.dart';
import '../inventory_node_leading.dart';
import '../inventory_ui.dart';
import '../tree/tree.dart';
import 'acquisition_consultation.dart';
import 'acquisition_editor_screen.dart';
import 'analysis_document_actions.dart';
import 'analysis_format.dart';
import 'analysis_move.dart';
import 'analysis_subject_screen.dart';
import 'analysis_tree_controller.dart';

/// Analyse, fifth space (V5-DEV-03): projection of the acquisition heritage
/// on the shared tree base. Since V5-DEV-05 the own structure is organized
/// here (groupings, elements, hosting, termination, deletion); a good keeps
/// its Biens identity, renamed and moved under the Biens rules.
class AnalysisTreeScreen extends StatefulWidget {
  const AnalysisTreeScreen({
    super.key,
    required this.controller,
    this.onOpenGoodSheet,
    this.onGoodsChanged,
  });

  final AnalysisTreeController controller;

  /// Opens the Bien sheet (rename, move, documents) of a good shown here.
  final Future<void> Function(String nodeId)? onOpenGoodSheet;

  /// A good was renamed or moved here: Biens keeps the same identity and
  /// must reread the levels it already shows.
  final VoidCallback? onGoodsChanged;

  @override
  State<AnalysisTreeScreen> createState() => AnalysisTreeScreenState();
}

const _pendingRowId = 'analysis-pending';

class AnalysisTreeScreenState extends State<AnalysisTreeScreen> {
  final _scrollController = ScrollController();
  final _ix = TreeInteractionCoordinator();
  final _listKey = GlobalKey();
  final _rowsKey = GlobalKey();
  final _rowKeys = <String, GlobalKey>{};
  late final _rowAnchor = TreeRowYAnchor(
    scrollController: _scrollController,
    listKey: _listKey,
    rowKeys: _rowKeys,
  );

  /// Path segment temporarily shown as a normal branch (ARB-16.4).
  String? _pathRevealId;
  var _repriseRetrying = false;

  final _quickName = TextEditingController();
  final _quickFocus = FocusNode();
  final _quickKey = GlobalKey();
  String? _draggingId;
  String? _hoverId;
  String? _tapNodeId;
  var _tapCount = 0;
  DateTime? _tapAt;

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _ix.removeListener(_onChanged);
    _ix.dispose();
    _scrollController.dispose();
    _quickName.dispose();
    _quickFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _ix.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant AnalysisTreeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }


  void _onChanged() {
    if (mounted) setState(() {});
  }

  bool get blocksSpaceSwipe => _ix.blocksSpaceSwipe;

  GlobalKey _rowKeyFor(String id) => _rowKeys.putIfAbsent(id, GlobalKey.new);

  void clearTransientUi() {
    _pathRevealId = null;
    _draggingId = null;
    _hoverId = null;
    if (!_ix.quickDraftBlocks) {
      _quickName.clear();
      _ix.closeQuick();
    }
    _ix.clearTransientUi();
    if (mounted) setState(() {});
  }

  /// Menu « Ajouter »: a grouping or an element under the Analyse root.
  Future<void> startRootCreation() async {
    final view = widget.controller.view;
    if (view == null) return;
    final type = await _chooseAnalysisType();
    if (type == null || !mounted) return;
    _openQuickCreate(
      parentId: PermanentRoots.analysisId,
      type: type,
      anchorId: PermanentRoots.analysisId,
    );
  }

  Future<NodeType?> _chooseAnalysisType() {
    return showInventoryDialog<NodeType>(
      context: context,
      builder: (context) => InventoryDialog(
        title: AppStrings.add,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text(AppStrings.analysisGrouping),
              onTap: () => Navigator.pop(context, NodeType.location),
            ),
            ListTile(
              title: const Text(AppStrings.analysisElement),
              onTap: () => Navigator.pop(context, NodeType.item),
            ),
          ],
        ),
        primary: InventoryDialogAction(
          label: AppStrings.cancel,
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _openQuickCreate({
    required String parentId,
    required NodeType type,
    required String anchorId,
  }) {
    if (_ix.quickDraftBlocks) return;
    widget.controller.expand(parentId);
    _quickName.clear();
    _ix.openQuickCreate(
      parentId: parentId,
      type: type,
      anchorId: anchorId,
      placement: TreeQuickPlacement.afterAnchor,
    );
    _quickFocus.requestFocus();
  }

  void _openQuickRename(InventoryNode node) {
    if (_ix.quickDraftBlocks) return;
    _ix.closeSwipe();
    _quickName
      ..text = node.name
      ..selection = TextSelection(baseOffset: 0, extentOffset: node.name.length);
    _ix.openQuickRename(nodeId: node.id, type: node.type, original: node.name);
    _quickFocus.requestFocus();
  }

  Future<void> _submitQuick() async {
    if (_ix.quickSaving) return;
    final name = _quickName.text.trim();
    if (name.isEmpty) return;
    final renameId = _ix.quickRenameId;
    if (renameId != null && _ix.quickRenameOriginal == name) {
      _closeQuick();
      return;
    }
    _ix.setQuickSaving(true);
    try {
      final engine = widget.controller.engine;
      if (renameId != null) {
        await engine.renameNode(renameId, name);
        if (widget.controller.view?.nodes[renameId]?.space ==
            InventorySpace.goods) {
          widget.onGoodsChanged?.call();
        }
      } else {
        final parentId = _ix.quickParentId!;
        final type = _ix.quickType ?? NodeType.item;
        final parent = widget.controller.view?.nodes[parentId];
        if (type == NodeType.location) {
          await engine.createAnalysisGroup(
            name,
            parentId: parentId == PermanentRoots.analysisId ? null : parentId,
          );
        } else if (parent != null &&
            parent.space == InventorySpace.goods &&
            parent.type.isItem) {
          await engine.createAnalysisItem(name, hostNodeId: parentId);
        } else {
          await engine.createAnalysisItem(name, parentId: parentId);
        }
      }
      if (!mounted) return;
      _closeQuick();
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(context, _analysisWriteError(error));
    } finally {
      _ix.setQuickSaving(false);
    }
  }

  void _closeQuick() {
    _quickFocus.unfocus();
    _quickName.clear();
    _ix.closeQuick();
  }

  String _analysisWriteError(InventoryException error) => switch (error.code) {
    InventoryErrorCode.nodeHasChildren => AppStrings.cannotDeleteWithChildren,
    InventoryErrorCode.spaceMismatch ||
    InventoryErrorCode.invalidAnalysisHost ||
    InventoryErrorCode.parentCannotContain ||
    InventoryErrorCode.permanentRootRejectsSimpleItem =>
      AppStrings.analysisMoveIncompatible,
    InventoryErrorCode.nodeNotFound ||
    InventoryErrorCode.nodeInactive => AppStrings.nodeUnavailable,
    _ => AppStrings.deleteError,
  };

  List<TreeSwipeAction> _leadingActions(AnalysisNodeRow row) {
    final role = row.role;
    if (role != AnalysisRole.member &&
        role != AnalysisRole.grouping &&
        role != AnalysisRole.element) {
      return const [];
    }
    final node = row.node;
    return [
      TreeSwipeAction(
        semanticsLabel: AppStrings.rename,
        icon: Icons.drive_file_rename_outline,
        onPressed: () => _openQuickRename(node),
      ),
      if (role == AnalysisRole.element)
        TreeSwipeAction(
          semanticsLabel: AppStrings.finishEntry,
          icon: Icons.flag_outlined,
          onPressed: () => unawaited(_endElement(node)),
        ),
      TreeSwipeAction(
        semanticsLabel: AppStrings.analysisMove,
        icon: Icons.drive_file_move_outline,
        onPressed: () => unawaited(_moveNode(node)),
      ),
      if (role != AnalysisRole.member)
        TreeSwipeAction(
          semanticsLabel: AppStrings.delete,
          icon: Icons.delete_outline,
          onPressed: () => unawaited(_deleteAnalysisNode(row)),
        ),
    ];
  }

  Future<void> _moveNode(InventoryNode node) async {
    _ix.closeSwipe();
    final view = widget.controller.view;
    if (view == null) return;
    final destination = await showAnalysisMovePicker(
      context,
      view: view,
      nodeId: node.id,
    );
    if (destination == null || !mounted) return;
    try {
      await widget.controller.engine.moveFromAnalysis(node.id, destination);
      if (node.space == InventorySpace.goods) widget.onGoodsChanged?.call();
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(context, _analysisWriteError(error));
    }
  }

  Future<void> _endElement(InventoryNode node) async {
    _ix.closeSwipe();
    final confirmed = await confirmInventoryAction(
      context,
      title: AppStrings.analysisEndTitle,
      message: '« ${inventoryDisplayName(node.name)} »\n\n'
          '${AppStrings.analysisEndBody}',
      confirmLabel: AppStrings.finishEntry,
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.controller.engine.endAnalysisItem(node.id);
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.analysisEndSuccess);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(
        context,
        error.code == InventoryErrorCode.nodeHasChildren
            ? AppStrings.analysisEndHasChildren
            : _analysisWriteError(error),
      );
    }
  }

  Future<void> _deleteAnalysisNode(AnalysisNodeRow row) async {
    _ix.closeSwipe();
    final node = row.node;
    NodeDeletionImpact impact = const NodeDeletionImpact();
    try {
      impact = await widget.controller.engine.readDeletionImpact(node.id);
    } catch (_) {}
    if (!mounted) return;
    final consequences = impact.isEmpty
        ? ''
        : '\n\n${AppStrings.deletionImpact(impact)}';
    final confirmed = await confirmInventoryDeletion(
      context,
      title: AppStrings.confirmDelete,
      message: '${AppStrings.deleteConfirmation}\n\n'
          '« ${inventoryDisplayName(node.name)} »$consequences',
      hasUserDetails: impact.removedAcquisitions > 0 || impact.keptDocuments > 0,
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.controller.engine.deleteNodePermanently(node.id);
      if (!mounted) return;
      showInventoryMessage(context, AppStrings.deleteSuccess);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(context, _analysisWriteError(error));
    }
  }

  Future<void> _dropOn(String destinationId) async {
    final dragged = _draggingId;
    setState(() {
      _draggingId = null;
      _hoverId = null;
    });
    if (dragged == null || dragged == destinationId) return;
    final view = widget.controller.view;
    if (view == null) return;
    if (!analysisMoveAllowed(view, dragged, destinationId)) {
      // Sibling drop reorders the Analyse nodes shown under the same parent.
      final parent = view.projection.projectedParentOf(dragged);
      if (parent != null &&
          parent == view.projection.projectedParentOf(destinationId) &&
          view.nodes[dragged]?.space == InventorySpace.analysis &&
          view.nodes[destinationId]?.space == InventorySpace.analysis) {
        final ids = [
          for (final child in view.childrenOf(parent))
            if (child.space == InventorySpace.analysis) child.id,
        ];
        ids.remove(dragged);
        final at = ids.indexOf(destinationId);
        ids.insert(at < 0 ? ids.length : at, dragged);
        try {
          await widget.controller.engine.reorderAnalysisDisplay(
            displayParentId: parent,
            orderedIds: ids,
          );
        } on InventoryException catch (error) {
          if (!mounted) return;
          showInventoryMessage(context, _analysisWriteError(error));
        }
        return;
      }
      showInventoryMessage(context, AppStrings.analysisMoveIncompatible);
      return;
    }
    try {
      await widget.controller.engine.moveFromAnalysis(dragged, destinationId);
      if (view.nodes[dragged]?.space == InventorySpace.goods) {
        widget.onGoodsChanged?.call();
      }
      widget.controller.expand(destinationId);
    } on InventoryException catch (error) {
      if (!mounted) return;
      showInventoryMessage(context, _analysisWriteError(error));
    }
  }

  bool _canCreateUnder(AnalysisNodeRow row) =>
      row.role == AnalysisRole.grouping ||
      ((row.role == AnalysisRole.member || row.role == AnalysisRole.host) &&
          row.node.type.isItem);

  void _onTripleOrPress(InventoryNode node, AnalysisRole role, Duration held) {
    if (held < TreeGesturePolicy.mediumPress) {
      final now = DateTime.now();
      final same = _tapNodeId == node.id &&
          _tapAt != null &&
          now.difference(_tapAt!) <= TreeGesturePolicy.tripleGap;
      _tapCount = same ? _tapCount + 1 : 1;
      _tapNodeId = node.id;
      _tapAt = now;
      if (_tapCount >= 3 &&
          (role == AnalysisRole.grouping || role == AnalysisRole.element)) {
        _tapCount = 0;
        final parent = widget.controller.view?.projection.projectedParentOf(
          node.id,
        );
        if (parent != null) {
          _openQuickCreate(
            parentId: parent,
            type: node.type,
            anchorId: node.id,
          );
        }
        return;
      }
    }
    _onNodePress(node, held);
  }

  void _toggleInfo(String id) {
    _clearPathRevealUnless(id);
    unawaited(_rowAnchor.runKeeping(id, () async => _ix.toggleInfo(id)));
  }

  void _onNodePress(InventoryNode node, Duration held) {
    if (held >= TreeGesturePolicy.longPress) return;
    if (held >= TreeGesturePolicy.mediumPress) {
      if (!_ix.infoOpenFor(node.id)) _toggleInfo(node.id);
      return;
    }
    _clearPathRevealUnless(node.id);
    if (!widget.controller.hasExpandableContent(node.id)) {
      // A leaf has nothing to unfold: a tap consults it, as in Biens.
      _toggleInfo(node.id);
      return;
    }
    unawaited(
      _rowAnchor.runKeeping(
        node.id,
        () async => widget.controller.toggleExpanded(node.id),
      ),
    );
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
    final revealed = _pathRevealId;
    if (revealed == null || revealed == keepId) return;
    unawaited(
      _rowAnchor.runKeeping(keepId ?? revealed, () async {
        if (!mounted) return;
        setState(() => _pathRevealId = null);
      }),
    );
  }

  Future<void> _retryReprise() async {
    if (_repriseRetrying) return;
    setState(() => _repriseRetrying = true);
    final ok = await widget.controller.retryReprise();
    if (!mounted) return;
    setState(() => _repriseRetrying = false);
    if (!ok) showInventoryMessage(context, AppStrings.analysisRepriseRetryFailed);
  }

  void _openAcquisition(AnalysisView view, String acquisitionId, String? nodeId) {
    unawaited(
      AcquisitionConsultationScreen.open(
        context,
        engine: widget.controller.engine,
        view: view,
        acquisitionId: acquisitionId,
        focusNodeId: nodeId,
      ),
    );
  }

  void _openDocument(DocumentRecord document) {
    unawaited(openAnalysisDocument(context, document));
  }

  void _openSubject(AnalysisView view, String nodeId) {
    unawaited(
      AnalysisSubjectScreen.open(
        context,
        engine: widget.controller.engine,
        nodeId: nodeId,
        view: view,
        onOpenGoodSheet: widget.onOpenGoodSheet,
      ),
    );
  }

  void _newAcquisition(
    AnalysisView view, {
    String? subjectNodeId,
    List<DocumentRecord> documents = const [],
  }) {
    unawaited(() async {
      final id = await AcquisitionEditorScreen.open(
        context,
        engine: widget.controller.engine,
        view: view,
        subjectNodeId: subjectNodeId,
        documents: documents,
      );
      if (id == null || !mounted) return;
      _openAcquisition(widget.controller.view ?? view, id, subjectNodeId);
    }());
  }

  /// [nodeId]: the element whose consultation shows the document, whose
  /// association « Dissocier » removes; none in « À traiter ».
  void _documentActions(
    AnalysisView view,
    DocumentRecord document, {
    String? nodeId,
  }) {
    String? linkId;
    if (nodeId != null) {
      for (final link in view.snapshot.links) {
        if (link.documentId == document.id && link.nodeId == nodeId) {
          linkId = link.id;
        }
      }
    }
    unawaited(
      showAnalysisDocumentActions(
        context,
        engine: widget.controller.engine,
        view: view,
        document: document,
        linkId: linkId,
        onPrepareAcquisition: (document) async => _newAcquisition(
          view,
          subjectNodeId: nodeId,
          documents: [document],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final view = controller.view;
    if (view == null) {
      if (controller.hasError) {
        return TreeEmptyMessage(
          message: AppStrings.analysisReadError,
          action: TextButton(
            onPressed: () => unawaited(controller.reload()),
            child: const Text(AppStrings.retry),
          ),
        );
      }
      return const Center(
        child: CircularProgressIndicator(
          semanticsLabel: AppStrings.inventoryLoading,
        ),
      );
    }

    final banner = view.repriseCompleted
        ? null
        : _RepriseBanner(
            busy: _repriseRetrying,
            onRetry: () => unawaited(_retryReprise()),
          );
    final Widget body;
    if (view.nodes[view.rootId] == null) {
      body = const TreeEmptyMessage(message: AppStrings.analysisEmpty);
    } else {
      body = _buildTree(context, view);
    }
    if (banner == null) return body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [banner, Expanded(child: body)],
    );
  }

  Widget _buildTree(BuildContext context, AnalysisView view) {
    final controller = widget.controller;
    final rows = controller.visibleRows;
    final slots = _condense(rows);
    final appearance = AppearanceScope.colorsOf(context);
    final zoneSpans = TreeZoneLayout.computeEntries(
      entries: [
        for (final slot in slots)
          switch (slot) {
            _NodeSlot(:final row) => TreeZoneLayoutEntry(
              zoneNode: row.node,
              depth: row.depth,
            ),
            _PathSlot(:final nodes, :final depth) => TreeZoneLayoutEntry(
              zoneNode: nodes.last,
              depth: depth,
              nestBoost: nodes.length - 1,
            ),
            _PendingSlot(:final depth) => TreeZoneLayoutEntry(
              zoneNode: null,
              depth: depth,
            ),
          },
      ],
      roleFor: (node) => chromaticRoleFor(
        node: node,
        isActionLeaf: false,
        directChildren: controller.cachedChildren(node.id),
      ),
    );
    final slotDepths = [for (final slot in slots) slot.depth];

    Widget buildSlot(int index) {
      final slot = slots[index];
      final guide = TreeHierarchy.guideForDepth(
        slot.depth,
        slotDepths.sublist(index + 1),
      );
      switch (slot) {
        case _PathSlot(:final nodes, :final depth):
          final value = AnalysisCompactValue.of(
            controller.branchCost(nodes.last.id),
          );
          return KeyedSubtree(
            key: _rowKeyFor('path-${nodes.map((n) => n.id).join('.')}'),
            child: TreePathRow(
              nodes: nodes,
              depth: depth,
              guide: guide,
              childCountFor: controller.directChildCount,
              directChildrenFor: controller.cachedChildren,
              onSegmentTap: _revealPathNode,
              value: _CompactValueText(value: value),
              valueLabel: value.isEmpty ? null : value.semantics,
            ),
          );
        case _PendingSlot(:final depth, :final count):
          final infoOpen = _ix.infoOpenFor(_pendingRowId);
          return KeyedSubtree(
            key: _rowKeyFor(_pendingRowId),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PendingRow(
                  depth: depth,
                  guide: guide,
                  count: count,
                  onPress: (held) {
                    if (held >= TreeGesturePolicy.longPress) return;
                    _toggleInfo(_pendingRowId);
                  },
                ),
                if (infoOpen)
                  _InfoStrip(
                    depth: depth,
                    guide: guide,
                    accent: InventoryColors.mutedText,
                    child: _PendingConsultation(
                      view: view,
                      onOpenDocument: _openDocument,
                      onDocumentActions: (d) => _documentActions(view, d),
                    ),
                  ),
              ],
            ),
          );
        case _NodeSlot(:final row):
          final node = row.node;
          final infoOpen = _ix.infoOpenFor(node.id);
          final count = controller.directChildCount(node.id) ?? 0;
          final leading = _leadingActions(row);
          final renaming = _ix.quickRenameId == node.id;
          final creatingHere =
              _ix.quickCreateOpen && _ix.quickParentId == node.id;
          Widget line;
          if (renaming) {
            line = TreeQuickEntryRow(
              key: _quickKey,
              depth: row.depth,
              guide: guide,
              icon: InventoryNodeLeading(
                node: node,
                color: InventoryColors.strong,
                directChildren: controller.cachedChildren(node.id),
              ),
              titleColor: InventoryColors.strong,
              attachmentColor: treeGuideAccentForTitle(
                inventoryLegacyTitleColorForNode(node),
              ),
              hintText: node.name,
              controller: _quickName,
              focusNode: _quickFocus,
              saving: _ix.quickSaving,
              onSubmit: () => unawaited(_submitQuick()),
              onClose: _closeQuick,
            );
          } else {
            line = _AnalysisRow(
              node: node,
              role: row.role,
              depth: row.depth,
              guide: guide,
              expanded: controller.isExpanded(node.id),
              childCount: count > 0 ? count : null,
              directChildren: controller.cachedChildren(node.id),
              value: AnalysisCompactValue.of(controller.branchCost(node.id)),
              onPress: (held) => _onTripleOrPress(node, row.role, held),
              onMediumHold: () => _toggleInfo(node.id),
              trailing: _canCreateUnder(row)
                  ? TreeTrailingButton(
                      semanticsLabel: AppStrings.add,
                      onPressed: () async {
                        final type = row.role == AnalysisRole.grouping
                            ? await _chooseAnalysisType()
                            : NodeType.item;
                        if (type == null || !mounted) return;
                        _openQuickCreate(
                          parentId: node.id,
                          type: type,
                          anchorId: node.id,
                        );
                      },
                      child: const TreeStrokePlusIcon(),
                    )
                  : null,
            );
            if (leading.isNotEmpty) {
              line = TreeSwipeRow(
                offset: _ix.swipeNodeId == node.id ? _ix.swipeOffset : 0,
                enabled: _draggingId == null,
                leading: leading,
                trailing: const [],
                onSwipeStart: () => _ix.beginSwipe(node.id),
                onSwipeUpdate: (dx) {
                  if (_ix.swipeNodeId != node.id) return;
                  final extent =
                      leading.length * TreeGesturePolicy.swipeActionSlot;
                  _ix.updateSwipeOffset(
                    (_ix.swipeOffset + dx).clamp(0, extent),
                  );
                },
                onSwipeEnd: () {
                  if (_ix.swipeNodeId != node.id) return;
                  final extent =
                      leading.length * TreeGesturePolicy.swipeActionSlot;
                  if (_ix.swipeOffset >= extent / 2) {
                    _ix.settleSwipe(openNodeId: node.id, offset: extent);
                  } else {
                    _ix.settleSwipe(openNodeId: null, offset: 0);
                  }
                },
                child: line,
              );
            }
            if (row.role == AnalysisRole.member ||
                row.role == AnalysisRole.grouping ||
                row.role == AnalysisRole.element) {
              line = LongPressDraggable<String>(
                data: node.id,
                delay: TreeGesturePolicy.longPress,
                onDragStarted: () => setState(() => _draggingId = node.id),
                onDragEnd: (_) => setState(() {
                  _draggingId = null;
                  _hoverId = null;
                }),
                feedback: Material(
                  color: Colors.transparent,
                  child: Text(inventoryDisplayName(node.name)),
                ),
                child: line,
              );
            }
            final dropChild = line;
            line = DragTarget<String>(
              onWillAcceptWithDetails: (details) {
                setState(() => _hoverId = node.id);
                return details.data != node.id;
              },
              onLeave: (_) {
                if (_hoverId == node.id) setState(() => _hoverId = null);
              },
              onAcceptWithDetails: (details) => unawaited(_dropOn(node.id)),
              builder: (context, candidate, rejected) => DecoratedBox(
                decoration: BoxDecoration(
                  border: _hoverId == node.id && _draggingId != null
                      ? Border.all(color: InventoryColors.accent)
                      : null,
                ),
                child: dropChild,
              ),
            );
          }
          return KeyedSubtree(
            key: _rowKeyFor(node.id),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                line,
                if (creatingHere)
                  TreeQuickEntryRow(
                    key: _quickKey,
                    depth: row.depth + 1,
                    guide: guide,
                    icon: Icon(
                      _ix.quickType == NodeType.location
                          ? Icons.folder_outlined
                          : Icons.label_outline,
                      size: 18,
                    ),
                    titleColor: InventoryColors.strong,
                    attachmentColor: InventoryColors.accent,
                    hintText: _ix.quickType == NodeType.location
                        ? AppStrings.analysisGroupingExample
                        : AppStrings.analysisElementExample,
                    controller: _quickName,
                    focusNode: _quickFocus,
                    saving: _ix.quickSaving,
                    onSubmit: () => unawaited(_submitQuick()),
                    onClose: _closeQuick,
                  ),
                if (infoOpen && !renaming)
                  _InfoStrip(
                    depth: row.depth,
                    guide: guide,
                    accent: treeGuideAccentForTitle(
                      inventoryLegacyTitleColorForNode(node),
                    ),
                    child: row.role == AnalysisRole.root
                        ? _RootConsultation(view: view)
                        : _NodeConsultation(
                            view: view,
                            node: node,
                            role: row.role,
                            ownCost: controller.ownCost(node.id),
                            branchCost: controller.branchCost(node.id),
                            hasChildren: row.hasChildren,
                            onOpenAcquisition: (id) =>
                                _openAcquisition(view, id, node.id),
                            onOpenDocument: _openDocument,
                            onDocumentActions: (d) =>
                                _documentActions(view, d, nodeId: node.id),
                            onOpenSubject: () => _openSubject(view, node.id),
                            onNewAcquisition: () =>
                                _newAcquisition(view, subjectNodeId: node.id),
                          ),
                  ),
              ],
            ),
          );
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(8, 8, 8, 88);
        final priceColW = MediaQuery.textScalerOf(
          context,
        ).scale(TreeHierarchy.priceColumnWidth);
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
                    notification.direction != ScrollDirection.idle &&
                    _ix.infoOpen) {
                  _ix.closeInfo();
                }
                return false;
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0.0,
                      constraints.maxHeight - padding.vertical,
                    ),
                  ),
                  child: TreeEmptySpaceTap(
                    rowsKey: _rowsKey,
                    onTapEmpty: clearTransientUi,
                    child: TreeRestingAlign(
                      allowRecenter: true,
                      child: TreeZoneSurfaceBody(
                        key: _rowsKey,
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
          ),
        );
      },
    );
  }

  /// Structure only (Biens ancestors, own groupings) may be condensed into a
  /// path; a node carrying acquisitions always keeps its own line.
  bool _isPathEligible(AnalysisNodeRow row) {
    if (row.role != AnalysisRole.ancestor &&
        row.role != AnalysisRole.grouping) {
      return false;
    }
    if (row.node.id == _pathRevealId) return false;
    if (_ix.infoOpenFor(row.node.id)) return false;
    return true;
  }

  List<_Slot> _condense(List<AnalysisTreeRow> rows) {
    int depthOf(int index) => rows[index].depth;
    final runs = TreePathCompaction.condense(
      rowCount: rows.length,
      depthOf: depthOf,
      canJoin: (index) {
        final row = rows[index];
        return row is AnalysisNodeRow &&
            _isPathEligible(row) &&
            !TreePathCompaction.mustStandAlone(
              index: index,
              rowCount: rows.length,
              depthOf: depthOf,
              isExpanded: (_) => widget.controller.isExpanded(row.node.id),
              isPassThrough: (child) {
                final next = rows[child];
                return next is AnalysisNodeRow &&
                    (next.role == AnalysisRole.ancestor ||
                        next.role == AnalysisRole.grouping);
              },
            );
      },
    );
    return [
      for (final run in runs)
        if (run.isPath)
          _PathSlot(
            nodes: List.unmodifiable([
              for (var k = run.start; k < run.end; k++)
                (rows[k] as AnalysisNodeRow).node,
            ]),
            depth: rows[run.start].depth,
          )
        else
          switch (rows[run.start]) {
            final AnalysisNodeRow row => _NodeSlot(row),
            AnalysisPendingRow(:final depth, :final count) => _PendingSlot(
              depth: depth,
              count: count,
            ),
          },
    ];
  }
}

sealed class _Slot {
  const _Slot();

  int get depth;
}

final class _NodeSlot extends _Slot {
  const _NodeSlot(this.row);

  final AnalysisNodeRow row;

  @override
  int get depth => row.depth;
}

final class _PathSlot extends _Slot {
  const _PathSlot({required this.nodes, required this.depth});

  final List<InventoryNode> nodes;

  @override
  final int depth;
}

final class _PendingSlot extends _Slot {
  const _PendingSlot({required this.depth, required this.count});

  @override
  final int depth;
  final int count;
}

/// Zone B label: rounded amount and its markers; uncertain reads in the
/// alert color, nothing known in muted text.
class _CompactValueText extends StatelessWidget {
  const _CompactValueText({required this.value});

  final AnalysisCompactValue value;

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    final uncertain = value.text.contains('?');
    final unknown = value.text.startsWith('—');
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value.text,
          maxLines: 1,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: unknown
                ? InventoryColors.mutedText
                : uncertain
                ? InventoryColors.alert
                : InventoryColors.strong,
          ),
        ),
      ),
    );
  }
}

class _AnalysisRow extends StatelessWidget {
  const _AnalysisRow({
    required this.node,
    required this.role,
    required this.depth,
    required this.guide,
    required this.expanded,
    required this.childCount,
    required this.directChildren,
    required this.value,
    required this.onPress,
    required this.onMediumHold,
    this.trailing,
  });

  final InventoryNode node;
  final AnalysisRole role;
  final int depth;
  final TreeHierarchyGuideData guide;
  final bool expanded;
  final int? childCount;
  final List<InventoryNode>? directChildren;
  final AnalysisCompactValue value;
  final ValueChanged<Duration> onPress;
  final VoidCallback onMediumHold;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final structural =
        role == AnalysisRole.root ||
        role == AnalysisRole.ancestor ||
        role == AnalysisRole.grouping;
    final pad = structural
        ? TreeHierarchy.locationVerticalPadding(expanded: expanded)
        : TreeHierarchy.contentVerticalPadding;
    const fontSize = TreeHierarchy.titleFontSize;
    final appearance = AppearanceScope.colorsOf(context);
    final titleColor = inventoryTitleColorForNode(
      node,
      appearance: appearance,
      directChildren: directChildren,
    );
    final name = inventoryDisplayName(node.name);
    final label = [
      name,
      if (childCount != null) AppStrings.contentCount(childCount!),
      if (!value.isEmpty) value.semantics,
    ].join(', ');
    final expandable = childCount != null;
    // The + stays outside the row semantics and the press detector, like
    // Biens: otherwise the label is excluded and a tap also presses the row.
    return Row(
      children: [
        Expanded(
          child: Semantics(
            container: true,
            label: label,
            expanded: expandable ? expanded : null,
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
                      const TreeUnconsultedIndicator(visible: false),
                      TreeHierarchyGutter(
                        depth: depth,
                        guide: guide,
                        attachmentColor: treeGuideAccentForTitle(
                          inventoryLegacyTitleColorForNode(node),
                        ),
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
                                      fontStyle: inventoryTitleFontStyle(node),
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
                      SizedBox(
                        width: MediaQuery.textScalerOf(
                          context,
                        ).scale(TreeHierarchy.priceColumnWidth),
                        child: Center(child: _CompactValueText(value: value)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: TreeHierarchy.actionColumnWidth,
          height: TreeHierarchy.minRowHeight,
          child: trailing,
        ),
      ],
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow({
    required this.depth,
    required this.guide,
    required this.count,
    required this.onPress,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final int count;
  final ValueChanged<Duration> onPress;

  @override
  Widget build(BuildContext context) {
    final color = InventoryColors.mutedText;
    final label =
        '${AppStrings.analysisPending} ${AppStrings.contentCount(count)}';
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: TreeRowPressDetector(
        onPress: onPress,
        onMediumHold: () => onPress(TreeGesturePolicy.mediumPress),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TreeUnconsultedIndicator(visible: false),
                TreeHierarchyGutter(
                  depth: depth,
                  guide: guide,
                  attachmentColor: color,
                  icon: Icon(
                    Icons.inbox_outlined,
                    size: InventoryNodeLeading.size,
                    color: color,
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: TreeHierarchy.titleFontSize,
                        color: color,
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
        ),
      ),
    );
  }
}

/// Consultation sub-line under a row: one hierarchy step of indent, the
/// row's guide continued, then the content (shared sub-line geometry).
class _InfoStrip extends StatelessWidget {
  const _InfoStrip({
    required this.depth,
    required this.guide,
    required this.accent,
    required this.child,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final Color accent;
  final Widget child;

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
                    attachmentColor: accent,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8, right: 8),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(fontSize: 13),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _totalsText(CurrencyTotals totals) => totals.isEmpty
    ? AppStrings.analysisNoAmount
    : describeAnalysisTotals(totals).join(' ; ');

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: TextStyle(color: InventoryColors.mutedText),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.alert = false});

  final String text;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontStyle: alert ? null : FontStyle.italic,
          color: alert ? InventoryColors.alert : InventoryColors.mutedText,
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _NodeConsultation extends StatelessWidget {
  const _NodeConsultation({
    required this.view,
    required this.node,
    required this.role,
    required this.ownCost,
    required this.branchCost,
    required this.hasChildren,
    required this.onOpenAcquisition,
    required this.onOpenDocument,
    required this.onDocumentActions,
    required this.onOpenSubject,
    required this.onNewAcquisition,
  });

  final AnalysisView view;
  final InventoryNode node;
  final AnalysisRole role;
  final CurrencyTotals ownCost;
  final CurrencyTotals branchCost;
  final bool hasChildren;
  final ValueChanged<String> onOpenAcquisition;
  final ValueChanged<DocumentRecord> onOpenDocument;
  final ValueChanged<DocumentRecord> onDocumentActions;
  final VoidCallback onOpenSubject;
  final VoidCallback onNewAcquisition;

  @override
  Widget build(BuildContext context) {
    final carries = role == AnalysisRole.member || role == AnalysisRole.element;
    final acquisitions = carries
        ? view.acquisitionsOf(node.id)
        : const <AcquisitionRecord>[];
    final documents = view.documentsOfNode(node.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (carries) _Line(AppStrings.analysisOwnCost, _totalsText(ownCost)),
        if (hasChildren || !carries)
          _Line(AppStrings.analysisBranchCost, _totalsText(branchCost)),
        _Note(switch (role) {
          AnalysisRole.member ||
          AnalysisRole.element ||
          AnalysisRole.root => AppStrings.analysisCostNote,
          AnalysisRole.host => AppStrings.analysisHostNote,
          AnalysisRole.ancestor => AppStrings.analysisAncestorNote,
          AnalysisRole.grouping => AppStrings.analysisGroupingNote,
        }),
        if (acquisitions.isNotEmpty) ...[
          _Heading('${AppStrings.analysisAcquisitions} (${acquisitions.length})'),
          for (final acquisition in acquisitions)
            AnalysisAcquisitionTile(
              view: view,
              acquisition: acquisition,
              nodeId: node.id,
              onTap: () => onOpenAcquisition(acquisition.id),
            ),
        ],
        if (documents.isNotEmpty) ...[
          _Heading('${AppStrings.analysisDocuments} (${documents.length})'),
          for (final document in documents)
            AnalysisDocumentTile(
              document: document,
              onOpen: onOpenDocument,
              onActions: onDocumentActions,
            ),
        ],
        if (view.snapshot.nodes[node.id]?.isAcquisitionSubject ?? false)
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: onOpenSubject,
                child: const Text(AppStrings.analysisOpenSubject),
              ),
              TextButton(
                onPressed: onNewAcquisition,
                child: const Text(AppStrings.analysisNewAcquisition),
              ),
            ],
          ),
      ],
    );
  }
}

/// Root of Analyse: the active total and what surrounds it, per currency.
class _RootConsultation extends StatelessWidget {
  const _RootConsultation({required this.view});

  final AnalysisView view;

  @override
  Widget build(BuildContext context) {
    final aggregator = view.aggregator;
    final active = aggregator.activeSpending();
    final unassigned = aggregator.unassignedSpending();
    final historical = aggregator.historicalSpending();
    final cumulative = aggregator.cumulativeSpending();
    final undated = aggregator.undatedSpending();
    final lastRun = view.repriseJournal?['last_run'];
    final withoutGood = lastRun is Map ? lastRun['events_without_good'] : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Line(AppStrings.analysisActiveLines, _totalsText(active.activeLines)),
        if (!active.historicalLines.isEmpty)
          _Line(
            AppStrings.analysisHistoricalLinesInActive,
            _totalsText(active.historicalLines),
          ),
        if (!active.unattributedLines.isEmpty)
          _Line(
            AppStrings.analysisUnattributedLines,
            _totalsText(active.unattributedLines),
          ),
        if (!active.nonVentilated.isEmpty)
          _Line(
            AppStrings.analysisNonVentilated,
            _totalsText(active.nonVentilated),
          ),
        _Line(AppStrings.analysisActiveTotal, _totalsText(active.total)),
        if (!unassigned.total.isEmpty)
          _Line(
            AppStrings.analysisUnassignedTotal,
            _totalsText(unassigned.total),
          ),
        if (!historical.total.isEmpty)
          _Line(
            AppStrings.analysisHistoricalTotal,
            _totalsText(historical.total),
          ),
        _Line(AppStrings.analysisCumulativeTotal, _totalsText(cumulative.total)),
        if (!undated.total.isEmpty)
          _Line(AppStrings.analysisUndatedTotal, _totalsText(undated.total)),
        const _Note(AppStrings.analysisCostNote),
        if (!view.repriseCompleted)
          const _Note(AppStrings.analysisRepriseIncomplete, alert: true),
        if (withoutGood is int && withoutGood > 0)
          _Note(AppStrings.analysisRepriseEventsWithoutGood(withoutGood)),
      ],
    );
  }
}

class _PendingConsultation extends StatelessWidget {
  const _PendingConsultation({
    required this.view,
    required this.onOpenDocument,
    required this.onDocumentActions,
  });

  final AnalysisView view;
  final ValueChanged<DocumentRecord> onOpenDocument;
  final ValueChanged<DocumentRecord> onDocumentActions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Note(AppStrings.analysisPendingNote),
        for (final document in view.pendingDocuments)
          AnalysisDocumentTile(
            document: document,
            onOpen: onOpenDocument,
            onActions: onDocumentActions,
          ),
      ],
    );
  }
}

/// The reprise of existing purchases failed: Analyse says it may be
/// incomplete and offers to run it again.
class _RepriseBanner extends StatelessWidget {
  const _RepriseBanner({required this.busy, required this.onRetry});

  final bool busy;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: InventoryColors.alert.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: InventoryColors.alert),
            const SizedBox(width: 12),
            const Expanded(child: Text(AppStrings.analysisRepriseIncomplete)),
            TextButton(
              onPressed: busy ? null : onRetry,
              child: const Text(AppStrings.analysisRepriseRetry),
            ),
          ],
        ),
      ),
    );
  }
}
