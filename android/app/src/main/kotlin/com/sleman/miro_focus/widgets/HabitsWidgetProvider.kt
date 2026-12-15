package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/**
 * Opens the app on the tasks screen.
 *
 * The provider class keeps its original name so widgets already placed on a
 * home screen keep working after the tile was renamed from "Habits" to
 * "Tasks".
 */
class HabitsWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "tasks_widget"
    override val wideLayoutName = "tasks_widget_wide"
    override val rootViewName = "tasks_widget_root"
    override val actionViewName = "tasks_widget_action"
    override val contentDescriptionName = "widget_tasks_a11y"
    override val launchUri = "merofocus://tasks/open"
    override val actionUri = "merofocus://tasks/open"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        val countId = viewId(context, "tasks_widget_count")
        val progressId = viewId(context, "tasks_widget_progress")

        if (countId != 0) {
            setTextViewText(
                countId,
                WidgetData.string(context, WidgetData.TASKS_COUNT, DEFAULT_COUNT)
            )
        }
        if (progressId != 0) {
            val progress = WidgetData.int(context, WidgetData.TASKS_PROGRESS, 0)
            setProgressBar(progressId, PROGRESS_MAX, progress.coerceIn(0, 100), false)
        }
    }

    private companion object {
        const val DEFAULT_COUNT = "0"
        const val PROGRESS_MAX = 100
    }
}
