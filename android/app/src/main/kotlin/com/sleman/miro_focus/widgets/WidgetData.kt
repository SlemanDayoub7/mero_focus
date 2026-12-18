package com.sleman.miro_focus.widgets

import android.content.Context

/**
 * Reads the values written by the Flutter `home_widget` plugin.
 *
 * The plugin owns this SharedPreferences file, so the native side never writes
 * widget state; it only renders what the app last pushed. Labels are pushed
 * from Dart as well so the widgets follow the in-app language instead of the
 * system locale.
 */
object WidgetData {

    private const val PREFERENCES = "HomeWidgetPreferences"

    /** 1 when the in-app language is right-to-left (Arabic). */
    const val IS_RTL = "widget_is_rtl"
    const val BRAND_LABEL = "widget_brand_label"

    const val STREAK_CURRENT = "streak_current"
    const val STREAK_LONGEST = "streak_longest"
    const val STREAK_GOAL = "streak_goal"
    const val STREAK_CURRENT_LABEL = "streak_current_label"
    const val STREAK_LONGEST_LABEL = "streak_longest_label"
    const val STREAK_GOAL_LABEL = "streak_goal_label"
    const val ACTION_LABEL = "pomodoro_action_label"

    const val TODAY_TITLE_LABEL = "today_title_label"
    const val TODAY_VALUE_LABEL = "today_value_label"
    const val TODAY_GOAL_LABEL = "today_goal_label"
    const val TODAY_PERCENT_LABEL = "today_percent_label"
    const val TODAY_STATUS_LABEL = "today_status_label"
    const val TODAY_PERCENT = "today_percent"
    const val TODAY_GOAL_REACHED = "today_goal_reached"

    const val NEXT_HAS = "next_reminder_has"
    const val NEXT_CAPTION = "next_reminder_caption"
    const val NEXT_TIME = "next_reminder_time"
    const val NEXT_TITLE = "next_reminder_title"
    const val NEXT_DATE = "next_reminder_date"
    const val NEXT_WEEKDAY = "next_reminder_weekday"
    const val NEXT_EMPTY_TITLE = "next_reminder_empty_title"
    const val NEXT_EMPTY_HINT = "next_reminder_empty_hint"

    const val TASKS_JSON = "widget_tasks_json"
    const val TASKS_TITLE_LABEL = "widget_tasks_title"
    const val TASKS_REMAINING_LABEL = "widget_tasks_remaining"
    const val TASKS_EMPTY_TITLE = "widget_tasks_empty_title"
    const val TASKS_EMPTY_HINT = "widget_tasks_empty_hint"
    const val ADD_TASK_HINT = "widget_add_task_hint"

    const val TIMER_TIME = "widget_timer_time"
    const val TIMER_RUNNING = "widget_timer_running"
    const val TIMER_TASK_LABEL = "widget_timer_task"
    const val TIMER_ACTION_LABEL = "widget_timer_action_label"
    const val TIMER_STOP_LABEL = "widget_timer_stop_label"
    const val TIMER_SKIP_LABEL = "widget_timer_skip_label"

    fun string(context: Context, key: String, fallback: String): String =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getString(key, fallback) ?: fallback

    fun int(context: Context, key: String, fallback: Int): Int =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getInt(key, fallback)
}
