# Phase 9 — Engineering audit (verification pending)

Initial CI run 48573676559 (Flutter 3.50.2, Dart 3.14.2) passed dependencies, Android XML, script syntax and resource privacy checks, then failed analysis. The first fix commit d7a555a4b00e2460f1ed9d2c713dc0a0e13a1e95 passed analysis on run 48574268623. Subsequent fixes require their own CI run.

| File / initial analyzer line | Finding | Change |
|---|---|---|
| core/theme.dart:51; home_screen.dart:86; library_screen.dart:71; practice_hub_screen.dart:66; question_views.dart:29; session_screen.dart:172; widgets/common.dart:81,91,117 | Color.a extension collides with native alpha property | Use withValues(alpha: ...) |
| onboarding_screen.dart:41; settings_screen.dart:65 | Context used across async gaps with unrelated mounted guard | Guard captured context |
| practice_hub_screen.dart:3; speak_screen.dart:10 | Unused imports | Remove |
| test/phase3_engine_test.dart:15 | Ambiguous ternary syntax | Add spaces |
| widgets/common.dart:109 | Deprecated TickerMode.of | valuesOf(context).enabled |
| core/quiz.dart, initial question creation and runner | Duplicate normalized vocabulary; unnecessary full-pool shuffle | Distinct initial word text; only widen pool if needed |
| core/progress_store.dart | Negative weak-word limit; unknown storage schema | Clamp limit; reject unsupported schema |
| main.dart, MaterialApp | App rebuilt for every progress write | Select only theme and onboarding changes |
| core/audio.dart | Platform method could hang indefinitely | Bound individual TTS platform calls |
| session_screen.dart, leave and feedback | Deferred route pop may lack scheduled frame; tall feedback panel | Ensure frame, scrollable bounded feedback |
| picture_crop.dart | Invalid geometry; stale previous image | Validate coordinates and page dimensions; disable gapless playback |
| speak_screen.dart | Permission prompt lifecycle interruption; deprecated listen arguments | Cancel on background rather than inactive, bound startup, use SpeechListenOptions |
| app_shell.dart / progress_screen.dart | Date-sensitive progress can become stale | Supply refreshed date |
| test/widget_test.dart; test/phase7_advanced_test.dart | Lazy scrolling assumptions | Open actual settings and scope scroll |
| test/phase9_audit_test.dart | Missing two-size light/dark regression coverage | Add tests at 360x640 and 412x915 plus deduplication |

Local pack audit: ZIP CRC passed; 12 units, 128 topics, 2786 unique IDs, 2023 located entries, 168 WebP files decoded successfully at expected dimensions; 103 repeated normalized word strings (contextual entries retained). Editorial correctness, answer-free crops and every hotspot are not verified.

Flutter 3.50 deprecates the bundled material.dart library. The project retains it to avoid a broad dependency/UI migration before successful verification of the existing application; migrate the entire compatible dependency graph together in a separate validated change. See https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui. Do not treat informational deprecations as compilation errors. No SDK, application ID or signing identity changed.

Outstanding: latest CI analyzer/tests/build, full device accessibility and visual screenshots, speech permissions/offline engine, actual resource-pack Flutter test, release signature, and complete artwork review. Public CI intentionally excludes dictionary assets and private keys. No merge into main.
