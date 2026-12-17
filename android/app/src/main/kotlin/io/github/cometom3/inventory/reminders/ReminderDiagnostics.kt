package io.github.cometom3.inventory.reminders

import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.os.PowerManager
import android.provider.Settings

/**
 * Diagnostic snapshot for guided reminder settings (V4-RAP-04-C7).
 *
 * A favourable reading is never a guarantee of user perception.
 */
object ReminderDiagnostics {
    const val STATUS_AVAILABLE = "available"
    const val STATUS_LIMITED = "limited"
    const val STATUS_DISABLED = "disabled"
    const val STATUS_UNKNOWN = "unknown"

    fun snapshot(context: Context): Map<String, Any?> {
        val app = context.applicationContext
        val signals = ReminderContextSignals.snapshot(app)
        val caps = ReminderContextSignals.toCapabilities(signals)
        val nm = app.getSystemService(NotificationManager::class.java)
        val channel =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                nm?.getNotificationChannel(ReminderAlarmController.CHANNEL_ID)
            } else {
                null
            }

        val channelImportance = channel?.importance
        val channelHigh =
            channelImportance != null &&
                channelImportance >= NotificationManager.IMPORTANCE_HIGH
        val channelSound =
            when {
                channel == null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O -> false
                channel == null -> true
                else -> channel.sound != null
            }
        val channelVibration =
            when {
                channel == null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O -> false
                channel == null -> true
                else -> channel.shouldVibrate()
            }

        val batteryIgnored =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                app.getSystemService(PowerManager::class.java)
                    ?.isIgnoringBatteryOptimizations(app.packageName)
            } else {
                true
            }

        val notificationsStatus =
            when {
                !signals.notificationsEnabled -> STATUS_DISABLED
                else -> STATUS_AVAILABLE
            }
        val bannerStatus =
            when {
                !signals.notificationsEnabled -> STATUS_DISABLED
                channelImportance == NotificationManager.IMPORTANCE_NONE -> STATUS_DISABLED
                channelHigh -> STATUS_AVAILABLE
                channel != null -> STATUS_LIMITED
                else -> STATUS_UNKNOWN
            }
        val soundStatus =
            when {
                !signals.notificationsEnabled -> STATUS_DISABLED
                caps.dndSuppressing -> STATUS_LIMITED
                channelSound -> STATUS_AVAILABLE
                channel != null -> STATUS_DISABLED
                else -> STATUS_UNKNOWN
            }
        val vibrationStatus =
            when {
                !signals.notificationsEnabled -> STATUS_DISABLED
                caps.dndSuppressing -> STATUS_LIMITED
                channelVibration -> STATUS_AVAILABLE
                channel != null -> STATUS_DISABLED
                else -> STATUS_UNKNOWN
            }
        val lockscreenStatus = STATUS_UNKNOWN
        val overlayStatus =
            when {
                signals.canDrawOverlays -> STATUS_AVAILABLE
                else -> STATUS_DISABLED
            }
        // FSI is not used by Inventory reminders (C8) — report as unused, not as a goal.
        val fsiStatus = "unused"
        val canExact = ReminderExactAlarmScheduler.canScheduleExact(app)
        val exactStatus =
            when {
                canExact -> STATUS_AVAILABLE
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> STATUS_DISABLED
                else -> STATUS_AVAILABLE
            }
        val usageAccess = ReminderCoarseUsageProbe.hasUsageAccess(app)
        val usageStatus =
            when {
                usageAccess -> STATUS_AVAILABLE
                else -> STATUS_DISABLED
            }
        val backgroundStatus =
            when (batteryIgnored) {
                true -> STATUS_AVAILABLE
                false -> STATUS_LIMITED
                null -> STATUS_UNKNOWN
            }
        val dndStatus =
            when {
                caps.dndSuppressing -> STATUS_LIMITED
                else -> STATUS_AVAILABLE
            }

        val trialActive =
            ReminderScheduleStore(app).getByReminderId(
                ReminderAlarmController.TRIAL_REMINDER_ID,
            ) != null

        return mapOf(
            "notificationsEnabled" to signals.notificationsEnabled,
            "notificationsStatus" to notificationsStatus,
            "channelId" to ReminderAlarmController.CHANNEL_ID,
            "channelImportance" to (channelImportance ?: -1),
            "channelHigh" to channelHigh,
            "nativeBannerStatus" to bannerStatus,
            "channelSound" to channelSound,
            "soundStatus" to soundStatus,
            "channelVibration" to channelVibration,
            "vibrationStatus" to vibrationStatus,
            "lockscreenStatus" to lockscreenStatus,
            "canDrawOverlays" to signals.canDrawOverlays,
            "persistentBannerStatus" to overlayStatus,
            "canUseFullScreenIntent" to signals.canUseFullScreenIntent,
            "fullScreenAlertStatus" to fsiStatus,
            "fullScreenIntentUsedByInventory" to false,
            "canScheduleExactAlarms" to canExact,
            "exactAlarmStatus" to exactStatus,
            "lastScheduleUsedExact" to ReminderExactAlarmScheduler.lastScheduleUsedExact(app),
            "usageAccessGranted" to usageAccess,
            "contextualUsageStatus" to usageStatus,
            "batteryOptimizationIgnored" to (batteryIgnored ?: false),
            "backgroundStatus" to backgroundStatus,
            "dndSuppressing" to caps.dndSuppressing,
            "dndStatus" to dndStatus,
            "interruptionFilter" to signals.interruptionFilter,
            "phoneContext" to signals.phoneContext.name,
            "overlayShowing" to ReminderOverlayBanner.isShowing(),
            "attentionCount" to ReminderPresentationOrchestrator.attentionItems(app).size,
            "trialActive" to trialActive,
            "lastPlanReason" to ReminderPresentationOrchestrator.lastPlanReason,
            "lastOccasionNote" to ReminderPresentationOrchestrator.lastOccasionNote,
            "inventoryInForeground" to ReminderPresentationOrchestrator.inventoryInForeground,
            "perceptionNotGuaranteed" to true,
            "canRequestIgnoreBatteryOptimizations" to
                (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && batteryIgnored == false),
        )
    }

    fun openUsageAccessSettings(context: Context): Boolean =
        tryStart(
            context,
            android.content.Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS),
        )

    fun openAppNotificationSettings(context: Context): Boolean =
        tryStart(
            context,
            android.content.Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            },
        )

    fun openChannelSettings(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return openAppNotificationSettings(context)
        }
        return tryStart(
            context,
            android.content.Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
                putExtra(Settings.EXTRA_CHANNEL_ID, ReminderAlarmController.CHANNEL_ID)
            },
        )
    }

    fun openDndSettings(context: Context): Boolean =
        tryStart(
            context,
            android.content.Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS),
        ) ||
            tryStart(
                context,
                android.content.Intent("android.settings.ZEN_MODE_SETTINGS"),
            ) ||
            openAppNotificationSettings(context)

    fun openBatterySettings(context: Context): Boolean =
        tryStart(
            context,
            android.content.Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
        ) ||
            tryStart(
                context,
                android.content.Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = android.net.Uri.parse("package:${context.packageName}")
                },
            )

    private fun tryStart(
        context: Context,
        intent: android.content.Intent,
    ): Boolean =
        try {
            intent.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
}
