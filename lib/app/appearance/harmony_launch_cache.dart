import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chromatic_harmony.dart';
import 'harmony_chrome.dart';

/// Native-readable mirror of the user harmony for launch chrome (V4-UX-03-C4).
///
/// Source of truth remains Drift `appearance.harmony`. This cache only exposes
/// the same selection (id + dominant ARGB) to Android before Flutter paints and
/// to Dart before the database finishes loading — not an independent preference.
abstract final class HarmonyLaunchCache {
  static const keyHarmony = 'appearance.harmony';
  static const keyDominant = 'appearance.harmony_dominant';
  static const keyCard = 'appearance.harmony_card';
  static const keyOutline = 'appearance.harmony_outline';
  static const keyBodyText = 'appearance.harmony_body_text';
  static const keyMutedText = 'appearance.harmony_muted_text';
  static const keyOnDominant = 'appearance.harmony_on_dominant';
  static const keySelectionAccent = 'appearance.harmony_selection_accent';
  static const keyChipFill = 'appearance.harmony_chip_fill';
  static const keyIsDark = 'appearance.harmony_is_dark';

  static Future<ChromaticHarmonyId?> loadHarmonyId() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keyHarmony);
    if (raw == null || raw.isEmpty) return null;
    return ChromaticHarmonyId.parse(raw);
  }

  static Future<void> sync(ChromaticHarmonyId harmonyId) async {
    final chrome = HarmonyChromePalettes.forId(harmonyId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyHarmony, harmonyId.storageValue);
    await prefs.setInt(keyDominant, _argb32(chrome.dominant));
    await prefs.setInt(keyCard, _argb32(chrome.card));
    await prefs.setInt(keyOutline, _argb32(chrome.outline));
    await prefs.setInt(keyBodyText, _argb32(chrome.bodyText));
    await prefs.setInt(keyMutedText, _argb32(chrome.mutedText));
    await prefs.setInt(keyOnDominant, _argb32(chrome.onDominant));
    await prefs.setInt(keySelectionAccent, _argb32(chrome.selectionAccent));
    await prefs.setInt(keyChipFill, _argb32(chrome.chipFill));
    await prefs.setBool(keyIsDark, chrome.isDark);
  }

  static Color dominantOf(ChromaticHarmonyId id) =>
      HarmonyChromePalettes.forId(id).dominant;

  static int _argb32(Color color) {
    final a = (color.a * 255.0).round() & 0xff;
    final r = (color.r * 255.0).round() & 0xff;
    final g = (color.g * 255.0).round() & 0xff;
    final b = (color.b * 255.0).round() & 0xff;
    return (a << 24) | (r << 16) | (g << 8) | b;
  }
}
