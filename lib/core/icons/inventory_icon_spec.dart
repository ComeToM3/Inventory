import 'package:flutter/widgets.dart';

/// Provenance d’une représentation graphique Inventory.
enum InventoryIconOrigin {
  /// Material Icons (Flutter embarqué).
  material,

  /// Phosphor Icons Light vendored (`assets/icons/phosphor/`, MIT).
  phosphor,

  /// Lucide Icons vendored (`assets/icons/lucide/`, ISC).
  lucide,

  /// Tabler Icons outline vendored (`assets/icons/tabler/`, MIT).
  tabler,

  /// SVG original Inventory (`assets/icons/original/`).
  original,
}

/// Spécification d’affichage d’une clé de catalogue.
sealed class InventoryIconSpec {
  const InventoryIconSpec({required this.origin});

  final InventoryIconOrigin origin;
}

/// Glyphe Material (police Flutter).
final class InventoryFontIconSpec extends InventoryIconSpec {
  const InventoryFontIconSpec(this.data)
    : super(origin: InventoryIconOrigin.material);

  final IconData data;
}

/// Glyphe SVG local (Phosphor / Lucide / Tabler / original).
final class InventorySvgIconSpec extends InventoryIconSpec {
  const InventorySvgIconSpec(
    this.assetPath, {
    required super.origin,
  }) : assert(
         origin == InventoryIconOrigin.phosphor ||
             origin == InventoryIconOrigin.lucide ||
             origin == InventoryIconOrigin.tabler ||
             origin == InventoryIconOrigin.original,
       );

  final String assetPath;
}
