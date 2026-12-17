import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_theme.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/harmony_chrome.dart';

void main() {
  test('AppTheme maps chrome roles onto ColorScheme and extension', () {
    final colors = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.jazz,
    );
    final theme = AppTheme.forHarmony(colors);
    final chrome = theme.extension<InventoryChrome>()!;

    expect(theme.colorScheme.primary, colors.chrome.dominant);
    expect(theme.colorScheme.secondary, colors.chrome.selectionAccent);
    expect(theme.colorScheme.surface, colors.chrome.neutralSurface);
    expect(theme.appBarTheme.backgroundColor, colors.chrome.dominant);
    expect(theme.navigationBarTheme.backgroundColor, colors.chrome.dominant);
    expect(theme.navigationBarTheme.indicatorColor, colors.chrome.selectionAccent);
    expect(chrome.dominant, const Color(0xFF34364D));
    expect(InventoryColors.petroleum, colors.chrome.dominant);
    expect(InventoryColors.mint, colors.chrome.selectionAccent);
  });

  test('bottom nav and AppBar share dominant for every harmony', () {
    for (final id in ChromaticHarmonyId.values) {
      final colors = ResolvedAppearanceColors.resolve(harmonyId: id);
      final theme = AppTheme.forHarmony(colors);
      expect(theme.appBarTheme.backgroundColor, colors.chrome.dominant);
      expect(theme.navigationBarTheme.backgroundColor, colors.chrome.dominant);
      expect(
        theme.navigationBarTheme.indicatorColor,
        colors.chrome.selectionAccent,
      );
    }
  });

  test('sentimental and legacy title constants stay semantic', () {
    expect(InventoryColors.sentimentalHeart, const Color(0xFFD32F2F));
    expect(InventoryColors.titleAction, const Color(0xFFC16B48));
  });

  test('nocturnal themes use dark brightness and dark surfaces', () {
    final colors = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.nocturne,
    );
    final theme = AppTheme.forHarmony(colors);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, colors.chrome.neutralSurface);
    expect(colors.chrome.card, isNot(const Color(0xFFFFFFFF)));
    expect(theme.appBarTheme.backgroundColor, colors.chrome.dominant);
    expect(theme.navigationBarTheme.backgroundColor, colors.chrome.dominant);
  });
}
