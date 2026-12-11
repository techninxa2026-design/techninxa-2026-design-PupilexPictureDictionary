# Active 3D vocabulary migration

This revision follows the user's 3D-only vocabulary direction. The six existing room scenes and two model collections (fruit and kitchen utensils) provide 165 authored mesh IDs. Utensils add all 30 complete registry entries; the malformed t045_03 remains unsupported. The original corpus stays local. This is an authored-ID count, not proof of visible geometry, editorial approval or full corpus coverage.

## Active learning surfaces
- Home/Library topic previews prefer authored meshes; navigation/category artwork remains decorative, not a vocabulary answer.
- Production dictionary study, guided lessons and vocabulary thumbnails display only actual mesh objects, or an explicit listening/text fallback.
- Production picture quiz, find, spelling hints, true/false, flashcards, memory match and scene hunt use the 3D renderer and existing conservative eligibility intersection. Scene hunt picks the same depth-tested object buffer as the discovery room.
- Unsupported visual questions are excluded; no fictitious art or false XP is awarded. The previous flat illustration functions remain in source for compatibility tests and future reference, not as active vocabulary cues.
- Existing per-word scores and preferences are preserved. This deliberately narrows picture eligibility until more models are authored; audio/text practice remains available. New utensils are study-only under the existing eligibility policy.

## Actions
Independent moving parts: kitchen drawer, living-room drapes, bedroom drawer, bathroom faucet, classroom clock hands, dining-room fan, utensil timer dial and rolling pin. Rotation/inspection remains manually controllable with reduced motion.

## Verification
Run Flutter analysis, tests, privacy checks and the local coverage gate (python scripts/audit_3d_coverage.py --require-complete). This gate cannot pass for the entire previously reported 2786-entry dataset with only 165 authored IDs. Device visual, audio, accessibility and semantic review are still outstanding. No APK was requested or built by this PR.
