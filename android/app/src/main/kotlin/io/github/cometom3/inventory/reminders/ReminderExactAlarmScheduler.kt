package io.github.cometom3.inventory.reminders

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.util.Log
import androidx.core.app.AlarmManagerCompat

/**
 * Exact-when-allowed alarm arming with automatic inexact fallback (V4-RAP-04-C8 / E).
 */
object ReminderExactAlarmScheduler {
    private const val TAG = "ReminderExactAlarm"
    private const val PREFS = "inventory_reminder_exact_alarm"
    private const val KEY_LAST_EXACT = "last_schedule_used_exact"

    fun canScheduleExact(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        val am = context.getSystemService(AlarmManager::class.java) ?: return false
        return try {
            am.canScheduleExactAlarms()
        } catch (_: Exception) {
            false
        }
    }

    /**
     * @return true if an exact alarm was armed, false if inexact fallback was used.
     */
    fun arm(
        context: Context,
        triggerAtEpochMillis: Long,
        pending: PendingIntent,
    ): Boolean {
        val app = context.applicationContext
        val am = app.getSystemService(AlarmManager::class.java) ?: return false
        val wantExact = canScheduleExact(app)
        if (wantExact) {
            try {
                AlarmManagerCompat.setExactAndAllowWhileIdle(
                    am,
                    AlarmManager.RTC_WAKEUP,
                    triggerAtEpochMillis,
                    pending,
                )
                remember(app, usedExact = true)
                return true
            } catch (error: SecurityException) {
                Log.w(TAG, "exact denied, falling back: ${error.message}")
            } catch (error: Exception) {
                Log.w(TAG, "exact failed, falling back: ${error.message}")
            }
        }
        AlarmManagerCompat.setAndAllowWhileIdle(
            am,
            AlarmManager.RTC_WAKEUP,
            triggerAtEpochMillis,
            pending,
        )
        remember(app, usedExact = false)
        return false
    }

    fun lastScheduleUsedExact(context: Context): Boolean =
        context.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_LAST_EXACT, false)

    fun openExactAlarmSettings(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return ReminderDiagnostics.openAppNotificationSettings(context)
        }
        return try {
            context.startActivity(
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                    data = Uri.parse("package:${context.packageName}")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                },
            )
            true
        } catch (_: Exception) {
            try {
                context.startActivity(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.parse("package:${context.packageName}")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    },
                )
                true
            } catch (_: Exception) {
                false
            }
        }
    }

    private fun remember(
        context: Context,
        usedExact: Boolean,
    ) {
        context
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putBoolean(KEY_LAST_EXACT, usedExact)
            .apply()
    }
}
