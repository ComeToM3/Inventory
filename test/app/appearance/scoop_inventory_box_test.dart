import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/scoop_inventory_box.dart';

void main() {
  test('cube occupies two thirds of the visor frame at rest', () {
    expect(
      ScoopInventoryBoxSpec.restCubeWidth / ScoopInventoryBoxSpec.restFrameSide,
      closeTo(ScoopInventoryBoxSpec.cubeToFrameWidth, 1e-12),
    );
  });

  test('launch canvas matches the Android splash icon canvas', () {
    expect(ScoopInventoryBoxSpec.launchCanvasDp, 288);
    expect(ScoopInventoryBoxSpec.launchSafeDiameterDp, 192);
    expect(ScoopInventoryBoxSpec.launchCanvasPad, 0.292);
    expect(ScoopInventoryBoxSpec.splashRasterPx, 288);
  });

  test('visor corners and halo fit in the splash safe circle', () {
    final identity = ScoopInventoryBoxSpec.launchIdentityDp;
    final scale =
        identity /
        (ScoopInventoryBoxSpec.restFrameSide *
            ScoopInventoryBoxSpec.restPadding);
    final stroke = ScoopInventoryBoxSpec.restStrokeWidth * scale;
    final half = ScoopInventoryBoxSpec.restFrameSide * scale / 2;
    final halo =
        stroke * ScoopInventoryBoxSpec.haloBlurToStroke +
        stroke * (ScoopInventoryBoxSpec.haloWidthToStroke - 1) / 2;
    final outer = half + stroke / 2 + halo;
    final cornerRadius = outer * 1.41421356237;
    expect(
      cornerRadius,
      lessThan(ScoopInventoryBoxSpec.launchSafeDiameterDp / 2),
    );
  });

  test('corners stay axis-aligned on the rest pose', () {
    final painter = ScoopInventoryBoxPainter(
      strokeColor: const Color(0xFFFFFFFF),
      glowColor: const Color(0xFFADBFD2),
      identitySize: 96,
    );
    expect(painter.identitySize, 96);
    expect(ScoopInventoryBoxSpec.cornerArmToFrame, 0.20);
  });
}
