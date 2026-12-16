package com.sleman.miro_focus.widgets

import android.content.Context
import android.view.View
import android.widget.RemoteViews

/**
 * 4x2 glass tile: the next upcoming reminder with its time, title and day
 * badge, or a friendly empty state when nothing is scheduled. Tapping opens
 * the reminders tab.
 */
class NextReminderWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "next_reminder_widget"
    override val rootViewName = "next_reminder_widget_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_next_reminder_a11y"
    override val launchUri = "merofocus://reminders"
    override val actionUri = "merofocus://reminders"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        val hasReminder = WidgetData.int(context, WidgetData.NEXT_HAS, 0) == 1
        val contentId = viewId(context, "next_reminder_widget_content")
        val emptyId = viewId(context, "next_reminder_widget_empty")
        if (contentId != 0) {
            setViewVisibility(
                contentId,
                if (hasReminder) View.VISIBLE else View.GONE,
            )
        }
        if (emptyId != 0) {
            setViewVisibility(
                emptyId,
                if (hasReminder) View.GONE else View.VISIBLE,
            )
        }

        setLabel(
            context,
            "next_reminder_widget_caption",
            WidgetData.NEXT_CAPTION,
            "widget_next_reminder_label",
        )
        setLabel(
            context,
            "next_reminder_widget_empty_title",
            WidgetData.NEXT_EMPTY_TITLE,
            "widget_next_reminder_empty",
        )
        setLabel(
            context,
            "next_reminder_widget_empty_hint",
            WidgetData.NEXT_EMPTY_HINT,
            "widget_next_reminder_empty_hint",
        )

        if (!hasReminder) return
        setLabel(
            context,
            "next_reminder_widget_time",
            WidgetData.NEXT_TIME,
            "widget_next_reminder_time",
        )
        setLabel(
            context,
            "next_reminder_widget_title",
            WidgetData.NEXT_TITLE,
            "widget_next_reminder_title",
        )
        setLabel(
            context,
            "next_reminder_widget_date",
            WidgetData.NEXT_DATE,
            "widget_next_reminder_date",
        )
        setLabel(
            context,
            "next_reminder_widget_weekday",
            WidgetData.NEXT_WEEKDAY,
            "widget_next_reminder_weekday",
        )
    }
}
