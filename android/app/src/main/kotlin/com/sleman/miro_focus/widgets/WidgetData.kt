package com.sleman.miro_focus.widgets

import android.content.Context

/**
 * Reads the values written by the Flutter `home_widget` plugin.
 *
 * The plugin owns this SharedPreferences file, so the native side never writes
 * widget state; it only renders what the app last pushed.
 */
object WidgetData {

    private const val PREFERENCES = "HomeWidgetPreferences"

    const val POMODORO_TIME = "pomodoro_widget_time"
    const val POMODORO_PHASE = "pomodoro_widget_phase"
    const val POMODORO_PROGRESS = "pomodoro_widget_progress"
    const val TASKS_COUNT = "tasks_widget_count"
    const val TASKS_PROGRESS = "tasks_widget_progress"

    fun string(context: Context, key: String, fallback: String): String =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getString(key, fallback) ?: fallback

    fun int(context: Context, key: String, fallback: Int): Int =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getInt(key, fallback)
}
