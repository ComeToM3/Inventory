import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/tree_zone_surface.dart';
import 'package:inventory/app/tree/tree_hierarchy.dart';

/// Reference composition for one pixel (V4-UX-02-C1 §3.3).
Color composePixel({
  required Color master,
  required Color? territory,
  required double coverage,
  required double xNorm,
  Color light = AppearanceDefaults.lightConvergence,
  double density = AppearanceDefaults.matterDensity,
}) {
  final a = coverage.clamp(0.0, 1.0);
  final tColor = territory ?? master;
  final b = Color.lerp(master, tColor, density * a)!;
  final start = AppearanceDefaults.lightTransitionStart;
  final full = AppearanceDefaults.lightTransitionFull;
  final t = ((xNorm - start) / (full - start)).clamp(0.0, 1.0);
  return Color.lerp(b, light, t)!;
}

void main() {
  test('light layer opacity is 0 before 51% and 1 at/after 79%', () {
    final m = const Color(0xFFDADDDC);
    final territory = const Color(0xFFADC5B5);
    final left = composePixel(
      master: m,
      territory: territory,
      coverage: 1,
      xNorm: 0.40,
    );
    final mid = composePixel(
      master: m,
      territory: territory,
      coverage: 1,
      xNorm: 0.51,
    );
    final late = composePixel(
      master: m,
      territory: territory,
      coverage: 1,
      xNorm: 0.79,
    );
    final right = composePixel(
      master: m,
      territory: territory,
      coverage: 1,
      xNorm: 0.95,
    );

    expect(left, Color.lerp(m, territory, 0.60));
    expect(mid, Color.lerp(m, territory, 0.60));
    expect(late, AppearanceDefaults.lightConvergence);
    expect(right, AppearanceDefaults.lightConvergence);
  });

  test('nested coverage does not stack density (global 60% once)', () {
    final m = const Color(0xFFDADDDC);
    final child = const Color(0xFFC4CDDF);
    // Correct: one 60% composite
    final once = composePixel(
      master: m,
      territory: child,
      coverage: 1,
      xNorm: 0.2,
    );
    // Incorrect cumulative 0.6*0.6 would be darker toward child less:
    final wrong = Color.lerp(m, Color.lerp(m, child, 0.6)!, 0.6)!;
    expect(once, isNot(wrong));
    expect(once, Color.lerp(m, child, 0.60));
  });

  test('lightFullX is min(79%, values column) so light is full before +', () {
    // Values at 304/400 = 76% < 79% → use values column
    final wide = TreeZoneGeometry.lightFullX(
      compositionWidth: 400,
      priceColumnWidth: 56,
    );
    expect(wide, closeTo(400 - 56 - TreeHierarchy.actionColumnWidth, 0.01));

    // Values later than 79%: force width so trailing is small
    final lateValues = TreeZoneGeometry.lightFullX(
      compositionWidth: 500,
      priceColumnWidth: 20,
    );
    // trailing 20+actionColumnWidth → values later than 79%; 79% of 500 = 395
    expect(lateValues, closeTo(500 * 0.79, 0.01));

    // Viewport width with scroll trailing inset
    final inset = TreeZoneGeometry.lightFullX(
      compositionWidth: 400,
      priceColumnWidth: 56,
      trailingContentInset: 8,
    );
    expect(
      inset,
      closeTo(400 - 8 - 56 - TreeHierarchy.actionColumnWidth, 0.01),
    );
  });

  test('horizontal light path never introduces foreign hue vs lerp', () {
    final m = const Color(0xFFDADDDC);
    final territory = const Color(0xFFE0DED5);
    for (var i = 0; i <= 28; i++) {
      final x = 0.51 + i * 0.01;
      final c = composePixel(
        master: m,
        territory: territory,
        coverage: 1,
        xNorm: x,
      );
      final b = Color.lerp(m, territory, 0.60)!;
      final t = ((x - 0.51) / 0.28).clamp(0.0, 1.0);
      final expected = Color.lerp(b, AppearanceDefaults.lightConvergence, t)!;
      expect(c.r, closeTo(expected.r, 1e-6));
      expect(c.g, closeTo(expected.g, 1e-6));
      expect(c.b, closeTo(expected.b, 1e-6));
    }
  });
}
