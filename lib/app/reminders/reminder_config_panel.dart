import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/reminder_models.dart';
import '../../core/domain/reminder_policy.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_messages.dart';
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
  var _snoozeMinutes = ReminderDefaults.initialSnoozeMinutes;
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
      _snoozeMinutes = ReminderDefaults.initialSnoozeMinutes;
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
    if (!ReminderPolicy.isSnoozeMinutesAllowed(
      now: DateTime.now(),
      snoozeMinutes: _snoozeMinutes,
    )) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSnoozeTooLate);
      }
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.engine.snoozeReminder(id, snoozeMinutes: _snoozeMinutes);
      widget.onChanged();
      await _load();
    } on InventoryException catch (e) {
      if (mounted && e.code == InventoryErrorCode.invalidReminderSnooze) {
        showInventoryMessage(context, AppStrings.reminderSnoozeTooLate);
      } else if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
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
                Icon(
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
                    style: TextStyle(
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
                  child: Icon(Icons.close, size: 18),
                ),
                TreeTrailingButton(
                  semanticsLabel: AppStrings.confirm,
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: Icon(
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
                        style: TextStyle(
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
              _ReminderSnoozeMinutesRow(
                minutes: _snoozeMinutes,
                enabled: !_saving,
                onMinutesChanged: (m) => setState(() => _snoozeMinutes = m),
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

/// Same-day minute presets for punctual snooze (V4-RAP-04-C1 §4.6).
class _ReminderSnoozeMinutesRow extends StatelessWidget {
  const _ReminderSnoozeMinutesRow({
    required this.minutes,
    required this.onMinutesChanged,
    this.enabled = true,
  });

  final int minutes;
  final ValueChanged<int> onMinutesChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 2),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final preset in ReminderDefaults.snoozePresetMinutes)
            _SnoozePresetChip(
              minutes: preset,
              selected: minutes == preset,
              enabled: enabled &&
                  ReminderPolicy.isSnoozeMinutesAllowed(
                    now: now,
                    snoozeMinutes: preset,
                  ),
              onTap: () => onMinutesChanged(preset),
            ),
        ],
      ),
    );
  }
}

class _SnoozePresetChip extends StatelessWidget {
  const _SnoozePresetChip({
    required this.minutes,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? InventoryColors.mintDeep.withValues(alpha: 0.18)
          : InventoryColors.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? InventoryColors.mintDeep : InventoryColors.outline,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            '$minutes ${AppStrings.reminderSnoozeMinutesUnit}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: enabled
                  ? InventoryColors.petroleumDark
                  : InventoryColors.mutedText,
            ),
          ),
        ),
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
    this.drawerOccurrenceDue,
  }) : assert(
         (nodeId == null) != (actionId == null),
         'Exactly one target',
       );

  final InventoryEngine engine;
  final String? nodeId;
  final String? actionId;

  /// Bell-drawer occurrence for the attention entry. When set, the label shows
  /// age + next due instead of sticky « Pertinent » (C6).
  final DateTime? drawerOccurrenceDue;

  @override
  State<ReminderConsultationLabel> createState() =>
      _ReminderConsultationLabelState();
}

class _ReminderConsultationLabelState extends State<ReminderConsultationLabel> {
  InventoryReminder? _reminder;
  DateTime? _nextDue;
  var _relevant = false;
  var _snoozed = false;
  var _loaded = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReminderConsultationLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodeId != widget.nodeId ||
        oldWidget.actionId != widget.actionId ||
        oldWidget.drawerOccurrenceDue != widget.drawerOccurrenceDue) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    _tick?.cancel();
    final reminder = widget.nodeId != null
        ? await widget.engine.getReminderForNode(widget.nodeId!)
        : await widget.engine.getReminderForAction(widget.actionId!);
    if (!mounted) return;
    if (reminder == null) {
      setState(() {
        _reminder = null;
        _nextDue = null;
        _relevant = false;
        _snoozed = false;
        _loaded = true;
      });
      return;
    }
    final now = DateTime.now();
    final schedulable =
        await widget.engine.isReminderEffectivelySchedulable(reminder.id);
    final nextDue = await widget.engine.nextDueForReminder(reminder.id);
    final relevant = ReminderPolicy.isBellRelevant(
      anchorAt: reminder.anchorAt,
      intervalDays: reminder.intervalDays,
      enabled: reminder.enabled,
      effectivelySchedulable: schedulable,
      snoozeUntil: reminder.snoozeUntil,
      now: now,
      hour: reminder.reminderHour,
      minute: reminder.reminderMinute,
    );
    final snoozed =
        reminder.snoozeUntil != null && now.isBefore(reminder.snoozeUntil!);
    if (!mounted) return;
    setState(() {
      _reminder = reminder;
      _nextDue = nextDue;
      _relevant = relevant;
      _snoozed = snoozed;
      _loaded = true;
    });
    // Refresh every minute only while sub-line is open and due within 24 h.
    if (nextDue != null && nextDue.difference(now).inHours < 24) {
      _tick = Timer(const Duration(minutes: 1), () {
        if (mounted) unawaited(_load());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _reminder == null) return const SizedBox.shrink();
    final reminder = _reminder!;
    final now = DateTime.now();
    final occurrence = widget.drawerOccurrenceDue;
    final String label;
    if (occurrence != null) {
      final age = ReminderPolicy.drawerOccurrenceAgeDays(
        occurrenceDue: occurrence,
        now: now,
      );
      label = AppStrings.reminderDrawerOccurrenceLabel(
        ageDays: age ?? 0,
        enabled: reminder.enabled,
        snoozed: _snoozed,
        nextDue: _nextDue,
        now: now,
      );
    } else {
      label = AppStrings.reminderCountdownLabel(
        enabled: reminder.enabled,
        relevant: _relevant,
        snoozed: _snoozed,
        nextDue: _nextDue,
        now: now,
      );
    }
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: InventoryColors.mutedText,
        fontSize: 13,
      ),
    );
  }
}
