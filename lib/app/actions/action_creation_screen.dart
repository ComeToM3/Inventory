import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/action_notes.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/inventory_name.dart';
import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';
import '../discard_changes_dialog.dart';
import '../inventory_action_bar.dart';
import '../inventory_hierarchy_step_selector.dart';
import '../inventory_ui.dart';
import '../reminders/reminder_desired_time_selector.dart';
import 'action_notes_editor.dart';
import 'actions_tree_controller.dart';

/// Full creation / edit sheet for an action (V4-03-C4 / V4-05-C4 / V4-ACT-06).
///
/// Create: optional préassociation ([fixedTarget]); otherwise hierarchical
/// selector (± locations for context) or `+` name mode for a new simple goods.
/// Title starts empty for manual creates. Edit: associated goods immutable.
class ActionCreationScreen extends StatefulWidget {
  const ActionCreationScreen({
    super.key,
    required this.controller,
    this.contextNode,
    this.existing,
    this.fixedTarget,
    this.includeContextAsTarget = false,
  });

  final ActionsTreeController controller;

  /// Optional scope for the hierarchical target selector (legacy / nested).
  final InventoryNode? contextNode;

  /// When set, opens in edit mode.
  final InventoryAction? existing;

  /// When set (and [existing] null), goods are fixed (swipe Biens).
  final InventoryNode? fixedTarget;

  /// When [contextNode] is a container, include it as a selectable target.
  final bool includeContextAsTarget;

  @override
  State<ActionCreationScreen> createState() => _ActionCreationScreenState();
}

class _ActionCreationScreenState extends State<ActionCreationScreen> {
  final _titleController = TextEditingController();
  final _titleFocus = FocusNode();
  final _newGoodsController = TextEditingController();
  final _newGoodsFocus = FocusNode();
  final List<TextEditingController> _notePointControllers = [];
  var _saving = false;
  String? _error;
  List<ActionsTargetOption> _targets = const [];
  var _targetIndex = 0;
  var _loadingTargets = false;
  InventoryNode? _selectedTarget;
  var _creatingNewGoods = false;
  List<GoodsNameMatch> _nameMatches = const [];
  late final String _initialTitle;
  late final String _initialNotes;
  late final String? _initialTargetId;
  InventoryReminder? _reminder;
  var _reminderDays = ReminderDefaults.initialIntervalDays;
  var _initialReminderDays = ReminderDefaults.initialIntervalDays;
  var _reminderHour = ReminderDefaults.morningHour;
  var _initialReminderHour = ReminderDefaults.morningHour;
  var _reminderMinute = ReminderDefaults.morningMinute;
  var _initialReminderMinute = ReminderDefaults.morningMinute;
  /// FIC-04: whether the fiche shows a reminder. Activation, configuration
  /// and removal stay local until save, which writes them with the action;
  /// cancel leaves the stored reminder untouched.
  var _reminderOn = false;

  /// Edit only: the stored reminder is read asynchronously; activation waits
  /// for it so a draft never overwrites an unseen reminder.
  late bool _reminderLoaded;

  bool get _isEdit => widget.existing != null;

  bool get _removesReminder => _reminder != null && !_reminderOn;

  bool get _canPickTarget =>
      !_isEdit && widget.fixedTarget == null;

  String? get _serializedNotes => ActionNotes.serialize(
        _notePointControllers.map((c) => c.text),
      );

  static bool _isAdmissibleTarget(InventoryNode node) =>
      node.type == NodeType.item || node.type == NodeType.itemContainer;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _reminderLoaded = existing == null;
    if (existing != null) {
      _initialTitle = existing.title;
      _initialNotes = existing.notes ?? '';
      _initialTargetId = existing.targetNodeId;
      _titleController.text = InventoryName.display(existing.title);
      _seedNotePoints(ActionNotes.parse(existing.notes));
      _selectedTarget = widget.controller.nodeById(existing.targetNodeId);
      // §3.8 / ACT-07: first full-sheet open clears the indicator (even if cancelled).
      unawaited(_clearAwaitingSheetConsultation());
      // V4-RAP-04-C2 A: effective fiche open acknowledges current reminder attention.
      unawaited(_acknowledgeReminderAttention(existing.id));
      unawaited(_loadReminder(existing.id));
    } else if (widget.fixedTarget != null) {
      _selectedTarget = widget.fixedTarget;
      _initialTargetId = widget.fixedTarget!.id;
      _initialTitle = '';
      _initialNotes = '';
      // V4-ACT-06: no title prefill with goods name.
    } else {
      _initialTitle = '';
      _initialNotes = '';
      _initialTargetId = null;
      unawaited(_loadTargets());
    }
  }

  void _seedNotePoints(List<String> points) {
    for (final point in points) {
      _notePointControllers.add(TextEditingController(text: point));
    }
  }

  void _addNotePoint() {
    setState(() {
      _notePointControllers.add(TextEditingController());
    });
  }

  void _removeNotePointAt(int index) {
    if (index < 0 || index >= _notePointControllers.length) return;
    setState(() {
      _notePointControllers.removeAt(index).dispose();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocus.dispose();
    _newGoodsController.dispose();
    _newGoodsFocus.dispose();
    for (final controller in _notePointControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _clearAwaitingSheetConsultation() async {
    final existing = widget.existing;
    if (existing == null || !existing.awaitingSheetConsultation) return;
    try {
      await widget.controller.markSheetConsulted(existing.id);
    } catch (_) {
      // Non-blocking: consultation UI must still open.
    }
  }

  Future<void> _acknowledgeReminderAttention(String actionId) async {
    try {
      await widget.controller.engine.acknowledgeReminderAttentionForAction(
        actionId,
      );
    } catch (_) {
      // Non-blocking: fiche must still open.
    }
  }

  Future<void> _loadReminder(String actionId) async {
    final reminder =
        await widget.controller.engine.getReminderForAction(actionId);
    if (!mounted) return;
    setState(() {
      _reminderLoaded = true;
      _reminder = reminder;
      _reminderDays =
          reminder?.intervalDays ?? ReminderDefaults.initialIntervalDays;
      _initialReminderDays = _reminderDays;
      _reminderHour = reminder?.reminderHour ?? ReminderDefaults.morningHour;
      _initialReminderHour = _reminderHour;
      _reminderMinute =
          reminder?.reminderMinute ?? ReminderDefaults.morningMinute;
      _initialReminderMinute = _reminderMinute;
      _reminderOn = reminder != null;
    });
  }

  /// Reactivating a stored reminder removed in this session restores its
  /// saved configuration; a new reminder starts from the defaults.
  void _activateReminderDraft() {
    setState(() {
      _reminderOn = true;
      if (_reminder != null) {
        _reminderDays = _initialReminderDays;
        _reminderHour = _initialReminderHour;
        _reminderMinute = _initialReminderMinute;
      } else {
        _reminderDays = ReminderDefaults.initialIntervalDays;
        _initialReminderDays = ReminderDefaults.initialIntervalDays;
        _reminderHour = ReminderDefaults.morningHour;
        _reminderMinute = ReminderDefaults.morningMinute;
      }
      _error = null;
    });
  }

  /// Draft to write with the action, or null when the stored reminder is
  /// untouched. Only changed fields are sent, so a time-only change keeps
  /// the anchor (RAP-09).
  ActionReminderDraft? get _reminderDraft {
    if (!_reminderOn) return null;
    if (_reminder == null) {
      return ActionReminderDraft(
        intervalDays: _reminderDays,
        reminderHour: _reminderHour,
        reminderMinute: _reminderMinute,
      );
    }
    final daysChanged = _reminderDays != _initialReminderDays;
    final timeChanged = _reminderHour != _initialReminderHour ||
        _reminderMinute != _initialReminderMinute;
    if (!daysChanged && !timeChanged) return null;
    return ActionReminderDraft(
      intervalDays: daysChanged ? _reminderDays : null,
      reminderHour: timeChanged ? _reminderHour : null,
      reminderMinute: timeChanged ? _reminderMinute : null,
    );
  }

  void _removeReminder() {
    if (_saving) return;
    setState(() {
      _reminderOn = false;
      _error = null;
    });
  }

  bool get _dirty {
    final notesDirty =
        (_serializedNotes ?? '') !=
        (ActionNotes.serialize(ActionNotes.parse(_initialNotes)) ?? '');
    final reminderDirty = _removesReminder || _reminderDraft != null;
    if (_isEdit) {
      return _titleController.text.trim() !=
              InventoryName.display(_initialTitle).trim() ||
          notesDirty ||
          reminderDirty;
    }
    if (_creatingNewGoods && _newGoodsController.text.trim().isNotEmpty) {
      return true;
    }
    if (_titleController.text.trim().isNotEmpty ||
        notesDirty ||
        reminderDirty) {
      return true;
    }
    if (_selectedTarget != null && _selectedTarget!.id != _initialTargetId) {
      return true;
    }
    return false;
  }

  Future<void> _loadTargets() async {
    setState(() => _loadingTargets = true);
    final List<ActionsTargetOption> targets;
    final context = widget.contextNode;
    if (context != null) {
      targets = await widget.controller.loadHierarchicalTargets(
        context,
        includeScope: widget.includeContextAsTarget,
      );
    } else {
      targets = await widget.controller.loadAllAdmissibleGoodsTargets();
    }
    if (!mounted) return;
    setState(() {
      _targets = targets;
      _loadingTargets = false;
      _targetIndex = 0;
      // Association not required at open (FAB). Selector shows first option;
      // only an admissible goods selection sets the target.
      if (targets.isEmpty) {
        _selectedTarget = null;
      } else {
        final first = targets.first;
        _selectedTarget =
            _isAdmissibleTarget(first.node) ? first.node : null;
      }
    });
  }

  void _onTargetIdSelected(String id) {
    final index = _targets.indexWhere((t) => t.node.id == id);
    if (index < 0) return;
    final option = _targets[index];
    setState(() {
      _targetIndex = index;
      _nameMatches = const [];
      _error = null;
      if (_isAdmissibleTarget(option.node)) {
        _selectedTarget = option.node;
      } else {
        // Location / structural: browse only — association requires a goods.
        _selectedTarget = null;
      }
    });
  }

  List<HierarchyStepOption> get _targetStepOptions => [
        for (final t in _targets)
          HierarchyStepOption(
            id: t.node.id,
            label: inventoryDisplayName(t.node.name),
            depth: t.depth,
            node: t.node,
          ),
      ];

  Future<void> _enterNewGoodsMode() async {
    setState(() {
      _creatingNewGoods = true;
      _nameMatches = const [];
      _error = null;
      _newGoodsController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _newGoodsFocus.requestFocus();
    });
  }

  void _exitNewGoodsMode() {
    setState(() {
      _creatingNewGoods = false;
      _nameMatches = const [];
      _error = null;
      _newGoodsController.clear();
    });
  }

  void _associateMatch(GoodsNameMatch match) {
    setState(() {
      _selectedTarget = match.node;
      _creatingNewGoods = false;
      _nameMatches = const [];
      _error = null;
      _newGoodsController.clear();
      final index = _targets.indexWhere((t) => t.node.id == match.node.id);
      if (index >= 0) _targetIndex = index;
    });
  }

  Future<void> _refreshNameMatches() async {
    final name = _newGoodsController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMatches = const []);
      return;
    }
    final matches =
        await widget.controller.engine.listGoodsNameMatches(name);
    if (!mounted) return;
    setState(() => _nameMatches = matches);
  }

  Future<void> _popIfAllowed() async {
    if (_dirty) {
      final discard = await confirmDiscardChanges(
        context,
        title: _isEdit ? AppStrings.editDiscardTitle : AppStrings.discardTitle,
      );
      if (!discard || !mounted) return;
    }
    if (mounted) Navigator.of(context).pop(false);
  }

  Future<void> _save() async {
    if (_saving) return;
    final existing = widget.existing;
    final title = _titleController.text;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final notes = _serializedNotes;
      final reminder = _reminderDraft;
      if (existing != null) {
        if (!_dirty) {
          // No effective change: close without writing anything.
          if (!mounted) return;
          Navigator.of(context).pop(false);
          return;
        }
        final clearNotes = notes == null;
        await widget.controller.updateAction(
          existing.id,
          title: title,
          notes: notes,
          clearNotes: clearNotes,
          reminder: reminder,
          removeReminder: _removesReminder,
        );
        if (!mounted) return;
        Navigator.of(context).pop(true);
        return;
      }

      if (title.trim().isEmpty) {
        setState(() {
          _saving = false;
          _error = AppStrings.nameRequired;
        });
        return;
      }

      if (_creatingNewGoods) {
        final goodsName = _newGoodsController.text.trim();
        if (goodsName.isEmpty) {
          setState(() {
            _saving = false;
            _error = AppStrings.nameRequired;
          });
          return;
        }
        final matches =
            await widget.controller.engine.listGoodsNameMatches(goodsName);
        if (!mounted) return;
        if (matches.isNotEmpty) {
          setState(() {
            _saving = false;
            _nameMatches = matches;
            _error = AppStrings.actionGoodsNameMatches;
          });
          return;
        }
        await widget.controller.createActionWithNewSimpleGoods(
          goodsName: goodsName,
          actionTitle: title,
          actionNotes: notes,
          reminder: reminder,
        );
        if (!mounted) return;
        Navigator.of(context).pop(true);
        return;
      }

      final target = _selectedTarget;
      if (target == null || !_isAdmissibleTarget(target)) {
        setState(() {
          _saving = false;
          _error = AppStrings.actionsNeedGoods;
        });
        return;
      }
      await widget.controller.createActionForGoods(
        target,
        title: title,
        notes: notes,
        reminder: reminder,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on InventoryException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _mapError(error);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppStrings.actionSaveError;
      });
    }
  }

  String _mapError(InventoryException error) => switch (error.code) {
        InventoryErrorCode.emptyName => AppStrings.nameRequired,
        InventoryErrorCode.nameTooLong =>
          AppStrings.nameTooLong(InventoryName.maxLength),
        InventoryErrorCode.duplicateGoodsName =>
          AppStrings.actionGoodsNameMatches,
        InventoryErrorCode.invalidActionTarget => AppStrings.actionSaveError,
        InventoryErrorCode.actionNotFound => AppStrings.actionUnavailable,
        _ => AppStrings.actionSaveError,
      };

  String _matchLocationLabel(GoodsNameMatch match) {
    final parent = match.parentName;
    if (parent == null || parent.isEmpty) return match.node.name;
    return '${inventoryDisplayName(match.node.name)} · ${inventoryDisplayName(parent)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _popIfAllowed();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEdit ? AppStrings.edit : AppStrings.addAction,
          ),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => unawaited(_popIfAllowed()),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              if (_canPickTarget) ...[
                Text(
                  AppStrings.actionTargetLabel,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                if (_creatingNewGoods) ...[
                  TextField(
                    controller: _newGoodsController,
                    focusNode: _newGoodsFocus,
                    enabled: !_saving,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(InventoryName.maxLength),
                    ],
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      labelText: AppStrings.actionNewGoodsLabel,
                      hintText: AppStrings.actionNewGoodsHint,
                    ),
                    onChanged: (_) => unawaited(_refreshNameMatches()),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _saving ? null : _exitNewGoodsMode,
                      child: const Text(AppStrings.actionBackToGoodsSelect),
                    ),
                  ),
                  if (_nameMatches.isNotEmpty) ...[
                    Text(
                      AppStrings.actionGoodsNameMatches,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final match in _nameMatches)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(_matchLocationLabel(match)),
                        trailing: TextButton(
                          onPressed: _saving
                              ? null
                              : () => _associateMatch(match),
                          child: const Text(AppStrings.actionAssociateExisting),
                        ),
                      ),
                  ],
                ] else if (_loadingTargets)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_targets.isEmpty)
                  Text(
                    AppStrings.actionsNeedGoods,
                    style: TextStyle(color: theme.colorScheme.error),
                  )
                else
                  InventoryHierarchyStepSelector(
                    options: _targetStepOptions,
                    selectedId: _targets.isEmpty
                        ? null
                        : _targets[_targetIndex.clamp(0, _targets.length - 1)]
                            .node
                            .id,
                    enabled: !_saving,
                    showQuickAdd: true,
                    quickAddSemanticsLabel: AppStrings.quickAddGoods,
                    onQuickAdd: _enterNewGoodsMode,
                    semanticsLabel: AppStrings.actionTargetLabel,
                    emptySemanticsValue: AppStrings.actionsNeedGoods,
                    onSelect: _onTargetIdSelected,
                  ),
                const SizedBox(height: 20),
              ] else if (_selectedTarget != null) ...[
                Text(
                  AppStrings.actionTargetLabel,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  inventoryDisplayName(_selectedTarget!.name),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
              ],
              Text(
                AppStrings.actionTitleLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                focusNode: _titleFocus,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(InventoryName.maxLength),
                ],
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.actionNotesLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ActionNotesEditor(
                controllers: _notePointControllers,
                enabled: !_saving,
                onAdd: _addNotePoint,
                onRemoveAt: _removeNotePointAt,
              ),
              if (!_reminderLoaded)
                const SizedBox.shrink()
              else if (!_reminderOn) ...[
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _saving ? null : _activateReminderDraft,
                    icon: const Icon(Icons.notifications_outlined, size: 18),
                    label: const Text(AppStrings.reminderActivate),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 20),
                Text(
                  AppStrings.reminderFrequency,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                ReminderIntervalDaysSelector(
                  days: _reminderDays,
                  legacyDays: _initialReminderDays,
                  enabled: !_saving,
                  onDaysChanged: (days) =>
                      setState(() => _reminderDays = days),
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.reminderDesiredTime,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                ReminderDesiredTimeSelector(
                  hour: _reminderHour,
                  minute: _reminderMinute,
                  enabled: !_saving,
                  onHourChanged: (h) => setState(() => _reminderHour = h),
                  onMinuteChanged: (m) => setState(() => _reminderMinute = m),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _saving
                        ? null
                        : _removeReminder,
                    icon: const Icon(Icons.notifications_off_outlined, size: 18),
                    label: const Text(AppStrings.reminderRemove),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              InventoryActionBar(
                errorMessage: _error,
                actions: [
                  InventoryBarAction(
                    label: AppStrings.cancel,
                    onPressed: _saving ? null : () => unawaited(_popIfAllowed()),
                    style: InventoryActionStyle.outlined,
                  ),
                  InventoryBarAction(
                    label: AppStrings.save,
                    icon: _saving ? Icons.add : Icons.check,
                    onPressed: _saving ? null : () => unawaited(_save()),
                    style: InventoryActionStyle.filled,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
