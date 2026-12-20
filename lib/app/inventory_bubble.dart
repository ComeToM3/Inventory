import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Visual container shared by the bubbles shown just under the AppBar: the
/// bell reminder bubble and internal information messages.
///
/// Presentation only: each bubble keeps its own state, triggers and lifetime.
abstract final class InventoryBubbleGeometry {
  static const radius = 14.0;
  static const horizontalInset = 10.0;
  static const topGap = 2.0;

  /// Leading text inset inside the bubble.
  static const contentStart = 18.0;

  static const revealDuration = Duration(milliseconds: 260);

  static const outerPadding = EdgeInsets.fromLTRB(
    horizontalInset,
    topGap,
    horizontalInset,
    0,
  );
}

/// Card surface of an AppBar bubble, following the active harmony; also the
/// surface of [InventoryDialog] dialogs.
class InventoryBubbleSurface extends StatelessWidget {
  const InventoryBubbleSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: InventoryColors.card,
      elevation: 4,
      shadowColor: InventoryColors.petroleumDark.withValues(alpha: 0.28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(InventoryBubbleGeometry.radius),
        side: BorderSide(color: InventoryColors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Stretches [child] open from its top edge as [reveal] goes from 0 to 1.
class InventoryBubbleReveal extends StatelessWidget {
  const InventoryBubbleReveal({
    super.key,
    required this.reveal,
    required this.child,
  });

  final Animation<double> reveal;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: reveal,
      builder: (context, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: reveal.value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
