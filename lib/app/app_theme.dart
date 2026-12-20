import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'appearance/chromatic_harmony.dart';
import 'appearance/harmony_chrome.dart';
import 'appearance/harmony_foregrounds.dart';

/// Identity + semantic colors.
///
/// Identity fields (`petroleum`, `mint`, …) mirror the active harmony chrome and
/// are updated by [InventoryColors.applyAppearance] when the harmony changes
/// (V4-UX-03). `petroleum` / `petroleumDark` are surfaces: text, icons and
/// commands drawn over a surface use the foreground roles ([accent],
/// [strong], [mintDeep], [mutedText], [actionAccent], [heart], [alert]),
/// which stay legible in clear and nocturnal harmonies.
abstract final class InventoryColors {
  static Color petroleum = HarmonyChromePalettes.mineral.dominant;
  static Color petroleumDark = HarmonyChromePalettes.mineral.dominantDeep;

  /// Text and icons drawn over [petroleum].
  static Color onPetroleum = HarmonyChromePalettes.mineral.onDominant;

  /// Veil behind dialogs and modal sheets, tinted by the harmony.
  static const scrimAlpha = 0.42;
  static Color get scrim => petroleumDark.withValues(alpha: scrimAlpha);
  static Color mint = HarmonyChromePalettes.mineral.selectionAccent;
  static Color mintSoft = HarmonyChromePalettes.mineral.selectionSoft;
  static Color mintDeep = _defaultForegrounds.active;
  static Color surface = HarmonyChromePalettes.mineral.neutralSurface;
  static Color card = HarmonyChromePalettes.mineral.card;
  static Color outline = HarmonyChromePalettes.mineral.outline;
  static Color selectedRow = HarmonyChromePalettes.mineral.selectedRow;
  static Color mutedText = _defaultForegrounds.muted;
  static Color chipFill = HarmonyChromePalettes.mineral.chipFill;
  static Color bodyText = HarmonyChromePalettes.mineral.bodyText;
  static Color treeGuide = _defaultForegrounds.treeStroke;
  static bool isDarkChrome = HarmonyChromePalettes.mineral.isDark;

  /// Commands and identity icons over a surface.
  static Color accent = _defaultForegrounds.accent;

  /// Emphasized text and values over a surface.
  static Color strong = _defaultForegrounds.strong;

  /// Action semantic for text and icons (legible [titleAction]).
  static Color actionAccent = _defaultForegrounds.action;

  /// Sentimental heart for the active harmony (legible [sentimentalHeart]).
  static Color heart = _defaultForegrounds.heart;

  /// Warning text (financial overflow).
  static Color alert = _defaultForegrounds.alert;

  /// Bell counter badge over the AppBar, and its label.
  static Color bellBadge = _defaultForegrounds.badgeFill;
  static Color onBellBadge = _defaultForegrounds.onBadgeFill;

  static HarmonyForegrounds get _defaultForegrounds =>
      HarmonyForegrounds.of(AppearanceDefaults.harmony);

  /// Tree title / icon — location (legacy guide accents only).
  static const titleLocation = Color(0xFF287C83);

  /// Tree title / icon — item container.
  static const titleContainer = Color(0xFF4279BD);

  /// Tree title / icon — goods item (ochre).
  static const titleItem = Color(0xFF92702C);

  /// Tree title / icon — stock product.
  static const titleStockProduct = Color(0xFF38875B);

  /// Tree title / icon — to-buy need.
  static const titleToBuyNeed = Color(0xFF8660B5);

  /// Tree title / icon — action leaf (terracotta) — guide accents.
  static const titleAction = Color(0xFFC16B48);

  /// Sentimental heart (contour, fill, graduations — single red).
  static const sentimentalHeart = Color(0xFFD32F2F);

  /// Soften a title color for filiation accents (readable on surface).
  static Color guideAccentFor(Color titleColor) {
    return _guideAccents.putIfAbsent(titleColor.toARGB32(), () {
      final blend = isDarkChrome ? treeGuide : mutedText;
      final softened =
          Color.lerp(titleColor, blend, isDarkChrome ? 0.35 : 0.28) ??
          titleColor;
      return HarmonyForegrounds.ensureContrastKeepingHue(
        softened,
        surfaces: _treeSurfaces,
        minimum: HarmonyForegrounds.graphicMinimum,
        dark: isDarkChrome,
      );
    });
  }

  static List<Color> _treeSurfaces =
      HarmonyForegrounds.treeSurfacesOf(AppearanceDefaults.harmony);
  static final Map<int, Color> _guideAccents = {};

  /// Sync identity aliases and foreground roles with the active harmony.
  static void applyAppearance(ResolvedAppearanceColors appearance) {
    final chrome = appearance.chrome;
    final fg = HarmonyForegrounds.of(appearance.harmony);
    petroleum = chrome.dominant;
    petroleumDark = chrome.dominantDeep;
    onPetroleum = chrome.onDominant;
    mint = chrome.selectionAccent;
    mintSoft = chrome.selectionSoft;
    mintDeep = fg.active;
    surface = chrome.neutralSurface;
    card = chrome.card;
    outline = chrome.outline;
    selectedRow = chrome.selectedRow;
    mutedText = fg.muted;
    chipFill = chrome.chipFill;
    bodyText = chrome.bodyText;
    treeGuide = fg.treeStroke;
    isDarkChrome = chrome.isDark;
    accent = fg.accent;
    strong = fg.strong;
    actionAccent = fg.action;
    heart = fg.heart;
    alert = fg.alert;
    bellBadge = fg.badgeFill;
    onBellBadge = fg.onBadgeFill;
    _treeSurfaces = HarmonyForegrounds.treeSurfacesOf(appearance.harmony);
    _guideAccents.clear();
  }
}

abstract final class AppTheme {
  /// Harmony-aware Material theme (V4-UX-03 / C3). Tree composition unchanged.
  static ThemeData forHarmony(ResolvedAppearanceColors appearance) {
    final chrome = appearance.chrome;
    final fg = HarmonyForegrounds.of(appearance.harmony);
    InventoryColors.applyAppearance(appearance);
    final brightness =
        chrome.isDark ? Brightness.dark : Brightness.light;
    final onSurface = chrome.bodyText;
    final onContainer = fg.strong;
    // Material draws `primary` as a foreground over surfaces (focused labels,
    // radios, cursors): nocturnal dominants are too dark for that role.
    final primary = chrome.isDark ? fg.accent : chrome.dominant;
    final onPrimary = chrome.isDark ? chrome.dominantDeep : chrome.onDominant;

    final base = ColorScheme.fromSeed(
      seedColor: chrome.dominant,
      primary: primary,
      secondary: chrome.selectionAccent,
      surface: chrome.neutralSurface,
      brightness: brightness,
    );
    final scheme = base.copyWith(
      onPrimary: onPrimary,
      primaryContainer: chrome.selectionSoft,
      onPrimaryContainer: onContainer,
      secondaryContainer: chrome.selectionSoft,
      onSecondaryContainer: onContainer,
      onSurface: onSurface,
      onSurfaceVariant: fg.muted,
      outline: chrome.outline,
      surfaceContainerHighest: chrome.card,
      surfaceContainerLow: chrome.chipFill,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    final overlay = SystemUiOverlayStyle(
      statusBarColor: chrome.dominantDeep,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      // Frame the work surface with the same dominant as AppBar / bottom nav.
      systemNavigationBarColor: chrome.dominant,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: chrome.neutralSurface,
      extensions: [InventoryChrome(palette: chrome)],
      appBarTheme: AppBarTheme(
        backgroundColor: chrome.dominant,
        foregroundColor: chrome.onDominant,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: overlay,
        iconTheme: IconThemeData(color: chrome.onDominant),
        actionsIconTheme: IconThemeData(color: chrome.onDominant),
        titleTextStyle: TextStyle(
          color: chrome.onDominant,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
      // V4-UX-03-C2: bottom nav shares AppBar dominant; white chrome + light accent.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: chrome.dominant,
        indicatorColor: chrome.selectionAccent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: chrome.onDominant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? chrome.dominant : chrome.onDominant,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: chrome.selectionAccent,
        foregroundColor: chrome.dominant,
        elevation: 3,
        shape: const CircleBorder(),
      ),
      cardTheme: CardThemeData(
        color: chrome.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(
          side: BorderSide(color: chrome.outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: chrome.card,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: chrome.card,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: chrome.dominantDeep.withValues(
          alpha: InventoryColors.scrimAlpha,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: chrome.card,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: onSurface),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: chrome.chipFill,
        selectedColor: chrome.selectionAccent,
        disabledColor: chrome.outline,
        labelStyle: TextStyle(
          color: onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          color: chrome.onDominant,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        shape: StadiumBorder(
          side: BorderSide(color: chrome.outline.withValues(alpha: 0.8)),
        ),
        side: BorderSide.none,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: chrome.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: chrome.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: chrome.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: fg.active,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Nocturnal dominants vanish on nocturnal surfaces: the command
          // takes the legible primary so its shape stays perceptible.
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg.accent,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(
            color: fg.accent,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: fg.accent,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: chrome.outline,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: fg.accent,
        textColor: onSurface,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: fg.active,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return onPrimary;
          }
          return chrome.card;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return chrome.outline;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        inactiveTrackColor: chrome.selectionSoft,
        thumbColor: primary,
        overlayColor: primary.withValues(alpha: 0.12),
      ),
    );
  }

  /// Boot theme before preferences load (Minéral).
  static ThemeData get light =>
      forHarmony(ResolvedAppearanceColors.resolve(
        harmonyId: AppearanceDefaults.harmony,
      ));
}
