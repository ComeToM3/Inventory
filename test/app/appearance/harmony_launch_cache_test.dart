import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/appearance/harmony_chrome.dart';
import 'package:inventory/app/appearance/harmony_launch_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('sync writes harmony id and dominant matching chrome registry', () async {
    await HarmonyLaunchCache.sync(ChromaticHarmonyId.nocturne);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(HarmonyLaunchCache.keyHarmony), 'nocturne');
    expect(
      prefs.getInt(HarmonyLaunchCache.keyDominant),
      HarmonyChromePalettes.nocturne.dominant.toARGB32(),
    );
    expect(
      prefs.getInt(HarmonyLaunchCache.keyDominantDeep),
      HarmonyChromePalettes.nocturne.dominantDeep.toARGB32(),
    );
    expect(
      prefs.getInt(HarmonyLaunchCache.keyOnDominant),
      HarmonyChromePalettes.nocturne.onDominant.toARGB32(),
    );
    expect(
      prefs.getInt(HarmonyLaunchCache.keySelectionAccent),
      HarmonyChromePalettes.nocturne.selectionAccent.toARGB32(),
    );
  });

  test('loadHarmonyId reads synced value and falls back via parse', () async {
    await HarmonyLaunchCache.sync(ChromaticHarmonyId.velours);
    expect(await HarmonyLaunchCache.loadHarmonyId(), ChromaticHarmonyId.velours);

    SharedPreferences.setMockInitialValues({
      HarmonyLaunchCache.keyHarmony: 'unknown_harmony',
    });
    expect(await HarmonyLaunchCache.loadHarmonyId(), ChromaticHarmonyId.mineral);
  });

  test('all 21 dominants match mandated launch table', () {
    const expected = {
      ChromaticHarmonyId.jazz: 0xFF34364D,
      ChromaticHarmonyId.funk: 0xFF38492C,
      ChromaticHarmonyId.swing: 0xFF533B30,
      ChromaticHarmonyId.classique: 0xFF2C4C3B,
      ChromaticHarmonyId.mineral: 0xFF293E52,
      ChromaticHarmonyId.graphite: 0xFF30363A,
      ChromaticHarmonyId.pigmentsNaturels: 0xFF41463E,
      ChromaticHarmonyId.encreEtPapier: 0xFF292F36,
      ChromaticHarmonyId.titane: 0xFF343D49,
      ChromaticHarmonyId.porcelaine: 0xFF45515D,
      ChromaticHarmonyId.obsidienne: 0xFF242629,
      ChromaticHarmonyId.nocturne: 0xFF151D30,
      ChromaticHarmonyId.eclipse: 0xFF161719,
      ChromaticHarmonyId.midnightJazz: 0xFF241D30,
      ChromaticHarmonyId.foretNocturne: 0xFF14261F,
      ChromaticHarmonyId.ambre: 0xFF2A201A,
      ChromaticHarmonyId.rosePoudre: 0xFF805363,
      ChromaticHarmonyId.amethyste: 0xFF59436F,
      ChromaticHarmonyId.pivoine: 0xFF873D59,
      ChromaticHarmonyId.lavande: 0xFF626183,
      ChromaticHarmonyId.velours: 0xFF352332,
    };
    for (final entry in expected.entries) {
      expect(
        HarmonyLaunchCache.dominantOf(entry.key).toARGB32(),
        entry.value,
        reason: entry.key.storageValue,
      );
    }
  });
}
