package org.noor.noor

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * Native Android Home Screen AppWidget for NOOR Prayer Times & Hijri Calendar (WP-5.1).
 *
 * 100% offline, privacy-first, zero background network calls.
 * Displays the current/next prayer, prayer times overview, and Hijri date.
 */
class PrayerAppWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "FlutterSharedPreferences"

        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val views = RemoteViews(context.packageName, R.layout.prayer_appwidget)

            // Read cached widget preferences set by Flutter
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val prayerTitle = prefs.getString("flutter.widget_prayer_title", "الصلاة القادمة") ?: "الصلاة القادمة"
            val prayerTime = prefs.getString("flutter.widget_prayer_time", "--:--") ?: "--:--"
            val hijriDate = prefs.getString("flutter.widget_hijri_date", "تطبيق نور") ?: "تطبيق نور"

            views.setTextViewText(R.id.widget_prayer_title, prayerTitle)
            views.setTextViewText(R.id.widget_prayer_time, prayerTime)
            views.setTextViewText(R.id.widget_hijri_date, hijriDate)

            // Click pending intent to launch main NOOR app
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
