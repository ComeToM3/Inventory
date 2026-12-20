import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../app_theme.dart';
import 'tree_hierarchy.dart';

/// Trailing tree control (`+`, confirm, edit) — no circle chrome.
///
/// No [Tooltip]: long-press bubbles abandoned for tree controls (V3-ARCH-04-C1).
class TreeTrailingButton extends StatelessWidget {
  const TreeTrailingButton({
    super.key,
    required this.child,
    this.onPressed,
    this.semanticsLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    Widget button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: TreeHierarchy.actionColumnWidth,
          height: TreeHierarchy.minRowHeight,
          child: Center(child: child),
        ),
      ),
    );
    final label = semanticsLabel;
    if (label != null) {
      // Exclude child Text/Icon so OEMs do not merge a multi-line
      // content-desc into a long-press popup (ARCH-04-C3 / C7).
      button = Semantics(
        label: label,
        button: true,
        enabled: onPressed != null,
        excludeSemantics: true,
        child: button,
      );
    }
    return button;
  }
}

/// Plus mark with stroke weight comparable to financial amounts / heart.
class TreeStrokePlusIcon extends StatelessWidget {
  const TreeStrokePlusIcon({super.key});

  static const size = 21.0;
  static const stroke = 2.4;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TreeStrokePlusPainter(
          color: InventoryColors.mintDeep,
          strokeWidth: stroke,
        ),
      ),
    );
  }
}

/// Compact frequency + bell for configured reminders (V4-05-C4 / C5).
///
/// Shows interval days only — not relevance / next due. Tap opens the
/// interval wheel. [effective] false mutes without hiding frequency.
/// Touch surface fills the reminder column and the main row height.
class ReminderFrequencyTrailing extends StatelessWidget {
  const ReminderFrequencyTrailing({
    super.key,
    required this.intervalDays,
    required this.effective,
    this.onPressed,
  });

  final int intervalDays;
  final bool effective;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = effective
        ? InventoryColors.strong
        : InventoryColors.mutedText;
    Widget button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: TreeHierarchy.reminderColumnWidth,
          height: TreeHierarchy.minRowHeight,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$intervalDays',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: TreeHierarchy.characteristicFontSize,
                    color: color,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  effective
                      ? Icons.notifications_outlined
                      : Icons.notifications_off_outlined,
                  size: TreeHierarchy.characteristicIconSize,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      label: AppStrings.reminderFrequencyTrailingSemantics(
        intervalDays,
        effective: effective,
      ),
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: button,
    );
  }
}

class _TreeStrokePlusPainter extends CustomPainter {
  const _TreeStrokePlusPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final c = Offset(size.width / 2, size.height / 2);
    final arm = size.shortestSide * 0.38;
    canvas.drawLine(Offset(c.dx - arm, c.dy), Offset(c.dx + arm, c.dy), paint);
    canvas.drawLine(Offset(c.dx, c.dy - arm), Offset(c.dx, c.dy + arm), paint);
  }

  @override
  bool shouldRepaint(covariant _TreeStrokePlusPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
