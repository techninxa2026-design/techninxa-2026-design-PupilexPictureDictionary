package com.cytech.pupliex;

import android.Manifest;
import android.annotation.TargetApi;
import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.speech.RecognitionListener;
import android.speech.RecognitionSupport;
import android.speech.RecognitionSupportCallback;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

/** Dedicated Android on-device recognizer only. Never falls back to a generic
 * recognition service. Unsupported devices/models retain text-based practice. */
final class LocalSpeechBridge {
    private static final String CHANNEL = "pupilex/local_speech";
    private static final int PERMISSION = 8472;
    private static final List<String> CANDIDATES = Arrays.asList("en_US", "bn_BD", "es_ES");
    private final Activity activity;
    private final MethodChannel channel;
    private MethodChannel.Result permissionResult;
    private SpeechRecognizer recognizer;
    private int activeId = -1;
    private boolean closed = false;

    LocalSpeechBridge(Activity activity, BinaryMessenger messenger) {
        this.activity = activity;
        channel = new MethodChannel(messenger, CHANNEL);
        channel.setMethodCallHandler(this::handle);
    }

    private boolean supported() {
        if (closed || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return false;
        try {
            return SpeechRecognizer.isOnDeviceRecognitionAvailable(activity);
        } catch (RuntimeException e) {
            return false;
        }
    }

    private boolean permitted() {
        return activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO)
                == PackageManager.PERMISSION_GRANTED;
    }

    private void handle(MethodCall call, MethodChannel.Result result) {
        switch (call.method) {
            case "initialize":
                if (!supported() || permissionResult != null) {
                    result.success(false);
                } else if (permitted()) {
                    result.success(true);
                } else {
                    permissionResult = result;
                    try {
                        activity.requestPermissions(new String[] {Manifest.permission.RECORD_AUDIO}, PERMISSION);
                    } catch (RuntimeException e) {
                        permissionResult = null;
                        result.success(false);
                    }
                }
                break;
            case "locales":
                // Candidate target languages, not proof of installed models.
                // A listen request checks local model availability below.
                result.success(supported() && permitted() ? CANDIDATES : Collections.emptyList());
                break;
            case "listen":
                Integer id = call.argument("attempt");
                String locale = call.argument("locale");
                if (id == null || id < 0 || !CANDIDATES.contains(locale) || !supported() || !permitted()) {
                    result.success(false);
                    return;
                }
                cancelActive();
                result.success(start(id, locale));
                break;
            case "cancel":
                if (call.arguments instanceof Number && ((Number) call.arguments).intValue() == activeId) {
                    cancelActive();
                }
                result.success(null);
                break;
            default:
                result.notImplemented();
        }
    }

    boolean onRequestPermissionsResult(int requestCode) {
        if (requestCode != PERMISSION) return false;
        final MethodChannel.Result pending = permissionResult;
        permissionResult = null;
        if (pending != null) pending.success(supported() && permitted());
        return true;
    }

    @TargetApi(Build.VERSION_CODES.S)
    private boolean start(int id, String locale) {
        if (!supported() || !permitted()) return false;
        try {
            final SpeechRecognizer local = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity);
            recognizer = local;
            activeId = id;
            local.setRecognitionListener(new Listener(local, id));
            final Intent intent = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale.replace('_', '-'));
            intent.putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true);
            intent.putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1);
            intent.putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                SupportCheck.start(this, local, id, intent, locale);
            } else {
                // API 31–32 has no model-support query. The dedicated local
                // service itself must succeed or report unavailable.
                local.startListening(intent);
            }
            return true;
        } catch (RuntimeException e) {
            cancelActive();
            return false;
        }
    }

    /** Keep API 33-only types isolated for Android 12 runtime compatibility. */
    @TargetApi(Build.VERSION_CODES.TIRAMISU)
    private static final class SupportCheck {
        static void start(LocalSpeechBridge bridge, SpeechRecognizer local, int id,
                          Intent intent, String requested) {
            local.checkRecognitionSupport(intent, bridge.activity.getMainExecutor(),
                new RecognitionSupportCallback() {
                    @Override public void onSupportResult(RecognitionSupport support) {
                        if (!bridge.current(local, id)) return;
                        String installed = choose(support.getInstalledOnDeviceLanguages(), requested);
                        if (installed == null) {
                            bridge.fail(local, id);
                            return;
                        }
                        try {
                            intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE, installed);
                            local.startListening(intent);
                        } catch (RuntimeException e) {
                            bridge.fail(local, id);
                        }
                    }
                    @Override public void onError(int error) {
                        bridge.fail(local, id);
                    }
                });
        }

        private static String choose(List<String> installed, String requested) {
            if (installed == null) return null;
            String wanted = requested.replace('_', '-');
            String language = Locale.forLanguageTag(wanted).getLanguage();
            String sameLanguage = null;
            for (String item : installed) {
                if (item == null) continue;
                String tag = item.replace('_', '-');
                if (tag.equalsIgnoreCase(wanted)) return tag;
                if (sameLanguage == null && Locale.forLanguageTag(tag).getLanguage().equals(language)) {
                    sameLanguage = tag;
                }
            }
            return sameLanguage;
        }
    }

    private boolean current(SpeechRecognizer local, int id) {
        return !closed && recognizer == local && activeId == id;
    }

    private void event(int id, String kind, Object value) {
        if (closed) return;
        Map<String, Object> payload = new HashMap<>();
        payload.put("attempt", id);
        payload.put("kind", kind);
        payload.put("value", value);
        channel.invokeMethod("event", payload);
    }

    private void fail(SpeechRecognizer local, int id) {
        if (!current(local, id)) return;
        event(id, "error", "recognition_unavailable");
        cancelActive();
    }

    private final class Listener implements RecognitionListener {
        private final SpeechRecognizer local;
        private final int id;
        Listener(SpeechRecognizer local, int id) { this.local = local; this.id = id; }
        @Override public void onReadyForSpeech(Bundle params) {}
        @Override public void onBeginningOfSpeech() {}
        @Override public void onRmsChanged(float rmsdB) {
            if (current(local, id) && Float.isFinite(rmsdB)) event(id, "level", (double) rmsdB);
        }
        @Override public void onBufferReceived(byte[] buffer) {}
        @Override public void onEndOfSpeech() {}
        @Override public void onError(int error) { fail(local, id); }
        @Override public void onResults(Bundle results) {
            if (!current(local, id)) return;
            event(id, "final", first(results));
            cancelActive();
        }
        @Override public void onPartialResults(Bundle results) {
            if (current(local, id)) event(id, "partial", first(results));
        }
        @Override public void onEvent(int eventType, Bundle params) {}
        private String first(Bundle results) {
            ArrayList<String> texts = results == null ? null
                    : results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
            return texts == null || texts.isEmpty() || texts.get(0) == null ? "" : texts.get(0);
        }
    }

    void cancelActive() {
        final SpeechRecognizer old = recognizer;
        recognizer = null;
        activeId = -1;
        if (old != null) {
            try { old.cancel(); } catch (RuntimeException ignored) {}
            try { old.destroy(); } catch (RuntimeException ignored) {}
        }
    }

    void close() {
        closed = true;
        cancelActive();
        if (permissionResult != null) {
            permissionResult.success(false);
            permissionResult = null;
        }
        channel.setMethodCallHandler(null);
    }
}
