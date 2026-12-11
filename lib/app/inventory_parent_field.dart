import 'dart:async';

import 'package:flutter/material.dart';

import '../core/domain/inventory_models.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'inventory_compact_roulette.dart';
import 'inventory_node_leading.dart';
import 'inventory_tree_controller.dart';
import 'inventory_ui.dart';
import 'tree/tree.dart';

/// Viewport for the tree-styled position roulette (V4-14).
const parentTreeRouletteItemExtent = 34.0;
const parentTreeRouletteHeight = parentTreeRouletteItemExtent * 2;

/// In-form parent selector with tree-faithful roulette (V4-14).
///
/// Optional `+` uses [TreeTrailingButton] / [TreeStrokePlusIcon] on the
/// selected row — same command as the main trees, not a framed square button.
class InventoryParentField extends StatefulWidget {
  const InventoryParentField({
    super.key,
    required this.controller,
    required this.allowRoot,
    required this.selected,
    required this.onChanged,
    this.excludingSubtreeRootId,
    this.forChildType,
    this.enabled = true,
    this.showQuickAdd = false,
    this.onQuickAdd,
    this.compactRoulette = false,
    this.trailingWidth,
  });

  final InventoryTreeController controller;
  final bool allowRoot;
  final InventoryNode? selected;
  final ValueChanged<InventoryNode?> onChanged;
  final String? excludingSubtreeRootId;

  /// When [NodeType.item] in Biens, Inventaire is omitted as a destination.
  final NodeType? forChildType;
  final bool enabled;
  final bool showQuickAdd;
  final Future<void> Function()? onQuickAdd;

  /// Biens / Stock / À acheter / acquisition: compact vertical roulette.
  final bool compactRoulette;

  /// Kept for call-site compatibility; unused since `+` lives in the row.
  final double? trailingWidth;

  @override
  State<InventoryParentField> createState() => InventoryParentFieldState();
}

class InventoryParentFieldState extends State<InventoryParentField> {
  static const _rootValue = '';
  static const _indentPerLevel = 16.0;
  var _loading = true;
  String? _loadError;
  List<({InventoryNode node, String pathLabel, int depth, int childCount})>
      _candidates = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  @override
  void didUpdateWidget(covariant InventoryParentField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Do not reload on selected change: that tore down the roulette during
    // scroll (_loading → progress → new ListWheel) and caused the visual zap.
    if (oldWidget.excludingSubtreeRootId != widget.excludingSubtreeRootId ||
        oldWidget.forChildType != widget.forChildType ||
        oldWidget.controller != widget.controller) {
      unawaited(_reload());
    }
  }

  Future<void> reload() => _reload();

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final candidates = await widget.controller.listContainmentCandidates(
        excludingSubtreeRootId: widget.excludingSubtreeRootId,
        forChildType: widget.forChildType,
      );
      if (!mounted) return;
      setState(() {
        _candidates = candidates;
        _loading = false;
      });
      _syncSelectionWithCandidates();
    } on Exception {
      if (!mounted) return;
      setState(() {
        _loadError = AppStrings.parentUnavailable;
        _loading = false;
      });
    }
  }

  /// Keep the stored parent aligned with what the roulette shows.
  void _syncSelectionWithCandidates() {
    final selected = widget.selected;
    final knownIds = {for (final c in _candidates) c.node.id};
    if (selected != null && knownIds.contains(selected.id)) return;
    if (widget.allowRoot && selected == null) return;
    if (_candidates.isEmpty) {
      if (selected == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.selected != null) widget.onChanged(null);
      });
      return;
    }
    final first = _candidates.first.node;
    if (selected?.id == first.id) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final current = widget.selected;
      if (current != null && knownIds.contains(current.id)) return;
      widget.onChanged(first);
    });
  }

  String? get _selectedValue {
    final selectedId = widget.selected?.id;
    if (selectedId == null) {
      return widget.allowRoot ? _rootValue : null;
    }
    return selectedId;
  }

  int _visualDepth(int depth) => depth + (widget.allowRoot ? 1 : 0);

  List<_ParentOption> get _options {
    final depths = [
      for (final c in _candidates) _visualDepth(c.depth),
    ];
    return [
      if (widget.allowRoot)
        const _ParentOption(
          id: _rootValue,
          label: AppStrings.rootLocation,
          depth: 0,
          childCount: null,
          node: null,
        ),
      for (var i = 0; i < _candidates.length; i++)
        _ParentOption(
          id: _candidates[i].node.id,
          label: inventoryDisplayName(_candidates[i].node.name),
          depth: depths[i],
          childCount: _candidates[i].childCount,
          node: _candidates[i].node,
          followingDepths: depths.sublist(i + 1),
        ),
    ];
  }

  Future<void> _runQuickAdd() async {
    final add = widget.onQuickAdd;
    if (add == null) return;
    await add();
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final value = _selectedValue;
    final knownIds = {for (final c in _candidates) c.node.id};
    final menuMaxHeight = (MediaQuery.sizeOf(context).height * 0.4).clamp(
      180.0,
      360.0,
    );
    final enabled = widget.enabled && _loadError == null && !_loading;

    final selector = _loading
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: LinearProgressIndicator(minHeight: 2),
          )
        : widget.compactRoulette
            ? _ParentTreeRoulette(
                options: _options,
                selectedId: value,
                enabled: enabled,
                showQuickAdd: widget.showQuickAdd,
                onQuickAdd: widget.onQuickAdd == null ? null : _runQuickAdd,
                onSelect: (id) {
                  if (id == _rootValue) {
                    widget.onChanged(null);
                    return;
                  }
                  for (final c in _candidates) {
                    if (c.node.id == id) {
                      widget.onChanged(c.node);
                      return;
                    }
                  }
                },
              )
            : _buildDropdown(enabled, value, knownIds, menuMaxHeight);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        selector,
        if (_loadError != null) ...[
          const SizedBox(height: 6),
          Text(
            _loadError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdown(
    bool enabled,
    String? value,
    Set<String> knownIds,
    double menuMaxHeight,
  ) {
    final entries = <DropdownMenuEntry<String>>[
      if (widget.allowRoot)
        const DropdownMenuEntry(
          value: _rootValue,
          label: AppStrings.rootLocation,
        ),
      for (final c in _candidates)
        DropdownMenuEntry(
          value: c.node.id,
          label:
              '${inventoryDisplayName(c.node.name)} ${AppStrings.contentCount(c.childCount)}',
          leadingIcon: SizedBox(
            width: _visualDepth(c.depth) * _indentPerLevel,
          ),
          style: MenuItemButton.styleFrom(
            visualDensity: VisualDensity.compact,
          ),
        ),
      if (value != null &&
          value != _rootValue &&
          !knownIds.contains(value) &&
          widget.selected != null)
        DropdownMenuEntry(
          value: value,
          label: inventoryDisplayName(widget.selected!.name),
        ),
    ];

    return DropdownMenu<String>(
      key: ValueKey('parent-${value ?? 'none'}-${_candidates.length}'),
      enabled: enabled,
      initialSelection: entries.any((e) => e.value == value) ? value : null,
      expandedInsets: EdgeInsets.zero,
      menuHeight: menuMaxHeight,
      hintText: AppStrings.chooseParent,
      requestFocusOnTap: false,
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      dropdownMenuEntries: entries,
      onSelected: !enabled
          ? null
          : (next) {
              if (next == null) return;
              if (next == _rootValue) {
                widget.onChanged(null);
                return;
              }
              for (final c in _candidates) {
                if (c.node.id == next) {
                  widget.onChanged(c.node);
                  return;
                }
              }
            },
    );
  }
}

class _ParentOption {
  const _ParentOption({
    required this.id,
    required this.label,
    required this.depth,
    required this.childCount,
    required this.node,
    this.followingDepths = const [],
  });

  final String id;
  final String label;
  final int depth;
  final int? childCount;
  final InventoryNode? node;
  final List<int> followingDepths;
}

/// Tree-faithful position wheel: guides, icons, colors, counts, tree `+`.
class _ParentTreeRoulette extends StatelessWidget {
  const _ParentTreeRoulette({
    required this.options,
    required this.selectedId,
    required this.enabled,
    required this.showQuickAdd,
    required this.onQuickAdd,
    required this.onSelect,
  });

  final List<_ParentOption> options;
  final String? selectedId;
  final bool enabled;
  final bool showQuickAdd;
  final Future<void> Function()? onQuickAdd;
  final ValueChanged<String> onSelect;

  int _indexOf(String? id) {
    if (options.isEmpty) return 0;
    if (id == null) {
      final root = options.indexWhere((o) => o.id == '');
      return root < 0 ? 0 : root;
    }
    final i = options.indexWhere((o) => o.id == id);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final index = _indexOf(selectedId);
    final label = options.isEmpty
        ? AppStrings.chooseParent
        : options[index].label;
    return InventoryCompactRoulette(
      itemCount: options.length,
      selectedIndex: index,
      enabled: enabled && options.isNotEmpty,
      semanticsLabel: AppStrings.hierarchyPosition,
      semanticsValue: label,
      viewportHeight: parentTreeRouletteHeight,
      itemExtent: parentTreeRouletteItemExtent,
      showChrome: true,
      labelForIndex: (i) {
        final o = options[i];
        final count = o.childCount;
        return count == null
            ? o.label
            : '${o.label} ${AppStrings.contentCount(count)}';
      },
      onSelectedIndexChanged: (i) {
        if (i < 0 || i >= options.length) return;
        onSelect(options[i].id);
      },
      itemBuilder: (context, i, selected) {
        final option = options[i];
        return _ParentTreeRow(
          option: option,
          selected: selected,
          showQuickAdd: showQuickAdd && selected,
          onQuickAdd: onQuickAdd,
        );
      },
    );
  }
}

class _ParentTreeRow extends StatelessWidget {
  const _ParentTreeRow({
    required this.option,
    required this.selected,
    required this.showQuickAdd,
    required this.onQuickAdd,
  });

  final _ParentOption option;
  final bool selected;
  final bool showQuickAdd;
  final Future<void> Function()? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final node = option.node;
    final titleColor = node == null
        ? InventoryColors.petroleumDark
        : inventoryTitleColorForNode(node);
    final muted = !selected;
    final color = muted
        ? Color.lerp(titleColor, InventoryColors.mutedText, 0.45)!
        : titleColor;
    final guide = TreeHierarchy.guideForDepth(
      option.depth,
      option.followingDepths,
    );
    final count = option.childCount;
    final title = count == null
        ? option.label
        : '${option.label} ${AppStrings.contentCount(count)}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (node != null)
                  TreeHierarchyGutter(
                    depth: option.depth,
                    guide: guide,
                    attachmentColor: treeGuideAccentForTitle(color),
                    icon: InventoryNodeLeading(node: node),
                  )
                else
                  SizedBox(
                    width: TreeHierarchy.hierarchyWidthForDepth(0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.account_tree_outlined,
                        size: InventoryNodeLeading.size,
                        color: color,
                      ),
                    ),
                  ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: selected
                            ? TreeHierarchy.titleFontSize
                            : TreeHierarchy.titleFontSize - 1,
                        height: 1.0,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: TreeHierarchy.actionColumnWidth,
            child: showQuickAdd
                ? Center(
                    child: TreeTrailingButton(
                      semanticsLabel: AppStrings.quickAddLocation,
                      onPressed: onQuickAdd == null
                          ? null
                          : () => unawaited(onQuickAdd!()),
                      child: const TreeStrokePlusIcon(),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
