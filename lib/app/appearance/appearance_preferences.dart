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
  AppearancePreferences(
    this._database, {
    ChromaticHarmonyId? cachedHarmony,
  }) {
    if (cachedHarmony != null) {
      _harmony = cachedHarmony;
      _recompute();
    }
  }

  final InventoryDatabase _database;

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
    await HarmonyLaunchCache.sync(_harmony);
  }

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
    InventoryColors.applyChrome(_colors.chrome);
  }

  Future<void> _persist(String key, String value) async {
    await _database
        .into(_database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(key: key, value: value),
        );
  }
}
