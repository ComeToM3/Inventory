import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/reminder_models.dart';
import 'package:inventory/core/domain/reminder_policy.dart';

void main() {
  group('ReminderPolicy', () {
    test('premier avis après un intervalle complet au matin', () {
      final anchor = DateTime(2026, 3, 5, 14, 30);
      final first = ReminderPolicy.firstDueAfterActivation(
        anchorAt: anchor,
        intervalDays: 7,
      );
      expect(first, DateTime(2026, 3, 13, 8));
    });

    test('activation avant 8 h : matin du jour après intervalle si encore avant 8 h', () {
      final anchor = DateTime(2026, 6, 1, 7, 0);
      final first = ReminderPolicy.firstDueAfterActivation(
        anchorAt: anchor,
        intervalDays: 1,
      );
      // afterInterval = 2 juin 07:00 → nextMorning = 2 juin 08:00
      expect(first, DateTime(2026, 6, 2, 8));
    });

    test('activation après 8 h : premier matin après jour+intervalle', () {
      final anchor = DateTime(2026, 6, 1, 9, 0);
      final first = ReminderPolicy.firstDueAfterActivation(
        anchorAt: anchor,
        intervalDays: 1,
      );
      // afterInterval = 2 juin 09:00 → nextMorning = 3 juin 08:00
      expect(first, DateTime(2026, 6, 3, 8));
    });

    test('pas de rafale : prochaine case ≥ now', () {
      final first = DateTime(2026, 3, 1, 8);
      final next = ReminderPolicy.nextDueOnGrid(
        firstDue: first,
        intervalDays: 7,
        from: DateTime(2026, 3, 20, 10),
      );
      expect(next, DateTime(2026, 3, 22, 8));
    });

    test('intervalles libres 2/3/5/14/30/365', () {
      final first = DateTime(2026, 1, 1, 8);
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: first,
          intervalDays: 2,
          from: DateTime(2026, 1, 1, 9),
        ),
        DateTime(2026, 1, 3, 8),
      );
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: first,
          intervalDays: 3,
          from: DateTime(2026, 1, 10, 8),
        ),
        DateTime(2026, 1, 10, 8),
      );
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: first,
          intervalDays: 5,
          from: DateTime(2026, 1, 2, 8),
        ),
        DateTime(2026, 1, 6, 8),
      );
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: first,
          intervalDays: 14,
          from: DateTime(2026, 1, 20, 8),
        ),
        DateTime(2026, 1, 29, 8),
      );
      // 1 jan + 30j = 31 jan ; +30j = 2 mars. from 1 fév → 2 mars.
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: first,
          intervalDays: 30,
          from: DateTime(2026, 2, 1, 8),
        ),
        DateTime(2026, 3, 2, 8),
      );
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: first,
          intervalDays: 365,
          from: DateTime(2026, 12, 31, 9),
        ),
        DateTime(2027, 1, 1, 8),
      );
    });

    test('report saute les cases sans changer la grille', () {
      final first = DateTime(2026, 3, 8, 8);
      final snooze = ReminderPolicy.snoozeUntilFromDuration(
        now: DateTime(2026, 3, 5, 9),
        snoozeDays: 1,
      );
      expect(snooze, DateTime(2026, 3, 7, 8));
      final next = ReminderPolicy.nextDueOnGrid(
        firstDue: first,
        intervalDays: 7,
        from: DateTime(2026, 3, 5, 9),
        snoozeUntil: snooze,
      );
      expect(next, DateTime(2026, 3, 8, 8));
    });

    test('reports successifs : snooze ultérieur prime', () {
      final first = DateTime(2026, 4, 1, 8);
      final snooze = DateTime(2026, 4, 20, 8);
      final next = ReminderPolicy.nextDueOnGrid(
        firstDue: first,
        intervalDays: 7,
        from: DateTime(2026, 4, 10, 9),
        snoozeUntil: snooze,
      );
      // Grid after 10 avril → 15 avril, avant snooze 20 → avance à 22; snooze 20 ≤ 22 → 20.
      expect(next, DateTime(2026, 4, 20, 8));
    });

    test('changement de fréquence via nouvel ancrage (firstDue)', () {
      final oldFirst = DateTime(2026, 5, 1, 8);
      final newFirst = ReminderPolicy.firstDueAfterActivation(
        anchorAt: DateTime(2026, 5, 10, 12),
        intervalDays: 3,
      );
      expect(newFirst, isNot(oldFirst));
      expect(newFirst, DateTime(2026, 5, 14, 8));
    });

    test('désactivation / non schedulable → nextDue null', () {
      expect(
        ReminderPolicy.nextDue(
          anchorAt: DateTime(2026, 1, 1),
          intervalDays: 7,
          enabled: false,
          effectivelySchedulable: true,
          now: DateTime(2026, 1, 2),
        ),
        isNull,
      );
      expect(
        ReminderPolicy.nextDue(
          anchorAt: DateTime(2026, 1, 1),
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: false,
          now: DateTime(2026, 1, 2),
        ),
        isNull,
      );
    });

    test('stock niveau 0 non planifiable', () {
      expect(
        ReminderPolicy.isEffectivelySchedulable(
          enabled: true,
          targetActive: true,
          stockLevelPositive: false,
        ),
        isFalse,
      );
      expect(
        ReminderPolicy.isEffectivelySchedulable(
          enabled: true,
          targetActive: true,
          stockLevelPositive: true,
        ),
        isTrue,
      );
    });

    test('isBellRelevant sticky après première échéance même si nextDue futur', () {
      final anchor = DateTime(2026, 1, 1, 10);
      final now = DateTime(2026, 1, 20, 12);
      expect(
        ReminderPolicy.isBellRelevant(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          now: now,
        ),
        isTrue,
      );
      final next = ReminderPolicy.nextDue(
        anchorAt: anchor,
        intervalDays: 7,
        enabled: true,
        effectivelySchedulable: true,
        now: now,
      );
      expect(next, isNotNull);
      expect(next!.isAfter(now), isTrue);
    });

    test('isBellRelevant exclut futur, snooze, désactivé, non admissible', () {
      final anchor = DateTime(2026, 1, 10, 10);
      final now = DateTime(2026, 1, 12, 12);
      expect(
        ReminderPolicy.isBellRelevant(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          now: now,
        ),
        isFalse,
      );
      expect(
        ReminderPolicy.isBellRelevant(
          anchorAt: DateTime(2025, 12, 1, 10),
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          snoozeUntil: DateTime(2026, 1, 15, 8),
          now: now,
        ),
        isFalse,
      );
      expect(
        ReminderPolicy.isBellRelevant(
          anchorAt: DateTime(2025, 12, 1, 10),
          intervalDays: 7,
          enabled: false,
          effectivelySchedulable: true,
          now: now,
        ),
        isFalse,
      );
      expect(
        ReminderPolicy.isBellRelevant(
          anchorAt: DateTime(2025, 12, 1, 10),
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: false,
          now: now,
        ),
        isFalse,
      );
    });

    test('notification id stable et positif', () {
      final a = ReminderPolicy.notificationIdFor(
        'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee',
      );
      final b = ReminderPolicy.notificationIdFor(
        'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee',
      );
      expect(a, b);
      expect(a, greaterThan(0));
      expect(a, lessThanOrEqualTo(0x7fffffff));
      expect(
        ReminderPolicy.notificationIdFor('bbbbbbbb-bbbb-cccc-dddd-eeeeeeeeeeee'),
        isNot(a),
      );
    });

    test('durée libre jours/semaines', () {
      expect(reminderDurationToDays(2, ReminderDurationUnit.weeks), 14);
      expect(reminderDaysToDisplay(14).unit, ReminderDurationUnit.weeks);
      expect(reminderDaysToDisplay(14).value, 2);
      expect(reminderDaysToDisplay(10).unit, ReminderDurationUnit.days);
    });

    test('golden vectors pour conformité Kotlin ReminderPolicyClock', () {
      // Keep in sync with android/.../ReminderPolicyClock comments / JVM checks.
      final vectors = <(DateTime first, int days, DateTime from, DateTime expect)>[
        (DateTime(2026, 3, 1, 8), 7, DateTime(2026, 3, 20, 10), DateTime(2026, 3, 22, 8)),
        (DateTime(2026, 1, 1, 8), 1, DateTime(2026, 1, 1, 9), DateTime(2026, 1, 2, 8)),
        (DateTime(2026, 1, 1, 8), 2, DateTime(2026, 1, 1, 9), DateTime(2026, 1, 3, 8)),
        (DateTime(2026, 1, 1, 8), 365, DateTime(2026, 12, 31, 9), DateTime(2027, 1, 1, 8)),
      ];
      for (final v in vectors) {
        expect(
          ReminderPolicy.nextDueOnGrid(
            firstDue: v.$1,
            intervalDays: v.$2,
            from: v.$3,
          ),
          v.$4,
        );
      }
      expect(
        ReminderPolicy.firstDueAfterActivation(
          anchorAt: DateTime(2026, 3, 5, 14, 30),
          intervalDays: 7,
        ),
        DateTime(2026, 3, 13, 8),
      );
    });
  });
}
