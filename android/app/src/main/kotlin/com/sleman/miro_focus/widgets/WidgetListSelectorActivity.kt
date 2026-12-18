package com.sleman.miro_focus.widgets

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.os.Bundle
import android.widget.ArrayAdapter

/** Chooses which list a task tile shows; the choice belongs to that tile only. */
class WidgetListSelectorActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val appWidgetId = intent.getIntExtra(
            QuickLaunchWidgetProvider.EXTRA_APP_WIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        val fixed = listOf(
            "today" to "widget_list_today",
            "tomorrow" to "widget_list_tomorrow",
            "upcoming" to "widget_list_upcoming",
            "someday" to "widget_list_someday",
            "overdue" to "widget_list_overdue",
            "thisweek" to "widget_list_thisweek",
            "last7days" to "widget_list_last7days",
            "all" to "widget_list_all",
            "high" to "widget_list_high",
            "medium" to "widget_list_medium",
            "low" to "widget_list_low",
        )
        val entries = fixed + TaskLists.subjects(this)
        val keys = entries.map { it.first }
        val labels = entries.map { (key, fallback) ->
            WidgetData.listLabel(this, key, resourceString(fallback))
        }

        val adapter = ArrayAdapter(this, android.R.layout.simple_list_item_1, labels)
        val builder = android.app.AlertDialog.Builder(this)
            .setTitle(
                WidgetData.string(
                    this,
                    WidgetData.LIST_SELECTOR_TITLE,
                    resourceString("widget_list_selector_title"),
                ),
            )
            .setAdapter(adapter) { _, which ->
                WidgetData.saveSelectedList(this, appWidgetId, keys[which])
                TaskWidgetProvider().onUpdate(
                    this,
                    AppWidgetManager.getInstance(this),
                    intArrayOf(appWidgetId),
                )
                finish()
            }
            .setNegativeButton(
                WidgetData.string(
                    this,
                    WidgetData.CANCEL_LABEL,
                    resourceString("widget_cancel"),
                ),
            ) { _, _ -> finish() }
            .setOnCancelListener { finish() }

        builder.show()
    }

    private fun resourceString(name: String): String {
        val id = resources.getIdentifier(name, "string", packageName)
        return if (id == 0) name else getString(id)
    }
}
