import 'package:flutter/material.dart';

import '../core/domain/inventory_engine.dart';
import '../core/domain/inventory_models.dart';
import 'app_strings.dart';
import 'app_theme.dart';

/// Compact consultation sub-line: photo · documents · objective (UX-ARB-02).
///
/// Emplacement is not repeated here — the tree already expresses it (V4-12).
/// Child counts live on the main title. Empty body is allowed when nothing
/// complementary is available.
///
/// Edit is usually placed by the parent in the trailing action column.
class InventoryInlineSheet extends StatefulWidget {
  const InventoryInlineSheet({
    super.key,
    required this.node,
    this.pathLabel = '',
    this.onEdit,
    this.editLabel,
    this.showEditButton = true,
    this.loadHasDocuments,
    this.engine,
    this.subtreeTotalLabel,
  });

  final InventoryNode node;

  /// Unused for display (kept optional for call-site compatibility).
  final String pathLabel;
  final VoidCallback? onEdit;
  final String? editLabel;

  /// When false, the parent places the edit control under the trailing `+`.
  final bool showEditButton;

  /// Goods items only; omitted → no document indicator.
  final Future<bool> Function()? loadHasDocuments;

  /// When set, shows a read-only reminder status chip if a reminder exists.
  final InventoryEngine? engine;

  /// Container consultation: subtree financial total (complementary, not path).
  final String? subtreeTotalLabel;

  static bool hasMainPhoto(InventoryNode node) =>
      node.space == InventorySpace.goods &&
      node.type.isItem &&
      (node.photoRelPath?.trim().isNotEmpty ?? false);

  static String? objectiveLabel(InventoryNode node) {
    if (node.space != InventorySpace.goods || !node.type.isItem) {
      return null;
    }
    return switch (node.objective) {
      ItemObjective.sell ||
      ItemObjective.donate ||
      ItemObjective.repair =>
        AppStrings.labelForObjective(node.objective),
      ItemObjective.none => null,
    };
  }

  @override
  State<InventoryInlineSheet> createState() => _InventoryInlineSheetState();
}

class _InventoryInlineSheetState extends State<InventoryInlineSheet> {
  bool _hasDocuments = false;
  var _docsLoaded = false;

  @override
  void initState() {
    super.initState();
    _refreshDocuments();
  }

  @override
  void didUpdateWidget(covariant InventoryInlineSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.id != widget.node.id ||
        oldWidget.node.photoRelPath != widget.node.photoRelPath ||
        oldWidget.node.objective != widget.node.objective) {
      _refreshDocuments();
    }
  }

  Future<void> _refreshDocuments() async {
    final load = widget.loadHasDocuments;
    final eligible =
        widget.node.space == InventorySpace.goods && widget.node.type.isItem;
    if (!eligible || load == null) {
      if (mounted) {
        setState(() {
          _hasDocuments = false;
          _docsLoaded = true;
        });
      }
      return;
    }
    setState(() => _docsLoaded = false);
    try {
      final has = await load();
      if (!mounted) return;
      setState(() {
        _hasDocuments = has;
        _docsLoaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasDocuments = false;
        _docsLoaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = InventoryInlineSheet.hasMainPhoto(widget.node);
    final objective = InventoryInlineSheet.objectiveLabel(widget.node);
    final showDocs = _docsLoaded && _hasDocuments;
    final totalLabel = widget.subtreeTotalLabel?.trim() ?? '';

    final indicators = <Widget>[
      if (objective != null)
        Text(
          objective,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: InventoryColors.mutedText,
            fontSize: 13,
          ),
        ),
      if (hasPhoto)
        const Icon(
          Icons.image_outlined,
          size: 18,
          color: InventoryColors.petroleum,
        ),
      if (showDocs)
        const Icon(
          Icons.attach_file,
          size: 18,
          color: InventoryColors.petroleum,
        ),
      if (totalLabel.isNotEmpty)
        Text(
          totalLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: totalLabel == AppStrings.subtreeFinancialOverflowShort
                ? Colors.redAccent
                : InventoryColors.mutedText,
            fontSize: 13,
          ),
        ),
      // V4-05-C6: no node reminder chip — rappels only on Actions.
    ];

    return Padding(
      // No extra start inset: content starts with the main title column.
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 34,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 0,
                children: indicators,
              ),
            ),
            if (widget.showEditButton && widget.onEdit != null)
              Semantics(
                label: widget.editLabel ?? AppStrings.edit,
                button: true,
                child: InkWell(
                  onTap: widget.onEdit,
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Center(
                      child: Icon(
                        widget.editLabel == null
                            ? Icons.edit_outlined
                            : Icons.drive_file_move_outline,
                        size: 18,
                        color: InventoryColors.petroleum,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
