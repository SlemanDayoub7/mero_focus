package com.sleman.mero_focus.widgets

import android.content.Context
import org.json.JSONArray

/**
 * Reads the values written by the Flutter widget bridge.
 *
 * All visible text is pushed from Dart so the tiles follow the in-app language.
 * The native side only renders these values; it never changes app data.
 */
object WidgetData {

    private const val PREFERENCES = "HomeWidgetPreferences"

    /** 1 when the in-app language is right-to-left. */
    const val IS_RTL = "widget_is_rtl"

    // ------------------------------------------------------------------ tasks

    const val TASKS_JSON = "widget_tasks_json"

    const val TASKS_TITLE_LABEL = "widget_tasks_title"
    const val TASKS_EMPTY_TITLE = "widget_tasks_empty_title"
    const val ADD_TASK_HINT = "widget_add_task_hint"

    // ------------------------------------------------------------ focus summary

    const val FOCUS_TODAY_MINUTES = "widget_focus_today_minutes"
    const val FOCUS_TODAY_LABEL = "widget_focus_today_label"
    const val STREAK_DAYS = "widget_streak_days"
    const val STREAK_LABEL = "widget_streak_label"
    const val GOAL_DAYS = "widget_goal_days"
    const val GOAL_LABEL = "widget_goal_label"
    const val HOUR_UNIT = "widget_hour_unit"
    const val MINUTE_UNIT = "widget_minute_unit"

    // ------------------------------------------------------------------ helpers

    fun string(context: Context, key: String, fallback: String): String =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getString(key, fallback) ?: fallback

    fun int(context: Context, key: String, fallback: Int): Int =
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getInt(key, fallback)

    fun array(context: Context, key: String): JSONArray {
        val raw = string(context, key, "[]")
        return try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }
    }

    /** Compact duration using the unit words supplied by the app. */
    fun duration(context: Context, minutes: Int): String {
        val hours = minutes / 60
        val rest = minutes % 60
        val h = string(context, HOUR_UNIT, "h")
        val m = string(context, MINUTE_UNIT, "m")
        return when {
            hours == 0 -> "$rest$m"
            rest == 0 -> "$hours$h"
            else -> "$hours$h $rest$m"
        }
    }
}
