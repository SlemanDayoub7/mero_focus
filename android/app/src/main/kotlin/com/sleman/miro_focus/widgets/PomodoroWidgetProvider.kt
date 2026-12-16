package com.sleman.miro_focus.widgets

import android.content.Context
import android.widget.RemoteViews

/**
 * Glass tile: the current streak as a hero figure, the longest and goal
 * streaks as frosted chips, and a one-tap start pill. A compact layout fits
 * 2x2; stretching the tile past 200 dp swaps in a roomier horizontal layout.
 *
 * Values and labels are pushed by the Flutter bridge; the layout carries
 * native fallbacks for the first launch before the app has run.
 */
class PomodoroWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "pomodoro_widget"
    override val wideLayoutName = "pomodoro_widget_wide"
    override val rootViewName = "pomodoro_widget_root"
    override val actionViewName = "pomodoro_widget_action"
    override val contentDescriptionName = "widget_pomodoro_a11y"
    override val launchUri = "merofocus://open"
    override val actionUri = "merofocus://pomodoro/start"

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "pomodoro_widget_brand",
            WidgetData.BRAND_LABEL,
            "widget_pomodoro_label",
        )
        setStreak(
            context,
            valueView = "pomodoro_widget_streak_current",
            labelView = "pomodoro_widget_streak_current_label",
            valueKey = WidgetData.STREAK_CURRENT,
            labelKey = WidgetData.STREAK_CURRENT_LABEL,
            labelFallback = "widget_streak_current_label",
        )
        setStreak(
            context,
            valueView = "pomodoro_widget_streak_longest",
            labelView = "pomodoro_widget_streak_longest_label",
            valueKey = WidgetData.STREAK_LONGEST,
            labelKey = WidgetData.STREAK_LONGEST_LABEL,
            labelFallback = "widget_streak_longest_label",
        )
        setStreak(
            context,
            valueView = "pomodoro_widget_streak_goal",
            labelView = "pomodoro_widget_streak_goal_label",
            valueKey = WidgetData.STREAK_GOAL,
            labelKey = WidgetData.STREAK_GOAL_LABEL,
            labelFallback = "widget_streak_goal_label",
        )
        setLabel(
            context,
            "pomodoro_widget_action_label",
            WidgetData.ACTION_LABEL,
            "widget_pomodoro_action",
        )
    }

    private fun RemoteViews.setStreak(
        context: Context,
        valueView: String,
        labelView: String,
        valueKey: String,
        labelKey: String,
        labelFallback: String,
    ) {
        setText(context, valueView, WidgetData.int(context, valueKey, 0).toString())
        setLabel(context, labelView, labelKey, labelFallback)
    }
}
