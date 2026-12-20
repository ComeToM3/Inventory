import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/harmony_chrome.dart';
import 'package:inventory/app/appearance/scoop_inventory_box.dart';

/// Regenerates Android static ScoopInventoryBox rasters from the Dart painter.
///
/// Run: `flutter test tool/export_scoop_inventory_box_rasters.dart`
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('export ScoopInventoryBox Android rasters', () async {
    const splashPad = ScoopInventoryBoxSpec.launchCanvasPad;
    // Unqualified 288 px = 288 dp splash canvas. Density-qualified splash
    // bitmaps were not drawn by the Android 12 starting window on device.
    const splashRasterPx = ScoopInventoryBoxSpec.splashRasterPx;
    const splashDensities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];
    // ~20 % smaller than the previous 0.22 / 0.12 occupancy.
    const launcherPad = 0.276;
    const mipmapPad = 0.196;
    const mineralBg = Color(0xFF293E52);
    final mineral = HarmonyChromePalettes.mineral;

    for (final id in ChromaticHarmonyId.values) {
      final chrome = HarmonyChromePalettes.forId(id);
      await _writeLogo(
        'android/app/src/main/res/drawable/splash_icon_${id.storageValue}.png',
        size: splashRasterPx,
        padding: splashPad,
        stroke: chrome.onDominant,
        glow: chrome.selectionAccent,
      );
      for (final density in splashDensities) {
        final densityFile = File(
          'android/app/src/main/res/drawable-$density/splash_icon_${id.storageValue}.png',
        );
        if (densityFile.existsSync()) {
          densityFile.deleteSync();
        }
      }
    }

    await _writeLogo(
      'android/app/src/main/res/drawable/splash_icon.png',
      size: splashRasterPx,
      padding: splashPad,
      stroke: mineral.onDominant,
      glow: mineral.selectionAccent,
    );
    final densityMineral = File(
      'android/app/src/main/res/drawable-xxxhdpi/splash_icon_mineral.png',
    );
    if (densityMineral.existsSync()) {
      densityMineral.deleteSync();
    }

    const foregrounds = {
      'mdpi': 108,
      'hdpi': 162,
      'xhdpi': 216,
      'xxhdpi': 324,
      'xxxhdpi': 432,
    };
    for (final entry in foregrounds.entries) {
      await _writeLogo(
        'android/app/src/main/res/drawable-${entry.key}/ic_launcher_foreground.png',
        size: entry.value,
        padding: launcherPad,
        stroke: mineral.onDominant,
        glow: mineral.selectionAccent,
      );
    }

    const mipmaps = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    for (final entry in mipmaps.entries) {
      await _writeLogo(
        'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
        size: entry.value,
        padding: mipmapPad,
        stroke: mineral.onDominant,
        glow: mineral.selectionAccent,
        background: mineralBg,
      );
    }

    await _writeLogo(
      'android/app/src/main/res/drawable/ic_launcher_monochrome.png',
      size: 108,
      padding: launcherPad,
      stroke: const Color(0xFFFFFFFF),
      glow: const Color(0xFFFFFFFF),
      showHalo: false,
    );
  });
}

Future<void> _writeLogo(
  String path, {
  required int size,
  required double padding,
  required Color stroke,
  required Color glow,
  Color? background,
  bool showHalo = true,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final extent = size.toDouble();
  if (background != null) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, extent, extent),
      Paint()..color = background,
    );
  }
  final identity = extent * (1 - 2 * padding);
  canvas.translate(extent * padding, extent * padding);
  ScoopInventoryBoxPainter(
    strokeColor: stroke,
    glowColor: glow,
    identitySize: identity,
    showHalo: showHalo,
  ).paint(canvas, Size(identity, identity));

  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  expect(bytes, isNotNull, reason: path);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}
