package com.cytech.pupliex;

import android.media.AudioAttributes;
import android.media.SoundPool;
import android.os.SystemClock;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private LocalSpeechBridge localSpeech;
    private SoundPool feedbackPool;
    private MethodChannel feedbackChannel;
    private final Map<String, Integer> cues = new HashMap<>();
    private final Set<Integer> loaded = new HashSet<>();
    private long lastTap = 0;

    @Override
    public void configureFlutterEngine(FlutterEngine engine) {
        super.configureFlutterEngine(engine);
        localSpeech = new LocalSpeechBridge(this, engine.getDartExecutor().getBinaryMessenger());
        feedbackPool = new SoundPool.Builder()
            .setMaxStreams(2)
            .setAudioAttributes(new AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build())
            .build();
        feedbackPool.setOnLoadCompleteListener((pool, id, status) -> {
            if (pool == feedbackPool && status == 0) loaded.add(id);
        });
        cues.put("tap", feedbackPool.load(this, R.raw.pupilex_tap, 1));
        cues.put("correct", feedbackPool.load(this, R.raw.pupilex_correct, 1));
        cues.put("retry", feedbackPool.load(this, R.raw.pupilex_retry, 1));
        feedbackChannel = new MethodChannel(engine.getDartExecutor().getBinaryMessenger(), "pupilex/ui_feedback");
        feedbackChannel.setMethodCallHandler((call, result) -> {
            if (!"play".equals(call.method)) { result.notImplemented(); return; }
            String cue = call.arguments instanceof String ? (String) call.arguments : "";
            Integer id = cues.get(cue);
            SoundPool pool = feedbackPool;
            if (pool == null || id == null || !loaded.contains(id)) { result.success(false); return; }
            long now = SystemClock.elapsedRealtime();
            if ("tap".equals(cue) && now - lastTap < 55) { result.success(true); return; }
            if ("tap".equals(cue)) lastTap = now;
            result.success(pool.play(id, 0.58f, 0.58f, "tap".equals(cue) ? 1 : 2, 0, 1.0f) != 0);
        });
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (localSpeech != null && localSpeech.onRequestPermissionsResult(requestCode)) return;
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
    }

    @Override
    protected void onPause() {
        if (localSpeech != null) localSpeech.cancelActive();
        super.onPause();
    }

    @Override
    public void cleanUpFlutterEngine(FlutterEngine engine) {
        if (localSpeech != null) localSpeech.close();
        localSpeech = null;
        if (feedbackChannel != null) feedbackChannel.setMethodCallHandler(null);
        feedbackChannel = null;
        if (feedbackPool != null) feedbackPool.release();
        feedbackPool = null;
        cues.clear();
        loaded.clear();
        lastTap = 0;
        super.cleanUpFlutterEngine(engine);
    }
}
