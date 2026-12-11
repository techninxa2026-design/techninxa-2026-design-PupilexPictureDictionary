# Phase 1 — artwork coverage checkpoint (J01–J10)

Source inventory: owner's local authorized JSON, 12 units, 128 topics, 2,786 unique vocabulary IDs (2,508 word, 243 action, 35 phrase). Two empty reference topics require separate original gallery content. Neither the JSON nor legacy artwork is included here.

Method: compare actual corpus IDs against quoted vocabulary IDs in authored world and collection source, **excluding comments**. Source references are a preliminary coverage inventory, not proof that all faces render or that the artwork is semantically accurate. The explicit local corpus gate in quality_tests/full_corpus_acceptance_test.dart checks actual model availability. Keep study rendering separate from visual-grading eligibility.

## Unit-level source mapping after Classroom, Studying and Conversation additions

| Unit | Entries | Source-mapped IDs | Unmapped IDs |
|---|---:|---:|---:|
| Everyday Language | 281 | 163 | 118 |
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
| Total | 2786 | 490 | 2296 |

Previous source inventory: 449 quoted code IDs (comments excluded). This batch adds 23 classroom supplements, 11 Studying models and seven Everyday Conversation models. Every new ID matches the owner's actual corpus. The original classroom scene and hotspots remain available, with a collection toggle and automatic supplemental routing. Contextual actions stay study-only pending semantic visual review.

14 nonempty topics have complete source mappings: Classroom, School, Studying, Everyday Conversation, Telephone, Colors, Money, House, Cleaning Supplies, Fruit, Vegetables, Meat and Poultry, Deli and Seafood, Containers and Packaged Foods. 24 study topics registered. Source mapping counts: 458/2508 words, 21/243 actions, 11/35 phrases. No unknown IDs. The weather extraction t007_04 and utensil extraction t045_03 still require editorial review. The two empty reference topics t086 and t093 still require gallery work.

## Acceptance checklist

- J01: corrected source-ID inventory reconciled; repeat on every change; runtime corpus test still required.
- J02/J06: partial; 490/2786 source IDs referenced; 24 registered study topics.
- J03/J04: 21 of 243 action entries and 11 of 35 phrase entries mapped. 24 new contextual demonstrations have sampled pose animation; semantic accuracy pending.
- J05: source ambiguities need authorized editorial review; preserve immutable IDs and stored progress.
- J07: full interactive world coverage outstanding. School models are individual contextual dioramas, not a shared navigable campus.
- J08: geometry and render tests for new collections added; semantic visual review pending.
- J09: device profiling and memory budgets outstanding.
- J10: new collections routed through the existing study registry; no changes to core grading or eligibility rules.

Next batch: Personal Information (20), Describing Things (23), remaining Prepositions (1), Numbers and Measurements (11), Time (21), Calendar (31), Shopping (10), and unresolved Weather (1). Finish all 118 remaining Everyday Language entries before completing other units. Do not invent generic objects for unsupported text. Do not count source comments, test fixtures, references or auto-approval as verified learning assets.

Previous revision c3af689: 146 tests passed, one skipped; 12 golden comparisons passed; debug APK built (Android run 48760870613, visual run 48760870690). 296 analyzer findings remain. School and Telephone revision ed69d27 passed analysis, regression tests and 12 golden comparisons; its APK build was cancelled when the subsequent revision superseded it. New revision requires fresh CI. No core learning logic or storage schema changes.
