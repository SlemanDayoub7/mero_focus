package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/** Today's focus total as two large numbers, with a geometric focus mark. */
class FocusTimeTodayWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "focus_time_today_widget"
    override val rootViewName = "focus_today_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_focus_today_a11y"
    override val launchUri = "merofocus://reports"
    override val actionUri = "merofocus://reports"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "focus_today_title",
            WidgetData.FOCUS_TODAY_LABEL,
            "widget_focus_today_label",
        )
        setText(
            context,
            "focus_today_hours",
            WidgetData.int(context, WidgetData.FOCUS_TODAY_HOURS, 0).toString(),
        )
        setText(
            context,
            "focus_today_minutes",
            WidgetData.int(context, WidgetData.FOCUS_TODAY_MINUTES, 0).toString(),
        )
        setLabel(context, "focus_today_hours_unit", WidgetData.HOUR_UNIT, "widget_hour_unit")
        setLabel(context, "focus_today_minutes_unit", WidgetData.MINUTE_UNIT, "widget_minute_unit")
        setImage(context, "focus_today_icon", "ic_widget_focus_ring")
    }
}
