import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/inventory_engine.dart';
import '../../core/domain/reminder_models.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../tree/tree_trailing_controls.dart';
import 'reminder_duration_control.dart';

/// Reminder configuration hosted as a tree sub-line (V4-05-C1).
///
/// Extends the existing consultation/edit sub-line geometry (guides, trailing
/// confirmations). Confirm / cancel reuse [TreeTrailingButton] like valuation
/// and quick-create — not a dialog, bottom sheet, or parallel interaction family.
class ReminderConfigPanel extends StatefulWidget {
  const ReminderConfigPanel({
    super.key,
    required this.engine,
    this.nodeId,
    this.actionId,
    required this.onClose,
    required this.onChanged,
  }) : assert(
         (nodeId == null) != (actionId == null),
         'Exactly one target',
       );

  final InventoryEngine engine;
  final String? nodeId;
  final String? actionId;
  final VoidCallback onClose;
  final VoidCallback onChanged;

  @override
  State<ReminderConfigPanel> createState() => ReminderConfigPanelState();
}

class ReminderConfigPanelState extends State<ReminderConfigPanel> {
  InventoryReminder? _reminder;
  var _loading = true;
  var _saving = false;
  var _draftDays = ReminderDefaults.initialIntervalDays;
  var _draftEnabled = true;
  var _snoozeDays = ReminderDefaults.initialSnoozeDays;
  var _showSnooze = false;

  bool get saving => _saving;
  bool get exists => _reminder != null;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant ReminderConfigPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodeId != widget.nodeId ||
        oldWidget.actionId != widget.actionId) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final reminder = widget.nodeId != null
        ? await widget.engine.getReminderForNode(widget.nodeId!)
        : await widget.engine.getReminderForAction(widget.actionId!);
    if (!mounted) return;
    setState(() {
      _reminder = reminder;
      _draftDays = reminder?.intervalDays ?? ReminderDefaults.initialIntervalDays;
      _draftEnabled = reminder?.enabled ?? true;
      _showSnooze = false;
      _snoozeDays = ReminderDefaults.initialSnoozeDays;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (widget.nodeId != null) {
        await widget.engine.configureNodeReminder(
          widget.nodeId!,
          intervalDays: _draftDays,
          enabled: _draftEnabled,
        );
      } else {
        await widget.engine.configureActionReminder(
          widget.actionId!,
          intervalDays: _draftDays,
          enabled: _draftEnabled,
        );
      }
      widget.onChanged();
      if (mounted) widget.onClose();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    final id = _reminder?.id;
    if (id == null || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.engine.deleteReminder(id);
      widget.onChanged();
      if (mounted) widget.onClose();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _applySnooze() async {
    final id = _reminder?.id;
    if (id == null || _saving || !(_reminder?.enabled ?? false)) return;
    setState(() => _saving = true);
    try {
      await widget.engine.snoozeReminder(id, snoozeDays: _snoozeDays);
      widget.onChanged();
      await _load();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 34,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final exists = _reminder != null;
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 34,
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_outlined,
                  size: 16,
                  color: InventoryColors.petroleum,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    exists
                        ? AppStrings.reminderConfigured
                        : AppStrings.reminderConfigure,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: InventoryColors.mutedText,
                    ),
                  ),
                ),
                ReminderEnabledToggle(
                  enabled: _draftEnabled,
                  compact: true,
                  onChanged: (value) => setState(() => _draftEnabled = value),
                ),
                TreeTrailingButton(
                  semanticsLabel: AppStrings.cancel,
                  onPressed: _saving ? null : widget.onClose,
                  child: const Icon(Icons.close, size: 18),
                ),
                TreeTrailingButton(
                  semanticsLabel: AppStrings.confirm,
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: const Icon(
                    Icons.check,
                    size: 18,
                    color: InventoryColors.mintDeep,
                  ),
                ),
              ],
            ),
          ),
          ReminderDurationControl(
            days: _draftDays,
            enabled: !_saving,
            onDaysChanged: (days) => setState(() => _draftDays = days),
          ),
          if (exists) ...[
            SizedBox(
              height: 34,
              child: Row(
                children: [
                  if (_reminder!.enabled)
                    InkWell(
                      onTap: _saving
                          ? null
                          : () => setState(() => _showSnooze = !_showSnooze),
                      child: Text(
                        _showSnooze
                            ? AppStrings.reminderHideSnooze
                            : AppStrings.reminderSnooze,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: InventoryColors.mintDeep,
                        ),
                      ),
                    ),
                  const Spacer(),
                  TreeTrailingButton(
                    semanticsLabel: AppStrings.reminderRemove,
                    onPressed: _saving ? null : () => unawaited(_remove()),
                    child: const Icon(Icons.delete_outline, size: 18),
                  ),
                ],
              ),
            ),
            if (_showSnooze && _reminder!.enabled) ...[
              ReminderDurationControl(
                days: _snoozeDays,
                enabled: !_saving,
                onDaysChanged: (days) => setState(() => _snoozeDays = days),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: _saving ? null : () => unawaited(_applySnooze()),
                  child: const Text(AppStrings.reminderApplySnooze),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Read-only reminder status for the consultation sub-line (cloche / appui moyen).
class ReminderConsultationLabel extends StatefulWidget {
  const ReminderConsultationLabel({
    super.key,
    required this.engine,
    this.nodeId,
    this.actionId,
  }) : assert(
         (nodeId == null) != (actionId == null),
         'Exactly one target',
       );

  final InventoryEngine engine;
  final String? nodeId;
  final String? actionId;

  @override
  State<ReminderConsultationLabel> createState() =>
      _ReminderConsultationLabelState();
}

class _ReminderConsultationLabelState extends State<ReminderConsultationLabel> {
  InventoryReminder? _reminder;
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant ReminderConsultationLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodeId != widget.nodeId ||
        oldWidget.actionId != widget.actionId) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final reminder = widget.nodeId != null
        ? await widget.engine.getReminderForNode(widget.nodeId!)
        : await widget.engine.getReminderForAction(widget.actionId!);
    if (!mounted) return;
    setState(() {
      _reminder = reminder;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _reminder == null) return const SizedBox.shrink();
    final reminder = _reminder!;
    return Text(
      AppStrings.reminderConsultationLabel(
        days: reminder.intervalDays,
        enabled: reminder.enabled,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: InventoryColors.mutedText,
        fontSize: 13,
      ),
    );
  }
}
