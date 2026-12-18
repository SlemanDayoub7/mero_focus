package com.sleman.miro_focus.widgets

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService

/** Provides the rows of the task tile from the data pushed by the app. */
class TaskWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        TaskRowsFactory(
            applicationContext,
            intent.getIntExtra(EXTRA_APP_WIDGET_ID, 0),
        )

    companion object {
        const val EXTRA_APP_WIDGET_ID = QuickLaunchWidgetProvider.EXTRA_APP_WIDGET_ID
    }
}

private class TaskRowsFactory(
    private val context: Context,
    private val appWidgetId: Int,
) : RemoteViewsService.RemoteViewsFactory {

    private var rows: List<TaskItem> = emptyList()

    override fun onCreate() = load()

    override fun onDataSetChanged() = load()

    override fun onDestroy() {
        rows = emptyList()
    }

    override fun getCount(): Int = rows.size

    override fun getItemId(position: Int): Long = rows[position].id.toLong()

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 2

    override fun hasStableIds(): Boolean = true

    override fun getViewAt(position: Int): RemoteViews {
        val task = rows[position]
        val simple = task.estimate == 0 && task.completed == 0
        val views = RemoteViews(
            context.packageName,
            layoutId(if (simple) "widget_task_only_item" else "widget_task_item"),
        )

        setText(views, "widget_task_name", task.title)
        setImage(
            views,
            "complete_btn",
            when (task.priority) {
                0 -> "ic_widget_check_low"
                2 -> "ic_widget_check_high"
                else -> "ic_widget_check_medium"
            },
        )
        setImage(views, "play_btn", "ic_widget_row_play")
        setDescription(views, "complete_btn", "widget_tasks_done_a11y")
        setDescription(views, "play_btn", "widget_tasks_focus_a11y")

        if (!simple) renderPomodoros(views, task)

        fill(views, "content_base_view", "merofocus://task/${task.id}")
        fill(views, "complete_btn", "merofocus://task/${task.id}/done")
        fill(views, "play_btn", "merofocus://task/${task.id}/focus")
        return views
    }

    private fun renderPomodoros(views: RemoteViews, task: TaskItem) {
        val useSummary = task.estimate > 5 || task.completed > 5
        val summaryId = id("task_item_pomodoro_6")
        val dotsId = id("task_item_pomodoro")
        if (summaryId != 0) {
            views.setViewVisibility(summaryId, if (useSummary) View.VISIBLE else View.GONE)
        }
        if (dotsId != 0) {
            views.setViewVisibility(dotsId, if (useSummary) View.GONE else View.VISIBLE)
        }
        if (useSummary) {
            setText(views, "pomodoro_num", task.completed.toString())
            setText(
                views,
                "pomodoro_estimated_num",
                if (task.estimate > 0) "/${task.estimate}" else "",
            )
            setImage(views, "pomodoro_6", "widget_dot_done")
            setImage(views, "pomodoro_image_estimated", "widget_dot_todo")
            return
        }
        for (index in 1..5) {
            val dotId = id("pomodoro_$index")
            if (dotId == 0) continue
            val withinEstimate = index <= task.estimate
            views.setViewVisibility(dotId, if (withinEstimate) View.VISIBLE else View.GONE)
            if (withinEstimate) {
                views.setImageViewResource(
                    dotId,
                    drawableId(
                        if (index <= task.completed) "widget_dot_done" else "widget_dot_todo",
                    ),
                )
            }
        }
    }

    private fun fill(views: RemoteViews, name: String, uri: String) {
        val view = id(name)
        if (view != 0) {
            views.setOnClickFillInIntent(view, Intent().setData(Uri.parse(uri)))
        }
    }

    private fun setText(views: RemoteViews, name: String, text: String) {
        val view = id(name)
        if (view != 0) views.setTextViewText(view, text)
    }

    private fun setImage(views: RemoteViews, name: String, drawable: String) {
        val view = id(name)
        if (view != 0) views.setImageViewResource(view, drawableId(drawable))
    }

    private fun setDescription(views: RemoteViews, name: String, stringName: String) {
        val view = id(name)
        if (view == 0) return
        val resource = context.resources.getIdentifier(
            stringName,
            "string",
            context.packageName,
        )
        if (resource != 0) views.setContentDescription(view, context.getString(resource))
    }

    private fun load() {
        rows = TaskLists.load(context, appWidgetId)
    }

    private fun id(name: String): Int =
        context.resources.getIdentifier(name, "id", context.packageName)

    private fun layoutId(name: String): Int =
        context.resources.getIdentifier(name, "layout", context.packageName)

    private fun drawableId(name: String): Int =
        context.resources.getIdentifier(name, "drawable", context.packageName)
}
