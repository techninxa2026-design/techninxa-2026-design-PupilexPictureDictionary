# V3 Phase D — multilingual engine
Base: fe9661eeaa03f7b4e1a106ffe3450cbe440dbc14. Phase C was merged as development integration; full reviewed media and golden approval remain open.

## Current scope and evidence
- Phase D uses the existing V3 SQLite schema and retains Provider, legacy progress and stable IDs.
- Independent UI locale for the new course area (English, Bengali, Spanish ARB); source and target are separate immutable course fields. Existing English shell is intentionally unchanged pending whole-app localization.
- Unicode NFC grading and grapheme segmentation, script-aware search, same-language TTS (normal/slow), RTL text direction, signed catalog loader with exact active pack verification, course-scoped search and production events.
- Course entry is available in Settings. No course is presented as available without a signed, approved, installed pack. Practice uses a separate local profile and course ID; no copying legacy XP.
- 100 pilot sense candidates / 300 language entries are original AI-assisted editorial drafts, not reviewed or graded content. They are stored outside app assets and must be independently reviewed, including regional variants, examples, gender/plurals, audio and source rights, before signing.
- Tests exercise synthetic English↔Bengali / English→Spanish, Unicode, TTS, and course isolation; CI exact-head results pending.
- Still required: native review and signed installation, localized legacy screens and onboarding, header language selection, STT and pronunciation evaluation, reviewed font files/device glyph tests, RTL screen review, full golden review, real device audio and complete three-course integration.
- No private corpus or signing key committed; no production approval invented.

## Traceability
F-01–F-62 remain tracked in V3_PHASE_C.md. Phase D additions affect dictionary search/word detail, learning input and audio, saved course-specific progress, onboarding/settings and accessibility. Exact original F-ID mapping remains to be completed after the whole-app integration.

## Verification
`flutter pub get`; `flutter gen-l10n`; `flutter analyze`; `flutter test test/v3_phase_d_test.dart test/v3_phase_d_speech_test.dart test/v3_phase_a_test.dart`; full regression; Android debug build. Goldens must be independently reviewed, not overwritten to pass.

## Continuation — whole-app locale and recognition
- Global persisted UI locale, English/Bengali/Spanish, shared across existing and course routes. Translated 151 UI messages, navigation labels, shared button/filter labels and primary text on 19 app surfaces. Vocabulary answers remain unchanged. Remaining hardcoded and interpolated copy, screen-reader labels and device glyph coverage are not yet audited to 100%.
- On-device recognition requests the selected target language, handles missing voices/permission denial/timeout/cancellation, discards partial results and records speech under a distinct SQLite skill. Recognized text comparison is not pronunciation evaluation. No recordings stored.
- Course pack signing trust now uses independent PUPILEX_COURSE_KEY_ID/PUPILEX_COURSE_PUBLIC_KEY build flags so course testing does not force complete 2D pack installation. No signing secrets or synthetic approvals in the app.
- Added persistence, locale switching, recognizer lifecycle and Unicode course tests. CI includes all four Phase D suites. Native language review, real device microphone/font/RTL validation, signed production starter pack and inherited visual regression remain required.

## Phase D continuation — 2026-12-22
- Stacked on the verified Phase C development head b8555a1; production main and inherited editorial/scene-pack gates are unchanged.
- Three interface languages remain independent of the selected learning course and its stable IDs. Shared first-run/home header language selection, persisted preferences, translated app labels, practice modes, status/error messages, and parameterized counters/score messages. User names, corpus words, course lexemes, topic names and answer content stay verbatim.
- Bundled unmodified Noto Sans Bengali Regular/Bold v2.001 under SIL OFL 1.1 with the complete license and copyright notice. The local glyph audit verifies Bengali codepoints used in all ARB messages. No font network dependency.
- Cancellation races platform initialization, locale discovery and microphone start; stale results are scoped to the active attempt. The learner must confirm recognized text; editing it switches to typing skill. No claim of pronunciation-score evaluation or stored recordings. Added lifecycle/cancellation, actual picker, typed-answer and ungraded transcript regression tests.
- The expanded messages are AI-assisted localization drafts. Native Bengal/Spanish editorial review, exhaustive accessibility/device glyph checks and RTL language expansion remain open. Real device TTS/STT and production signed language course content remain acceptance gates. Existing course drafts are still pending and must not be advertised as approved or graded courses.
- No APK published and no main merge. Tests must pass on the exact development head; screenshot changes require independent owner review.

## Re-audit follow-up: direct recall

Text-only direct word practice now requires explicit course/lesson capability
and a unique source sense (including variants). Speech controls are unavailable
without approved speech capability; unsupported/ambiguous words remain
studyable. The study detail displays only byte-verified installed imagery.
Initial corrective CI 51016148019: 207 passed / 1 skipped. New course save
controls and saved filtering are scoped to the active course. Actual signed
course content and native-device testing remain blocked.
