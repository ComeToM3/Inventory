package io.github.cometom3.inventory.reminders

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log

/**
 * Runtime screen / unlock observer (V4-RAP-04-C6).
 *
 * Registered only while attention is pending. No app-usage probing.
 * Context transitions never request a sensory alert.
 */
object ReminderContextWatch {
    private const val TAG = "ReminderContextWatch"

    @Volatile
    private var registered = false

    private val receiver =
        object : BroadcastReceiver() {
            override fun onReceive(
                context: Context?,
                intent: Intent?,
            ) {
                val app = context?.applicationContext ?: return
                val action = intent?.action ?: return
                if (!ReminderPresentationOrchestrator.hasAttentionMembership(app)) {
                    unregister(app)
                    return
                }
                when (action) {
                    Intent.ACTION_SCREEN_OFF -> {
                        ReminderOverlayBanner.hide(app)
                    }
                    Intent.ACTION_SCREEN_ON,
                    Intent.ACTION_USER_PRESENT,
                    -> {
                        ReminderPresentationOrchestrator.sync(
                            app,
                            PresentationTrigger.CONTEXT_CHANGE,
                            runtimeAction = action,
                        )
                    }
                }
            }
        }

    fun register(context: Context) {
        val app = context.applicationContext
        if (registered) return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                app.registerReceiver(
                    receiver,
                    ReminderContextSignals.screenTransitionFilter(),
                    Context.RECEIVER_NOT_EXPORTED,
                )
            } else {
                @Suppress("UnspecifiedRegisterReceiverFlag")
                app.registerReceiver(receiver, ReminderContextSignals.screenTransitionFilter())
            }
            registered = true
            Log.i(TAG, "registered")
        } catch (error: Exception) {
            Log.w(TAG, "register failed: ${error.message}")
        }
    }

    fun unregister(context: Context) {
        if (!registered) return
        try {
            context.applicationContext.unregisterReceiver(receiver)
        } catch (_: Exception) {
        }
        registered = false
        Log.i(TAG, "unregistered")
    }
}
