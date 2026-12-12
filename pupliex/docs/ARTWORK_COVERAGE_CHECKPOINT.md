# Phase 1 — artwork coverage checkpoint (J01–J10)

Source inventory: owner's local authorized JSON, 12 units, 128 topics, 2,786 unique vocabulary IDs (2,508 word, 243 action, 35 phrase). Two empty reference topics require separate original gallery content. Neither the JSON nor legacy artwork is included here.

Method: compare actual corpus IDs against quoted vocabulary IDs in authored world and collection source, **excluding comments**. Source references are a preliminary coverage inventory, not proof that all faces render or that the artwork is semantically accurate. The explicit local corpus gate in quality_tests/full_corpus_acceptance_test.dart checks actual model availability. Keep study rendering separate from visual-grading eligibility.

## Unit-level source mapping after Describing Things, Personal Information and Shopping additions

| Unit | Entries | Source-mapped IDs | Unmapped IDs |
|---|---:|---:|---:|
| Everyday Language | 281 | 278 | 3 |
| People | 160 | 0 | 160 |
| Housing | 322 | 162 | 160 |
| Food | 318 | 165 | 153 |
| Clothing | 218 | 0 | 218 |
| Health | 258 | 0 | 258 |
| Community | 210 | 0 | 210 |
| Transportation | 136 | 0 | 136 |
| Areas of Study | 169 | 0 | 169 |
| Plants and Animals | 142 | 0 | 142 |
| Work | 298 | 0 | 298 |
| Recreation | 274 | 0 | 274 |
| Total | 2786 | 605 | 2181 |

Previous source inventory: 553 quoted code IDs (comments excluded). This batch adds 23 Describing Things, 19 Personal Information and 10 Shopping entries. All 52 new IDs match the supplied corpus; no unknown IDs. Five contextual action demonstrations use distinct motion rather than generic animation. Original fictional forms and explanatory labels are study-only; no personal data or source document images are embedded.

19 nonempty topics have complete source mappings: Classroom, School, Studying, Everyday Conversation, Telephone, Describing Things, Colors, Numbers and Measurements, Time, Calendar, Money, Shopping, House, Cleaning Supplies, Fruit, Vegetables, Meat and Poultry, Deli and Seafood, Containers and Packaged Foods. 29 study topics registered. Source mapping counts: 568/2508 words, 26/243 actions, 11/35 phrases. Source mapping is not visual certification.

Everyday Language has 278/281 entries mapped (98.9%); three unresolved source meanings remain. Other units and two empty reference galleries (t086 and t093) are not complete.

### J05 — editorial review queue

Do not modify the private corpus, immutable IDs, or progress data without owner-authorized source corrections.

| ID | Reason | Status |
|---|---|---|
| t002_0B | Isolated surname rather than an identifiable action instruction | Unmapped |
| t007_04 | Truncated weather term | Unmapped |
| t010_010 | Missing second comparison object and its color | Unmapped |
| t045_03 | Incomplete storage-object term | Unmapped |
| t002_013 | Extraneous numeric prefix; understandable core meaning | Model present, text review |
| t006_01 | Repeated/truncated alternative spelling | Model present, text review |
| t015_0G | Extraneous trailing numeral; understandable core meaning | Model present, text review |

This is a targeted editorial queue, not a complete language-quality audit of every source entry. Semantic and visual review of mapped entries is still required.

## Acceptance checklist

- J01: corrected source-ID inventory reconciled; repeat on every change; runtime corpus test still required.
- J02/J06: partial; 605/2786 source IDs referenced; 29 registered study topics.
- J03/J04: 26 of 243 action entries and 11 of 35 phrase entries mapped. 29 contextual demonstrations have sampled pose animation; semantic accuracy pending.
- J05: source ambiguities need authorized editorial review; preserve immutable IDs and stored progress.
- J07: full interactive world coverage outstanding. School models are individual contextual dioramas, not a shared navigable campus.
- J08: geometry and render tests for new collections added; semantic visual review pending.
- J09: shared LRU cache implemented across all 17 collection sources, capped at 128 entries and 90,000 faces. Active references survive eviction. Unit tests added; device profiling and scene/animation budgets remain outstanding.
- J10: new collections routed through the existing study registry; no changes to core grading or eligibility rules.

Next batch: start People unit while the three unresolved Everyday Language entries await authorized editorial review. Do not mark Everyday Language complete. Do not invent generic objects for unsupported text. Do not count source comments, test fixtures, references or auto-approval as verified learning assets.

Previous revision c3af689: 146 tests passed, one skipped; 12 golden comparisons passed; debug APK built (Android run 48760870613, visual run 48760870690). 296 analyzer findings remain. School and Telephone revision ed69d27 passed analysis, regression tests and 12 golden comparisons; its APK build was cancelled when the subsequent revision superseded it. Classroom revision f5d88a3 passed all 12 golden comparisons, but one outdated crop regression expected the new student study mesh to be missing. The assertion has been updated to test both real study geometry and an unsupported ID, without relaxing grading eligibility. Merged checkpoint a26b7e4 (PR #22) passed 156 regression tests (one skipped), 12 golden comparisons and Android debug APK compilation in run 48764637848. Strict analysis still has 304 informational findings. New branch requires fresh CI. No core learning logic or storage schema changes.

## People increment — hair-care tools (candidate branch)

Four new source-matched study-only IDs in `hair_tool_meshes.dart`: t017_018, t017_019, t017_020, t017_021. Original distinct paddle brush, open-loop scissors, handheld dryer and hollow ribbed rollers. Integrated into `mesh_object.dart`, `world_registry.dart` and `PictureApprovals` exclusion in `topic_screen.dart`. Uses shared geometry LRU. `hair_tool_meshes_test.dart` adds three test cases: finite distinct geometry and registration/cache, grading exclusion, thumbnail paint. No core or private corpus changes.

Candidate totals (not main or visually verified): 609/2786 source-mapped (572 words, 26 actions, 11 phrases); People 4/160, 2177 overall unmapped, 30 registered topics, 19 source-complete nonempty topics. The preceding table records PR #23 baseline. J02/J06, J08–J10 remain partial; no new action IDs. Source IDs checked against owner project JSON through read-only retrieval. Raw byte export unavailable; full local corpus runtime gate and semantic/device review remain outstanding. This branch is based on corrected PR #23 head 6300a79 and is separate to avoid invalidating its CI. Do not merge before upstream and this branch pass required checks. Next: finish hair styles/actions and age/physical description with context; keep ambiguous or subjective concepts study-only and seek source clarification for ambiguous extractions.

### People hairstyle continuation

PR #23 merged into main at 3e0c4a208abd0c7fd58b87ec930d748dbcde5088 after exact-head CI: 160 tests passed, one skipped; 12 reviewed golden comparisons passed; debug APK built. 307 analyzer findings remain. The upstream fixture correction was also carried forward into this branch. Semantic visual and device acceptance remain pending.

Added 13 hair portraits in `hair_tool_meshes.dart`: t017_04, t017_05, t017_07, t017_08, t017_09, t017_010, t017_011, t017_012, t017_013, t017_014, t017_015, t017_016, t017_017. Original 3D neutral bust with scalp shell, shaped lengths, bangs, sideburns, waves, curls, bald head and controlled hue variations. Existing 4 tools plus 13 portraits = 17 study models; all excluded from automatic graded-picture approval. `hair_tool_meshes_test.dart` now exercises all 17 and compares identical geometry across the five hair-color models, unique colors and absence of scalp geometry for bald. Candidate counts: 622/2786 (585 words, 26 actions, 11 phrases), 2164 unmapped, People 17/160, t017 17/21, 30 registered study topics, 19 source-complete nonempty topics. These are source-mapped not visually certified. Four t017 actions still unmapped; next implement distinct articulated hair-care demonstrations, then t016. CI not yet verified for these new models; J02/J03/J06/J08–J10 remain partial. No private source or core changes.

### People hair-care actions — stacked candidate

Based on PR #24 exact head 9f032008ee8cfbdaa1ac559d6af6b94c7ead3938, without superseding its Android build. `hair_tool_meshes.dart` adds four corpus-matched action IDs t017_0A, t017_0B, t017_0C, t017_0D: articulated scissors with shortening side lock and falling clipping; small perm rods with tightening helix; sequential large setting rollers; color applicator sweep with changing hair hue. `mesh_object.dart` routes them through existing context-action inspector (no core changes); inherited study registry and grading exclusion use the expanded set. `hair_tool_meshes_test.dart` exercises all 21 registered IDs and adds two cases for sampled changing poses, finite/clamped geometry, stable ID attribution and action-phase painting. Tests not yet run for this branch. This is an original illustrative demonstration, not a cosmetology tutorial or visual acceptance certificate.

Candidate source mapping: 626/2786 (585 words, 30 actions, 11 phrases), 2160 unmapped; People 21/160; Describing Hair t017 21/21; 30 registered study topics, 20 source-complete nonempty topics. J02/J03/J06/J08–J10 partial; device performance, semantic visual review and full corpus runtime gate pending. Next: verify/merge PR24, retarget action PR to main and require both exact-head workflows, then t016 age and physical description. No automatic grading approval or corpus upload.

### Age and physical description — stacked candidate

PR #24 merged to main e95c911b25dbad7e8fbff9a8783d245e5ab0e8df; Android run 48782660692: 164 tests passed, one skipped, debug APK built, 309 analyzer findings; visual run 48782660710 passed. PR25 still requires exact-head build and retargeting to main. This separate branch starts from its head d09f5d2 without changing its CI.

`age_description_meshes.dart` adds 22 source-matched word IDs t016_01 through t016_022: child/teen/adult groups, seated infant, toddler, numbered exact-age examples, adult and older-age examples, contextual height and body-size comparisons, pregnancy example. Geometry varies proportion, posture, silhouette and contextual comparison; exact age signs make these explicitly study-only. Integrated `mesh_object.dart`, `world_registry.dart`, `topic_screen.dart` grading exclusion and shared LRU. `age_description_meshes_test.dart` adds four cases: finite distinct geometry/registry/cache, height and body-size comparisons, grading exclusion and thumbnail painting. Tests not yet executed on this branch. t016_023/t016_024 (subjective appearance), t016_025/t016_027 (disability-related concepts needing respectful contextual scenes), and t016_026 (ambiguous sight entry) remain unmapped; no invented generic substitutes or automatic grading approval. Next: contextually represent remaining grounded concepts, then family relationships. Candidate totals 648/2786 (607 words,30 actions,11 phrases), People 43/160, age topic 22/27, hair 21/21, 31 registered study topics, 20 source-complete nonempty topics, 2138 unmapped. Main source mapping 622/2786. J01–J10 still partial; semantic visual review, physical-device and private corpus runtime gates pending. No private corpus or core changes.

### Family relationships — stacked candidate

PR #25 merged into main 3c11e8be41d18d5ac83d9c4457704ca8038433d3: Android run 48783118664 passed 166 tests (one skipped) and built debug APK; visual run 48783118417 passed; 309 analyzer findings remain. PR26 retargeted to main; its exact-head CI must finish. This separate branch starts from PR26 head 482af84 without replacing any active build.

`family_meshes.dart` authors all 32 actual t018 word IDs (21 on first page, 11 on second), verified against the owner project source with zero missing/extra IDs. Original fictional 3D figurines are connected by explicit parent-to-child, partner and former-partner links; gold target and teal reference bases with different raised markers make relationships contextual. Includes grandparents, parents, siblings, aunt/uncle/cousin, in-laws, niece/nephew, partners, children, single parents, divorce/remarriage, step and half siblings. `mesh_object.dart` integrates study previews and an inspector legend; `world_registry.dart` and `topic_screen.dart` register study access and preserve explicit quiz exclusion. `family_meshes_test.dart` adds six regression cases, including relationship topology, shared versus separate parent checks, finite distinct geometry, cache, grading exclusion and actual widget painting. New tests have not yet run; semantic and device review remains pending. No private corpus, copied artwork or core changes.

Candidate 680/2786 source-mapped (639 words,30 actions,11 phrases), People 75/160, Family 32/32, Describing Hair 21/21, Age 22/27, 32 registered study topics, 21 source-complete nonempty topics; 2106 unmapped. Main source mapping 626/2786. Next: verify/merge PR26, retarget Family PR to main and require both exact-head CI workflows. Continue remaining People topics and contextual age concepts; keep ambiguous sight term unresolved. J01–J10 remain partial; all later phase and final release gates remain outstanding.

### Feelings — stacked candidate

PR #26 merged to main bbfc8d27a41b4e7877a052777ad0f6e6551b88e6; Android run 48783951282: 170 tests passed, one skipped, debug APK built, 311 analyzer findings; visual run 48783951023 passed. PR27 retargeted to main; this branch starts from its head 2db0d8f without superseding its Android verification.

`feeling_meshes.dart` adds all 24 actual t021 word IDs, reconciled against the owner source with zero missing/extra IDs. Fictional contextual busts use independently authored expressions, articulated static poses and props: heat/cold, food before/after eating, soft/hard seating, spoiled food, calm/nervous/worried, sick/well, relief, injury, loneliness, love, sadness, homesickness, excitement, fear, confusion, frustration, anger and surprise. These are illustrative examples, not reliable inference of inner states; remain study-only. Integrated `mesh_object.dart`, `world_registry.dart`, `topic_screen.dart` and shared LRU. `feeling_meshes_test.dart` adds four cases for geometry/registry/cache, meaningful geometry differences, grading exclusion and painting. Tests not yet executed on this branch. Semantic and device visual acceptance pending; no source corpus or core changes.

Candidate totals 704/2786 (663 words,30 actions,11 phrases), 2082 unmapped; People 99/160, Feelings 24/24, Family 32/32, Hair 21/21, Age 22/27, 33 registered study topics, 22 source-complete nonempty topics. Main mapping 648/2786. Remaining People: 12 Daily Routines, 20 Life Events, 24 A Graduation, five age concepts. Next verify/merge PR27, retarget Feelings PR to main and require exact-head CI; then Daily Routines and subsequent topics. J01–J10 remain partial; full corpus runtime, physical device and final release gates outstanding.

### Daily Routines — stacked candidate

PR27 merged to main d6d7aa3af57c4ea046e05fae95697ce6da35198d; Android run 48784736513 passed 176 tests (one skipped), built debug APK, 313 analyzer findings; visual run 48784736640 passed. PR28 retargeted to main. This branch is stacked on PR28 head 5a60e77 to preserve its Android build.

`routine_meshes.dart` implements all 12 actual t019 IDs A–L (nine actions and three phrases), with meaning-specific animated dioramas: waking, rising, showering (symbolically clothed), dressing, breakfast, lunch preparation, walking children to school, bus, commuting, school, office work and market. Integrated cached thumbnails, context action timeline, registry, and explicit study-only exclusion. Four tests in `routine_meshes_test.dart` cover identity, distinct finite sampled poses, phase clamping, grading exclusion and painting. Not yet tested on this head. Candidate 716/2786 (663 words,39 actions,14 phrases), 2070 unmapped; People 111/160, Daily Routines 12/12, 34 registered study topics, 23 source-complete nonempty topics. Main mapping 680/2786. Next: verify/merge PR28, retarget this PR and require exact-head CI; Life Events (20), Graduation (24), five unresolved age concepts. Semantic visual and performance review and private corpus runtime verification remain outstanding. No core or private corpus changes.

### Life Events — stacked candidate

PR28 merged to main 8ee864dc87bf6f962896033c7cba5fd7f4ffb04a; Android run 48785427104 passed 180 tests (one skipped), built debug APK, 327 analyzer findings; visual run 48785426911 passed. PR29 retargeted to main; this branch starts from its repaired head 1cac78f without superseding its CI.

`routine_meshes.dart` adds all 20 actual t020 IDs (11 animated milestones, 9 fictional document examples), reconciled against owner project JSON with zero missing or extra IDs. Contextual native 3D scenes depict birth, starting school, immigration, graduation, learning to drive, unarmed enlistment, employment, citizenship, college, love and marriage. Document models are schematic fictional educational props, not actual credentials. Registry, interactive context-action inspector, cache and explicit study-only eligibility integrated. `life_event_meshes_test.dart` adds four cases for identity, finite distinct poses, phase clamping, grading exclusion and rendering. Tests not yet verified on this head. Candidate totals 736/2786 (672 words,50 actions,14 phrases), 2050 unmapped; People 131/160, Life Events 20/20, Daily Routines 12/12, 35 registered study topics, 24 source-complete nonempty topics. Main mapping 704/2786. Next verify/merge PR29, retarget this PR to main and require exact-head CI; then Graduation (24), five unresolved age concepts. All visual acceptance, physical-device performance and full corpus runtime gates remain outstanding; J01–J10 partial. No core or private corpus changes.

### Graduation — stacked candidate

PR29 merged into main be7a82e2e86b157f59787a222b7e1e76ebd1f056 after exact-head Android run 48786367192 (184 tests passed, one skipped, debug APK built; 341 analyzer findings) and visual run 48786367137 passed. Main mapping 716/2786. PR30's test syntax fixed at 400a55e988718f60d9145c3c4824e732b0ba0ede and retargeted to main; fresh Android run 48791073089 and visual run 48791073491 must finish. This separate branch uses its corrected head without superseding either check.

Added all 24 actual t022 IDs, reconciled against the read-only owner source (16 words and eight actions). Original ceremonial and reception props, gown, cap, graduation class and speakers, audience, photography, caterer, guests, banner, dance floor and DJ; animated contextual greeting, applause, crying, photography, speech, hugging, laughing and dancing. Reused private geometry helpers in routine_meshes.dart and shared LRU, study registry, inspector timeline and grading exclusion. graduation_meshes_test.dart adds four regression cases for exact ID sets, distinct cached finite geometry, sampled phase changes/clamping, grading exclusion and widget painting. Tests not yet executed on this head. Speaker roles and social gestures remain study-only; no semantic visual certification or automatic grading approval.

Candidate totals 760/2786 (688 words,58 actions,14 phrases), 2026 unmapped; People 155/160, Graduation 24/24, 36 registered study topics, 25 source-complete nonempty topics. J01–J10 remain partial. Next verify/merge PR30 then retarget Graduation PR and verify both exact-head workflows; return to four grounded age/appearance concepts and unresolved sight wording, then Housing. Full corpus runtime, visual/manual and device performance gates remain open. No private corpus, book artwork or core logic changes.

### People contextual appearance and accessibility — stacked candidate

PR30 merged into main 1a9918d753ef5908e4d32cdf5330e2eb47869a7d; Android run 48791073089 passed 188 tests, one skipped, built debug APK; 351 analyzer findings. Visual run 48791073491 passed. Main confirmed identical to merge SHA; 736/2786 source-mapped. PR31 retargeted to main, its exact-head Android run 48791601057 had passed analyze/test with APK build still active at inspection; visual run 48791600984 passed. This branch starts at PR31 head 539fe23a89c8b6b3dedab0462eef7d82a4092e7b to avoid restarting its build.

Reconciled five remaining t016 entries against owner's private JSON. Added four original contextual study-only scenes: t016_023 and t016_024 show subjective opinions as a fictional observer's reaction, not ratings or objective face traits; t016_025 depicts a seated wheelchair user and access ramp; t016_027 depicts hearing aid and visual communication examples, not a diagnosis or universal sign. age_description_meshes.dart adds distinct geometry and ageContextNote, mesh_object.dart displays explicit contextual notes in inspector. Existing registry and quiz exclusion use the expanded set. age_description_meshes_test.dart extends exact inventory, geometry, cache, exclusion and paint tests to 26 IDs and adds a contextual-note/ramp test. No new grading approval. t016_026 source text is only "sight", ambiguous in this topic; keep unmapped pending owner clarification. No raw corpus or original book artwork committed. Candidate 764/2786 (692 words,58 actions,14 phrases), 2022 unmapped; People 159/160, age topic 26/27, 36 registered topics, 25 source-complete nonempty topics. J01–J10 partial; all new tests, semantic visual review, full runtime corpus, device performance and final release gates remain pending. Next verify and merge PR31, retarget this branch to main and verify exact-head CI, then proceed Housing. Four previously flagged ambiguities plus t016_026 remain editorial blockers, not license to guess.

### Housing — Places to Live (stacked candidate)

PR31 merged at e419dd3a2eccdb915f6f0ac2a113a804cbe59c88; Android run 48791601057 passed 192 tests, one skipped, built debug APK (363 analyzer findings); visual run 48791600984 passed. Main confirmed identical to merge SHA; 760/2786 source-mapped. PR32 retargeted to main; visual run 48792576823 passed and Android run 48792576721 passed analyze/test with APK still building at initial inspection. This branch starts from PR32 head ef34756c1007ea0013716d1563bd42872893de1d.

Reconciled all 13 actual t023 word IDs against the owner's JSON, zero extra or missing. housing_place_meshes.dart supplies original dioramas of urban, suburban, small town and rural areas; apartment building, detached house, attached townhouses, mobile home, dormitory, shelter, residential care, ranch and crop farm. Context notes distinguish illustrative examples from universal definitions. Integrated mesh_object.dart, world_registry.dart and topic_screen.dart, existing shared geometry cache and explicit study-only eligibility. housing_place_meshes_test.dart adds four regression cases covering exact inventory, distinct finite geometry, cache, relative building scale, notes, grading exclusion and painting. New CI and semantic review pending. No private data, external artwork or core logic changes.

Candidate 777/2786 (705 words,58 actions,14 phrases), 2009 unmapped; Housing 175/322, People 159/160, Places to Live 13/13; 37 registered topics and 26 source-complete nonempty topics. J01–J10 partial. Next: verify and merge PR32, retarget this PR and verify exact-head CI; then Finding a Home (t024) and Apartments (t025). All semantic artwork, runtime corpus, physical-device and release gates remain pending; the five known ambiguous source IDs remain unmapped.

### Housing — Finding a Home (stacked candidate)

PR32 merged into main 50114603199e8107ffe5975e8ba0d843dbf067b6, verified identical to main; Android run 48792576721 passed 193 tests, one skipped, debug APK built; visual run 48792576823 passed (365 analyzer findings). Main source mapping 764/2786. PR33 original head failed analysis solely on unused palette constant; removed it at 34874de17279d66343ad6ebfb4742f82721cd798. This batch starts from that corrected head without superseding its build.

All nine actual t024 IDs reconciled against owner's JSON: eight actions and one phrase. Original contextual motion scenes show apartment search, manager conversation, agreement signing, unpacking, rent payment, home offer, loan, arranging furniture and mortgage payment. routine_meshes.dart adds nine meaning-specific demonstrations; mesh_object.dart, world_registry.dart and topic_screen.dart integrate shared cache, study inspector timeline and explicit grading exclusion. finding_home_meshes_test.dart adds four regression cases covering exact inventory, distinct finite cached geometry, action motion and clamping, grading exclusion and painting. No private corpus or core changes. New tests and semantic visual review not yet verified.

Candidate 786/2786 (705 words,66 actions,15 phrases), 2000 unmapped; Housing 184/322, People 159/160, Finding a Home 9/9, 38 registered study topics, 27 source-complete nonempty topics. J01–J10 remain partial. Next verify/merge PR33, retarget this batch to main, verify exact-head checks; continue Apartments t025. Five ambiguous IDs remain unresolved; full corpus runtime, physical-device and artwork acceptance remain open.

### Housing — Apartments

PR34 merged at a0349e2251e454e8f358f654b83955665d978df8; confirmed main identical at branch creation. Exact-head Android run 48794774910 and visual run 48794774898 both succeeded. Merged source mapping 786/2786.

Added 35 actual t025 word IDs, reconciled against the owner's JSON, excluding absent t025_08. housing_place_meshes.dart provides four highlighted floor models, roof garden, playground, fire escape, security system and gate, attendants and manager, vacancy sign, locker, parking space, pool, balcony, courtyard, AC, bin, alley, neighbors, fire exit, trash chute, detector, stairway, door hardware, landlord/tenant, elevator, stairs and mailboxes. Original geometry, shared cache, explicit role/floor context notes, study registry and grading exclusion integrated in mesh_object.dart, world_registry.dart and topic_screen.dart. apartment_meshes_test.dart adds four regression cases: exact inventory and distinct finite cached geometry, floor ordering/context, grading exclusion and rendering. New head CI not yet verified; models are study-only pending semantic review.

Candidate 821/2786 (740 words,66 actions,15 phrases), 1965 unmapped; Housing 219/322, Apartments 35/35, 39 registered study topics, 28 source-complete nonempty topics. Main remains 786/2786 until this batch is verified and merged. J01–J10 partial; private full-corpus runtime, semantic/artwork acceptance, device performance and release gates remain outstanding. Five known ambiguous IDs remain blocked. Next: verify exact-head Apartments CI, merge only when green; reconcile remaining Housing topics against actual registry and source before authoring the next batch. No corpus, unlicensed assets or core changes.

### Housing — Garden actions (stacked candidate)

PR35 original head a5ee45664df3cfb25ac555a9bf8c8f9236e6b55d passed visual run 48811134913 and analysis in Android run 48811134915; regression failed at t025_124 (trash chute, 19 faces versus >20). Added meaningful hopper side walls and hinge at 7119c35707a2ab571f7c8b80c9c553fab778344f, preserving the test. This branch starts from corrected PR35 without superseding its new CI. Main verified identical to a0349e2251e454e8f358f654b83955665d978df8 at inspection (786 mappings).

Reconciled all six missing garden action IDs t027_0A–t027_0F against owner JSON. garden_meshes.dart adds contextual articulated tool/hand motions and scene changes: lifting weed and roots, watering plants, moving mower and changing grass height, lowering sapling root ball, opening/closing hedge shears and trimming foliage, gathering leaves with rake. Expanded gardenMeshIds to all 27 corpus IDs. mesh_object.dart connects action timeline; topic_screen.dart explicitly excludes garden actions from automatic grading. Existing registry uses expanded set. garden_meshes_test.dart preserves original object inventory test and adds action inventory, phase/clamp, geometry and study-only regression cases; renders all 27 previews. New exact-head CI and semantic/device review pending.

Candidate 827/2786 (740 words,72 actions,15 phrases), 1959 unmapped; Housing 225/322, Garden 27/27, 39 registered study topics and 29 source-complete nonempty topics. J01–J10 partial. Source inspection identified gaps in kitchen, dining, living room, bathroom, bedroom, children's bedroom, housework, and repairs; t031_017 and t031_018 require editorial clarification due unclear source words. Reconcile each against all actual model implementations before claiming counts. Next verify PR35 and retarget this branch after upstream merge; then remaining kitchen and dining. No raw private corpus/core logic changes. Semantic, private runtime corpus and physical-device gates remain pending.

### Housing — Kitchen and Dining supplemental study models

PR35 corrected head 7119c35707a2ab571f7c8b80c9c553fab778344f passed visual run 48812285778 and 205 tests (one skipped), but Android run 48812285545 failed downloading Kotlin dependencies (Maven HTTP 429). Requested failed-job rerun on the same revision; no SDK or CI relaxation. PR36 head b40f0cb6f4aa2a9d64d750da7ce521753f86b3fd passed Android run 48812679416 (207 tests, one skipped, APK built, 431 analyzer findings) and visual run 48812679439. This batch starts from PR36 without replacing either branch's checks. Main merge a0349e2251e454e8f358f654b83955665d978df8 was last verified with 786 mappings.

Reconciled two missing Kitchen word IDs (t028_05 and t028_021) and eleven Dining Area word IDs (t029_03,05,06,010,011,012,013,018,019,023,027) against actual owner inventory and existing kitchen/dining world definitions. room_extra_meshes.dart adds original disposal cutaway, broiler, platter, light fixture, serving dish, tray, teapot, sugar bowl, creamer, tablecloth, napkin, spoon and coffee cup. These are standalone study models; existing interactive rooms remain intact, and these objects are not yet placed inside those shared scenes. Integrated mesh_object.dart, world_registry.dart and topic_screen.dart with shared cache and explicit study-only grading exclusion. room_extra_meshes_test.dart adds four tests for exact inventory, distinct finite geometry/cache, compatibility with existing worlds, grading exclusion and thumbnail painting. New tests not yet executed on this head.

Candidate 840/2786 (753 words,72 actions,15 phrases), 1946 unmapped; Housing 238/322, Kitchen 26/26, Dining 27/27, 39 registered topics and 31 source-complete nonempty topics. J01–J10 partial. Next: verify PR35 rerun, merge and retarget PR36, verify its checks, then this PR. Next content: living room, bathroom and bedroom; t031_017 and t031_018 require source clarification. No raw corpus, core or SDK changes. Semantic review, full private runtime corpus, device and final release gates outstanding.

### Housing — Living Room, Bathroom and Bedroom supplemental models

PR37 merged at 54013006775de22842d60ea32b0bfc7706f794d7 after successful exact-head Android and visual workflows. Main mapping 840/2786. Reconciled 19 missing source IDs: eight living room, four bathroom and seven bedroom. Original geometry added to existing supplemental study registry, cached renderer and grading exclusion. Living room and bedroom reach 25/25 and 26/26 respectively; bathroom 23/25, with t031_017 and t031_018 still blocked by corrupt source labels. Candidate 859/2786; Housing 257/322; 1927 unmapped. These standalone models do not imply new shared-room scene targets. Tests extended across all five rooms, pending exact-head CI. No corpus or book images uploaded. Next children's bedroom, housework and repairs. Semantic review and device acceptance remain outstanding.

### Housing — Children's Bedroom (stacked candidate)

This branch starts from PR38 exact head 215bdcc29a36db3a04ab5a53cbb8bdf2c504c6a3, preserving its CI. All 24 actual t033 word IDs reconciled against owner JSON. Added 24 original standalone 3D study models, including bunk bed, quilt, night light, mobile, wallpaper, crib, isolated bumper liner (not a sleep recommendation), dresser, monitor, toys, smoke detector, changing table, diaper pail, dollhouse, blocks, ball, books, doll, cradle, crayons, puzzle, plush animals and chest. Shared cache and study-only grading exclusion inherited; registry and tests expanded. Candidate 883/2786 (1903 remaining); Housing 281/322; Children's Bedroom 24/24. Main 840/2786 until PR38 and this PR pass exact-head CI and merge in order. No shared scene added. All semantic and device validation outstanding. Next Housework and Repairs. No private dataset or book art committed.

### Housing — Housework action studies (stacked candidate)

Built on PR39 corrected head 302e85d62275f8159d430ee0033f9a2c76b796dc. Reconciled all 12 t034 action IDs from owner inventory, with separate interactive original 3D scenes: dust furniture, recycle newspapers, clean oven, wash windows, sweep floor, empty wastebasket, make bed, put toys away, vacuum carpet, mop floor, polish furniture and scrub floor. Context action dispatcher, cached still models, topic registry and explicit study-only grading exclusion added. Tests cover exact inventory, distinct and finite geometry, phase clamping, grading exclusion and preview/action painting. Candidate 895/2786, Housing 293/322, Housework 12/12; 1891 unmapped. PR38/39 exact-head CI and upstream merges still needed. No source scans or private corpus uploaded. Device/semantic review outstanding. Next repairs (27 entries) and two damaged bathroom labels.

### Housing — Household Problems and Repairs (stacked candidate)

Built on PR40 head 2d1ee4309d20fcc64d2cf15501b7123f83267ee2. All 27 t036 IDs reconciled against source inventory: 12 fault phrases, 15 objects, occupations and pests. Original contextual geometry and fault animations for heaters, power, roof, wall, window, lock, steps, furnace, faucet, sink, toilet and pipes; separate tradespeople, meters, insects and rodents. Scenes are vocabulary examples, not instructions for unsafe repairs. Registry, shared cache, action dispatcher and study-only grading exclusion integrated; four regression tests added. Candidate 922/2786 (1864 remaining), Housing 320/322, Repairs 27/27. Two corrupt bathroom labels remain blocked pending source correction. Exact-head CI and upstream merges required. Semantic review, full private corpus and device gates outstanding. No source scans or private corpus committed.

### Food — Fast Food original model collection (stacked candidate)

Based on PR41 head d9d727c847279ed2e057b2a7c6ddb330d29053e1; PR39 and PR40 passed both exact-head workflows and merged, PR41 also passed both checks and has been retargeted to main. All 26 t046 IDs reconciled with owner's private JSON. meal_meshes.dart contains original layered food, drinks, condiments and contextual restaurant furniture models; shared cache, study registry and explicit grading exclusion. Three tests for exact inventory, finite distinct geometry, grading exclusion and widget painting. Candidate 948/2786, 1838 unmapped; Fast Food 26/26. Require exact-head CI and upstream merge. No raw corpus, source images, or dependencies added; semantic/device review and shared scene placement outstanding. Next coffee shop menu and restaurant; market, weights and food preparation need native 3D reconciliation.

### Food — Coffee Shop Menu (stacked candidate)

Based on PR42 head 674bd233ebd8760c31f0b3df0c64b114b20245f3. Added 23 original t047 models reconciled to owner's inventory, excluding t047_017 (source reads “tried fish”, probable OCR issue). Original breakfast dishes, lunch/dinner plates, desserts and beverages. Context notes explain changing daily soup and indistinguishable regular/decaf coffee; all examples remain study-only. Registry, shared cache and existing test coverage extended to 49 meal models, exact-head CI pending. Candidate 971/2786 (1815 remaining), coffee menu 23/24. Main 922/2786 verified after PR41 merged. No raw corpus, source artwork, or new dependency. Next Restaurant, Market, measurement and preparation; semantic/device review and unresolved source corrections remain open.

### Food — Restaurant (stacked candidate)

Based on PR43 head 81d36e299b8908ca30454cd8683b92bd922af463. Reconciled all 37 t048 IDs (28 words and nine actions) with owner inventory; original restaurant figures, contextual dining and kitchen scenes, tableware and animated service actions. Integrated shared cache, study-only exclusion, inspector notes and action dispatcher. Four targeted tests for exact inventory, distinct finite geometry, clamped animated phases, grade exclusion and painting. Candidate 1008/2786 (1778 unmapped), Restaurant 37/37. Main 922/2786 at branch creation. Require exact-head CI and upstream merges. Semantic review, device validation, source extraction corrections and shared-room placement remain pending. No source scans or private dataset committed.

### Food — The Market (stacked candidate)

Based on PR44 head dbb336d1e5da857fe27ab56fbbfae38a9b991b55. PR42 and PR43 passed exact-head Android and visual workflows and merged. PR44 also passed both and retargeted to main. Added 39 original source-reconciled t041 study models: store departments, retail products, carts, checkstand and service roles. Shared cache, registry, contextual notes and study-only exclusion integrated; three targeted regression tests. Candidate 1047/2786 (1739 unmapped); Market 39/39. Require exact-head CI and upstream merge. Semantic/device review and source corrections remain outstanding. No raw corpus or source art committed. Next weights/measures and preparation.

### Food — Weights and Measures and Food Preparation (stacked candidate)

Based on PR45 head 0d14204d1b45a746e155fdf8deaad757d7b8fc81. All 14 t043 and 12 t044 entries reconciled against owner inventory. Original measuring vessels, ingredients, scale and clock examples plus twelve animated contextual actions. Notes distinguish weight from volume, US measures and illustrative quantities; the incomplete pouring phrase uses a pan as contextual example. Shared cache, action controls, registry and explicit study-only exclusion integrated, with four regression tests. Candidate 1073/2786 (1713 remaining). Weights and Measures 14/14, Food Preparation 12/12. Main 1008/2786 at branch creation. Exact-head CI, upstream merge and semantic/device validation required; no private corpus uploaded. Next clothing.

### Clothing I and II (stacked candidate)

Based on PR46 head efbf5ce8d0bcacc6332969935528f538e435cba9. Owner now targets 50% authored mapping for first version (1393/2786), with eventual 100% unchanged. Added 55 original garment and accessory models, source-reconciled exact IDs: Clothing I 28/28, Clothing II 27/27. Tailoring, sleeve, collar, hem, pocket, seam and fabric distinctions, original geometry, registry, shared cache, inspector notes, grading exclusion and three targeted tests. Candidate 1128/2786; 265 more to first-version mapping target, 1658 to full coverage. PR45 passed both CI workflows and merged. PR46 exact-head checks and upstream merge still required; semantic/device review outstanding. No raw source corpus or source artwork committed.

### Clothing III and Shoes/Accessories (stacked candidate)

Owner asks to reach 100% mapping; maintain 50% intermediate release checkpoint without substituting fake coverage. Added 27 Clothing III and 38 source-reconciled Shoes/Accessories models (unoccupied garments, footwear with highlighted components, bags, jewelry, accessories and clerk diorama). Two source errors t052_140 “dow tie” and t052_141 “pelt buckle” are explicitly excluded until source correction. Existing clothing registry, shared cache, study-only exclusion, notes and three targeted tests extended. Candidate 1193/2786; 200 to 50%, 1593 to full. Require exact-head CI and upstream merge. Semantic/device review outstanding. No raw corpus or source artwork committed.

### Clothing — Descriptions and Sewing/Alterations (candidate)

PR48 passed exact-head Android and visual workflows and merged. Added 42 clothing-description and 23 sewing/alteration source-reconciled study models. Relative size comparisons use a common scene; materials use example swatches with fiber-identification caveats; garment components use gold highlighting. Three targeted tests extended to 185 clothing models. Explicitly exclude damaged source strings t053_131, t053_133 and t055_05. Candidate 1258/2786; 1528 remaining. Main 1193/2786. No raw corpus/source artwork committed. Exact-head CI, semantic/device review and source corrections pending. Next laundry actions and health.

### Clothing — Laundry (candidate)

PR49 passed both exact-head workflows and merged, giving 1258/2786 on main. All 28 t054 source IDs mapped with original contextual laundry models and eight distinct animated actions. Registry, shared geometry cache, study-only exclusion, contextual notes and four regression tests integrated. Candidate 1286/2786; 1500 remaining; Clothing unit 213/218 (five damaged source labels remain). Exact-head CI and semantic/device review required. Next Human Body and Personal Hygiene.

### Health — Human Body (candidate)

PR50 merged at 5ca12c6a1623f8f80ce76029f38e767a1c4067f3. Added all 53 t056 body vocabulary IDs from owner source inventory. Simplified original 3D region-highlight figures, isolated head/hand/foot and mouth studies, organ models, tissue and skeletal geometry. Neutral non-explicit anatomical examples; contextual notes distinguish educational from clinical use. Shared registry/cache, study-only exclusion and three targeted regression tests. Candidate 1339/2786, 1447 remaining. Main 1286/2786. Exact-head CI, anatomical accuracy review and real-device validation outstanding. Next hygiene and symptoms.

### Health — Personal Hygiene (stacked candidate)

Based on PR51 head 95f633967992cfda2a1164bad55e3afa63087131. All 40 t057 source inventory entries, 37 original objects and three animated contextual actions. Hygiene tools, package illustrations, makeup, dental and hair vocabulary. Registry, cache, action controls, study-only grading exclusion and four targeted regression tests integrated. Candidate 1379/2786; 1407 unmapped, 14 short of 50% milestone. Require exact-head CI and upstream merge. Semantic/device review remains outstanding; no source artwork or private corpus committed.

### Health — Symptoms and Injuries (stacked candidate)

Based on PR52 head 2e72f1cb7463a89f44ccbe7799572e6fc4dbcbf8. All 21 t058 source IDs represented by original non-graphic 3D vocabulary examples: 16 symptom/injury illustrations and five animated actions. Added contextual non-diagnostic notes, shared geometry cache, registry, action controls and study-only grading exclusion. Four targeted tests. Candidate 1400/2786 (1386 remaining); exceeds 50% intermediate milestone by seven. Exact-head CI, upstream merges and semantic/device validation pending. Next illnesses and health care.

### Health — Illnesses and Medical Conditions (stacked candidate)

All 15 source-matched t059 entries represented by original schematic models and contextual device/organ examples. No diagnostic inference, fabricated measurements, or graphic pathology. Explicit study-only grading exclusion and contextual notes; registry/cache and three targeted regression tests. Candidate 1415/2786 (1371 remaining). Require exact-head CI, upstream merges, medical semantic and device review. Next Health Care.

### Health — Healthcare (candidate)

PR53 and PR54 passed both exact-head workflows and merged. All 40 t060 source inventory entries implemented: 34 objects/contextual scenes and six animated actions. Original assistive devices, pharmacy, medication forms, care roles, and non-instructional treatment context. Registry/cache, study-only exclusion, notes and four regression tests. Candidate 1455/2786 (1331 remaining); main 1415/2786. Exact-head CI and semantic/device validation pending. Next medical emergencies.

### Health — Emergency, First Aid, Clinics and Exams (stacked candidate)

56 source-reconciled entries across t061–t064 (11 emergency, 18 first aid, 18 clinic, 9 exams). Original equipment/context scenes and 20 animated contextual cues; no dangerous procedural sequences, dosing, diagnostic claims or graphic imagery. Explicit study-only exclusion, notes, registry/cache and four regression tests. Candidate 1511/2786; 22 short of 55%. Exact-head CI, upstream merge and medical semantic/device review remain required. CPR acronym and incomplete source phrases are represented by their unambiguous contextual concepts; source transcription cleanup remains pending.

### Health — Hospital (stacked candidate; 55% milestone)

32 of 33 t065 source entries implemented: original beds, monitors, hospital supplies, clinical role context and other equipment. Source t065_126 is corrupted (“emergency medical te77- 37 (EMT”) and explicitly excluded pending correction. Registry/cache, study-only exclusion, notes and three regression tests. Candidate 1543/2786 (55.38%; 1243 remaining), exceeds 55% requested milestone. Main 1455/2786 after PR55 merge. PR56 and hospital exact-head CI and semantic/device review remain required. No private corpus committed.

### Community — City Streets, Intersection and Mall (candidate)

PR56 and PR57 passed exact-head Android and visual checks and merged. Added 81 original context/object models across t066–t068 (29, 30, 22 respectively). Excluded t067_122 (“copy”, ambiguous in street context). Distinct urban architecture, storefront inventory, signs and road infrastructure, registry/cache, study-only exclusion and three tests. Candidate 1624/2786; main 1543/2786. 187 to 65% (1811). Exact-head CI and semantic/device review pending.

### Community — Mail, Bank and Library (stacked candidate)

51 source IDs across t070–t072 (15/14/22). Original envelopes, address/mark highlights, parcels, bank equipment, six action scenes, library media, books and desks. Synthetic details only, no personal information. Registry/cache, study-only exclusion and four tests. Candidate 1675/2786; 136 remaining to 65%. Exact-head CI and semantic/device review pending.

### Transportation — Transit, motion, cars/trucks and traffic signs (stacked candidate)

63 original t077–t080 mappings (23/11/17/12); all eleven motion examples animate. Ambiguous source t080_012 “20 parking” excluded. Registry/cache, study-only exclusion, contextual notes and tests. Candidate 1738/2786; 73 to 65%. Exact-head CI, upstream merges and semantic/device review pending.

### Car parts and Childcare (stacked candidate; 65% milestone)

Added 44 source-matched t081 car parts/maintenance concepts and 29 t069 childcare concepts including eight animated actions. Original component highlights, gauges, equipment, accessories, non-explicit caregiver scenes; no procedural treatment or repair advice. Registry/cache, study-only exclusion and four regression tests. Candidate 1811/2786 (65.0036%, 975 remaining); requested 65% implementation milestone reached. Exact-head CI, upstream merges, source and semantic/device review remain required.

### Office and Computers (candidate)

PR59–61 passed both exact-head CI workflows and merged; main 1811/2786. Added 50 office and 22 computer source IDs, six animated office actions, original geometry, shared cache and study-only exclusion. Candidate 1883/2786; 207 to 75%. Exact-head CI and semantic/device review required.

### Tools and Building Supplies (candidate)

51 original t114 models, registry and rendering tests. Candidate 1934/2786. Exact-head CI, upstream merges and semantic/device review required.

### Mathematics, Science and Universe (candidate)

70 original source inventory mappings (28/16/26), including 3D geometric shapes, highlighted mathematical relationships, lab apparatus and schematic astronomy. Candidate 2004/2786; 86 to 75%. Exact-head CI, upstream merges, scientific/semantic and device review required.

### Trees, Plants and Flowers (candidate)

36 original source-matched botanical models (16/20), including highlighted plant structures, tree forms and flower structures. Candidate 2040/2786. Species identification and semantic/device review required; CI and upstream merges pending.

### Airport, Plane Trip, Music and Types of Schools (candidate; 75% milestone)

51 original source IDs (18/10/14/9), including ten travel animations, instruments and contextual school examples. Candidate 2091/2786 (75.05%; 695 remaining). Exact-head CI and upstream merges, semantic/device review pending.

### Geography, Energy, Hotels and Factories (candidate)

69 original source-reconciled terrain, environment and workplace models. Candidate 2160/2786. Exact-head CI and semantic/device review required.

### Farming and Construction (candidate)

39 source-matched original field-work vocabulary models (19/20), including four animated farming contexts. Candidate 2199/2786. CI and semantic/device validation outstanding.

### Park, Outdoor Recreation, Beach and Sports Equipment (candidate)

81 source-matched original models, including three park action animations. Candidate 2280/2786. CI, semantic and device review required.

### Hobbies, Games, Electronics and Photography (candidate)

63 original source-matched models (32 hobbies, 31 electronics), six media actions. Corrupted source label t125_09 excluded. Candidate 2343/2786, 26 to 85%. CI and semantic/device review pending.

### English Composition, School Subjects and A Party (candidate; 85% milestone)

33 source-matched original models (10 composition, 11 school subjects, 12 party), including 15 actions. Candidate 2376/2786 (85.28%; 410 remaining). Exact-head CI and upstream merge required; semantic and real-device review outstanding.

### Animal collections (candidate)

105 original animal models across t099–t102. t101_014 “guinea” is incomplete and excluded pending source reconciliation. Candidate 2481/2786, pending exact-head CI and species/semantic/device review.

### Occupations, Job Skills, Job Search and Safety (candidate)

103 original contextual job and workplace models. Candidate 2584/2786. Exact-head CI and semantic/device review required.

### Legal, public safety, natural disasters, civics and continents (candidate)

67 original non-graphic source-matched study models, including contextual action scenes. Candidate 2651/2786; CI, semantic and device validation required.

### Places to go and Sports (candidate)

82 source-matched models, including eleven animated sport verbs. Candidate 2733/2786; CI and semantic/device validation required.

### Entertainment and Holidays (candidate)

34 original source-matched models, incomplete t127_01 “New” excluded pending source review. Candidate 2767/2786 based on preceding checkpoint. Every nonempty topic now has a registry. Exact missing-ID audit, corrupted label reconciliation, CI and semantic/device validation remain required.

### Source reconciliation and full mapping candidate

Added 19 previously documented gaps, preserving all original stable IDs. Fourteen contextually grounded extraction repairs are applied only when the exact damaged source value matches. Five IDs remain provisional (literal surname example; incomplete between phrase; sight; two ambiguous bathroom labels). They have explicit study models and source-review notes, not automatically approved graded assets. Cumulative candidate checkpoint 2786/2786 registered study mappings, 2767 previously mapped plus 19. Do not treat the checkpoint as an executed full-corpus test: private JSON raw bytes cannot be materialized in this environment; run the new owner-side `flutter test quality_tests/full_mapping_acceptance_test.dart` against the authorized local dataset. Original full acceptance test, source review, visual grading and device review remain separate gates. Two reference topics t086/t093 have no extracted entries. CI and upstream merges still required. No private corpus or book artwork committed.
