package com.zerosmoke.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent

class ZeroSmokeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.zero_smoke_widget).apply {
                val streakText = widgetData.getString("streak_text", "0 Gün 0 Saat") ?: "0 Gün 0 Saat"
                val waterText = widgetData.getString("water_text", "Su: 0.0 / 3.0 L") ?: "Su: 0.0 / 3.0 L"

                setTextViewText(R.id.widget_streak, streakText)
                setTextViewText(R.id.widget_water_text, waterText)

                // 1. Water add background intent
                val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("zerosmoke://add_water")
                )
                setOnClickPendingIntent(R.id.btn_add_water, backgroundIntent)

                // 2. SOS launch intent (opens app to SOS screen)
                val sosIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("zerosmoke://sos")
                )
                setOnClickPendingIntent(R.id.btn_sos, sosIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
