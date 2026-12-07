import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/reminder_models.dart';

void main() {
  group('ReminderDefaults.nextQuickCycleDays', () {
    test('cycles presets 1→3→7→14→30→1', () {
      expect(ReminderDefaults.nextQuickCycleDays(1), 3);
      expect(ReminderDefaults.nextQuickCycleDays(3), 7);
      expect(ReminderDefaults.nextQuickCycleDays(7), 14);
      expect(ReminderDefaults.nextQuickCycleDays(14), 30);
      expect(ReminderDefaults.nextQuickCycleDays(30), 1);
    });

    test('custom values advance to next preset without snap', () {
      expect(ReminderDefaults.nextQuickCycleDays(2), 3);
      expect(ReminderDefaults.nextQuickCycleDays(5), 7);
      expect(ReminderDefaults.nextQuickCycleDays(10), 14);
      expect(ReminderDefaults.nextQuickCycleDays(20), 30);
      expect(ReminderDefaults.nextQuickCycleDays(45), 1);
    });
  });
}
