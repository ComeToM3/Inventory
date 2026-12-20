import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/inventory_launch_mark.dart';
import 'package:inventory/app/appearance/scoop_inventory_box.dart';

void main() {
  testWidgets('launch mark paints the static final pose on the splash canvas', (
    tester,
  ) async {
    final colors = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.velours,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: colors.chrome.dominant,
          body: InventoryLaunchMark(colors: colors),
        ),
      ),
    );
    final mark = tester.widget<SizedBox>(
      find.descendant(
        of: find.byType(InventoryLaunchMark),
        matching: find.byType(SizedBox),
      ),
    );
    expect(mark.width, ScoopInventoryBoxSpec.launchCanvasDp);
    expect(mark.height, ScoopInventoryBoxSpec.launchCanvasDp);

    final paint = tester.widget<CustomPaint>(
      find.byKey(const Key('scoop-inventory-box')),
    );
    final painter = paint.painter! as ScoopInventoryBoxPainter;
    expect(painter.strokeColor, colors.chrome.onDominant);
    expect(painter.glowColor, colors.chrome.selectionAccent);
    expect(
      painter.identitySize,
      closeTo(
        ScoopInventoryBoxSpec.launchCanvasDp *
            (1 - 2 * ScoopInventoryBoxSpec.launchCanvasPad),
        1e-9,
      ),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('launch mark stays static after elapsed time', (tester) async {
    final colors = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.mineral,
    );
    await tester.pumpWidget(
      MaterialApp(home: InventoryLaunchMark(colors: colors)),
    );
    await tester.pump();
    final first =
        tester
                .widget<CustomPaint>(
                  find.byKey(const Key('scoop-inventory-box')),
                )
                .painter!
            as ScoopInventoryBoxPainter;
    await tester.pump(const Duration(milliseconds: 1600));
    final later =
        tester
                .widget<CustomPaint>(
                  find.byKey(const Key('scoop-inventory-box')),
                )
                .painter!
            as ScoopInventoryBoxPainter;
    expect(later.strokeColor, first.strokeColor);
    expect(later.identitySize, first.identitySize);
  });
}
