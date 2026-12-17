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

    test('report minutes : même jour, nextDue = snooze absolu, grille inchangée', () {
      final now = DateTime(2026, 3, 5, 9);
      final snooze = ReminderPolicy.snoozeUntilFromMinutes(
        now: now,
        snoozeMinutes: 30,
      );
      expect(snooze, DateTime(2026, 3, 5, 9, 30));
      expect(
        ReminderPolicy.isSnoozeMinutesAllowed(now: now, snoozeMinutes: 30),
        isTrue,
      );
      expect(
        ReminderPolicy.isSnoozeMinutesAllowed(
          now: DateTime(2026, 3, 5, 23, 30),
          snoozeMinutes: 60,
        ),
        isFalse,
      );
      final next = ReminderPolicy.nextDue(
        anchorAt: DateTime(2026, 2, 20, 10),
        intervalDays: 7,
        enabled: true,
        effectivelySchedulable: true,
        snoozeUntil: snooze,
        now: now,
      );
      expect(next, snooze);
      // Grid arithmetic ignores snooze (presentation deferral only).
      expect(
        ReminderPolicy.nextDueOnGrid(
          firstDue: DateTime(2026, 3, 8, 8),
          intervalDays: 7,
          from: now,
          snoozeUntil: snooze,
        ),
        DateTime(2026, 3, 8, 8),
      );
    });

    test('needsAttention : acquittement puis nouvelle occurrence', () {
      final anchor = DateTime(2026, 2, 24, 10);
      // firstDue = 2026-03-04 08:00
      expect(
        ReminderPolicy.needsAttention(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          now: DateTime(2026, 3, 4, 12),
        ),
        isTrue,
      );
      expect(
        ReminderPolicy.needsAttention(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          acknowledgedOccurrenceAt: DateTime(2026, 3, 4, 8),
          now: DateTime(2026, 3, 7, 12),
        ),
        isFalse,
      );
      expect(
        ReminderPolicy.needsAttention(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          acknowledgedOccurrenceAt: DateTime(2026, 3, 4, 8),
          now: DateTime(2026, 3, 11, 12),
        ),
        isTrue,
      );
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

    test('latestDueOccurrenceAt / tiroir J0–J2 / distinct de sticky', () {
      final anchor = DateTime(2026, 2, 24, 10);
      // firstDue = 2026-03-04 08:00 (interval 7)
      expect(
        ReminderPolicy.latestDueOccurrenceAt(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          now: DateTime(2026, 3, 3, 12),
        ),
        isNull,
      );
      final due = ReminderPolicy.latestDueOccurrenceAt(
        anchorAt: anchor,
        intervalDays: 7,
        enabled: true,
        effectivelySchedulable: true,
        now: DateTime(2026, 3, 4, 12),
      );
      expect(due, DateTime(2026, 3, 4, 8));
      expect(
        ReminderPolicy.isDrawerOccurrenceVisible(
          occurrenceDue: due!,
          now: DateTime(2026, 3, 4, 12),
        ),
        isTrue,
      );
      expect(
        ReminderPolicy.drawerOccurrenceAgeDays(
          occurrenceDue: due,
          now: DateTime(2026, 3, 5, 9),
        ),
        1,
      );
      expect(
        ReminderPolicy.drawerOccurrenceAgeDays(
          occurrenceDue: due,
          now: DateTime(2026, 3, 6, 9),
        ),
        2,
      );
      expect(
        ReminderPolicy.isDrawerOccurrenceVisible(
          occurrenceDue: due,
          now: DateTime(2026, 3, 7, 9),
        ),
        isFalse,
      );
      // Sticky remains true on J3 while drawer hides the occurrence.
      expect(
        ReminderPolicy.isBellRelevant(
          anchorAt: anchor,
          intervalDays: 7,
          enabled: true,
          effectivelySchedulable: true,
          now: DateTime(2026, 3, 7, 9),
        ),
        isTrue,
      );
    });

    test('matrice C5 : continuité ≤3j / trou >3j / J0–J3 / une occurrence', () {
      // firstDue fixed at 2026-03-04 08:00 for every interval via matching anchors.
      DateTime anchorFor(int intervalDays) {
        // afterInterval = March 3 10:00 → firstDue = March 4 08:00
        // day + interval = March 3 ⇒ anchor day = March 3 - interval
        final afterDay = DateTime(2026, 3, 3);
        final anchorDay = afterDay.subtract(Duration(days: intervalDays));
        return DateTime(
          anchorDay.year,
          anchorDay.month,
          anchorDay.day,
          10,
        );
      }

      bool visible(int intervalDays, DateTime now) {
        final occ = ReminderPolicy.latestDueOccurrenceAt(
          anchorAt: anchorFor(intervalDays),
          intervalDays: intervalDays,
          enabled: true,
          effectivelySchedulable: true,
          now: now,
        );
        if (occ == null) return false;
        return ReminderPolicy.isDrawerOccurrenceVisible(
          occurrenceDue: occ,
          now: now,
        );
      }

      // Before first due: never.
      for (final days in [1, 2, 3, 4, 7, 14, 30, 90]) {
        expect(
          visible(days, DateTime(2026, 3, 3, 12)),
          isFalse,
          reason: 'avant firstDue interval=$days',
        );
      }

      // J0 / J1 / J2 / J3 on a 7-day cycle (next due March 11).
      expect(visible(7, DateTime(2026, 3, 4, 12)), isTrue); // J0
      expect(visible(7, DateTime(2026, 3, 5, 12)), isTrue); // J1
      expect(visible(7, DateTime(2026, 3, 6, 12)), isTrue); // J2
      expect(visible(7, DateTime(2026, 3, 7, 12)), isFalse); // J3
      expect(visible(7, DateTime(2026, 3, 11, 12)), isTrue); // réapparition

      // Continuity for 1–3 days after first due (sampled across two cycles).
      for (final days in [1, 2, 3]) {
        for (var offset = 0; offset <= 10; offset++) {
          final now = DateTime(2026, 3, 4 + offset, 12);
          expect(
            visible(days, now),
            isTrue,
            reason: 'continuité interval=$days offset=$offset',
          );
        }
      }

      // Gaps for intervals > 3: visible exactly ages 0..2 after a due, then dark.
      for (final days in [4, 7, 14, 30, 90]) {
        final due = DateTime(2026, 3, 4, 8);
        for (var age = 0; age <= days; age++) {
          final now = due.add(Duration(days: age)).copyWith(hour: 12);
          // Next due may land before age==days and renew visibility.
          final occ = ReminderPolicy.latestDueOccurrenceAt(
            anchorAt: anchorFor(days),
            intervalDays: days,
            enabled: true,
            effectivelySchedulable: true,
            now: now,
          );
          final ageOfLatest = occ == null
              ? null
              : ReminderPolicy.drawerOccurrenceAgeDays(
                  occurrenceDue: occ,
                  now: now,
                );
          final expectVisible =
              ageOfLatest != null && ageOfLatest >= 0 && ageOfLatest <= 2;
          expect(
            visible(days, now),
            expectVisible,
            reason: 'interval=$days ageCursor=$age latestAge=$ageOfLatest',
          );
          if (age < days) {
            // Between two dues, age of the March-4 occurrence grows until next.
            if (age <= 2) {
              expect(expectVisible, isTrue, reason: 'J$age interval=$days');
            } else {
              expect(expectVisible, isFalse, reason: 'trou J$age interval=$days');
            }
          }
        }
        // Explicit dark-day counts after first window, before second due.
        final dark = <int>[];
        for (var age = 3; age < days; age++) {
          dark.add(age);
          expect(
            visible(days, DateTime(2026, 3, 4 + age, 12)),
            isFalse,
            reason: 'absent J$age interval=$days',
          );
        }
        expect(dark.length, days - 3, reason: 'jours absents interval=$days');
      }

      // One line semantics: latest occurrence only (no multi-age duplicates).
      final late = ReminderPolicy.latestDueOccurrenceAt(
        anchorAt: anchorFor(1),
        intervalDays: 1,
        enabled: true,
        effectivelySchedulable: true,
        now: DateTime(2026, 3, 10, 12),
      );
      expect(late, DateTime(2026, 3, 10, 8));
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
