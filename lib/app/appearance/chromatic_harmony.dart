import 'package:flutter/material.dart';

import '../../core/domain/inventory_models.dart';
import '../../core/domain/permanent_roots.dart';
import 'harmony_chrome.dart';

/// Perceptual chromatic roles (information role, not depth).
enum ChromaticRole {
  inventory,
  intermediateLocation,
  materialContext,
  containingGoods,
  goods,
  action,
}

/// Hierarchical surface zones (nested branch backgrounds).
enum SurfaceZone {
  master,
  structuralParent,
  materialContext,
  materialContainer,
}

/// Aesthetic families for the harmony library (V4-UX-03-C3).
enum ChromaticHarmonyFamily {
  musicales,
  matieres,
  nocturnes,
  elegance,
}

/// Clear vs nocturnal expression — derived from the selected harmony only.
enum ChromaticExpression {
  light,
  dark,
}

/// Named harmonic palettes (presentation order = [ChromaticHarmonies.all]).
enum ChromaticHarmonyId {
  jazz('jazz'),
  funk('funk'),
  swing('swing'),
  classique('classique'),
  mineral('mineral'),
  graphite('graphite'),
  pigmentsNaturels('pigments_naturels'),
  encreEtPapier('encre_et_papier'),
  titane('titane'),
  porcelaine('porcelaine'),
  obsidienne('obsidienne'),
  nocturne('nocturne'),
  eclipse('eclipse'),
  midnightJazz('midnight_jazz'),
  foretNocturne('foret_nocturne'),
  ambre('ambre'),
  rosePoudre('rose_poudre'),
  amethyste('amethyste'),
  pivoine('pivoine'),
  lavande('lavande'),
  velours('velours');

  const ChromaticHarmonyId(this.storageValue);

  final String storageValue;

  static ChromaticHarmonyId parse(String raw) {
    for (final value in ChromaticHarmonyId.values) {
      if (value.storageValue == raw) return value;
    }
    return ChromaticHarmonyId.mineral;
  }
}

@immutable
class HarmonyTitlePalette {
  const HarmonyTitlePalette({
    required this.inventory,
    required this.intermediateLocation,
    required this.materialContext,
    required this.containingGoods,
    required this.goods,
    required this.action,
  });

  final Color inventory;
  final Color intermediateLocation;
  final Color materialContext;
  final Color containingGoods;
  final Color goods;
  final Color action;

  Color forRole(ChromaticRole role) => switch (role) {
    ChromaticRole.inventory => inventory,
    ChromaticRole.intermediateLocation => intermediateLocation,
    ChromaticRole.materialContext => materialContext,
    ChromaticRole.containingGoods => containingGoods,
    ChromaticRole.goods => goods,
    ChromaticRole.action => action,
  };
}

@immutable
class HarmonySurfacePalette {
  const HarmonySurfacePalette({
    required this.master,
    required this.structuralParent,
    required this.materialContext,
    required this.materialContainer,
  });

  final Color master;
  final Color structuralParent;
  final Color materialContext;
  final Color materialContainer;

  Color forZone(SurfaceZone zone) => switch (zone) {
    SurfaceZone.master => master,
    SurfaceZone.structuralParent => structuralParent,
    SurfaceZone.materialContext => materialContext,
    SurfaceZone.materialContainer => materialContainer,
  };
}

@immutable
class ChromaticHarmony {
  const ChromaticHarmony({
    required this.id,
    required this.family,
    required this.expression,
    required this.titles,
    required this.surfaces,
    required this.lightConvergence,
  });

  final ChromaticHarmonyId id;
  final ChromaticHarmonyFamily family;
  final ChromaticExpression expression;
  final HarmonyTitlePalette titles;
  final HarmonySurfacePalette surfaces;

  /// Horizontal luminous target for this harmony (V4-UX-03-C3).
  final Color lightConvergence;

  bool get isDark => expression == ChromaticExpression.dark;
}

/// Central registry — 21 harmonies in four families (V4-UX-03-C3).
abstract final class ChromaticHarmonies {
  static const jazz = ChromaticHarmony(
    id: ChromaticHarmonyId.jazz,
    family: ChromaticHarmonyFamily.musicales,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF626052),
      intermediateLocation: Color(0xFF526B69),
      materialContext: Color(0xFF123D39),
      containingGoods: Color(0xFF796647),
      goods: Color(0xFF29345F),
      action: Color(0xFF481338),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFD6D0C5),
      structuralParent: Color(0xFFE1DCD2),
      materialContext: Color(0xFFC8D0C7),
      materialContainer: Color(0xFFD8D0DE),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const funk = ChromaticHarmony(
    id: ChromaticHarmonyId.funk,
    family: ChromaticHarmonyFamily.musicales,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF66604B),
      intermediateLocation: Color(0xFF57736D),
      materialContext: Color(0xFF284516),
      containingGoods: Color(0xFF776849),
      goods: Color(0xFF173C70),
      action: Color(0xFF650D46),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFD4CEB9),
      structuralParent: Color(0xFFE0DDC8),
      materialContext: Color(0xFFC2CCAF),
      materialContainer: Color(0xFFD6C8D7),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const swing = ChromaticHarmony(
    id: ChromaticHarmonyId.swing,
    family: ChromaticHarmonyFamily.musicales,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF655F56),
      intermediateLocation: Color(0xFF63766C),
      materialContext: Color(0xFF533017),
      containingGoods: Color(0xFF6C7660),
      goods: Color(0xFF173E55),
      action: Color(0xFF52182E),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFD6CEC2),
      structuralParent: Color(0xFFE3D9CA),
      materialContext: Color(0xFFCEC5B2),
      materialContainer: Color(0xFFCED8D8),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const classique = ChromaticHarmony(
    id: ChromaticHarmonyId.classique,
    family: ChromaticHarmonyFamily.musicales,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF2C4C3B),
      intermediateLocation: Color(0xFF055233),
      materialContext: Color(0xFF053C27),
      containingGoods: Color(0xFF054F5C),
      goods: Color(0xFF123476),
      action: Color(0xFF300C5E),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFDDDCD4),
      structuralParent: Color(0xFFE4E0D4),
      materialContext: Color(0xFFB7CBB9),
      materialContainer: Color(0xFFB9C9D0),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const mineral = ChromaticHarmony(
    id: ChromaticHarmonyId.mineral,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF354652),
      intermediateLocation: Color(0xFF40566B),
      materialContext: Color(0xFF183C59),
      containingGoods: Color(0xFF315F65),
      goods: Color(0xFF234B38),
      action: Color(0xFF28143F),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFD5D9DE),
      structuralParent: Color(0xFFE0DED5),
      materialContext: Color(0xFFADBFD2),
      materialContainer: Color(0xFFC4D2C5),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const graphite = ChromaticHarmony(
    id: ChromaticHarmonyId.graphite,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF303B42),
      intermediateLocation: Color(0xFF344B5A),
      materialContext: Color(0xFF183C59),
      containingGoods: Color(0xFF315F65),
      goods: Color(0xFF234B38),
      action: Color(0xFF28143F),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFD5D7D8),
      structuralParent: Color(0xFFE2E1DE),
      materialContext: Color(0xFFC5CCD0),
      materialContainer: Color(0xFFCDD1CE),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const pigmentsNaturels = ChromaticHarmony(
    id: ChromaticHarmonyId.pigmentsNaturels,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF41463E),
      intermediateLocation: Color(0xFF4B5847),
      materialContext: Color(0xFF304D3B),
      containingGoods: Color(0xFF3B5A60),
      goods: Color(0xFF354B69),
      action: Color(0xFF503C56),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFD6D2C7),
      structuralParent: Color(0xFFE1DCD0),
      materialContext: Color(0xFFAEBBAC),
      materialContainer: Color(0xFFB8C2C9),
    ),
    lightConvergence: Color(0xFFF5F3ED),
  );

  static const encreEtPapier = ChromaticHarmony(
    id: ChromaticHarmonyId.encreEtPapier,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF292F36),
      intermediateLocation: Color(0xFF34443C),
      materialContext: Color(0xFF183D2E),
      containingGoods: Color(0xFF264B55),
      goods: Color(0xFF20385F),
      action: Color(0xFF38243F),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFE2DFD6),
      structuralParent: Color(0xFFE9E5DA),
      materialContext: Color(0xFFD2D6CF),
      materialContainer: Color(0xFFD1D6DF),
    ),
    lightConvergence: Color(0xFFFAF8F2),
  );

  static const titane = ChromaticHarmony(
    id: ChromaticHarmonyId.titane,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF303B49),
      intermediateLocation: Color(0xFF405267),
      materialContext: Color(0xFF233F59),
      containingGoods: Color(0xFF325A61),
      goods: Color(0xFF34483C),
      action: Color(0xFF41344E),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFC9CFD4),
      structuralParent: Color(0xFFDCE0E2),
      materialContext: Color(0xFFB4C0CA),
      materialContainer: Color(0xFFC6C8D1),
    ),
    lightConvergence: Color(0xFFF5F7F8),
  );

  static const porcelaine = ChromaticHarmony(
    id: ChromaticHarmonyId.porcelaine,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF45515D),
      intermediateLocation: Color(0xFF5C6469),
      materialContext: Color(0xFF30566A),
      containingGoods: Color(0xFF526078),
      goods: Color(0xFF344C40),
      action: Color(0xFF67405E),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFE9E9E5),
      structuralParent: Color(0xFFF0EEE8),
      materialContext: Color(0xFFD9E1E4),
      materialContainer: Color(0xFFE0DBE5),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const obsidienne = ChromaticHarmony(
    id: ChromaticHarmonyId.obsidienne,
    family: ChromaticHarmonyFamily.matieres,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF292D30),
      intermediateLocation: Color(0xFF41464B),
      materialContext: Color(0xFF243C4A),
      containingGoods: Color(0xFF364E50),
      goods: Color(0xFF303D57),
      action: Color(0xFF49314D),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFBFC2C4),
      structuralParent: Color(0xFFD5D6D6),
      materialContext: Color(0xFFADB4BA),
      materialContainer: Color(0xFFBFC1C9),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const nocturne = ChromaticHarmony(
    id: ChromaticHarmonyId.nocturne,
    family: ChromaticHarmonyFamily.nocturnes,
    expression: ChromaticExpression.dark,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFFB8C4D4),
      intermediateLocation: Color(0xFFA9BBD1),
      materialContext: Color(0xFFA0C9E3),
      containingGoods: Color(0xFFB1CCD1),
      goods: Color(0xFFD1C6E9),
      action: Color(0xFFE0B6D9),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF202A3A),
      structuralParent: Color(0xFF303747),
      materialContext: Color(0xFF293E53),
      materialContainer: Color(0xFF393449),
    ),
    lightConvergence: Color(0xFF171E2B),
  );

  static const eclipse = ChromaticHarmony(
    id: ChromaticHarmonyId.eclipse,
    family: ChromaticHarmonyFamily.nocturnes,
    expression: ChromaticExpression.dark,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFFD2D4D5),
      intermediateLocation: Color(0xFFBFC7C9),
      materialContext: Color(0xFFB2CDD0),
      containingGoods: Color(0xFFC5C4D5),
      goods: Color(0xFFB5C8E0),
      action: Color(0xFFD9B9C8),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF252729),
      structuralParent: Color(0xFF343638),
      materialContext: Color(0xFF303B40),
      materialContainer: Color(0xFF3B393F),
    ),
    lightConvergence: Color(0xFF1B1D20),
  );

  static const midnightJazz = ChromaticHarmony(
    id: ChromaticHarmonyId.midnightJazz,
    family: ChromaticHarmonyFamily.nocturnes,
    expression: ChromaticExpression.dark,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFFD1C4D8),
      intermediateLocation: Color(0xFFBFB1D0),
      materialContext: Color(0xFFC7B5E6),
      containingGoods: Color(0xFFDBC29A),
      goods: Color(0xFFA9C5E2),
      action: Color(0xFFE1AFC7),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF2D2939),
      structuralParent: Color(0xFF3B3445),
      materialContext: Color(0xFF3C344F),
      materialContainer: Color(0xFF494038),
    ),
    lightConvergence: Color(0xFF211D2B),
  );

  static const foretNocturne = ChromaticHarmony(
    id: ChromaticHarmonyId.foretNocturne,
    family: ChromaticHarmonyFamily.nocturnes,
    expression: ChromaticExpression.dark,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFFB6C9B9),
      intermediateLocation: Color(0xFFB4C5A4),
      materialContext: Color(0xFF9ED4B1),
      containingGoods: Color(0xFFB1CECA),
      goods: Color(0xFFB3C6E1),
      action: Color(0xFFE2B5A2),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF22332B),
      structuralParent: Color(0xFF343E32),
      materialContext: Color(0xFF30483C),
      materialContainer: Color(0xFF41483D),
    ),
    lightConvergence: Color(0xFF192720),
  );

  static const ambre = ChromaticHarmony(
    id: ChromaticHarmonyId.ambre,
    family: ChromaticHarmonyFamily.nocturnes,
    expression: ChromaticExpression.dark,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFFD9C8B5),
      intermediateLocation: Color(0xFFC7B99D),
      materialContext: Color(0xFFE3C18B),
      containingGoods: Color(0xFFD1B7A3),
      goods: Color(0xFFB6C9C5),
      action: Color(0xFFDBA9BC),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF352C25),
      structuralParent: Color(0xFF45382D),
      materialContext: Color(0xFF4A3C2D),
      materialContainer: Color(0xFF41403A),
    ),
    lightConvergence: Color(0xFF241E19),
  );

  static const rosePoudre = ChromaticHarmony(
    id: ChromaticHarmonyId.rosePoudre,
    family: ChromaticHarmonyFamily.elegance,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF65434F),
      intermediateLocation: Color(0xFF79515C),
      materialContext: Color(0xFF71384F),
      containingGoods: Color(0xFF655477),
      goods: Color(0xFF344F65),
      action: Color(0xFF853D62),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFE5D7DB),
      structuralParent: Color(0xFFEDE2DF),
      materialContext: Color(0xFFD7B8C5),
      materialContainer: Color(0xFFC9C4D5),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const amethyste = ChromaticHarmony(
    id: ChromaticHarmonyId.amethyste,
    family: ChromaticHarmonyFamily.elegance,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF514260),
      intermediateLocation: Color(0xFF655478),
      materialContext: Color(0xFF573579),
      containingGoods: Color(0xFF365D60),
      goods: Color(0xFF35466E),
      action: Color(0xFF803F69),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFDED7E6),
      structuralParent: Color(0xFFE8E0EB),
      materialContext: Color(0xFFC6B5D8),
      materialContainer: Color(0xFFC8D5D2),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const pivoine = ChromaticHarmony(
    id: ChromaticHarmonyId.pivoine,
    family: ChromaticHarmonyFamily.elegance,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF753A51),
      intermediateLocation: Color(0xFF885264),
      materialContext: Color(0xFF842C51),
      containingGoods: Color(0xFF3D6550),
      goods: Color(0xFF46547C),
      action: Color(0xFF713765),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFEAD7DD),
      structuralParent: Color(0xFFF0E3E5),
      materialContext: Color(0xFFDDB2C3),
      materialContainer: Color(0xFFC3D2C5),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const lavande = ChromaticHarmony(
    id: ChromaticHarmonyId.lavande,
    family: ChromaticHarmonyFamily.elegance,
    expression: ChromaticExpression.light,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF555570),
      intermediateLocation: Color(0xFF69617F),
      materialContext: Color(0xFF51457D),
      containingGoods: Color(0xFF566440),
      goods: Color(0xFF315C70),
      action: Color(0xFF79496E),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFFE0DFE9),
      structuralParent: Color(0xFFEBE8EF),
      materialContext: Color(0xFFC9C5E0),
      materialContainer: Color(0xFFD5D9C8),
    ),
    lightConvergence: Color(0xFFF7F8F6),
  );

  static const velours = ChromaticHarmony(
    id: ChromaticHarmonyId.velours,
    family: ChromaticHarmonyFamily.elegance,
    expression: ChromaticExpression.dark,
    titles: HarmonyTitlePalette(
      inventory: Color(0xFFDCC5D2),
      intermediateLocation: Color(0xFFD1B6C7),
      materialContext: Color(0xFFF0B9D0),
      containingGoods: Color(0xFFC6B9E1),
      goods: Color(0xFFB9D4D6),
      action: Color(0xFFE8C1A5),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF40303C),
      structuralParent: Color(0xFF4C3947),
      materialContext: Color(0xFF59394D),
      materialContainer: Color(0xFF454052),
    ),
    lightConvergence: Color(0xFF2D222E),
  );

  /// Presentation order: Musicales → Matières → Nocturnes → Élégance.
  static const List<ChromaticHarmony> all = [
    jazz,
    funk,
    swing,
    classique,
    mineral,
    graphite,
    pigmentsNaturels,
    encreEtPapier,
    titane,
    porcelaine,
    obsidienne,
    nocturne,
    eclipse,
    midnightJazz,
    foretNocturne,
    ambre,
    rosePoudre,
    amethyste,
    pivoine,
    lavande,
    velours,
  ];

  static List<ChromaticHarmony> inFamily(ChromaticHarmonyFamily family) =>
      [for (final h in all) if (h.family == family) h];

  static ChromaticHarmony byId(ChromaticHarmonyId id) => switch (id) {
    ChromaticHarmonyId.jazz => jazz,
    ChromaticHarmonyId.funk => funk,
    ChromaticHarmonyId.swing => swing,
    ChromaticHarmonyId.classique => classique,
    ChromaticHarmonyId.mineral => mineral,
    ChromaticHarmonyId.graphite => graphite,
    ChromaticHarmonyId.pigmentsNaturels => pigmentsNaturels,
    ChromaticHarmonyId.encreEtPapier => encreEtPapier,
    ChromaticHarmonyId.titane => titane,
    ChromaticHarmonyId.porcelaine => porcelaine,
    ChromaticHarmonyId.obsidienne => obsidienne,
    ChromaticHarmonyId.nocturne => nocturne,
    ChromaticHarmonyId.eclipse => eclipse,
    ChromaticHarmonyId.midnightJazz => midnightJazz,
    ChromaticHarmonyId.foretNocturne => foretNocturne,
    ChromaticHarmonyId.ambre => ambre,
    ChromaticHarmonyId.rosePoudre => rosePoudre,
    ChromaticHarmonyId.amethyste => amethyste,
    ChromaticHarmonyId.pivoine => pivoine,
    ChromaticHarmonyId.lavande => lavande,
    ChromaticHarmonyId.velours => velours,
  };
}

/// Fixed composition + defaults (not user-tunable).
abstract final class AppearanceDefaults {
  static const harmony = ChromaticHarmonyId.mineral;

  /// Global opacity of the territory layer over the master (not per nest).
  static const matterDensity = 0.60;

  /// Light layer opacity stays 0 until this fraction of composition width.
  static const lightTransitionStart = 0.51;

  /// Light layer reaches full opacity at this fraction (or earlier if values).
  static const lightTransitionFull = 0.79;

  /// Vertical parent→own fusion band (fraction of territory height).
  static const topFusionHeight = 0.11;

  /// Default luminous target (Minéral / most clear harmonies).
  static const lightConvergence = Color(0xFFF7F8F6);

  static const surfaceCornerRadius = 12.0;
  static const surfaceInsetPerNest = 4.0;

  /// Legacy preference keys retained for backup / DB compatibility only.
  static const legacyPresence = 0.60;
  static const legacySurfaceClarity = 0.85;
  static const presenceMin = 0.20;
  static const presenceMax = 1.00;
  static const clarityMin = 0.65;
  static const clarityMax = 0.97;

  /// @Deprecated('Use matterDensity')
  static const presence = matterDensity;

  /// @Deprecated('Clarity is fixed by composition; kept for call-site compat')
  static const surfaceClarity = legacySurfaceClarity;
}

/// Resolves the perceptual title role for a tree node.
ChromaticRole chromaticRoleFor({
  required InventoryNode node,
  required bool isActionLeaf,
  List<InventoryNode>? directChildren,
}) {
  if (isActionLeaf) return ChromaticRole.action;
  switch (node.type) {
    case NodeType.item:
      return ChromaticRole.goods;
    case NodeType.itemContainer:
      return ChromaticRole.containingGoods;
    case NodeType.location:
      if (PermanentRoots.isPermanentNode(node) ||
          PermanentRoots.isPermanentId(node.id)) {
        return ChromaticRole.inventory;
      }
      final children = directChildren;
      if (children != null &&
          children.any(
            (child) =>
                child.type == NodeType.item ||
                child.type == NodeType.itemContainer,
          )) {
        return ChromaticRole.materialContext;
      }
      return ChromaticRole.intermediateLocation;
  }
}

SurfaceZone? surfaceZoneForRole(ChromaticRole role) => switch (role) {
  ChromaticRole.inventory => SurfaceZone.master,
  ChromaticRole.intermediateLocation => SurfaceZone.structuralParent,
  ChromaticRole.materialContext => SurfaceZone.materialContext,
  ChromaticRole.containingGoods => SurfaceZone.materialContainer,
  ChromaticRole.goods || ChromaticRole.action => null,
};

@immutable
class ResolvedAppearanceColors {
  const ResolvedAppearanceColors({
    required this.harmony,
    required this.expression,
    required this.titleByRole,
    required this.surfaceByZone,
    required this.lightConvergence,
    required this.chrome,
  });

  final ChromaticHarmonyId harmony;
  final ChromaticExpression expression;
  final Map<ChromaticRole, Color> titleByRole;
  final Map<SurfaceZone, Color> surfaceByZone;
  final Color lightConvergence;
  final HarmonyChromePalette chrome;

  bool get isDark => expression == ChromaticExpression.dark;

  Color title(ChromaticRole role) => titleByRole[role]!;
  Color surface(SurfaceZone zone) => surfaceByZone[zone]!;

  /// Resolves tree + application chrome (no presence/clarity modulation).
  static ResolvedAppearanceColors resolve({
    required ChromaticHarmonyId harmonyId,
    @Deprecated('Ignored — composition uses fixed density') double? presence,
    @Deprecated('Ignored — surfaces use reference palette')
    double? surfaceClarity,
  }) {
    final harmony = ChromaticHarmonies.byId(harmonyId);
    return ResolvedAppearanceColors(
      harmony: harmonyId,
      expression: harmony.expression,
      titleByRole: {
        for (final role in ChromaticRole.values)
          role: harmony.titles.forRole(role),
      },
      surfaceByZone: {
        for (final zone in SurfaceZone.values)
          zone: harmony.surfaces.forZone(zone),
      },
      lightConvergence: harmony.lightConvergence,
      chrome: HarmonyChromePalettes.forId(harmonyId),
    );
  }
}
