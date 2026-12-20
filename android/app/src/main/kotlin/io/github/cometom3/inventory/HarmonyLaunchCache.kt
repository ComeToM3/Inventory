package io.github.cometom3.inventory

import android.content.Context
import android.graphics.Color
import androidx.annotation.DrawableRes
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
    private const val KEY_DOMINANT_DEEP = "flutter.appearance.harmony_dominant_deep"
    private const val KEY_CARD = "flutter.appearance.harmony_card"
    private const val KEY_OUTLINE = "flutter.appearance.harmony_outline"
    private const val KEY_BODY_TEXT = "flutter.appearance.harmony_body_text"
    private const val KEY_MUTED_TEXT = "flutter.appearance.harmony_muted_text"
    private const val KEY_ON_DOMINANT = "flutter.appearance.harmony_on_dominant"
    private const val KEY_SELECTION_ACCENT = "flutter.appearance.harmony_selection_accent"
    private const val KEY_CHIP_FILL = "flutter.appearance.harmony_chip_fill"
    private const val KEY_IS_DARK = "flutter.appearance.harmony_is_dark"

    /** Minéral dominant — AppearanceDefaults fallback. */
    const val DEFAULT_DOMINANT: Int = 0xFF293E52.toInt()
    const val DEFAULT_DOMINANT_DEEP: Int = 0xFF1E2E3D.toInt()
    private const val DEFAULT_CARD: Int = 0xFFFAFBFD.toInt()
    private const val DEFAULT_OUTLINE: Int = 0xFFD4DCE4.toInt()
    private const val DEFAULT_BODY_TEXT: Int = 0xFF1E293B.toInt()
    private const val DEFAULT_MUTED_TEXT: Int = 0xFF5D6B7A.toInt()
    private const val DEFAULT_ON_DOMINANT: Int = 0xFFFFFFFF.toInt()
    private const val DEFAULT_SELECTION_ACCENT: Int = 0xFF6394B8.toInt()
    private const val DEFAULT_CHIP_FILL: Int = 0xFFEBF0F5.toInt()

    data class NativeChrome(
        val dominant: Int,
        val card: Int,
        val outline: Int,
        val bodyText: Int,
        val mutedText: Int,
        val onDominant: Int,
        val selectionAccent: Int,
        val chipFill: Int,
        val isDark: Boolean,
    ) {
        val actionForeground: Int
            get() = if (isDark) selectionAccent else dominant
    }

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

    private val launchBackgrounds: Map<String, Int> =
        mapOf(
            "jazz" to R.drawable.launch_background_jazz,
            "funk" to R.drawable.launch_background_funk,
            "swing" to R.drawable.launch_background_swing,
            "classique" to R.drawable.launch_background_classique,
            "mineral" to R.drawable.launch_background_mineral,
            "graphite" to R.drawable.launch_background_graphite,
            "pigments_naturels" to R.drawable.launch_background_pigments_naturels,
            "encre_et_papier" to R.drawable.launch_background_encre_et_papier,
            "titane" to R.drawable.launch_background_titane,
            "porcelaine" to R.drawable.launch_background_porcelaine,
            "obsidienne" to R.drawable.launch_background_obsidienne,
            "nocturne" to R.drawable.launch_background_nocturne,
            "eclipse" to R.drawable.launch_background_eclipse,
            "midnight_jazz" to R.drawable.launch_background_midnight_jazz,
            "foret_nocturne" to R.drawable.launch_background_foret_nocturne,
            "ambre" to R.drawable.launch_background_ambre,
            "rose_poudre" to R.drawable.launch_background_rose_poudre,
            "amethyste" to R.drawable.launch_background_amethyste,
            "pivoine" to R.drawable.launch_background_pivoine,
            "lavande" to R.drawable.launch_background_lavande,
            "velours" to R.drawable.launch_background_velours,
        )

    fun dominantColor(context: Context): Int = readColor(context, KEY_DOMINANT, DEFAULT_DOMINANT)

    fun dominantDeepColor(context: Context): Int =
        readColor(context, KEY_DOMINANT_DEEP, DEFAULT_DOMINANT_DEEP)

    fun chrome(context: Context): NativeChrome {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return NativeChrome(
            dominant = readColor(prefs, KEY_DOMINANT, DEFAULT_DOMINANT),
            card = readColor(prefs, KEY_CARD, DEFAULT_CARD),
            outline = readColor(prefs, KEY_OUTLINE, DEFAULT_OUTLINE),
            bodyText = readColor(prefs, KEY_BODY_TEXT, DEFAULT_BODY_TEXT),
            mutedText = readColor(prefs, KEY_MUTED_TEXT, DEFAULT_MUTED_TEXT),
            onDominant = readColor(prefs, KEY_ON_DOMINANT, DEFAULT_ON_DOMINANT),
            selectionAccent = readColor(prefs, KEY_SELECTION_ACCENT, DEFAULT_SELECTION_ACCENT),
            chipFill = readColor(prefs, KEY_CHIP_FILL, DEFAULT_CHIP_FILL),
            isDark = prefs.getBoolean(KEY_IS_DARK, false),
        )
    }

    private fun readColor(context: Context, key: String, fallback: Int): Int {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return readColor(prefs, key, fallback)
    }

    private fun readColor(
        prefs: android.content.SharedPreferences,
        key: String,
        fallback: Int,
    ): Int {
        if (!prefs.contains(key)) return fallback
        val raw = prefs.all[key]
        val parsed =
            when (raw) {
                is Long -> raw.toInt()
                is Int -> raw
                is String -> raw.toLongOrNull()?.toInt() ?: fallback
                else -> fallback
            }
        return if (isValidArgb(parsed)) parsed else fallback
    }

    fun harmonyId(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return prefs.getString(KEY_HARMONY, "mineral") ?: "mineral"
    }

    @StyleRes
    fun launchThemeRes(context: Context): Int {
        return launchThemes[harmonyId(context)] ?: R.style.LaunchTheme_mineral
    }

    @DrawableRes
    fun launchBackgroundRes(context: Context): Int {
        return launchBackgrounds[harmonyId(context)]
            ?: R.drawable.launch_background_mineral
    }

    fun isValidArgb(color: Int): Boolean = Color.alpha(color) >= 0x80
}
