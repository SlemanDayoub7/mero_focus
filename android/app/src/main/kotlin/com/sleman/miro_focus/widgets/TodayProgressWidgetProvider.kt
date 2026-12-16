package com.sleman.miro_focus.widgets

import android.content.Context
import android.graphics.Color
import android.widget.RemoteViews

/**
 * 4x2 glass tile: today's focused minutes against the daily goal, the achieved
 * percentage and a rounded progress rail. Tapping opens the reports tab.
 */
class TodayProgressWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "today_progress_widget"
    override val rootViewName = "today_progress_widget_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_today_a11y"
    override val launchUri = "merofocus://reports"
    override val actionUri = "merofocus://reports"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "today_progress_widget_title",
            WidgetData.TODAY_TITLE_LABEL,
            "widget_today_label",
        )
        setText(
            context,
            "today_progress_widget_value",
            WidgetData.string(context, WidgetData.TODAY_VALUE_LABEL, "0"),
        )
        setLabel(
            context,
            "today_progress_widget_goal",
            WidgetData.TODAY_GOAL_LABEL,
            "widget_today_goal",
        )
        setLabel(
            context,
            "today_progress_widget_percent",
            WidgetData.TODAY_PERCENT_LABEL,
            "widget_today_percent",
        )
        setLabel(
            context,
            "today_progress_widget_status",
            WidgetData.TODAY_STATUS_LABEL,
            "widget_today_status",
        )

        val percent = WidgetData.int(context, WidgetData.TODAY_PERCENT, 0).coerceIn(0, 100)
        val barId = viewId(context, "today_progress_widget_bar")
        if (barId != 0) setProgressBar(barId, 100, percent, false)

        // The status turns salmon once the daily goal is reached.
        val reached = WidgetData.int(context, WidgetData.TODAY_GOAL_REACHED, 0) == 1
        val statusId = viewId(context, "today_progress_widget_status")
        if (statusId != 0) {
            setTextColor(statusId, Color.parseColor(if (reached) "#FFFF9E8D" else "#B8F4EFE7"))
        }
    }
}
