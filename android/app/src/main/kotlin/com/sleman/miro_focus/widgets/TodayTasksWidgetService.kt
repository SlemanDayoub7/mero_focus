package com.sleman.miro_focus.widgets

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray

/**
 * Backs the scrollable task list with the rows the app last pushed.
 *
 * The Flutter side owns the data: it writes today's open tasks as one JSON
 * string into the shared widget storage. This service only turns that string
 * into rows, so the list always matches what the app shows.
 */
class TodayTasksWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        TaskRowsFactory(applicationContext)
}

private data class TaskRow(
    val id: Int,
    val title: String,
    val priority: Int,
    val estimate: Int,
    val completed: Int,
)

private class TaskRowsFactory(private val context: Context) :
    RemoteViewsService.RemoteViewsFactory {

    private var rows: List<TaskRow> = emptyList()

    override fun onCreate() = load()

    override fun onDataSetChanged() = load()

    override fun onDestroy() {
        rows = emptyList()
    }

    override fun getCount(): Int = rows.size

    override fun getItemId(position: Int): Long = rows[position].id.toLong()

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun hasStableIds(): Boolean = true

    override fun getViewAt(position: Int): RemoteViews {
        val task = rows[position]
        val views = RemoteViews(context.packageName, layoutId("today_tasks_row"))

        views.setTextViewText(id("today_tasks_row_title"), task.title)
        views.setImageViewResource(
            id("today_tasks_row_check"),
            when (task.priority) {
                0 -> drawableId("ic_widget_check_low")
                2 -> drawableId("ic_widget_check_high")
                else -> drawableId("ic_widget_check_medium")
            },
        )

        val shown = minOf(task.estimate, DOT_COUNT)
        for (index in 1..DOT_COUNT) {
            val dot = id("today_tasks_row_dot_$index")
            views.setViewVisibility(
                dot,
                if (index <= shown) View.VISIBLE else View.GONE,
            )
            if (index <= shown) {
                views.setImageViewResource(
                    dot,
                    if (index <= task.completed) {
                        drawableId("widget_dot_done")
                    } else {
                        drawableId("widget_dot_todo")
                    },
                )
            }
        }
        views.setTextViewText(
            id("today_tasks_row_count"),
            "${task.completed}/${task.estimate}",
        )

        val root = id("today_tasks_row_root")
        val check = id("today_tasks_row_check")
        val play = id("today_tasks_row_play")
        views.setOnClickFillInIntent(root, fillIn("merofocus://task/${task.id}"))
        views.setOnClickFillInIntent(check, fillIn("merofocus://task/${task.id}/done"))
        views.setOnClickFillInIntent(play, fillIn("merofocus://task/${task.id}/focus"))
        return views
    }

    private fun fillIn(uri: String): Intent = Intent().setData(Uri.parse(uri))

    private fun load() {
        val raw = WidgetData.string(context, WidgetData.TASKS_JSON, "[]")
        rows = try {
            val array = JSONArray(raw)
            (0 until array.length()).map { index ->
                val item = array.getJSONObject(index)
                TaskRow(
                    id = item.optInt("id"),
                    title = item.optString("title"),
                    priority = item.optInt("priority", 1),
                    estimate = item.optInt("estimate", 0),
                    completed = item.optInt("completed", 0),
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun id(name: String): Int =
        context.resources.getIdentifier(name, "id", context.packageName)

    private fun layoutId(name: String): Int =
        context.resources.getIdentifier(name, "layout", context.packageName)

    private fun drawableId(name: String): Int =
        context.resources.getIdentifier(name, "drawable", context.packageName)

    private companion object {
        const val DOT_COUNT = 4
    }
}
