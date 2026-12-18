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
    this.quickRenameOriginal,
    this.quickCents = 0,
    this.quickSaving = false,
    this.draftModified = false,
    this.valuationNodeId,
    this.valuationCents = 0,
    this.valuationIsSentimental = false,
    this.valuationSaving = false,
    this.reminderTargetId,
    this.reminderTargetIsAction = false,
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

  /// Name prefilled when the rename opened; a rename is modified only when the
  /// trimmed text differs from it (V4-REF-13-C1, D09-17).
  final String? quickRenameOriginal;
  final int quickCents;
  final bool quickSaving;

  /// True when the quick field holds a user modification: non-empty trimmed
  /// text for a create, text differing from [quickRenameOriginal] for a rename.
  final bool draftModified;

  final String? valuationNodeId;
  final int valuationCents;

  /// When true, [valuationCents] holds sentimental rating 1–5 (V4-05-C4).
  final bool valuationIsSentimental;
  final bool valuationSaving;

  /// Node or action id currently editing a reminder inline.
  final String? reminderTargetId;
  final bool reminderTargetIsAction;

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

  /// Quick field open with an unvalidated user modification: never closed
  /// implicitly, never hidden (TAC-09.4).
  bool get quickDraftProtected => quickOpen && draftModified;

  /// Quick field open without modification: closed by any other interaction.
  bool get quickDisposable => quickOpen && !draftModified;
  bool get valuationEditing => valuationNodeId != null;
  bool get reminderEditing => reminderTargetId != null;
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
    String? quickRenameOriginal,
    int? quickCents,
    bool? quickSaving,
    bool? draftModified,
    String? valuationNodeId,
    bool clearValuation = false,
    int? valuationCents,
    bool? valuationIsSentimental,
    bool? valuationSaving,
    String? reminderTargetId,
    bool clearReminder = false,
    bool? reminderTargetIsAction,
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
      quickRenameOriginal: clearQuickRename
          ? null
          : (quickRenameOriginal ?? this.quickRenameOriginal),
      quickCents: quickCents ?? this.quickCents,
      quickSaving: quickSaving ?? this.quickSaving,
      draftModified: draftModified ?? this.draftModified,
      valuationNodeId:
          clearValuation ? null : (valuationNodeId ?? this.valuationNodeId),
      valuationCents: valuationCents ?? this.valuationCents,
      valuationIsSentimental: clearValuation
          ? false
          : (valuationIsSentimental ?? this.valuationIsSentimental),
      valuationSaving: valuationSaving ?? this.valuationSaving,
      reminderTargetId:
          clearReminder ? null : (reminderTargetId ?? this.reminderTargetId),
      reminderTargetIsAction:
          reminderTargetIsAction ?? this.reminderTargetIsAction,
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
        draftModified: false,
      );

  TreeInteractionSession clearedSwipe() => copyWith(
        clearSwipeNode: true,
        swipeOffset: 0,
        rowSwipeActive: false,
      );

  TreeInteractionSession clearedInfo() => copyWith(clearInfo: true);

  TreeInteractionSession clearedValuation() => copyWith(
        clearValuation: true,
        valuationCents: 0,
        valuationIsSentimental: false,
        valuationSaving: false,
      );

  TreeInteractionSession clearedReminder() => copyWith(
        clearReminder: true,
        reminderTargetIsAction: false,
      );

  TreeInteractionSession resetTapSequence() => copyWith(
        clearTapNode: true,
        tapCount: 0,
        clearTapAt: true,
        clearPendingNav: true,
      );
}
