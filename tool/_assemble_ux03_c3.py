"""Assemble chromatic_harmony.dart and harmony_chrome.dart for V4-UX-03-C3."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FRAG = ROOT / "tool" / "_gen_ux03_c3_out"

enum_txt = (FRAG / "enum.txt").read_text(encoding="utf-8").rstrip()
harmonies = (FRAG / "harmonies.dartfrag").read_text(encoding="utf-8").rstrip()
all_txt = (FRAG / "all.txt").read_text(encoding="utf-8").rstrip()
byid = (FRAG / "byid.txt").read_text(encoding="utf-8").rstrip()
chrome_frag = (FRAG / "chrome.dartfrag").read_text(encoding="utf-8").rstrip()
chromeby = (FRAG / "chromeby.txt").read_text(encoding="utf-8").rstrip()

chromatic = """import 'package:flutter/material.dart';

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
ENUM_PLACEHOLDER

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
HARMONIES_PLACEHOLDER

  /// Presentation order: Musicales → Matières → Nocturnes → Élégance.
  static const List<ChromaticHarmony> all = [
    ALL_PLACEHOLDER,
  ];

  static List<ChromaticHarmony> inFamily(ChromaticHarmonyFamily family) =>
      [for (final h in all) if (h.family == family) h];

  static ChromaticHarmony byId(ChromaticHarmonyId id) => switch (id) {
BYID_PLACEHOLDER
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
"""

harmony_chrome = """import 'package:flutter/material.dart';

import 'chromatic_harmony.dart';

/// Application chrome derived from a chromatic harmony (V4-UX-03).
///
/// Tree titles/surfaces stay on [ChromaticHarmony]; this palette drives AppBar,
/// navigation, sheets, buttons, fields and other non-tree identity chrome.
@immutable
class HarmonyChromePalette {
  const HarmonyChromePalette({
    required this.dominant,
    required this.dominantDeep,
    required this.selectionAccent,
    required this.selectionSoft,
    required this.focusAccent,
    required this.neutralSurface,
    required this.card,
    required this.outline,
    required this.mutedText,
    required this.chipFill,
    required this.selectedRow,
    required this.navUnselected,
    required this.onDominant,
    required this.bodyText,
    required this.treeGuide,
    required this.isDark,
  });

  /// AppBar, primary buttons, list icons (identity).
  final Color dominant;

  /// Status bar / deep surfaces.
  final Color dominantDeep;

  /// Selected nav destination, soft accents.
  final Color selectionAccent;

  /// Selected-row / primary-container wash.
  final Color selectionSoft;

  /// Focus rings, active controls.
  final Color focusAccent;

  /// Scaffold / bottom nav background.
  final Color neutralSurface;

  final Color card;
  final Color outline;
  final Color mutedText;
  final Color chipFill;
  final Color selectedRow;

  /// Unselected bottom-nav destinations (legacy; C2 uses [onDominant]).
  final Color navUnselected;

  final Color onDominant;

  /// Primary body / list text (dark on clear, light on nocturnal).
  final Color bodyText;

  /// Tree filiation strokes.
  final Color treeGuide;

  /// Whether this chrome is a nocturnal expression.
  final bool isDark;
}

/// Theme extension so widgets can read chrome without hardcoding greens.
@immutable
class InventoryChrome extends ThemeExtension<InventoryChrome> {
  const InventoryChrome({required this.palette});

  final HarmonyChromePalette palette;

  Color get dominant => palette.dominant;
  Color get dominantDeep => palette.dominantDeep;
  Color get selectionAccent => palette.selectionAccent;
  Color get selectionSoft => palette.selectionSoft;
  Color get focusAccent => palette.focusAccent;
  Color get neutralSurface => palette.neutralSurface;
  Color get card => palette.card;
  Color get outline => palette.outline;
  Color get mutedText => palette.mutedText;
  Color get chipFill => palette.chipFill;
  Color get selectedRow => palette.selectedRow;
  Color get navUnselected => palette.navUnselected;
  Color get onDominant => palette.onDominant;
  Color get bodyText => palette.bodyText;
  Color get treeGuide => palette.treeGuide;
  bool get isDark => palette.isDark;

  @override
  InventoryChrome copyWith({HarmonyChromePalette? palette}) {
    return InventoryChrome(palette: palette ?? this.palette);
  }

  @override
  InventoryChrome lerp(ThemeExtension<InventoryChrome>? other, double t) {
    if (other is! InventoryChrome) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    final a = palette;
    final b = other.palette;
    return InventoryChrome(
      palette: HarmonyChromePalette(
        dominant: l(a.dominant, b.dominant),
        dominantDeep: l(a.dominantDeep, b.dominantDeep),
        selectionAccent: l(a.selectionAccent, b.selectionAccent),
        selectionSoft: l(a.selectionSoft, b.selectionSoft),
        focusAccent: l(a.focusAccent, b.focusAccent),
        neutralSurface: l(a.neutralSurface, b.neutralSurface),
        card: l(a.card, b.card),
        outline: l(a.outline, b.outline),
        mutedText: l(a.mutedText, b.mutedText),
        chipFill: l(a.chipFill, b.chipFill),
        selectedRow: l(a.selectedRow, b.selectedRow),
        navUnselected: l(a.navUnselected, b.navUnselected),
        onDominant: l(a.onDominant, b.onDominant),
        bodyText: l(a.bodyText, b.bodyText),
        treeGuide: l(a.treeGuide, b.treeGuide),
        isDark: t < 0.5 ? a.isDark : b.isDark,
      ),
    );
  }
}

extension InventoryChromeContext on BuildContext {
  InventoryChrome get inventoryChrome =>
      Theme.of(this).extension<InventoryChrome>()!;
}

/// Fixed chrome accords (mandated dominants / accents / neutrals + complements).
abstract final class HarmonyChromePalettes {
CHROME_PLACEHOLDER

  static HarmonyChromePalette forId(ChromaticHarmonyId id) => switch (id) {
CHROMEBY_PLACEHOLDER
  };
}
"""

chromatic = (
    chromatic.replace("ENUM_PLACEHOLDER", enum_txt)
    .replace("HARMONIES_PLACEHOLDER", harmonies)
    .replace("ALL_PLACEHOLDER", all_txt)
    .replace("BYID_PLACEHOLDER", byid)
)
harmony_chrome = harmony_chrome.replace(
    "CHROME_PLACEHOLDER", chrome_frag
).replace("CHROMEBY_PLACEHOLDER", chromeby)

(ROOT / "lib/app/appearance/chromatic_harmony.dart").write_text(
    chromatic, encoding="utf-8"
)
(ROOT / "lib/app/appearance/harmony_chrome.dart").write_text(
    harmony_chrome, encoding="utf-8"
)
print("assembled", len(chromatic.splitlines()), len(harmony_chrome.splitlines()))
