package com.mohamedwagdy4153.adhan_sound;

import android.app.Activity;
import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.database.Cursor;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.media.MediaMetadataRetriever;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.provider.MediaStore;
import android.provider.OpenableColumns;
import android.webkit.MimeTypeMap;

import androidx.annotation.NonNull;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;

/**
 * Copies a picked audio file into MediaStore. The system plays notification
 * sounds itself, so the file has to be readable outside this app, also after
 * a reboot; a MediaStore URI is, and needs no storage permission from API 29.
 */
public class AdhanSoundPlugin implements FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler,
        PluginRegistry.ActivityResultListener {
    private static final int REQUEST = 7341;
    private static final long MAX_BYTES = 30L * 1024 * 1024;

    private final ExecutorService io = Executors.newSingleThreadExecutor();
    private final Handler main = new Handler(Looper.getMainLooper());
    private Context context;
    private MethodChannel channel;
    private ActivityPluginBinding activity;
    private MethodChannel.Result pending;
    private MediaPlayer player;
    private MethodChannel.Result listening;
    private AudioFocusRequest focus;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "warif/adhan_sound");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        stop();
        io.shutdown();
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        String sound = call.argument("sound");
        switch (call.method) {
            case "isSupported":
                result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q);
                break;
            case "pick":
                pick(result);
                break;
            case "import":
                String path = call.argument("path");
                io.execute(() -> {
                    try {
                        File file = new File(path);
                        String uri = (String) importSound(Uri.fromFile(file), file.getName()).get("sound");
                        main.post(() -> result.success(uri));
                    } catch (Exception e) {
                        main.post(() -> result.error("bad_file", e.getMessage(), null));
                    }
                });
                break;
            case "listen":
                listen(call.argument("uri"), call.argument("resource"), result);
                break;
            case "stop":
                stop();
                result.success(null);
                break;
            case "exists":
                io.execute(() -> {
                    boolean ok = exists(sound);
                    main.post(() -> result.success(ok));
                });
                break;
            case "delete":
                io.execute(() -> {
                    try {
                        context.getContentResolver().delete(Uri.parse(sound), null, null);
                    } catch (RuntimeException ignored) {
                        // Already gone, or owned by an earlier install.
                    }
                    main.post(() -> result.success(null));
                });
                break;
            default:
                result.notImplemented();
        }
    }

    private void pick(MethodChannel.Result result) {
        if (activity == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            result.error("unsupported", null, null);
            return;
        }
        if (pending != null) pending.success(null);
        pending = result;
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("audio/*");
        try {
            activity.getActivity().startActivityForResult(intent, REQUEST);
        } catch (RuntimeException e) {
            pending = null;
            result.error("unsupported", e.getMessage(), null);
        }
    }

    @Override
    public boolean onActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode != REQUEST) return false;
        MethodChannel.Result result = pending;
        pending = null;
        if (result == null) return true;
        Uri source = resultCode == Activity.RESULT_OK && data != null ? data.getData() : null;
        if (source == null) {
            result.success(null);
            return true;
        }
        io.execute(() -> {
            try {
                Map<String, Object> picked = importSound(source, displayName(source));
                main.post(() -> result.success(picked));
            } catch (Exception e) {
                main.post(() -> result.error("bad_file", e.getMessage(), null));
            }
        });
        return true;
    }

    /** Plays one recording at a time; [result] completes when it ends or is stopped. */
    private void listen(String uri, String resource, MethodChannel.Result result) {
        stop();
        MediaPlayer p = new MediaPlayer();
        player = p;
        listening = result;
        try {
            AudioAttributes attributes = new AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build();
            p.setAudioAttributes(attributes);
            p.setDataSource(context, Uri.parse(resource == null ? uri
                    : "android.resource://" + context.getPackageName() + "/raw/" + resource));
            p.setOnPreparedListener(ready -> {
                if (player != ready) return;
                takeFocus(attributes);
                ready.start();
            });
            p.setOnCompletionListener(done -> {
                if (player == done) stop();
            });
            p.setOnErrorListener((failed, what, extra) -> {
                if (player == failed) {
                    MethodChannel.Result r = listening;
                    listening = null;
                    stop();
                    if (r != null) r.error("playback", what + "/" + extra, null);
                }
                return true;
            });
            p.prepareAsync();
        } catch (IOException | RuntimeException e) {
            listening = null;
            stop();
            result.error("playback", e.getMessage(), null);
        }
    }

    /** Pauses a running recitation, and stops when another app takes over. */
    private void takeFocus(AudioAttributes attributes) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        focus = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener(change -> {
                    if (change == AudioManager.AUDIOFOCUS_LOSS || change == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) stop();
                }, main)
                .build();
        context.getSystemService(AudioManager.class).requestAudioFocus(focus);
    }

    private void stop() {
        MediaPlayer p = player;
        player = null;
        if (p != null) p.release();
        if (focus != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.getSystemService(AudioManager.class).abandonAudioFocusRequest(focus);
            focus = null;
        }
        MethodChannel.Result r = listening;
        listening = null;
        if (r != null) r.success(null);
    }

    private Map<String, Object> importSound(Uri source, String fileName) throws IOException {
        requireAudio(source);
        ContentResolver resolver = context.getContentResolver();
        int dot = fileName.lastIndexOf('.');
        boolean hasExt = dot > 0 && fileName.length() - dot <= 6;
        String mime = resolver.getType(source);
        String ext = hasExt ? fileName.substring(dot + 1) : MimeTypeMap.getSingleton().getExtensionFromMimeType(mime);

        ContentValues v = new ContentValues();
        v.put(MediaStore.MediaColumns.DISPLAY_NAME,
                "adhan-" + System.currentTimeMillis() + (ext == null ? "" : "." + ext));
        if (mime != null) v.put(MediaStore.MediaColumns.MIME_TYPE, mime);
        v.put(MediaStore.MediaColumns.RELATIVE_PATH, "Alarms/Warif");
        v.put(MediaStore.Audio.AudioColumns.IS_ALARM, 1);
        v.put(MediaStore.MediaColumns.IS_PENDING, 1);
        Uri target = resolver.insert(
                MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), v);
        if (target == null) throw new IOException("MediaStore insert failed");
        try {
            try (InputStream in = resolver.openInputStream(source);
                 OutputStream out = resolver.openOutputStream(target)) {
                if (in == null || out == null) throw new IOException("Cannot open file");
                byte[] buffer = new byte[64 * 1024];
                long total = 0;
                for (int n; (n = in.read(buffer)) > 0; ) {
                    total += n;
                    if (total > MAX_BYTES) throw new IOException("File too large");
                    out.write(buffer, 0, n);
                }
            }
            ContentValues done = new ContentValues();
            done.put(MediaStore.MediaColumns.IS_PENDING, 0);
            resolver.update(target, done, null, null);
        } catch (IOException | RuntimeException e) {
            resolver.delete(target, null, null);
            throw e;
        }
        Map<String, Object> picked = new HashMap<>();
        picked.put("sound", target.toString());
        picked.put("name", hasExt ? fileName.substring(0, dot) : fileName);
        return picked;
    }

    private void requireAudio(Uri source) throws IOException {
        MediaMetadataRetriever r = new MediaMetadataRetriever();
        try {
            r.setDataSource(context, source);
            if (r.extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) == null) {
                throw new IOException("No audio track");
            }
        } catch (RuntimeException e) {
            throw new IOException("Unreadable audio", e);
        } finally {
            r.release();
        }
    }

    private String displayName(Uri source) {
        try (Cursor c = context.getContentResolver().query(
                source, new String[]{OpenableColumns.DISPLAY_NAME}, null, null, null)) {
            if (c != null && c.moveToFirst() && c.getString(0) != null) {
                return c.getString(0);
            }
        }
        return "";
    }

    private boolean exists(String sound) {
        try (InputStream in = context.getContentResolver().openInputStream(Uri.parse(sound))) {
            return in != null;
        } catch (IOException | RuntimeException e) {
            return false;
        }
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        activity = binding;
        binding.addActivityResultListener(this);
    }

    @Override
    public void onDetachedFromActivity() {
        if (activity != null) activity.removeActivityResultListener(this);
        activity = null;
    }

    @Override
    public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
        onAttachedToActivity(binding);
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity();
    }
}
