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
                val tasks = mutableListOf<Pair<String, String>>()
                for (i in 0 until 5) {
                    val title = widgetData.getString("task_$i", "") ?: ""
                    val id = widgetData.getString("id_$i", "") ?: ""
                    if (title.isNotEmpty()) {
                        tasks.add(Pair(id, title))
                    }
                }

                if (tasks.isEmpty()) {
                    setViewVisibility(R.id.widget_empty_text, android.view.View.VISIBLE)
                    setViewVisibility(R.id.widget_tasks_container, android.view.View.GONE)
                } else {
                    setViewVisibility(R.id.widget_empty_text, android.view.View.GONE)
                    setViewVisibility(R.id.widget_tasks_container, android.view.View.VISIBLE)
                    
                    removeAllViews(R.id.widget_tasks_container)
                    for (task in tasks) {
                        val taskRow = RemoteViews(context.packageName, R.layout.widget_item)
                        taskRow.setTextViewText(R.id.widget_item_text, task.second)
                        
                        // Handle tap on checkbox/row to complete task
                        val intent = HomeWidgetBackgroundIntent.getBroadcast(
                            context,
                            Uri.parse("homeWidgetExample://complete?id=${task.first}")
                        )
                        taskRow.setOnClickPendingIntent(R.id.widget_item_checkbox, intent)
                        
                        addView(R.id.widget_tasks_container, taskRow)
                    }
                }

                // Intent to open the app when clicking the title
                val appIntent = Intent(context, MainActivity::class.java)
                val appPendingIntent = PendingIntent.getActivity(context, 0, appIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
                setOnClickPendingIntent(R.id.widget_title, appPendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
