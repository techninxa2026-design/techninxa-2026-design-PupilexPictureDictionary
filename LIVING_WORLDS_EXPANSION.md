# Living Worlds expansion — six room scenes and fruit collection

## Scope

| Environment | Authored mesh IDs |
|---|---:|
| Kitchen (previously merged) | 24 |
| Living room | 17 |
| Bedroom | 19 |
| Bathroom | 19 |
| Classroom | 13 |
| Dining room | 16 |
| Fruit collection | 27 |
| **Total** | **135** |

The four new rooms contribute 67 IDs; fruit contributes 27. Counts are static authored IDs, not visible targets or approved graded pictures. The room renderer uses the shared exact depth and ID buffer. The separate object inspector rotates real authored geometry with a lightweight face-depth renderer, which may need visual refinement for intersecting faces. The fan has independently rotating blade geometry; the kitchen drawer has independent extension/retraction. Actions are finite and manually controllable under reduced motion. Fruit uses its own models and a label-free selectable collection.

All converted topics use the shared picture-first discovery, pronunciation, optional spelling and unscored sound recall. Home groups the worlds in a compact horizontal gallery; Library uses the corresponding scene or model preview. Study thumbnails use authored geometry; missing room objects retain audio/text instead of unrelated pictures. Existing scored practice still uses its original approved art; no additional grading approval or XP changes. No original book images or corpus committed.

## Completion and verification

The full extracted vocabulary previously contained 2786 entries across 128 topics. The 135 authored IDs do not constitute complete migration. Remaining 2D study topics and graded visual activities are not yet converted. Original dataset completeness, semantic review, real Android performance, sound and device visual quality are not proven by CI. Do not claim the six-priority project is entirely complete.

Run from pupliex: python scripts/audit_3d_coverage.py --require-complete. The private authorized resource pack is required for the full inventory gate. Without it the command cannot certify full coverage. The default report prints IDs/counts, not source text. Verify exact-head privacy, Flutter analysis and automated tests before integration; APK packaging remains manual-only.
