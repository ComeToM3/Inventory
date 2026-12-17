import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'appearance/chromatic_harmony.dart';
import 'appearance/harmony_chrome.dart';

/// Identity + semantic colors.
///
/// Identity fields (`petroleum`, `mint`, …) mirror the active harmony chrome and
/// are updated by [InventoryColors.applyChrome] when the harmony changes
/// (V4-UX-03). Semantic colors stay fixed.
abstract final class InventoryColors {
  static Color petroleum = HarmonyChromePalettes.mineral.dominant;
  static Color petroleumDark = HarmonyChromePalettes.mineral.dominantDeep;
  static Color mint = HarmonyChromePalettes.mineral.selectionAccent;
  static Color mintSoft = HarmonyChromePalettes.mineral.selectionSoft;
  static Color mintDeep = HarmonyChromePalettes.mineral.focusAccent;
  static Color surface = HarmonyChromePalettes.mineral.neutralSurface;
  static Color card = HarmonyChromePalettes.mineral.card;
  static Color outline = HarmonyChromePalettes.mineral.outline;
  static Color selectedRow = HarmonyChromePalettes.mineral.selectedRow;
  static Color mutedText = HarmonyChromePalettes.mineral.mutedText;
  static Color chipFill = HarmonyChromePalettes.mineral.chipFill;
  static Color bodyText = HarmonyChromePalettes.mineral.bodyText;
  static Color treeGuide = HarmonyChromePalettes.mineral.treeGuide;
  static bool isDarkChrome = HarmonyChromePalettes.mineral.isDark;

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
    final blend = isDarkChrome ? treeGuide : mutedText;
    return Color.lerp(titleColor, blend, isDarkChrome ? 0.35 : 0.28) ??
        titleColor;
  }

  /// Sync identity aliases with the active harmony chrome.
  static void applyChrome(HarmonyChromePalette chrome) {
    petroleum = chrome.dominant;
    petroleumDark = chrome.dominantDeep;
    mint = chrome.selectionAccent;
    mintSoft = chrome.selectionSoft;
    mintDeep = chrome.focusAccent;
    surface = chrome.neutralSurface;
    card = chrome.card;
    outline = chrome.outline;
    selectedRow = chrome.selectedRow;
    mutedText = chrome.mutedText;
    chipFill = chrome.chipFill;
    bodyText = chrome.bodyText;
    treeGuide = chrome.treeGuide;
    isDarkChrome = chrome.isDark;
  }
}

abstract final class AppTheme {
  /// Harmony-aware Material theme (V4-UX-03 / C3). Tree composition unchanged.
  static ThemeData forHarmony(ResolvedAppearanceColors appearance) {
    final chrome = appearance.chrome;
    InventoryColors.applyChrome(chrome);
    final brightness =
        chrome.isDark ? Brightness.dark : Brightness.light;
    final onSurface = chrome.bodyText;
    final onContainer =
        chrome.isDark ? chrome.bodyText : chrome.dominantDeep;

    final base = ColorScheme.fromSeed(
      seedColor: chrome.dominant,
      primary: chrome.dominant,
      secondary: chrome.selectionAccent,
      surface: chrome.neutralSurface,
      brightness: brightness,
    );
    final scheme = base.copyWith(
      onPrimary: chrome.onDominant,
      primaryContainer: chrome.selectionSoft,
      onPrimaryContainer: onContainer,
      secondaryContainer: chrome.selectionSoft,
      onSecondaryContainer: onContainer,
      onSurface: onSurface,
      onSurfaceVariant: chrome.mutedText,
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
            color: chrome.focusAccent,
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
          backgroundColor: chrome.dominant,
          foregroundColor: chrome.onDominant,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: chrome.isDark ? chrome.selectionAccent : chrome.dominant,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(
            color: chrome.isDark ? chrome.selectionAccent : chrome.dominant,
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor:
              chrome.isDark ? chrome.selectionAccent : chrome.dominant,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: chrome.outline,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: chrome.isDark ? chrome.selectionAccent : chrome.dominant,
        textColor: onSurface,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: chrome.dominantDeep,
        contentTextStyle: TextStyle(color: chrome.onDominant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: chrome.focusAccent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return chrome.onDominant;
          }
          return chrome.card;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return chrome.dominant;
          }
          return chrome.outline;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: chrome.dominant,
        inactiveTrackColor: chrome.selectionSoft,
        thumbColor: chrome.dominant,
        overlayColor: chrome.dominant.withValues(alpha: 0.12),
      ),
    );
  }

  /// Boot theme before preferences load (Minéral).
  static ThemeData get light =>
      forHarmony(ResolvedAppearanceColors.resolve(
        harmonyId: AppearanceDefaults.harmony,
      ));
}
