package com.mohamedwagdy4153.quran.widgets;

import android.app.PendingIntent;
import android.content.Context;
import android.content.SharedPreferences;
import android.net.Uri;

import com.ryanheise.audioservice.AudioServiceActivity;

import es.antonborri.home_widget.HomeWidgetLaunchIntent;

/** Opens the app at the screen a widget link points to. */
final class WidgetLinks {
    private WidgetLinks() {}

    static PendingIntent open(Context context, SharedPreferences data, String key, String fallbackRoute) {
        String link = data.getString(key, null);
        if (link == null) {
            link = "quranapp://open?to=" + Uri.encode(fallbackRoute) + "&homeWidget";
        }
        return HomeWidgetLaunchIntent.INSTANCE.getActivity(context, AudioServiceActivity.class, Uri.parse(link));
    }
}
