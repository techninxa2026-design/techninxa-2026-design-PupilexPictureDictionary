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
