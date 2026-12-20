import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/appearance/appearance_preferences.dart';
import 'package:inventory/app/appearance/appearance_scope.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/harmony_chrome.dart';
import 'package:inventory/app/appearance/harmony_launch_cache.dart';
import 'package:inventory/app/settings/appearance_settings_page.dart';
import 'package:inventory/app/settings_screen.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// PAR-01 — présentation matricielle des 21 harmonies.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InventoryDatabase database;
  late AppearancePreferences appearance;

  setUpAll(() async {
    final flutterRoot =
        Platform.environment['FLUTTER_ROOT'] ?? r'C:\Tools\flutter';
    final fonts = Directory('$flutterRoot/bin/cache/artifacts/material_fonts');
    final loader = FontLoader('Roboto');
    for (final file in fonts.listSync().whereType<File>()) {
      final name = file.uri.pathSegments.last.toLowerCase();
      if (!name.startsWith('roboto-')) continue;
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = InventoryDatabase(NativeDatabase.memory());
    appearance = AppearancePreferences(database);
    await appearance.load();
  });

  tearDown(() async {
    appearance.dispose();
    await database.close();
  });

  Future<void> pumpAppearance(
    WidgetTester tester, {
    Size size = const Size(411, 891),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppearanceScope(
        controller: appearance,
        child: MaterialApp(
          theme: ThemeData(fontFamily: 'Roboto'),
          home: const AppearanceSettingsPage(),
        ),
      ),
    );
    await tester.pump();
  }

  Finder tile(ChromaticHarmonyId id) =>
      find.byKey(HarmonyMatrixSpec.tileKey(id));

  int lineCount(WidgetTester tester, String label) {
    final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: label.length),
    );
    return boxes.map((box) => box.top.round()).toSet().length;
  }

  const compound = {
    'Pigments naturels',
    'Encre et papier',
    'Midnight Jazz',
    'Forêt nocturne',
    'Rose poudré',
  };

  test('colonnes : quatre sur l’appareil de référence ; adaptation', () {
    expect(HarmonyMatrixSpec.columnsFor(363), 4);
    expect(
      HarmonyMatrixSpec.columnsFor(280),
      lessThan(HarmonyMatrixSpec.columnsFor(363)),
    );
    expect(
      HarmonyMatrixSpec.columnsFor(800),
      greaterThan(HarmonyMatrixSpec.columnsFor(363)),
    );
    final size = HarmonyMatrixSpec.tileSize(363, 4);
    expect(size, greaterThanOrEqualTo(HarmonyMatrixSpec.minTile - 0.5));
  });

  test('cercles : trois couleurs de surface du catalogue', () {
    for (final harmony in ChromaticHarmonies.all) {
      expect(
        HarmonyMatrixSpec.backgroundOf(harmony.id),
        HarmonyChromePalettes.forId(harmony.id).dominant,
      );
      expect(HarmonyMatrixSpec.circleColorsOf(harmony), [
        harmony.surfaces.master,
        harmony.surfaces.materialContext,
        harmony.surfaces.materialContainer,
      ]);
      expect(
        HarmonyMatrixSpec.nameColorOf(harmony.id),
        HarmonyChromePalettes.forId(harmony.id).onDominant,
      );
    }
  });

  testWidgets('familles, 21 noms, cases carrées homogènes', (tester) async {
    await pumpAppearance(tester);
    expect(find.text(AppStrings.chromaticHarmony), findsOneWidget);
    for (final family in ChromaticHarmonyFamily.values) {
      expect(find.text(harmonyFamilyLabel(family)), findsOneWidget);
    }
    Size? common;
    for (final harmony in ChromaticHarmonies.all) {
      final finder = tile(harmony.id);
      expect(finder, findsOneWidget, reason: harmonyLabel(harmony.id));
      expect(find.text(harmonyLabel(harmony.id)), findsOneWidget);
      final size = tester.getSize(finder);
      expect(
        size.width,
        closeTo(size.height, 0.5),
        reason: harmonyLabel(harmony.id),
      );
      common ??= size;
      expect(size.width, closeTo(common.width, 0.5));
      expect(size.height, closeTo(common.height, 0.5));
      expect(
        find.descendant(
          of: finder,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
          ),
        ),
        findsNWidgets(3),
      );
    }
  });

  testWidgets('noms : une ligne si simple, deux lignes complètes si composé', (
    tester,
  ) async {
    await pumpAppearance(tester);
    for (final harmony in ChromaticHarmonies.all) {
      final label = harmonyLabel(harmony.id);
      final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
      expect(paragraph.didExceedMaxLines, isFalse, reason: label);
      expect(find.textContaining('…'), findsNothing);
      final lines = lineCount(tester, label);
      if (compound.contains(label)) {
        expect(lines, inInclusiveRange(1, 2), reason: label);
        expect(label.split(' ').length, greaterThan(1), reason: label);
      } else {
        expect(lines, 1, reason: label);
      }
    }

    const compoundLabel = 'Pigments naturels';
    final painter =
        TextPainter(
          text: const TextSpan(
            text: compoundLabel,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: HarmonyMatrixSpec.nameFontSize,
              fontWeight: FontWeight.w500,
              height: HarmonyMatrixSpec.nameHeight,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLines: HarmonyMatrixSpec.nameLines,
        )..layout(
          maxWidth:
              HarmonyMatrixSpec.minTile - 2 * HarmonyMatrixSpec.tilePadding,
        );
    expect(painter.didExceedMaxLines, isFalse);
    expect(painter.computeLineMetrics().length, 2);
  });

  testWidgets('sélection : géométrie inchangée, application et persistance', (
    tester,
  ) async {
    await pumpAppearance(tester);
    final mineral = tile(ChromaticHarmonyId.mineral);
    final velours = tile(ChromaticHarmonyId.velours);
    final beforeMineral = tester.getSize(mineral);
    final beforeVelours = tester.getSize(velours);
    final beforeName = tester.getTopLeft(find.text(AppStrings.harmonyMineral));
    expect(appearance.harmony, ChromaticHarmonyId.mineral);

    await tester.tap(velours);
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(appearance.harmony, ChromaticHarmonyId.velours);
    expect(appearance.colors.harmony, ChromaticHarmonyId.velours);
    expect(tester.getSize(mineral), beforeMineral);
    expect(tester.getSize(velours), beforeVelours);
    expect(
      tester.getTopLeft(find.text(AppStrings.harmonyMineral)).dx,
      closeTo(beforeName.dx, 0.5),
    );
    expect(
      tester.getTopLeft(find.text(AppStrings.harmonyMineral)).dy,
      closeTo(beforeName.dy, 0.5),
    );

    final row =
        await (database.select(database.appPreferences)
              ..where((t) => t.key.equals(AppearancePreferences.keyHarmony)))
            .getSingle();
    expect(row.value, ChromaticHarmonyId.velours.storageValue);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(HarmonyLaunchCache.keyHarmony),
      ChromaticHarmonyId.velours.storageValue,
    );
  });

  testWidgets('quatre colonnes sur largeur de référence ; adaptation', (
    tester,
  ) async {
    await pumpAppearance(tester, size: const Size(411, 891));
    final refY = tester.getTopLeft(tile(ChromaticHarmonyId.jazz)).dy;
    final refSameRow = ChromaticHarmonies.inFamily(
      ChromaticHarmonyFamily.musicales,
    ).where((h) => (tester.getTopLeft(tile(h.id)).dy - refY).abs() < 1).length;
    expect(refSameRow, 4);

    await pumpAppearance(tester, size: const Size(320, 720));
    final narrowY = tester.getTopLeft(tile(ChromaticHarmonyId.jazz)).dy;
    final narrowSameRow =
        ChromaticHarmonies.inFamily(ChromaticHarmonyFamily.musicales)
            .where(
              (h) => (tester.getTopLeft(tile(h.id)).dy - narrowY).abs() < 1,
            )
            .length;

    await pumpAppearance(tester, size: const Size(800, 900));
    final wideY = tester.getTopLeft(tile(ChromaticHarmonyId.jazz)).dy;
    final wideSameRow = ChromaticHarmonies.inFamily(
      ChromaticHarmonyFamily.musicales,
    ).where((h) => (tester.getTopLeft(tile(h.id)).dy - wideY).abs() < 1).length;

    expect(narrowSameRow, lessThan(4));
    expect(wideSameRow, 4);
  });

  testWidgets('résumé Paramètres : HarmonySwatches conservé', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppearanceScope(
        controller: appearance,
        child: MaterialApp(home: SettingsScreen(database: database)),
      ),
    );
    await tester.pump();
    expect(find.byType(HarmonySwatches), findsOneWidget);
    expect(find.text(harmonyLabel(appearance.harmony)), findsOneWidget);
  });
}
