package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/** Month focus histogram, tapped to open the reports tab. */
class MonthWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "month_widget"
    override val rootViewName = "month_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_month_a11y"
    override val launchUri = "merofocus://reports"
    override val actionUri = "merofocus://reports"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(context, "month_info", WidgetData.MONTH_LABEL, "widget_month_label")
        val days = WidgetData.array(context, WidgetData.MONTH_JSON)
        var minutes = 0
        for (index in 0 until days.length()) {
            minutes += days.optJSONObject(index)?.optInt("minutes", 0) ?: 0
        }
        setText(context, "month_focus_time", WidgetData.duration(context, minutes))
        setBitmap(context, "month_chart", WidgetCharts.month(context, days))
    }
}
