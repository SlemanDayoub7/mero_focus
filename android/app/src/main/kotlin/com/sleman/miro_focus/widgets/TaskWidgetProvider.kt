package com.sleman.miro_focus.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews

/**
 * Task list tile. The header shows the chosen list, the chevron opens the list
 * picker and the plus button opens the focused add field. Rows render from the
 * task data pushed by the app; every row carries its own tap action.
 */
class TaskWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "task_widget"
    override val rootViewName = "task_widget_nav"
    override val actionViewName = "task_widget_add"
    override val contentDescriptionName = "widget_tasks_a11y"
    override val launchUri = "merofocus://tasks"
    override val actionUri = "merofocus://tasks/add"

    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
    ) {
        super.onUpdate(context, manager, ids)
        refresh(context, manager, ids)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, manager, appWidgetId, newOptions)
        refresh(context, manager, intArrayOf(appWidgetId))
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        for (id in appWidgetIds) WidgetData.clearSelectedList(context, id)
        super.onDeleted(context, appWidgetIds)
    }

    private fun refresh(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val listId = viewId(context, "task_widget_list")
        if (listId == 0) return
        for (id in ids) manager.notifyAppWidgetViewDataChanged(id, listId)
    }

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        val selected = WidgetData.selectedList(context, appWidgetId)
        setText(
            context,
            "task_widget_list_name",
            WidgetData.listLabel(
                context,
                selected,
                stringResource(context, "widget_tasks_label"),
            ),
        )
        setLabel(
            context,
            "task_widget_empty_text",
            WidgetData.TASKS_EMPTY_TITLE,
            "widget_tasks_empty",
        )
        setLabel(
            context,
            "task_widget_hint",
            WidgetData.ADD_TASK_HINT,
            "widget_add_task_hint",
        )

        val hasRows = TaskLists.load(context, appWidgetId).isNotEmpty()
        val listId = viewId(context, "task_widget_list")
        val emptyId = viewId(context, "task_widget_empty")
        if (listId != 0) setViewVisibility(listId, if (hasRows) View.VISIBLE else View.GONE)
        if (emptyId != 0) setViewVisibility(emptyId, if (hasRows) View.GONE else View.VISIBLE)
    }

    override fun RemoteViews.applyExtra(context: Context, appWidgetId: Int) {
        val listId = viewId(context, "task_widget_list")
        if (listId == 0) return

        val service = Intent(context, TaskWidgetService::class.java)
        service.putExtra(EXTRA_APP_WIDGET_ID, appWidgetId)
        setRemoteAdapter(listId, service)
        val emptyId = viewId(context, "task_widget_empty")
        if (emptyId != 0) setEmptyView(listId, emptyId)
        setPendingIntentTemplate(
            listId,
            collectionTemplatePendingIntent(context, appWidgetId + ROW_TEMPLATE_OFFSET),
        )

        val selector = viewId(context, "task_widget_selector")
        if (selector != 0) {
            setOnClickPendingIntent(
                selector,
                configPendingIntent(context, WidgetListSelectorActivity::class, appWidgetId),
            )
        }
    }

    private companion object {
        const val ROW_TEMPLATE_OFFSET = 200_000
    }
}
