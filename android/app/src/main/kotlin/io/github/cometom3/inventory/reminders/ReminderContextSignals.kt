package io.github.cometom3.inventory.reminders

import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat

/** Instantaneous system probes — no other-app identity (V4-RAP-04-C6). */
data class InstantSignals(
    val interactive: Boolean,
    val keyguardLocked: Boolean,
    val phoneContext: PhoneContext,
    val notificationsEnabled: Boolean,
    val interruptionFilter: Int,
    val ringerMode: Int,
    val canUseFullScreenIntent: Boolean,
    val canDrawOverlays: Boolean,
)

object ReminderContextSignals {
    fun snapshot(context: Context): InstantSignals {
        val pm = context.getSystemService(PowerManager::class.java)
        val km = context.getSystemService(KeyguardManager::class.java)
        val nm = context.getSystemService(NotificationManager::class.java)
        val am = context.getSystemService(AudioManager::class.java)
        val interactive = pm?.isInteractive == true
        val locked = km?.isKeyguardLocked == true
        val fsi =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                nm?.canUseFullScreenIntent() == true
            } else {
                // Pre-14: FSI generally available without special grant.
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q
            }
        return InstantSignals(
            interactive = interactive,
            keyguardLocked = locked,
            phoneContext = ReminderAdaptivePresenter.inferContext(interactive, locked),
            notificationsEnabled = NotificationManagerCompat.from(context).areNotificationsEnabled(),
            interruptionFilter =
                nm?.currentInterruptionFilter ?: NotificationManager.INTERRUPTION_FILTER_ALL,
            ringerMode = am?.ringerMode ?: AudioManager.RINGER_MODE_NORMAL,
            canUseFullScreenIntent = fsi,
            canDrawOverlays = Settings.canDrawOverlays(context),
        )
    }

    fun toCapabilities(
        signals: InstantSignals,
        channelHigh: Boolean = true,
        lockscreenLikely: Boolean = true,
    ): ReminderCapabilities =
        ReminderCapabilities(
            notificationsEnabled = signals.notificationsEnabled,
            channelHigh = channelHigh,
            lockscreenNotificationsLikely = lockscreenLikely,
            canUseFullScreenIntent = signals.canUseFullScreenIntent,
            canDrawOverlays = signals.canDrawOverlays,
            dndSuppressing =
                signals.interruptionFilter == NotificationManager.INTERRUPTION_FILTER_NONE ||
                    signals.interruptionFilter == NotificationManager.INTERRUPTION_FILTER_ALARMS,
        )

    /** Runtime-only — delivery requires a live process (Android 8+). */
    fun screenTransitionFilter(): IntentFilter =
        IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_USER_PRESENT)
        }
}
