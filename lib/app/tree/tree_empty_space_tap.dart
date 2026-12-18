import 'package:flutter/material.dart';

/// Tap on empty tree space (above / below the rows) for the four spaces
/// (ARB-08, V4-REF-13-C1 D09-18).
///
/// Sits behind the rows: rows keep their own gestures, a scroll never yields a
/// tap. Row press detectors are translucent listeners, so a tap inside the row
/// band can also reach this layer; it is ignored there (triple-tap sequences
/// must not see their info line closed between taps — V3-06-H).
class TreeEmptySpaceTap extends StatelessWidget {
  const TreeEmptySpaceTap({
    super.key,
    required this.rowsKey,
    required this.onTapEmpty,
    required this.child,
  });

  /// Key of the widget holding the rows (row band).
  final GlobalKey rowsKey;
  final VoidCallback onTapEmpty;
  final Widget child;

  void _onTapUp(TapUpDetails details) {
    final box = rowsKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.attached && box.hasSize) {
      final local = box.globalToLocal(details.globalPosition);
      if (local.dy >= 0 && local.dy <= box.size.height) return;
    }
    onTapEmpty();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: _onTapUp,
          ),
        ),
        child,
      ],
    );
  }
}
