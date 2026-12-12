# Phase D — Session shell and exercise views

Basis: original UI/UX specification sections 7.6 and 7.7; phase prompt D. Branch from main 313e32b. No change to quiz.dart, progress_store.dart, SRS/rewards or the existing artwork approval policy.

| Requirement | Implementation |
|---|---|
| F-40 | Existing flashcards and self-assessment preserved; dedicated redesign belongs to E. |
| F-41 / F-42 | Four text/picture options, native 3D prompt, 24dp picture corners, finite coral target ring, correct/wrong icons and dimmed distractors. |
| F-43 | Listen and replay, automatic speech when enabled, ungraded skip on unavailable cue. |
| F-44 | Letter selection, undo, arc flight, wrong shake, correct staggered bounce. Accessible 48dp targets retained rather than shrinking touch surfaces to the specified 46dp visual width. |
| F-45 | First-letter hint, keyboard focus scrolling and input scroll padding. |
| F-46 | Pinch/zoom, wrong-position X and finite green target pulse. Native geometry retains exact object selection instead of the original source scan's 7% coordinate tolerance. |
| F-47 | Existing 60s lightning timer, automatic advancement, timeout handling. Coral under 10s and spoken remaining-time label. |
| F-50 / F-51 | Existing Leitner review and mixed ten-question generator preserved. |
| F-60 | Existing progress and combo animation; close target at least 48dp; directional 200ms out / 320ms in transitions. |
| F-61 | Existing spring feedback with Pip, answer Title M, speaker, semantic keycap and non-colour-only feedback. |
| F-62 / F-63 | Existing single retry queue and reward rules preserved (including original minimum-length perfect bonus). |
| F-64 | 900ms confetti, 150ms staggered spring stars, 800ms XP count-up, level ring contrast, level banner shine, staggered badge glint. |
| F-65 | Existing exit confirmation, retained earned progress, destructive Leave. |

Initial run 48950967151: static analysis succeeded, 43 tests passed and one new scene-tap test failed with no submitted answer. The test now uses phone-sized viewport, explicitly scrolls to the real gesture surface, and validates wrong-object coordinates before tapping. The implementation has a stable scene-surface key. No assertions removed. Latest checks must pass before declaring the changes verified. No APK compilation or Phase E development. Device keyboard, touch and visual acceptance remain subject to physical-device testing; private corpus and native-scene coverage are inherited constraints.
