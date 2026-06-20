package com.pcool.dailytaskglass

import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import android.net.Uri
import com.pcool.dailytaskglass.R

class TaskWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return TaskWidgetFactory(applicationContext)
    }
}

class TaskWidgetFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {
    private var tasks = mutableListOf<Pair<String, String>>()

    override fun onCreate() {}

    override fun onDataSetChanged() {
        val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        tasks.clear()
        // We look for tasks stored by the Flutter side
        for (i in 0 until 20) { 
            val title = prefs.getString("task_$i", "") ?: ""
            val id = prefs.getString("id_$i", "") ?: ""
            if (title.isNotEmpty() && id.isNotEmpty()) {
                tasks.add(id to title)
            }
        }
    }

    override fun onDestroy() {
        tasks.clear()
    }

    override fun getCount(): Int = tasks.size

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_item)
        
        if (position >= tasks.size) return views
        
        val task = tasks[position]
        views.setTextViewText(R.id.widget_item_text, task.second)

        // Default to unchecked icon for the widget list
        views.setImageViewResource(R.id.widget_item_checkbox, R.drawable.widget_checkbox_off)

        // Unique URI ensures the PendingIntent is treated as distinct for each task
        val fillInIntent = Intent().apply {
            data = Uri.parse("dailyTaskGlass://complete?id=${task.first}")
        }
        
        // Attach click to both the root and the checkbox to be sure it triggers
        views.setOnClickFillInIntent(R.id.widget_item_root, fillInIntent)
        views.setOnClickFillInIntent(R.id.widget_item_checkbox, fillInIntent)

        return views
    }

    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount(): Int = 1
    override fun getItemId(position: Int): Long = position.toLong()
    override fun hasStableIds(): Boolean = true
}
