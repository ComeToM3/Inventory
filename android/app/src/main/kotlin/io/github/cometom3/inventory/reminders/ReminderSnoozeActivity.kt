package io.github.cometom3.inventory.reminders

import android.app.Activity
import android.os.Bundle
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.time.LocalDateTime

/**
 * Lightweight same-day snooze picker launched from the notification action
 * « Reporter » (V4-RAP-04-C4). Does not open the Action fiche.
 */
class ReminderSnoozeActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val reminderId = intent.getStringExtra(ReminderActionReceiver.EXTRA_REMINDER_ID)
        if (reminderId.isNullOrBlank()) {
            finish()
            return
        }
        val occurrence =
            intent.getLongExtra(ReminderActionReceiver.EXTRA_OCCURRENCE_EPOCH, -1L)
                .takeIf { it > 0L }

        val root =
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(48, 48, 48, 48)
            }
        root.addView(
            TextView(this).apply {
                text = getString(io.github.cometom3.inventory.R.string.reminder_snooze_title)
                textSize = 18f
                setPadding(0, 0, 0, 24)
            },
        )

        val now = LocalDateTime.now()
        var offered = 0
        for (minutes in ReminderPolicyClock.snoozePresetMinutes) {
            if (!ReminderPolicyClock.isSnoozeMinutesAllowed(now, minutes)) continue
            offered += 1
            root.addView(
                Button(this).apply {
                    text = getString(
                        io.github.cometom3.inventory.R.string.reminder_snooze_minutes,
                        minutes,
                    )
                    setOnClickListener {
                        ReminderInterventionHandler.handleSnooze(
                            this@ReminderSnoozeActivity,
                            reminderId,
                            minutes,
                            occurrence,
                        )
                        finish()
                    }
                },
            )
        }
        if (offered == 0) {
            root.addView(
                TextView(this).apply {
                    text = getString(io.github.cometom3.inventory.R.string.reminder_snooze_too_late)
                    setPadding(0, 16, 0, 16)
                },
            )
        }
        root.addView(
            Button(this).apply {
                text = getString(android.R.string.cancel)
                setOnClickListener { finish() }
            },
        )
        setContentView(root)
    }
}
