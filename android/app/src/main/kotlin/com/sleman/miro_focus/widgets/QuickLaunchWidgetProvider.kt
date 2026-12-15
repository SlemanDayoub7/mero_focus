package com.sleman.miro_focus.widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.RemoteViews

/**
 * Base class of the home-screen widgets.
 *
 * Tapping the card opens the app; tapping the printed strip uses a second
 * deep link. Resources are looked up by name at runtime, so this file does not
 * depend on the generated R class or on the application id / build flavor.
 */
abstract class QuickLaunchWidgetProvider : AppWidgetProvider() {

    protected abstract val layoutName: String
    protected abstract val wideLayoutName: String
    protected abstract val rootViewName: String
    protected abstract val actionViewName: String
    protected abstract val contentDescriptionName: String
    protected abstract val launchUri: String
    protected abstract val actionUri: String

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId, layoutName)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        val minWidth = newOptions.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        val layout = if (minWidth >= WIDE_WIDTH_DP) wideLayoutName else layoutName
        updateWidget(context, appWidgetManager, appWidgetId, layout)
    }

    protected fun viewId(context: Context, name: String): Int =
        context.resources.getIdentifier(name, "id", context.packageName)

    /** Hook for the live text and progress of a concrete widget. */
    protected open fun RemoteViews.applyContent(context: Context, appWidgetId: Int) = Unit

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        layout: String
    ) {
        val layoutId = context.resources.getIdentifier(layout, "layout", context.packageName)
        val rootId = viewId(context, rootViewName)
        val actionId = viewId(context, actionViewName)
        if (layoutId == 0 || rootId == 0) return

        val views = RemoteViews(context.packageName, layoutId)
        views.applyContent(context, appWidgetId)
        views.setContentDescription(
            rootId,
            stringResource(context, contentDescriptionName)
        )
        views.setOnClickPendingIntent(rootId, pendingIntent(context, appWidgetId, launchUri))
        if (actionId != 0) {
            views.setOnClickPendingIntent(
                actionId,
                pendingIntent(context, appWidgetId + ACTION_REQUEST_OFFSET, actionUri)
            )
        }
        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    private fun pendingIntent(context: Context, requestCode: Int, uri: String): PendingIntent {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: return PendingIntent.getActivity(
                context,
                requestCode,
                Intent(),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        intent.action = "es.antonborri.home_widget.action.LAUNCH"
        intent.data = Uri.parse(uri)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun stringResource(context: Context, name: String): String {
        val id = context.resources.getIdentifier(name, "string", context.packageName)
        return if (id == 0) name else context.getString(id)
    }

    private companion object {
        const val WIDE_WIDTH_DP = 180
        const val ACTION_REQUEST_OFFSET = 100_000
    }
}
