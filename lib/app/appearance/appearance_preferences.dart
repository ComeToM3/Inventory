import 'package:flutter/foundation.dart';

import '../../core/database/inventory_database.dart';
import '../app_theme.dart';
import 'chromatic_harmony.dart';
import 'harmony_launch_cache.dart';

/// Local appearance preferences (Drift `app_preferences`).
///
/// User-tunable: harmony only (V4-UX-02). Legacy `presence` / `surface_clarity`
/// keys remain readable for backup compatibility but do not affect rendering.
class AppearancePreferences extends ChangeNotifier {
  /// [active] is false for a profile opened in the background: only the
  /// active profile's appearance is applied and mirrored to the launch cache.
  AppearancePreferences(
    this._database, {
    ChromaticHarmonyId? cachedHarmony,
    bool active = true,
  }) : _shown = active {
    if (cachedHarmony != null) {
      _harmony = cachedHarmony;
      _recompute();
    }
  }

  final InventoryDatabase _database;
  bool _shown;

  static const keyHarmony = 'appearance.harmony';
  static const keyPresence = 'appearance.presence';
  static const keyClarity = 'appearance.surface_clarity';

  ChromaticHarmonyId _harmony = AppearanceDefaults.harmony;
  ResolvedAppearanceColors _colors = ResolvedAppearanceColors.resolve(
    harmonyId: AppearanceDefaults.harmony,
  );
  var _loaded = false;

  ChromaticHarmonyId get harmony => _harmony;
  ResolvedAppearanceColors get colors => _colors;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final rows = await (_database.select(
      _database.appPreferences,
    )..where(
      (t) => t.key.isIn(const [keyHarmony, keyPresence, keyClarity]),
    )).get();
    final map = {for (final row in rows) row.key: row.value};
    _harmony = ChromaticHarmonyId.parse(
      map[keyHarmony] ?? AppearanceDefaults.harmony.storageValue,
    );
    // Legacy keys intentionally ignored for composition (kept in DB / backups).
    _recompute();
    _loaded = true;
    notifyListeners();
    if (_shown) await HarmonyLaunchCache.sync(_harmony);
  }

  /// Applies this profile's appearance and mirrors it to the launch cache.
  Future<void> makeActive() async {
    _shown = true;
    _recompute();
    notifyListeners();
    try {
      await HarmonyLaunchCache.sync(_harmony);
    } on Exception {
      // A mirror only: the next launch shows the default chrome briefly.
    }
  }

  void makeInactive() => _shown = false;

  Future<void> setHarmony(ChromaticHarmonyId value) async {
    if (_harmony == value) return;
    _harmony = value;
    _recompute();
    notifyListeners();
    await _persist(keyHarmony, value.storageValue);
    await HarmonyLaunchCache.sync(value);
  }

  void _recompute() {
    _colors = ResolvedAppearanceColors.resolve(harmonyId: _harmony);
    if (_shown) InventoryColors.applyAppearance(_colors);
  }

  Future<void> _persist(String key, String value) async {
    await _database
        .into(_database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(key: key, value: value),
        );
  }
}
