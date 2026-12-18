package com.sleman.miro_focus.widgets

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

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
    const val SUBJECTS_JSON = "widget_subjects_json"
    const val LISTS_JSON = "widget_lists_json"
    const val TODAY_DAY = "widget_today_day"
    const val WEEK_START_DAY = "widget_week_start_day"
    const val LAST7_START_DAY = "widget_last7_start_day"

    const val TASKS_TITLE_LABEL = "widget_tasks_title"
    const val TASKS_EMPTY_TITLE = "widget_tasks_empty_title"
    const val TASKS_EMPTY_HINT = "widget_tasks_empty_hint"
    const val ADD_TASK_HINT = "widget_add_task_hint"
    const val LIST_SELECTOR_TITLE = "widget_list_selector_title"
    const val CANCEL_LABEL = "widget_cancel_label"

    private const val LIST_SELECTION_PREFIX = "widget_task_list_"
    const val DEFAULT_LIST = "today"

    fun selectedList(context: Context, appWidgetId: Int): String =
        string(context, LIST_SELECTION_PREFIX + appWidgetId, DEFAULT_LIST)

    fun saveSelectedList(context: Context, appWidgetId: Int, key: String) {
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .edit()
            .putString(LIST_SELECTION_PREFIX + appWidgetId, key)
            .apply()
    }

    fun clearSelectedList(context: Context, appWidgetId: Int) {
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .edit()
            .remove(LIST_SELECTION_PREFIX + appWidgetId)
            .apply()
    }

    /** Label of a list key, taken from the labels pushed by the app. */
    fun listLabel(context: Context, key: String, fallback: String): String {
        val lists = array(context, LISTS_JSON)
        for (index in 0 until lists.length()) {
            val entry = lists.optJSONObject(index) ?: continue
            if (entry.optString("key") == key) {
                return entry.optString("label", fallback)
            }
        }
        return fallback
    }

    // ------------------------------------------------------------------ timer

    /** 0 idle, 1 running work, 2 paused work, 3 break offer,
     *  4 running break, 5 paused break. */
    const val TIMER_STATE = "widget_timer_state"
    const val TIMER_TIME = "widget_timer_time"
    const val TIMER_TASK = "widget_timer_task"
    const val TIMER_PLAY_LABEL = "widget_timer_play_label"
    const val TIMER_PAUSE_LABEL = "widget_timer_pause_label"
    const val TIMER_CONTINUE_LABEL = "widget_timer_continue_label"
    const val TIMER_STOP_LABEL = "widget_timer_stop_label"
    const val TIMER_START_BREAK_LABEL = "widget_timer_start_break_label"
    const val TIMER_FINISH_BREAK_LABEL = "widget_timer_finish_break_label"

    // ------------------------------------------------------------ focus today

    const val FOCUS_TODAY_HOURS = "widget_focus_today_hours"
    const val FOCUS_TODAY_MINUTES = "widget_focus_today_minutes"
    const val FOCUS_TODAY_LABEL = "widget_focus_today_label"
    const val HOUR_UNIT = "widget_hour_unit"
    const val MINUTE_UNIT = "widget_minute_unit"

    // ------------------------------------------------------------ today detail

    const val FOCUS_ITEMS_JSON = "widget_focus_items_json"
    const val GANTT_JSON = "widget_gantt_json"
    const val TODAY_DETAIL_TITLE = "widget_today_detail_title"
    const val NO_DATA_LABEL = "widget_no_data_label"
    const val NO_TASK_SPECIFIED_LABEL = "widget_no_task_specified_label"

    // ------------------------------------------------------------ week / month

    const val WEEK_JSON = "widget_week_json"
    const val WEEK_TITLE_LABEL = "widget_week_title"
    const val MONTH_JSON = "widget_month_json"
    const val MONTH_LABEL = "widget_month_label"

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
