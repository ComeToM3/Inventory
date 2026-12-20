import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/harmony_chrome.dart';

/// Native launch resources stay aligned with the 21 harmony chrome palettes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final colorsXml = File(
    'android/app/src/main/res/values/colors.xml',
  ).readAsStringSync();
  final v31 = File(
    'android/app/src/main/res/values-v31/styles.xml',
  ).readAsStringSync();
  final nightV31 = File(
    'android/app/src/main/res/values-night-v31/styles.xml',
  ).readAsStringSync();

  test('21 splash dominants and centered final logos match chrome', () {
    expect(
      File(
        'android/app/src/main/res/drawable/splash_icon_blank.png',
      ).existsSync(),
      isFalse,
    );
    expect(v31.contains('@drawable/splash_icon_blank'), isFalse);
    expect(nightV31.contains('@drawable/splash_icon_blank'), isFalse);
    for (final id in ChromaticHarmonyId.values) {
      final key = id.storageValue;
      final chrome = HarmonyChromePalettes.forId(id);
      final hex = chrome.dominant
          .toARGB32()
          .toRadixString(16)
          .substring(2)
          .toUpperCase();
      expect(
        colorsXml.contains('name="splash_$key">#$hex'),
        isTrue,
        reason: 'splash_$key',
      );
      final deepHex = chrome.dominantDeep
          .toARGB32()
          .toRadixString(16)
          .substring(2)
          .toUpperCase();
      expect(
        colorsXml.contains('name="splash_${key}_deep">#$deepHex'),
        isTrue,
        reason: 'splash_${key}_deep',
      );
      expect(v31, contains('@color/splash_${key}_deep'), reason: key);
      expect(nightV31, contains('@color/splash_${key}_deep'), reason: key);
      expect(
        File(
          'android/app/src/main/res/drawable/splash_icon_$key.png',
        ).existsSync(),
        isTrue,
        reason: 'splash_icon_$key',
      );
      expect(
        File(
          'android/app/src/main/res/drawable-xxxhdpi/splash_icon_$key.png',
        ).existsSync(),
        isFalse,
        reason: 'splash_icon_$key must stay an unqualified 288 dp raster',
      );
      for (final folder in ['drawable', 'drawable-v21']) {
        final launch = File(
          'android/app/src/main/res/$folder/launch_background_$key.xml',
        ).readAsStringSync();
        expect(launch, contains('@color/splash_$key'), reason: key);
        expect(
          launch,
          contains('@drawable/splash_icon_$key'),
          reason: '$folder $key',
        );
        expect(launch, contains('android:gravity="center"'), reason: key);
        expect(launch, contains('android:width="288dp"'), reason: key);
        expect(launch, contains('android:height="288dp"'), reason: key);
      }
      expect(v31, contains('@drawable/splash_icon_$key'), reason: key);
      expect(nightV31, contains('@drawable/splash_icon_$key'), reason: key);
    }
  });

  test('legacy nested-frame brand assets are gone', () {
    expect(File('assets/brand/splash_logo_frames.png').existsSync(), isFalse);
    expect(File('assets/brand/splash_logo_core.png').existsSync(), isFalse);
  });

  test('legacy petroleum identity is absent from launch rasters', () async {
    const petroleum = Color(0xFF0B3D3A);
    const mint = Color(0xFF76ADA4);
    final files = [
      'android/app/src/main/res/drawable/splash_icon.png',
      'android/app/src/main/res/drawable/splash_icon_mineral.png',
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
      'android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png',
      'android/app/src/main/res/drawable/ic_launcher_monochrome.png',
    ];
    for (final path in files) {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      expect(data, isNotNull, reason: path);
      final pixels = data!.buffer.asUint8List();
      expect(
        _containsRgb(pixels, petroleum),
        isFalse,
        reason: '$path petroleum',
      );
      expect(_containsRgb(pixels, mint), isFalse, reason: '$path mint');
    }
  });

  test('launch logo contrast: strokes on dominant stay ≥ 4.5, glow ≥ 3.0', () {
    for (final id in ChromaticHarmonyId.values) {
      final chrome = HarmonyChromePalettes.forId(id);
      expect(
        _contrast(chrome.onDominant, chrome.dominant),
        greaterThanOrEqualTo(4.5),
        reason: id.storageValue,
      );
      expect(
        _contrast(chrome.selectionAccent, chrome.dominant),
        greaterThanOrEqualTo(3.0),
        reason: id.storageValue,
      );
    }
  });
}

bool _containsRgb(List<int> pixels, Color color) {
  final r = (color.r * 255.0).round();
  final g = (color.g * 255.0).round();
  final b = (color.b * 255.0).round();
  for (var i = 0; i + 3 < pixels.length; i += 4) {
    if (pixels[i + 3] < 16) continue;
    if (pixels[i] == r && pixels[i + 1] == g && pixels[i + 2] == b) {
      return true;
    }
  }
  return false;
}

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}
