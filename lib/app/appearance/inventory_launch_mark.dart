import 'package:flutter/material.dart';

import 'chromatic_harmony.dart';
import 'scoop_inventory_box.dart';

/// Static ScoopInventoryBox launch mark, aligned with the native splash canvas.
class InventoryLaunchMark extends StatelessWidget {
  const InventoryLaunchMark({
    super.key,
    required this.colors,
    this.size = ScoopInventoryBoxSpec.launchCanvasDp,
  });

  final ResolvedAppearanceColors colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    final chrome = colors.chrome;
    final identity =
        size * (1 - 2 * ScoopInventoryBoxSpec.launchCanvasPad);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        key: const Key('scoop-inventory-box'),
        painter: ScoopInventoryBoxPainter(
          strokeColor: chrome.onDominant,
          glowColor: chrome.selectionAccent,
          identitySize: identity,
        ),
      ),
    );
  }
}
