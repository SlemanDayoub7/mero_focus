package com.sleman.miro_focus.widgets

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.graphics.Bitmap
import android.os.Build
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import kotlin.reflect.KClass

/**
 * Base class of the home-screen widgets.
 *
 * Tapping the card opens the app; tapping an optional printed pill uses a
 * second deep link. Resources are looked up by name at runtime, so this file
 * does not depend on the generated R class or on the application id / build
 * flavor.
 */
abstract class QuickLaunchWidgetProvider : AppWidgetProvider() {

    protected abstract val layoutName: String

    /** Compact layout, used until the launcher gives the tile more width. */
    protected open val compactLayoutName: String get() = layoutName

    /** Roomier layout for wide tiles; widgets opt in by overriding this. */
    protected open val wideLayoutName: String get() = layoutName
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
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            updateWidget(context, appWidgetManager, appWidgetId, layoutFor(options))
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        updateWidget(context, appWidgetManager, appWidgetId, layoutFor(newOptions))
    }

    private fun layoutFor(options: Bundle): String {
        val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        return if (minWidth >= WIDE_WIDTH_DP) wideLayoutName else compactLayoutName
    }

    protected fun viewId(context: Context, name: String): Int =
        context.resources.getIdentifier(name, "id", context.packageName)

    /** Hook for the live text and progress of a concrete widget. */
    protected open fun RemoteViews.applyContent(context: Context, appWidgetId: Int) = Unit

    /** Hook for widgets that add an adapter, extra click targets or empty views. */
    protected open fun RemoteViews.applyExtra(context: Context, appWidgetId: Int) = Unit

    /** Sets [text] on [view] when the id exists in the current layout. */
    protected fun RemoteViews.setText(context: Context, view: String, text: String) {
        val id = viewId(context, view)
        if (id != 0) setTextViewText(id, text)
    }

    /** Prefers a label pushed by the app, falling back to the resource string. */
    protected fun RemoteViews.setLabel(
        context: Context,
        view: String,
        textKey: String,
        fallbackResource: String
    ) {
        setText(
            context,
            view,
            WidgetData.string(context, textKey, stringResource(context, fallbackResource)),
        )
    }

    protected fun stringResource(context: Context, name: String): String {
        val id = context.resources.getIdentifier(name, "string", context.packageName)
        return if (id == 0) name else context.getString(id)
    }

    protected fun drawableId(context: Context, name: String): Int =
        context.resources.getIdentifier(name, "drawable", context.packageName)

    protected fun RemoteViews.setImage(context: Context, view: String, drawable: String) {
        val id = viewId(context, view)
        if (id != 0) setImageViewResource(id, drawableId(context, drawable))
    }

    protected fun RemoteViews.setBitmap(context: Context, view: String, bitmap: Bitmap) {
        val id = viewId(context, view)
        if (id != 0) setImageViewBitmap(id, bitmap)
    }

    /** Opens a configuration activity bound to one widget instance. */
    protected fun configPendingIntent(
        context: Context,
        activity: KClass<out android.app.Activity>,
        appWidgetId: Int,
    ): PendingIntent {
        val intent = Intent(context, activity.java)
        intent.putExtra(EXTRA_APP_WIDGET_ID, appWidgetId)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_MUTABLE
        } else {
            0
        }
        return PendingIntent.getActivity(
            context,
            appWidgetId + CONFIG_REQUEST_OFFSET,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or mutable,
        )
    }

    protected fun updateWidget(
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
        views.applyExtra(context, appWidgetId)
        // The widget follows the in-app language, not the launcher locale.
        val rtlFallback = if (
            context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL
        ) 1 else 0
        val rtl = WidgetData.int(context, WidgetData.IS_RTL, rtlFallback) == 1
        views.setInt(
            rootId,
            "setLayoutDirection",
            if (rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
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

    protected fun pendingIntent(
        context: Context,
        requestCode: Int,
        uri: String,
    ): PendingIntent {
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

    /** Mutable template for a collection row: each row fills in its own URI. */
    protected fun collectionTemplatePendingIntent(
        context: Context,
        requestCode: Int,
    ): PendingIntent {
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent()
        intent.action = "es.antonborri.home_widget.action.LAUNCH"
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_MUTABLE
        } else {
            0
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or mutable
        )
    }

    companion object {
        const val EXTRA_APP_WIDGET_ID = "appWidgetId"
        private const val WIDE_WIDTH_DP = 200
        private const val ACTION_REQUEST_OFFSET = 100_000
        private const val CONFIG_REQUEST_OFFSET = 500_000
    }
}
