package io.github.cometom3.inventory.reminders

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process

/**
 * Privacy-bounded UsageStats probe (V4-RAP-04-C8).
 *
 * Retains only coarse screen / keyguard transitions.
 * Never copies package names, activity classes, or other-app identities.
 */
data class CoarseUsageTransition(
    val timestampMillis: Long,
    val kind: Kind,
) {
    enum class Kind {
        SCREEN_INTERACTIVE,
        SCREEN_NON_INTERACTIVE,
        KEYGUARD_SHOWN,
        KEYGUARD_HIDDEN,
    }
}

data class CoarseUsageProbeResult(
    val accessGranted: Boolean,
    val querySucceeded: Boolean,
    val transitions: List<CoarseUsageTransition>,
    val note: String,
)

object ReminderCoarseUsageProbe {
    fun hasUsageAccess(context: Context): Boolean {
        val appOps = context.getSystemService(AppOpsManager::class.java) ?: return false
        val mode =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                appOps.unsafeCheckOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            } else {
                @Suppress("DEPRECATION")
                appOps.checkOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            }
        return mode == AppOpsManager.MODE_ALLOWED ||
            (
                mode == AppOpsManager.MODE_DEFAULT &&
                    context.checkCallingOrSelfPermission(
                        "android.permission.PACKAGE_USAGE_STATS",
                    ) == PackageManager.PERMISSION_GRANTED
            )
    }

    fun queryCoarseTransitions(
        context: Context,
        lookbackMillis: Long = 15 * 60 * 1000L,
    ): CoarseUsageProbeResult {
        if (!hasUsageAccess(context)) {
            return CoarseUsageProbeResult(
                accessGranted = false,
                querySucceeded = false,
                transitions = emptyList(),
                note = "usage_access_not_granted",
            )
        }
        val usm =
            context.getSystemService(UsageStatsManager::class.java)
                ?: return CoarseUsageProbeResult(
                    accessGranted = true,
                    querySucceeded = false,
                    transitions = emptyList(),
                    note = "usage_stats_manager_unavailable",
                )
        val end = System.currentTimeMillis()
        val begin = end - lookbackMillis
        val events =
            usm.queryEvents(begin, end)
                ?: return CoarseUsageProbeResult(
                    accessGranted = true,
                    querySucceeded = false,
                    transitions = emptyList(),
                    note = "query_events_empty_or_locked",
                )
        val out = ArrayList<CoarseUsageTransition>()
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val kind =
                when (event.eventType) {
                    UsageEvents.Event.SCREEN_INTERACTIVE ->
                        CoarseUsageTransition.Kind.SCREEN_INTERACTIVE
                    UsageEvents.Event.SCREEN_NON_INTERACTIVE ->
                        CoarseUsageTransition.Kind.SCREEN_NON_INTERACTIVE
                    UsageEvents.Event.KEYGUARD_SHOWN ->
                        CoarseUsageTransition.Kind.KEYGUARD_SHOWN
                    UsageEvents.Event.KEYGUARD_HIDDEN ->
                        CoarseUsageTransition.Kind.KEYGUARD_HIDDEN
                    else -> continue
                }
            // Intentionally ignore getPackageName() / getClassName().
            out.add(CoarseUsageTransition(event.timeStamp, kind))
        }
        return CoarseUsageProbeResult(
            accessGranted = true,
            querySucceeded = true,
            transitions = out,
            note = "retained_${out.size}_coarse_transitions",
        )
    }
}
