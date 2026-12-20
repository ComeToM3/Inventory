import 'package:flutter/foundation.dart';

import '../../core/database/inventory_database.dart';
import '../../core/environment/environment_catalog.dart';

/// Activity orientation (ENV-01), stored in Drift `app_preferences` and
/// therefore carried by backups like every other preference.
///
/// The key's presence means the first-use question was answered; an empty
/// value means « sans orientation » (an answer recorded by an earlier
/// version, or orientations removed in Paramètres). Changing it only changes
/// assistance: no node is created, moved or removed (the base structures,
/// ENV-02, are constituted on explicit validation only).
class EnvironmentPreferences extends ChangeNotifier {
  EnvironmentPreferences(this._database);

  final InventoryDatabase _database;

  static const keyContexts = 'environment.contexts';

  Set<UsageContext> _contexts = const {};
  var _answered = false;
  var _loaded = false;

  Set<UsageContext> get contexts => _contexts;

  /// Whether the user already chose (or declined) an orientation.
  bool get answered => _answered;

  bool get isLoaded => _loaded;

  Future<void> load() async {
    final row = await (_database.select(_database.appPreferences)
          ..where((t) => t.key.equals(keyContexts)))
        .getSingleOrNull();
    _answered = row != null;
    _contexts = row == null ? const {} : parse(row.value);
    _loaded = true;
    notifyListeners();
  }

  /// Records the offered families chosen in [value]. Retired families
  /// already recorded are kept as they are: no longer offered, they are
  /// still part of what the user once declared.
  Future<void> setContexts(Set<UsageContext> value) async {
    final next = Set<UsageContext>.unmodifiable({
      for (final context in value)
        if (context.proposed) context,
      for (final context in _contexts)
        if (!context.proposed) context,
    });
    _contexts = next;
    _answered = true;
    notifyListeners();
    await _database
        .into(_database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(
            key: keyContexts,
            value: serialize(next),
          ),
        );
  }

  /// Unknown values (a later version's family) are ignored, not rejected.
  static Set<UsageContext> parse(String raw) => {
    for (final part in raw.split(',')) ?UsageContext.tryParse(part.trim()),
  };

  static String serialize(Set<UsageContext> contexts) => [
    for (final context in UsageContext.values)
      if (contexts.contains(context)) context.storageValue,
  ].join(',');
}
