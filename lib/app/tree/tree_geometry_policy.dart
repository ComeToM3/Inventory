/// Rules for when the short-tree resting align must hold its anchor.
///
/// Presentation geometry (scroll jump, ensureVisible) stays in the screen;
/// this policy only answers *whether* recentering is allowed.
abstract final class TreeGeometryPolicy {
  /// True while an interaction or IME shrink must freeze resting alignment.
  static bool holdTreeAnchor({
    required bool quickOpen,
    required bool infoOpen,
    required bool valuationEditing,
    required bool reminderEditing,
    required bool dragging,
    required bool treeViewportShrunk,
  }) =>
      quickOpen ||
      infoOpen ||
      valuationEditing ||
      reminderEditing ||
      dragging ||
      treeViewportShrunk;
}
