import 'dart:async';

import 'package:flutter/material.dart';

import '../core/database/inventory_database.dart';
import '../core/domain/action_models.dart';
import '../core/domain/inventory_engine.dart';
import '../core/domain/inventory_models.dart';
import '../core/domain/permanent_roots.dart';
import '../core/domain/reminder_models.dart';
import '../core/domain/reminder_policy.dart';
import '../core/reminders/reminder_native_key.dart';
import '../core/reminders/reminder_scheduler.dart';
import 'actions/action_creation_screen.dart';
import 'actions/actions_tree_controller.dart';
import 'actions/actions_tree_screen.dart';
import 'analysis/analysis_history_screen.dart';
import 'analysis/analysis_subject_screen.dart';
import 'analysis/analysis_tree_controller.dart';
import 'analysis/analysis_tree_screen.dart';
import 'app_strings.dart';
import 'app_theme.dart';
import 'help_screen.dart';
import 'inventory_creation_screen.dart';
import 'inventory_history_screen.dart';
import 'inventory_messages.dart';
import 'inventory_search_screen.dart';
import 'inventory_thumb_layout.dart';
import 'inventory_tree_controller.dart';
import 'inventory_tree_screen.dart';
import 'inventory_ui.dart';
import 'profiles/profile_controller.dart';
import 'purchase_history_screen.dart';
import 'reminders/bell_reminder_source.dart';
import 'reminders/bell_reminders_sheet.dart';
import 'settings_screen.dart';
import 'stock_history_screen.dart';

const _spaces = [
  InventorySpace.goods,
  InventorySpace.stock,
  InventorySpace.toBuy,
];

const _actionsTabIndex = 3;
const _analysisTabIndex = 4;
const _tabCount = 5;

/// Ignore horizontal swipes that start near the screen edge (system back).
const _edgeBackGuard = 28.0;
const _swipeVelocity = 280.0;

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    required this.engine,
    required this.database,
    this.reminderScheduler,
    this.onInventoryRestored,
    this.initialReminderId,
    this.profiles,
    this.initialMessage,
  });

  final InventoryEngine engine;
  final InventoryDatabase database;
  final ReminderScheduler? reminderScheduler;
  final Future<void> Function()? onInventoryRestored;

  /// Cold-start navigation from an Android notification (consultation only).
  final String? initialReminderId;

  /// Profiles (ENV-01): active profile, transversal bell (RAP-05) and
  /// switching. Null for a single base (tests).
  final ProfileController? profiles;

  /// Shown once the screen is up (e.g. the profile just opened).
  final String? initialMessage;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with WidgetsBindingObserver {
  late final Map<InventorySpace, InventoryTreeController> _controllers;
  late final Map<InventorySpace, GlobalKey<InventoryTreeScreenState>> _treeKeys;
  late final Map<InventorySpace, GlobalKey<NavigatorState>> _navKeys;
  late final ActionsTreeController _actionsController;
  final _actionsTreeKey = GlobalKey<ActionsTreeScreenState>();
  final _actionsNavKey = GlobalKey<NavigatorState>();
  late final AnalysisTreeController _analysisController;
  final _analysisTreeKey = GlobalKey<AnalysisTreeScreenState>();
  var _actionsFormParked = false;
  /// When true, form routes stay mounted but the tree is shown (UX-03 §4).
  /// Action whose edit fiche is the top Actions route, if any.
  String? _topActionFicheId;

  final _parkedForms = <InventorySpace, bool>{};
  var _spaceIndex = 0;
  double? _swipeStartX;

  /// V4-RAP-01-C3/C4: pastille = count of J0–J2 drawer occurrences (not OS delivery).
  var _bellVisibleCount = 0;
  var _bellDrawerOpen = false;
  var _bellDrawerClosing = false;
  List<BellReminderEntry> _bellDrawerEntries = const [];
  final _bellDrawerKey = GlobalKey<BellRemindersDrawerState>();
  final _bellButtonKey = GlobalKey();
  final _bodyStackKey = GlobalKey();
  double? _bellCenterX;
  Timer? _bellRelevanceTimer;
  late final BellReminderSource _bell =
      widget.profiles?.bellSource ?? EngineBellReminderSource(widget.engine);

  bool get _isActions => _spaceIndex == _actionsTabIndex;

  bool get _isAnalysis => _spaceIndex == _analysisTabIndex;

  /// Projections of Biens without their own tree controller.
  bool get _isProjection => _isActions || _isAnalysis;

  InventorySpace get _space =>
      _isProjection ? InventorySpace.goods : _spaces[_spaceIndex];

  InventoryTreeController get _activeController => _controllers[_space]!;

  InventoryTreeController get _goodsController =>
      _controllers[InventorySpace.goods]!;

  InventoryTreeController get _stockController =>
      _controllers[InventorySpace.stock]!;

  bool get _isStock => !_isProjection && _space == InventorySpace.stock;

  bool get _isToBuy => !_isProjection && _space == InventorySpace.toBuy;

  bool get _canMutateSpace => true;

  bool _navCanPop(InventorySpace space) =>
      _navKeys[space]?.currentState?.canPop() ?? false;

  bool get _actionsNavCanPop =>
      _actionsNavKey.currentState?.canPop() ?? false;

  bool _formsVisible(InventorySpace space) =>
      !_isProjection && _navCanPop(space) && !(_parkedForms[space] ?? false);

  bool get _actionsFormsVisible =>
      _isActions && _actionsNavCanPop && !_actionsFormParked;

  bool get _spaceHasOverlay => _isAnalysis
      ? false
      : _isActions
      ? _actionsFormsVisible
      : _formsVisible(_spaces[_spaceIndex]);

  String get _spaceLabel => _isAnalysis
      ? AppStrings.spaceAnalysis
      : _isActions
      ? AppStrings.spaceActions
      : AppStrings.labelForSpace(_space);

  void _syncOverlayChrome() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controllers = {
      for (final space in _spaces)
        space: InventoryTreeController(widget.engine, space: space),
    };
    _treeKeys = {
      for (final space in _spaces)
        space: GlobalKey<InventoryTreeScreenState>(),
    };
    _navKeys = {
      for (final space in _spaces) space: GlobalKey<NavigatorState>(),
    };
    _actionsController = ActionsTreeController(widget.engine);
    // Read on first display of Analyse, then only when a source changed.
    _analysisController = AnalysisTreeController(widget.engine);
    for (final controller in _controllers.values) {
      controller.loadRoots();
    }
    unawaited(_actionsController.reload());
    for (final engine in _reminderEngines) {
      engine.onReminderSurfaceChanged = _onReminderSurfaceChanged;
    }
    widget.engine.onStructureChanged = _onStructureChanged;
    widget.reminderScheduler?.onOpenReminderFromNotification =
        _openReminderFromNotification;
    widget.profiles?.registerWorkProbe(_hasOpenWork);
    unawaited(_refreshBellIndicator());
    final initial = widget.initialReminderId;
    final message = widget.initialMessage;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (message != null) showInventoryMessage(context, message);
      if (initial != null && initial.isNotEmpty) {
        unawaited(_openReminderFromNotification(initial));
      }
    });
  }

  /// The bell is transversal: a change in any profile refreshes it.
  Iterable<InventoryEngine> get _reminderEngines =>
      widget.profiles?.engines ?? [widget.engine];

  /// A form or fiche is open in a space: the profile cannot change (D9).
  bool _hasOpenWork() =>
      _spaces.any(_navCanPop) ||
      _actionsNavCanPop ||
      (_bellDrawerKey.currentState?.hasPendingIntervalEdit ?? false);

  /// Consulter on another profile's reminder activates that profile (D6);
  /// refused while a form is open here.
  Future<void> _openInProfile(String profileId, String reminderId) async {
    final profiles = widget.profiles;
    if (profiles == null) return;
    final outcome = await profiles.openReminderInProfile(profileId, reminderId);
    if (!mounted) return;
    final message = switch (outcome) {
      ProfileActivation.workInProgress => AppStrings.profileSwitchWorkInProgress,
      ProfileActivation.busy => AppStrings.profileSwitchBusy,
      ProfileActivation.failed ||
      ProfileActivation.missing => AppStrings.profileActivationFailed,
      ProfileActivation.activated || ProfileActivation.alreadyActive => null,
    };
    if (message != null) showInventoryMessage(context, message);
  }

  bool _isForeign(String? profileId) {
    final active = widget.profiles?.active;
    return profileId != null &&
        active != null &&
        profileId != active.storageValue;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bellRelevanceTimer?.cancel();
    for (final engine in _reminderEngines) {
      if (engine.onReminderSurfaceChanged == _onReminderSurfaceChanged) {
        engine.onReminderSurfaceChanged = null;
      }
    }
    if (widget.engine.onStructureChanged == _onStructureChanged) {
      widget.engine.onStructureChanged = null;
    }
    if (widget.reminderScheduler?.onOpenReminderFromNotification ==
        _openReminderFromNotification) {
      widget.reminderScheduler?.onOpenReminderFromNotification = null;
    }
    widget.profiles?.unregisterWorkProbe(_hasOpenWork);
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _actionsController.dispose();
    _analysisController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(() async {
        await widget.reminderScheduler?.applyPendingNativeInterventions();
        await _refreshBellIndicator();
        // V4-RAP-04-C3 / F: silent shade restore if attention still pending.
        await widget.reminderScheduler?.restorePendingAttentionSilently();
      }());
    }
  }

  void _onReminderSurfaceChanged() {
    unawaited(_refreshBellIndicator());
  }

  /// Propagated or confirmed structures (ENV-03/06): loaded levels of the
  /// spaces concerned are reloaded, expansion and position kept.
  void _onStructureChanged(Set<InventorySpace> spaces) {
    if (!mounted) return;
    for (final space in spaces) {
      unawaited(_controllers[space]?.refreshLoadedChildren());
    }
  }

  Future<void> _refreshBellIndicator() async {
    final entries = await _bell.list();
    if (!mounted) return;
    setState(() {
      _bellVisibleCount = entries.length;
      if (_bellDrawerOpen) {
        _bellDrawerEntries = List<BellReminderEntry>.of(entries);
      }
    });
    await _scheduleBellRelevanceWake();
  }

  Future<void> _scheduleBellRelevanceWake() async {
    _bellRelevanceTimer?.cancel();
    final next = await _bell.nextRelevanceAt();
    if (!mounted || next == null) return;
    final delay = next.difference(DateTime.now());
    if (delay.isNegative) {
      unawaited(_refreshBellIndicator());
      return;
    }
    // Cap far-future wakes; resume / mutations still refresh.
    final capped =
        delay > const Duration(hours: 12) ? const Duration(hours: 12) : delay;
    _bellRelevanceTimer = Timer(capped + const Duration(seconds: 1), () {
      unawaited(_refreshBellIndicator());
    });
  }

  Future<void> _handleInventoryRestored() async {
    final callback = widget.onInventoryRestored;
    if (callback != null) await callback();
    for (final controller in _controllers.values) {
      controller.resetAfterRestore();
    }
    _actionsController.resetAfterRestore();
    _analysisController.resetAfterRestore();
    _parkedForms.clear();
    _actionsFormParked = false;
    if (mounted) setState(() {});
    unawaited(_refreshBellIndicator());
  }

  Future<void> _openNodeInTree(String nodeId) async {
    final rootNav = Navigator.of(context, rootNavigator: true);
    if (rootNav.canPop()) {
      rootNav.pop();
    }
    _parkedForms[_space] = true;
    final nav = _navKeys[_space]?.currentState;
    if (nav != null && nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
    _parkedForms[_space] = false;
    _syncOverlayChrome();
    await _treeKeys[_space]?.currentState?.openDetailFor(nodeId);
  }

  double? _measureBellCenterX() {
    final bellCtx = _bellButtonKey.currentContext;
    final bodyCtx = _bodyStackKey.currentContext;
    if (bellCtx == null || bodyCtx == null) return null;
    final bellBox = bellCtx.findRenderObject() as RenderBox?;
    final bodyBox = bodyCtx.findRenderObject() as RenderBox?;
    if (bellBox == null || bodyBox == null) return null;
    if (!bellBox.hasSize || !bodyBox.hasSize) return null;
    final global = bellBox.localToGlobal(bellBox.size.center(Offset.zero));
    return bodyBox.globalToLocal(global).dx;
  }

  Future<void> _toggleBellDrawer() async {
    if (_bellDrawerOpen || _bellDrawerClosing) {
      await _closeBellDrawer();
      return;
    }
    final entries = await _bell.list();
    if (!mounted) return;
    setState(() {
      _bellDrawerEntries = List<BellReminderEntry>.of(entries);
      _bellVisibleCount = entries.length;
      _bellCenterX = _measureBellCenterX();
      _bellDrawerOpen = true;
    });
  }

  Future<void> _closeBellDrawer() async {
    if (!_bellDrawerOpen || _bellDrawerClosing) return;
    _bellDrawerClosing = true;
    _bellDrawerKey.currentState?.cancelPendingEdit();
    await _bellDrawerKey.currentState?.closeAnimated();
    if (!mounted) return;
    setState(() {
      _bellDrawerOpen = false;
      _bellDrawerClosing = false;
    });
    unawaited(_refreshBellIndicator());
    unawaited(_actionsController.reload());
  }

  /// Opens the existing Action fiche without browsing the Actions tree.
  Future<void> _openActionFicheFromBell(BellReminderEntry entry) async {
    if (_isForeign(entry.profileId)) {
      await _openInProfile(entry.profileId!, entry.reminder.id);
      return;
    }
    final actionId = entry.actionId;
    if (actionId == null) return;
    try {
      final action = await widget.engine.getAction(actionId);
      final target = await widget.engine.getNode(action.targetNodeId);
      if (!mounted) return;
      _showSpace(_actionsTabIndex);
      _syncOverlayChrome();
      await _startActionEdit(action, target, keepOpenForms: true);
      unawaited(_refreshBellIndicator());
    } on Object {
      // Target missing — fall back to locate-in-tree navigation.
      await _navigateToBellEntry(entry);
    }
  }

  /// [nativeKey] is a [ReminderNativeKey] or, for a single base, a plain id.
  Future<void> _openReminderFromNotification(String nativeKey) async {
    if (!mounted || nativeKey.isEmpty) return;
    final parsed = ReminderNativeKey.parse(nativeKey);
    final reminderId = parsed.reminderId;
    if (_isForeign(parsed.profileId)) {
      await _openInProfile(parsed.profileId!, reminderId);
      return;
    }
    if (_bellDrawerOpen) unawaited(_closeBellDrawer());
    // Demo / technical ids have no domain row.
    final reminder = await widget.engine.getReminder(reminderId);
    if (reminder == null || !mounted) return;
    final entries = await widget.engine.listBellReminders();
    BellReminderEntry? entry;
    for (final candidate in entries) {
      if (candidate.reminder.id == reminderId) {
        entry = candidate;
        break;
      }
    }
    // Still navigate even if not currently in the attention set (e.g. snoozed
    // since notification fired). Opening the fiche acknowledges when due (A).
    entry ??= await _bellEntryFallback(reminder);
    if (entry == null || !mounted) return;
    if (entry.space == BellReminderEntry.spaceActions &&
        entry.actionId != null) {
      final rootNav = Navigator.of(context, rootNavigator: true);
      if (rootNav.canPop()) {
        rootNav.pop();
      }
      // REF-13 (réserve REF-12): preserve open forms/drafts in other spaces
      // (IndexedStack keeps them intact while switching to Actions).
      await _openActionFicheFromBell(entry);
      return;
    }
    await _navigateToBellEntry(entry);
  }

  Future<BellReminderEntry?> _bellEntryFallback(
    InventoryReminder reminder,
  ) async {
    final all = await widget.engine.listReminders();
    if (!all.any((r) => r.id == reminder.id)) return null;
    final now = DateTime.now();
    final occurrence =
        ReminderPolicy.latestDueOccurrenceAt(
          anchorAt: reminder.anchorAt,
          intervalDays: reminder.intervalDays,
          enabled: reminder.enabled,
          effectivelySchedulable: true,
          snoozeUntil: reminder.snoozeUntil,
          now: now,
          hour: reminder.reminderHour,
          minute: reminder.reminderMinute,
        ) ??
        ReminderPolicy.firstDueAfterActivation(
          anchorAt: reminder.anchorAt,
          intervalDays: reminder.intervalDays,
          hour: reminder.reminderHour,
          minute: reminder.reminderMinute,
        );
    // Rebuild presentation via listBellReminders path is unavailable when not
    // in the J0–J2 window; resolve target labels directly.
    if (reminder.actionId != null) {
      try {
        final action = await widget.engine.getAction(reminder.actionId!);
        final target = await widget.engine.getNode(action.targetNodeId);
        return BellReminderEntry(
          reminder: reminder,
          title: action.title,
          subtitle: target.name,
          space: BellReminderEntry.spaceActions,
          actionId: action.id,
          nodeId: target.id,
          actionOrigin: action.origin,
          actionNotes: action.notes,
          occurrenceDue: occurrence,
        );
      } on Object {
        return null;
      }
    }
    try {
      final node = await widget.engine.getNode(reminder.nodeId!);
      return BellReminderEntry(
        reminder: reminder,
        title: node.name,
        subtitle: AppStrings.labelForSpace(node.space),
        space: node.space.storageValue,
        nodeId: node.id,
        occurrenceDue: occurrence,
      );
    } on Object {
      return null;
    }
  }

  /// Closes open forms in every space so a reminder target can be shown.
  void _popAllSpacesToRoot() {
    for (final space in _spaces) {
      _parkedForms[space] = true;
      final nav = _navKeys[space]?.currentState;
      if (nav != null && nav.canPop()) {
        nav.popUntil((route) => route.isFirst);
      }
      _parkedForms[space] = false;
    }
    _actionsFormParked = true;
    final actionsNav = _actionsNavKey.currentState;
    if (actionsNav != null && actionsNav.canPop()) {
      actionsNav.popUntil((route) => route.isFirst);
    }
    _actionsFormParked = false;
  }

  Future<void> _navigateToBellEntry(BellReminderEntry entry) async {
    final rootNav = Navigator.of(context, rootNavigator: true);
    if (rootNav.canPop()) {
      rootNav.pop();
    }
    if (entry.space == BellReminderEntry.spaceActions) {
      _popAllSpacesToRoot();
      _showSpace(_actionsTabIndex);
      _syncOverlayChrome();
      final actionId = entry.actionId;
      if (actionId == null) return;
      await _actionsTreeKey.currentState?.openDetailForAction(actionId);
      return;
    }

    final space = InventorySpace.parse(entry.space);
    final spaceIndex = _spaces.indexOf(space);
    if (spaceIndex < 0) return;
    _popAllSpacesToRoot();
    _showSpace(spaceIndex);
    _syncOverlayChrome();
    final nodeId = entry.nodeId;
    if (nodeId == null) return;
    await _treeKeys[space]?.currentState?.openDetailFor(nodeId);
  }

  Future<void> _openSearch() async {
    if (!_canMutateSpace) return;
    final controller = _activeController;
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text(AppStrings.search)),
          body: InventorySearchScreen(
            inventory: controller,
            active: true,
            onOpenNode: _openNodeInTree,
          ),
        ),
      ),
    );
  }

  Future<void> _openHistory() async {
    final rootNav = Navigator.of(context, rootNavigator: true);
    if (_isAnalysis) {
      await rootNav.push<void>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text(AppStrings.history)),
            body: AnalysisHistoryScreen(controller: _analysisController),
          ),
        ),
      );
      return;
    }
    if (_isStock) {
      await rootNav.push<void>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text(AppStrings.history)),
            body: StockHistoryScreen(controller: _stockController),
          ),
        ),
      );
      return;
    }
    if (_isToBuy) {
      await rootNav.push<void>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text(AppStrings.history)),
            body: PurchaseHistoryScreen(
              controller: _controllers[InventorySpace.toBuy]!,
            ),
          ),
        ),
      );
      return;
    }
    await rootNav.push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text(AppStrings.history)),
          body: InventoryHistoryScreen(
            inventory: _goodsController,
            active: true,
          ),
        ),
      ),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          database: widget.database,
          engine: widget.engine,
          reminderScheduler: widget.reminderScheduler,
          profiles: widget.profiles,
          onInventoryRestored: _handleInventoryRestored,
        ),
      ),
    );
  }

  Future<void> _openHelp() async {
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(builder: (_) => const HelpScreen()),
    );
  }

  List<NodeType> _creatableTypesFor(
    InventorySpace space, {
    InventoryNode? parent,
  }) {
    // Biens under Inventaire: locations + containers only (no simple item).
    if (space == InventorySpace.goods &&
        parent != null &&
        PermanentRoots.isPermanentId(parent.id)) {
      return const [NodeType.location, NodeType.itemContainer];
    }
    // Biens / Stock / À acheter : Emplacement + item unifié.
    // Contenant = bascule dans le formulaire Biens (pas d’option séparée).
    return const [NodeType.location, NodeType.item];
  }

  /// Resumes a parked creation stack, or starts a fresh one.
  Future<void> _startCreation({
    required InventorySpace space,
    InventoryNode? initialParent,
  }) async {
    if (!_canMutateSpace) return;
    if (_isAnalysis) {
      await _analysisTreeKey.currentState?.startRootCreation();
      return;
    }
    final nav = _navKeys[space]?.currentState;
    if (nav == null) return;

    if (nav.canPop()) {
      setState(() => _parkedForms[space] = false);
      return;
    }

    // Contextual + supplies a parent; menu Ajouter defaults to permanent root.
    final parent = initialParent ??
        await _controllers[space]!.ensurePermanentRootNode();
    if (!mounted) return;

    final allowed = _creatableTypesFor(space, parent: parent);
    final pending = nav.push<Object?>(
      MaterialPageRoute(
        builder: (pickerContext) => _TypePickerScreen(
          allowedTypes: allowed,
          stockLabels: space == InventorySpace.stock,
          toBuyLabels: space == InventorySpace.toBuy,
          unifyGoodsItem:
              space == InventorySpace.goods && allowed.contains(NodeType.item),
          onTypeSelected: (type) async {
            final formPending = Navigator.of(pickerContext).push<Object?>(
              MaterialPageRoute(
                builder: (_) => InventoryCreationScreen(
                  controller: _controllers[space]!,
                  type: type,
                  initialParent: parent,
                  // No contextual parent: the name may place it (ENV-04).
                  assistPosition: initialParent == null,
                  goodsController: _goodsController,
                  stockController: _stockController,
                ),
              ),
            );
            _syncOverlayChrome();
            final result = await formPending;
            _syncOverlayChrome();
            if (result != null && pickerContext.mounted) {
              Navigator.of(pickerContext).pop(result);
            }
          },
        ),
      ),
    );
    setState(() => _parkedForms[space] = false);
    _syncOverlayChrome();
    final created = await pending;
    _syncOverlayChrome();
    if (!mounted || created == null || created == false) return;
    final parentId = created is InventoryNode
        ? created.parentId
        : initialParent?.id;
    _treeKeys[space]?.currentState?.settleAfterMutation(parentId: parentId);
    if (space == InventorySpace.goods) {
      // D09-35: reload full Actions projection so newly created goods with
      // objective and their structural branches/counters appear immediately.
      unawaited(_actionsController.reload());
    }
    // Creation success is visible in the tree — no snackbar (V3-06-H).
  }

  Future<void> _startEdit({
    required InventorySpace space,
    required InventoryNode node,
  }) async {
    if (!_canMutateSpace) return;
    final nav = _navKeys[space]?.currentState;
    if (nav == null) return;
    if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
    final controller = _controllers[space]!;
    final pending = nav.push<Object?>(
      MaterialPageRoute(
        builder: (_) => InventoryCreationScreen(
          controller: controller,
          type: node.type,
          existing: node,
          goodsController: _goodsController,
          stockController: _stockController,
        ),
      ),
    );
    setState(() => _parkedForms[space] = false);
    _syncOverlayChrome();
    final saved = await pending;
    _syncOverlayChrome();
    if (!mounted || saved == null || saved == false) return;
    if (saved == 'deleted' ||
        saved == 'withdrawn' ||
        saved == 'abandoned' ||
        saved == 'acquired') {
      _treeKeys[space]?.currentState?.clearPhase(node.id);
    } else {
      _treeKeys[space]?.currentState?.settleAfterMutation(
        nodeId: node.id,
        parentId: node.parentId,
      );
    }
    // Objective ↔ Actions sync runs in the engine on save; refresh projection.
    if (space == InventorySpace.goods) {
      // D09-35: reload full Actions projection so newly created goods with
      // objective and their structural branches/counters appear immediately.
      unawaited(_actionsController.reload());
    }
    // Ordinary edit success is visible in the tree — no snackbar (V3-06-H).
    final message = switch (saved) {
      'withdrawn' => AppStrings.withdrawSuccess,
      'abandoned' => AppStrings.abandonSuccess,
      'acquired' => AppStrings.purchaseSuccess,
      'deleted' => AppStrings.deleteSuccess,
      _ => null,
    };
    if (message != null) showInventoryMessage(context, message);
  }

  /// « Analyse » from the Biens swipe (V5-DEV-04 §3.2): acquisitions and
  /// documents of [node] over Biens, which stays where it was.
  Future<void> _openAnalysisOfGood(InventoryNode node) =>
      AnalysisSubjectScreen.open(
        context,
        engine: widget.engine,
        nodeId: node.id,
        onOpenGoodSheet: _openGoodSheetOverAnalysis,
      );

  /// Bien sheet opened from Analyse, above it: rename, move, documents and
  /// qualification keep their Biens rules (§3.9).
  Future<void> _openGoodSheetOverAnalysis(String nodeId) async {
    final InventoryNode node;
    try {
      node = await widget.engine.getNode(nodeId);
    } catch (_) {
      if (mounted) showInventoryMessage(context, AppStrings.nodeUnavailable);
      return;
    }
    if (!mounted) return;
    final saved = await Navigator.of(context, rootNavigator: true)
        .push<Object?>(
          MaterialPageRoute(
            builder: (_) => InventoryCreationScreen(
              controller: _goodsController,
              type: node.type,
              existing: node,
              goodsController: _goodsController,
              stockController: _stockController,
            ),
          ),
        );
    if (!mounted || saved == null || saved == false) return;
    final tree = _treeKeys[InventorySpace.goods]?.currentState;
    if (saved == 'deleted' || saved == 'withdrawn') {
      tree?.clearPhase(node.id);
    } else {
      tree?.settleAfterMutation(nodeId: node.id, parentId: node.parentId);
    }
    unawaited(_actionsController.reload());
    final message = switch (saved) {
      'withdrawn' => AppStrings.withdrawSuccess,
      'deleted' => AppStrings.deleteSuccess,
      _ => null,
    };
    if (message != null) showInventoryMessage(context, message);
  }

  void _onSpaceSelected(int index) {
    if (index == _spaceIndex) {
      if (_isActions && _actionsNavCanPop && !_actionsFormParked) {
        setState(() => _actionsFormParked = true);
      } else if (!_isProjection &&
          _navCanPop(_space) &&
          !(_parkedForms[_space] ?? false)) {
        setState(() => _parkedForms[_space] = true);
      }
      return;
    }
    _clearCurrentTransientUi();
    _showSpace(index);
    // Refresh goods levels and action data in place, keeping expansion
    // (V4-11) — goods edited elsewhere must appear at once (D09-35).
    if (index == _actionsTabIndex) {
      unawaited(_actionsController.reload());
    }
  }

  void _swipeSpace(int delta) {
    final next = (_spaceIndex + delta) % _tabCount;
    final index = next < 0 ? next + _tabCount : next;
    if (index == _spaceIndex) return;
    _clearCurrentTransientUi();
    _showSpace(index);
    if (index == _actionsTabIndex) {
      unawaited(_actionsController.reload());
    }
  }

  void _clearCurrentTransientUi() {
    if (_isAnalysis) {
      _analysisTreeKey.currentState?.clearTransientUi();
    } else if (_isActions) {
      _actionsTreeKey.currentState?.clearTransientUi();
    } else {
      _treeKeys[_space]?.currentState?.clearTransientUi();
    }
  }

  /// Analyse reads its sources only while shown, and again on its next
  /// display when they changed meanwhile.
  void _showSpace(int index) {
    setState(() => _spaceIndex = index);
    _analysisController.setActive(index == _analysisTabIndex);
  }

  /// FAB / free create — no préassociation (V4-ACT-06).
  Future<void> _startActionCreationFree() async {
    await _openActionCreationSheet();
  }

  /// Swipe Biens « Créer une action » — goods préassocié, titre vide.
  Future<void> _startActionCreationForGoods(InventoryNode goods) async {
    if (goods.type != NodeType.item && goods.type != NodeType.itemContainer) {
      return;
    }
    await _openActionCreationSheet(fixedTarget: goods);
  }

  Future<void> _openActionCreationSheet({
    InventoryNode? fixedTarget,
    InventoryNode? contextNode,
    bool includeContextAsTarget = false,
  }) async {
    if (_spaceIndex != _actionsTabIndex) {
      _showSpace(_actionsTabIndex);
      await _actionsController.reloadActionsOnly();
    }
    final nav = _actionsNavKey.currentState;
    if (nav == null) return;
    if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
    final pending = nav.push<Object?>(
      MaterialPageRoute(
        builder: (_) => ActionCreationScreen(
          controller: _actionsController,
          fixedTarget: fixedTarget,
          contextNode: contextNode,
          includeContextAsTarget: includeContextAsTarget,
        ),
      ),
    );
    setState(() => _actionsFormParked = false);
    _syncOverlayChrome();
    final created = await pending;
    _syncOverlayChrome();
    if (!mounted || created != true) return;
    await _actionsController.reload();
  }

  /// With [keepOpenForms] (bell / notification consultation), forms already
  /// open in Actions stay underneath the fiche instead of being popped, and
  /// the same fiche already on top is shown again rather than duplicated
  /// (REF-12 reserve, V4-REF-13-C1).
  Future<void> _startActionEdit(
    InventoryAction action,
    InventoryNode? target, {
    bool keepOpenForms = false,
  }) async {
    final nav = _actionsNavKey.currentState;
    if (nav == null) return;
    if (keepOpenForms && nav.canPop() && _topActionFicheId == action.id) {
      setState(() => _actionsFormParked = false);
      _syncOverlayChrome();
      try {
        await widget.engine.acknowledgeReminderAttentionForAction(action.id);
      } on Object {
        // Attention state is advisory; the fiche is already visible.
      }
      return;
    }
    if (!keepOpenForms && nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
    final previousTopFiche = keepOpenForms ? _topActionFicheId : null;
    _topActionFicheId = action.id;
    final pending = nav.push<Object?>(
      MaterialPageRoute(
        builder: (_) => ActionCreationScreen(
          controller: _actionsController,
          existing: action,
          fixedTarget: target,
        ),
      ),
    );
    setState(() => _actionsFormParked = false);
    _syncOverlayChrome();
    await pending;
    if (_topActionFicheId == action.id) _topActionFicheId = previousTopFiche;
    _syncOverlayChrome();
    if (!mounted) return;
    await _actionsController.reload();
  }

  Widget _buildActionsBody() {
    return Stack(
      fit: StackFit.expand,
      children: [
        ActionsTreeScreen(
          key: _actionsTreeKey,
          controller: _actionsController,
          onOpenFullEdit: (action, target) =>
              unawaited(_startActionEdit(action, target)),
        ),
        if (!_actionsFormsVisible)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: 'actions-fab-create',
              tooltip: AppStrings.addAction,
              onPressed: () => unawaited(_startActionCreationFree()),
              child: const Icon(Icons.add),
            ),
          ),
        Offstage(
          offstage: !_actionsFormsVisible,
          child: TickerMode(
            enabled: _actionsFormsVisible,
            child: Navigator(
              key: _actionsNavKey,
              onGenerateInitialRoutes: (navigator, initialRoute) {
                return [
                  PageRouteBuilder<void>(
                    opaque: false,
                    settings: const RouteSettings(name: '/'),
                    pageBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ];
              },
            ),
          ),
        ),
      ],
    );
  }

  void _onSwipeStart(DragStartDetails details) {
    _swipeStartX = details.globalPosition.dx;
  }

  void _onSwipeEnd(DragEndDetails details) {
    final startX = _swipeStartX;
    _swipeStartX = null;
    if (startX == null) return;
    final width = MediaQuery.sizeOf(context).width;
    // Avoid fighting the system predictive-back / edge gesture.
    if (startX <= _edgeBackGuard || startX >= width - _edgeBackGuard) {
      return;
    }
    if (_treeKeys.values.any((key) => key.currentState?.blocksSpaceSwipe ?? false) ||
        (_actionsTreeKey.currentState?.blocksSpaceSwipe ?? false) ||
        (_analysisTreeKey.currentState?.blocksSpaceSwipe ?? false)) {
      return;
    }
    final vx = details.primaryVelocity ?? 0;
    if (vx <= -_swipeVelocity) {
      _swipeSpace(1);
    } else if (vx >= _swipeVelocity) {
      _swipeSpace(-1);
    }
  }

  Widget _buildSpaceBody(InventorySpace space) {
    final formsVisible = _formsVisible(space);
    return Stack(
      fit: StackFit.expand,
      children: [
        InventoryTreeScreen(
          key: _treeKeys[space],
          controller: _controllers[space]!,
          onAddRoot: () => unawaited(_startCreation(space: space)),
          onAddChild: (node) => unawaited(
            _startCreation(space: space, initialParent: node),
          ),
          onEditNode: (node) => unawaited(_startEdit(space: space, node: node)),
          onCreateAction: space == InventorySpace.goods
              ? (node) => unawaited(_startActionCreationForGoods(node))
              : null,
          onOpenAnalysis: space == InventorySpace.goods
              ? (node) => unawaited(_openAnalysisOfGood(node))
              : null,
          goodsController: _goodsController,
          stockController: _stockController,
        ),
        Offstage(
          offstage: !formsVisible,
          child: TickerMode(
            enabled: formsVisible,
            child: Navigator(
              key: _navKeys[space],
              onGenerateInitialRoutes: (navigator, initialRoute) {
                return [
                  PageRouteBuilder<void>(
                    opaque: false,
                    settings: const RouteSettings(name: '/'),
                    pageBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ];
              },
            ),
          ),
        ),
      ],
    );
  }

  /// Title and, with profiles, the permanent active-profile marker (D10).
  Widget _buildTitle() {
    final line = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppStrings.appTitle),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            '· $_spaceLabel',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 16),
          ),
        ),
      ],
    );
    final profile = widget.profiles?.active;
    if (profile == null) return line;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line,
        Semantics(
          label: AppStrings.profileMarker(profile),
          excludeSemantics: true,
          child: Opacity(
            opacity: 0.75,
            child: Text(
              AppStrings.profileLabel(profile),
              key: const ValueKey('active-profile-marker'),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
                height: 1.1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_spaceHasOverlay && !_bellDrawerOpen,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_bellDrawerOpen) {
          unawaited(_closeBellDrawer());
          return;
        }
        if (_isActions) {
          await _actionsNavKey.currentState?.maybePop();
        } else {
          await _navKeys[_space]?.currentState?.maybePop();
        }
        _syncOverlayChrome();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.view_in_ar, size: 22),
              const SizedBox(width: 10),
              Flexible(child: _buildTitle()),
            ],
          ),
          actions: [
            // No Material Tooltip: long-press on AppBar icons must not show a
            // bubble at the top of the screen (C7 / ARCH-04-C3). A11y via Semantics.
            if (!_spaceHasOverlay)
              Semantics(
                button: true,
                label: AppStrings.bellTooltip,
                child: IconButton(
                  key: _bellButtonKey,
                  tooltip: null,
                  enableFeedback: true,
                  onPressed: () => unawaited(_toggleBellDrawer()),
                  icon: Badge(
                    isLabelVisible: _bellVisibleCount > 0,
                    label: Text(
                      '$_bellVisibleCount',
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor: InventoryColors.bellBadge,
                    textColor: InventoryColors.onBellBadge,
                    child: const Icon(Icons.notifications_none_outlined),
                  ),
                ),
              ),
            if (_canMutateSpace && !_spaceHasOverlay && !_isProjection)
              Semantics(
                button: true,
                label: AppStrings.search,
                child: IconButton(
                  tooltip: null,
                  onPressed: () => unawaited(_openSearch()),
                  icon: const Icon(Icons.search),
                ),
              ),
            if (!_spaceHasOverlay)
              PopupMenuButton<String>(
                tooltip: '',
                onSelected: (value) {
                  switch (value) {
                    case 'root':
                      unawaited(_startCreation(space: _space));
                    case 'history':
                      unawaited(_openHistory());
                    case 'help':
                      unawaited(_openHelp());
                    case 'settings':
                      unawaited(_openSettings());
                  }
                },
                itemBuilder: (context) => [
                  if (_canMutateSpace && (!_isProjection || _isAnalysis))
                    const PopupMenuItem(
                      value: 'root',
                      child: Text(AppStrings.add),
                    ),
                  if (_canMutateSpace && !_isActions)
                    const PopupMenuItem(
                      value: 'history',
                      child: Text(AppStrings.history),
                    ),
                  const PopupMenuItem(
                    value: 'help',
                    child: Text(AppStrings.help),
                  ),
                  const PopupMenuItem(
                    value: 'settings',
                    child: Text(AppStrings.settings),
                  ),
                ],
              ),
          ],
        ),
        body: Stack(
          key: _bodyStackKey,
          children: [
            IndexedStack(
              index: _spaceIndex,
              children: [
                for (final space in _spaces) _buildSpaceBody(space),
                _buildActionsBody(),
                AnalysisTreeScreen(
                  key: _analysisTreeKey,
                  controller: _analysisController,
                  onOpenGoodSheet: _openGoodSheetOverAnalysis,
                  onGoodsChanged: () => unawaited(
                    _goodsController.refreshLoadedChildren(),
                  ),
                ),
              ],
            ),
            if (_bellDrawerOpen) ...[
              // Transparent hit target only — no scrim / blur (V4-RAP-01-C4).
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => unawaited(_closeBellDrawer()),
                  child: const SizedBox.expand(),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: BellRemindersDrawer(
                  key: _bellDrawerKey,
                  initialEntries: _bellDrawerEntries,
                  source: _bell,
                  bellCenterX: _bellCenterX,
                  onOpenAction: (entry) {
                    unawaited(() async {
                      await _closeBellDrawer();
                      await _openActionFicheFromBell(entry);
                    }());
                  },
                  onRemindersMutated: () async {
                    await _actionsController.reload();
                    await _refreshBellIndicator();
                  },
                ),
              ),
            ],
          ],
        ),
        // Space swipe lives on the nav bar so the tree can own horizontal row actions.
        bottomNavigationBar: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: _onSwipeStart,
          onHorizontalDragEnd: _onSwipeEnd,
          child: NavigationBar(
            selectedIndex: _spaceIndex,
            onDestinationSelected: _onSpaceSelected,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: AppStrings.spaceGoods,
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: AppStrings.spaceStock,
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                selectedIcon: Icon(Icons.shopping_cart),
                label: AppStrings.spaceToBuy,
              ),
              NavigationDestination(
                icon: Icon(Icons.flag_outlined),
                selectedIcon: Icon(Icons.flag),
                label: AppStrings.spaceActions,
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: AppStrings.spaceAnalysis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypePickerScreen extends StatelessWidget {
  const _TypePickerScreen({
    required this.allowedTypes,
    required this.onTypeSelected,
    this.stockLabels = false,
    this.toBuyLabels = false,
    this.unifyGoodsItem = false,
  });

  final List<NodeType> allowedTypes;
  final ValueChanged<NodeType> onTypeSelected;
  final bool stockLabels;
  final bool toBuyLabels;
  final bool unifyGoodsItem;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text(AppStrings.createTitle)),
      body: SafeArea(
        child: InventoryThumbBody(
          children: [
            for (final type in allowedTypes) ...[
              InventoryTypeChoiceCard(
                type: type,
                labelOverride: stockLabels && type == NodeType.item
                    ? AppStrings.stockProductType
                    : (toBuyLabels && type == NodeType.item
                          ? AppStrings.needType
                          : (unifyGoodsItem && type == NodeType.item
                                ? AppStrings.goodsItemType
                                : null)),
                exampleOverride: unifyGoodsItem && type == NodeType.item
                    ? AppStrings.goodsItemExample
                    : null,
                onTap: () => onTypeSelected(type),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
