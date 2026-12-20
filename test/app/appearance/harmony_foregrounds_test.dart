import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_theme.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/harmony_chrome.dart';
import 'package:inventory/app/appearance/harmony_foregrounds.dart';

void main() {
  group('HarmonyForegrounds', () {
    test('every role is legible on every surface of every harmony', () {
      for (final id in ChromaticHarmonyId.values) {
        final fg = HarmonyForegrounds.of(id);
        final roles = <String, (Color, double)>{
          'accent': (fg.accent, HarmonyForegrounds.textMinimum),
          'strong': (fg.strong, HarmonyForegrounds.textMinimum),
          'active': (fg.active, HarmonyForegrounds.textMinimum),
          'muted': (fg.muted, HarmonyForegrounds.textMinimum),
          'action': (fg.action, HarmonyForegrounds.textMinimum),
          'alert': (fg.alert, HarmonyForegrounds.textMinimum),
          'heart': (fg.heart, HarmonyForegrounds.graphicMinimum),
        };
        for (final surface in HarmonyForegrounds.surfacesOf(id)) {
          for (final MapEntry(key: role, value: (color, minimum))
              in roles.entries) {
            expect(
              contrastRatio(color, surface),
              greaterThanOrEqualTo(minimum),
              reason: '${id.storageValue}.$role on $surface',
            );
          }
        }
      }
    });

    test('nocturnal commands no longer use the near-black dominant', () {
      for (final id in ChromaticHarmonyId.values) {
        final chrome = HarmonyChromePalettes.forId(id);
        if (!chrome.isDark) continue;
        final fg = HarmonyForegrounds.of(id);
        expect(fg.accent, isNot(chrome.dominant), reason: id.storageValue);
        expect(fg.strong, isNot(chrome.dominantDeep), reason: id.storageValue);
        expect(
          fg.accent.computeLuminance(),
          greaterThan(chrome.neutralSurface.computeLuminance()),
          reason: id.storageValue,
        );
      }
    });

    test('compliant identity colors are kept unchanged', () {
      final mineral = HarmonyForegrounds.of(ChromaticHarmonyId.mineral);
      expect(mineral.accent, HarmonyChromePalettes.mineral.dominant);
      expect(mineral.strong, HarmonyChromePalettes.mineral.dominantDeep);
      final nocturne = HarmonyForegrounds.of(ChromaticHarmonyId.nocturne);
      expect(nocturne.accent, HarmonyChromePalettes.nocturne.selectionAccent);
      expect(nocturne.strong, HarmonyChromePalettes.nocturne.bodyText);
    });

    test('semantic hues survive the contrast adjustment', () {
      for (final id in ChromaticHarmonyId.values) {
        final fg = HarmonyForegrounds.of(id);
        final heart = HSLColor.fromColor(fg.heart);
        final action = HSLColor.fromColor(fg.action);
        expect(heart.hue < 15 || heart.hue > 345, isTrue,
            reason: '${id.storageValue} heart stays red');
        expect(action.hue, inInclusiveRange(5, 35),
            reason: '${id.storageValue} action stays terracotta');
      }
    });

    test('tree titles are legible and keep their role identity', () {
      for (final id in ChromaticHarmonyId.values) {
        final harmony = ChromaticHarmonies.byId(id);
        final resolved = ResolvedAppearanceColors.resolve(harmonyId: id);
        final distinct = <int>{};
        for (final role in ChromaticRole.values) {
          final base = harmony.titles.forRole(role);
          final title = resolved.title(role);
          for (final surface in HarmonyForegrounds.surfacesOf(id)) {
            expect(
              contrastRatio(title, surface),
              greaterThanOrEqualTo(HarmonyForegrounds.textMinimum),
              reason: '${id.storageValue}.${role.name} on $surface',
            );
          }
          final before = HSLColor.fromColor(base);
          final after = HSLColor.fromColor(title);
          // Tolerances absorb 8-bit rounding of muted, darkened colors.
          expect(after.hue, closeTo(before.hue, 4),
              reason: '${id.storageValue}.${role.name} hue');
          expect(after.saturation, closeTo(before.saturation, 0.05),
              reason: '${id.storageValue}.${role.name} saturation');
          distinct.add(title.toARGB32());
        }
        expect(distinct.length, ChromaticRole.values.length,
            reason: '${id.storageValue} roles stay distinct');
      }
    });

    test('compliant titles keep their exact identity color', () {
      final classique = ResolvedAppearanceColors.resolve(
        harmonyId: ChromaticHarmonyId.classique,
      );
      for (final role in ChromaticRole.values) {
        expect(
          classique.title(role),
          ChromaticHarmonies.classique.titles.forRole(role),
        );
      }
    });

    test('neutral hierarchy strokes are perceptible on tree surfaces', () {
      for (final id in ChromaticHarmonyId.values) {
        final stroke = HarmonyForegrounds.of(id).treeStroke;
        for (final surface in HarmonyForegrounds.treeSurfacesOf(id)) {
          expect(
            contrastRatio(stroke, surface),
            greaterThanOrEqualTo(HarmonyForegrounds.graphicMinimum),
            reason: '${id.storageValue} stroke on $surface',
          );
        }
      }
    });

    test('suggested places (muted italic) stay legible on tree surfaces '
        '(V4-REF-18, ENV-05)', () {
      for (final id in ChromaticHarmonyId.values) {
        final muted = HarmonyForegrounds.of(id).muted;
        for (final surface in HarmonyForegrounds.treeSurfacesOf(id)) {
          expect(
            contrastRatio(muted, surface),
            greaterThanOrEqualTo(HarmonyForegrounds.textMinimum),
            reason: '${id.storageValue} muted on $surface',
          );
        }
      }
    });

    test('bell badge stands out from the AppBar with a legible count', () {
      for (final id in ChromaticHarmonyId.values) {
        final chrome = HarmonyChromePalettes.forId(id);
        final fg = HarmonyForegrounds.of(id);
        expect(
          contrastRatio(fg.badgeFill, chrome.dominant),
          greaterThanOrEqualTo(HarmonyForegrounds.graphicMinimum),
          reason: id.storageValue,
        );
        expect(
          contrastRatio(fg.onBadgeFill, fg.badgeFill),
          greaterThanOrEqualTo(HarmonyForegrounds.textMinimum),
          reason: id.storageValue,
        );
        final hue = HSLColor.fromColor(fg.badgeFill).hue;
        expect(hue, inInclusiveRange(5, 35),
            reason: '${id.storageValue} badge stays terracotta');
      }
    });

    test('secondary text stays below emphasized text', () {
      for (final id in ChromaticHarmonyId.values) {
        final chrome = HarmonyChromePalettes.forId(id);
        final fg = HarmonyForegrounds.of(id);
        expect(
          contrastRatio(fg.muted, chrome.card),
          lessThan(contrastRatio(fg.strong, chrome.card)),
          reason: id.storageValue,
        );
      }
    });
  });

  group('theme wiring', () {
    test('aliases follow the active harmony foregrounds', () {
      for (final id in ChromaticHarmonyId.values) {
        AppTheme.forHarmony(ResolvedAppearanceColors.resolve(harmonyId: id));
        final fg = HarmonyForegrounds.of(id);
        expect(InventoryColors.accent, fg.accent);
        expect(InventoryColors.strong, fg.strong);
        expect(InventoryColors.mintDeep, fg.active);
        expect(InventoryColors.mutedText, fg.muted);
        expect(InventoryColors.actionAccent, fg.action);
        expect(InventoryColors.heart, fg.heart);
      }
      AppTheme.forHarmony(
        ResolvedAppearanceColors.resolve(harmonyId: AppearanceDefaults.harmony),
      );
    });

    test('filiation accents stay perceptible on tree surfaces', () {
      const legacyTitles = [
        InventoryColors.titleLocation,
        InventoryColors.titleContainer,
        InventoryColors.titleItem,
        InventoryColors.titleStockProduct,
        InventoryColors.titleToBuyNeed,
        InventoryColors.titleAction,
      ];
      for (final id in ChromaticHarmonyId.values) {
        AppTheme.forHarmony(ResolvedAppearanceColors.resolve(harmonyId: id));
        for (final title in legacyTitles) {
          final accent = InventoryColors.guideAccentFor(title);
          for (final surface in HarmonyForegrounds.treeSurfacesOf(id)) {
            expect(
              contrastRatio(accent, surface),
              greaterThanOrEqualTo(HarmonyForegrounds.graphicMinimum),
              reason: '${id.storageValue} accent of $title on $surface',
            );
          }
        }
      }
      AppTheme.forHarmony(
        ResolvedAppearanceColors.resolve(harmonyId: AppearanceDefaults.harmony),
      );
    });

    test('nocturnal Material primary is a legible light accent', () {
      for (final id in ChromaticHarmonyId.values) {
        final colors = ResolvedAppearanceColors.resolve(harmonyId: id);
        final theme = AppTheme.forHarmony(colors);
        final primary = theme.colorScheme.primary;
        if (colors.chrome.isDark) {
          expect(primary, HarmonyForegrounds.of(id).accent);
          expect(
            contrastRatio(primary, colors.chrome.neutralSurface),
            greaterThanOrEqualTo(HarmonyForegrounds.textMinimum),
          );
          expect(
            contrastRatio(theme.colorScheme.onPrimary, primary),
            greaterThanOrEqualTo(HarmonyForegrounds.textMinimum),
          );
        } else {
          expect(primary, colors.chrome.dominant);
        }
        expect(theme.appBarTheme.backgroundColor, colors.chrome.dominant);
        final filled = theme.filledButtonTheme.style!;
        final fill = filled.backgroundColor!.resolve({})!;
        expect(fill, primary, reason: id.storageValue);
        expect(
          contrastRatio(filled.foregroundColor!.resolve({})!, fill),
          greaterThanOrEqualTo(HarmonyForegrounds.textMinimum),
          reason: id.storageValue,
        );
        if (colors.chrome.isDark) {
          expect(
            contrastRatio(fill, colors.chrome.neutralSurface),
            greaterThanOrEqualTo(HarmonyForegrounds.graphicMinimum),
            reason: '${id.storageValue} filled command shape',
          );
        }
        expect(InventoryColors.treeGuide, HarmonyForegrounds.of(id).treeStroke);
        expect(InventoryColors.bellBadge, HarmonyForegrounds.of(id).badgeFill);
      }
      AppTheme.forHarmony(
        ResolvedAppearanceColors.resolve(harmonyId: AppearanceDefaults.harmony),
      );
    });
  });
}
