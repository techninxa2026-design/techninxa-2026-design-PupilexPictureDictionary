# Phase G — Section 8 motion catalogue

Base main: fda42d6. Phase F final gate: 24 targeted tests, 351 regression tests passed, one skipped. Phase G changes only presentation and tests, not core scoring, XP, SRS or data.

| Catalogue event | File / widget | Timing / feedback |
|---|---|---|
| Button press | widgets/px_button.dart PxButton; widgets/px_tile.dart PxTile; widgets/common.dart BouncyTap | 120ms, .96 keycap press, compressed edge, spring; selection via HapticPrefs; legacy tile scale retained |
| Nav tab change | screens/app_shell.dart _AppShellState, _NavSpring | 320ms, morph pill, outline/filled icon, label fade, selection |
| Screen enter (lists) | widgets/motion.dart StaggeredArrival; Home _Enter; Library _LibraryEntrance; PracticeHub | 320ms travel, 16dp, 40ms stagger, maximum eight; reduced 80ms opacity only |
| Hotspot idle | worlds/world_hotspots.dart WorldHotspots; widgets/common.dart PulseDot | 1600ms, 1→1.9, .45→0, stagger native points; stops hidden/background |
| Hotspot select | worlds/world_hotspots.dart _HotspotPainter; worlds/kitchen_screen.dart _focus/_choose | 480ms, 1.25 selection, other markers .6, 2.2x, light |
| Option correct | screens/question_views.dart OptionTile/_submit; core/audio.dart Speaker.good | 300ms fill/check, Pip cheer, light |
| Option wrong | widgets/common.dart WrongShake; question_views OptionTile/_submit; Speaker.bad | 400ms, 8dp damped three-cycle shake, target pulse, heavy |
| Feedback sheet | screens/session_screen.dart _FeedbackPanel; widgets/px_sheet.dart PxSheet | 280ms springSoft, 80ms content delay; reduced static |
| Combo up | session_screen.dart combo chip; widgets/px_progress.dart PxProgressBar | 250ms, 1.3 pop, bar bump, selection |
| Spelling tile move | question_views.dart letter slot flight | 220ms arc, selection |
| Card flip | screens/flashcards_screen.dart FlashcardsScreen; memory_match_screen.dart _tile | 480ms rotateY perspective, selection |
| Memory match | memory_match_screen.dart _pick/_tile | 420ms green pulse, settled .5 opacity, medium |
| Streak increment | screens/home_screen.dart _StreakStat | 700ms flame wobble and rolling count, medium only on increment |
| XP gain | session_screen.dart _FloatingXp | 600ms float and fade; static gain label in reduced mode |
| Level up | screens/result_screen.dart _RewardReveal / ConfettiController | 1200ms shine and bounded confetti; one medium per level reveal |
| Badge unlock | result_screen.dart _RewardReveal; progress_screen.dart _AchievementMedallion | 700ms glint, medium once on new reward; historical badges no haptic |
| Result stars | result_screen.dart _ResultStarSpring / _starHaptic | 450ms, 150ms stagger, light for earned stars |
| Progress ring/bar | widgets/px_progress.dart PxRing/PxProgressBar; widgets/motion.dart MotionProgress | 400–900ms easeOutCubic; immediate accurate value in reduced mode |
| Image decode | widgets/skeleton.dart PxSkeleton; widgets/motion.dart ArtReveal | 200ms reveal; native synchronous geometry does not require scan decoding; static in reduced mode |
| Pip idle | widgets/pip_mascot.dart PipMascot | 200ms, blink 4s, ear wiggle 8s; stops hidden/background |

MotionPrefs is the single duration/visibility helper. HapticPrefs gates selection/light/medium/heavy at call time, independently of reduced motion, and catches platform failures. Speaker retains its existing preference-aware audio and answer haptics. Explicit per-screen interactions in Section 7 (splash, nav fade, onboarding, review pulse, daily shine, scroll parallax, swipe, question transitions) and user-triggered native model inspection are retained; they are not treated as arbitrary decorations. This is not proof that every legacy animation has been eliminated. Artwork and progress use immediate static reduced-motion states to retain existing accessibility acceptance. Physical Android vibration, frame timing and full visual acceptance require device checks. No APK build.
