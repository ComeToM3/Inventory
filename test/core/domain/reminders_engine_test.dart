import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/reminder_models.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  late Directory directory;
  late InventoryDatabase database;
  late InventoryEngine engine;
  late InventoryNode home;
  final schedules = <ReminderScheduleRequest>[];

  setUp(() async {
    schedules.clear();
    directory = await Directory.systemTemp.createTemp('inventory_reminders_');
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    database = InventoryDatabase(NativeDatabase(File(path)));
    engine = InventoryEngine(
      database,
      clock: () => DateTime(2026, 3, 5, 12),
      onReminderSchedule: (request) async => schedules.add(request),
    );
    await engine.goodsRoot();
    home = await engine.createUnderRoot(
      name: 'Appartement',
      type: NodeType.location,
    );
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  Future<void> insertLegacyNodeReminder(String nodeId) async {
    final now = DateTime(2026, 3, 5, 12).toIso8601String();
    final inventoryId =
        (await database.select(database.inventories).get()).single.id;
    await database.into(database.reminders).insert(
          RemindersCompanion.insert(
            id: 'legacy-node-reminder',
            inventoryId: inventoryId,
            nodeId: Value(nodeId),
            intervalDays: 7,
            enabled: true,
            anchorAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  test('Biens : rappel direct de nœud refusé', () async {
    final guitar = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: home.id,
    );
    await expectLater(
      engine.configureNodeReminder(guitar.id),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.invalidReminderTarget,
        ),
      ),
    );
  });

  test('Stock : configuration refusée (V4-05-C6)', () async {
    final stockRoot = await engine.ensurePermanentRoot(
      space: InventorySpace.stock,
    );
    final item = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      space: InventorySpace.stock,
      parentId: stockRoot.id,
    );
    await expectLater(
      engine.configureNodeReminder(item.id),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.invalidReminderTarget,
        ),
      ),
    );
  });

  test('À acheter : configuration refusée (V4-05-C6)', () async {
    final toBuyRoot = await engine.ensurePermanentRoot(
      space: InventorySpace.toBuy,
    );
    final need = await engine.createUnderRoot(
      name: 'Café',
      type: NodeType.item,
      space: InventorySpace.toBuy,
      parentId: toBuyRoot.id,
      quantity: 1,
    );
    await expectLater(
      engine.configureNodeReminder(need.id),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.invalidReminderTarget,
        ),
      ),
    );
  });

  test('legacy Stock : conservé, non planifiable, non mutable', () async {
    final stockRoot = await engine.ensurePermanentRoot(
      space: InventorySpace.stock,
    );
    final product = await engine.createUnderRoot(
      name: 'Riz',
      type: NodeType.item,
      space: InventorySpace.stock,
      parentId: stockRoot.id,
    );
    await insertLegacyNodeReminder(product.id);
    final legacy = await engine.getReminderForNode(product.id);
    expect(legacy, isNotNull);
    expect(await engine.isReminderEffectivelySchedulable(legacy!.id), isFalse);
    await expectLater(
      engine.setReminderInterval(legacy.id, 3),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.invalidReminderTarget,
        ),
      ),
    );
    await engine.setStockLevel(product.id, StockLevel.empty);
    expect(schedules.any((s) => s.cancelIds.contains(legacy.id)), isTrue);
    expect(await engine.getReminder(legacy.id), isNotNull);
  });

  test('À acheter : acquisition complète peut retirer un rappel legacy', () async {
    final toBuyRoot = await engine.ensurePermanentRoot(
      space: InventorySpace.toBuy,
    );
    final need = await engine.createUnderRoot(
      name: 'Café',
      type: NodeType.item,
      space: InventorySpace.toBuy,
      parentId: toBuyRoot.id,
      quantity: 1,
    );
    await insertLegacyNodeReminder(need.id);
    await engine.acquireNeed(
      need.id,
      quantity: 1,
      destinationSpace: InventorySpace.goods,
      destinationParentId: home.id,
    );
    expect(await engine.getReminder('legacy-node-reminder'), isNull);
    expect(
      schedules.any((s) => s.cancelIds.contains('legacy-node-reminder')),
      isTrue,
    );
  });

  test('Actions : rappel distinct ; retrait cascade', () async {
    final item = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Réviser les freins',
    );
    expect(await engine.getReminderForAction(action.id), isNull);
    final reminder = await engine.configureActionReminder(action.id);
    expect(reminder.actionId, action.id);
    await engine.deleteAction(action.id);
    expect(await engine.getReminder(reminder.id), isNull);
  });

  test('objectif ne crée pas de rappel', () async {
    final item = await engine.createUnderRoot(
      name: 'Chaise',
      type: NodeType.item,
      parentId: home.id,
    );
    await engine.updateAndOptionallyMove(
      item.id,
      name: item.name,
      condition: item.condition,
      quantity: 1,
      valuation: item.valuation,
      isItem: true,
      newParentId: item.parentId,
      move: false,
      objective: ItemObjective.sell,
    );
    final actions = await engine.listActionsForTarget(item.id);
    expect(actions, isNotEmpty);
    expect(await engine.getReminderForAction(actions.first.id), isNull);
  });

  test('report ne change pas interval_days', () async {
    final item = await engine.createUnderRoot(
      name: 'Livre',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Lire',
    );
    final reminder = await engine.configureActionReminder(action.id);
    final snoozed = await engine.snoozeReminder(reminder.id, snoozeDays: 3);
    expect(snoozed.intervalDays, reminder.intervalDays);
    expect(snoozed.anchorAt, reminder.anchorAt);
    expect(snoozed.snoozeUntil, isNotNull);
  });

  test('intervalle invalide rejeté', () async {
    final item = await engine.createUnderRoot(
      name: 'Table',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Polir',
    );
    await expectLater(
      engine.configureActionReminder(action.id, intervalDays: 0),
      throwsA(
        isA<InventoryException>().having(
          (e) => e.code,
          'code',
          InventoryErrorCode.invalidReminderInterval,
        ),
      ),
    );
  });

  test('unicité un rappel par action', () async {
    final item = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Dépoussiérer',
    );
    await engine.configureActionReminder(action.id);
    final again =
        await engine.configureActionReminder(action.id, intervalDays: 3);
    expect(again.intervalDays, 3);
    expect(await engine.listReminders(), hasLength(1));
  });

  test('présentation notification = titre action + bien', () async {
    final item = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Nettoyer',
    );
    final reminder = await engine.configureActionReminder(action.id);
    final presentation =
        await engine.reminderNotificationPresentation(reminder.id);
    expect(presentation?.title, 'Nettoyer');
    expect(presentation?.body, 'Guitare');
  });

  test('rename action / bien réconcilie le rappel actif', () async {
    final item = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Réviser',
    );
    final reminder = await engine.configureActionReminder(action.id);
    schedules.clear();

    await engine.updateAction(action.id, title: 'Réviser les freins');
    expect(
      schedules.any((s) => s.reconcileIds.contains(reminder.id)),
      isTrue,
    );
    expect(
      (await engine.reminderNotificationPresentation(reminder.id))?.title,
      'Réviser les freins',
    );

    schedules.clear();
    await engine.renameNode(item.id, 'Vélo cargo');
    expect(
      schedules.any((s) => s.reconcileIds.contains(reminder.id)),
      isTrue,
    );
    expect(
      (await engine.reminderNotificationPresentation(reminder.id))?.body,
      'Vélo cargo',
    );
    // Métier timing untouched.
    final after = await engine.getReminder(reminder.id);
    expect(after?.anchorAt, reminder.anchorAt);
    expect(after?.intervalDays, reminder.intervalDays);
  });

  test('cloche sticky : pastille pertinente après firstDue', () async {
    final item = await engine.createUnderRoot(
      name: 'Livre',
      type: NodeType.item,
      parentId: home.id,
    );
    final action = await engine.createAction(
      targetNodeId: item.id,
      title: 'Lire',
    );
    // clock = 2026-03-05 12:00 → firstDue for 7j = 2026-03-13 08:00 — not relevant yet.
    await engine.configureActionReminder(action.id);
    expect(await engine.listBellReminders(), isEmpty);
    final next = await engine.nextBellRelevanceTransitionAt();
    expect(next, isNotNull);
    expect(next!.isAfter(DateTime(2026, 3, 5, 12)), isTrue);
  });
}
