package com.mohamedwagdy4153.quran.widgets;

import android.appwidget.AppWidgetManager;
import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.view.View;
import android.widget.RemoteViews;

import com.mohamedwagdy4153.quran.R;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

import es.antonborri.home_widget.HomeWidgetProvider;

/**
 * Ayah of the day. The app renders a few days ahead (Flutter has the Mushaf
 * font); this shows the newest picture not after today.
 */
public class AyahWidget extends HomeWidgetProvider {
    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids, SharedPreferences data) {
        RemoteViews v = new RemoteViews(context.getPackageName(), R.layout.widget_ayah);
        String day = pickDay(data.getString("ayah.days", ""));
        Bitmap bitmap = null;
        if (day != null) {
            String path = data.getString("ayah.img." + day, null);
            if (path != null) bitmap = BitmapFactory.decodeFile(path);
        }
        if (bitmap != null) {
            v.setImageViewBitmap(R.id.image, bitmap);
            v.setViewVisibility(R.id.image, View.VISIBLE);
            v.setViewVisibility(R.id.empty, View.GONE);
        } else {
            v.setViewVisibility(R.id.image, View.GONE);
            v.setTextViewText(R.id.empty, "افتح التطبيق مرة عشان تظهر آية اليوم");
            v.setViewVisibility(R.id.empty, View.VISIBLE);
        }
        String key = day == null ? "ayah.link" : "ayah.link." + day;
        v.setOnClickPendingIntent(R.id.root, WidgetLinks.open(context, data, key, "/quran"));
        for (int id : ids) manager.updateAppWidget(id, v);
    }

    /** Newest "yyyyMMdd" in [days] that is not after today, else the oldest. */
    private static String pickDay(String days) {
        if (days.isEmpty()) return null;
        String today = new SimpleDateFormat("yyyyMMdd", Locale.US).format(new Date());
        String best = null, first = null;
        for (String d : days.split(",")) {
            if (first == null || d.compareTo(first) < 0) first = d;
            if (d.compareTo(today) <= 0 && (best == null || d.compareTo(best) > 0)) best = d;
        }
        return best != null ? best : first;
    }
}
