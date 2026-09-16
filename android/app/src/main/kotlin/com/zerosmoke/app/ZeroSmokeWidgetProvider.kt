package com.zerosmoke.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class ZeroSmokeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.zero_smoke_widget).apply {
                val streakText = widgetData.getString("streak_text", "0 GÜN") ?: "0 GÜN"
                val quoteText = widgetData.getString("quote_text", "Dumanı geride bırak, özgürlüğünü keşfet.") ?: "Dumanı geride bırak, özgürlüğünü keşfet."
                val quoteAuthor = widgetData.getString("quote_author", "ZeroSmoke") ?: "ZeroSmoke"

                setTextViewText(R.id.widget_streak, streakText)
                setTextViewText(R.id.widget_quote, "\"$quoteText\"")
                setTextViewText(R.id.widget_author, "- $quoteAuthor")
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
