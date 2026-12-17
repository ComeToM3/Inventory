import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/domain/inventory_models.dart';
import '../core/icons/inventory_icon_catalog.dart';
import '../core/icons/inventory_icon_resolver.dart';
import '../core/icons/inventory_icon_spec.dart';

/// Rendu unifié Material / Phosphor / SVG original.
class InventoryGlyph extends StatelessWidget {
  const InventoryGlyph({
    super.key,
    required this.spec,
    this.size = 18,
    this.color,
  });

  final InventoryIconSpec spec;
  final double size;
  final Color? color;

  factory InventoryGlyph.forNode(
    InventoryNode node, {
    Key? key,
    double size = 18,
    Color? color,
  }) {
    return InventoryGlyph(
      key: key,
      spec: InventoryIconResolver.specForNode(node),
      size: size,
      color: color,
    );
  }

  factory InventoryGlyph.forName({
    Key? key,
    required String name,
    required NodeType type,
    String? manualKey,
    double size = 18,
    Color? color,
  }) {
    return InventoryGlyph(
      key: key,
      spec: InventoryIconResolver.specFor(
        name: name,
        type: type,
        manualKey: manualKey,
      ),
      size: size,
      color: color,
    );
  }

  factory InventoryGlyph.forKey(
    String? key, {
    Key? keyWidget,
    required NodeType fallbackType,
    double size = 18,
    Color? color,
  }) {
    return InventoryGlyph(
      key: keyWidget,
      spec: InventoryIconCatalog.specFor(key) ??
          InventoryIconCatalog.genericSpec(fallbackType),
      size: size,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tint = color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return switch (spec) {
      InventoryFontIconSpec(:final data) => Icon(
        data,
        size: size,
        color: tint,
      ),
      InventorySvgIconSpec(:final assetPath) => SvgPicture.asset(
        assetPath,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        fit: BoxFit.contain,
      ),
    };
  }
}
