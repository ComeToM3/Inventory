package io.github.cometom3.inventory

import android.content.Context
import android.graphics.Color
import androidx.annotation.StyleRes

/**
 * Mirror of Drift `appearance.harmony` for native launch chrome (V4-UX-03-C4).
 *
 * Flutter [shared_preferences] writes `FlutterSharedPreferences` with `flutter.`
 * key prefixes. This is not an independent preference — only a launch-time
 * projection of the user harmony dominant / LaunchTheme.
 */
object HarmonyLaunchCache {
    private const val PREFS = "FlutterSharedPreferences"
    private const val KEY_HARMONY = "flutter.appearance.harmony"
    private const val KEY_DOMINANT = "flutter.appearance.harmony_dominant"

    /** Minéral dominant — AppearanceDefaults fallback. */
    const val DEFAULT_DOMINANT: Int = 0xFF293E52.toInt()

    private val launchThemes: Map<String, Int> =
        mapOf(
            "jazz" to R.style.LaunchTheme_jazz,
            "funk" to R.style.LaunchTheme_funk,
            "swing" to R.style.LaunchTheme_swing,
            "classique" to R.style.LaunchTheme_classique,
            "mineral" to R.style.LaunchTheme_mineral,
            "graphite" to R.style.LaunchTheme_graphite,
            "pigments_naturels" to R.style.LaunchTheme_pigments_naturels,
            "encre_et_papier" to R.style.LaunchTheme_encre_et_papier,
            "titane" to R.style.LaunchTheme_titane,
            "porcelaine" to R.style.LaunchTheme_porcelaine,
            "obsidienne" to R.style.LaunchTheme_obsidienne,
            "nocturne" to R.style.LaunchTheme_nocturne,
            "eclipse" to R.style.LaunchTheme_eclipse,
            "midnight_jazz" to R.style.LaunchTheme_midnight_jazz,
            "foret_nocturne" to R.style.LaunchTheme_foret_nocturne,
            "ambre" to R.style.LaunchTheme_ambre,
            "rose_poudre" to R.style.LaunchTheme_rose_poudre,
            "amethyste" to R.style.LaunchTheme_amethyste,
            "pivoine" to R.style.LaunchTheme_pivoine,
            "lavande" to R.style.LaunchTheme_lavande,
            "velours" to R.style.LaunchTheme_velours,
        )

    fun dominantColor(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!prefs.contains(KEY_DOMINANT)) {
            return DEFAULT_DOMINANT
        }
        val raw = prefs.all[KEY_DOMINANT]
        return when (raw) {
            is Long -> raw.toInt()
            is Int -> raw
            is String -> raw.toLongOrNull()?.toInt() ?: DEFAULT_DOMINANT
            else -> DEFAULT_DOMINANT
        }
    }

    fun harmonyId(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return prefs.getString(KEY_HARMONY, "mineral") ?: "mineral"
    }

    @StyleRes
    fun launchThemeRes(context: Context): Int {
        return launchThemes[harmonyId(context)] ?: R.style.LaunchTheme_mineral
    }

    fun isValidArgb(color: Int): Boolean = Color.alpha(color) >= 0x80
}
