package com.example.untitled

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import android.os.Build
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetBackgroundReceiver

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
                    
                    val intent = Intent(context, TaskWidgetService::class.java).apply {
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                        data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
                    }
                    setRemoteAdapter(R.id.widget_list, intent)
                    
                    // Manually create the background intent to ensure it's MUTABLE
                    // This is required for ListView fillInIntent to work on Android 12+
                    val baseIntent = Intent(context, HomeWidgetBackgroundReceiver::class.java).apply {
                        action = "es.antonborri.home_widget.action.BACKGROUND"
                    }
                    
                    val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
                    } else {
                        PendingIntent.FLAG_UPDATE_CURRENT
                    }
                    
                    val backgroundIntent = PendingIntent.getBroadcast(context, 0, baseIntent, flags)
                    setPendingIntentTemplate(R.id.widget_list, backgroundIntent)
                }

                val appIntent = Intent(context, MainActivity::class.java)
                val appPendingIntent = PendingIntent.getActivity(context, 0, appIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
                setOnClickPendingIntent(R.id.widget_title, appPendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_list)
        }
    }
}
