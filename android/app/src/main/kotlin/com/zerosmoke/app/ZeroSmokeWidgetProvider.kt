package com.zerosmoke.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

class ZeroSmokeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.zero_smoke_widget).apply {
                val smokeTime = widgetData.getString("smoke_time", "0 Gün 0 Saat") ?: "0 Gün 0 Saat"
                val waterLevel = widgetData.getString("water_level", "Su: 0.0 / 3.0 L") ?: "Su: 0.0 / 3.0 L"

                setTextViewText(R.id.widget_streak, smokeTime)
                setTextViewText(R.id.widget_water_text, waterLevel)

                // Background Action for '+' button
                val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("zerosmoke://add_water")
                )
                setOnClickPendingIntent(R.id.btn_add_water, backgroundIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
