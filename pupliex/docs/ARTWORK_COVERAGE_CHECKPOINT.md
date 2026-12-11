# Phase 1 — artwork coverage checkpoint (J01–J10)

Source inventory: owner's local authorized JSON, 12 units, 128 topics, 2,786 unique vocabulary IDs (2,508 word, 243 action, 35 phrase). Two empty reference topics require separate original gallery content. Neither the JSON nor legacy artwork is included here.

Method: compare actual corpus IDs with unique ID references in authored world and collection source. Source references are a preliminary coverage inventory, not proof that all faces render or that the artwork is semantically accurate. The explicit local corpus gate in quality_tests/full_corpus_acceptance_test.dart checks actual model availability. Keep study rendering separate from visual-grading eligibility.

## Unit-level source mapping after Weather and Money additions

| Unit | Entries | Source-mapped IDs | Unmapped IDs |
|---|---:|---:|---:|
| Everyday Language | 281 | 90 | 191 |
| People | 160 | 0 | 160 |
| Housing | 322 | 162 | 160 |
| Food | 318 | 166 | 152 |
| Clothing | 218 | 0 | 218 |
| Health | 258 | 0 | 258 |
| Community | 210 | 0 | 210 |
| Transportation | 136 | 0 | 136 |
| Areas of Study | 169 | 0 | 169 |
| Plants and Animals | 142 | 0 | 142 |
| Work | 298 | 0 | 298 |
| Recreation | 274 | 0 | 274 |
| Total | 2786 | 418 | 2368 |

Previous source inventory: 393 IDs. New: 20 Weather IDs and five Money IDs. The weather extraction t007_04 is ambiguous and remains unmapped, not silently relabelled. Every Money entry has a source mapping; individual visual approval still pending. No original action entries mapped at this checkpoint. Nine previously fully mapped nonempty topics plus Money = ten source-complete topics, not ten certified topics. Two empty reference topics: t086 and t093.

## Acceptance checklist

- J01: source-ID inventory reconciled; repeat on every change; runtime corpus test still required.
- J02/J06: partial; 418/2786 source IDs referenced; 20 registered study topics.
- J03/J04: action and phrase geometry not complete.
- J05: source ambiguities need authorized editorial review; preserve immutable IDs and stored progress.
- J07: full interactive world coverage outstanding.
- J08: geometry and render tests for new collections added; visual review pending.
- J09: device profiling and memory budgets outstanding.
- J10: new collections routed through existing study registry; exercise eligibility unchanged.

Next batch: complete missing Everyday Language classroom objects and actions using actual meanings, then school, telephone, studying, conversation, descriptive contrasts, measurement/time/calendar and shopping. Do not invent a generic object for unsupported text. Do not count a test fixture, model reference or auto-approval as a verified learning asset.

Previous revision aa0979d: 142 tests passed, one skipped; 12 golden comparisons passed; debug APK built. 292 analyzer findings remain. New revision requires fresh CI. No core learning logic or storage schema changes.
