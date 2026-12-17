import 'package:flutter/material.dart';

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
  static const jazz = HarmonyChromePalette(
    dominant: Color(0xFF34364D),
    dominantDeep: Color(0xFF252636),
    selectionAccent: Color(0xFFC8D0C7),
    selectionSoft: Color(0xFFE6EBE6),
    focusAccent: Color(0xFF7E8783),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFD3D5D4),
    mutedText: Color(0xFF5C5E68),
    chipFill: Color(0xFFE6E8E6),
    selectedRow: Color(0xFFE9EBE9),
    navUnselected: Color(0xFF6E707A),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF252636),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const funk = HarmonyChromePalette(
    dominant: Color(0xFF38492C),
    dominantDeep: Color(0xFF28341F),
    selectionAccent: Color(0xFFC2CCAF),
    selectionSoft: Color(0xFFE4E9D9),
    focusAccent: Color(0xFF7A8A62),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFD4D7CF),
    mutedText: Color(0xFF5E6656),
    chipFill: Color(0xFFE6EADF),
    selectedRow: Color(0xFFE9EDE3),
    navUnselected: Color(0xFF6F7864),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF28341F),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const swing = HarmonyChromePalette(
    dominant: Color(0xFF533B30),
    dominantDeep: Color(0xFF3C2A22),
    selectionAccent: Color(0xFFCEC5B2),
    selectionSoft: Color(0xFFEAE5DB),
    focusAccent: Color(0xFF8A7B6A),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFD7D3CC),
    mutedText: Color(0xFF6A625A),
    chipFill: Color(0xFFEAE6DF),
    selectedRow: Color(0xFFEDE9E3),
    navUnselected: Color(0xFF7A7168),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF3C2A22),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const classique = HarmonyChromePalette(
    dominant: Color(0xFF2C4C3B),
    dominantDeep: Color(0xFF1D3327),
    selectionAccent: Color(0xFFB7CBB9),
    selectionSoft: Color(0xFFDDE7DF),
    focusAccent: Color(0xFF6E8F78),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFD4D6D1),
    mutedText: Color(0xFF5B675F),
    chipFill: Color(0xFFE6EBE6),
    selectedRow: Color(0xFFE9EEE9),
    navUnselected: Color(0xFF6D7A72),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF1D3327),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const mineral = HarmonyChromePalette(
    dominant: Color(0xFF293E52),
    dominantDeep: Color(0xFF1E2E3D),
    selectionAccent: Color(0xFFADBFD2),
    selectionSoft: Color(0xFFD9E3EC),
    focusAccent: Color(0xFF6A8499),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFD2D6DA),
    mutedText: Color(0xFF5A646E),
    chipFill: Color(0xFFE4E9EE),
    selectedRow: Color(0xFFE8ECF0),
    navUnselected: Color(0xFF6B7682),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF1E2E3D),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const graphite = HarmonyChromePalette(
    dominant: Color(0xFF30363A),
    dominantDeep: Color(0xFF222629),
    selectionAccent: Color(0xFFC5CCD0),
    selectionSoft: Color(0xFFDFE3E5),
    focusAccent: Color(0xFF82888C),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFA5A6A7),
    mutedText: Color(0xFF494D50),
    chipFill: Color(0xFFEEF0EF),
    selectedRow: Color(0xFFECEEEE),
    navUnselected: Color(0xFF55585D),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF222629),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const pigmentsNaturels = HarmonyChromePalette(
    dominant: Color(0xFF41463E),
    dominantDeep: Color(0xFF2E312B),
    selectionAccent: Color(0xFFAEBBAC),
    selectionSoft: Color(0xFFD2DAD1),
    focusAccent: Color(0xFF7D867B),
    neutralSurface: Color(0xFFF5F3ED),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFA9ABA9),
    mutedText: Color(0xFF545852),
    chipFill: Color(0xFFE8E9E1),
    selectedRow: Color(0xFFE5E7DF),
    navUnselected: Color(0xFF5F625F),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF2E312B),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const encreEtPapier = HarmonyChromePalette(
    dominant: Color(0xFF292F36),
    dominantDeep: Color(0xFF1D2126),
    selectionAccent: Color(0xFFD2D6CF),
    selectionSoft: Color(0xFFE6E8E5),
    focusAccent: Color(0xFF868B8A),
    neutralSurface: Color(0xFFFAF8F2),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFA3A4A6),
    mutedText: Color(0xFF45494D),
    chipFill: Color(0xFFF3F2EC),
    selectedRow: Color(0xFFF1F1EA),
    navUnselected: Color(0xFF51545A),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF1D2126),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const titane = HarmonyChromePalette(
    dominant: Color(0xFF343D49),
    dominantDeep: Color(0xFF242B33),
    selectionAccent: Color(0xFFB4C0CA),
    selectionSoft: Color(0xFFD6DCE2),
    focusAccent: Color(0xFF7A8590),
    neutralSurface: Color(0xFFF5F7F8),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFA6A8AC),
    mutedText: Color(0xFF4C5259),
    chipFill: Color(0xFFE9EDF0),
    selectedRow: Color(0xFFE7EBEE),
    navUnselected: Color(0xFF575D66),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF242B33),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const porcelaine = HarmonyChromePalette(
    dominant: Color(0xFF45515D),
    dominantDeep: Color(0xFF303941),
    selectionAccent: Color(0xFFD9E1E4),
    selectionSoft: Color(0xFFEAEEF0),
    focusAccent: Color(0xFF96A0A7),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFABAEB1),
    mutedText: Color(0xFF575F66),
    chipFill: Color(0xFFF2F4F3),
    selectedRow: Color(0xFFF0F3F2),
    navUnselected: Color(0xFF616972),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF303941),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const obsidienne = HarmonyChromePalette(
    dominant: Color(0xFF242629),
    dominantDeep: Color(0xFF191B1D),
    selectionAccent: Color(0xFFADB4BA),
    selectionSoft: Color(0xFFD2D6D9),
    focusAccent: Color(0xFF6F7479),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFA1A2A3),
    mutedText: Color(0xFF414345),
    chipFill: Color(0xFFEAECEB),
    selectedRow: Color(0xFFE7E9E9),
    navUnselected: Color(0xFF4E4F53),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF191B1D),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const nocturne = HarmonyChromePalette(
    dominant: Color(0xFF151D30),
    dominantDeep: Color(0xFF101624),
    selectionAccent: Color(0xFFA0C9E3),
    selectionSoft: Color(0xFF3D4E5F),
    focusAccent: Color(0xFF6F8DA4),
    neutralSurface: Color(0xFF171E2B),
    card: Color(0xFF303747),
    outline: Color(0xFF565B67),
    mutedText: Color(0xFFA7C2D6),
    chipFill: Color(0xFF273341),
    selectedRow: Color(0xFF324050),
    navUnselected: Color(0xFFA0B7C9),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFFCCDEEB),
    treeGuide: Color(0xFF98B5C8),
    isDark: true,
  );

  static const eclipse = HarmonyChromePalette(
    dominant: Color(0xFF161719),
    dominantDeep: Color(0xFF101113),
    selectionAccent: Color(0xFFB2CDD0),
    selectionSoft: Color(0xFF454E51),
    focusAccent: Color(0xFF7B8D90),
    neutralSurface: Color(0xFF1B1D20),
    card: Color(0xFF343638),
    outline: Color(0xFF595A5C),
    mutedText: Color(0xFFB3C4CA),
    chipFill: Color(0xFF2D3235),
    selectedRow: Color(0xFF394043),
    navUnselected: Color(0xFFAAB9BF),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFFD4E0E3),
    treeGuide: Color(0xFFA3B7BD),
    isDark: true,
  );

  static const midnightJazz = HarmonyChromePalette(
    dominant: Color(0xFF241D30),
    dominantDeep: Color(0xFF1B1624),
    selectionAccent: Color(0xFFC7B5E6),
    selectionSoft: Color(0xFF4F485F),
    focusAccent: Color(0xFF8E80A6),
    neutralSurface: Color(0xFF211D2B),
    card: Color(0xFF3B3445),
    outline: Color(0xFF5E5966),
    mutedText: Color(0xFFC0B5D8),
    chipFill: Color(0xFF352F41),
    selectedRow: Color(0xFF423B50),
    navUnselected: Color(0xFFB5ACCB),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFFDED5ED),
    treeGuide: Color(0xFFAFA9CA),
    isDark: true,
  );

  static const foretNocturne = HarmonyChromePalette(
    dominant: Color(0xFF14261F),
    dominantDeep: Color(0xFF0F1C17),
    selectionAccent: Color(0xFF9ED4B1),
    selectionSoft: Color(0xFF3E5749),
    focusAccent: Color(0xFF6E977E),
    neutralSurface: Color(0xFF192720),
    card: Color(0xFF343E32),
    outline: Color(0xFF596058),
    mutedText: Color(0xFFA6C9B6),
    chipFill: Color(0xFF293C31),
    selectedRow: Color(0xFF344A3D),
    navUnselected: Color(0xFF9FBDAE),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFFCBE3D5),
    treeGuide: Color(0xFF97BBAA),
    isDark: true,
  );

  static const ambre = HarmonyChromePalette(
    dominant: Color(0xFF2A201A),
    dominantDeep: Color(0xFF201814),
    selectionAccent: Color(0xFFE3C18B),
    selectionSoft: Color(0xFF594C39),
    focusAccent: Color(0xFFA28963),
    neutralSurface: Color(0xFF241E19),
    card: Color(0xFF45382D),
    outline: Color(0xFF665C54),
    mutedText: Color(0xFFD3BC9D),
    chipFill: Color(0xFF3B3227),
    selectedRow: Color(0xFF4A3F30),
    navUnselected: Color(0xFFC5B299),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFFEADBC4),
    treeGuide: Color(0xFFC0B093),
    isDark: true,
  );

  static const rosePoudre = HarmonyChromePalette(
    dominant: Color(0xFF805363),
    dominantDeep: Color(0xFF5A3A45),
    selectionAccent: Color(0xFFD7B8C5),
    selectionSoft: Color(0xFFE9D8DF),
    focusAccent: Color(0xFFB08B99),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFBBAEB3),
    mutedText: Color(0xFF7D606A),
    chipFill: Color(0xFFF1ECED),
    selectedRow: Color(0xFFF0EAEB),
    navUnselected: Color(0xFF856A75),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF5A3A45),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const amethyste = HarmonyChromePalette(
    dominant: Color(0xFF59436F),
    dominantDeep: Color(0xFF3E2F4E),
    selectionAccent: Color(0xFFC6B5D8),
    selectionSoft: Color(0xFFE0D6EA),
    focusAccent: Color(0xFF9582A9),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFB0AAB6),
    mutedText: Color(0xFF645672),
    chipFill: Color(0xFFEEECF1),
    selectedRow: Color(0xFFECE9EF),
    navUnselected: Color(0xFF6D607D),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF3E2F4E),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const pivoine = HarmonyChromePalette(
    dominant: Color(0xFF873D59),
    dominantDeep: Color(0xFF5E2B3E),
    selectionAccent: Color(0xFFDDB2C3),
    selectionSoft: Color(0xFFECD5DE),
    focusAccent: Color(0xFFB67D93),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFBDA8B0),
    mutedText: Color(0xFF825264),
    chipFill: Color(0xFFF2EBED),
    selectedRow: Color(0xFFF1E9EB),
    navUnselected: Color(0xFF895D6F),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF5E2B3E),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const lavande = HarmonyChromePalette(
    dominant: Color(0xFF626183),
    dominantDeep: Color(0xFF45445C),
    selectionAccent: Color(0xFFC9C5E0),
    selectionSoft: Color(0xFFE1DFEE),
    focusAccent: Color(0xFF9B98B6),
    neutralSurface: Color(0xFFF7F8F6),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFB3B2BC),
    mutedText: Color(0xFF6A697F),
    chipFill: Color(0xFFEFEFF2),
    selectedRow: Color(0xFFEDEDF1),
    navUnselected: Color(0xFF737289),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFF45445C),
    treeGuide: Color(0xFF8A9695),
    isDark: false,
  );

  static const velours = HarmonyChromePalette(
    dominant: Color(0xFF352332),
    dominantDeep: Color(0xFF281A26),
    selectionAccent: Color(0xFFF0B9D0),
    selectionSoft: Color(0xFF644C5B),
    focusAccent: Color(0xFFAF8499),
    neutralSurface: Color(0xFF2D222E),
    card: Color(0xFF4C3947),
    outline: Color(0xFF6B5D67),
    mutedText: Color(0xFFDBB7CA),
    chipFill: Color(0xFF443441),
    selectedRow: Color(0xFF54404E),
    navUnselected: Color(0xFFCCAEBF),
    onDominant: Color(0xFFFFFFFF),
    bodyText: Color(0xFFF0D7E3),
    treeGuide: Color(0xFFC8ABBD),
    isDark: true,
  );

  static HarmonyChromePalette forId(ChromaticHarmonyId id) => switch (id) {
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
