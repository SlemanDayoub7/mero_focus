package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/**
 * 3x1 strip: one tap opens the Tasks page with its quick-add field focused.
 * Nothing is typed inside the widget; it is only a shortcut into the app.
 */
class AddTaskWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "add_task_widget"
    override val rootViewName = "add_task_widget_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_add_task_a11y"
    override val launchUri = "merofocus://tasks/add"
    override val actionUri = "merofocus://tasks/add"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "add_task_widget_hint",
            WidgetData.ADD_TASK_HINT,
            "widget_add_task_hint",
        )
    }
}
