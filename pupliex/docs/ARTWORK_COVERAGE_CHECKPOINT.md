# Phase 1 — artwork coverage checkpoint (J01–J10)

Source inventory: owner's local authorized JSON, 12 units, 128 topics, 2,786 unique vocabulary IDs (2,508 word, 243 action, 35 phrase). Two empty reference topics require separate original gallery content. Neither the JSON nor legacy artwork is included here.

Method: compare actual corpus IDs against quoted vocabulary IDs in authored world and collection source, **excluding comments**. Source references are a preliminary coverage inventory, not proof that all faces render or that the artwork is semantically accurate. The explicit local corpus gate in quality_tests/full_corpus_acceptance_test.dart checks actual model availability. Keep study rendering separate from visual-grading eligibility.

## Unit-level source mapping after Time, Calendar and Measurement additions

| Unit | Entries | Source-mapped IDs | Unmapped IDs |
|---|---:|---:|---:|
| Everyday Language | 281 | 226 | 55 |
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
| Total | 2786 | 553 | 2233 |

Previous source inventory: 490 quoted code IDs (comments excluded). This batch adds 21 Time, 31 Calendar and 11 Measurement entries. All 63 use known IDs from the supplied vocabulary. Calendar and clock values are illustrative, not current-time data. Study models with explanatory labels remain excluded from visual grading.

17 nonempty topics have complete source mappings: Classroom, School, Studying, Everyday Conversation, Telephone, Colors, Numbers and Measurements, Time, Calendar, Money, House, Cleaning Supplies, Fruit, Vegetables, Meat and Poultry, Deli and Seafood, Containers and Packaged Foods. 26 study topics registered. Source mapping counts: 521/2508 words, 21/243 actions, 11/35 phrases. Source mapping is not visual certification. The weather extraction t007_04, incomplete preposition t010_010 and utensil extraction t045_03 require editorial review; do not infer missing source text. The two empty reference topics t086 and t093 still require gallery work.

## Acceptance checklist

- J01: corrected source-ID inventory reconciled; repeat on every change; runtime corpus test still required.
- J02/J06: partial; 553/2786 source IDs referenced; 26 registered study topics.
- J03/J04: 21 of 243 action entries and 11 of 35 phrase entries mapped. 24 new contextual demonstrations have sampled pose animation; semantic accuracy pending.
- J05: source ambiguities need authorized editorial review; preserve immutable IDs and stored progress.
- J07: full interactive world coverage outstanding. School models are individual contextual dioramas, not a shared navigable campus.
- J08: geometry and render tests for new collections added; semantic visual review pending.
- J09: shared LRU cache implemented across all 15 collection sources, capped at 128 entries and 90,000 faces. Active references survive eviction. Unit tests added; device profiling and scene/animation budgets remain outstanding.
- J10: new collections routed through the existing study registry; no changes to core grading or eligibility rules.

Next batch: Personal Information (20), Describing Things (23), Shopping (10), and unresolved Weather (1) and Prepositions (1). Finish the 55 remaining Everyday Language entries before completing other units. Do not invent generic objects for unsupported text. Do not count source comments, test fixtures, references or auto-approval as verified learning assets.

Previous revision c3af689: 146 tests passed, one skipped; 12 golden comparisons passed; debug APK built (Android run 48760870613, visual run 48760870690). 296 analyzer findings remain. School and Telephone revision ed69d27 passed analysis, regression tests and 12 golden comparisons; its APK build was cancelled when the subsequent revision superseded it. Classroom revision f5d88a3 passed all 12 golden comparisons, but one outdated crop regression expected the new student study mesh to be missing. The assertion has been updated to test both real study geometry and an unsupported ID, without relaxing grading eligibility. New revision requires fresh CI. No core learning logic or storage schema changes.
