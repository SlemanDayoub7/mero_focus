package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/** Seven-day focus chart, tapped to open the reports tab. */
class WeekWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "week_widget"
    override val rootViewName = "week_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_week_a11y"
    override val launchUri = "merofocus://reports"
    override val actionUri = "merofocus://reports"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(context, "week_title", WidgetData.WEEK_TITLE_LABEL, "widget_week_label")
        val days = WidgetData.array(context, WidgetData.WEEK_JSON)
        var minutes = 0
        for (index in 0 until days.length()) {
            minutes += days.optJSONObject(index)?.optInt("minutes", 0) ?: 0
        }
        setText(context, "week_focus_time", WidgetData.duration(context, minutes))
        setBitmap(context, "week_chart", WidgetCharts.week(context, days))
    }
}
