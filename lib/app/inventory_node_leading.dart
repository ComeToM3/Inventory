import 'dart:io';

import 'package:flutter/material.dart';

import '../core/domain/inventory_models.dart';
import '../core/media/goods_photo_store.dart';
import 'app_theme.dart';
import 'appearance/appearance_scope.dart';
import 'inventory_glyph.dart';
import 'inventory_ui.dart';

/// Tree leading slot: type / chosen icon only (photos live on the info line).
class InventoryNodeLeading extends StatelessWidget {
  const InventoryNodeLeading({
    super.key,
    required this.node,
    this.color,
    this.directChildren,
    this.isActionLeaf = false,
  });

  final InventoryNode node;

  /// When set, used as-is (must match the row title color).
  final Color? color;

  final List<InventoryNode>? directChildren;
  final bool isActionLeaf;

  /// Tree leading glyph. Raised with the main row (V5-CONS-12); indent
  /// geometry stays on [TreeHierarchy.indentPerLevel].
  static const size = 21.0;

  @override
  Widget build(BuildContext context) {
    final tint = color ??
        inventoryTitleColorForNode(
          node,
          appearance: AppearanceScope.colorsOf(context),
          directChildren: directChildren,
          isActionLeaf: isActionLeaf,
        );
    // Decorative: type is visible via glyph. Avoid semanticLabel merge into the
    // row content-desc (long-press OEM popups / ARCH-04-C3).
    return ExcludeSemantics(
      child: InventoryGlyph.forNode(
        node,
        size: size,
        color: tint,
      ),
    );
  }
}

/// Compact goods photo for the secondary info row (replaces the generic glyph).
class InventoryGoodsPhotoThumb extends StatefulWidget {
  const InventoryGoodsPhotoThumb({
    super.key,
    required this.node,
    this.size = 18.0,
  });

  final InventoryNode node;
  final double size;

  @override
  State<InventoryGoodsPhotoThumb> createState() =>
      _InventoryGoodsPhotoThumbState();
}

class _InventoryGoodsPhotoThumbState extends State<InventoryGoodsPhotoThumb> {
  static final _store = GoodsPhotoStore();

  File? _file;
  String? _loadedRel;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant InventoryGoodsPhotoThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.photoRelPath != widget.node.photoRelPath ||
        oldWidget.node.id != widget.node.id) {
      _load();
    }
  }

  Future<void> _load() async {
    final rel = widget.node.photoRelPath?.trim();
    final eligible = widget.node.space == InventorySpace.goods &&
        widget.node.type.isItem &&
        rel != null &&
        rel.isNotEmpty;
    if (!eligible) {
      if (!mounted) return;
      setState(() {
        _file = null;
        _loadedRel = null;
        _failed = false;
      });
      return;
    }
    if (_loadedRel == rel && _file != null && !_failed) return;
    final file = await _store.resolve(rel);
    if (!mounted) return;
    if (widget.node.photoRelPath?.trim() != rel) return;
    setState(() {
      _file = file;
      _loadedRel = rel;
      _failed = file == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      Icons.photo_outlined,
      size: widget.size,
      color: InventoryColors.accent,
    );
    final file = _file;
    if (file == null || _failed) return fallback;

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodePx = (widget.size * dpr).round().clamp(18, 72);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: Image.file(
          file,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
          gaplessPlayback: true,
          cacheWidth: decodePx,
          cacheHeight: decodePx,
          errorBuilder: (_, _, _) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_failed) setState(() => _failed = true);
            });
            return fallback;
          },
        ),
      ),
    );
  }
}
