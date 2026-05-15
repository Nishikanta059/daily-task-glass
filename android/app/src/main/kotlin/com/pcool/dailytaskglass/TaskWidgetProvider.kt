package com.pcool.dailytaskglass

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import android.os.Build
import android.graphics.Color
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetBackgroundReceiver
import com.pcool.dailytaskglass.R

class TaskWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.task_widget).apply {
                // Apply custom background color if set
                val bgColorHex = widgetData.getString("widget_bg_color", "#FFFFFF")
                try {
                    setInt(R.id.widget_root, "setBackgroundColor", Color.parseColor(bgColorHex))
                } catch (e: Exception) {
                    // Fallback to white if parsing fails
                    setInt(R.id.widget_root, "setBackgroundColor", Color.WHITE)
                }

                // Check if any tasks exist in the widget data
                val firstTask = widgetData.getString("task_0", "")
                val hasTasks = !firstTask.isNullOrEmpty()

                if (!hasTasks) {
                    setViewVisibility(R.id.widget_empty_text, android.view.View.VISIBLE)
                    setViewVisibility(R.id.widget_list, android.view.View.GONE)
                } else {
                    setViewVisibility(R.id.widget_empty_text, android.view.View.GONE)
                    setViewVisibility(R.id.widget_list, android.view.View.VISIBLE)
                    
                    // Setup the RemoteViewsService to provide data for the ListView
                    val intent = Intent(context, TaskWidgetService::class.java).apply {
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                        data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
                    }
                    setRemoteAdapter(R.id.widget_list, intent)
                    
                    // Setup the background intent for item clicks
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

                // Open the app when the widget title is clicked
                val appIntent = Intent(context, MainActivity::class.java)
                val appPendingIntent = PendingIntent.getActivity(
                    context, 
                    0, 
                    appIntent, 
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_title, appPendingIntent)
            }
            
            appWidgetManager.updateAppWidget(appWidgetId, views)
            // Force a data refresh for the list view
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_list)
        }
    }
}
