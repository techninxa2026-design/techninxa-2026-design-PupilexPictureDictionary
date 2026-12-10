# Pupilex native interactive worlds — first delivery

## Design change

The original PDF is reference material only. The active app uses original Flutter Canvas/CustomPainter illustrations, separate vector objects, original scene geometry and per-object interaction callbacks. It no longer loads or bundles scanned WebP pages. Legacy scan hotspot coordinates and approval manifests are not used by the native quiz engine. The existing vocabulary IDs, local learning history, spaced repetition, XP and app identity are retained.

## Source audit and actual coverage

The supplied 181-page PDF was reopened and reviewed via page-overview contact sheets. The extracted JSON contains 12 units, 128 topics, 168 referenced illustration pages and 2,786 vocabulary entries. This is a page-level layout audit, not a full semantic review of every object. The first implementation contains **78 original drawings in three topics**: A Classroom (36), Colors (15) and Fruit (27). The classroom has 11 independent selectable scene targets, plus study cards for the other classroom entries. Collection cards provide original fruit and color drawings. Character and clock drawings include bounded motion; every study drawing has a replayable selection animation.

The remaining 2,708 entries and 125 topics require original illustrations. Two topics contain no extracted vocabulary and need native reference visuals. Unsupported entries remain text/audio study; no misleading generic drawing or PDF scan is substituted. Subtle or ambiguous art (e.g. similar fruit/color variants, book categories and action poses) is study-only. The initial 46 distinct code-drawn cues are enabled for visual quizzes by a conservative registry; human visual review is still required before calling them production ready. Scene Hunt uses native object selection, not old coordinates. Picture quiz, find the picture, spelling, true/false, flashcards and memory use native artwork for eligible words. All other learning behavior remains unchanged.

## Second delivery — interactive concept illustrations

Added 67 new mapped entries: Weather 20/21, Prepositions 9/10, Numbers and Measurements 38/39 (28 exact counting arrays and 10 measurement diagrams). The total registry is now 145/2,786 entries across six topics. Existing first-batch counts below/above describe the first delivery, not the current total. Three damaged or incomplete extracted entries are explicitly unillustrated (t007_04, t010_010, t011_12). No source wording was silently changed.

Weather includes independently drawn precipitation, temperature, fog, wind and storm scenes. Spatial diagrams use colored three-dimensional boxes and highlight the referenced object. Number study cards let the learner tap each counter once, complete the count and reset. Weather and spatial study cards include a motion scrubber. Measurements show ruler ticks, dimensional arrows and percentage grids. Count arrays and a conservative weather subset are eligible for picture questions; ambiguous spatial and measurement diagrams remain study-only. These are original authored drawings, not reused scans. Human visual review and exact-head CI are still required.

## Third delivery — Kitchen and Living Room

Added 51 native drawings (A Kitchen 26/26 and A Living Room 25/25 extracted entries). The cumulative registry covers 196/2,786 entries across eight topics. Both reference pages were inspected; the new layouts are independently authored. Kitchen: ten selectable room objects, including cabinet, microwave, refrigerator, sink, stove, blender, dishwasher, drawer, cutting board and kettle. Living room: nine selectable objects, including bookcase, fireplace, TV, window, floor lamp, sofa, coffee table, armchair and plant. All 51 objects have native study cards; selected appliances and household objects have independent state and motion controls (water, doors, toast, steam, lights, fireplace, screens and moving beaters). No reward is issued for manipulating study controls. Scene hunt now selects the correct room using vocabulary topic ID and original geometry; ambiguous art remains outside the initial visual quiz registry. Original scene drawings and controls still need visual review on real hardware.

Previous 145-entry revision 013fe539 passed analysis, automated tests and debug APK build (run 48594816099). This batch requires its own CI and local full-pack validation. No source image files were added.

## Fourth delivery — Bathroom and Bedroom

Added 49 original drawings: Bathroom 23 of 25 extracted entries, Bedroom 26 of 26. Total 245 of 2,786 across ten topics. Reviewed original book pages 43–44. The bathroom extraction has two confirmed OCR errors: t031_017 "tone" (toilet) and t031_018 "rica" (mirror). These were not silently changed or illustrated against incorrect wording. Eighteen new authored scene nodes provide object selection, zoom, pronunciation and scene practice; individual cards include water, tub filling, window coverings, cabinets, lamps, bedding and other direct-manipulation study controls. Visually ambiguous bedding and towel variants remain study-only. No scanned assets or new dependencies are bundled. Previous merged revision 7601dc1 passed all main CI checks (48597388230). This batch has new tests and requires exact-head CI and real-device visual validation.

## Fifth delivery — Dining Area and Children's Bedroom

Added 51 code-drawn entries (27 dining, 24 children's bedroom) for 296 of 2,786 extracted entries in 12 topics. The vocabulary IDs were checked against the local extracted JSON; direct review of the relevant PDF render was unavailable, so visual comparison remains pending. Two independent room layouts contain 19 new scene targets. Study cards support fan rotation, lights, pouring, cupboard opening, filling a glass, toy movement, coloring, puzzle placement and toy-chest opening. Controls are bounded, respect reduced-motion preferences, and do not award XP. Related tableware and fabric variants remain study-only. No scans, dataset files or new dependencies were added. New render, coverage, geometry and interaction tests require CI verification.

## Sixth delivery — House, Yard, Housework and Cleaning Supplies

Added 85 original drawings mapped to the authorized extracted IDs (22 house, 27 yard, 12 housework actions, 24 cleaning supplies). Cumulative 381 of 2,786 entries across 16 topics. Source pages 38, 39, 46 and 47 were inspected; the native composition is independently authored. House and yard have 18 separate selectable targets; controls demonstrate garage and mailbox opening, doorbell, lights, water flow, gardening tools and cleaning actions. New drawings are study-only until visual review, not falsely approved as graded cues. Existing approved visual modes remain unchanged. The original PDF has additional words absent from the extraction (e.g. lawn mower and housework actions M–Q), so 100% of the existing JSON would not prove 100% of the original book. No dataset or page images are committed.

## Seventh delivery — Vegetables and Food Preparation

Added 39 original native drawings (29 vegetables, 10 complete food preparation entries); cumulative registry 420/2,786 across 18 topics. Original book pages 51 and 58 were inspected. Two incomplete source entries t044_045 and t044_0D are excluded rather than silently changed. Produce study cards demonstrate leaf separation, slicing, pod contents and husk movement; cooking study cards illustrate breaking eggs, beating, greasing, stirring, cooking, chopping, sautéing, steaming, grating and mixing. Motion is bounded with reduced-motion handling; no study interaction changes XP. All new art remains study-only pending human visual review. Existing graded modes are unaffected. No PDF scans, dataset files or new dependencies added.

## Eighth delivery — Kitchen Utensils and Meat and Poultry

Added 55 original drawings: 30 of 31 extracted utensil entries and all 25 extracted meat/poultry entries. Cumulative 475/2,786 across 20 topics. Book pages 52 and 59 were inspected. The local entry t045_03 ("plastic storage") is truncated; the original says "plastic storage container". It remains excluded without altering the local dataset. Ten authored utensil scene nodes provide touch selection and study cards. Native state controls cover can opening, grating, steaming, pressing garlic, draining, rotating a timer dial, moving beaters and tongs, rolling, mixing and placing food in baking tins. Food cuts and bird shapes are study-only pending semantic and device review; no new graded cues or XP changes. No new dependencies or source scans. Previous PR #5 passed privacy checks, analysis and tests and merged at 780b3709. This batch requires exact-head CI. APK packaging remains manual-only.

## Architecture

- lib/illustrations/vector_art.dart: authored paths, shapes, colors, layered objects, scene nodes, hit targets and animation.
- lib/widgets/picture_crop.dart: compatibility API rendering native artwork, no bitmap cropping.
- lib/screens/topic_screen.dart: interactive classroom, art collections, study cards, speech and saved words.
- lib/core/quiz.dart and question_views.dart: native-art eligibility and scene grading.
- scripts/install_resources.py: installs only the authorized JSON, does not copy the PDF images.
- test/vector_art_test.dart: registry, bounds, selection, painting, readiness and native quiz tests.

## Topic production approach

Environments (home, school, streets, hospitals, workplaces): independently designed scenes, object entities, object actions and selection. Object collections (fruit, clothes, tools, animals): individually drawn recognizable forms and comparative cards. Actions and conversations: character rigs, state transitions and scenario cards. Maps, time, measurement and science: purpose-built interactive diagrams and verified geographic/scientific data rather than arbitrary shapes. All topics require a separate authored asset/scene review; no automated claim of complete visual coverage.

## Local setup

From pupliex, run python scripts/install_resources.py /path/to/pupilex_project.zip, flutter pub get, flutter analyze --no-fatal-infos, flutter test, flutter run. Existing local vocabulary JSON is sufficient; old WebP files may stay on disk but are excluded from the APK. Original dataset stays local; do not upload book scans or full extracted text to the public repository.

## Verification gate

This is the first native artwork batch, not a finished illustration library. Verify the exact current CI head and review real device renders at compact and larger sizes. Check shapes against the source vocabulary and replay gestures, audio, accessibility and reduced motion. Preserve main until the new branch passes engineering checks and the partial-coverage rollout is accepted.

## Full completion gate

On the authorized local checkout run `python scripts/audit_native_coverage.py --require-complete` from pupliex. This returns nonzero for missing, unknown or duplicate registry IDs. It measures authored mapping coverage only, not visual accuracy, source extraction completeness, or device validation. Full release additionally requires missing book entries recovered from the original material, reference-only topics handled, human semantic/visual review of each illustration and interaction, and successful exact-head Flutter analysis, tests and Android build. Until those conditions hold, do not merge this work as a completed release. The local JSON stays outside the public repository.

## Local-testing integration policy

Every feature branch and pull request runs resource privacy checks, Flutter analysis and all available automated tests. APK packaging is optional and runs only on manual workflow dispatch. Merge completed batches after those CI checks pass, using the exact tested head. A partial local-testing merge is not a full-release or device-validation claim. Full publication still requires Android build and device testing.

## UI quality contract

All subsequent work must follow [UI_DESIGN_STANDARD.md](UI_DESIGN_STANDARD.md). Do not count a renderer-wide style change as manual review of all drawings. Existing local vocabulary and learning state remain compatible. APK packaging stays manual-only.

## Eighth delivery — Deli and Seafood; Containers and Packaged Foods
Source book pages 53 and 56 visually inspected. 30 deli/seafood and 24 container/package entries added with original Canvas geometry, food textures, fish silhouettes and study-only package opening, slicing and serving controls. Cumulative registry 529/2786 (22 topics). New visual cues are not graded until individually reviewed. No source scans or dataset committed. Market topic remains next.

## Ninth delivery — The Market and Weights and Measures
Book pages 54–55 and 57 reviewed directly. 39 market and 12 measurement illustrations (580/2786 mapped IDs, 24 topics), 9 separate market scene targets, shopping and checkout controls and measurement demonstration. t043_02 is incorrectly extracted as 'tsp' despite the reference showing a cup of oil; t043_030 is a unit notation from the equivalency table, not an isolated picture. Both remain text/audio only. Measurement labels are study-only, as are all newly registered cues; no graded approval. Corrected prior halibut from whole fish to cut fish. No source assets committed. Continue with Fast Food, Coffee Shop Menu and Restaurant.
