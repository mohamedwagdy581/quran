package com.mohamedwagdy4153.quran.widgets;

import android.appwidget.AppWidgetManager;
import android.content.Context;
import android.content.SharedPreferences;
import android.view.View;
import android.widget.RemoteViews;

import com.mohamedwagdy4153.quran.R;

import org.json.JSONArray;
import org.json.JSONObject;

import es.antonborri.home_widget.HomeWidgetProvider;

/**
 * Next prayer and the day's times. The app sends 7 days of pre-formatted
 * times (key "prayer"); this picks the first one still ahead.
 */
public class NextPrayerWidget extends HomeWidgetProvider {
    private static final int[] NAMES = {R.id.name0, R.id.name1, R.id.name2, R.id.name3, R.id.name4, R.id.name5};
    private static final int[] TIMES = {R.id.time0, R.id.time1, R.id.time2, R.id.time3, R.id.time4, R.id.time5};
    private static final int[] COLS = {R.id.col0, R.id.col1, R.id.col2, R.id.col3, R.id.col4, R.id.col5};

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids, SharedPreferences data) {
        RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.widget_next_prayer);
        bind(context, views, data.getString("prayer", null));
        views.setOnClickPendingIntent(R.id.root, WidgetLinks.open(context, data, "prayer.link", "/prayer"));
        for (int id : ids) manager.updateAppWidget(id, views);
    }

    private static void bind(Context context, RemoteViews v, String json) {
        try {
            if (json == null) throw new IllegalStateException("no location");
            JSONObject root = new JSONObject(json);
            JSONArray items = root.getJSONArray("items");
            long now = System.currentTimeMillis();
            int next = -1;
            for (int i = 0; i < items.length(); i++) {
                JSONObject it = items.getJSONObject(i);
                if (it.getBoolean("adhan") && it.getLong("at") > now) {
                    next = i;
                    break;
                }
            }
            if (next < 0) {
                showEmpty(v, "افتح التطبيق عشان نحدّث المواقيت");
                return;
            }
            JSONObject n = items.getJSONObject(next);
            v.setTextViewText(R.id.city, root.getString("city"));
            v.setTextViewText(R.id.next_name, n.getString("name"));
            v.setTextViewText(R.id.next_time, n.getString("time"));

            int day = n.getInt("day");
            int col = 0;
            for (int i = 0; i < items.length() && col < NAMES.length; i++) {
                JSONObject it = items.getJSONObject(i);
                if (it.getInt("day") != day) continue;
                boolean isNext = i == next;
                v.setTextViewText(NAMES[col], it.getString("name"));
                v.setTextViewText(TIMES[col], it.getString("time"));
                int color = context.getColor(isNext ? R.color.widget_cream : R.color.widget_text);
                v.setTextColor(TIMES[col], color);
                v.setTextColor(NAMES[col], context.getColor(isNext ? R.color.widget_cream : R.color.widget_muted));
                v.setInt(COLS[col], "setBackgroundResource", isNext ? R.drawable.widget_chip_bg : 0);
                col++;
            }
            v.setViewVisibility(R.id.empty, View.GONE);
            v.setViewVisibility(R.id.row, View.VISIBLE);
            v.setViewVisibility(R.id.next_name, View.VISIBLE);
            v.setViewVisibility(R.id.next_time, View.VISIBLE);
        } catch (Exception e) {
            showEmpty(v, "حدد مكانك من التطبيق عشان نعرض المواقيت");
        }
    }

    private static void showEmpty(RemoteViews v, String message) {
        v.setTextViewText(R.id.city, "");
        v.setTextViewText(R.id.empty, message);
        v.setViewVisibility(R.id.empty, View.VISIBLE);
        v.setViewVisibility(R.id.row, View.GONE);
        v.setViewVisibility(R.id.next_name, View.GONE);
        v.setViewVisibility(R.id.next_time, View.GONE);
    }
}
