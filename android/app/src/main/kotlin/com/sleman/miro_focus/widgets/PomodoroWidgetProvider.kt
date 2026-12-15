package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/** Opens the app and starts the Pomodoro timer immediately. */
class PomodoroWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "pomodoro_widget"
    override val wideLayoutName = "pomodoro_widget_wide"
    override val rootViewName = "pomodoro_widget_root"
    override val actionViewName = "pomodoro_widget_action"
    override val contentDescriptionName = "widget_pomodoro_a11y"
    override val launchUri = "merofocus://pomodoro/open"
    override val actionUri = "merofocus://pomodoro/start"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        val timeId = viewId(context, "pomodoro_widget_time")
        val phaseId = viewId(context, "pomodoro_widget_phase")
        val progressId = viewId(context, "pomodoro_widget_progress")

        if (timeId != 0) {
            setTextViewText(
                timeId,
                WidgetData.string(context, WidgetData.POMODORO_TIME, DEFAULT_TIME)
            )
        }
        if (phaseId != 0) {
            setTextViewText(
                phaseId,
                WidgetData.string(context, WidgetData.POMODORO_PHASE, DEFAULT_PHASE)
            )
        }
        if (progressId != 0) {
            val progress = WidgetData.int(context, WidgetData.POMODORO_PROGRESS, 100)
            setProgressBar(progressId, PROGRESS_MAX, progress.coerceIn(0, 100), false)
        }
    }

    private companion object {
        const val DEFAULT_TIME = "25:00"
        const val DEFAULT_PHASE = "Focus"
        const val PROGRESS_MAX = 100
    }
}
