package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/**
 * 3x1 timer tile: mirrors the current session and exposes the three controls
 * that matter while the phone is locked or the app is in the background.
 * Each control reopens the app and performs its action on the timer tab.
 */
class WidgetTimerProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "widget_timer"
    override val rootViewName = "widget_timer_root"
    override val actionViewName = "widget_timer_toggle"
    override val contentDescriptionName = "widget_timer_a11y"
    override val launchUri = "merofocus://timer"
    override val actionUri = "merofocus://timer/toggle"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "widget_timer_time",
            WidgetData.TIMER_TIME,
            "widget_next_reminder_time",
        )
        setLabel(
            context,
            "widget_timer_task",
            WidgetData.TIMER_TASK_LABEL,
            "widget_timer_idle",
        )
    }

    override fun RemoteViews.applyExtra(context: Context, appWidgetId: Int) {
        val toggle = viewId(context, "widget_timer_toggle")
        val running = WidgetData.int(context, WidgetData.TIMER_RUNNING, 0) == 1
        if (toggle != 0) {
            setImageViewResource(
                toggle,
                drawableId(context, if (running) "ic_widget_pause" else "ic_widget_play_ink"),
            )
            setContentDescription(
                toggle,
                WidgetData.string(
                    context,
                    WidgetData.TIMER_ACTION_LABEL,
                    stringResource(context, "widget_timer_toggle_a11y"),
                ),
            )
        }
        setControl(context, this, appWidgetId, "widget_timer_stop", "merofocus://timer/stop", STOP_OFFSET)
        setControl(context, this, appWidgetId, "widget_timer_skip", "merofocus://timer/skip", SKIP_OFFSET)
    }

    private fun setControl(
        context: Context,
        views: RemoteViews,
        appWidgetId: Int,
        viewName: String,
        uri: String,
        offset: Int,
    ) {
        val id = viewId(context, viewName)
        if (id != 0) {
            views.setOnClickPendingIntent(
                id,
                pendingIntent(context, appWidgetId + offset, uri),
            )
        }
    }

    private fun drawableId(context: Context, name: String): Int =
        context.resources.getIdentifier(name, "drawable", context.packageName)

    private companion object {
        const val STOP_OFFSET = 300_000
        const val SKIP_OFFSET = 400_000
    }
}
