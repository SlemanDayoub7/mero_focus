package com.sleman.miro_focus.widgets

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Small geometric charts rendered into the image slots of the report tiles.
 * Everything is drawn from the values pushed by the app: no external artwork.
 */
object WidgetCharts {

    fun gantt(context: Context, segments: JSONArray): Bitmap {
        val width = dp(context, 290)
        val height = dp(context, 78)
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val grid = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = WidgetPalette.BORDER
            strokeWidth = dp(context, 1).toFloat()
        }
        for (step in 0..4) {
            val x = (width - 1) * step / 4f
            canvas.drawLine(x, 0f, x, height.toFloat(), grid)
        }
        canvas.drawLine(0f, height / 2f, width.toFloat(), height / 2f, grid)

        val bar = Paint(Paint.ANTI_ALIAS_FLAG)
        val radius = dp(context, 3).toFloat()
        val barHeight = dp(context, 12).toFloat()
        for (index in 0 until segments.length()) {
            val item = segments.optJSONObject(index) ?: continue
            val start = item.optInt("start", 0).coerceIn(0, 1440)
            val duration = item.optInt("duration", 0).coerceIn(0, 1440 - start)
            if (duration <= 0) continue
            val left = width * start / 1440f
            val right = width * (start + duration) / 1440f
            val row = index % 3
            val top = dp(context, 6) + row * dp(context, 20)
            bar.color = WidgetPalette.parse(
                item.optString("color"),
                if (row == 0) WidgetPalette.ACCENT else WidgetPalette.SUCCESS,
            )
            canvas.drawRoundRect(
                RectF(left, top.toFloat(), max(left + dp(context, 3), right), top + barHeight),
                radius,
                radius,
                bar,
            )
        }
        return bitmap
    }

    fun week(context: Context, days: JSONArray): Bitmap {
        val width = dp(context, 180)
        val height = dp(context, 130)
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val axis = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = WidgetPalette.BORDER
            strokeWidth = dp(context, 1).toFloat()
        }
        val bottom = height - dp(context, 22)
        canvas.drawLine(0f, bottom.toFloat(), width.toFloat(), bottom.toFloat(), axis)

        val values = (0 until days.length()).map { index ->
            days.optJSONObject(index)?.optInt("minutes", 0) ?: 0
        }
        val maximum = max(1, values.maxOrNull() ?: 1)
        val slot = width / 7f
        val barWidth = slot * 0.55f
        val bar = Paint(Paint.ANTI_ALIAS_FLAG)
        val label = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = WidgetPalette.MUTED
            textSize = dp(context, 9).toFloat()
            textAlign = Paint.Align.CENTER
        }

        for (index in 0 until 7) {
            val item = days.optJSONObject(index) ?: JSONObject()
            val minutes = values.getOrElse(index) { 0 }
            val barHeight = (bottom - dp(context, 6)) * minutes / maximum
            val center = slot * index + slot / 2f
            bar.color = if (item.optBoolean("today")) {
                WidgetPalette.ACCENT
            } else if (minutes > 0) {
                WidgetPalette.OUTLINE
            } else {
                WidgetPalette.BORDER
            }
            canvas.drawRoundRect(
                RectF(
                    center - barWidth / 2f,
                    (bottom - barHeight).toFloat(),
                    center + barWidth / 2f,
                    bottom.toFloat(),
                ),
                dp(context, 2).toFloat(),
                dp(context, 2).toFloat(),
                bar,
            )
            canvas.drawText(
                item.optString("label", ""),
                center,
                height - dp(context, 6).toFloat(),
                label,
            )
        }
        return bitmap
    }

    fun month(context: Context, days: JSONArray): Bitmap {
        val width = dp(context, 300)
        val height = dp(context, 130)
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val bottom = height - dp(context, 4)
        val values = (0 until days.length()).map { index ->
            days.optJSONObject(index)?.optInt("minutes", 0) ?: 0
        }
        val maximum = max(1, values.maxOrNull() ?: 1)
        val slot = width / max(1, days.length()).toFloat()
        val barWidth = max(dp(context, 2), (slot * 0.65f).roundToInt()).toFloat()
        val bar = Paint(Paint.ANTI_ALIAS_FLAG)

        for (index in 0 until days.length()) {
            val item = days.optJSONObject(index) ?: continue
            val minutes = values[index]
            val barHeight = (bottom - dp(context, 6)) * minutes / maximum
            val center = slot * index + slot / 2f
            bar.color = when {
                item.optBoolean("today") -> WidgetPalette.ACCENT
                minutes > 0 -> WidgetPalette.SUCCESS
                else -> WidgetPalette.BORDER
            }
            canvas.drawRoundRect(
                RectF(
                    center - barWidth / 2f,
                    (bottom - barHeight).toFloat(),
                    center + barWidth / 2f,
                    bottom.toFloat(),
                ),
                dp(context, 1).toFloat(),
                dp(context, 1).toFloat(),
                bar,
            )
        }
        return bitmap
    }

    private fun dp(context: Context, value: Int): Int =
        (value * context.resources.displayMetrics.density).roundToInt()
}
