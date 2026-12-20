import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/action_creation_screen.dart';
import 'package:inventory/app/actions/actions_tree_controller.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/reminders/reminder_desired_time_selector.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/action_models.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_exception.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/reminder_models.dart';
import '../../helpers/engine_fixtures.dart';

/// V4-REF-15 — fiche Action : validation transactionnelle (D09-22) et
/// activation / configuration du rappel dans la fiche (D09-03 / FIC-04).
void main() {
  late InventoryDatabase database;
  late InventoryEngine engine;
  late DateTime now;
  final schedules = <ReminderScheduleRequest>[];

  setUp(() {
    schedules.clear();
    now = DateTime(2026, 3, 5, 12);
    database = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(
      database,
      clock: () => now,
      onReminderSchedule: (request) async => schedules.add(request),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<InventoryNode> seedGoods() async {
    await engine.goodsRoot();
    final home = await engine.createUnderRoot(
      name: 'ZZ Maison',
      type: NodeType.location,
    );
    return engine.createUnderRoot(
      name: 'ZZ Vélo',
      type: NodeType.item,
      parentId: home.id,
    );
  }

  Matcher throwsCode(InventoryErrorCode code) => throwsA(
        isA<InventoryException>().having((e) => e.code, 'code', code),
      );

  group('D09-22 — validation transactionnelle (moteur)', () {
    test('création avec rappel : action et rappel écrits ensemble, '
        'planification après validation', () async {
      final bike = await seedGoods();
      InventoryReminder? seenByHook;
      final hooked = InventoryEngine(
        database,
        clock: () => now,
        onReminderSchedule: (request) async {
          seenByHook = await engine.getReminder(request.reconcileIds.single);
        },
      );
      final action = await hooked.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
        reminder: const ActionReminderDraft(
          intervalDays: 14,
          reminderHour: 9,
          reminderMinute: 30,
        ),
      );
      final reminder = await engine.getReminderForAction(action.id);
      expect(reminder, isNotNull);
      expect(reminder!.intervalDays, 14);
      expect(reminder.reminderHour, 9);
      expect(reminder.reminderMinute, 30);
      expect(reminder.enabled, isTrue);
      expect(reminder.anchorAt, now);
      expect(seenByHook?.id, reminder.id,
          reason: 'la planification Android lit un rappel déjà validé');
    });

    test('création sans rappel : aucun rappel, aucune planification',
        () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      expect(await engine.getReminderForAction(action.id), isNull);
      expect(schedules, isEmpty);
    });

    test('échec du rappel à la création : aucune action, aucune planification',
        () async {
      final bike = await seedGoods();
      await expectLater(
        engine.createAction(
          targetNodeId: bike.id,
          title: 'ZZ Réviser',
          reminder: const ActionReminderDraft(intervalDays: 0),
        ),
        throwsCode(InventoryErrorCode.invalidReminderInterval),
      );
      expect(await engine.listActionsForTarget(bike.id), isEmpty);
      expect(schedules, isEmpty);
    });

    test('échec du rappel avec nouveau bien : ni bien, ni action', () async {
      await seedGoods();
      await expectLater(
        engine.createActionWithNewSimpleGoods(
          goodsName: 'ZZ Tondeuse',
          actionTitle: 'ZZ Affûter',
          reminder: const ActionReminderDraft(reminderHour: 24),
        ),
        throwsCode(InventoryErrorCode.invalidReminderInterval),
      );
      final names = (await engine.listGoodsNameMatches('ZZ Tondeuse'));
      expect(names, isEmpty);
      expect(await engine.listActions(), isEmpty);
      expect(schedules, isEmpty);
    });

    test('échec du rappel en modification : titre, précisions et rappel '
        'inchangés', () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
        notes: 'ZZ freins',
      );
      final before = await engine.configureActionReminder(
        action.id,
        intervalDays: 7,
      );
      schedules.clear();
      await expectLater(
        engine.updateAction(
          action.id,
          title: 'ZZ Réviser vite',
          clearNotes: true,
          reminder: const ActionReminderDraft(intervalDays: 0),
        ),
        throwsCode(InventoryErrorCode.invalidReminderInterval),
      );
      final after = await engine.getAction(action.id);
      expect(after.title, action.title);
      expect(after.notes, action.notes);
      final reminder = await engine.getReminderForAction(action.id);
      expect(reminder!.intervalDays, before.intervalDays);
      expect(reminder.updatedAt, before.updatedAt);
      expect(schedules, isEmpty);
    });

    test('activation sur une action existante : une seule planification',
        () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      await engine.updateAction(
        action.id,
        title: 'ZZ Réviser',
        reminder: const ActionReminderDraft(
          intervalDays: 3,
          reminderHour: 18,
          reminderMinute: 0,
        ),
      );
      final reminder = await engine.getReminderForAction(action.id);
      expect(reminder!.intervalDays, 3);
      expect(reminder.reminderHour, 18);
      expect(schedules, hasLength(1));
      expect(schedules.single.reconcileIds, [reminder.id]);
    });

    test('nouveau rappel sans heure précisée : 7 jours et 08:00 par défaut',
        () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
        reminder: const ActionReminderDraft(),
      );
      final reminder = await engine.getReminderForAction(action.id);
      expect(reminder!.intervalDays, ReminderDefaults.initialIntervalDays);
      expect(
        (reminder.reminderHour, reminder.reminderMinute),
        (ReminderDefaults.morningHour, ReminderDefaults.morningMinute),
      );
    });

    test('balayage 7 jours et fiche par défaut : même rappel', () async {
      final bike = await seedGoods();
      final swiped = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Balayage',
      );
      // Same call as the tree swipe (`_activateActionReminder`).
      await engine.configureActionReminder(
        swiped.id,
        intervalDays: ReminderDefaults.initialIntervalDays,
        enabled: true,
      );
      final fromFiche = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Fiche',
        reminder: const ActionReminderDraft(
          intervalDays: ReminderDefaults.initialIntervalDays,
          reminderHour: ReminderDefaults.morningHour,
          reminderMinute: ReminderDefaults.morningMinute,
        ),
      );
      final a = (await engine.getReminderForAction(swiped.id))!;
      final b = (await engine.getReminderForAction(fromFiche.id))!;
      expect(
        (b.intervalDays, b.enabled, b.reminderHour, b.reminderMinute,
            b.anchorAt, b.snoozeUntil, b.acknowledgedOccurrenceAt),
        (a.intervalDays, a.enabled, a.reminderHour, a.reminderMinute,
            a.anchorAt, a.snoozeUntil, a.acknowledgedOccurrenceAt),
      );
    });

    test('modification de l’heure seule : ancre conservée ; intervalle : '
        'nouvelle ancre', () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      final created = await engine.configureActionReminder(action.id);
      now = now.add(const Duration(days: 2));
      await engine.updateAction(
        action.id,
        reminder: const ActionReminderDraft(reminderHour: 7),
      );
      var reminder = await engine.getReminderForAction(action.id);
      expect(reminder!.anchorAt, created.anchorAt);
      expect(reminder.reminderHour, 7);
      expect(reminder.intervalDays, created.intervalDays);

      await engine.updateAction(
        action.id,
        reminder: const ActionReminderDraft(intervalDays: 30),
      );
      reminder = await engine.getReminderForAction(action.id);
      expect(reminder!.anchorAt, now);
      expect(reminder.reminderHour, 7);
    });

    test('titre et précisions modifiés sans brouillon : rappel conservé',
        () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      final created = await engine.configureActionReminder(
        action.id,
        intervalDays: 45,
        reminderHour: 6,
      );
      now = now.add(const Duration(days: 1));
      await engine.updateAction(
        action.id,
        title: 'ZZ Réviser le vélo',
        notes: 'ZZ chaîne',
      );
      final reminder = await engine.getReminderForAction(action.id);
      expect(reminder!.intervalDays, 45);
      expect(reminder.reminderHour, 6);
      expect(reminder.anchorAt, created.anchorAt);
      expect(reminder.updatedAt, created.updatedAt);
    });

    test('retrait demandé à la validation : rappel supprimé avec la '
        'modification, annulation Android après validation', () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      final reminder = await engine.configureActionReminder(action.id);
      InventoryReminder? seenByHook;
      var hookCalled = false;
      final hooked = InventoryEngine(
        database,
        clock: () => now,
        onReminderSchedule: (request) async {
          hookCalled = true;
          expect(request.cancelIds, [reminder.id]);
          seenByHook = await engine.getReminderForAction(action.id);
        },
      );
      await hooked.updateAction(
        action.id,
        title: 'ZZ Réviser vite',
        removeReminder: true,
      );
      expect(hookCalled, isTrue);
      expect(seenByHook, isNull,
          reason: 'l’annulation Android suit la suppression validée');
      expect((await engine.getAction(action.id)).title, 'ZZ Réviser vite');
      expect(await engine.getReminderForAction(action.id), isNull);
    });

    test('échec pendant le retrait : rappel, titre et programmation '
        'inchangés', () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      final before = await engine.configureActionReminder(action.id);
      schedules.clear();
      await database.customStatement(
        "CREATE TRIGGER zz_fail_reminder_delete BEFORE DELETE ON reminders "
        "BEGIN SELECT RAISE(ABORT, 'zz'); END;",
      );
      await expectLater(
        engine.updateAction(
          action.id,
          title: 'ZZ Réviser vite',
          removeReminder: true,
        ),
        throwsA(anything),
      );
      expect((await engine.getAction(action.id)).title, 'ZZ Réviser');
      final reminder = await engine.getReminderForAction(action.id);
      expect(reminder?.id, before.id);
      expect(reminder!.updatedAt, before.updatedAt);
      expect(schedules, isEmpty);
    });

    test('retrait et brouillon simultanés : refusés sans écriture', () async {
      final bike = await seedGoods();
      final action = await engine.createAction(
        targetNodeId: bike.id,
        title: 'ZZ Réviser',
      );
      await engine.configureActionReminder(action.id);
      expect(
        () => engine.updateAction(
          action.id,
          removeReminder: true,
          reminder: const ActionReminderDraft(intervalDays: 3),
        ),
        throwsArgumentError,
      );
      expect(await engine.getReminderForAction(action.id), isNotNull);
    });
  });

  group('D09-03 / FIC-04 — rappel dans la fiche', () {
    late ActionsTreeController controller;
    final navigatorKey = GlobalKey<NavigatorState>();

    setUp(() {
      controller = ActionsTreeController(engine);
    });

    tearDown(() {
      controller.dispose();
    });

    Future<void> pumpFrames(WidgetTester tester, [int count = 12]) async {
      for (var i = 0; i < count; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    /// Opens the fiche over a host route; returns the pop result holder.
    Future<List<Object?>> openFiche(
      WidgetTester tester, {
      InventoryNode? fixedTarget,
      InventoryAction? existing,
    }) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 1.5;
      addTearDown(tester.view.reset);
      final results = <Object?>[];
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: SizedBox.expand()),
        ),
      );
      navigatorKey.currentState!
          .push<Object?>(
            MaterialPageRoute(
              builder: (_) => ActionCreationScreen(
                controller: controller,
                fixedTarget: fixedTarget,
                existing: existing,
              ),
            ),
          )
          .then(results.add);
      await pumpFrames(tester, 20);
      return results;
    }

    Finder activateButton() => find.text(AppStrings.reminderActivate);

    Finder fiche() => find.byType(ActionCreationScreen);

    Future<void> enterTitle(WidgetTester tester, String title) async {
      final field = find
          .descendant(of: fiche(), matching: find.byType(TextField))
          .first;
      await tester.enterText(field, title);
      await pumpFrames(tester);
    }

    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await pumpFrames(tester, 20);
    }

    void chooseDays(WidgetTester tester, int days) => tester
        .widget<ReminderIntervalDaysSelector>(
          find.byType(ReminderIntervalDaysSelector),
        )
        .onDaysChanged(days);

    void chooseTime(WidgetTester tester, int hour, int minute) {
      final selector = tester.widget<ReminderDesiredTimeSelector>(
        find.byType(ReminderDesiredTimeSelector),
      );
      selector.onHourChanged(hour);
      selector.onMinuteChanged(minute);
    }

    Future<InventoryReminder?> reminderOf(
      WidgetTester tester,
      String actionId,
    ) =>
        tester.runAsync(() => engine.getReminderForAction(actionId))
            .then((value) => value);

    testWidgets(
        'création : activer, configurer, valider — même configuration en base',
        (tester) async {
      final bike = (await tester.runAsync(seedGoods))!;
      final results = await openFiche(tester, fixedTarget: bike);

      expect(find.byType(ReminderIntervalDaysSelector), findsNothing);
      expect(activateButton(), findsOneWidget);
      await tapText(tester, AppStrings.reminderActivate);

      final days = tester.widget<ReminderIntervalDaysSelector>(
        find.byType(ReminderIntervalDaysSelector),
      );
      expect(days.days, ReminderDefaults.initialIntervalDays);
      final time = tester.widget<ReminderDesiredTimeSelector>(
        find.byType(ReminderDesiredTimeSelector),
      );
      expect((time.hour, time.minute), (8, 0));
      expect(
        await tester.runAsync(() => engine.listActionsForTarget(bike.id)),
        isEmpty,
        reason: 'aucune écriture avant la validation',
      );

      chooseDays(tester, 21);
      chooseTime(tester, 19, 45);
      await pumpFrames(tester);
      await enterTitle(tester, 'ZZ Gonfler');
      await tapText(tester, AppStrings.save);

      expect(results, [true]);
      final actions =
          (await tester.runAsync(() => engine.listActionsForTarget(bike.id)))!;
      expect(actions.single.title, 'ZZ Gonfler');
      final reminder = await reminderOf(tester, actions.single.id);
      expect(reminder!.intervalDays, 21);
      expect((reminder.reminderHour, reminder.reminderMinute), (19, 45));
      expect(reminder.enabled, isTrue);
      expect(
        controller.reminderForAction(actions.single.id)?.intervalDays,
        21,
        reason: 'la ligne (N🔔) lit le rappel actualisé dès le retour',
      );
      expect(schedules, hasLength(1));
      expect(schedules.single.reconcileIds, [reminder.id]);
    });

    testWidgets('création sans activation : aucun rappel', (tester) async {
      final bike = (await tester.runAsync(seedGoods))!;
      await openFiche(tester, fixedTarget: bike);
      await enterTitle(tester, 'ZZ Gonfler');
      await tapText(tester, AppStrings.save);
      final actions =
          (await tester.runAsync(() => engine.listActionsForTarget(bike.id)))!;
      expect(await reminderOf(tester, actions.single.id), isNull);
      expect(schedules, isEmpty);
    });

    testWidgets(
        'activation puis abandon de la création : aucune action, aucun rappel',
        (tester) async {
      final bike = (await tester.runAsync(seedGoods))!;
      final results = await openFiche(tester, fixedTarget: bike);
      await tapText(tester, AppStrings.reminderActivate);
      await tapText(tester, AppStrings.cancel);
      expect(find.text(AppStrings.discardTitle), findsOneWidget,
          reason: 'le rappel activé est une saisie à protéger');
      await tapText(tester, AppStrings.discard);
      expect(results, [false]);
      expect(
        await tester.runAsync(() => engine.listActionsForTarget(bike.id)),
        isEmpty,
      );
      expect(schedules, isEmpty);
    });

    testWidgets('rappel activé puis retiré avant validation : aucun rappel',
        (tester) async {
      final bike = (await tester.runAsync(seedGoods))!;
      await openFiche(tester, fixedTarget: bike);
      await tapText(tester, AppStrings.reminderActivate);
      await tapText(tester, AppStrings.reminderRemove);
      expect(activateButton(), findsOneWidget);
      await enterTitle(tester, 'ZZ Gonfler');
      await tapText(tester, AppStrings.save);
      final actions =
          (await tester.runAsync(() => engine.listActionsForTarget(bike.id)))!;
      expect(await reminderOf(tester, actions.single.id), isNull);
    });

    testWidgets(
        'modification d’une action sans rappel : activation conservant '
        'titre et précisions', (tester) async {
      final action = (await tester.runAsync(() async {
        final bike = await seedGoods();
        return engine.createAction(
          targetNodeId: bike.id,
          title: 'ZZ Réviser',
          notes: 'ZZ freins',
        );
      }))!;
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderActivate);
      chooseDays(tester, 2);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);

      expect(results, [true]);
      final saved = (await tester.runAsync(() => engine.getAction(action.id)))!;
      expect(saved.title, action.title);
      expect(saved.notes, action.notes);
      final reminder = await reminderOf(tester, action.id);
      expect(reminder!.intervalDays, 2);
      expect((reminder.reminderHour, reminder.reminderMinute), (8, 0));
    });

    testWidgets(
        'modification d’un rappel existant puis annulation : rappel inchangé',
        (tester) async {
      final (action, before) = (await tester.runAsync(() async {
        final bike = await seedGoods();
        final action = await engine.createAction(
          targetNodeId: bike.id,
          title: 'ZZ Réviser',
        );
        final before = await engine.configureActionReminder(
          action.id,
          intervalDays: 120,
        );
        return (action, before);
      }))!;
      await openFiche(tester, existing: action);
      expect(activateButton(), findsNothing);
      expect(
        tester
            .widget<ReminderIntervalDaysSelector>(
              find.byType(ReminderIntervalDaysSelector),
            )
            .days,
        120,
        reason: 'valeur historique > 90 lisible, non réduite',
      );
      chooseDays(tester, 10);
      chooseTime(tester, 6, 15);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.cancel);
      await tapText(tester, AppStrings.discard);

      final reminder = await reminderOf(tester, action.id);
      expect(reminder!.intervalDays, 120);
      expect(reminder.reminderHour, before.reminderHour);
      expect(reminder.updatedAt, before.updatedAt);
    });

    testWidgets(
        'échec de la validation : saisie conservée, aucun état partiel',
        (tester) async {
      final action = (await tester.runAsync(() async {
        final bike = await seedGoods();
        return engine.createAction(
          targetNodeId: bike.id,
          title: 'ZZ Réviser',
        );
      }))!;
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderActivate);
      chooseDays(tester, 5);
      await pumpFrames(tester);
      await enterTitle(tester, 'ZZ Réviser demain');
      // The action disappears while the fiche is open.
      await tester.runAsync(() => engine.deleteAction(action.id));
      schedules.clear();
      await tapText(tester, AppStrings.save);

      expect(results, isEmpty, reason: 'la fiche reste ouverte');
      expect(find.text(AppStrings.actionUnavailable), findsOneWidget);
      expect(find.text('ZZ Réviser demain'), findsOneWidget);
      expect(
        tester
            .widget<ReminderIntervalDaysSelector>(
              find.byType(ReminderIntervalDaysSelector),
            )
            .days,
        5,
      );
      expect(await reminderOf(tester, action.id), isNull);
      expect(schedules, isEmpty);
    });
    Future<(InventoryAction, InventoryReminder)> seedWithReminder(
      WidgetTester tester, {
      int intervalDays = 120,
    }) async =>
        (await tester.runAsync(() async {
          final bike = await seedGoods();
          final action = await engine.createAction(
            targetNodeId: bike.id,
            title: 'ZZ Réviser',
            notes: 'ZZ freins',
          );
          final reminder = await engine.configureActionReminder(
            action.id,
            intervalDays: intervalDays,
            reminderHour: 6,
            reminderMinute: 30,
          );
          // Later activity on the reminder must survive an unchanged save.
          now = now.add(const Duration(days: 1));
          return (await engine.getAction(action.id), reminder);
        }))!;

    Future<void> expectUntouched(
      WidgetTester tester,
      InventoryAction action,
      InventoryReminder before,
    ) async {
      final saved = (await tester.runAsync(() => engine.getAction(action.id)))!;
      expect(saved.title, action.title);
      expect(saved.notes, action.notes);
      expect(saved.updatedAt, action.updatedAt,
          reason: 'aucune écriture sans modification effective');
      final reminder = await reminderOf(tester, action.id);
      expect(reminder?.id, before.id, reason: 'identité du rappel conservée');
      expect(
        (reminder!.intervalDays, reminder.reminderHour,
            reminder.reminderMinute, reminder.anchorAt, reminder.updatedAt,
            reminder.enabled),
        (before.intervalDays, before.reminderHour, before.reminderMinute,
            before.anchorAt, before.updatedAt, before.enabled),
      );
      expect(schedules, isEmpty, reason: 'aucune reprogrammation');
    }

    testWidgets('A1 : validation sans modification — fermeture sans écriture',
        (tester) async {
      final (action, before) = await seedWithReminder(tester);
      schedules.clear();
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.save);
      expect(results, [false]);
      await expectUntouched(tester, action, before);
    });

    testWidgets('A1 : titre, intervalle et heure modifiés puis rétablis — '
        'aucune écriture', (tester) async {
      final (action, before) = await seedWithReminder(tester);
      schedules.clear();
      final results = await openFiche(tester, existing: action);
      await enterTitle(tester, 'ZZ Autre titre');
      chooseDays(tester, 10);
      chooseTime(tester, 21, 0);
      await pumpFrames(tester);
      await enterTitle(tester, 'ZZ Réviser');
      chooseDays(tester, 120);
      chooseTime(tester, 6, 30);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);
      expect(results, [false]);
      await expectUntouched(tester, action, before);
    });

    testWidgets('A2 : retrait non validé — rappel intact jusqu’à la '
        'validation ; annulation sans effet', (tester) async {
      final (action, before) = await seedWithReminder(tester);
      schedules.clear();
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderRemove);
      expect(activateButton(), findsOneWidget);
      expect((await reminderOf(tester, action.id))?.id, before.id,
          reason: 'le retrait reste une saisie locale');
      expect(schedules, isEmpty);
      await tapText(tester, AppStrings.cancel);
      expect(find.text(AppStrings.editDiscardTitle), findsOneWidget,
          reason: 'le retrait est une modification à protéger');
      await tapText(tester, AppStrings.discard);
      expect(results, [false]);
      await expectUntouched(tester, action, before);
    });

    testWidgets('A2 : retrait validé avec d’autres modifications — une seule '
        'validation, annulation Android après', (tester) async {
      final (action, before) = await seedWithReminder(tester);
      schedules.clear();
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderRemove);
      await enterTitle(tester, 'ZZ Réviser demain');
      await tapText(tester, AppStrings.save);
      expect(results, [true]);
      final saved = (await tester.runAsync(() => engine.getAction(action.id)))!;
      expect(saved.title, 'ZZ Réviser demain');
      expect(saved.notes, action.notes);
      expect(await reminderOf(tester, action.id), isNull);
      expect(schedules, hasLength(1));
      expect(schedules.single.cancelIds, [before.id]);
      expect(controller.reminderForAction(action.id), isNull,
          reason: 'la ligne ne montre plus le rappel');
    });

    testWidgets('A2 : retrait puis réactivation — configuration enregistrée '
        'rétablie, rien n’est écrit', (tester) async {
      final (action, before) = await seedWithReminder(tester);
      schedules.clear();
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderRemove);
      await tapText(tester, AppStrings.reminderActivate);
      expect(
        tester
            .widget<ReminderIntervalDaysSelector>(
              find.byType(ReminderIntervalDaysSelector),
            )
            .days,
        120,
        reason: 'valeur historique restituée, non réduite aux bornes',
      );
      await tapText(tester, AppStrings.save);
      expect(results, [false]);
      await expectUntouched(tester, action, before);
    });

    testWidgets('A2 : retrait, réactivation et nouvel intervalle — même '
        'rappel reconfiguré', (tester) async {
      final (action, before) = await seedWithReminder(tester, intervalDays: 7);
      schedules.clear();
      await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderRemove);
      await tapText(tester, AppStrings.reminderActivate);
      chooseDays(tester, 3);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);
      final reminder = await reminderOf(tester, action.id);
      expect(reminder?.id, before.id);
      expect(reminder!.intervalDays, 3);
      expect((reminder.reminderHour, reminder.reminderMinute), (6, 30));
      expect(reminder.anchorAt, now, reason: 'nouvel intervalle : RAP-09');
      expect(schedules.single.cancelIds, isEmpty);
    });

    testWidgets('A2 : échec de la validation après retrait — rappel conservé, '
        'saisie conservée', (tester) async {
      final (action, before) = await seedWithReminder(tester);
      schedules.clear();
      final results = await openFiche(tester, existing: action);
      await tapText(tester, AppStrings.reminderRemove);
      await enterTitle(tester, 'ZZ Réviser demain');
      await tester.runAsync(
        () => database.customStatement(
          "CREATE TRIGGER zz_fail_action_update BEFORE UPDATE ON actions "
          "BEGIN SELECT RAISE(ABORT, 'zz'); END;",
        ),
      );
      await tapText(tester, AppStrings.save);
      expect(results, isEmpty, reason: 'la fiche reste ouverte');
      expect(find.text(AppStrings.actionSaveError), findsOneWidget);
      expect(find.text('ZZ Réviser demain'), findsOneWidget);
      expect(activateButton(), findsOneWidget,
          reason: 'le retrait demandé reste affiché');
      final reminder = await reminderOf(tester, action.id);
      expect(reminder?.id, before.id);
      expect(reminder!.updatedAt, before.updatedAt);
      expect(schedules, isEmpty);
    });
  });
}
