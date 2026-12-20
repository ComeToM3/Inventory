import '../../core/domain/inventory_engine.dart';
import '../../core/domain/reminder_models.dart';

/// Where the bell reads its reminders and applies Vu / interval edits.
///
/// With profiles (ENV-01, RAP-05) the bell is transversal: entries of both
/// profiles are listed together, and each one is acted upon through the
/// engine of its own profile, without changing the active profile.
abstract interface class BellReminderSource {
  Future<List<BellReminderEntry>> list();

  /// Earliest time at which the listed set may change on its own.
  Future<DateTime?> nextRelevanceAt();

  InventoryEngine engineFor(BellReminderEntry entry);

  /// Profile label shown on the entry, or null when there is a single base.
  String? profileLabelFor(BellReminderEntry entry);
}

/// One base: the engine of the screen.
class EngineBellReminderSource implements BellReminderSource {
  const EngineBellReminderSource(this.engine);

  final InventoryEngine engine;

  @override
  Future<List<BellReminderEntry>> list() => engine.listBellReminders();

  @override
  Future<DateTime?> nextRelevanceAt() => engine.nextBellRelevanceTransitionAt();

  @override
  InventoryEngine engineFor(BellReminderEntry entry) => engine;

  @override
  String? profileLabelFor(BellReminderEntry entry) => null;
}
