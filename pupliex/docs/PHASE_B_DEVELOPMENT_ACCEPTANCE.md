# Phase B development acceptance ledger

Scope: PDF sections 7.1–7.3, F-01–04 and F-10–19. Navigation uses the owner's later curved cradle design; onboarding uses original native 3D rather than copyrighted scans. No scoring/SRS/storage changes, no APK/AAB builds or release. Owner requests main merge only after Phase B verification.

## Feature-lock traceability

| ID | Implementation | Evidence / current status |
|---|---|---|
| F-01 | splash_screen.dart | Finite logo/Pip animation, reduced-motion skip; phase_b_shell_home_test.dart |
| F-02 | onboarding_screen.dart, home_screen.dart | 12 avatars, name and saved-profile display; widget_test.dart, phase_b_shell_home_test.dart |
| F-03 | onboarding_screen.dart, home_screen.dart | Four unchanged XP goals and goal ring; persisted goal test |
| F-04 | main.dart, onboarding_screen.dart | Persistent onboarding and relaunch test |
| F-10 | home_screen.dart | Saved greeting and avatar; profile test |
| F-11 | home_screen.dart, core/progress_store.dart | Home displays recorded activity-day streak using positive XP or historical goal days, separately retaining existing goal streak and reward logic. Tests cover multiple XP events per day, consecutive days, persistence, and missed day. |
| F-12 | home_screen.dart, core/progress_store.dart | XP, level and title; unchanged level formula, phase3_engine_test.dart |
| F-13 | home_screen.dart, px_progress.dart | Goal ring and sleepy/happy/cheer Pip; zero-XP and persisted goal tests |
| F-14 | home_screen.dart, topic_screen.dart | Exact due count across corpus; disabled empty card, due-only pulse, existing review runner |
| F-15 | home_screen.dart, topic_screen.dart | Daily challenge entry and six-second shine; engine fixture verifies ten mixed questions, runtime depends on eligible content |
| F-16 | home_screen.dart | Stable local calendar daily word, native picture, speaker, saved-word toggle; phase6_navigation_test.dart checks day stability |
| F-17 | home_screen.dart, guided_lesson_screen.dart | Hero action routes to saved topic, including mastered topics; explicit fixture routing test |
| F-18 | home_screen.dart, library_screen.dart | Horizontal unit rail, per-unit progress and scroll-based emoji parallax; full private corpus device validation outstanding |
| F-19 | home_screen.dart | Settings entry retained |
| Shell | app_shell.dart | Curved four-tab navigation with central Learn, retained tab state, fade-through, selected-label fade and morphing indicator, Back returns Home |

## Verification

Baseline Phase B run 48946672164 at 02182ba: 35 targeted tests passed; full fixture suite 333 passed, one skipped; five informational analyzer findings. Subsequent run 48947026209 at 42c5c97: two newly added widget tests failed on pending platform TTS timeout timers. Test-only fake speaker correction f150baa; no assertions removed. Latest batch adds bounded periodic decorative animations, reduced-motion/visibility/lifecycle handling, exact due count and updated CI scope. Run 48947563514 at c4ea57a: 38 targeted passed, 336 regression passed, one skipped, 10 analyzer infos. Subsequent activity-streak and hotspot adjustments require new exact-head CI. Visual regression comparison is now enabled on the development branch. APK compilation is retained as a manual-dispatch-only step, while the standard Android checks still perform analysis, privacy checks and tests. Do not carry over previous green status.

## Remaining acceptance risks

- F-11: activity streak derives from existing daily XP/goal records. Zero-XP study events lack historical daily records and are not counted; legacy goal streak remains independent. No storage or rewards change.
- Welcome hotspot rings now use the specified 1600 ms interval, staggered by 400 ms; pause when hidden/reduced-motion.
- Hero and unit artwork use scroll-driven parallax, not accelerometer tilt.
- Real-device performance and visual review, golden comparison, SDK informational warnings and private-corpus acceptance remain unverified.
- No later-phase development until the Phase B development gate passes and unresolved acceptance decisions are addressed.
