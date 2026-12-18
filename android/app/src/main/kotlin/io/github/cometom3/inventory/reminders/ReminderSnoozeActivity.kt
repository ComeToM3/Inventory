package io.github.cometom3.inventory.reminders

import android.app.Activity
import android.content.res.ColorStateList
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import io.github.cometom3.inventory.HarmonyLaunchCache
import java.time.LocalDateTime

/**
 * Lightweight same-day snooze picker launched from the notification action
 * « Reporter » (V4-RAP-04-C4). Does not open the Action fiche.
 *
 * Uses [HarmonyLaunchCache.chrome] so the dialog matches Inventory's active
 * chromatic harmony (light or dark), dialog shape (12dp radius + outline) and
 * button metrics (48dp touch height).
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

        val chrome = HarmonyLaunchCache.chrome(this)
        val density = resources.displayMetrics.density
        fun dp(value: Int): Int = (value * density).toInt()

        val cardBackground =
            GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 12f * density
                setColor(chrome.card)
                setStroke(dp(1), chrome.outline)
            }

        val root =
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                background = cardBackground
                setPadding(dp(20), dp(20), dp(20), dp(14))
                minimumWidth = dp(280)
            }

        root.addView(
            TextView(this).apply {
                text = getString(io.github.cometom3.inventory.R.string.reminder_snooze_title)
                setTextColor(chrome.bodyText)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 18f)
                typeface = Typeface.DEFAULT_BOLD
                setPadding(0, 0, 0, dp(14))
            },
        )

        val now = LocalDateTime.now()
        var offered = 0
        for (minutes in ReminderPolicyClock.snoozePresetMinutes) {
            if (!ReminderPolicyClock.isSnoozeMinutesAllowed(now, minutes)) continue
            offered += 1
            val optionBg =
                GradientDrawable().apply {
                    shape = GradientDrawable.RECTANGLE
                    cornerRadius = 12f * density
                    setColor(chrome.chipFill)
                    setStroke(dp(1), chrome.outline)
                }
            val rippleColor =
                ColorStateList.valueOf((chrome.selectionAccent and 0x00FFFFFF) or 0x33000000)
            val button =
                Button(this).apply {
                    text = getString(
                        io.github.cometom3.inventory.R.string.reminder_snooze_minutes,
                        minutes,
                    )
                    isAllCaps = false
                    setTextColor(chrome.bodyText)
                    setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
                    typeface = Typeface.DEFAULT_BOLD
                    background = RippleDrawable(rippleColor, optionBg, null)
                    stateListAnimator = null
                    minHeight = dp(48)
                    minimumHeight = dp(48)
                    setPadding(dp(16), dp(10), dp(16), dp(10))
                    setOnClickListener {
                        ReminderInterventionHandler.handleSnooze(
                            this@ReminderSnoozeActivity,
                            reminderId,
                            minutes,
                            occurrence,
                        )
                        finish()
                    }
                }
            val lp =
                LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT,
                ).apply {
                    bottomMargin = dp(8)
                }
            root.addView(button, lp)
        }

        if (offered == 0) {
            root.addView(
                TextView(this).apply {
                    text = getString(io.github.cometom3.inventory.R.string.reminder_snooze_too_late)
                    setTextColor(chrome.mutedText)
                    setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
                    setPadding(0, dp(8), 0, dp(12))
                },
            )
        }

        val cancelRipple =
            ColorStateList.valueOf((chrome.actionForeground and 0x00FFFFFF) or 0x22000000)
        val cancelMask =
            GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 12f * density
                setColor(0xFFFFFFFF.toInt())
            }
        val cancelButton =
            Button(this).apply {
                text = getString(android.R.string.cancel)
                isAllCaps = false
                setTextColor(chrome.actionForeground)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
                typeface = Typeface.DEFAULT_BOLD
                background = RippleDrawable(cancelRipple, null, cancelMask)
                stateListAnimator = null
                minHeight = dp(44)
                minimumHeight = dp(44)
                gravity = Gravity.CENTER
                setPadding(dp(16), dp(8), dp(16), dp(8))
                setOnClickListener { finish() }
            }
        val cancelLp =
            LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
            ).apply {
                gravity = Gravity.END
                topMargin = dp(4)
            }
        root.addView(cancelButton, cancelLp)

        setContentView(root)
    }
}
