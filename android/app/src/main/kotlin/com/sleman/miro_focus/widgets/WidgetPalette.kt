package com.sleman.miro_focus.widgets

import android.graphics.Color

/** The app palette, shared by every home-screen tile. */
object WidgetPalette {
    val CANVAS = Color.parseColor("#121211")
    val CARD = Color.parseColor("#1C1B19")
    val ELEVATED = Color.parseColor("#262421")
    val BORDER = Color.parseColor("#312F2B")
    val OUTLINE = Color.parseColor("#7A756D")
    val INK = Color.parseColor("#F3F0EA")
    val MUTED = Color.parseColor("#A29C93")
    val ACCENT = Color.parseColor("#FF9E8D")
    val SUCCESS = Color.parseColor("#3BDB9A")
    val WARNING = Color.parseColor("#F6AA28")

    /** Reads a colour coming from a task's subject, with a safe fallback. */
    fun parse(hex: String?, fallback: Int): Int {
        if (hex.isNullOrBlank()) return fallback
        val value = if (hex.startsWith("#")) hex else "#$hex"
        return try {
            Color.parseColor(value)
        } catch (_: IllegalArgumentException) {
            fallback
        }
    }
}
