import 'dart:async';

import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../appearance/appearance_scope.dart';
import '../appearance/chromatic_harmony.dart';
import '../appearance/harmony_chrome.dart';
import 'settings_page_layout.dart';

String harmonyFamilyLabel(ChromaticHarmonyFamily family) => switch (family) {
  ChromaticHarmonyFamily.musicales => AppStrings.harmonyFamilyMusicales,
  ChromaticHarmonyFamily.matieres => AppStrings.harmonyFamilyMatieres,
  ChromaticHarmonyFamily.nocturnes => AppStrings.harmonyFamilyNocturnes,
  ChromaticHarmonyFamily.elegance => AppStrings.harmonyFamilyElegance,
};

String harmonyLabel(ChromaticHarmonyId id) => switch (id) {
  ChromaticHarmonyId.jazz => AppStrings.harmonyJazz,
  ChromaticHarmonyId.funk => AppStrings.harmonyFunk,
  ChromaticHarmonyId.swing => AppStrings.harmonySwing,
  ChromaticHarmonyId.classique => AppStrings.harmonyClassique,
  ChromaticHarmonyId.mineral => AppStrings.harmonyMineral,
  ChromaticHarmonyId.graphite => AppStrings.harmonyGraphite,
  ChromaticHarmonyId.pigmentsNaturels => AppStrings.harmonyPigmentsNaturels,
  ChromaticHarmonyId.encreEtPapier => AppStrings.harmonyEncreEtPapier,
  ChromaticHarmonyId.titane => AppStrings.harmonyTitane,
  ChromaticHarmonyId.porcelaine => AppStrings.harmonyPorcelaine,
  ChromaticHarmonyId.obsidienne => AppStrings.harmonyObsidienne,
  ChromaticHarmonyId.nocturne => AppStrings.harmonyNocturne,
  ChromaticHarmonyId.eclipse => AppStrings.harmonyEclipse,
  ChromaticHarmonyId.midnightJazz => AppStrings.harmonyMidnightJazz,
  ChromaticHarmonyId.foretNocturne => AppStrings.harmonyForetNocturne,
  ChromaticHarmonyId.ambre => AppStrings.harmonyAmbre,
  ChromaticHarmonyId.rosePoudre => AppStrings.harmonyRosePoudre,
  ChromaticHarmonyId.amethyste => AppStrings.harmonyAmethyste,
  ChromaticHarmonyId.pivoine => AppStrings.harmonyPivoine,
  ChromaticHarmonyId.lavande => AppStrings.harmonyLavande,
  ChromaticHarmonyId.velours => AppStrings.harmonyVelours,
};

/// Adaptive square-tile layout of the harmony catalogue (PAR-01).
abstract final class HarmonyMatrixSpec {
  /// Keeps four columns on the reference phone content width (~363 dp).
  static const minTile = 76.0;
  static const gap = 8.0;
  static const minColumns = 2;
  static const maxColumns = 7;
  static const borderWidth = 1.5;
  static const radius = 8.0;
  static const nameFontSize = 11.0;
  static const nameHeight = 1.2;
  static const nameLines = 2;
  static const circleSize = 14.0;
  static const circleGap = 6.0;
  static const tilePadding = 6.0;

  static Key tileKey(ChromaticHarmonyId id) =>
      ValueKey<String>('harmony-tile-${id.storageValue}');

  static Key circleKey(ChromaticHarmonyId id, int index) =>
      ValueKey<String>('harmony-circle-${id.storageValue}-$index');

  /// Representative dominant fill of the tile.
  static Color backgroundOf(ChromaticHarmonyId id) =>
      HarmonyChromePalettes.forId(id).dominant;

  /// Three catalogue colours shown as circles: surfaces of the harmony.
  static List<Color> circleColorsOf(ChromaticHarmony harmony) => [
    harmony.surfaces.master,
    harmony.surfaces.materialContext,
    harmony.surfaces.materialContainer,
  ];

  static Color nameColorOf(ChromaticHarmonyId id) =>
      HarmonyChromePalettes.forId(id).onDominant;

  static int columnsFor(double width) {
    if (!width.isFinite || width <= 0) return minColumns;
    final raw = ((width + gap) / (minTile + gap)).floor();
    if (raw < minColumns) return minColumns;
    if (raw > maxColumns) return maxColumns;
    return raw;
  }

  static double tileSize(double width, int columns) {
    final cols = columns < 1 ? 1 : columns;
    return (width - gap * (cols - 1)) / cols;
  }

  static double get nameBlockHeight => nameFontSize * nameHeight * nameLines;
}

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appearance = AppearanceScope.of(context);
    return SettingsPageScaffold(
      title: AppStrings.appearanceSection,
      children: [
        Text(
          AppStrings.chromaticHarmony,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        for (final family in ChromaticHarmonyFamily.values) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Text(
              harmonyFamilyLabel(family),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = HarmonyMatrixSpec.columnsFor(width);
              final size = HarmonyMatrixSpec.tileSize(width, columns);
              return Wrap(
                spacing: HarmonyMatrixSpec.gap,
                runSpacing: HarmonyMatrixSpec.gap,
                children: [
                  for (final harmony in ChromaticHarmonies.inFamily(family))
                    SizedBox(
                      width: size,
                      height: size,
                      child: _HarmonySquareTile(
                        key: HarmonyMatrixSpec.tileKey(harmony.id),
                        harmony: harmony,
                        label: harmonyLabel(harmony.id),
                        selected: appearance.harmony == harmony.id,
                        onTap: () =>
                            unawaited(appearance.setHarmony(harmony.id)),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Compact square case of one harmony: dominant fill, three circles, name.
class _HarmonySquareTile extends StatelessWidget {
  const _HarmonySquareTile({
    super.key,
    required this.harmony,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ChromaticHarmony harmony;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chrome = HarmonyChromePalettes.forId(harmony.id);
    final radius = BorderRadius.circular(HarmonyMatrixSpec.radius);
    final mark = chrome.onDominant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: chrome.dominant,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected ? mark : chrome.dominantDeep,
                width: HarmonyMatrixSpec.borderWidth,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: const EdgeInsets.all(HarmonyMatrixSpec.tilePadding),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < 3; i++) ...[
                                if (i > 0)
                                  const SizedBox(
                                    width: HarmonyMatrixSpec.circleGap,
                                  ),
                                _HarmonyCircle(
                                  key: HarmonyMatrixSpec.circleKey(
                                    harmony.id,
                                    i,
                                  ),
                                  color: HarmonyMatrixSpec.circleColorsOf(
                                    harmony,
                                  )[i],
                                  ring: mark,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: HarmonyMatrixSpec.nameBlockHeight,
                        width: double.infinity,
                        child: Center(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: HarmonyMatrixSpec.nameLines,
                            overflow: TextOverflow.visible,
                            softWrap: true,
                            style: TextStyle(
                              color: chrome.onDominant,
                              fontSize: HarmonyMatrixSpec.nameFontSize,
                              fontWeight: FontWeight.w500,
                              height: HarmonyMatrixSpec.nameHeight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(Icons.check, size: 12, color: mark),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HarmonyCircle extends StatelessWidget {
  const _HarmonyCircle({super.key, required this.color, required this.ring});

  final Color color;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: HarmonyMatrixSpec.circleSize,
      height: HarmonyMatrixSpec.circleSize,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: ring.withValues(alpha: 0.55), width: 1),
      ),
    );
  }
}

/// Four-colour strip of a harmony, shared by the Paramètres summary.
class HarmonySwatches extends StatelessWidget {
  const HarmonySwatches({
    super.key,
    required this.harmony,
    this.width = 72,
    this.height = 28,
  });

  final ChromaticHarmony harmony;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final chrome = HarmonyChromePalettes.forId(harmony.id);
    final colors = [
      chrome.dominant,
      harmony.surfaces.master,
      harmony.surfaces.materialContext,
      harmony.surfaces.materialContainer,
    ];
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Row(
          children: [
            for (final color in colors)
              Expanded(child: ColoredBox(color: color)),
          ],
        ),
      ),
    );
  }
}
