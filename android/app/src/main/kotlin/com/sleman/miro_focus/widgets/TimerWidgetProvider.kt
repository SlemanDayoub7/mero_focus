package com.sleman.miro_focus.widgets

import android.content.Context
import android.view.View
import android.widget.RemoteViews

/**
 * Timer tile. The visible control follows the current phase: play while idle,
 * pause while focusing, continue/stop while paused, and the break controls
 * while a break is offered or running.
 */
class TimerWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "timer_widget"
    override val rootViewName = "timer_widget_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_timer_a11y"
    override val launchUri = "merofocus://timer"
    override val actionUri = "merofocus://timer"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(context, "timer_time_text", WidgetData.TIMER_TIME, "widget_next_reminder_time")
        setLabel(context, "timer_task", WidgetData.TIMER_TASK, "widget_timer_idle")

        val taskId = viewId(context, "timer_task")
        if (taskId != 0) {
            val text = WidgetData.string(context, WidgetData.TIMER_TASK, "")
            setViewVisibility(taskId, if (text.isBlank()) View.GONE else View.VISIBLE)
        }
        val timeId = viewId(context, "timer_time_text")
        if (timeId != 0) {
            val breakPhase = WidgetData.int(context, WidgetData.TIMER_STATE, 0) >= 3
            setTextColor(timeId, if (breakPhase) WidgetPalette.WARNING else WidgetPalette.ACCENT)
        }
    }

    override fun RemoteViews.applyExtra(context: Context, appWidgetId: Int) {
        val state = WidgetData.int(context, WidgetData.TIMER_STATE, 0)
        control(context, this, appWidgetId, "timer_play", "merofocus://timer/start", state == 0,
            WidgetData.TIMER_PLAY_LABEL, "widget_timer_play", "ic_widget_play_ink", 100_000)
        control(context, this, appWidgetId, "timer_pause", "merofocus://timer/pause", state == 1,
            WidgetData.TIMER_PAUSE_LABEL, "widget_timer_pause", "ic_widget_pause", 110_000)
        control(context, this, appWidgetId, "timer_continue", "merofocus://timer/continue",
            state == 2 || state == 5,
            WidgetData.TIMER_CONTINUE_LABEL, "widget_timer_continue", "ic_widget_play_ink", 120_000)
        control(context, this, appWidgetId, "timer_stop", "merofocus://timer/stop",
            state == 2 || state == 5,
            WidgetData.TIMER_STOP_LABEL, "widget_timer_stop", "ic_widget_stop", 130_000)
        control(context, this, appWidgetId, "timer_start_break", "merofocus://timer/start-break",
            state == 3,
            WidgetData.TIMER_START_BREAK_LABEL, "widget_timer_skip", "ic_widget_skip", 140_000)
        control(context, this, appWidgetId, "timer_finish_break", "merofocus://timer/complete-break",
            state == 4,
            WidgetData.TIMER_FINISH_BREAK_LABEL, "widget_timer_stop", "ic_widget_check_medium", 150_000)
    }

    private fun control(
        context: Context,
        views: RemoteViews,
        appWidgetId: Int,
        viewName: String,
        uri: String,
        visible: Boolean,
        labelKey: String,
        labelFallback: String,
        icon: String,
        offset: Int,
    ) {
        val view = viewId(context, viewName)
        if (view == 0) return
        views.setViewVisibility(view, if (visible) View.VISIBLE else View.GONE)
        views.setImageViewResource(view, drawableId(context, icon))
        views.setContentDescription(
            view,
            WidgetData.string(context, labelKey, stringResource(context, labelFallback)),
        )
        if (visible) {
            views.setOnClickPendingIntent(
                view,
                pendingIntent(context, appWidgetId + offset, uri),
            )
        }
    }
}
