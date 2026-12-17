import 'package:flutter/material.dart';

/// Form / picker body: short content is vertically centered; long content
/// scrolls from the top. Footer stays docked.
///
/// Adaptive rule via constraints:
/// `ConstrainedBox(minHeight: stableViewport)` + `Center` ⇒
/// free space ≈ max(0, (available − content) / 2) with no fixed top band.
/// When content exceeds [stableViewport], the box grows and scrolling starts
/// at the top — no artificial empty scroll extent.
///
/// UX-02: [stableViewport] uses the pre-IME height (`maxHeight + viewInsets`)
/// so opening the keyboard does not re-centre the field block.
class InventoryThumbBody extends StatelessWidget {
  const InventoryThumbBody({
    super.key,
    required this.children,
    this.footer,
    this.padding = const EdgeInsets.fromLTRB(24, 16, 24, 16),
  });

  final List<Widget> children;
  final Widget? footer;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final imeBottom = MediaQuery.viewInsetsOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fields = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: children,
              );
              // Closed-keyboard body height: keeps layout stable when IME opens.
              final stableHeight = constraints.maxHeight + imeBottom;
              return SingleChildScrollView(
                padding: padding,
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: stableHeight),
                  child: Center(child: fields),
                ),
              );
            },
          ),
        ),
        if (footer != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              padding.left,
              0,
              padding.right,
              padding.bottom + 8,
            ),
            child: footer,
          ),
      ],
    );
  }
}
