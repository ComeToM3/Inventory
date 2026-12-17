import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'tree_gesture_policy.dart';

/// One swipe panel button (accessible label, icon only — no Tooltip).
class TreeSwipeAction {
  const TreeSwipeAction({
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
///
/// Panel width = action count × [TreeGesturePolicy.swipeActionSlot].
/// Swiping never executes the action by itself.
class TreeSwipeRow extends StatelessWidget {
  const TreeSwipeRow({
    super.key,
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
  final List<TreeSwipeAction> leading;

  /// Revealed by a right-to-left swipe (offset < 0).
  final List<TreeSwipeAction> trailing;
  final VoidCallback? onPointerDown;
  final VoidCallback? onPointerUp;
  final VoidCallback onSwipeStart;
  final ValueChanged<double> onSwipeUpdate;
  final VoidCallback onSwipeEnd;
  final Widget child;

  Widget _panel({
    required List<TreeSwipeAction> actions,
    required double visible,
    required bool atLeft,
  }) {
    final extent = actions.length * TreeGesturePolicy.swipeActionSlot;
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
                    _TreeSwipeActionButton(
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
    final leadingExtent =
        leading.length * TreeGesturePolicy.swipeActionSlot;
    final trailingExtent =
        trailing.length * TreeGesturePolicy.swipeActionSlot;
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
            // Transparent: hierarchical zone surfaces (V4-UX-01-C1) must show
            // through swipeable rows. Panels keep their own chipFill chrome.
            ColoredBox(
              color: Colors.transparent,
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

class _TreeSwipeActionButton extends StatelessWidget {
  const _TreeSwipeActionButton({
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
      width: TreeGesturePolicy.swipeActionSlot,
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
