# Pupilex redesign release audit — 2026-12-11

Scope: PR #21, cumulative phases C–H, compared with main at 10c1be6d. Static source traceability is **not** a claim of passing every acceptance test. Keep the branch unmerged until the exact head has passed CI and every outstanding release gate is resolved. No edits to lib/core in the cumulative comparison at b1dd551.

## Section 8 — motion and haptic catalogue

| Event | Source / implementation | Static finding |
|---|---|---|
| Button press | widgets/px_button.dart PxButton; widgets/common.dart BouncyTap | Keycap scale and selection haptic in PxButton; legacy controls not all migrated. |
| Navigation | screens/app_shell.dart _AppShellState.select / _destination | Curved cradle, selected icon and 320ms indicator; crossfade and selection haptic; not a shared sliding indicator. |
| List entrance | screens/home_screen.dart _Enter | 320ms stagger, 16dp, max 8; other lists still need consistency review. Removed recurring review/challenge attention loops. |
| Hotspot idle | worlds/world_hotspots.dart WorldHotspots; widgets/common.dart PulseDot | 1600ms, paint isolation; world overlay is finite rather than continuous and not full 1.9x alpha cycle. |
| Hotspot select | worlds/kitchen_screen.dart _choose / _focus | 480ms 2.2x focus, marker scaling and dimming. Uses existing selection rather than light-impact haptic. |
| Correct option | screens/question_views.dart OptionTile / _submit; core/audio.dart Speaker.good | Semantic check, 300ms icon pop and tonal fill; light impact respects preference. |
| Wrong option | widgets/common.dart WrongShake; screens/question_views.dart OptionTile | 400ms, 8dp three cycles, cross + correct tile; heavy impact; correct tile icon pop rather than full pulse. |
| Feedback sheet | screens/session_screen.dart _FeedbackPanel | Non-overlapping scrollable sheet, 280ms; spring physics and exact 80ms delayed fade not implemented. |
| Combo up | screens/session_screen.dart _answer / build; widgets/px_progress.dart PxProgressBar | Chip and bar bump, selection haptic; exact 1.3x spring not verified. |
| Spelling tile move | screens/question_views.dart _spell | 220ms slot entrance, selection haptic, wrong shake; true source-to-slot arc still absent. |
| Card flip | screens/flashcards_screen.dart _flip / build | 480ms rotateY, perspective, guarded selection haptic; reduced motion zero movement. |
| Memory match | screens/memory_match_screen.dart _pick / _tile | Medium impact, 420ms fade to half opacity; green check; full pulse still missing. |
| Streak increment | screens/home_screen.dart _HeaderStat; screens/progress_screen.dart ProgressScreen | Real streak value shown; dedicated roll/wobble and event haptic still missing. |
| XP gain | screens/session_screen.dart _FeedbackPanel | Earned XP visible; floating 600ms gain effect missing. |
| Level up | screens/result_screen.dart _RewardReveal / ResultScreen; screens/session_screen.dart _finish | Immutable level snapshot, ring, 1200ms reveal/glint, guarded celebration; not all modes share level result. |
| Badge unlock | screens/result_screen.dart _RewardReveal; screens/progress_screen.dart ProgressScreen | 700ms reveal/glint, session celebration; progress currently replays glint on entry. |
| Result stars | screens/result_screen.dart ResultScreen | 450ms per star, 150ms stagger; reduced motion; per-star haptic missing. |
| Progress ring/bar | widgets/px_progress.dart PxRing/PxProgressBar | 900ms/400ms; token-based, reduced motion. |
| Image decode | widgets/picture_crop.dart PictureCrop / ReadyArtwork; widgets/skeleton.dart | Original meshes/vectors compiled locally; old page scans deliberately unavailable. Universal 200ms skeleton fade not demonstrated. |
| Pip idle | widgets/pip_mascot.dart PipMascot | 4s blink, every second blink wiggle, 200ms, ticker/reduced-motion guard; dispose timer/controller. |

Additional: screens/speak_screen.dart isolates microphone sound-level changes in a ValueNotifier + RepaintBoundary, suppresses movement under reduced motion and adds non-color transcript status.

## Feature Lock — all 62 identifiers mapped

Paths below are relative to lib/. **Mapped** = a source implementation is present, not a device or acceptance pass. **Partial** = material gap/conditional resources. **Unverified** = environment-dependent.

| ID | Source / class or function | User path | Status |
|---|---|---|---|
| F-01 | screens/splash_screen.dart SplashGate | Launch | Mapped |
| F-02 | screens/onboarding_screen.dart OnboardingScreen | First launch > profile | Mapped |
| F-03 | screens/onboarding_screen.dart; screens/settings_screen.dart SettingsScreen | Goal selection | Mapped |
| F-04 | main.dart Pupilex; core/progress_store.dart | Relaunch | Mapped |
| F-10 | screens/home_screen.dart HomeScreen | Home | Mapped |
| F-11 | screens/home_screen.dart _HeaderStat; core/progress_store.dart | Home streak | Mapped |
| F-12 | screens/home_screen.dart _HeaderStat; core/progress_store.dart | Home XP/level | Mapped |
| F-13 | screens/home_screen.dart _GoalHero | Home daily goal | Mapped |
| F-14 | screens/home_screen.dart _ActivityTile; screens/topic_screen.dart launchPractice | Review vocabulary | Mapped |
| F-15 | screens/home_screen.dart HomeScreen; core/quiz.dart SessionBuilder | Daily challenge | Partial: 10 eligible items requires available pool |
| F-16 | screens/home_screen.dart wordOfDay / _DailyWord | Home daily word | Mapped |
| F-17 | screens/home_screen.dart HomeScreen; screens/guided_lesson_screen.dart | Continue learning | Mapped |
| F-18 | screens/home_screen.dart _UnitCard | Browse rail | Mapped |
| F-19 | screens/home_screen.dart HomeScreen | Settings | Mapped |
| F-20 | screens/library_screen.dart LibraryScreen / UnitTile | Library | Partial: private full dataset not in CI |
| F-21 | screens/unit_screen.dart UnitScreen | Library > unit | Partial: 128-topic real dataset not verified |
| F-22 | screens/search_screen.dart SearchScreen; screens/library_screen.dart LibraryScreen | Search > detail | Mapped |
| F-23 | screens/topic_screen.dart _sceneContent | Empty topic | Partial: contextual preview, not original page gallery |
| F-30 | worlds/kitchen_screen.dart _scene; screens/topic_screen.dart _sceneContent | Topic scene | Partial: collection/unsupported worlds lack scene |
| F-31 | worlds/world_hotspots.dart WorldHotspots; worlds/kitchen_screen.dart _wordRail | Scene / numbered shortcuts | Partial: original model coverage only |
| F-32 | worlds/kitchen_screen.dart _choose / _focus | Tap hotspot | Partial: collection/fallback has no full zoom scene |
| F-33 | screens/word_card.dart WordCard; worlds/kitchen_screen.dart _panel | Reveal word | Mapped |
| F-34 | worlds/kitchen_screen.dart _changePage / _toolbar | Vocabulary page | Partial: fallback has no original page switcher |
| F-35 | screens/topic_screen.dart VocabularyRow; worlds/kitchen_screen.dart _panel / _choose | Words > row | Partial: zoom depends on existing model |
| F-36 | screens/topic_screen.dart _activities / launchPractice; worlds/kitchen_screen.dart _practice | Topic > Practice | Partial: resource-gated visual modes |
| F-40 | screens/flashcards_screen.dart FlashcardsScreen / _rate | Practice > Flashcards | Mapped |
| F-41 | screens/question_views.dart _pictureQuiz | Practice > Picture quiz | Partial: approved models required |
| F-42 | screens/question_views.dart _wordToPicture | Practice > Find the picture | Partial: four distinct approved models required |
| F-43 | screens/question_views.dart _listenPick / _speak | Practice > Listen & pick | Mapped |
| F-44 | screens/question_views.dart _spell | Practice > Letter tiles | Mapped; arc motion partial |
| F-45 | screens/question_views.dart _typeIt / _checkTyped | Practice > Type it | Mapped; keyboard/device gate unverified |
| F-46 | screens/question_views.dart _scene / _meshScene; core/quiz.dart sceneHit | Practice > Scene hunt | Partial: supported scene only; 3D uses mesh hit, not page tolerance |
| F-47 | screens/session_screen.dart _tick / _answer; screens/topic_screen.dart PracticeKind | Lightning | Partial: eligible models required |
| F-48 | screens/memory_match_screen.dart memoryDeck / _pick | Memory match | Partial: six approved distinct pictures required |
| F-49 | screens/speak_screen.dart speechSimilarity / _start / _grade | Speak it | Mapped; recognition/device gate unverified |
| F-50 | core/quiz.dart SessionBuilder.review; core/progress_store.dart | Home / Practice > Review | Mapped |
| F-51 | screens/topic_screen.dart PracticeKind.mixed | Topic > Mixed practice | Partial: pool may produce fewer than ten |
| F-52 | screens/practice_hub_screen.dart PracticeHubScreen / _open | Practice > scope | Mapped; editorial list differs from specified bento grid |
| F-60 | screens/session_screen.dart; widgets/px_progress.dart PxProgressBar | Session header | Mapped |
| F-61 | screens/session_screen.dart _FeedbackPanel | Answer | Mapped |
| F-62 | core/quiz.dart SessionRun; screens/session_screen.dart | Miss > review | Mapped |
| F-63 | core/quiz.dart SessionRun.answer / finish | Result XP | Mapped; original bonus rule unchanged |
| F-64 | screens/result_screen.dart ResultScreen / SessionSummary | Finish session | Mapped; 0 stars for no graded answers is existing behavior |
| F-65 | screens/session_screen.dart _leave | Close session | Mapped |
| F-80 | screens/progress_screen.dart ProgressScreen | Progress | Mapped |
| F-81 | screens/progress_screen.dart recentDays | Progress 14 days | Mapped |
| F-82 | screens/progress_screen.dart ProgressScreen; core/progress_store.dart | Progress stats | Mapped |
| F-83 | screens/progress_screen.dart ProgressScreen | Unit progress | Partial: real dataset cardinality unverified |
| F-84 | screens/progress_screen.dart ProgressScreen; core/progress_store.dart badgeDefs | Achievements | Mapped |
| F-85 | screens/progress_screen.dart ProgressScreen | Weak words > practice | Mapped |
| F-86 | screens/progress_screen.dart ProgressScreen; screens/library_screen.dart | Starred words | Partial: progress preview caps display at 20, library can show collection |
| F-100 | screens/settings_screen.dart _save / build | Settings profile | Mapped |
| F-101 | screens/settings_screen.dart SettingsScreen; core/audio.dart | Voice preview | Mapped |
| F-102 | screens/settings_screen.dart SettingsScreen; main.dart Pupilex | Appearance | Mapped |
| F-103 | screens/settings_screen.dart; core/audio.dart; widgets/px_button.dart | Haptic / auto-speak | Partial: every path/device not verified; explicit model taps request speech |
| F-104 | screens/settings_screen.dart _reset; core/progress_store.dart resetAll | Reset with confirmation | Mapped |
| F-110 | main.dart Repository.load; screens/speak_screen.dart onDevice | Whole app | Unverified: airplane mode real Android and local speech |
| F-111 | core/progress_store.dart flush / load; main.dart | Relaunch | Mapped; actual kill/reopen not checked |
| F-112 | core/audio.dart Speaker; screens/question_views.dart _skip | Voice absent | Mapped; Android missing engine unverified |
| F-113 | screens/app_shell.dart; screens/session_screen.dart PopScope | Back | Partial: predictive back on real device unverified |
| F-114 | test/redesign_quality_test.dart; screens responsive constraints | All screens | Unverified: matrix submitted, runtime results pending |
| F-115 | theme/motion_prefs.dart; test/motion_prefs_test.dart; test/redesign_quality_test.dart | OS accessibility | Unverified: TalkBack/device and full semantics audit not complete |

## Section 11 release gates

### Follow-up after re-reading the supplied specification (2026-12-11)

- CI run 48745411899 on 7088640 completed successfully: **121 passed, 1 skipped, 0 failed**. The analyzer ran with `--no-fatal-infos` and reported 432 findings; the debug APK build and artifact upload were skipped. This is not a strict clean-analysis or APK-build pass.
- Phase G follow-up at 77fc11c: `home_screen.dart` adds an event-driven 700ms streak counter/wobble and medium-impact haptic; `session_screen.dart` adds 600ms earned-XP floating feedback, 250ms combo pop and delayed 80ms feedback content reveal; `question_views.dart` pulses the correct answer after mistakes; `memory_match_screen.dart` adds a finite 420ms green match overlay; `result_screen.dart` adds level-up confetti duration and guarded earned-star haptics. All are presentation-only; new head CI pending.
- The exact true source-to-slot spelling flight, scene hotspot loop/selection haptic, shared nav indicator, spring sheet trajectory, full list-entry coverage and universal artwork decode transitions remain open. The final matching tile may transition directly to results. No claims of exact motion compliance or device haptic verification.
- The user-approved curved dock and original 3D art take precedence over the original floating pill and page-scan artwork. Section 7.3 decorative periodic loops conflict with Section 8's only-catalogue rule; retained the non-repeating interpretation. Resource approval and offline constraints remain intact.
- Release remains on hold: CI on the new head, full feature acceptance, reviewed golden baselines, actual Android build, full dataset/3D coverage and device QA still required.

### Phase G continuation — spelling and navigation

- CI run 48746267120 on 48c3007 completed: 121 tests passed, one skipped, zero failures. Analyzer exited successfully with 433 informational findings permitted; APK build and upload again skipped.
- `question_views.dart`: letter glyph now travels from measured tray position to measured destination slot along a 220ms arc; immediate selection/undo and grading stay unchanged. Reduced motion bypasses the flight. Correct spelling uses a 30ms staggered bounce. The letter itself travels, not the whole keycap body.
- `app_shell.dart`: one shared selection pill moves across the existing four destinations and center cradle using the normalized soft spring over 320ms. Reduced motion jumps to final position. Existing tab state and navigation are preserved.
- `phase5_session_test.dart` and `phase6_navigation_test.dart`: added normal/reduced-motion spelling selection and undo coverage, and an indicator alignment assertion. New head CI pending; no runtime success claimed.
- Remaining motion gaps: scene hotspot looping and selection haptic, feedback spring trajectory, full list entrance coverage, universal artwork decode transitions and exact full-keycap flight. Release hold remains in effect.

### Original audit observations

- Previous CI run 48744369845: analyzer completed (with informational findings permitted), 97 tests passed, 1 skipped, 1 failed. Failure was a dark-mode regression test attempting to tap off-screen (y=645 on 600dp viewport). Test now scrolls to a hit-testable chip; the updated head still needs a completed run.
- New matrix: 360x640, 412x915, 600x900, 640x360 × light/dark × 200% text, reduced motion. Covers Home, Progress, fallback Topic, mesh explorer and Result; session correct/wrong added in phase5_session_test.dart. Test existence is not proof of pass.
- Representative design palette contrast checks added; not a complete WCAG audit. Some fixed screen dimensions and non-token typography remain, multiple filled controls in several screens, emoji used as icons, and legacy controls still have touch/haptic gaps.
- Golden comparison baselines must be generated and visually reviewed for both themes; do not substitute unchecked first-run snapshots or weaken CI. No golden pass claimed.
- Device checks still required: TalkBack focus/order and reachable labels, 48dp touch targets, predictive back, 200% font with real keyboard, motion settings, voice/recognition absent and offline, 60fps, cold launch <2s, memory/paint profiling. Real Android hardware not available in the authoring session.
- Real vocabulary dataset and original page images are deliberately not distributed by this repository; do not bypass artwork review or resource gating merely to satisfy feature IDs. Full 3D model coverage remains a product/content blocker, not a UI-only fix.
- No change to scoring, SRS, JSON schema or storage in lib/core in this comparison. UI changes include new navigation/scope/word presentation and reward display. No APK or store release authorized by this audit.
- Release decision: **HOLD**. All 62 identifiers have a source traceability entry; a verified preservation pass count cannot be asserted until all individual acceptance tests run. Do not merge solely because GitHub reports mergeable.

