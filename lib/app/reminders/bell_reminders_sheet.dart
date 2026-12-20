import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/domain/action_models.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/inventory_name.dart';
import '../../core/domain/reminder_models.dart';
import '../../core/domain/reminder_policy.dart';
import '../actions/action_consultation_body.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_bubble.dart';
import '../inventory_messages.dart';
import '../inventory_node_leading.dart';
import '../tree/tree_hierarchy.dart';
import '../tree/tree_row_press.dart';
import '../tree/tree_trailing_controls.dart';
import 'bell_reminder_source.dart';
import 'reminder_interval_edit_trailing.dart';

/// Bell-anchored reminder bubble (V4-RAP-01-C4).
///
/// Stretches open from the AppBar bell and retracts on close. Height fits
/// content up to half the screen, preferring whole Action units (no partial
/// cut at the initial viewport). Closing cancels any in-progress interval edit.
class BellRemindersDrawer extends StatefulWidget {
  const BellRemindersDrawer({
    super.key,
    required this.initialEntries,
    required this.source,
    required this.onOpenAction,
    this.onRemindersMutated,
    this.bellCenterX,
  });

  final List<BellReminderEntry> initialEntries;
  final BellReminderSource source;
  final ValueChanged<BellReminderEntry> onOpenAction;
  final Future<void> Function()? onRemindersMutated;

  /// Local X of the bell centre in the body stack (for the caret). Optional.
  final double? bellCenterX;

  @override
  State<BellRemindersDrawer> createState() => BellRemindersDrawerState();
}

class BellRemindersDrawerState extends State<BellRemindersDrawer>
    with SingleTickerProviderStateMixin {
  static const _maxScreenFraction = 0.5;
  static const _caretSize = 10.0;

  late final AnimationController _anim;
  late final Animation<double> _stretch;
  late List<BellReminderEntry> _entries;
  /// Keyed by [_unitKey]: the same action id may exist in both profiles.
  final Set<String> _collapsedActionIds = {};
  String? _editActionId;

  static String? _unitKey(BellReminderEntry entry) {
    final actionId = entry.actionId;
    if (actionId == null) return null;
    return '${entry.profileId ?? ''}:$actionId';
  }
  var _editDraftDays = ReminderDefaults.initialIntervalDays;
  var _editInitialDays = ReminderDefaults.initialIntervalDays;
  var _saving = false;

  final _chromeKey = GlobalKey();
  final _listKeys = <GlobalKey>[];
  double? _listViewportHeight;
  var _measureScheduled = false;

  /// True when an interval draft is open (host must not treat close as commit).
  bool get hasPendingIntervalEdit => _editActionId != null;

  /// Discard draft without persisting (called before host closes the drawer).
  void cancelPendingEdit() {
    if (_editActionId == null) return;
    setState(() => _editActionId = null);
  }

  /// Play retract animation; host unmounts after this completes.
  Future<void> closeAnimated() async {
    cancelPendingEdit();
    if (!_anim.isDismissed) {
      await _anim.reverse();
    }
  }

  @override
  void initState() {
    super.initState();
    _entries = List<BellReminderEntry>.of(widget.initialEntries);
    _syncListKeys();
    _anim = AnimationController(
      vsync: this,
      duration: InventoryBubbleGeometry.revealDuration,
    );
    _stretch = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    _anim.forward();
    _scheduleMeasure();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BellRemindersDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.initialEntries, widget.initialEntries)) {
      _entries = List<BellReminderEntry>.of(widget.initialEntries);
      final living = _entries.map(_unitKey).whereType<String>().toSet();
      _collapsedActionIds.removeWhere((id) => !living.contains(id));
      if (_editActionId != null && !living.contains(_editActionId)) {
        _editActionId = null;
      }
      _syncListKeys();
      _listViewportHeight = null;
      _scheduleMeasure();
    }
  }

  void _syncListKeys() {
    final n = _blocks().length;
    while (_listKeys.length < n) {
      _listKeys.add(GlobalKey());
    }
    if (_listKeys.length > n) {
      _listKeys.removeRange(n, _listKeys.length);
    }
  }

  bool _infoOpenFor(BellReminderEntry entry) {
    final id = _unitKey(entry);
    if (id == null) return false;
    if (entry.space != BellReminderEntry.spaceActions) return false;
    return !_collapsedActionIds.contains(id);
  }

  Future<void> _reloadEntries() async {
    final next = await widget.source.list();
    if (!mounted) return;
    setState(() {
      _entries = List<BellReminderEntry>.of(next);
      final living = next.map(_unitKey).whereType<String>().toSet();
      _collapsedActionIds.removeWhere((id) => !living.contains(id));
      if (_editActionId != null && !living.contains(_editActionId)) {
        _editActionId = null;
      }
      _syncListKeys();
      _listViewportHeight = null;
    });
    _scheduleMeasure();
  }

  void _afterPointer(VoidCallback apply) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      apply();
    });
  }

  void _cancelEdit() {
    if (_editActionId == null) return;
    _afterPointer(() {
      setState(() => _editActionId = null);
      _scheduleMeasure();
    });
  }

  void _startEdit(BellReminderEntry entry) {
    final actionId = _unitKey(entry);
    if (actionId == null || _saving) return;
    final days = entry.reminder.intervalDays;
    _afterPointer(() {
      setState(() {
        _collapsedActionIds.add(actionId);
        _editActionId = actionId;
        _editDraftDays = days;
        _editInitialDays = days;
      });
      _scheduleMeasure();
    });
  }

  void _toggleInfo(BellReminderEntry entry) {
    final actionId = _unitKey(entry);
    if (actionId == null) return;
    _afterPointer(() {
      setState(() {
        _editActionId = null;
        if (_collapsedActionIds.contains(actionId)) {
          _collapsedActionIds.remove(actionId);
        } else {
          _collapsedActionIds.add(actionId);
        }
      });
      _scheduleMeasure();
    });
  }

  Future<void> _acknowledgeSeen(BellReminderEntry entry) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.source
          .engineFor(entry)
          .acknowledgeReminderAttention(entry.reminder.id);
      await widget.onRemindersMutated?.call();
      await _reloadEntries();
    } on InventoryException catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    } catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _commitEdit(BellReminderEntry entry) async {
    final actionId = entry.actionId;
    if (actionId == null || _saving) return;
    final nextDays = _editDraftDays;
    final initial = _editInitialDays;
    setState(() {
      _editActionId = null;
      _saving = true;
    });
    if (nextDays == initial) {
      if (mounted) setState(() => _saving = false);
      _scheduleMeasure();
      return;
    }
    try {
      await widget.source
          .engineFor(entry)
          .setReminderInterval(entry.reminder.id, nextDays);
      await widget.onRemindersMutated?.call();
      await _reloadEntries();
    } on InventoryException catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    } catch (_) {
      if (mounted) {
        showInventoryMessage(context, AppStrings.reminderSaveError);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _requestOpenAction(BellReminderEntry entry) {
    cancelPendingEdit();
    widget.onOpenAction(entry);
  }

  List<BellReminderEntry> _groupToday(DateTime now) => _entries
      .where(
        (e) =>
            ReminderPolicy.drawerOccurrenceAgeDays(
              occurrenceDue: e.occurrenceDue,
              now: now,
            ) ==
            0,
      )
      .toList(growable: false);

  List<BellReminderEntry> _groupPrevious(DateTime now) => _entries
      .where((e) {
        final age = ReminderPolicy.drawerOccurrenceAgeDays(
          occurrenceDue: e.occurrenceDue,
          now: now,
        );
        // Age is informational only — no J2 ceiling (V4-RAP-04-C2 G).
        return age != null && age >= 1;
      })
      .toList(growable: false);

  List<_BubbleBlock> _blocks() {
    final now = DateTime.now();
    final today = _groupToday(now);
    final previous = _groupPrevious(now);
    final out = <_BubbleBlock>[];
    for (var i = 0; i < today.length; i++) {
      out.add(
        _BubbleBlock(
          sectionLabel: i == 0 ? AppStrings.bellSectionToday : null,
          entry: today[i],
        ),
      );
    }
    for (var i = 0; i < previous.length; i++) {
      out.add(
        _BubbleBlock(
          sectionLabel: i == 0 ? AppStrings.bellSectionPrevious : null,
          entry: previous[i],
        ),
      );
    }
    return out;
  }

  void _scheduleMeasure() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      _measureViewport();
    });
  }

  double? _boxHeight(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.size.height;
  }

  void _measureViewport() {
    if (!mounted) return;
    final maxBubble = MediaQuery.sizeOf(context).height * _maxScreenFraction;
    // Caret sits above the card; reserve it so the card itself stays ≤ half-screen.
    final caretReserve = widget.bellCenterX != null ? _caretSize : 0.0;
    final cardBudget = math.max(0.0, maxBubble - caretReserve);
    final chrome = _boxHeight(_chromeKey) ?? 0;
    final listBudget = math.max(0.0, cardBudget - chrome);
    final blocks = _blocks();
    if (blocks.isEmpty) {
      if (_listViewportHeight != 0.0) {
        setState(() => _listViewportHeight = 0.0);
      }
      return;
    }

    final heights = <double>[];
    for (var i = 0; i < blocks.length; i++) {
      final h = i < _listKeys.length ? _boxHeight(_listKeys[i]) : null;
      if (h == null) {
        _scheduleMeasure();
        return;
      }
      heights.add(h);
    }

    var used = 0.0;
    var viewport = 0.0;
    for (var i = 0; i < heights.length; i++) {
      final h = heights[i];
      // Strict whole-unit fit — no partial Action at the initial viewport (C4).
      if (used + h <= listBudget) {
        used += h;
        viewport = used;
      } else if (used == 0) {
        // Single Action taller than the budget: allow max and scroll inside.
        viewport = listBudget;
        break;
      } else {
        break;
      }
    }

    if (_listViewportHeight == null ||
        (_listViewportHeight! - viewport).abs() > 0.5) {
      setState(() => _listViewportHeight = viewport);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxBubble = media.size.height * _maxScreenFraction;
    final blocks = _blocks();
    final caretX = widget.bellCenterX;

    final caretReserve = caretX != null ? _caretSize : 0.0;
    final cardBudget = math.max(0.0, maxBubble - caretReserve);
    final provisionalList = math.max(
      0.0,
      cardBudget - (_boxHeight(_chromeKey) ?? 48),
    );
    final listHeight = _listViewportHeight ?? provisionalList;

    final bubble = InventoryBubbleSurface(
      // Exact height from whole-Action fit — avoid ConstrainedBox compression
      // that would clip the last included Action (C4).
      child: SizedBox(
        height: _entries.isEmpty
            ? null
            : math.min(
                cardBudget,
                (_boxHeight(_chromeKey) ?? 48) + listHeight,
              ),
        child: NotificationListener<SizeChangedLayoutNotification>(
          onNotification: (_) {
            _scheduleMeasure();
            return true;
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizeChangedLayoutNotifier(
                child: KeyedSubtree(
                  key: _chromeKey,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      InventoryBubbleGeometry.contentStart,
                      12,
                      14,
                      6,
                    ),
                    child: Text(
                      AppStrings.bellTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
              if (_entries.isEmpty)
                SizeChangedLayoutNotifier(
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(
                      InventoryBubbleGeometry.contentStart,
                      4,
                      InventoryBubbleGeometry.contentStart,
                      16,
                    ),
                    child: Text(AppStrings.bellEmpty),
                  ),
                )
              else
                SizedBox(
                  height: listHeight,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < blocks.length; i++)
                          SizeChangedLayoutNotifier(
                            child: KeyedSubtree(
                              key: _listKeys[i],
                              child: _buildBlock(blocks[i]),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: InventoryBubbleGeometry.outerPadding,
      child: InventoryBubbleReveal(
        reveal: _stretch,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (caretX != null)
              SizedBox(
                height: _caretSize,
                child: CustomPaint(
                  painter: _BellBubbleCaretPainter(
                    caretCenterX:
                        caretX - InventoryBubbleGeometry.horizontalInset,
                    color: InventoryColors.card,
                    borderColor: InventoryColors.outline,
                  ),
                ),
              ),
            bubble,
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(_BubbleBlock block) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (block.sectionLabel != null)
          _SectionHeader(label: block.sectionLabel!),
        _BellActionRow(
          entry: block.entry,
          engine: widget.source.engineFor(block.entry),
          profileLabel: widget.source.profileLabelFor(block.entry),
          infoOpen: _infoOpenFor(block.entry),
          editing: _unitKey(block.entry) != null &&
              _editActionId == _unitKey(block.entry),
          draftDays: _editDraftDays,
          initialDays: _editInitialDays,
          saving: _saving,
          onToggleInfo: () => _toggleInfo(block.entry),
          onStartEdit: () => _startEdit(block.entry),
          onDraftChanged: (days) => setState(() => _editDraftDays = days),
          onConfirmEdit: () => unawaited(_commitEdit(block.entry)),
          onCancelEdit: _cancelEdit,
          onOpenAction: () => _requestOpenAction(block.entry),
          onAcknowledgeSeen: () => unawaited(_acknowledgeSeen(block.entry)),
          onPressWhileEditing: _cancelEdit,
        ),
      ],
    );
  }
}

class _BubbleBlock {
  const _BubbleBlock({required this.entry, this.sectionLabel});

  final String? sectionLabel;
  final BellReminderEntry entry;
}

/// Upward caret tying the bubble to the AppBar bell.
class _BellBubbleCaretPainter extends CustomPainter {
  const _BellBubbleCaretPainter({
    required this.caretCenterX,
    required this.color,
    required this.borderColor,
  });

  final double caretCenterX;
  final Color color;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final x = caretCenterX
        .clamp(16.0, math.max(16.0, size.width - 16))
        .toDouble();
    final path = Path()
      ..moveTo(x - 9, size.height)
      ..lineTo(x, 0)
      ..lineTo(x + 9, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    final stroke = Path()
      ..moveTo(x - 9, size.height)
      ..lineTo(x, 0)
      ..lineTo(x + 9, size.height);
    canvas.drawPath(
      stroke,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _BellBubbleCaretPainter oldDelegate) =>
      oldDelegate.caretCenterX != caretCenterX ||
      oldDelegate.color != color ||
      oldDelegate.borderColor != borderColor;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 14, 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: InventoryColors.mutedText,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _BellActionRow extends StatelessWidget {
  const _BellActionRow({
    required this.entry,
    required this.engine,
    required this.profileLabel,
    required this.infoOpen,
    required this.editing,
    required this.draftDays,
    required this.initialDays,
    required this.saving,
    required this.onToggleInfo,
    required this.onStartEdit,
    required this.onDraftChanged,
    required this.onConfirmEdit,
    required this.onCancelEdit,
    required this.onOpenAction,
    required this.onAcknowledgeSeen,
    required this.onPressWhileEditing,
  });

  final BellReminderEntry entry;
  final InventoryEngine engine;

  /// Profile of the reminder (transversal bell, RAP-05).
  final String? profileLabel;
  final bool infoOpen;
  final bool editing;
  final int draftDays;
  final int initialDays;
  final bool saving;
  final VoidCallback onToggleInfo;
  final VoidCallback onStartEdit;
  final ValueChanged<int> onDraftChanged;
  final VoidCallback onConfirmEdit;
  final VoidCallback onCancelEdit;
  final VoidCallback onOpenAction;
  final VoidCallback onAcknowledgeSeen;
  final VoidCallback onPressWhileEditing;

  @override
  Widget build(BuildContext context) {
    final isAction = entry.space == BellReminderEntry.spaceActions;
    final origin = entry.actionOrigin ?? ActionOrigin.manual;
    final titleStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 15,
      color: isAction
          ? InventoryColors.actionAccent
          : InventoryColors.strong,
    );
    final title = InventoryName.display(entry.title);
    final bien = InventoryName.display(entry.subtitle);
    final label = isAction ? '$title ($bien)' : title;

    final leading = Icon(
      isAction ? actionLeadingIcon(origin) : Icons.view_in_ar_outlined,
      size: InventoryNodeLeading.size,
      color: isAction
          ? InventoryColors.actionAccent
          : InventoryColors.strong,
    );

    final pressBody = Semantics(
      container: true,
      label: profileLabel == null ? label : '$label, $profileLabel',
      excludeSemantics: true,
      child: TreeRowPressDetector(
        onPress: (_) {
          if (editing) {
            onPressWhileEditing();
            return;
          }
        },
        onMediumHold: editing
            ? null
            : () {
                if (isAction) onToggleInfo();
              },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
          child: Row(
            children: [
              leading,
              const SizedBox(width: TreeHierarchy.iconTextGap),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              if (profileLabel != null) ...[
                const SizedBox(width: 6),
                Text(
                  profileLabel!,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: InventoryColors.mutedText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final trailing = editing
        ? ReminderIntervalEditTrailing(
            draftDays: draftDays,
            initialDays: initialDays,
            onDraftChanged: onDraftChanged,
            onConfirm: onConfirmEdit,
            onCancel: onCancelEdit,
            enabled: !saving,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: TreeHierarchy.reminderColumnWidth,
                child: ReminderFrequencyTrailing(
                  intervalDays: entry.reminder.intervalDays,
                  effective: entry.reminder.enabled,
                  onPressed: saving || !isAction ? null : onStartEdit,
                ),
              ),
              const SizedBox(width: TreeHierarchy.actionColumnWidth),
            ],
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: pressBody),
              trailing,
            ],
          ),
        ),
        if (infoOpen && isAction && entry.actionId != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 4, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: InventoryNodeLeading.size + TreeHierarchy.iconTextGap,
                ),
                Expanded(
                  child: ActionConsultationBody(
                    engine: engine,
                    actionId: entry.actionId!,
                    origin: origin,
                    notes: entry.actionNotes,
                    drawerOccurrenceDue: entry.occurrenceDue,
                  ),
                ),
                SizedBox(
                  width: TreeHierarchy.reminderColumnWidth,
                  height: 34,
                  child: Center(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: saving ? null : onAcknowledgeSeen,
                      child: Text(
                        AppStrings.bellSeen,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: InventoryColors.mintDeep,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: TreeHierarchy.actionColumnWidth,
                  height: 34,
                  child: Center(
                    child: TreeTrailingButton(
                      semanticsLabel: AppStrings.bellConsult,
                      onPressed: saving ? null : onOpenAction,
                      child: Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: InventoryColors.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }
}
