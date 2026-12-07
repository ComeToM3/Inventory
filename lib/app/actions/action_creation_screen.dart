import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/domain/inventory_name.dart';
import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';
import '../discard_changes_dialog.dart';
import '../inventory_action_bar.dart';
import '../inventory_compact_roulette.dart';
import '../inventory_ui.dart';
import '../reminders/reminder_duration_control.dart';
import 'actions_tree_controller.dart';

/// Full creation / edit sheet for an action (V4-03-C4 / V4-05-C4).
///
/// Reuses form chrome ([InventoryActionBar], discard). Fields: target goods,
/// intention title, optional précisions.
class ActionCreationScreen extends StatefulWidget {
  const ActionCreationScreen({
    super.key,
    required this.controller,
    this.contextNode,
    this.existing,
    this.fixedTarget,
    this.includeContextAsTarget = false,
  }) : assert(
          existing != null || contextNode != null || fixedTarget != null,
          'Need a context, fixed target, or existing action',
        );

  final ActionsTreeController controller;

  /// Location or container that scopes the hierarchical target roulette.
  final InventoryNode? contextNode;

  /// When set, opens in edit mode (title only).
  final InventoryAction? existing;

  /// When set (and [existing] null), target is fixed — e.g. `+` on a simple item.
  final InventoryNode? fixedTarget;

  /// When [contextNode] is a container, include it as a selectable target.
  final bool includeContextAsTarget;

  @override
  State<ActionCreationScreen> createState() => _ActionCreationScreenState();
}

class _ActionCreationScreenState extends State<ActionCreationScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _titleFocus = FocusNode();
  var _saving = false;
  String? _error;
  List<ActionsTargetOption> _targets = const [];
  var _targetIndex = 0;
  var _loadingTargets = false;
  InventoryNode? _selectedTarget;
  late final String _initialTitle;
  late final String _initialNotes;
  late final String? _initialTargetId;
  InventoryReminder? _reminder;
  var _reminderDays = ReminderDefaults.initialIntervalDays;
  var _initialReminderDays = ReminderDefaults.initialIntervalDays;
  var _reminderRemoved = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _initialTitle = existing.title;
      _initialNotes = existing.notes ?? '';
      _initialTargetId = existing.targetNodeId;
      _titleController.text = InventoryName.display(existing.title);
      _notesController.text = _initialNotes;
      _selectedTarget = widget.controller.nodeById(existing.targetNodeId);
      unawaited(_loadReminder(existing.id));
    } else if (widget.fixedTarget != null) {
      _selectedTarget = widget.fixedTarget;
      _initialTargetId = widget.fixedTarget!.id;
      _initialTitle = widget.fixedTarget!.name;
      _initialNotes = '';
      _titleController.text = inventoryDisplayName(widget.fixedTarget!.name);
    } else {
      _initialTitle = '';
      _initialNotes = '';
      _initialTargetId = null;
      unawaited(_loadTargets());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _loadReminder(String actionId) async {
    final reminder =
        await widget.controller.engine.getReminderForAction(actionId);
    if (!mounted) return;
    setState(() {
      _reminder = reminder;
      _reminderDays =
          reminder?.intervalDays ?? ReminderDefaults.initialIntervalDays;
      _initialReminderDays = _reminderDays;
      _reminderRemoved = false;
    });
  }

  Future<void> _removeReminder() async {
    final reminder = _reminder;
    final existing = widget.existing;
    if (reminder == null || existing == null || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.controller.engine.deleteReminder(reminder.id);
      if (!mounted) return;
      setState(() {
        _reminder = null;
        _reminderRemoved = true;
        _saving = false;
      });
    } on InventoryException catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppStrings.reminderSaveError;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppStrings.reminderSaveError;
      });
    }
  }

  bool get _dirty {
    final notesDirty =
        _notesController.text.trim() != _initialNotes.trim();
    final reminderDirty = _reminderRemoved ||
        (_reminder != null && _reminderDays != _initialReminderDays);
    if (_isEdit) {
      return _titleController.text.trim() !=
              InventoryName.display(_initialTitle).trim() ||
          notesDirty ||
          reminderDirty;
    }
    final target = _selectedTarget;
    if (target == null) {
      return _titleController.text.trim().isNotEmpty || notesDirty;
    }
    if (target.id != _initialTargetId && _initialTargetId != null) return true;
    return _titleController.text.trim().isNotEmpty || notesDirty;
  }

  Future<void> _loadTargets() async {
    final context = widget.contextNode;
    if (context == null) return;
    setState(() => _loadingTargets = true);
    final targets = await widget.controller.loadHierarchicalTargets(
      context,
      includeScope: widget.includeContextAsTarget,
    );
    if (!mounted) return;
    setState(() {
      _targets = targets;
      _loadingTargets = false;
      if (targets.isNotEmpty) {
        _targetIndex = 0;
        _selectedTarget = targets.first.node;
        if (_titleController.text.trim().isEmpty) {
          _titleController.text =
              inventoryDisplayName(targets.first.node.name);
        }
      }
    });
  }

  void _onTargetChanged(int index) {
    if (index < 0 || index >= _targets.length) return;
    final option = _targets[index];
    setState(() {
      _targetIndex = index;
      _selectedTarget = option.node;
      // Keep title in sync with target when user has not customized it yet.
      final previous = index > 0 ? _targets[index - 1].node : null;
      final next =
          index + 1 < _targets.length ? _targets[index + 1].node : null;
      final currentText = _titleController.text.trim();
      final mirrorsPrevious = previous != null &&
          currentText == inventoryDisplayName(previous.name);
      final mirrorsEmpty = currentText.isEmpty;
      final mirrorsNeighbor = next != null &&
          currentText == inventoryDisplayName(next.name);
      if (mirrorsEmpty || mirrorsPrevious || mirrorsNeighbor) {
        _titleController.text = inventoryDisplayName(option.node.name);
      }
    });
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
      final notes = _notesController.text;
      if (existing != null) {
        final clearNotes = notes.trim().isEmpty;
        await widget.controller.updateAction(
          existing.id,
          title: title,
          notes: clearNotes ? null : notes,
          clearNotes: clearNotes,
        );
        if (!_reminderRemoved &&
            _reminder != null &&
            _reminderDays != _initialReminderDays) {
          await widget.controller.engine.configureActionReminder(
            existing.id,
            intervalDays: _reminderDays,
          );
        }
        if (!mounted) return;
        Navigator.of(context).pop(true);
        return;
      }
      final target = _selectedTarget;
      if (target == null) {
        setState(() {
          _saving = false;
          _error = AppStrings.actionsNeedGoods;
        });
        return;
      }
      await widget.controller.createActionForGoods(
        target,
        title: title,
        notes: notes.trim().isEmpty ? null : notes,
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
        InventoryErrorCode.invalidActionTarget => AppStrings.actionSaveError,
        InventoryErrorCode.actionNotFound => AppStrings.actionUnavailable,
        _ => AppStrings.actionSaveError,
      };

  @override
  Widget build(BuildContext context) {
    final showTargetPicker =
        !_isEdit && widget.fixedTarget == null && widget.contextNode != null;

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
              if (widget.contextNode != null) ...[
                Text(
                  AppStrings.locationType,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  inventoryDisplayName(widget.contextNode!.name),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
              ],
              if (showTargetPicker) ...[
                Text(
                  AppStrings.actionTargetLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                if (_loadingTargets)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_targets.isEmpty)
                  Text(
                    AppStrings.actionsNeedGoods,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                else
                  SizedBox(
                    height: 72,
                    child: InventoryCompactRoulette(
                      itemCount: _targets.length,
                      selectedIndex: _targetIndex.clamp(0, _targets.length - 1),
                      enabled: !_saving,
                      semanticsLabel: AppStrings.actionTargetLabel,
                      labelForIndex: (index) => _targets[index].pathLabel,
                      onSelectedIndexChanged: _onTargetChanged,
                    ),
                  ),
                const SizedBox(height: 20),
              ] else if (_selectedTarget != null) ...[
                Text(
                  AppStrings.actionTargetLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  inventoryDisplayName(_selectedTarget!.name),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
              ],
              Text(
                AppStrings.actionTitleLabel,
                style: Theme.of(context).textTheme.labelLarge,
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
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                enabled: !_saving,
                minLines: 3,
                maxLines: 6,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                  hintText: AppStrings.actionNotesHint,
                  alignLabelWithHint: true,
                ),
              ),
              if (_reminder != null) ...[
                const SizedBox(height: 20),
                Text(
                  AppStrings.reminderFrequency,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                ReminderDurationControl(
                  days: _reminderDays,
                  enabled: !_saving,
                  onDaysChanged: (days) => setState(() => _reminderDays = days),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () => unawaited(_removeReminder()),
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
                    onPressed: _saving ||
                            (showTargetPicker && _targets.isEmpty)
                        ? null
                        : () => unawaited(_save()),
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
