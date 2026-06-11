package com.akenpro.cards

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class AkenProWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.akenpro_widget).apply {
                val title = widgetData.getString("goal_title", "AkenPro Cards")
                val progress = widgetData.getString("goal_progress", "0%")
                val countdown = widgetData.getString("goal_countdown", "Set your goal")

                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_progress, progress)
                setTextViewText(R.id.widget_countdown, countdown)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
