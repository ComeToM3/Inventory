import 'dart:async';

import 'package:flutter/material.dart';

import '../core/domain/inventory_models.dart';
import '../core/domain/permanent_roots.dart';
import '../core/environment/environment_affinity.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'inventory_hierarchy_step_selector.dart';
import 'inventory_tree_controller.dart';
import 'inventory_ui.dart';

export 'inventory_hierarchy_step_selector.dart'
    show
        HierarchyStepOption,
        InventoryHierarchyStepSelector,
        hierarchyStepItemExtent,
        hierarchyStepSurfaceHeight,
        parentTreeRouletteHeight,
        parentTreeRouletteItemExtent;

/// In-form parent / position selector (V4-14-C10 / V4-17).
///
/// Loads containment candidates then renders
/// [InventoryHierarchyStepSelector]. Optional `+` creates a location inline.
///
/// With [assistName] / [assistType], real locations fitting the object are
/// offered under the selector (ENV-04). With [preselectFromName], the best
/// unambiguous one is selected directly while the user has not chosen a
/// position: a later explicit choice always prevails, and when the name no
/// longer fits anything the default position comes back.
///
/// With [correspondenceSourceId] (a need being acquired), the position
/// corresponding by identity to the source's place comes first: a name
/// match is kept only inside it (ENV-03, ACH-01).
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
    this.trailingWidth,
    this.assistName,
    this.assistType,
    this.preselectFromName = false,
    this.correspondenceSourceId,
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

  /// Kept for call-site compatibility; unused since `+` lives in the row.
  final double? trailingWidth;

  /// Object being placed, for destination assistance.
  final String? assistName;
  final NodeType? assistType;

  /// The current position is only a default: the name may replace it.
  final bool preselectFromName;

  /// Node whose place has a correspondent in this space.
  final String? correspondenceSourceId;

  @override
  State<InventoryParentField> createState() => InventoryParentFieldState();
}

class InventoryParentFieldState extends State<InventoryParentField> {
  static const _rootValue = '';
  var _loading = true;
  String? _loadError;
  List<({InventoryNode node, String pathLabel, int depth, int childCount})>
      _candidates = const [];

  /// Base and linked nodes → catalogue place id (ENV-03 identity).
  Map<String, String> _placeOfNode = const {};

  /// Position corresponding to [InventoryParentField.correspondenceSourceId].
  String? _correspondingId;

  /// Set once the user picks a position (selector, proposal, `+`): from
  /// then on the name never moves the selection.
  var _userChose = false;

  /// Position before any automatic preselection, restored when the name no
  /// longer fits a location.
  InventoryNode? _defaultSelection;
  var _defaultCaptured = false;

  /// Last selection this field made by itself.
  String? _autoSelectedId;

  bool get _assists =>
      widget.assistName != null && widget.assistType != null;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  @override
  void didUpdateWidget(covariant InventoryParentField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.excludingSubtreeRootId != widget.excludingSubtreeRootId ||
        oldWidget.forChildType != widget.forChildType ||
        oldWidget.controller != widget.controller) {
      // Another space or scope: a fresh, unchosen position.
      _defaultCaptured = false;
      _userChose = false;
      unawaited(_reload());
      return;
    }
    final selectedId = widget.selected?.id;
    if (selectedId != oldWidget.selected?.id &&
        selectedId != _autoSelectedId &&
        _defaultCaptured) {
      // Changed from outside this field (inline `+`, screen reset…).
      _userChose = true;
    }
    if (oldWidget.assistName != widget.assistName ||
        oldWidget.assistType != widget.assistType) {
      _schedulePreselection();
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
      final placeOfNode = _assists
          ? await widget.controller.loadPlaceOfLinkedNodes()
          : const <String, String>{};
      final sourceId = widget.correspondenceSourceId;
      final correspondingId = sourceId == null
          ? null
          : await widget.controller.engine.correspondingPosition(
              sourceId,
              widget.controller.space,
            );
      if (!mounted) return;
      setState(() {
        _candidates = candidates;
        _placeOfNode = placeOfNode;
        _correspondingId = correspondingId;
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

  List<InventoryNode> get _realCandidates => [
    for (final c in _candidates)
      if (!PermanentRoots.isPermanentId(c.node.id)) c.node,
  ];

  InventoryNode? get _corresponding {
    final id = _correspondingId;
    if (id == null) return null;
    for (final node in _realCandidates) {
      if (node.id == id) return node;
    }
    return null;
  }

  List<InventoryNode> _assisted() {
    final name = widget.assistName?.trim() ?? '';
    final type = widget.assistType;
    if (name.isEmpty || type == null) return const [];
    final suggested = EnvironmentAffinity.suggest(
      name: name,
      type: type,
      real: _realCandidates,
      placeOfNode: _placeOfNode,
    );
    final corresponding = _corresponding;
    if (corresponding == null) return suggested;
    return [
      corresponding,
      for (final node in suggested)
        if (node.id != corresponding.id) node,
    ];
  }

  InventoryNode? _bestMatch() {
    final name = widget.assistName?.trim() ?? '';
    final type = widget.assistType;
    if (name.isEmpty || type == null) return null;
    final byName = EnvironmentAffinity.preselect(
      name: name,
      type: type,
      real: _realCandidates,
      placeOfNode: _placeOfNode,
    );
    final corresponding = _corresponding;
    if (corresponding == null) return byName;
    if (byName != null && _isWithin(byName, corresponding.id)) return byName;
    return corresponding;
  }

  bool _isWithin(InventoryNode node, String ancestorId) {
    final byId = {for (final c in _candidates) c.node.id: c.node};
    final seen = <String>{};
    String? cursor = node.id;
    while (cursor != null && seen.add(cursor)) {
      if (cursor == ancestorId) return true;
      cursor = byId[cursor]?.parentId;
    }
    return false;
  }

  void _select(InventoryNode? node, {required bool automatic}) {
    if (automatic) {
      _autoSelectedId = node?.id;
    } else {
      _userChose = true;
    }
    widget.onChanged(node);
  }

  /// ENV-04: follows the name while the position is still the default.
  /// An empty name (form cleared to continue) keeps the current position.
  void _schedulePreselection() {
    if (!widget.preselectFromName || _userChose || _loading) return;
    if ((widget.assistName?.trim() ?? '').isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _userChose || _loading) return;
      final current = widget.selected;
      final target = _bestMatch() ??
          (current != null && current.id == _autoSelectedId
              ? _defaultSelection
              : current);
      if (target?.id == current?.id) return;
      _select(target, automatic: true);
    });
  }

  void _syncSelectionWithCandidates() {
    final selected = widget.selected;
    final knownIds = {for (final c in _candidates) c.node.id};
    final valid = selected == null
        ? widget.allowRoot
        : knownIds.contains(selected.id);
    if (valid) {
      _captureDefault(selected);
      _schedulePreselection();
      return;
    }
    if (_candidates.isEmpty) {
      _captureDefault(null);
      if (selected == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.selected != null) {
          _select(null, automatic: true);
        }
      });
      return;
    }
    final first = _candidates.first.node;
    _captureDefault(first);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final current = widget.selected;
      if (current != null && knownIds.contains(current.id)) return;
      _select(first, automatic: true);
      _schedulePreselection();
    });
  }

  void _captureDefault(InventoryNode? node) {
    if (_defaultCaptured) return;
    _defaultCaptured = true;
    _defaultSelection = node;
    _autoSelectedId = node?.id;
  }

  String? get _selectedValue {
    final selectedId = widget.selected?.id;
    if (selectedId == null) {
      return widget.allowRoot ? _rootValue : null;
    }
    return selectedId;
  }

  int _visualDepth(int depth) => depth + (widget.allowRoot ? 1 : 0);

  List<HierarchyStepOption> get _options => [
    if (widget.allowRoot)
      const HierarchyStepOption(
        id: _rootValue,
        label: AppStrings.rootLocation,
        depth: 0,
      ),
    for (final c in _candidates)
      HierarchyStepOption(
        id: c.node.id,
        label: inventoryDisplayName(c.node.name),
        depth: _visualDepth(c.depth),
        childCount: c.childCount,
        node: c.node,
      ),
  ];

  Future<void> _runQuickAdd() async {
    final add = widget.onQuickAdd;
    if (add == null) return;
    await add();
    if (mounted) await _reload();
  }

  void _onSelect(String id) {
    if (id == _rootValue) {
      _select(null, automatic: false);
      return;
    }
    for (final c in _candidates) {
      if (c.node.id == id) {
        _select(c.node, automatic: false);
        return;
      }
    }
  }

  /// A nested node reads with its parent (« Cuisine › Réfrigérateur »);
  /// homonyms still alike read by their full path (ENV-03/04).
  List<String> _chipLabels(List<InventoryNode> suggestions) {
    final byId = {for (final c in _candidates) c.node.id: c};
    final labels = [
      for (final node in suggestions)
        switch (byId[node.parentId]) {
          final parent? when !PermanentRoots.isPermanentId(parent.node.id) =>
            '${inventoryDisplayName(parent.node.name)} › '
                '${inventoryDisplayName(node.name)}',
          _ => inventoryDisplayName(node.name),
        },
    ];
    return [
      for (var i = 0; i < suggestions.length; i++)
        if (labels.where((label) => label == labels[i]).length > 1)
          byId[suggestions[i].id]?.pathLabel ?? labels[i]
        else
          labels[i],
    ];
  }

  Widget _assistance(List<InventoryNode> suggestions, bool enabled) {
    final labels = _chipLabels(suggestions);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            AppStrings.locationSuggestionsLabel,
            style: TextStyle(fontSize: 12, color: InventoryColors.mutedText),
          ),
          for (final (index, node) in suggestions.indexed)
            Semantics(
              label: labels[index],
              excludeSemantics: true,
              selected: widget.selected?.id == node.id,
              button: true,
              child: ChoiceChip(
                visualDensity: VisualDensity.compact,
                selected: widget.selected?.id == node.id,
                showCheckmark: false,
                label: Text(labels[index]),
                onSelected: enabled
                    ? (_) => _select(node, automatic: false)
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && _loadError == null && !_loading;
    final assisted = _loading ? const <InventoryNode>[] : _assisted();

    final selector = _loading
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: LinearProgressIndicator(minHeight: 2),
          )
        : InventoryHierarchyStepSelector(
            options: _options,
            selectedId: _selectedValue,
            enabled: enabled,
            showQuickAdd: widget.showQuickAdd,
            onQuickAdd: widget.onQuickAdd == null ? null : _runQuickAdd,
            onSelect: _onSelect,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        selector,
        if (assisted.isNotEmpty) _assistance(assisted, enabled),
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
}
