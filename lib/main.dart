import 'package:flutter/widgets.dart';

import 'app/appearance/harmony_launch_cache.dart';
import 'app/inventory_app.dart';
import 'core/database/inventory_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Mirror of Drift harmony — available before SQLite finishes (V4-UX-03-C4).
  final cachedHarmony = await HarmonyLaunchCache.loadHarmonyId();
  runApp(
    InventoryApp(
      database: InventoryDatabase(),
      initialHarmony: cachedHarmony,
    ),
  );
}
