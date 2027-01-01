package com.example.weather_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Shows the latest weather that the app saved with the home_widget plugin. */
class WeatherWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.weather_widget).apply {
                setTextViewText(
                    R.id.widget_location,
                    widgetData.getString("location", null) ?: "Weather",
                )
                setTextViewText(R.id.widget_symbol, widgetData.getString("symbol", null) ?: "")
                setTextViewText(
                    R.id.widget_temperature,
                    widgetData.getString("temperature", null) ?: "--",
                )
                setTextViewText(
                    R.id.widget_condition,
                    widgetData.getString("condition", null) ?: "Open the app to load the weather",
                )
                setTextViewText(R.id.widget_high_low, widgetData.getString("highLow", null) ?: "")
                setTextViewText(R.id.widget_updated, widgetData.getString("updated", null) ?: "")
                // Tapping the widget opens the app.
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
