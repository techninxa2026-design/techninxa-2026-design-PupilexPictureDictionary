# Final redesign audit — 2026-12-12
Source: owner PDF section 5 (62 Feature Lock IDs), section 10 Final Audit, section 11 gates. Scope: phases A–H at main 7bbe7d22056ba509e2c65feb9059269757bf1696 and final audit review count fix. This is a local development handoff, not release certification.

## Feature Lock traceability
All 62 IDs have an implementation reference and UI route. No claim that every acceptance condition has passed on the authorized corpus or real Android device. Fixture evidence is distinguished from conditional art and device verification. Paths relative to lib/ unless explicitly marked test/.

| ID | Implementing file / symbol | UI tap path | Evidence and qualification |
|---|---|---|---|
| F-01 | screens/splash_screen.dart SplashGate | Launch | Fixture splash timing and routing pass; cold-start elapsed time unmeasured |
| F-02 | screens/onboarding_screen.dart OnboardingScreen; settings_screen.dart SettingsScreen | First launch > profile | Fixture persisted identity passes |
| F-03 | screens/onboarding_screen.dart; screens/settings_screen.dart; screens/home_screen.dart _GoalHero | Goal selection > Home | Fixture goal persistence/ring passes |
| F-04 | main.dart Pupilex; core/progress_store.dart | Relaunch | Fixture reopen passes |
| F-10 | screens/home_screen.dart HomeScreen | Home | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-11 | screens/home_screen.dart homeActivityStreak / _StreakStat | Home activity streak | Partial: positive XP/goal days only; zero-XP active days not represented in old history |
| F-12 | screens/home_screen.dart _HeaderStat; core/progress_store.dart | Home XP/level | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-13 | screens/home_screen.dart _GoalHero | Home daily goal | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-14 | screens/home_screen.dart _ActivityTile; screens/practice_hub_screen.dart; core/quiz.dart SessionBuilder.review | Home or Practice > review | Home/Progress exact count; audit fix removes Practice cap; review batch remains bounded |
| F-15 | screens/home_screen.dart; core/quiz.dart SessionBuilder.dailyChallenge | Home > Daily challenge | 10 unique questions fixture pass; conditional on eligible pool |
| F-16 | screens/home_screen.dart wordOfDay / _DailyWord | Home daily word | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-17 | screens/home_screen.dart _GoalHero; screens/guided_lesson_screen.dart openGuidedLesson | Home > Continue | Fixture last-topic route passes |
| F-18 | screens/home_screen.dart _UnitCard | Browse rail | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-19 | screens/home_screen.dart HomeScreen | Settings | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-20 | screens/library_screen.dart LibraryScreen / UnitTile | Library | Fixture passes; actual 12-unit corpus unverified |
| F-21 | screens/unit_screen.dart UnitScreen / _PathTopic / TopicTile | Library > unit | Fixture path/list passes; 128-topic corpus unverified |
| F-22 | screens/library_screen.dart; screens/search_screen.dart SearchScreen | Library > search > detail | Fixture search, save and shared detail pass |
| F-23 | screens/topic_screen.dart openTopic; screens/reference_gallery_screen.dart ReferenceGalleryScreen | Library > empty reference topic | Both original galleries fixture-tested; authorized 3D substitute, not original scans |
| F-30 | worlds/kitchen_screen.dart MeshWorldScreen / _scene / _collection; screens/topic_screen.dart TopicScreen | Library > topic | Partial: six shared native scenes, collection boards for other supported topics; not original pages |
| F-31 | worlds/world_hotspots.dart WorldHotspots; worlds/kitchen_screen.dart _wordRail / _collection | Topic > numbered object | Native points/board markers; original hx/hy equivalence not claimed |
| F-32 | worlds/kitchen_screen.dart _choose / _focus | Topic > hotspot | Fixture zoom/selection restoration passes; conditional on actual native geometry |
| F-33 | screens/word_card.dart WordCard; worlds/kitchen_screen.dart _panel | Reveal word | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-34 | worlds/kitchen_screen.dart _changePage; screens/topic_screen.dart _switchPage | Topic > page selector | Native page and board restoration passes; full corpus unverified |
| F-35 | screens/topic_screen.dart VocabularyRow; worlds/kitchen_screen.dart _panel / _choose | Topic > Words > row | Fixture native focus passes; text-only fallback has no model to focus |
| F-36 | screens/topic_screen.dart TopicPracticePanel / launchPractice; screens/guided_lesson_screen.dart | Topic > Practice | Six primary modes present; visual eligibility limits actual launch |
| F-40 | screens/flashcards_screen.dart FlashcardsScreen / _rate | Practice > Flashcards | Fixture swipe/buttons, cue gate, XP behavior pass |
| F-41 | screens/question_views.dart _pictureQuiz; core/quiz.dart SessionBuilder.make | Practice > Picture quiz | Conditional on reviewed model and three distinct distractors |
| F-42 | screens/question_views.dart _wordToPicture; core/quiz.dart SessionBuilder.make | Practice > Find the picture | Conditional on four distinct reviewed models |
| F-43 | screens/question_views.dart _listenPick / _speak | Practice > Listen & pick | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-44 | screens/question_views.dart _spell / _selectLetter / _undoLetter | Practice > Letter tiles | Fixture arc and undo pass |
| F-45 | screens/question_views.dart _typeIt / _revealInput / _checkTyped | Practice > Type it | Keyboard focus scrolling implemented; actual Android IME unverified |
| F-46 | screens/question_views.dart _meshScene; core/quiz.dart sceneHit | Practice > Scene hunt | Native exact geometry pick differs from scan 7% tolerance; wrong-tap correction fixture passes |
| F-47 | screens/session_screen.dart _tick / _answer; core/quiz.dart SessionBuilder.lightning | Practice > Lightning | Fixture auto-advance and timeout pass; requires eligible pictures |
| F-48 | screens/memory_match_screen.dart MemoryMatchScreen / _pick | Practice > Memory match | Fixture six locked pairs, mismatch, 60 XP pass; requires six approved models |
| F-49 | screens/speak_screen.dart SpeakScreen / speechSimilarity / _start / _grade | Practice > Speak it | Injected recognizer and no-XP fallback tests pass; real offline Android recognizer unverified |
| F-50 | core/quiz.dart SessionBuilder.review / adaptive; core/progress_store.dart | Home / Practice > Review | Leitner interval/box fixture tests pass |
| F-51 | screens/topic_screen.dart PracticeKind.questions; core/quiz.dart SessionBuilder.fromWords | Topic > Quiz; Practice > Mixed practice | Conditional 10 unique eligible words; no fabricated/repeated filler |
| F-52 | screens/practice_hub_screen.dart PracticeHubScreen / _open | Practice > mode > scope | All mode tiles and scope picker fixture pass; some visual routes gated |
| F-60 | screens/session_screen.dart; widgets/px_progress.dart PxProgressBar | Session header | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-61 | screens/session_screen.dart _FeedbackPanel | Answer | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-62 | core/quiz.dart SessionRun; screens/session_screen.dart | Miss > review | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-63 | core/quiz.dart SessionRun.answer / finish | Session > Result | Fixture exact XP, combo, perfect bonus and unscored retry pass |
| F-64 | screens/result_screen.dart ResultScreen / SessionSummary | Session > finish | Result fixture passes; golden reference differences pending |
| F-65 | screens/session_screen.dart _leave | Close session | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-80 | screens/progress_screen.dart ProgressScreen | Progress | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-81 | screens/progress_screen.dart recentDays / ProgressScreen | Progress > Last 14 days | Fixture 14 dates and today pass |
| F-82 | screens/progress_screen.dart ProgressScreen; core/progress_store.dart | Progress stats | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-83 | screens/progress_screen.dart ProgressScreen | Progress > Unit progress | Fixture unit bars pass; real 12 units unverified |
| F-84 | screens/progress_screen.dart _AchievementMedallion; core/progress_store.dart badgeDefs | Progress > Achievements | 13 badge definitions and fixture reachability; real reward history unverified |
| F-85 | screens/progress_screen.dart; screens/search_screen.dart; launchPractice | Progress > Weak words > practice | Full weak list and scope fixture passes |
| F-86 | screens/progress_screen.dart; screens/search_screen.dart SearchScreen | Progress > Saved words > View all | Fixture all saved words beyond preview passes |
| F-100 | screens/settings_screen.dart _save / build | Settings > Profile / Learning | Fixture persisted profile and reset preservation pass |
| F-101 | screens/settings_screen.dart SettingsScreen; core/audio.dart Speaker | Settings > Voice > Preview | Fake voice sample test passes; installed Android voice unverified |
| F-102 | screens/settings_screen.dart SettingsScreen; main.dart Pupilex | Appearance | Implementation present; fixture regression passed, individual device acceptance not certified |
| F-103 | screens/settings_screen.dart; core/audio.dart; theme/haptic_prefs.dart | Settings > Learning | Fixture preference and haptic tests pass; whole-app physical feedback not certified |
| F-104 | screens/settings_screen.dart _reset; core/progress_store.dart resetAll | Settings > Data > Reset | Fixture cancel/confirm and profile preservation pass |
| F-110 | main.dart; core/repository.dart Repository.load; screens/speak_screen.dart DeviceSpeechRecognition | Whole app | Offline source guard passes; airplane-mode Android and platform voice behavior unverified |
| F-111 | core/progress_store.dart flush / load; main.dart | Relaunch | Fixture saved state reopens; real process death unverified |
| F-112 | core/audio.dart Speaker; screens/question_views.dart _skip; screens/speak_screen.dart | Practice with unavailable voice | Fixture fallback passes; actual missing TTS engine unverified |
| F-113 | screens/app_shell.dart AppShell; screens/session_screen.dart _leave / PopScope | Back / Close | Navigation fixture tests pass; Android predictive back unverified |
| F-114 | test/redesign_quality_test.dart; test/phase_h_quality_gates_test.dart; test/phase9_audit_test.dart | Representative routes | Four sizes, both themes, 200% fixture pass; every route/IME not certified |
| F-115 | theme/motion_prefs.dart; theme/haptic_prefs.dart; test/redesign_quality_test.dart | OS accessibility preferences | Reduced motion, 2x text and WordCard semantic/tap checks pass; TalkBack full traversal unverified |

## Core behavior comparison
GitHub compare f941f0d4bc46e510704369298bb7503be4641475 (PR80 base before phases A/B) to 7bbe7d22056ba509e2c65feb9059269757bf1696 returned 150 commits, 61 changed files, **zero lib/core files changed**. The final audit fix is presentation only. No XP/SRS formula, data schema, storage-key or question-generation changes in this comparison. Presentation behavior did change: curved dock and lazy tabs, separate recorded XP activity streak, native geometry instead of source scans, collection/word reveal state and zoom, explicit visual eligibility gates, flashcard swipe, speech adapter/fallback, grouped settings, result and feedback animation, complete weak/saved previews and accurate due counts. Exact native scene picking is not the PDF scan's 7% tolerance; old reward logic deliberately retained.

## Defects / gate findings
| File / location | Problem | Severity | Resolution |
|---|---|---|---|
| screens/practice_hub_screen.dart build | dueWords default cap 1000 underreports large due queues | Medium | Explicit repo.wordCount limit; test/final_audit_regression_test.dart covers 1001 due words, no XP changes |
| screens/home_screen.dart homeActivityStreak | zero-XP active days absent from stored XP history | Medium | Documented; full historical activity requires data-contract decision, not invented |
| screens/topic_screen.dart PictureApprovals / TopicPracticePanel | study model candidates do not guarantee visual grading eligibility | High | Preserve accuracy gate; real corpus and review required |
| worlds/kitchen_screen.dart _scene / _collection | shared scene coverage incomplete versus original per-page spec | High | Native collections are valid study substitutes, not full authored scenes |
| visual_tests/redesign_golden_test.dart | all twelve old references differ after redesign | High | Keep strict comparison and reviewed original references; explicit owner acceptance required |
| theme/tokens.dart and legacy screens | not all literal sizes/colors/styles migrated, not all hierarchy and target sizes checked | Medium | shared components and representative AA/48dp tests; strict universal consistency not certified |
| main.dart startup | no measured <2 second cold start or 60fps physical performance | High | Phase H concurrent local reads, async TTS, lazy tabs, paint isolation; device measurements required |
| screens/speak_screen.dart and core/audio.dart | real voice/recognizer and airplane mode not verified | High | injected fallback and offline guard pass; local device check required |
| all app routes | full TalkBack order, focus, real keyboard and predictive back not certified | High | representative matrix and semantic tests pass; device checks required |
| full-app analyzer | 1626 informational findings accepted by --no-fatal-infos | Medium | no error/warning gate failure; strict clean analyzer not achieved |

## Current verified evidence
Phase H code head 113c3a2: 51/51 targeted, 364 passed / 1 skipped full suite. Post-merge main Android checks run 48956096842: 364 passed, one authorized local corpus test skipped, 0 failed. Analyzer exited 0 with 1626 infos; privacy/XML check passed; APK intentionally skipped. Visual main run 48956096850 failed; original reference PNGs untouched. Phase H visual run 48955683379 artifact 16608694006 records twelve pairs previously reviewed. Final audit PR87 checks must be read against its actual head; this ledger does not predeclare new tests passed.

## Local acceptance
From pupliex/ with authorized private corpus installed:
`flutter pub get`
`flutter test quality_tests/full_corpus_acceptance_test.dart`
`flutter test --reporter expanded`
`flutter test visual_tests/redesign_golden_test.dart`
`flutter analyze`
`flutter run`
Do not commit the private dictionary or automatically approve study-only meshes. Verify all 12 units, 128 topics, 2,786 vocabulary IDs, both reference galleries, actual 3D geometry and semantic accuracy, approved visual practice eligibility. Device: airplane mode, cold start and frame timing in profile, process kill/reopen, TalkBack, 200% system font, keyboard, predictive back, missing voice/recognizer and haptic preference. Golden approval must be explicit after review. No APK build or Play release authorized.

**Features mapped: 62/62. Features preserved: full 62/62 acceptance not certified. Release gate: HOLD.** Development branch may merge for owner's requested local verification, but this is not release approval.
