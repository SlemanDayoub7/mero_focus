package com.sleman.miro_focus.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews

/** Compact overview of today's focus: total, timeline and per-task minutes. */
class TodayDetailWidgetProvider : QuickLaunchWidgetProvider() {
    override val layoutName = "today_detail_widget"
    override val rootViewName = "today_detail_root"
    override val actionViewName = ""
    override val contentDescriptionName = "widget_today_detail_a11y"
    override val launchUri = "merofocus://reports"
    override val actionUri = "merofocus://reports"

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

    private fun refresh(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val listId = viewId(context, "today_detail_list")
        if (listId == 0) return
        for (id in ids) manager.notifyAppWidgetViewDataChanged(id, listId)
    }

    override fun RemoteViews.applyContent(context: Context, appWidgetId: Int) {
        setLabel(
            context,
            "today_detail_title",
            WidgetData.TODAY_DETAIL_TITLE,
            "widget_today_detail_label",
        )
        setLabel(
            context,
            "today_detail_empty_text",
            WidgetData.NO_DATA_LABEL,
            "widget_no_data",
        )

        val items = WidgetData.array(context, WidgetData.FOCUS_ITEMS_JSON)
        var minutes = 0
        for (index in 0 until items.length()) {
            minutes += items.optJSONObject(index)?.optInt("minutes", 0) ?: 0
        }
        setText(context, "today_detail_focus_time", WidgetData.duration(context, minutes))
        setBitmap(
            context,
            "today_detail_gantt",
            WidgetCharts.gantt(context, WidgetData.array(context, WidgetData.GANTT_JSON)),
        )

        val hasRows = items.length() > 0
        val listId = viewId(context, "today_detail_list")
        val emptyId = viewId(context, "today_detail_empty")
        if (listId != 0) setViewVisibility(listId, if (hasRows) View.VISIBLE else View.GONE)
        if (emptyId != 0) setViewVisibility(emptyId, if (hasRows) View.GONE else View.VISIBLE)
    }

    override fun RemoteViews.applyExtra(context: Context, appWidgetId: Int) {
        val listId = viewId(context, "today_detail_list")
        if (listId == 0) return
        setRemoteAdapter(listId, Intent(context, TodayDetailGridService::class.java))
        setPendingIntentTemplate(
            listId,
            collectionTemplatePendingIntent(context, appWidgetId + ROW_TEMPLATE_OFFSET),
        )
    }

    private companion object {
        const val ROW_TEMPLATE_OFFSET = 210_000
    }
}
