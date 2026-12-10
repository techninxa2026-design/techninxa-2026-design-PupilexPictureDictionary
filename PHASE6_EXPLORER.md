# Phase 6 — Home, library and topic explorer

The entry point now loads optional PictureApprovals and switches between onboarding and AppShell. The four tabs are Home, Library, Practice and Progress. Home contains a daily goal ring, streak/XP/level pills, daily challenge, review, local-calendar word of the day, last-topic continuation, and horizontal unit cards. Library includes searchable words/topics/units, a saved-word filter and unit detail routes.

TopicScreen uses a bounded InteractiveViewer, contained page geometry, 48dp numbered hit targets, a pulsing selected marker, a 450ms focus transform, reset zoom, page navigation, word list and self-assessment. Source hotspot coordinates are approximate and may overlap; all words remain reachable by the list. Tapping a word marks it seen. “I know it” advances an unfamiliar word from box 0 to box 1 without XP and cannot be repeatedly pressed while familiar.

Existing seven graded views, mixed practice, daily challenge and review have real launchers. Flashcards, memory match and speech recognition are scheduled for Phase 7. The current Progress overview retains theme controls; detailed badges, streak calendar and settings follow there.

## Local picture approval
With the authorized pack installed, an editor may create assets/data/approved_pictures.json containing:
```json
{"version":1,"approvedWordIds":[]}
```
Only add exact word IDs after verifying the hotspot, crop at game scale, and full scene contain no visible answers and unambiguous object locations. This single conservative manifest approves both crop and scene usage; unknown/unlocated IDs invalidate the manifest. Missing or invalid manifests disable visual grading, not browsing. The manifest and source artwork are local and ignored by Git. No bulk approval has been performed.

## Test
From pupliex: flutter pub get; flutter analyze; flutter test test/phase6_navigation_test.dart; flutter test; flutter run.
The test fixture exercises local-date selection, approval validation, focus bounds, four tabs, search, save, self-assessment and small-screen theme. Full artwork decoding, physical gestures and device speech still require the actual local pack and device. Flutter is not installed in the authoring environment. No main merge or release.
