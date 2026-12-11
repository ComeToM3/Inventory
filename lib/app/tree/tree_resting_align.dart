import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Vertically centers a short tree on first layout and when the resting slot
/// changes (rotation), if [allowRecenter] is true.
///
/// Child-height changes (expand / collapse / compact) keep the previous top so
/// content grows around the consultation point; [TreeRowYAnchor] corrects
/// scroll when needed (V4-11-C2). Interaction / IME hold the top when
/// [allowRecenter] is false (V3-06-J).
class TreeRestingAlign extends SingleChildRenderObjectWidget {
  const TreeRestingAlign({
    super.key,
    required this.allowRecenter,
    required super.child,
  });

  final bool allowRecenter;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderTreeRestingAlign(allowRecenter: allowRecenter);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTreeRestingAlign renderObject,
  ) {
    renderObject.allowRecenter = allowRecenter;
  }
}

class RenderTreeRestingAlign extends RenderShiftedBox {
  RenderTreeRestingAlign({required bool allowRecenter}) : super(null) {
    _allowRecenter = allowRecenter;
  }

  late bool _allowRecenter;
  double? _childTop;
  double? _slotHeight;

  bool get allowRecenter => _allowRecenter;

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
    size = _slotSize(constraints, child.size);
    final centered = math.max(0.0, (size.height - child.size.height) / 2);
    final slot = constraints.minHeight;
    final slotChanged =
        _slotHeight != null && (slot - _slotHeight!).abs() > 1;
    // Initial center + slot change only — never re-center on content growth
    // (would move the manipulated row after expand/collapse).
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
