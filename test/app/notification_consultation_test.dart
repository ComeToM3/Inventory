import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/action_creation_screen.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import '../helpers/engine_fixtures.dart';

/// V4-REF-12 / D09-07 — a notification (tap or Consulter) opens the Action
/// fiche, which acknowledges the current attention (NAV-03, RAP-07).
void main() {
  late InventoryDatabase database;
  late InventoryEngine engine;
  // The shell schedules its bell wake against the wall clock: keep the engine
  // on real time, shifted back only while the reminder is configured.
  var shift = Duration.zero;

  setUp(() {
    shift = Duration.zero;
    database = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(
      database,
      clock: () => DateTime.now().subtract(shift),
    );
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpNavigation(WidgetTester tester, String? reminderId) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MainNavigationScreen(
          engine: engine,
          database: database,
          initialReminderId: reminderId,
        ),
      ),
    );
    await pumpFrames(tester);
  }

  Future<void> disposeNavigation(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester);
  }

  testWidgets(
    'démarrage depuis une notification : fiche de l’action ouverte et attention acquittée, '
    'même si l’action est masquée dans l’arbre',
    (tester) async {
      shift = const Duration(days: 3);
      final reminder = await tester.runAsync(() async {
        final home = await engine.createUnderRoot(
          name: 'Maison',
          type: NodeType.location,
        );
        final shelf = await engine.createUnderRoot(
          name: 'Étagère',
          type: NodeType.location,
          parentId: home.id,
        );
        final item = await engine.createUnderRoot(
          name: 'Vélo',
          type: NodeType.item,
          parentId: shelf.id,
        );
        final action = await engine.createAction(
          targetNodeId: item.id,
          title: 'Réviser les freins',
        );
        return engine.configureActionReminder(action.id, intervalDays: 1);
      });
      shift = Duration.zero;

      await pumpNavigation(tester, reminder!.id);

      expect(find.byType(ActionCreationScreen), findsOneWidget);
      final after = await tester.runAsync(() => engine.getReminder(reminder.id));
      expect(after!.acknowledgedOccurrenceAt, isNotNull);
      expect(after.anchorAt, reminder.anchorAt);
      expect(after.intervalDays, reminder.intervalDays);
      expect(after.reminderHour, reminder.reminderHour);
      expect(after.reminderMinute, reminder.reminderMinute);
      expect(after.enabled, isTrue);

      await disposeNavigation(tester);
    },
  );

  testWidgets(
    'rappel devenu inexistant : aucune fiche, aucune donnée recréée',
    (tester) async {
      await tester.runAsync(() => engine.goodsRoot());
      await pumpNavigation(tester, 'rappel-disparu');

      expect(find.byType(ActionCreationScreen), findsNothing);
      final reminders = await tester.runAsync(() => engine.listReminders());
      expect(reminders, isEmpty);

      await disposeNavigation(tester);
    },
  );
}
