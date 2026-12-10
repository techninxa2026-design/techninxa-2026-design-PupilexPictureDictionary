# Phase 4 — Exercise widgets

Three complete implementation files are added: common.dart, picture_crop.dart and question_views.dart. The uploaded widgets were reviewed and adapted to the Phase 3 engine, not installed unchanged.

## Integration contract for Phase 5
Place buildQuestionView(q, onDone, builder: engine, onUnavailable: skip, attemptKey: uniqueAttempt, enabled: acceptingInput) inside the session's bounded vertical scroll view. Use a fresh attempt key for every question/retry. onDone is called once per attempt; onUnavailable is mutually exclusive with it. The session runner must implement an ungraded skip/replacement rather than recording an incorrect answer. No XP or mastery is changed in the view.

All seven modes use one private state machine. Listening is always text-choice, picture choices require all images to decode, spelling requires a usable approved picture or a successfully requested audio cue, scene taps use the engine's exact normalized-distance validation, and true/false compares against the shown statement. A voice failure may be retried or skipped. The TTS platform response indicates the request was accepted, not proof that the student heard it.

The image widget clips a window around the hotspot using the original aspect ratio. It does not synthesize an object from the topic emoji when a crop is unavailable. A hotspot-derived rectangle is an approximation, not a segmentation mask. The Phase 3 approval gate remains empty by default; editors must verify answer-free crops at their actual zoom/aspect and whole scenes before enabling graded picture modes. The original artwork remains local.

## Verify
From pupliex:
```sh
flutter pub get
flutter analyze
flutter test test/phase4_widgets_test.dart
flutter test
```

Seven tests cover geometry, listening, audio failure, typed input, duplicate letter tiles, attempt reset and small-screen dark layout. Scene taps and image decode failures still need real asset-pack/device-level tests. No Flutter SDK is available in the authoring container. The existing main-only CI workflow is unchanged. No code is merged into main.
