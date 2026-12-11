# Pupilex redesign acceptance ledger

Release rule: retain this branch until the final acceptance review is complete. Green CI alone is not proof of complete specification compliance. Do not publish private source pages or vocabulary data.

## Feature Lock traceability

Paths are relative to `pupliex/lib`. "Mapped" means implementation located, not device acceptance. "Partial" means an exact requirement still differs or needs a resource. The original review used goal-completion streaks and the current 3D grading policy; neither is silently changed.

| ID | Implementation | Reachable UI | Status |
|---|---|---|---|
| F-01 | screens/splash_screen.dart: SplashGate | Cold launch | Mapped; timing/device check |
| F-02 | screens/onboarding_screen.dart: OnboardingScreen | First launch, profile page | Mapped |
| F-03 | screens/onboarding_screen.dart: goals | First launch, goal page | Mapped |
| F-04 | main.dart, core/progress_store.dart | Relaunch after onboarding | Mapped |
| F-10 | screens/home_screen.dart: HomeScreen | Home | Mapped |
| F-11 | screens/home_screen.dart: _HeaderStat | Home streak | Partial: goal-day streak, not any activity day |
| F-12 | screens/home_screen.dart: _HeaderStat | Home XP and level | Mapped |
| F-13 | screens/home_screen.dart: _GoalHero | Home daily goal | Mapped |
| F-14 | screens/home_screen.dart: _ActivityTile | Home > Review | Mapped |
| F-15 | screens/home_screen.dart: _ActivityTile | Home > Daily challenge | Mapped |
| F-16 | screens/home_screen.dart: _DailyWord | Home > Word of the day | Mapped |
| F-17 | screens/guided_lesson_screen.dart: recommendedWorld | Home > Continue | Mapped |
| F-18 | screens/home_screen.dart: _UnitCard | Home > unit rail | Mapped |
| F-19 | screens/home_screen.dart | Home > Settings | Mapped |
| F-20 | screens/library_screen.dart: UnitTile | Library | Partial: exact private dataset unit count unverified |
| F-21 | screens/unit_screen.dart: UnitScreen | Library > unit > path/list | Mapped |
| F-22 | screens/search_screen.dart: SearchScreen; library_screen.dart | Home search / Library search | Mapped |
| F-23 | screens/topic_screen.dart: _sceneContent | Reference-only topic | Partial: contextual preview, no authorized source pages |
| F-30 | worlds/kitchen_screen.dart: MeshWorldScreen._scene | 3D topic | Partial: authored scene instead of source page |
| F-31 | worlds/world_hotspots.dart: WorldHotspots | 3D scene | Partial: entrance pulse, not continuous catalogue pulse |
| F-32 | worlds/kitchen_screen.dart: _focus, _choose | Tap object | Mapped; exact spring timing unverified |
| F-33 | screens/word_card.dart: WordCard | Topic > reveal word | Mapped |
| F-34 | worlds/kitchen_screen.dart: _changePage | 3D topic > page selector | Partial: vocabulary groups, not source page images |
| F-35 | screens/topic_screen.dart: VocabularyRow | Topic > Words | Mapped |
| F-36 | worlds/kitchen_screen.dart: _practice; screens/topic_screen.dart: _activities | Topic > Practice | Partial: visual modes require approved meshes |
| F-40 | screens/flashcards_screen.dart: FlashcardsScreen | Practice > Flashcards | Mapped |
| F-41 | screens/question_views.dart: _pictureQuiz | Practice > Picture quiz | Mapped; eligibility required |
| F-42 | screens/question_views.dart: _wordToPicture | Practice > Find the picture | Mapped; eligibility required |
| F-43 | screens/question_views.dart: _listenPick | Practice > Listen & pick | Mapped; voice required |
| F-44 | screens/question_views.dart: _spell | Practice > Letter tiles | Partial: slot animation rather than exact arc flight |
| F-45 | screens/question_views.dart: _typeIt | Practice > Type it | Mapped; keyboard/device test pending |
| F-46 | screens/question_views.dart: _meshScene | Practice > Scene hunt | Partial: mesh depth selection replaces 7% radius rule |
| F-47 | screens/session_screen.dart: _tick, _answer | Practice > Lightning | Mapped |
| F-48 | screens/memory_match_screen.dart: MemoryMatchScreen | Practice > Memory match | Mapped; six eligible pictures needed |
| F-49 | screens/speak_screen.dart: SpeakScreen, speechPasses | Practice > Speak it | Mapped; actual device recognition unverified |
| F-50 | core/progress_store.dart; core/quiz.dart | Home > Review | Mapped; unchanged engine |
| F-51 | screens/topic_screen.dart: PracticeKind.mixed | Topic / Practice > Mixed | Mapped |
| F-52 | screens/practice_hub_screen.dart: _open | Practice > mode > scope | Mapped |
| F-60 | screens/session_screen.dart: SessionScreen | Start session | Mapped |
| F-61 | screens/session_screen.dart: _FeedbackPanel | Answer question | Mapped |
| F-62 | core/quiz.dart: SessionRun | Mistake review | Mapped |
| F-63 | core/quiz.dart: SessionRun | Results | Mapped |
| F-64 | screens/result_screen.dart: ResultScreen | Results | Mapped; exact visual acceptance pending |
| F-65 | screens/session_screen.dart: _leave | Close practice | Mapped |
| F-80 | screens/progress_screen.dart: ProgressScreen | Progress | Mapped |
| F-81 | screens/progress_screen.dart: recentDays | Progress > Last 14 days | Mapped |
| F-82 | screens/progress_screen.dart: stats | Progress > Met/Learned/Mastered | Mapped; learned means current entries in SRS box >0 |
| F-83 | screens/progress_screen.dart: Unit progress | Progress | Partial: exact 12 units requires full corpus |
| F-84 | screens/progress_screen.dart; core/progress_store.dart: badgeDefs | Progress > Achievements | Mapped |
| F-85 | screens/progress_screen.dart: weak | Progress > Weak vocabulary | Mapped |
| F-86 | screens/progress_screen.dart: saved | Progress > Starred words | Partial: preview capped at 20; full practice pool and Library saved collection retained |
| F-100 | screens/settings_screen.dart: SettingsScreen | Settings > profile/goal | Mapped |
| F-101 | screens/settings_screen.dart: voice preview | Settings > Voice | Mapped |
| F-102 | screens/settings_screen.dart: appearance | Settings > Appearance | Mapped |
| F-103 | screens/settings_screen.dart; core/audio.dart | Settings > toggles | Partial: global haptic and automatic speech compliance needs device audit |
| F-104 | screens/settings_screen.dart: _reset | Settings > Reset | Mapped |
| F-110 | core/repository.dart, core/audio.dart, screens/speak_screen.dart | App offline | Partial: on-device speech and complete resource pack unverified |
| F-111 | core/progress_store.dart | Relaunch | Mapped |
| F-112 | core/audio.dart, question_views.dart, speak_screen.dart | Voice unavailable | Mapped |
| F-113 | screens/app_shell.dart; screens/session_screen.dart | Back and session exit | Partial: predictive back on Android unverified |
| F-114 | screen constraints and responsive layouts | All routes | Partial: complete route matrix and physical devices needed |
| F-115 | theme/motion_prefs.dart, screen Semantics | System accessibility | Partial: complete TalkBack and touch target audit needed |

## Section 8 motion catalogue

| Event | Implementing widget | Remaining exactness |
|---|---|---|
| Button press | widgets/px_button.dart: PxButton | Review spring and single haptic across legacy buttons |
| Nav change | screens/app_shell.dart: select/_destination | Curved notch and per-destination highlight; sliding indicator differs |
| List entrance | screens/home_screen.dart: _Enter | Other routes not exhaustively mapped |
| Hotspot idle | worlds/world_hotspots.dart; widgets/common.dart: PulseDot | World marker entrance finite, not repeated |
| Hotspot select | worlds/kitchen_screen.dart: _focus; WorldHotspots | Exact spring and haptic pending |
| Correct option | screens/question_views.dart: OptionTile | Check icon and semantic color; exact pop pending |
| Wrong option | widgets/common.dart: WrongShake | 400 ms shake; correct-option pulse pending |
| Feedback sheet | screens/session_screen.dart: _FeedbackPanel | 280 ms slide; exact spring/fade sequencing pending |
| Combo up | screens/session_screen.dart; widgets/px_progress.dart | Visual bump; exact haptic pending |
| Spelling tile | screens/question_views.dart: _spell | Slot animation; true arc flight pending |
| Card flip | screens/flashcards_screen.dart | 480 ms / .0012; exact swipe tint pending |
| Memory match | screens/memory_match_screen.dart: _tile | Fade and check; exact green pulse/haptic pending |
| Streak increment | screens/home_screen.dart: _HeaderStat | Exact roll animation pending |
| XP gain | screens/session_screen.dart: _FeedbackPanel | XP shown; float animation pending |
| Level up | screens/result_screen.dart: ResultScreen | Verify updated level snapshot and banner |
| Badge unlock | screens/result_screen.dart; progress_screen.dart | Exact glint timing unverified |
| Result stars | screens/result_screen.dart | Review timing and haptic |
| Progress ring/bar | widgets/px_progress.dart | 400/900 ms |
| Image decode | widgets/skeleton.dart, picture_crop.dart | Source page precache unavailable |
| Pip idle | widgets/pip_mascot.dart | Periodic blink/ear movement; device check |

## Release blockers and quality gates

- Full authorized corpus / page assets are not available in public repository. Preserve original 3D assets and do not imply full dictionary coverage.
- Golden baselines must be captured, inspected and approved on a pinned Flutter runner; widget checks do not substitute for goldens.
- Run Android TalkBack, real offline recognition/TTS, cold start under 2 seconds, 60 FPS frame profiling, and keyboard/landscape checks on target devices.
- Audit legacy hard-coded styling, all remaining primary-action hierarchy, exact touch targets, text overflow and all motion timings. The current branch still includes legacy presentation widgets.
- Confirm current exact-head CI, no new lib/core changes, and resolve all failed acceptance checks before merge.
- Preserve XP and Leitner scheduling. UI behavior changes include new 60/150 goal choices, timed auto-advance, updated result star thresholds, word sheets, swipe rating, and explicit ungraded speech fallback. None changes the engine formula or persisted schema.

This is an open acceptance ledger, not a release sign-off.
