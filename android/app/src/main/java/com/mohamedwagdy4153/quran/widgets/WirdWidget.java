package com.mohamedwagdy4153.quran.widgets;

import android.appwidget.AppWidgetManager;
import android.content.Context;
import android.content.SharedPreferences;
import android.widget.RemoteViews;

import com.mohamedwagdy4153.quran.R;

import org.json.JSONObject;

import es.antonborri.home_widget.HomeWidgetProvider;

/** Today's khatma wird (key "wird"), or an invitation to start one. */
public class WirdWidget extends HomeWidgetProvider {
    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids, SharedPreferences data) {
        RemoteViews v = new RemoteViews(context.getPackageName(), R.layout.widget_wird);
        String title = "ختمة القرآن", line = "ابدأ ختمة", sub = "اختر المدة ليُقسَّم المصحف إلى أوراد يومية";
        int progress = 0;
        try {
            String json = data.getString("wird", null);
            if (json != null) {
                JSONObject o = new JSONObject(json);
                title = o.getString("title");
                line = o.getString("line");
                sub = o.getString("sub");
                progress = o.getInt("progress");
            }
        } catch (Exception ignored) {
            // Keep the invitation.
        }
        v.setTextViewText(R.id.title, title);
        v.setTextViewText(R.id.line, line);
        v.setTextViewText(R.id.sub, sub);
        v.setProgressBar(R.id.progress, 100, progress, false);
        v.setOnClickPendingIntent(R.id.root, WidgetLinks.open(context, data, "wird.link", "/quran/khatma"));
        for (int id : ids) manager.updateAppWidget(id, v);
    }
}
