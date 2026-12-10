package io.github.marodriguezd.hairwashtracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.LocalDate
import java.time.format.DateTimeParseException
import java.time.temporal.ChronoUnit

/**
 * Renders the home-screen widget from the data the app publishes through
 * home_widget. The provider owns no routine logic: the prediction and the
 * localized texts are composed in Dart, and the only thing re-derived here
 * at render time is the day count between today and the published civil
 * dates, so the relative labels stay honest on the periodic refresh while
 * the app is closed and no Dart code runs. (java.time is available below
 * API 26 through the core library desugaring the app already enables.)
 */
class HairWashWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    appWidgetIds.forEach { widgetId ->
      val views =
          RemoteViews(context.packageName, R.layout.hair_wash_widget).apply {
            // The widget body opens the app; only the button is interactive.
            setOnClickPendingIntent(
                R.id.widget_container,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
            )

            val today = LocalDate.now()
            val lastWash = parseCivilDate(widgetData.getString("last_wash_iso", null))
            val nextWash = parseCivilDate(widgetData.getString("next_wash_iso", null))

            setTextViewText(
                R.id.widget_last_wash_label,
                widgetData.getString("label_last_wash", null)
                    ?: context.getString(R.string.widget_last_wash),
            )
            setTextViewText(
                R.id.widget_last_wash_value,
                lastWashText(context, widgetData, lastWash, today),
            )
            setTextViewText(
                R.id.widget_next_wash_label,
                widgetData.getString("label_next_wash", null)
                    ?: context.getString(R.string.widget_next_wash),
            )
            setTextViewText(
                R.id.widget_next_wash_value,
                nextWashText(context, widgetData, nextWash, today),
            )

            // The button toggles today's wash through the Dart background
            // callback; its label mirrors whether today is already a wash,
            // derived from the raw date so it also flips at midnight.
            val washedToday = lastWash != null && lastWash == today
            setTextViewText(
                R.id.widget_wash_button,
                if (washedToday) {
                  widgetData.getString("washed_today_text", null)
                      ?: context.getString(R.string.widget_washed_today)
                } else {
                  widgetData.getString("wash_today_text", null)
                      ?: context.getString(R.string.widget_wash_today)
                },
            )
            setOnClickPendingIntent(
                R.id.widget_wash_button,
                HomeWidgetBackgroundIntent.getBroadcast(
                    context,
                    Uri.parse("homewidget://wash-today"),
                ),
            )
          }
      appWidgetManager.updateAppWidget(widgetId, views)
    }
  }

  private fun lastWashText(
      context: Context,
      widgetData: SharedPreferences,
      lastWash: LocalDate?,
      today: LocalDate,
  ): String {
    if (lastWash == null) {
      return widgetData.getString("no_washes_text", null)
          ?: context.getString(R.string.widget_no_washes)
    }
    val days = ChronoUnit.DAYS.between(lastWash, today)
    return when {
      days <= 0 ->
          widgetData.getString("today_text", null) ?: context.getString(R.string.widget_today)
      days == 1L ->
          widgetData.getString("yesterday_text", null)
              ?: context.getString(R.string.widget_yesterday)
      else ->
          widgetData.getString("days_ago_template", null)?.replace("{days}", days.toString())
              ?: context.getString(R.string.widget_days_ago, days)
    }
  }

  private fun nextWashText(
      context: Context,
      widgetData: SharedPreferences,
      nextWash: LocalDate?,
      today: LocalDate,
  ): String {
    if (nextWash == null) {
      return widgetData.getString("next_none_text", null)
          ?: context.getString(R.string.widget_keep_logging)
    }
    val days = ChronoUnit.DAYS.between(today, nextWash)
    return when {
      days <= 0 ->
          widgetData.getString("today_text", null) ?: context.getString(R.string.widget_today)
      days == 1L ->
          widgetData.getString("tomorrow_text", null)
              ?: context.getString(R.string.widget_tomorrow)
      else ->
          widgetData.getString("in_days_template", null)?.replace("{days}", days.toString())
              ?: context.getString(R.string.widget_in_days, days)
    }
  }

  /** Published dates are ISO instants anchored at local noon; only their
   * civil date (the first ten characters) is meaningful here. */
  private fun parseCivilDate(raw: String?): LocalDate? {
    if (raw == null || raw.length < 10) return null
    return try {
      LocalDate.parse(raw.substring(0, 10))
    } catch (e: DateTimeParseException) {
      null
    }
  }
}
