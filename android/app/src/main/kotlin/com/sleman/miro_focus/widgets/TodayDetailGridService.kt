package com.sleman.miro_focus.widgets

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import android.widget.RemoteViewsService

/** Rows of today's focus time, one per task. */
class TodayDetailGridService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        FocusRowsFactory(applicationContext)
}

private class FocusRowsFactory(private val context: Context) :
    RemoteViewsService.RemoteViewsFactory {

    private var rows = WidgetData.array(context, WidgetData.FOCUS_ITEMS_JSON)

    override fun onCreate() = Unit

    override fun onDataSetChanged() {
        rows = WidgetData.array(context, WidgetData.FOCUS_ITEMS_JSON)
    }

    override fun onDestroy() {
        rows = WidgetData.array(context, WidgetData.FOCUS_ITEMS_JSON)
    }

    override fun getCount(): Int = rows.length()

    override fun getItemId(position: Int): Long = position.toLong()

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun hasStableIds(): Boolean = true

    override fun getViewAt(position: Int): RemoteViews {
        val entry = rows.optJSONObject(position)
        val views = RemoteViews(context.packageName, layoutId("widget_focus_time_info_item"))
        val title = entry?.optString("title")?.ifBlank {
            WidgetData.string(
                context,
                WidgetData.NO_TASK_SPECIFIED_LABEL,
                stringResource("widget_no_task_specified"),
            )
        } ?: stringResource("widget_no_task_specified")

        setText(views, "task_title", title)
        setText(views, "focus_time", WidgetData.duration(context, entry?.optInt("minutes", 0) ?: 0))
        val colorView = id("color_view")
        if (colorView != 0) {
            views.setInt(
                colorView,
                "setBackgroundColor",
                WidgetPalette.parse(entry?.optString("color"), WidgetPalette.ACCENT),
            )
        }
        val root = id("widget_item_base_view")
        if (root != 0) {
            views.setOnClickFillInIntent(
                root,
                Intent().setData(Uri.parse("merofocus://reports")),
            )
        }
        return views
    }

    private fun setText(views: RemoteViews, name: String, text: String) {
        val view = id(name)
        if (view != 0) views.setTextViewText(view, text)
    }

    private fun stringResource(name: String): String {
        val resource = context.resources.getIdentifier(name, "string", context.packageName)
        return if (resource == 0) name else context.getString(resource)
    }

    private fun id(name: String): Int =
        context.resources.getIdentifier(name, "id", context.packageName)

    private fun layoutId(name: String): Int =
        context.resources.getIdentifier(name, "layout", context.packageName)
}
