# V3 Phase A — Data foundation
Status: IMPLEMENTED CANDIDATE; verification/merge gates not yet certified.
Parent: main 8af4248d3f01d5971bca53d68dcddb8a5f8371fd (owner-directed Phase 0 integration; inherited rights and visual/strict analyzer blockers remain).
Branch: development/v3-phase-a-data-foundation. Product scope approved in PR #88; no licensed course content approved.

## Architecture and changed files
- lib/v3/data/models.dart: typed stable Concept, Sense, Lexeme, Course, LearningEvent, explicit skill/outcome, canonical integer-only manifest encoding, typed DataViolation.
- catalog.dart: catalog shape and relational validation, duplicate identity/legacy mapping rejection, category/lesson/pack dependency acyclicity, locale-pair lesson lexemes, rights metadata and graded-status consistency, safe media paths, scene revision/normalized nondegenerate polygon validation. Full geometry overlap semantics, actual image subject and editorial approval belong to B. A catalog cannot inject private profile/progress records. A catalog is not proof of editorial review or a release-ready pack.
- database.dart: SQLite schema version 1, foreign keys, stable ID import transaction, indexed locale/sense/due records, bounded pagination, profile/course/sense/skill keys, saved sense isolation, idempotent events and atomic reward/mastery writes. Legacy source hash unique; actual legacy map imported only if validated, ambiguous/unmapped IDs kept losslessly in quarantine. Settings/rewards and exact raw/recovery bytes retained. Unsupported schema or changed source rejected without overwriting. Injected interruption before transaction commit and reopen tested. Real process-kill/device migration not certified.
- foundation.dart and main.dart: lazy Provider-owned native DB service. **Do not migrate on startup while legacy writes remain active**. Existing v1 screen/controller remains authoritative until explicit, coordinated cutover (later phases); importLegacyAtCutover is available, not invoked automatically. No automatic state reset or shadow import. Android/iOS/macOS sqflite, Windows/Linux FFI; desktop actual runtime not verified. Web V3 store is not implemented.
- pack_manifest.dart / packs.dart: pinned version/compatibility, exact signed canonical JSON and Ed25519 trust-key verification, SHA-256/size checks, safe relative paths/case collisions, streamed regular entries, stage+atomic publish+transactional active pointer, dependency checks, cancel/retry/rollback. This is the local installation contract, not a network downloader or raw archive decoder; later transport adapter must enforce safe archive entry handling and release-specific key/rights approval. Immutable content/version identity; future controlled updates require versioned catalog migration. No embedded production signing key.
- pubspec.yaml / lock: sqflite 2.4.2, sqflite_common_ffi 2.3.7+1, sqlite3 2.9.4, crypto 3.0.6, cryptography 2.7.0. SQLite 3.x incompatible with initial FFI pin (compiler error on first run), corrected and resolved. Full Android build needed; no release build.
- test/v3_phase_a_test.dart: eight targeted tests (10 with two existing baseline fixture tests). Synthetic data only; no dummy language content included in app assets.
- .github/workflows/v3-phase-a.yml: exact-head strict new-code formatter/analyzer, targeted/full suite, fixture Android compile, inherited whole-app strict checks and existing golden comparisons, frozen actual baseline hash check. v3-phase-a-prepare.yml resolved dependency lock and formatted/verified new code before committing.

## Acceptance evidence
| Criterion | Status |
|---|---|
| Stable concepts, senses and lexemes | PASS on prepared candidate a1d270b9ee31b0bee029e53db6775b06f4ab1c16: same English homograph represents two separate senses |
| Indexed local persistence and bounded paging | PASS on Linux SQLite FFI fixture |
| Duplicate IDs and relation/cycle validation | PASS on fixture |
| Legacy backup, unmapped IDs, settings, rewards and retry | PASS on fixture |
| Interrupted migration rollback / close and reopen | PASS on simulated transaction failure fixture; physical process death not run |
| Course/profile/skill isolation and duplicate event/retry XP | PASS on fixture |
| Manifest verification, unsafe paths, missing dependencies, corruption/cancellation/interruption/rollback | PASS on fixture, transport and real pack acceptance not certified |
| New-code formatting and strict analyzer | PASS, run 48962765037 prepared source; zero issues |
| Full fixture regression / Android | Exact-head run required after preparation |
| Inherited strict analyzer / golden references | Known FAIL inherited from Phase 0; no suppression or automatic rebaseline |
| Content rights / full pack | BLOCKED by lack of real approved assets and lexemes; do not advertise courses |
| Phase merge | Pending verified gates |

Run 48962324466 first attempt: dependency incompatibility, tests failed compilation. Run 48962463897 corrected pin: 9 targeted passed, strict new-code analyzer zero issues. Run 48962765037 with stricter catalog validation: **10 targeted passed**, strict new-code analyzer zero issues, formatted code and lockfile committed as a1d270b9ee31b0bee029e53db6775b06f4ab1c16. This evidence is about prepared source, not the final whole-app gates. No unverified feature labeled as release complete.

## F-ID traceability
Original acceptance paths and full 62-row baseline matrix: docs/V3_PHASE_0.md. All prior v1 routes and learning core remain in place; only main Provider addition. The new database is not yet driving legacy views. Table identifies affected or retained behaviors; fixture test references are not individual device acceptance.
| ID | Phase A adaptation / retained functionality | Evidence target |
|---|---|---|
| F-01 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-02 | Legacy profile fields backed up and imported; existing onboarding unchanged | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-03 | Goal configuration preserved as exact legacy settings | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-04 | Existing v1 onboarding unchanged; explicit migration tested | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-10 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-11 | Legacy streak/goal history stored exactly; no invented activity | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-12 | Legacy XP retained; idempotent per-course skill events added | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-13 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-14 | New due index; existing UI review unchanged | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-15 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-16 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-17 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-18 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-19 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-20 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-21 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-22 | Indexed paginated source/target lexeme retrieval; UI search later | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-23 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-30 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-31 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-32 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-33 | Saved sense key isolated by profile/course; existing card unchanged | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-34 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-35 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-36 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-40 | Legacy SRS boxes preserved; course events independent | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-41 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-42 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-43 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-44 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-45 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-46 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-47 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-48 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-49 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-50 | Leitner intervals preserved in new skill events | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-51 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-52 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-60 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-61 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-62 | Retry events ungraded for mastery/XP | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-63 | Idempotent event reward accounting; v1 formulas unchanged | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-64 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-65 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-80 | Legacy global rewards kept separately | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-81 | New activity records independent of goal history | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-82 | Skill progress separate from legacy composite | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-83 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-84 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-85 | New due index; existing weak-word UI unchanged | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-86 | Course-isolated saves and legacy starred quarantine | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-100 | Exact v1 settings backup | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-101 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-102 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-103 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-104 | Existing reset unchanged; no V3 migration resets source | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-110 | Native indexed store and verified local pack installer; real device offline later | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-111 | Transactional migration, recovery copy and reopen tests | test/v3_phase_a_test.dart; existing v1 regression and Phase 0 matrix |
| F-112 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-113 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-114 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |
| F-115 | Existing v1 behavior retained; no presentation or learning engine edits in Phase A | Inherited Phase 0 matrix and full fixture regression |

## Commands
From pupliex: flutter pub get; dart format --output=none --set-exit-if-changed lib/v3 test/v3_phase_a_test.dart; flutter analyze --fatal-infos lib/v3 test/v3_phase_a_test.dart; flutter test test/v3_phase_a_test.dart test/v3_phase_0_baseline_test.dart --reporter expanded; flutter test --reporter expanded --timeout 60s; flutter build apk --debug --no-pub; flutter analyze --fatal-infos; flutter test visual_tests/redesign_golden_test.dart. Linux FFI runner installs libsqlite3-dev. No physical device, signed production release or full authorized content verification.

## Re-audit follow-up: eligibility and reward integrity

The 2026-12-22 V3 re-audit found that persistence accepted unsupported or
pending-course events. Repository guards now require approved course, sense,
rights, exact approved locale pair and course/lesson skill. New multilingual
events cannot exceed the 10 XP first-attempt reward. Prior legacy migration and
historical rows remain intact. The initial repair passed all 207 Flutter tests
(one skipped) in 51016148019, while the follow-up reward bound and course
report require new exact-head CI. No production content approvals.
