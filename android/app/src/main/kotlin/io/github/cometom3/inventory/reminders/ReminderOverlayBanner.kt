package io.github.cometom3.inventory.reminders

import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import io.github.cometom3.inventory.HarmonyLaunchCache

/**
 * Persistent top-of-screen attention banner (V4-RAP-04-C6).
 *
 * TYPE_APPLICATION_OVERLAY when [Settings.canDrawOverlays] — one surface for
 * the whole attention set. Not shown while Inventory is in the foreground.
 */
object ReminderOverlayBanner {
    @Volatile
    private var attachedView: View? = null

    fun isShowing(): Boolean = attachedView != null

    fun show(
        context: Context,
        items: List<AttentionItem>,
    ): String {
        val app = context.applicationContext
        if (items.isEmpty()) {
            hide(app)
            return "overlay_cleared_empty"
        }
        if (!Settings.canDrawOverlays(app)) {
            hide(app)
            return "overlay_skipped_no_permission"
        }

        val wm = app.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        hide(app)

        val chrome = HarmonyLaunchCache.chrome(app)
        val density = app.resources.displayMetrics.density
        fun dp(value: Int): Int = (value * density).toInt()

        val panelBg =
            GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = 12f * density
                setColor(chrome.card)
                setStroke(dp(1), chrome.outline)
            }
        val panel =
            LinearLayout(app).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(dp(16), dp(14), dp(16), dp(12))
                background = panelBg
                elevation = 8f * density
            }
        panel.addView(
            TextView(app).apply {
                text =
                    app.getString(
                        io.github.cometom3.inventory.R.string.reminder_overlay_title,
                        items.size,
                    )
                setTextColor(chrome.bodyText)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
                typeface = Typeface.DEFAULT_BOLD
            },
        )

        for (item in items) {
            val row =
                LinearLayout(app).apply {
                    orientation = LinearLayout.VERTICAL
                    setPadding(0, dp(10), 0, dp(4))
                }
            row.addView(
                TextView(app).apply {
                    text = item.title
                    setTextColor(chrome.bodyText)
                    setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
                },
            )
            if (item.body.isNotBlank()) {
                row.addView(
                    TextView(app).apply {
                        text = item.body
                        setTextColor(chrome.mutedText)
                        setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
                        setPadding(0, dp(2), 0, dp(6))
                    },
                )
            }
            val actions =
                LinearLayout(app).apply {
                    orientation = LinearLayout.HORIZONTAL
                }
            actions.addView(
                actionButton(
                    app,
                    app.getString(io.github.cometom3.inventory.R.string.reminder_action_consult),
                    item,
                    ReminderActionReceiver.ACTION_CONSULT,
                    chrome,
                    density,
                ),
            )
            actions.addView(
                actionButton(
                    app,
                    app.getString(io.github.cometom3.inventory.R.string.reminder_action_snooze),
                    item,
                    ReminderActionReceiver.ACTION_SNOOZE_MENU,
                    chrome,
                    density,
                ),
            )
            actions.addView(
                actionButton(
                    app,
                    app.getString(io.github.cometom3.inventory.R.string.reminder_action_seen),
                    item,
                    ReminderActionReceiver.ACTION_VU,
                    chrome,
                    density,
                ),
            )
            row.addView(actions)
            panel.addView(row)
        }

        val maxBannerHeight =
            (app.resources.displayMetrics.heightPixels * 0.45).toInt().coerceAtMost(dp(420))
        val scroll = ScrollView(app).apply { addView(panel) }

        val type =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            }
        val params =
            WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                maxBannerHeight,
                type,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
                PixelFormat.TRANSLUCENT,
            ).apply {
                gravity = Gravity.TOP
                y = dp(28)
            }

        return try {
            wm.addView(scroll, params)
            attachedView = scroll
            "overlay_shown n=${items.size}"
        } catch (error: Exception) {
            attachedView = null
            "overlay_error ${error.javaClass.simpleName}"
        }
    }

    fun hide(context: Context) {
        val app = context.applicationContext
        val view = attachedView ?: return
        try {
            val wm = app.getSystemService(Context.WINDOW_SERVICE) as WindowManager
            wm.removeView(view)
        } catch (_: Exception) {
        }
        attachedView = null
    }

    private fun actionButton(
        context: Context,
        label: String,
        item: AttentionItem,
        action: String,
        chrome: HarmonyLaunchCache.NativeChrome,
        density: Float,
    ): Button =
        Button(context).apply {
            val dp = { v: Int -> (v * density).toInt() }
            text = label
            textSize = 12f
            isAllCaps = false
            setTextColor(chrome.bodyText)
            val bg =
                GradientDrawable().apply {
                    shape = GradientDrawable.RECTANGLE
                    cornerRadius = 10f * density
                    setColor(chrome.chipFill)
                    setStroke(dp(1), chrome.outline)
                }
            val ripple =
                ColorStateList.valueOf((chrome.selectionAccent and 0x00FFFFFF) or 0x33000000)
            background = RippleDrawable(ripple, bg, null)
            stateListAnimator = null
            setPadding(dp(10), dp(6), dp(10), dp(6))
            layoutParams =
                LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                ).apply {
                    marginEnd = dp(8)
                }
            setOnClickListener {
                when (action) {
                    ReminderActionReceiver.ACTION_SNOOZE_MENU -> {
                        context.startActivity(
                            Intent(context, ReminderSnoozeActivity::class.java).apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK
                                putExtra(ReminderActionReceiver.EXTRA_REMINDER_ID, item.reminderId)
                                item.attentionOccurrenceEpochMillis?.let {
                                    putExtra(ReminderActionReceiver.EXTRA_OCCURRENCE_EPOCH, it)
                                }
                            },
                        )
                    }
                    ReminderActionReceiver.ACTION_VU -> {
                        ReminderInterventionHandler.handleVu(
                            context,
                            item.reminderId,
                            item.attentionOccurrenceEpochMillis,
                        )
                    }
                    ReminderActionReceiver.ACTION_CONSULT -> {
                        ReminderInterventionHandler.handleConsult(
                            context,
                            item.reminderId,
                            item.attentionOccurrenceEpochMillis,
                        )
                    }
                }
            }
        }
}
