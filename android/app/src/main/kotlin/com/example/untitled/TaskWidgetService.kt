package com.example.untitled

import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import android.net.Uri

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
        for (i in 0 until 20) { 
            val title = prefs.getString("task_$i", "") ?: ""
            val id = prefs.getString("id_$i", "") ?: ""
            if (title.isNotEmpty() && id.isNotEmpty()) {
                tasks.add(Pair(id, title))
            }
        }
    }

    override fun onDestroy() {
        tasks.clear()
    }

    override fun getCount(): Int = tasks.size

    override fun getViewAt(position: Int): RemoteViews {
        if (position >= tasks.size) return RemoteViews(context.packageName, R.layout.widget_item)
        
        val task = tasks[position]
        val views = RemoteViews(context.packageName, R.layout.widget_item)
        views.setTextViewText(R.id.widget_item_text, task.second)

        // Ensure the checkbox shows as "off" for all tasks in the list (since we only show incomplete ones)
        views.setImageViewResource(R.id.widget_item_checkbox, R.drawable.widget_checkbox_off)

        // Set up the click intent for this specific item
        // The URI must be unique for each item to ensure PendingIntent correctly carries the data
        val fillInIntent = Intent().apply {
            data = Uri.parse("homeWidgetExample://complete?id=${task.first}")
        }
        
        // Apply to the root and components to ensure the click is caught
        views.setOnClickFillInIntent(R.id.widget_item_root, fillInIntent)
        views.setOnClickFillInIntent(R.id.widget_item_checkbox, fillInIntent)
        views.setOnClickFillInIntent(R.id.widget_item_text, fillInIntent)

        return views
    }

    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount(): Int = 1
    override fun getItemId(position: Int): Long = position.toLong()
    override fun hasStableIds(): Boolean = true
}
