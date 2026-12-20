import 'dart:async';

import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../appearance/appearance_scope.dart';
import '../appearance/chromatic_harmony.dart';
import '../appearance/harmony_chrome.dart';
import '../appearance/harmony_foregrounds.dart';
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
            padding: const EdgeInsets.only(top: 16, bottom: 6),
            child: Text(
              harmonyFamilyLabel(family),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final harmony in ChromaticHarmonies.inFamily(family))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _HarmonyPreviewTile(
                harmony: harmony,
                label: harmonyLabel(harmony.id),
                selected: appearance.harmony == harmony.id,
                onTap: () => unawaited(appearance.setHarmony(harmony.id)),
              ),
            ),
        ],
      ],
    );
  }
}

/// Compact chromatic preview generated from the live palette (V4-UX-03-C3).
class _HarmonyPreviewTile extends StatelessWidget {
  const _HarmonyPreviewTile({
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
    final selectionMark = HarmonyForegrounds.of(harmony.id).accent;
    final border = selected
        ? Border.all(color: selectionMark, width: 2)
        : Border.all(color: Theme.of(context).dividerColor);
    return Material(
      color: chrome.neutralSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: border,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              HarmonySwatches(harmony: harmony),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: chrome.bodyText,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: selectionMark, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Four-colour strip of a harmony, shared by the Apparence page and the
/// Paramètres summary.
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
