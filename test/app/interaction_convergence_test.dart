import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/action_creation_screen.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/inventory_compact_roulette.dart';
import 'package:inventory/app/inventory_inline_sheet.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/tree/tree.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/reminders/reminder_scheduler.dart';
import '../helpers/engine_fixtures.dart';

/// V4-REF-13-C1 — convergence interactionnelle des quatre espaces :
/// brouillons (création / renommage), repli d'ancêtre, pression moyenne,
/// tap dans le vide, ✓ de valorisation, lignes de saisie Actions,
/// continuité depuis une notification.
void main() {
  late InventoryDatabase database;
  late InventoryEngine engine;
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

  Future<void> pumpFrames(WidgetTester tester, [int count = 12]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpNavigation(
    WidgetTester tester, {
    ReminderScheduler? scheduler,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MainNavigationScreen(
          engine: engine,
          database: database,
          reminderScheduler: scheduler,
        ),
      ),
    );
    await pumpFrames(tester, 20);
  }

  Future<void> disposeNavigation(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester);
  }

  Finder quickRow() => find.byType(TreeQuickEntryRow);

  Finder quickField() =>
      find.descendant(of: quickRow(), matching: find.byType(TextField));

  String quickText(WidgetTester tester) =>
      tester.widget<TextField>(quickField()).controller!.text;

  bool quickFocused(WidgetTester tester) =>
      tester.widget<TextField>(quickField()).focusNode!.hasFocus;

  Future<void> tripleTap(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 3; i++) {
      await tester.tap(target, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await pumpFrames(tester);
  }

  Future<void> shortTap(WidgetTester tester, Finder target) async {
    await tester.tap(target, warnIfMissed: false);
    // Pending navigation waits for the triple-tap window.
    await tester.pump(TreeGesturePolicy.tripleGap);
    await pumpFrames(tester);
  }

  Future<void> mediumPress(WidgetTester tester, Finder target) async {
    final gesture = await tester.startGesture(tester.getCenter(target));
    await tester.pump(
      TreeGesturePolicy.mediumPress + const Duration(milliseconds: 40),
    );
    await gesture.up();
    await pumpFrames(tester);
  }

  Future<void> openSwipeSlot(
    WidgetTester tester,
    Finder row,
    IconData icon,
  ) async {
    await tester.drag(row, const Offset(260, 0));
    await pumpFrames(tester);
    await tester.tap(find.byIcon(icon).hitTestable().first);
    await pumpFrames(tester);
  }

  /// Taps empty tree space below the visible rows.
  Future<void> tapEmptyBelow(WidgetTester tester, Finder lastRowText) async {
    final bottom = tester.getBottomLeft(lastRowText).dy;
    await tester.tapAt(Offset(200, bottom + 70));
    await pumpFrames(tester);
  }

  Future<
      ({
        InventoryNode home,
        InventoryNode room,
        InventoryNode lamp,
        InventoryNode desk,
      })> seedGoods(WidgetTester tester) async {
    final seeded = await tester.runAsync(() async {
      final home = await engine.createUnderRoot(
        name: 'ZZ Maison',
        type: NodeType.location,
      );
      final room = await engine.createUnderRoot(
        name: 'ZZ Chambre',
        type: NodeType.location,
        parentId: home.id,
      );
      final lamp = await engine.createUnderRoot(
        name: 'ZZ Lampe',
        type: NodeType.item,
        parentId: room.id,
        valuation: const FinancialValuation(1500),
      );
      final desk = await engine.createUnderRoot(
        name: 'ZZ Bureau',
        type: NodeType.item,
        parentId: home.id,
      );
      return (home: home, room: room, lamp: lamp, desk: desk);
    });
    return seeded!;
  }

  group('Biens (hôte commun Biens / Stock / À acheter)', () {
    testWidgets(
        'D09-17 : pression moyenne pendant un renommage non modifié ferme le '
        'renommage et ouvre la consultation', (tester) async {
      await seedGoods(tester);
      await pumpNavigation(tester);

      await openSwipeSlot(tester, find.text('ZZ Lampe'), Icons.edit_outlined);
      expect(quickRow(), findsOneWidget);
      expect(quickText(tester), 'ZZ Lampe');

      await mediumPress(tester, find.text('ZZ Bureau'));
      expect(quickRow(), findsNothing);
      expect(find.byType(InventoryInlineSheet), findsOneWidget);

      await disposeNavigation(tester);
    });

    testWidgets('balayage Biens : Renommer, Retirer, Supprimer (TAC, REF-14)',
        (tester) async {
      await seedGoods(tester);
      await pumpNavigation(tester);

      await tester.drag(find.text('ZZ Lampe'), const Offset(260, 0));
      await pumpFrames(tester);
      for (final label in [
        AppStrings.rename,
        AppStrings.withdrawFromInventory,
        AppStrings.delete,
      ]) {
        expect(
          find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == label,
          ),
          findsOneWidget,
          reason: label,
        );
      }

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-17 : renommage modifié préservé et accessible ; pas de '
        'consultation simultanée, aucune écriture', (tester) async {
      final seeded = await seedGoods(tester);
      await pumpNavigation(tester);

      await openSwipeSlot(tester, find.text('ZZ Lampe'), Icons.edit_outlined);
      await tester.enterText(quickField(), 'ZZ Lampe de chevet');
      await pumpFrames(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);

      await mediumPress(tester, find.text('ZZ Bureau'));
      expect(quickRow(), findsOneWidget);
      expect(quickText(tester), 'ZZ Lampe de chevet');
      expect(quickFocused(tester), isTrue, reason: 'champ révélé et focalisé');
      expect(find.byType(InventoryInlineSheet), findsNothing);

      // Triple tap, swipe-rename elsewhere: refused, draft kept.
      await tripleTap(tester, find.text('ZZ Bureau'));
      expect(quickRow(), findsOneWidget);
      expect(quickText(tester), 'ZZ Lampe de chevet');

      final stored = await tester.runAsync(
        () => engine.getNode(seeded.lamp.id),
      );
      expect(stored!.name, 'ZZ Lampe');

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-16 : le repli d’un ancêtre ne masque pas un brouillon modifié ; '
        'un champ vide se ferme et le repli a lieu', (tester) async {
      final seeded = await seedGoods(tester);
      await pumpNavigation(tester);

      // Sibling create under ZZ Chambre (child of ZZ Maison).
      await tripleTap(tester, find.text('ZZ Lampe'));
      expect(quickRow(), findsOneWidget);
      await tester.enterText(quickField(), 'ZZ Veilleuse');
      await pumpFrames(tester);

      await shortTap(tester, find.textContaining('ZZ Maison'));
      expect(quickRow(), findsOneWidget, reason: 'repli refusé');
      expect(quickText(tester), 'ZZ Veilleuse');
      expect(find.textContaining('ZZ Chambre'), findsOneWidget);
      expect(quickFocused(tester), isTrue);

      // Empty the draft: the same collapse now proceeds.
      await tester.enterText(quickField(), '');
      await pumpFrames(tester);
      await shortTap(tester, find.textContaining('ZZ Maison'));
      expect(quickRow(), findsNothing);
      expect(find.textContaining('ZZ Chambre'), findsNothing, reason: 'repli effectué');

      final children = await tester.runAsync(
        () => engine.getChildren(seeded.room.id),
      );
      expect(children!.map((n) => n.name), isNot(contains('ZZ Veilleuse')));

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-18 : tap dans le vide ferme la sous-ligne et le champ vide, '
        'conserve un brouillon modifié', (tester) async {
      await seedGoods(tester);
      await pumpNavigation(tester);

      await mediumPress(tester, find.text('ZZ Bureau'));
      expect(find.byType(InventoryInlineSheet), findsOneWidget);
      await tapEmptyBelow(tester, find.text('ZZ Bureau'));
      expect(find.byType(InventoryInlineSheet), findsNothing);

      await tripleTap(tester, find.text('ZZ Bureau'));
      expect(quickRow(), findsOneWidget);
      await tester.enterText(quickField(), 'ZZ Tabouret');
      await pumpFrames(tester);
      await tapEmptyBelow(tester, quickRow());
      expect(quickRow(), findsOneWidget);
      expect(quickText(tester), 'ZZ Tabouret');

      await tester.enterText(quickField(), '');
      await pumpFrames(tester);
      await tapEmptyBelow(tester, quickRow());
      expect(quickRow(), findsNothing);

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-19 / D09-15 : valorisation refusée pendant un brouillon ; '
        'le ✓ reçoit le toucher et enregistre la valeur', (tester) async {
      final seeded = await seedGoods(tester);
      await pumpNavigation(tester);
      final price = find.text(AppStrings.listPrice(1500));
      expect(price, findsOneWidget);

      await tripleTap(tester, find.text('ZZ Bureau'));
      await tester.enterText(quickField(), 'ZZ Chaise');
      await pumpFrames(tester);
      await tester.tap(price, warnIfMissed: false);
      await pumpFrames(tester);
      expect(find.byIcon(Icons.check), findsNothing, reason: 'pas de roulette');
      expect(quickText(tester), 'ZZ Chaise');

      await tester.tap(
        find.descendant(of: quickRow(), matching: find.byIcon(Icons.close)),
      );
      await pumpFrames(tester);
      expect(quickRow(), findsNothing);

      await tester.tap(price, warnIfMissed: false);
      await pumpFrames(tester);
      final check = find.byIcon(Icons.check);
      expect(check, findsOneWidget);
      await tester.drag(
        find.byType(InventoryCompactRoulette).first,
        const Offset(0, -60),
      );
      await pumpFrames(tester);
      await tester.tap(check);
      await pumpFrames(tester);

      final stored = await tester.runAsync(
        () => engine.getNode(seeded.lamp.id),
      );
      final valuation = stored!.valuation;
      expect(valuation, isA<FinancialValuation>());
      expect((valuation as FinancialValuation).unitCents, isNot(1500));
      expect(find.byIcon(Icons.check), findsNothing);

      await disposeNavigation(tester);
    });
  });

  group('Actions', () {
    Future<void> openActionsTab(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(NavigationDestination, AppStrings.spaceActions));
      await pumpFrames(tester, 20);
    }

    Future<({InventoryNode bike, InventoryNode room})> seedActions(
      WidgetTester tester,
    ) async {
      final seeded = await tester.runAsync(() async {
        final home = await engine.createUnderRoot(
          name: 'ZZ Garage',
          type: NodeType.location,
        );
        final room = await engine.createUnderRoot(
          name: 'ZZ Atelier',
          type: NodeType.location,
          parentId: home.id,
        );
        final bike = await engine.createUnderRoot(
          name: 'ZZ Vélo',
          type: NodeType.item,
          parentId: room.id,
        );
        await engine.createAction(targetNodeId: bike.id, title: 'ZZ Gonfler');
        await engine.createAction(targetNodeId: bike.id, title: 'ZZ Huiler');
        return (bike: bike, room: room);
      });
      return seeded!;
    }

    Future<void> revealLeaves(WidgetTester tester) async {
      if (find.text('ZZ Gonfler').evaluate().isEmpty) {
        await shortTap(tester, find.textContaining('ZZ Atelier'));
      }
      expect(find.text('ZZ Gonfler'), findsOneWidget);
    }

    testWidgets(
        'D09-11 : renommage Actions = ligne de saisie commune (sans ✓, × '
        '« Terminer ») ; D09-12 : inchangé sans écriture', (tester) async {
      await seedActions(tester);
      await pumpNavigation(tester);
      await openActionsTab(tester);
      await revealLeaves(tester);

      await openSwipeSlot(tester, find.text('ZZ Gonfler'), Icons.edit_outlined);
      expect(quickRow(), findsOneWidget);
      expect(quickText(tester), 'ZZ Gonfler');
      expect(
        find.descendant(of: quickRow(), matching: find.byIcon(Icons.check)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: quickRow(),
          matching: find.bySemanticsLabel(AppStrings.finishEntry),
        ),
        findsOneWidget,
      );

      final before = await tester.runAsync(() => engine.listActions());
      final gonfler = before!.firstWhere((a) => a.title == 'ZZ Gonfler');
      await tester.showKeyboard(quickField());
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpFrames(tester);
      expect(quickRow(), findsNothing);
      final after = await tester.runAsync(() => engine.getAction(gonfler.id));
      expect(after!.updatedAt, gonfler.updatedAt, reason: 'aucune écriture');

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-10 / D09-17 : brouillon Actions modifié conservé (pression '
        'moyenne, triple tap, balayage) ; échec de validation conserve la '
        'saisie', (tester) async {
      await seedActions(tester);
      await pumpNavigation(tester);
      await openActionsTab(tester);
      await revealLeaves(tester);

      await openSwipeSlot(tester, find.text('ZZ Gonfler'), Icons.edit_outlined);
      await tester.enterText(quickField(), 'ZZ Gonfler les pneus');
      await pumpFrames(tester);

      await mediumPress(tester, find.text('ZZ Huiler'));
      expect(quickText(tester), 'ZZ Gonfler les pneus');
      expect(quickFocused(tester), isTrue);

      await tripleTap(tester, find.text('ZZ Huiler'));
      expect(quickRow(), findsOneWidget);
      expect(quickText(tester), 'ZZ Gonfler les pneus');

      await tester.drag(find.text('ZZ Huiler'), const Offset(260, 0));
      await pumpFrames(tester);
      expect(quickText(tester), 'ZZ Gonfler les pneus');

      // Empty title: message, field kept open (TAC-10.3, X12 kept).
      await tester.enterText(quickField(), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpFrames(tester);
      expect(quickRow(), findsOneWidget);
      expect(find.text(AppStrings.nameRequired), findsOneWidget);

      await disposeNavigation(tester);
    });

    testWidgets(
        'D09-16 : repli de l’hôte refusé avec un brouillon sœur modifié ; '
        'D09-18 : tap dans le vide le conserve', (tester) async {
      await seedActions(tester);
      await pumpNavigation(tester);
      await openActionsTab(tester);
      await revealLeaves(tester);

      await tripleTap(tester, find.text('ZZ Huiler'));
      expect(quickRow(), findsOneWidget);
      await tester.enterText(quickField(), 'ZZ Régler la selle');
      await pumpFrames(tester);

      for (var attempt = 0; attempt < 2; attempt++) {
        await shortTap(tester, find.textContaining('ZZ Atelier'));
        expect(quickRow(), findsOneWidget, reason: 'repli refusé');
        expect(quickText(tester), 'ZZ Régler la selle');
        expect(find.text('ZZ Huiler'), findsOneWidget);
      }

      await tapEmptyBelow(tester, quickRow());
      expect(quickText(tester), 'ZZ Régler la selle');

      await tester.enterText(quickField(), '');
      await pumpFrames(tester);
      await tapEmptyBelow(tester, quickRow());
      expect(quickRow(), findsNothing);

      await disposeNavigation(tester);
    });

    testWidgets('D09-13 / D09-18 : tap dans le vide ferme le panneau de balayage',
        (tester) async {
      await seedActions(tester);
      await pumpNavigation(tester);
      await openActionsTab(tester);
      await revealLeaves(tester);

      await tester.drag(find.text('ZZ Huiler'), const Offset(260, 0));
      await pumpFrames(tester);
      expect(find.byIcon(Icons.delete_outline).hitTestable(), findsOneWidget);
      // Same wording as the material spaces for the same meaning (TAC, REF-14).
      for (final label in [
        AppStrings.rename,
        AppStrings.delete,
        AppStrings.reminderActivate,
      ]) {
        expect(
          find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label == label,
          ),
          findsOneWidget,
          reason: label,
        );
      }
      await tapEmptyBelow(tester, find.text('ZZ Huiler'));
      expect(find.byIcon(Icons.delete_outline).hitTestable(), findsNothing);

      await disposeNavigation(tester);
    });
  });

  group('Continuité depuis une notification (réserve REF-12)', () {
    testWidgets(
        'une fiche Actions non enregistrée et un brouillon Biens survivent à '
        'l’ouverture d’une fiche depuis une notification', (tester) async {
      shift = const Duration(days: 3);
      final reminder = await tester.runAsync(() async {
        final home = await engine.createUnderRoot(
          name: 'ZZ Maison',
          type: NodeType.location,
        );
        await engine.createUnderRoot(
          name: 'ZZ Bureau',
          type: NodeType.item,
          parentId: home.id,
        );
        final bike = await engine.createUnderRoot(
          name: 'ZZ Vélo',
          type: NodeType.item,
          parentId: home.id,
        );
        final action = await engine.createAction(
          targetNodeId: bike.id,
          title: 'ZZ Réviser',
        );
        return engine.configureActionReminder(action.id, intervalDays: 1);
      });
      shift = Duration.zero;
      final scheduler = ReminderScheduler();
      await pumpNavigation(tester, scheduler: scheduler);

      // Biens draft.
      await tripleTap(tester, find.text('ZZ Bureau'));
      await tester.enterText(quickField(), 'ZZ Brouillon Biens');
      await pumpFrames(tester);

      // Unsaved free Action creation form in Actions.
      await tester.tap(find.widgetWithText(NavigationDestination, AppStrings.spaceActions));
      await pumpFrames(tester, 20);
      await tester.tap(find.byTooltip(AppStrings.addAction));
      await pumpFrames(tester, 20);
      expect(find.byType(ActionCreationScreen), findsOneWidget);
      final formField = find
          .descendant(
            of: find.byType(ActionCreationScreen),
            matching: find.byType(TextField),
          )
          .first;
      await tester.enterText(formField, 'ZZ Saisie fiche');
      await pumpFrames(tester);

      scheduler.onOpenReminderFromNotification!(reminder!.id);
      await pumpFrames(tester, 30);

      expect(
        find.byType(ActionCreationScreen, skipOffstage: false),
        findsNWidgets(2),
        reason: 'fiche ouverte par-dessus le formulaire, sans le dépiler',
      );
      final acknowledged =
          await tester.runAsync(() => engine.getReminder(reminder.id));
      expect(acknowledged!.acknowledgedOccurrenceAt, isNotNull);

      // Same notification again: no duplicate fiche.
      scheduler.onOpenReminderFromNotification!(reminder.id);
      await pumpFrames(tester, 30);
      expect(
        find.byType(ActionCreationScreen, skipOffstage: false),
        findsNWidgets(2),
      );

      // Close the fiche: the unsaved form is intact.
      await tester.binding.handlePopRoute();
      await pumpFrames(tester, 20);
      expect(find.byType(ActionCreationScreen), findsOneWidget);
      expect(find.text('ZZ Saisie fiche'), findsOneWidget);

      // Biens draft intact.
      await tester.tap(find.widgetWithText(NavigationDestination, AppStrings.spaceGoods));
      await pumpFrames(tester, 20);
      expect(quickText(tester), 'ZZ Brouillon Biens');

      await disposeNavigation(tester);
    });
  });
}
