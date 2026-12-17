package io.github.cometom3.inventory.reminders

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.time.LocalDateTime
import java.time.ZoneId

class ReminderMethodChannel(
    messenger: BinaryMessenger,
    private val activityProvider: () -> Activity?,
) {
    private val channel = MethodChannel(messenger, CHANNEL_NAME)

    fun register() {
        channel.setMethodCallHandler { call, result ->
            val activity = activityProvider()
            val context = activity?.applicationContext
            if (context == null) {
                result.error("NO_CONTEXT", "Activity unavailable.", null)
                return@setMethodCallHandler
            }
            val controller = ReminderAlarmController(context)
            when (call.method) {
                "ensureChannel" -> {
                    controller.ensureChannel()
                    result.success(null)
                }

                "requestPermission" -> {
                    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                        result.success(true)
                        return@setMethodCallHandler
                    }
                    val act = activity
                    if (act == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val granted =
                        ContextCompat.checkSelfPermission(
                            act,
                            android.Manifest.permission.POST_NOTIFICATIONS,
                        ) == PackageManager.PERMISSION_GRANTED
                    if (granted) {
                        result.success(true)
                        return@setMethodCallHandler
                    }
                    ActivityCompat.requestPermissions(
                        act,
                        arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                        REQUEST_POST_NOTIFICATIONS,
                    )
                    // Permission dialog is async; caller may re-check later.
                    result.success(false)
                }

                "upsert" -> {
                    @Suppress("UNCHECKED_CAST")
                    val args = call.arguments as? Map<String, Any?>
                    if (args == null) {
                        result.error("INVALID", "Map arguments required.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val presentSilently = args["presentSilently"] as? Boolean ?: false
                        controller.upsertAndSchedule(
                            parseEntry(args),
                            presentSilently = presentSilently,
                        )
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("UPSERT_FAILED", error.message, null)
                    }
                }

                "presentSilently" -> {
                    @Suppress("UNCHECKED_CAST")
                    val args = call.arguments as? Map<String, Any?>
                    if (args == null) {
                        result.error("INVALID", "Map arguments required.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        controller.presentSilently(parseEntry(args))
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("PRESENT_FAILED", error.message, null)
                    }
                }

                "cancel" -> {
                    val reminderId = call.argument<String>("reminderId")
                    if (reminderId.isNullOrBlank()) {
                        result.error("INVALID", "reminderId required.", null)
                        return@setMethodCallHandler
                    }
                    controller.cancelReminder(reminderId)
                    result.success(null)
                }

                "cancelAll" -> {
                    controller.cancelAll()
                    result.success(null)
                }

                "rescheduleAll" -> {
                    controller.rescheduleAllFromStore()
                    result.success(null)
                }

                "startAcceleratedDemo" -> {
                    val periodMillis =
                        (call.argument<Number>("periodMillis")?.toLong() ?: 20_000L)
                            .coerceAtLeast(5_000L)
                    val delayMillis =
                        (call.argument<Number>("initialDelayMillis")?.toLong() ?: periodMillis)
                            .coerceAtLeast(3_000L)
                    val zone = ZoneId.systemDefault()
                    val nowEpoch = ReminderPolicyClock.toEpochMillis(LocalDateTime.now(zone), zone)
                    val entry =
                        ReminderScheduleEntry(
                            reminderId = ReminderAlarmController.DEMO_REMINDER_ID,
                            notificationId = ReminderAlarmController.DEMO_NOTIFICATION_ID,
                            title = "Inventory (démonstration)",
                            body =
                                "Récurrence accélérée — même mécanisme que les rappels métier " +
                                    "(pas une durée calendaire réelle).",
                            payload = "dev_recurrence_demo=1",
                            channelId = ReminderAlarmController.CHANNEL_ID,
                            firstDueEpochMillis = nowEpoch + delayMillis,
                            intervalDays = 1,
                            morningHour = ReminderPolicyClock.DEFAULT_MORNING_HOUR,
                            morningMinute = ReminderPolicyClock.DEFAULT_MORNING_MINUTE,
                            snoozeUntilEpochMillis = null,
                            nextFireEpochMillis = nowEpoch + delayMillis,
                            periodMillis = periodMillis,
                            tag = "dev-recurrence-demo",
                        )
                    controller.upsertAndSchedule(entry)
                    result.success(
                        mapOf(
                            "notificationId" to entry.notificationId,
                            "periodMillis" to periodMillis,
                            "nextFireEpochMillis" to entry.nextFireEpochMillis,
                        ),
                    )
                }

                "cancelAcceleratedDemo" -> {
                    controller.cancelReminder(ReminderAlarmController.DEMO_REMINDER_ID)
                    result.success(null)
                }

                "listScheduled" -> {
                    val store = ReminderScheduleStore(context)
                    result.success(
                        store.list().map { entry ->
                            mapOf(
                                "reminderId" to entry.reminderId,
                                "notificationId" to entry.notificationId,
                                "nextFireEpochMillis" to entry.nextFireEpochMillis,
                                "intervalDays" to entry.intervalDays,
                                "periodMillis" to entry.periodMillis,
                            )
                        },
                    )
                }

                "drainPendingInterventions" -> {
                    val drained = ReminderPendingInterventions(context).drain()
                    result.success(
                        drained.map { entry ->
                            mapOf(
                                "kind" to entry.kind,
                                "reminderId" to entry.reminderId,
                                "occurrenceEpochMillis" to entry.occurrenceEpochMillis,
                                "snoozeMinutes" to entry.snoozeMinutes,
                                "snoozeUntilEpochMillis" to entry.snoozeUntilEpochMillis,
                                "sqliteApplied" to entry.sqliteApplied,
                                "createdAtEpochMillis" to entry.createdAtEpochMillis,
                            )
                        },
                    )
                }

                // V4-RAP-04-C5: read-only snapshot for later contextual presentation.
                "listActiveAttentionPresentations" -> {
                    result.success(
                        controller.listActiveAttentionPresentations().map { child ->
                            mapOf(
                                "reminderId" to child.reminderId,
                                "notificationId" to child.notificationId,
                                "tag" to child.tag,
                                "title" to child.title,
                                "body" to child.body,
                                "attentionOccurrenceEpochMillis" to
                                    child.attentionOccurrenceEpochMillis,
                                "groupKey" to ReminderAttentionGroup.GROUP_KEY,
                            )
                        },
                    )
                }

                "refreshAttentionGroupSummary" -> {
                    controller.refreshAttentionGroupSummary()
                    result.success(null)
                }

                "getPresentationCapabilities" -> {
                    ReminderAlarmController(context).ensureChannel()
                    result.success(ReminderDiagnostics.snapshot(context))
                }

                "openOverlaySettings" -> {
                    val act = activity
                    if (act == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        act.startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:${act.packageName}"),
                            ),
                        )
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }

                "openFullScreenIntentSettings" -> {
                    val act = activity
                    if (act == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            act.startActivity(
                                Intent(
                                    Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,
                                    Uri.parse("package:${act.packageName}"),
                                ),
                            )
                        } else {
                            result.success(ReminderDiagnostics.openAppNotificationSettings(act))
                            return@setMethodCallHandler
                        }
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }

                "openNotificationSettings" -> {
                    val act = activity ?: context
                    result.success(ReminderDiagnostics.openAppNotificationSettings(act))
                }

                "openChannelSettings" -> {
                    val act = activity ?: context
                    ReminderAlarmController(context).ensureChannel()
                    result.success(ReminderDiagnostics.openChannelSettings(act))
                }

                "openDndSettings" -> {
                    val act = activity ?: context
                    result.success(ReminderDiagnostics.openDndSettings(act))
                }

                "openBatterySettings" -> {
                    val act = activity ?: context
                    result.success(ReminderDiagnostics.openBatterySettings(act))
                }

                "startPresentationTrial" -> {
                    try {
                        ReminderAlarmController(context).ensureChannel()
                        result.success(ReminderAlarmController(context).startPresentationTrial())
                    } catch (error: Exception) {
                        result.error("TRIAL_FAILED", error.message, null)
                    }
                }

                "startDeferredPresentationTrial" -> {
                    try {
                        val delay =
                            (call.argument<Number>("delaySeconds")?.toInt() ?: 75)
                        ReminderAlarmController(context).ensureChannel()
                        result.success(
                            ReminderAlarmController(context)
                                .startDeferredPresentationTrial(delay),
                        )
                    } catch (error: Exception) {
                        result.error("TRIAL_FAILED", error.message, null)
                    }
                }

                "cancelPresentationTrial" -> {
                    ReminderAlarmController(context).cancelPresentationTrial()
                    result.success(null)
                }

                "openExactAlarmSettings" -> {
                    val act = activity ?: context
                    result.success(ReminderExactAlarmScheduler.openExactAlarmSettings(act))
                }

                "openUsageAccessSettings" -> {
                    val act = activity ?: context
                    result.success(ReminderDiagnostics.openUsageAccessSettings(act))
                }

                "syncPresentationSurfaces" -> {
                    ReminderPresentationOrchestrator.sync(
                        context,
                        PresentationTrigger.CONTEXT_CHANGE,
                        runtimeAction = "flutter_request",
                    )
                    result.success(ReminderPresentationOrchestrator.lastPlanReason)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun parseEntry(args: Map<String, Any?>): ReminderScheduleEntry {
        fun longArg(key: String): Long =
            (args[key] as? Number)?.toLong()
                ?: error("$key required")

        fun intArg(key: String, default: Int? = null): Int =
            (args[key] as? Number)?.toInt()
                ?: default
                ?: error("$key required")

        val snooze = args["snoozeUntilEpochMillis"] as? Number
        val period = args["periodMillis"] as? Number
        return ReminderScheduleEntry(
            reminderId = args["reminderId"] as? String ?: error("reminderId required"),
            notificationId = intArg("notificationId"),
            title = args["title"] as? String ?: "Inventory",
            body = args["body"] as? String ?: "Un rappel demande votre attention.",
            payload = args["payload"] as? String ?: "",
            channelId = args["channelId"] as? String ?: ReminderAlarmController.CHANNEL_ID,
            firstDueEpochMillis = longArg("firstDueEpochMillis"),
            intervalDays = intArg("intervalDays"),
            morningHour =
                intArg("morningHour", ReminderPolicyClock.DEFAULT_MORNING_HOUR),
            morningMinute =
                intArg("morningMinute", ReminderPolicyClock.DEFAULT_MORNING_MINUTE),
            snoozeUntilEpochMillis = snooze?.toLong(),
            nextFireEpochMillis = longArg("nextFireEpochMillis"),
            periodMillis = period?.toLong(),
            tag = args["tag"] as? String,
        )
    }

    companion object {
        const val CHANNEL_NAME = "io.github.cometom3.inventory/reminders"
        private const val REQUEST_POST_NOTIFICATIONS = 41701
    }
}
