import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'chromatic_harmony.dart';
import 'harmony_chrome.dart';

/// WCAG 2.x contrast ratio between two opaque colors (1.0 … 21.0).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Foreground roles of a harmony, legible on every surface it paints.
///
/// Each identity role starts from the harmony's own color and is only moved
/// toward the harmony's body text (then toward black or white) as far as
/// needed to reach its minimum ratio on the least contrasted surface; semantic
/// roles only change lightness. Clear and nocturnal expressions resolve
/// differently because their surfaces differ.
@immutable
class HarmonyForegrounds {
  const HarmonyForegrounds({
    required this.accent,
    required this.strong,
    required this.active,
    required this.muted,
    required this.action,
    required this.heart,
    required this.alert,
    required this.titles,
    required this.treeStroke,
    required this.badgeFill,
    required this.onBadgeFill,
  });

  /// Minimum ratio for text, values and small icons.
  static const textMinimum = 4.5;

  /// Minimum ratio for strokes and glyphs that carry no text.
  static const graphicMinimum = 3.0;

  /// Commands and identity icons (edit, close, attachments…).
  final Color accent;

  /// Emphasized text and values (amounts, levels, frequencies, labels).
  final Color strong;

  /// Confirmation, focus, insertion and selection marks.
  final Color active;

  /// Secondary information.
  final Color muted;

  /// Action semantic (terracotta) for text and icons.
  final Color action;

  /// Sentimental heart (single red).
  final Color heart;

  /// Warning text (financial overflow).
  final Color alert;

  /// Tree titles and icons by role: the harmony's own title colors, with
  /// only their lightness moved where a surface would make them illegible.
  final Map<ChromaticRole, Color> titles;

  /// Neutral hierarchy stroke (ancestor rails) on the tree surfaces.
  final Color treeStroke;

  /// Bell counter badge over the AppBar dominant, and its label.
  final Color badgeFill;
  final Color onBadgeFill;

  static const _actionBase = Color(0xFFC16B48);
  static const _badgeDarkLabel = Color(0xFF1A1A1A);
  static const _badgeLightLabel = Color(0xFFFFFFFF);
  static const _heartBase = Color(0xFFD32F2F);
  static const _alertBase = Color(0xFFFF5252);

  static final Map<ChromaticHarmonyId, HarmonyForegrounds> _cache = {};

  static HarmonyForegrounds of(ChromaticHarmonyId id) =>
      _cache.putIfAbsent(id, () => _resolve(id));

  /// Surfaces on which foregrounds are drawn for [id]: application chrome,
  /// selection washes and tree territories as composed by the work surface.
  static List<Color> surfacesOf(ChromaticHarmonyId id) {
    final chrome = HarmonyChromePalettes.forId(id);
    final harmony = ChromaticHarmonies.byId(id);
    final master = harmony.surfaces.master;
    Color territory(Color zone) =>
        Color.lerp(master, zone, AppearanceDefaults.matterDensity)!;
    return [
      chrome.neutralSurface,
      chrome.card,
      chrome.chipFill,
      chrome.selectedRow,
      chrome.selectionSoft,
      master,
      territory(harmony.surfaces.structuralParent),
      territory(harmony.surfaces.materialContext),
      territory(harmony.surfaces.materialContainer),
      harmony.lightConvergence,
    ];
  }

  /// Work-surface backgrounds only (rails are never drawn on chrome cards).
  static List<Color> treeSurfacesOf(ChromaticHarmonyId id) {
    final harmony = ChromaticHarmonies.byId(id);
    final master = harmony.surfaces.master;
    Color territory(Color zone) =>
        Color.lerp(master, zone, AppearanceDefaults.matterDensity)!;
    return [
      master,
      territory(harmony.surfaces.structuralParent),
      territory(harmony.surfaces.materialContext),
      territory(harmony.surfaces.materialContainer),
      harmony.lightConvergence,
    ];
  }

  static HarmonyForegrounds _resolve(ChromaticHarmonyId id) {
    final chrome = HarmonyChromePalettes.forId(id);
    final harmony = ChromaticHarmonies.byId(id);
    final surfaces = surfacesOf(id);
    Color ensure(Color base, double minimum) => ensureContrast(
      base,
      surfaces: surfaces,
      minimum: minimum,
      toward: chrome.bodyText,
      dark: chrome.isDark,
    );
    Color ensureHue(Color base, double minimum) => ensureContrastKeepingHue(
      base,
      surfaces: surfaces,
      minimum: minimum,
      dark: chrome.isDark,
    );
    return HarmonyForegrounds(
      accent: ensure(
        chrome.isDark ? chrome.selectionAccent : chrome.dominant,
        textMinimum,
      ),
      strong: ensure(
        chrome.isDark ? chrome.bodyText : chrome.dominantDeep,
        textMinimum,
      ),
      active: ensure(chrome.focusAccent, textMinimum),
      muted: ensure(chrome.mutedText, textMinimum),
      action: ensureHue(_actionBase, textMinimum),
      heart: ensureHue(_heartBase, graphicMinimum),
      alert: ensureHue(_alertBase, textMinimum),
      titles: {
        for (final role in ChromaticRole.values)
          role: ensureHue(harmony.titles.forRole(role), textMinimum),
      },
      treeStroke: ensureContrast(
        chrome.treeGuide,
        surfaces: treeSurfacesOf(id),
        minimum: graphicMinimum,
        toward: chrome.bodyText,
        dark: chrome.isDark,
      ),
      badgeFill: _badgeFillOver(chrome.dominant),
      onBadgeFill: _badgeLabelOn(_badgeFillOver(chrome.dominant)),
    );
  }

  /// Action terracotta at the lightness nearest its own that stands out from
  /// [bar] (graphic minimum) while carrying a legible label.
  static Color _badgeFillOver(Color bar) {
    final hsl = HSLColor.fromColor(_actionBase);
    Color? best;
    var bestDistance = double.infinity;
    for (var step = 0; step <= 200; step++) {
      final lightness = step / 200;
      final candidate = hsl.withLightness(lightness).toColor();
      if (contrastRatio(candidate, bar) < graphicMinimum) continue;
      if (contrastRatio(_badgeLabelOn(candidate), candidate) < textMinimum) {
        continue;
      }
      final distance = (lightness - hsl.lightness).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        best = candidate;
      }
    }
    return best ?? _actionBase;
  }

  static Color _badgeLabelOn(Color fill) =>
      contrastRatio(_badgeDarkLabel, fill) >= contrastRatio(_badgeLightLabel, fill)
          ? _badgeDarkLabel
          : _badgeLightLabel;

  /// Semantic colors (terracotta, red) keep their hue and saturation: only
  /// their lightness moves (darker on clear, lighter on nocturnal surfaces).
  static Color ensureContrastKeepingHue(
    Color base, {
    required List<Color> surfaces,
    required double minimum,
    required bool dark,
  }) {
    bool complies(Color c) =>
        surfaces.every((s) => contrastRatio(c, s) >= minimum);
    if (complies(base)) return base;
    final hsl = HSLColor.fromColor(base);
    for (var step = 1; step <= 100; step++) {
      final lightness = dark
          ? hsl.lightness + (1 - hsl.lightness) * step / 100
          : hsl.lightness * (1 - step / 100);
      final candidate = hsl.withLightness(lightness).toColor();
      if (complies(candidate)) return candidate;
    }
    return dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  }

  /// Moves [base] toward [toward] (then black, or white when [dark]) until
  /// its ratio against every surface reaches [minimum]. Returns [base]
  /// unchanged when it already complies.
  static Color ensureContrast(
    Color base, {
    required List<Color> surfaces,
    required double minimum,
    required Color toward,
    required bool dark,
  }) {
    bool complies(Color c) =>
        surfaces.every((s) => contrastRatio(c, s) >= minimum);
    if (complies(base)) return base;
    final pole = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    final towardHelps = dark
        ? toward.computeLuminance() > base.computeLuminance()
        : toward.computeLuminance() < base.computeLuminance();
    for (final target in [if (towardHelps) toward, pole]) {
      for (var step = 1; step <= 50; step++) {
        final candidate = Color.lerp(base, target, step / 50)!;
        if (complies(candidate)) return candidate;
      }
      base = target;
    }
    return pole;
  }
}
