# V3 Phase C — whole-app 2D transition readiness
**OPEN / BLOCKED — NOT ACCEPTED.** This branch is stacked on Phase B (92dfac651cc8dc528799741e1f54dc91c8c3f6e0); main remains f95da9b4b27614a5876831fefb3599ba9fd4087f. Phase B approval and full scope are prerequisites. The owner requested Phase C, so this is non-destructive preparatory engineering, not a runtime cutover or a phase-complete merge.

## Source audit and implementation
- PictureCrop, WordThumb, ScenePreview: legacy mesh/vector renderer and availability callbacks; replace only with verified local images and actual decode readiness.
- CoverArt / TitleCover: legacy scene/model previews; decorative category motifs are not word cues.
- TopicScreen: scene navigation, model/word preview, eligibility, page state and object controls; requires replacement scene, precise hotspot registration and accessible list.
- GuidedLessonScreen / HomeScreen: recommended world, image availability and word of day.
- QuestionViews / core/quiz.dart: native/mesh eligibility, scene hit rules, distractors and skip; require identical learning behavior with reviewed per-capability 2D media, no fallback that leaks answers.
- FlashcardsScreen, MemoryMatchScreen, SpeakScreen: images and eligibility; preserve ratings, six distinct cues and speech fallback.
- OnboardingScreen: hardcoded native scene preview; replace with approved scene.
- ReferenceGalleryScreen: reference-only 3D figures; independently reviewed 2D gallery parity required.
- UnitScreen, practice hub, library, search, progress, dev gallery and all other references: automatic inventory scans all runtime Dart files outside renderer directories; no false completion from file deletion.
- lib/v3/transition/reviewed_bindings.dart: explicit reviewed legacy IDs, page and hotspot mappings; signed legacy_bindings.json byte hash verified, stable sense and image revision/master checksum checked, exact repository ID coverage required. No label matching, no old coordinates imported as 2D geometry. Candidate-only pack cannot activate. Catalog verification includes actual image reads. Default pilot scope unchanged; full catalog support requires signed reviewed content. Full mapping remains unwired to Provider until parity and content gates. Current gate conservatively requires all legacy words/pages to have mappings; approved nonvisual/reference-only exceptions require a separate audited design before cutover.
- test/v3_phase_c_transition_test.dart: synthetic homograph identity, missing coverage, duplicate and pending/stale review assertions. End-to-end full content validation cannot run without approved signed replacement assets.
- scripts/v3_phase_c_inventory.py: read-only runtime reference inventory and 62-ID check; --require-removed fails closed while references/source files remain.
- .github/workflows/v3-phase-c.yml: targeted strict analysis and regression, separate fail-closed renderer-removal gate. No automatic golden rebaseline.

Phase B latest known run 48965266860: 310 WebP variants hash and schema passed, new-code analyzer zero findings, 4 targeted tests passed and one accessibility test failed solely at teardown due active SemanticsHandle. Fix 92dfac6 disposes the handle within the test; retest required. No approved pilot images or scenes, no full corpus. No old renderers deleted, no learning routes switched, no release or main merge. Phase C visual baseline, actual device accessibility and airplane mode remain unverified.

## Original feature ID traceability (not acceptance)
| ID | Baseline source anchor | Phase C status |
|---|---|---|
| F-01 | screens/splash_screen.dart SplashGate | Legacy behavior retained; regressions required |
| F-02 | screens/onboarding_screen.dart OnboardingScreen; settings_screen.dart SettingsScreen | Legacy behavior retained; regressions required |
| F-03 | screens/onboarding_screen.dart; screens/settings_screen.dart; screens/home_screen.dart _GoalHero | Legacy behavior retained; regressions required |
| F-04 | main.dart Pupilex; core/progress_store.dart | Legacy behavior retained; regressions required |
| F-10 | screens/home_screen.dart HomeScreen | Legacy behavior retained; regressions required |
| F-11 | screens/home_screen.dart homeActivityStreak / _StreakStat | Legacy behavior retained; regressions required |
| F-12 | screens/home_screen.dart _HeaderStat; core/progress_store.dart | Legacy behavior retained; regressions required |
| F-13 | screens/home_screen.dart _GoalHero | Legacy behavior retained; regressions required |
| F-14 | screens/home_screen.dart _ActivityTile; screens/practice_hub_screen.dart; core/quiz.dart SessionBuilder.review | Legacy behavior retained; regressions required |
| F-15 | screens/home_screen.dart; core/quiz.dart SessionBuilder.dailyChallenge | Legacy behavior retained; regressions required |
| F-16 | screens/home_screen.dart wordOfDay / _DailyWord | 2D parity pending; reviewed binding and media readiness gate required |
| F-17 | screens/home_screen.dart _GoalHero; screens/guided_lesson_screen.dart openGuidedLesson | 2D parity pending; reviewed binding and media readiness gate required |
| F-18 | screens/home_screen.dart _UnitCard | 2D parity pending; reviewed binding and media readiness gate required |
| F-19 | screens/home_screen.dart HomeScreen | Legacy behavior retained; regressions required |
| F-20 | screens/library_screen.dart LibraryScreen / UnitTile | 2D parity pending; reviewed binding and media readiness gate required |
| F-21 | screens/unit_screen.dart UnitScreen / _PathTopic / TopicTile | 2D parity pending; reviewed binding and media readiness gate required |
| F-22 | screens/library_screen.dart; screens/search_screen.dart SearchScreen | 2D parity pending; reviewed binding and media readiness gate required |
| F-23 | screens/topic_screen.dart openTopic; screens/reference_gallery_screen.dart ReferenceGalleryScreen | 2D parity pending; reviewed binding and media readiness gate required |
| F-30 | worlds/kitchen_screen.dart MeshWorldScreen / _scene / _collection; screens/topic_screen.dart TopicScreen | 2D parity pending; reviewed binding and media readiness gate required |
| F-31 | worlds/world_hotspots.dart WorldHotspots; worlds/kitchen_screen.dart _wordRail / _collection | 2D parity pending; reviewed binding and media readiness gate required |
| F-32 | worlds/kitchen_screen.dart _choose / _focus | 2D parity pending; reviewed binding and media readiness gate required |
| F-33 | screens/word_card.dart WordCard; worlds/kitchen_screen.dart _panel | 2D parity pending; reviewed binding and media readiness gate required |
| F-34 | worlds/kitchen_screen.dart _changePage; screens/topic_screen.dart _switchPage | 2D parity pending; reviewed binding and media readiness gate required |
| F-35 | screens/topic_screen.dart VocabularyRow; worlds/kitchen_screen.dart _panel / _choose | 2D parity pending; reviewed binding and media readiness gate required |
| F-36 | screens/topic_screen.dart TopicPracticePanel / launchPractice; screens/guided_lesson_screen.dart | 2D parity pending; reviewed binding and media readiness gate required |
| F-40 | screens/flashcards_screen.dart FlashcardsScreen / _rate | 2D parity pending; reviewed binding and media readiness gate required |
| F-41 | screens/question_views.dart _pictureQuiz; core/quiz.dart SessionBuilder.make | 2D parity pending; reviewed binding and media readiness gate required |
| F-42 | screens/question_views.dart _wordToPicture; core/quiz.dart SessionBuilder.make | 2D parity pending; reviewed binding and media readiness gate required |
| F-43 | screens/question_views.dart _listenPick / _speak | 2D parity pending; reviewed binding and media readiness gate required |
| F-44 | screens/question_views.dart _spell / _selectLetter / _undoLetter | 2D parity pending; reviewed binding and media readiness gate required |
| F-45 | screens/question_views.dart _typeIt / _revealInput / _checkTyped | 2D parity pending; reviewed binding and media readiness gate required |
| F-46 | screens/question_views.dart _meshScene; core/quiz.dart sceneHit | 2D parity pending; reviewed binding and media readiness gate required |
| F-47 | screens/session_screen.dart _tick / _answer; core/quiz.dart SessionBuilder.lightning | 2D parity pending; reviewed binding and media readiness gate required |
| F-48 | screens/memory_match_screen.dart MemoryMatchScreen / _pick | 2D parity pending; reviewed binding and media readiness gate required |
| F-49 | screens/speak_screen.dart SpeakScreen / speechSimilarity / _start / _grade | 2D parity pending; reviewed binding and media readiness gate required |
| F-50 | core/quiz.dart SessionBuilder.review / adaptive; core/progress_store.dart | Legacy behavior retained; regressions required |
| F-51 | screens/topic_screen.dart PracticeKind.questions; core/quiz.dart SessionBuilder.fromWords | 2D parity pending; reviewed binding and media readiness gate required |
| F-52 | screens/practice_hub_screen.dart PracticeHubScreen / _open | 2D parity pending; reviewed binding and media readiness gate required |
| F-60 | screens/session_screen.dart; widgets/px_progress.dart PxProgressBar | Legacy behavior retained; regressions required |
| F-61 | screens/session_screen.dart _FeedbackPanel | 2D parity pending; reviewed binding and media readiness gate required |
| F-62 | core/quiz.dart SessionRun; screens/session_screen.dart | Legacy behavior retained; regressions required |
| F-63 | core/quiz.dart SessionRun.answer / finish | Legacy behavior retained; regressions required |
| F-64 | screens/result_screen.dart ResultScreen / SessionSummary | Legacy behavior retained; regressions required |
| F-65 | screens/session_screen.dart _leave | Legacy behavior retained; regressions required |
| F-80 | screens/progress_screen.dart ProgressScreen | Legacy behavior retained; regressions required |
| F-81 | screens/progress_screen.dart recentDays / ProgressScreen | Legacy behavior retained; regressions required |
| F-82 | screens/progress_screen.dart ProgressScreen; core/progress_store.dart | Legacy behavior retained; regressions required |
| F-83 | screens/progress_screen.dart ProgressScreen | Legacy behavior retained; regressions required |
| F-84 | screens/progress_screen.dart _AchievementMedallion; core/progress_store.dart badgeDefs | Legacy behavior retained; regressions required |
| F-85 | screens/progress_screen.dart; screens/search_screen.dart; launchPractice | 2D parity pending; reviewed binding and media readiness gate required |
| F-86 | screens/progress_screen.dart; screens/search_screen.dart SearchScreen | 2D parity pending; reviewed binding and media readiness gate required |
| F-100 | screens/settings_screen.dart _save / build | Legacy behavior retained; regressions required |
| F-101 | screens/settings_screen.dart SettingsScreen; core/audio.dart Speaker | Legacy behavior retained; regressions required |
| F-102 | screens/settings_screen.dart SettingsScreen; main.dart Pupilex | Legacy behavior retained; regressions required |
| F-103 | screens/settings_screen.dart; core/audio.dart; theme/haptic_prefs.dart | Legacy behavior retained; regressions required |
| F-104 | screens/settings_screen.dart _reset; core/progress_store.dart resetAll | Legacy behavior retained; regressions required |
| F-110 | main.dart; core/repository.dart Repository.load; screens/speak_screen.dart DeviceSpeechRecognition | 2D parity pending; reviewed binding and media readiness gate required |
| F-111 | core/progress_store.dart flush / load; main.dart | Legacy behavior retained; regressions required |
| F-112 | core/audio.dart Speaker; screens/question_views.dart _skip; screens/speak_screen.dart | 2D parity pending; reviewed binding and media readiness gate required |
| F-113 | screens/app_shell.dart AppShell; screens/session_screen.dart _leave / PopScope | Legacy behavior retained; regressions required |
| F-114 | test/redesign_quality_test.dart; test/phase_h_quality_gates_test.dart; test/phase9_audit_test.dart | 2D parity pending; reviewed binding and media readiness gate required |
| F-115 | theme/motion_prefs.dart; theme/haptic_prefs.dart; test/redesign_quality_test.dart | 2D parity pending; reviewed binding and media readiness gate required |

## Corrected owner-local corpus re-audit — 2026-12-12
- Phase A is not reopened. The owner-supplied corrected JSON was inspected without uploading the source or its individual entries to GitHub. Raw SHA-256: `c64a3666e9ee08a720497abb26fa60d4762132af4466db1158b56e3b0955c5e1`.
- Structural counts: 12 units, 128 topics, 168 pages, 3,347 unique word IDs (2,868 word, 445 action, 34 phrase); zero blank texts, duplicate word IDs or invalid page indices in this audit.
- Phase B PR #90 at `1472e194bcf86e16bc9fa07b4da4ccb94747b75e`: 100 review-only candidate concepts, five scenes, 40 proposed hotspots and 310 raster variants. Comparing candidate labels with corrected corpus entries using the review queue's existing exact-text/slash-form and kind matching rule gives 58 proposed source entries and 49 distinct suggested pilot assets (33 noun, 10 action, six abstract); 51 candidate assets have no exact match. This is not semantic approval. No source page coordinates are reused for scenes. Approved bindings remain zero; do not inflate coverage.
- Phase C scene explorer now invalidates stale catalog/scene/quality readiness, handles empty or reduced page sets safely, and restricts selection to visible regions. Commits `8b12f627704deabce8bc6fe36b01adbb490c2470` and `9d8977ba64cab2de267fb8a22c5573ff1e1c5ffb` include implementation and regression test respectively. Exact-head CI still required; not claimed passed.
- Previous Phase C head `1507ebc02c08874b906c5f2861f2567875a2bc8c`: Android checks passed (48972265548), visual regression failed (48972265533). Previous Phase B head checks reported action_required. No baseline regeneration or gate bypass authorized. Full approved asset coverage, signed stable bindings, reviewed visual baselines, physical device/offline checks and runtime removal remain release blockers. PR #91 stays stacked on #90; neither is phase-complete or merged to main.

## Follow-up implementation and exact-head evidence — 2026-12-12
- Head `7471de2622929fcc9065759b2e1ec9d781244ccb`: dedicated transition workflow 48974326630, mapping-and-regression job 150632121522 passed synthetic installer, formatter/analyzer (after formatting in CI), signed mapping, local image integrity and full fixture regression. Removal job 150632121179 failed: 62 feature IDs, 15 runtime files, 152 callsite hits and 47 renderer files remain. Visual workflow 48974331480 failed; no golden baseline updates.
- F-40: removed perspective rotation from flashcard reveal, now flat fade with the old answer face immediately removed from the tree. Commit `b9d1f9e71cf4953a42830c82448244c972c7eca5`.
- F-04/F-110: new local verified 2D startup loader, build-pinned Ed25519 public trust, bounded manifest read, dependency rejection, fail-closed configuration and injection into existing Provider tree. Commits `eb39802d07dcf801ca7ef6cc8b42f01a7fc432fd` and `25dce3ad45260d1ae9e62852f790aad89ce59480`. Signed fixture startup, missing trust and tampered manifest tests added in `b5830e8ee373d1ea16df8e7088a1334ce0efa235`. PictureCrop reports loading as not ready in `624463b18f387cafa55ddd5613db65796e0dc007` (F-40/F-41/F-42). New exact-head checks pending; no pass claimed.
- Owner-local testing contract: install the independently approved complete pack in the platform application support directory under `reviewed_2d/`, including `pack_manifest.json`, the signed catalog and revision-bound `legacy_bindings.json`. Compile with `--dart-define=PUPILEX_REQUIRE_REVIEWED_2D=true`, `--dart-define=PUPILEX_CONTENT_KEY_ID=<approved-key-id>`, `--dart-define=PUPILEX_CONTENT_PUBLIC_KEY=<base64-public-key>`, and the actual `PUPILEX_APP_VERSION`. Do not trust a key supplied by the pack. No production signing key or approved content has been invented. Unconfigured builds still use the legacy fallback until content parity is proven; configured builds do not silently fall back. This is a startup integration, not a complete installer or production cutover.
- Remaining acceptance: approved Phase B content, complete reviewed corpus/scene bindings for the agreed cutover scope, actual route parity (including reference galleries and all practice modes), remove legacy paths and files, review actual visual baselines, device/offline verification, exact-head regression and Android checks. PR #91 remains open, stacked on #90. No merge to main.

## Owner-authorized continuation and pilot image inspection
The owner authorized completing the outstanding migration and merging when finished. This authorizes engineering and the merge after verification; it is not evidence that all assets, rights, source-sense mappings or visual baselines have individually passed. Actual compiled review sheets 1–5 from Phase B head 1472e194 were inspected: 60 nouns, 20 actions, 20 relationships and five scenes. Several abstract cues are ambiguous: big/tall showed both alternatives without a target marker. The actions and scene diagrams also require semantic/distractor and per-source-context review. Phase B commit 3a77641984e02df435169f345d3db0a985784c1c revises big/tall source cues, bumps their revisions and retains pending review; compiled variants must be regenerated and verified before integrating the new B head into C. The original AI-assisted source registry is not an independent commercial rights grant. No approval records or signing keys have been fabricated.
- F-46: preserve the resolved question on low/normal quality switch to prevent duplicate grading (4ac6738e572d30832ca8dc8429e0c254d9479e11).
- F-31/F-46: reject nonfinite coordinates and shared-boundary ambiguous hits; reject duplicated master/normal image hashes across different asset IDs (a75475731a9c14e834e3b78e175dae25c3bc1694).
- Added regression tests for duplicate artwork and boundary/nonfinite coordinates (61f49d92828585acc4dc0f98715e4390db1adc01). Exact-head checks required.
- Previous head 2053aa5: visual workflow 48974901444 failed; transition workflow 48974897655 removal gate failed. Complete 3D removal remains blocked by absent reviewed parity content. No phase acceptance or merge claimed.

## F-32/F-34 parity follow-up
- Added bounded focus-to-hotspot zoom in the raster scene explorer (3f75a73537a7af940f9f60b72dfce237a279d1ce), enabled it in the reviewed topic route and restored selected vocabulary independently per page (ec92f1e05cc839b857f11f4b6a88a287377aa1c1). Added widget regression for zoom, accessible list and restoring selection and transform at 200% text (e80059c9d521ed236a7be6c15eb90595311a97f5). Exact-head test evidence pending.
- Prior C head d21279ed: Android verify job 150635424131 passed; removal job 150635392801 failed; visual run 48975342061 failed. B head 3a776419: release-content job 150635200622 failed independent rights/semantic approval gate. These are real outstanding acceptance failures, not requests for additional merge authorization.
- No replacement corpus pack with 3,347 reviewed word bindings and 168 reviewed page bindings is available. The current implementation requires this exact existing scope before deletion; a narrower release scope would require an explicit data/feature parity design and validation, not silent feature removal. Do not merge as completed or remove the old renderers on incomplete media coverage. No changes to main.
