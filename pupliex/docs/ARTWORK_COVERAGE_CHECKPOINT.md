# Phase 1 — artwork coverage checkpoint (J01–J10)

Source inventory: owner's local authorized JSON, 12 units, 128 topics, 2,786 unique vocabulary IDs (2,508 word, 243 action, 35 phrase). Two empty reference topics require separate original gallery content. Neither the JSON nor legacy artwork is included here.

Method: compare actual corpus IDs against quoted vocabulary IDs in authored world and collection source, **excluding comments**. Source references are a preliminary coverage inventory, not proof that all faces render or that the artwork is semantically accurate. The explicit local corpus gate in quality_tests/full_corpus_acceptance_test.dart checks actual model availability. Keep study rendering separate from visual-grading eligibility.

## Unit-level source mapping after School and Telephone additions

| Unit | Entries | Source-mapped IDs | Unmapped IDs |
|---|---:|---:|---:|
| Everyday Language | 281 | 122 | 159 |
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
| Total | 2786 | 449 | 2337 |

Previous source inventory was reported as 418. Corrected to 417 after excluding the unsupported t045_03 reference in a source comment. This batch adds 16 School and 16 Telephone IDs, all matched to the supplied vocabulary. No unknown ID references in the corrected inventory. The weather extraction t007_04 and utensil extraction t045_03 remain deliberately unmapped. Telephone entry t006_01 has duplicated text in the source; its phone meaning is recognizable, but the text itself is unchanged and requires editorial review.

11 nonempty topics have complete source mappings (School, Telephone, Colors, Money, House, Cleaning Supplies, Fruit, Vegetables, Meat and Poultry, Deli and Seafood, Containers and Packaged Foods). These are not yet 11 visually certified topics. 22 study topics are registered. No original action entries mapped at this checkpoint; 11 phrase entries have source mappings. The two empty reference topics t086 and t093 still require separate gallery work.

## Acceptance checklist

- J01: corrected source-ID inventory reconciled; repeat on every change; runtime corpus test still required.
- J02/J06: partial; 449/2786 source IDs referenced; 22 registered study topics.
- J03/J04: action and phrase geometry not complete.
- J05: source ambiguities need authorized editorial review; preserve immutable IDs and stored progress.
- J07: full interactive world coverage outstanding. School models are individual contextual dioramas, not a shared navigable campus.
- J08: geometry and render tests for new collections added; semantic visual review pending.
- J09: device profiling and memory budgets outstanding.
- J10: new collections routed through the existing study registry; no changes to core grading or eligibility rules.

Next batch: complete missing classroom objects and actions using actual meanings, then Studying and Everyday Conversation, followed by descriptive contrasts, measurement/time/calendar and shopping. Do not invent generic objects for unsupported text. Do not count source comments, test fixtures, references or auto-approval as verified learning assets.

Previous revision c3af689: 146 tests passed, one skipped; 12 golden comparisons passed; debug APK built (Android run 48760870613, visual run 48760870690). 296 analyzer findings remain. New revision requires fresh CI. No core learning logic or storage schema changes.
