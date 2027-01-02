# V3 Phase E — Guided learning
Development base: Phase D PR #94, a9eea3c31e1fd7f7427fcb70234ee4730d86cc15. Phase E is a stacked development change, not a production cutover. Prior owner approval was for the 12 Phase C screenshot baselines only. No new content approval, APK or main merge.

## Scope and implementation
- Settings → Language courses → installed reviewed course → Learning path → Guided learning. The path shows signed curriculum objectives, introduced and recalled word counts, actionable due skills, and a resume button. Only signed, verified active course catalogs are eligible. Legacy dictionary/routes/rewards remain intact; course XP is separate.
- Indexed answer keys avoid repeated normalization across a large course. Short reproducible plans follow the catalog lesson order, intersect course/lesson capabilities and choose a maximum of five new words (three alongside reviews), with two weak-due and up to three other due reviews plus two next-skill tasks. All introductions precede graded prompts. A smaller eligible pool produces a shorter session; no made-up tasks. Learning skills are recognition, listening, production; speech remains in the Phase D word detail.
- Teach screens present verified signed picture where available, source/target labels, target-locale normal/slow speech and reviewed lexeme examples. A missing picture is explicitly text-only for teaching; a graded picture task requires the verified bytes and successful decoding. Text prompts avoid ambiguous source homographs, listening avoids ambiguous target homographs, and option sets exclude overlapping accepted answers. No guessed picture binding, answer leakage through image semantics or generated debug picture grading.
- First incorrect response reveals the approved answer/context with a single correction retry. Only first correct due responses can earn XP; retries do not change mastery. Skipped questions create no event, and repeated early first attempts cannot earn XP or grow mastery even when reopened independently. Exposure is not recall. Audio/cue unavailable permits penalty-free skip; recognition scores words, not pronunciation.
- SQLite v2 adds per-profile/course guided checkpoint and exposure tables without changing v1 rows. Initial and subsequent checkpoints use revision CAS; answer event, counters, feedback and cursor commit atomically. Session/attempt IDs are stable across process recreation; concurrent or interrupted saves do not double-award XP. Completed lesson results give first-attempt correct, planned graded questions, skips, course XP and next lesson action.
- English, Bengali and Spanish interface messages are provided as localization drafts; no lexeme translation mutation.
- Technical tests use synthetic catalog only. Production starter course and contextual imagery are pending owner/native/rights review as in Phases C/D. Real-device TTS, process-death/IME/accessibility, new guided-screen visual review, whole approved pack and release-size/build gates remain open. No newly generated imagery or private corpus uploaded.

## Acceptance / evidence
| Requirement | Evidence |
|---|---|
| New path, review and next-skill progression | GuidedPlanner; deterministic synthetic fixture tests |
| No ambiguous distractors / cue bypass | planner accepted-variant intersection, source/target homograph checks, signed dependency + exact digest, decoded frame readiness |
| Session resume, retry, XP | GuidedLearning, V3Database.writeGuidedCheckpoint; CAS/concurrency/reopen/rollback tests |
| Stable migration and isolation | v2 onUpgrade; v1 database replay, cross-course tests; legacy import unchanged |
| Context phrases, target audio | GuidedLearningScreen; approved examples and CourseSpeech; physical-device audio pending |
| Approved course, real-device and complete UI acceptance | BLOCKED by inherited review/install/device requirements |
| CI | Initial commit 58e8e0a passed Android checks (191 tests passed, 1 skipped; 2 informational lint findings) and all 12 existing visual goldens, runs 50962991994 and 50962991979. Second head 4550fe6: Android run 50963484385 passed 194 tests, one skipped, one informational curly-brace lint; visual run 50963484373 passed 12/12. Final brace-only source cleanup requires exact-head rerun; read PR #95 checks before stating pass. APK intentionally not built during development. |

Affected legacy feature IDs (traceability, not new release acceptance): F-14/F-15/F-17 (review/daily/resume), F-36 and F-40–F-55 (practice/review/correction, new separate guided path), F-60–F-63 (feedback/result/rewards, existing session flows intact), F-110/F-111/F-112/F-115 (offline resume/audio/accessible alternative). See Phase 0 and C matrices for exact inherited routes. No F-ID removals.

Verification: from pupliex, `flutter pub get`; `flutter analyze`; `flutter test test/v3_phase_e_test.dart --reporter expanded`; `flutter test --reporter expanded --timeout 60s`; `flutter test visual_tests/redesign_golden_test.dart --reporter expanded`. New guided surfaces are not covered by the old 12 visual fixtures. Existing screenshot baselines untouched.

## Re-audit follow-up: activity

A teach checkpoint records zero-XP study activity in the same database
transaction as exposure. No reward or mastery is added; a failed checkpoint
still rolls back. Legacy word study and wrong answers track activity days
separately from goal streak rewards and retain known history across relaunch.
New midnight and checkpoint assertions require exact-head CI.
