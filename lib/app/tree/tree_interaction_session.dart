import '../../core/domain/inventory_models.dart';

enum TreeQuickPlacement { afterAnchor, firstChildOfParent }

/// Immutable snapshot of transient tree interactions (not geometry, not DB).
class TreeInteractionSession {
  const TreeInteractionSession({
    this.infoOpenId,
    this.swipeNodeId,
    this.swipeOffset = 0,
    this.rowSwipeActive = false,
    this.pointerOnSwipeable = false,
    this.quickParentId,
    this.quickType,
    this.quickAnchorId,
    this.quickPlacement,
    this.quickRenameId,
    this.quickCents = 0,
    this.quickSaving = false,
    this.draftNonEmpty = false,
    this.valuationNodeId,
    this.valuationCents = 0,
    this.valuationSaving = false,
    this.draggingId,
    this.pressArmed = false,
    this.moving = false,
    this.tapNodeId,
    this.tapCount = 0,
    this.tapAt,
    this.pendingNavNodeId,
  });

  final String? infoOpenId;
  final String? swipeNodeId;
  final double swipeOffset;
  final bool rowSwipeActive;
  final bool pointerOnSwipeable;

  final String? quickParentId;
  final NodeType? quickType;
  final String? quickAnchorId;
  final TreeQuickPlacement? quickPlacement;
  final String? quickRenameId;
  final int quickCents;
  final bool quickSaving;

  /// True when the quick field holds non-empty trimmed text (create or rename).
  final bool draftNonEmpty;

  final String? valuationNodeId;
  final int valuationCents;
  final bool valuationSaving;

  final String? draggingId;
  final bool pressArmed;
  final bool moving;

  final String? tapNodeId;
  final int tapCount;
  final DateTime? tapAt;
  final String? pendingNavNodeId;

  bool get infoOpen => infoOpenId != null;
  bool get swipeOpen =>
      swipeNodeId != null || swipeOffset != 0 || rowSwipeActive;
  bool get quickOpen => quickParentId != null || quickRenameId != null;
  bool get quickCreateOpen => quickParentId != null;
  bool get quickRenameOpen => quickRenameId != null;
  bool get valuationEditing => valuationNodeId != null;
  bool get isDragging => draggingId != null || pressArmed;

  bool get blocksSpaceSwipe =>
      isDragging || rowSwipeActive || swipeNodeId != null || pointerOnSwipeable;

  bool infoOpenFor(String id) => infoOpenId == id;

  TreeInteractionSession copyWith({
    String? infoOpenId,
    bool clearInfo = false,
    String? swipeNodeId,
    bool clearSwipeNode = false,
    double? swipeOffset,
    bool? rowSwipeActive,
    bool? pointerOnSwipeable,
    String? quickParentId,
    bool clearQuickParent = false,
    NodeType? quickType,
    bool clearQuickType = false,
    String? quickAnchorId,
    bool clearQuickAnchor = false,
    TreeQuickPlacement? quickPlacement,
    bool clearQuickPlacement = false,
    String? quickRenameId,
    bool clearQuickRename = false,
    int? quickCents,
    bool? quickSaving,
    bool? draftNonEmpty,
    String? valuationNodeId,
    bool clearValuation = false,
    int? valuationCents,
    bool? valuationSaving,
    String? draggingId,
    bool clearDragging = false,
    bool? pressArmed,
    bool? moving,
    String? tapNodeId,
    bool clearTapNode = false,
    int? tapCount,
    DateTime? tapAt,
    bool clearTapAt = false,
    String? pendingNavNodeId,
    bool clearPendingNav = false,
  }) {
    return TreeInteractionSession(
      infoOpenId: clearInfo ? null : (infoOpenId ?? this.infoOpenId),
      swipeNodeId:
          clearSwipeNode ? null : (swipeNodeId ?? this.swipeNodeId),
      swipeOffset: swipeOffset ?? this.swipeOffset,
      rowSwipeActive: rowSwipeActive ?? this.rowSwipeActive,
      pointerOnSwipeable: pointerOnSwipeable ?? this.pointerOnSwipeable,
      quickParentId:
          clearQuickParent ? null : (quickParentId ?? this.quickParentId),
      quickType: clearQuickType ? null : (quickType ?? this.quickType),
      quickAnchorId:
          clearQuickAnchor ? null : (quickAnchorId ?? this.quickAnchorId),
      quickPlacement: clearQuickPlacement
          ? null
          : (quickPlacement ?? this.quickPlacement),
      quickRenameId:
          clearQuickRename ? null : (quickRenameId ?? this.quickRenameId),
      quickCents: quickCents ?? this.quickCents,
      quickSaving: quickSaving ?? this.quickSaving,
      draftNonEmpty: draftNonEmpty ?? this.draftNonEmpty,
      valuationNodeId:
          clearValuation ? null : (valuationNodeId ?? this.valuationNodeId),
      valuationCents: valuationCents ?? this.valuationCents,
      valuationSaving: valuationSaving ?? this.valuationSaving,
      draggingId: clearDragging ? null : (draggingId ?? this.draggingId),
      pressArmed: pressArmed ?? this.pressArmed,
      moving: moving ?? this.moving,
      tapNodeId: clearTapNode ? null : (tapNodeId ?? this.tapNodeId),
      tapCount: tapCount ?? this.tapCount,
      tapAt: clearTapAt ? null : (tapAt ?? this.tapAt),
      pendingNavNodeId: clearPendingNav
          ? null
          : (pendingNavNodeId ?? this.pendingNavNodeId),
    );
  }

  /// Clears create/rename session fields (caller clears text controllers).
  TreeInteractionSession clearedQuick() => copyWith(
        clearQuickParent: true,
        clearQuickType: true,
        clearQuickAnchor: true,
        clearQuickPlacement: true,
        clearQuickRename: true,
        quickCents: 0,
        quickSaving: false,
        draftNonEmpty: false,
      );

  TreeInteractionSession clearedSwipe() => copyWith(
        clearSwipeNode: true,
        swipeOffset: 0,
        rowSwipeActive: false,
      );

  TreeInteractionSession clearedInfo() => copyWith(clearInfo: true);

  TreeInteractionSession clearedValuation() => copyWith(
        clearValuation: true,
        valuationSaving: false,
      );

  TreeInteractionSession resetTapSequence() => copyWith(
        clearTapNode: true,
        tapCount: 0,
        clearTapAt: true,
        clearPendingNav: true,
      );
}
