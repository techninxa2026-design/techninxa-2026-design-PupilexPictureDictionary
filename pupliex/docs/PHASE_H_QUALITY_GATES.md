# Phase H — Accessibility, performance and tests

Original specification §9 Phase H and §11 quality gates. Base main eb13988. No learning engine, SRS, XP formulas, storage schema or question generation edits in Phase H.

## Changes

- `main.dart`: run independent local resource and progress loads concurrently; mount the validated app before queued TTS initialization. A missing/unavailable voice still uses the existing ungraded skip/fallback. Actual cold-start time is not measured.
- `screens/app_shell.dart`: lazily mount each of the four tabs on first visit, preserve existing tab state afterwards, cancel the minute refresh when backgrounded, resume on foreground.
- `screens/question_views.dart`: separate graded native scene painting into a RepaintBoundary; label the scene without leaking the answer; expose correct/incorrect/not-selected feedback through semantics. Existing accessible skip is retained for visually dependent tasks.
- `screens/search_screen.dart`: persistent field label and per-word save/remove labels.
- `widgets/picture_crop.dart`: meaningful non-answer-revealing illustration status and exclude redundant decorative row thumbnails from semantics.
- `test/phase_h_quality_gates_test.dart`: lazy tab construction and preserved search, eight correct/wrong session combinations (360x640, 412x915, 600x900, 640x360; both themes; 200% text, reduced motion). Confirms unscored retry behavior unchanged.
- Dedicated CI runs whole-app analysis, fixture-only offline source guard, targeted accessibility/motion/responsive suite, and full regression. Visual workflow also runs on Phase H branch with strict old-baseline comparison.

## Verified development evidence

Run 48955683391, head 113c3a2: static analyzer exited zero with 1626 informational findings permitted by --no-fatal-infos; this is NOT a zero-finding analyzer. Offline source guard and bundled font check passed. Targeted acceptance **51 passed**. Full fixture suite **364 passed, 1 skipped, 0 failed**. Phase G final gate previously passed 48 targeted and 355 regression tests, one skipped.

## Visual review

Run 48955683379, same head: 12/12 pixel comparisons differ from the older reviewed baselines (not a passing visual gate). Artifact 16608694006 contains all 48 master/current/diff PNGs. Visual inspection of all twelve pairs: Home changes reflect the Phase B hero/header reorganization, Topic the Phase C reveal switch, Session the Phase D answer typography, Result the contrast-corrected ring, Progress the Phase F stat tiles and calendar. No visible clipping in those 412x915 captures; fixture data is intentionally synthetic. Old baselines remain unchanged pending explicit owner visual approval. Do not suppress differences or auto-update the accepted references.

## Section 11 gate status

| Gate | Evidence / limitation |
|---|---|
| Feature Lock | 62 identifiers mapped in historical REDESIGN_RELEASE_AUDIT.md; source mappings not equivalent to all individual acceptance tests. Phase C native collection boards and two reference galleries, later practice screens and haptics supplement the older ledger. Private corpus, reviewed picture eligibility and authored-scene equivalence remain incomplete/unverified. |
| Consistency | Shared tokens/theme/components retained; remaining legacy literals, theme variants and analyzer informational findings prevent strict compliance certification. |
| Hierarchy | WordCard tests verify one enabled filled primary action. Universal one-filled-button and title-style audit not proven. |
| Touch | Shared controls use at least 48dp; WordCard Android target and label guideline tests pass. Not all legacy controls and TalkBack traversal measured. |
| Contrast | Palette and keycap contrast tests pass; level and goal tracks improved in earlier phases. Whole-screen contrast, especially disabled/dim states, not certified. |
| Text scale / responsive | Four sizes, two themes, 2x text and reduced motion tested on representative routes including correct/wrong feedback. Physical keyboard and all screens not verified. |
| Motion | Phase G catalogue, lifecycle cancellation and haptics tests passed. Actual 60fps and vibration quality require real hardware. |
| Performance | Lazy tabs, bounded geometry cache from C, isolated native paint and non-blocking TTS. No measured startup <2s or device frame/memory profile. Native art intentionally replaces source scans. |
| Offline | CI source guard, local bundled fonts/native art; actual Android airplane mode and platform recognition not verified. |
| Tests | Development gate green at tested code head, golden mismatch 12/12 pending owner acceptance. |

This is a development handoff for owner local verification, not release or comprehensive accessibility certification. No APK build or Play release. Final audit is a separate §10 step. 
