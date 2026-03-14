package com.example.untitled

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

class TaskWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.task_widget).apply {
                val hasTasks = widgetData.getString("task_0", "")?.isNotEmpty() ?: false

                if (!hasTasks) {
                    setViewVisibility(R.id.widget_empty_text, android.view.View.VISIBLE)
                    setViewVisibility(R.id.widget_list, android.view.View.GONE)
                } else {
                    setViewVisibility(R.id.widget_empty_text, android.view.View.GONE)
                    setViewVisibility(R.id.widget_list, android.view.View.VISIBLE)
                    
                    // Set up the intent that starts the TaskWidgetService, which will
                    // provide the views for this collection.
                    val intent = Intent(context, TaskWidgetService::class.java).apply {
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                        data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
                    }
                    setRemoteAdapter(R.id.widget_list, intent)
                    
                    // Set up the PendingIntent template for the list items
                    val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(
                        context,
                        Uri.parse("homeWidgetExample://complete")
                    )
                    setPendingIntentTemplate(R.id.widget_list, backgroundIntent)
                }

                // Intent to open the app when clicking the title
                val appIntent = Intent(context, MainActivity::class.java)
                val appPendingIntent = PendingIntent.getActivity(context, 0, appIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
                setOnClickPendingIntent(R.id.widget_title, appPendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_list)
        }
    }
}
