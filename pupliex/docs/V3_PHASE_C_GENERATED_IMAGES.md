# Phase C — generated 2D development previews

## Coverage and implementation
- The corrected, owner-local corpus has 3,347 stable vocabulary IDs, 128 topics and 168 pages. The bundled manifest maps all 3,347 IDs to distinct original raster files; the private corpus is not tracked.
- The generated raster workflow verifies all file names, bytes, checksums, uniqueness and decodability. Every entry remains `pending` editorial review.
- Debug-only previews appear in topic galleries, word cards, thumbnails, home and learning screens. A page gallery uses only its own vocabulary IDs, shows missing entries as audio/text, and opens the corresponding word card without awarding XP.
- The signed reviewed pack remains authoritative for contextual scenes and graded picture exercises. Preview artwork never qualifies a graded answer; no original book page imagery or private corpus is shipped.
- Use a consistent standalone Material UI package for widgets, theme and localization. The earlier mixed imports caused English-only framework delegates and unthemed scene text in regression renders.

## Remaining acceptance gates
- Exact-head CI (analyzer, all Flutter tests, raster integrity and screenshot comparisons).
- Review new light/dark screenshot candidates against the old native-scene baselines and explicitly approve expected differences. Do not silently update golden files.
- Editorial, accessibility and rights reviews of all generated word images; original reviewed scenes for 168 pages (including reference-only topics); signed distribution pack with trusted owner keys.
- Real-device learning flow, offline and performance checks. No development APK is published by this change.

Image generation coverage is complete. This is not a claim of Phase C release readiness or editorial approval.

## Reviewed screenshot baseline update — 2026-12-22
- Candidate source: exact commit `adcb17c2c1d26ab3dd525da2661f3b2015c36efc`, workflow run 50957248699, comparison artifact 17505750021.
- Reviewed every light/dark candidate against the previous baseline. Home and progress contain the prior shell/progress design changes; the topic fixture now uses the reviewed 2D scene instead of a native 3D kitchen. Correct/wrong/result retain the same content and layout with minor rendering differences.
- Rejected an earlier candidate because mixed Material packages made scene text illegible. Fixed the package/theme integration and dark page selector contrast before reviewing this final artifact.
- The owner explicitly approved the 12 updated screenshot baselines in this conversation. Copied byte-for-byte from the inspected artifact; no golden regeneration or tolerance relaxation. This approval is limited to UI screenshots, not vocabulary content or graded eligibility.
- Final baseline commit must pass the exact-head visual, Android and raster gates. Editorial and signed-pack review, contextual art and physical-device acceptance remain separate.
