package com.sleman.miro_focus.widgets

import android.content.Context
import org.json.JSONObject

/** One task row as pushed by the app, ready for the collection widget. */
data class TaskItem(
    val id: Int,
    val title: String,
    val priority: Int,
    val estimate: Int,
    val completed: Int,
    val color: String,
)

/**
 * Applies the list chosen for a widget instance to the tasks pushed by the app.
 * The same filter drives the row count and the collection factory, so the
 * header and the list can never disagree.
 */
object TaskLists {

    fun load(context: Context, appWidgetId: Int): List<TaskItem> {
        val selected = WidgetData.selectedList(context, appWidgetId)
        val today = WidgetData.int(context, WidgetData.TODAY_DAY, 0)
        val weekStart = WidgetData.int(context, WidgetData.WEEK_START_DAY, today)
        val last7 = WidgetData.int(context, WidgetData.LAST7_START_DAY, today)

        val items = mutableListOf<TaskItem>()
        val array = WidgetData.array(context, WidgetData.TASKS_JSON)
        for (index in 0 until array.length()) {
            val entry = array.optJSONObject(index) ?: continue
            val id = entry.optInt("id")
            if (id == 0) continue
            val hasDue = entry.optBoolean("hasDue", false)
            val dueDay = entry.optInt("dueDay", 0)
            if (!matches(
                    selected,
                    hasDue,
                    dueDay,
                    entry.optInt("priority", 1),
                    entry.optInt("subjectId", 0),
                    today,
                    weekStart,
                    last7,
                )
            ) {
                continue
            }
            items += TaskItem(
                id = id,
                title = entry.optString("title"),
                priority = entry.optInt("priority", 1),
                estimate = entry.optInt("estimate", 0),
                completed = entry.optInt("completed", 0),
                color = entry.optString("color"),
            )
        }
        return items.sortedWith(
            compareByDescending<TaskItem> { it.priority }.thenBy { it.title },
        )
    }

    private fun matches(
        selected: String,
        hasDue: Boolean,
        dueDay: Int,
        priority: Int,
        subjectId: Int,
        today: Int,
        weekStart: Int,
        last7: Int,
    ): Boolean = when (selected) {
        "today" -> hasDue && dueDay == today
        "tomorrow" -> hasDue && dueDay == today + 1
        "upcoming" -> hasDue && dueDay > today
        "someday" -> !hasDue
        "overdue" -> hasDue && dueDay < today
        "thisweek" -> hasDue && dueDay >= weekStart && dueDay < weekStart + 7
        "last7days" -> hasDue && dueDay in last7..today
        "all" -> true
        "high" -> priority == 2
        "medium" -> priority == 1
        "low" -> priority == 0
        else -> if (selected.startsWith("subject:")) {
            selected.removePrefix("subject:").toIntOrNull() == subjectId
        } else {
            true
        }
    }

    fun subjects(context: Context): List<Pair<String, String>> {
        val result = mutableListOf<Pair<String, String>>()
        val array = WidgetData.array(context, WidgetData.SUBJECTS_JSON)
        for (index in 0 until array.length()) {
            val entry: JSONObject = array.optJSONObject(index) ?: continue
            val id = entry.optInt("id")
            val name = entry.optString("name")
            if (id != 0 && name.isNotBlank()) {
                result += "subject:$id" to name
            }
        }
        return result
    }
}
