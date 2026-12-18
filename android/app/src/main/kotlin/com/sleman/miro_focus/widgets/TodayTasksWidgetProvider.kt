package com.sleman.miro_focus.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

/**
 * 4x4 tile: today's open tasks as a real scrollable list.
 *
 * The header opens the Tasks tab; its + button opens the focused add field.
 * Every row carries its own deep link for opening, finishing or focusing that
 * exact task, so the widget never tries to edit data itself.
 */
class TodayTasksWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "today_tasks_widget"
    override val rootViewName = "today_tasks_widget_root"
    override val actionViewName = "today_tasks_widget_add"
    override val contentDescriptionName = "widget_tasks_a11y"
    override val launchUri = "merofocus://tasks"
    override val actionUri = "merofocus://tasks/add"

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        refreshRows(context, appWidgetManager, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: android.os.Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        refreshRows(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    private fun refreshRows(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
    ) {
        val listId = viewId(context, "today_tasks_widget_list")
        if (listId == 0) return
        for (id in ids) manager.notifyAppWidgetViewDataChanged(id, listId)
    }

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "today_tasks_widget_title",
            WidgetData.TASKS_TITLE_LABEL,
            "widget_tasks_label",
        )
        setLabel(
            context,
            "today_tasks_widget_remaining",
            WidgetData.TASKS_REMAINING_LABEL,
            "widget_tasks_remaining",
        )
        setLabel(
            context,
            "today_tasks_widget_empty_title",
            WidgetData.TASKS_EMPTY_TITLE,
            "widget_tasks_empty",
        )
        setLabel(
            context,
            "today_tasks_widget_empty_hint",
            WidgetData.TASKS_EMPTY_HINT,
            "widget_tasks_empty_hint",
        )

        val hasTasks = try {
            org.json.JSONArray(
                WidgetData.string(context, WidgetData.TASKS_JSON, "[]"),
            ).length() > 0
        } catch (_: Exception) {
            false
        }
        setViewVisibility(
            viewId(context, "today_tasks_widget_list"),
            if (hasTasks) View.VISIBLE else View.GONE,
        )
        setViewVisibility(
            viewId(context, "today_tasks_widget_empty"),
            if (hasTasks) View.GONE else View.VISIBLE,
        )
    }

    override fun RemoteViews.applyExtra(context: Context, appWidgetId: Int) {
        val listId = viewId(context, "today_tasks_widget_list")
        if (listId == 0) return
        setRemoteAdapter(listId, Intent(context, TodayTasksWidgetService::class.java))
        setPendingIntentTemplate(
            listId,
            collectionTemplatePendingIntent(context, appWidgetId + ROW_TEMPLATE_OFFSET),
        )
    }

    private companion object {
        const val ROW_TEMPLATE_OFFSET = 200_000
    }
}
