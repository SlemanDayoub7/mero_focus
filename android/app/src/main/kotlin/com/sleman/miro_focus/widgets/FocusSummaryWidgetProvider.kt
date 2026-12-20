package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/** 3x1 strip: today's focus time, the current streak and goal days. */
class FocusSummaryWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "focus_summary_widget"
    override val rootViewName = "focus_summary_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_focus_summary_a11y"
    override val launchUri = "merofocus://reports"
    override val actionUri = "merofocus://reports"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setImage(context, "summary_focus_icon", "ic_widget_focus_ring")
        setLabel(
            context,
            "summary_focus_label",
            WidgetData.FOCUS_TODAY_LABEL,
            "widget_focus_today_label",
        )
        setText(
            context,
            "summary_focus_value",
            WidgetData.duration(
                context,
                WidgetData.int(context, WidgetData.FOCUS_TODAY_MINUTES, 0),
            ),
        )

        setImage(context, "summary_streak_icon", "ic_widget_flame")
        setLabel(
            context,
            "summary_streak_label",
            WidgetData.STREAK_LABEL,
            "widget_streak_label",
        )
        setText(
            context,
            "summary_streak_value",
            WidgetData.int(context, WidgetData.STREAK_DAYS, 0).toString(),
        )

        setImage(context, "summary_goal_icon", "ic_widget_goal")
        setLabel(
            context,
            "summary_goal_label",
            WidgetData.GOAL_LABEL,
            "widget_goal_label",
        )
        setText(
            context,
            "summary_goal_value",
            WidgetData.int(context, WidgetData.GOAL_DAYS, 0).toString(),
        )
    }
}
