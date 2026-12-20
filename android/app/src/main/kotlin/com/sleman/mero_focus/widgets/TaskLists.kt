package com.sleman.mero_focus.widgets

import android.content.Context

/** One task row as pushed by the app, ready for the collection widget. */
data class TaskItem(
    val id: String,
    val title: String,
    val priority: Int,
    val estimate: Int,
    val completed: Int,
)

/**
 * Today's tasks, read from the data pushed by the app. The same filter drives
 * the row count and the collection factory, so the header and the list cannot
 * disagree.
 */
object TaskLists {

    fun load(context: Context): List<TaskItem> {
        val items = mutableListOf<TaskItem>()
        val array = WidgetData.array(context, WidgetData.TASKS_JSON)
        for (index in 0 until array.length()) {
            val entry = array.optJSONObject(index) ?: continue
                    val id = entry.optString("id")
            if (id.isEmpty()) continue
            items += TaskItem(
                id = id,
                title = entry.optString("title"),
                priority = entry.optInt("priority", 1),
                estimate = entry.optInt("estimate", 0),
                completed = entry.optInt("completed", 0),
            )
        }
        return items.sortedWith(
            compareByDescending<TaskItem> { it.priority }.thenBy { it.title },
        )
    }
}
