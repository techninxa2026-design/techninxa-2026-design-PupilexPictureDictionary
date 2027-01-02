# V3 Phase F — product UI development

This branch follows Phase E guided learning. It changes presentation, not pack
trust, vocabulary IDs, assessment eligibility, rewards, or storage.

- Ocean-blue palette, independent light/dark colors, seven typography roles,
  and a wider bounded content column.
- Picture-led home recommendation and exact saved-topic entry, accessible goal
  progress, search and language course access.
- Curved bottom navigation on compact layouts; scrollable rail on wide layouts.
- Pinned library search, unit artwork and recent topic entry.
- Smart review first, daily challenge second, and practice grouped by skill.
- First-attempt result details precede reward visuals; less prominent rewards.
- Existing settings and accessibility switches remain functional.

## Validation and boundaries

The dedicated CI workflow performs analysis, full fixture regression and renders
review candidates in both themes, including phone, tablet, landscape, and
large text. Strict legacy screenshot comparison remains active and existing
approved PNGs are untouched until the owner approves the new visual baselines.
The workflow does not build or publish an APK. A complete product release also
requires reviewed vocabulary artwork, reviewed contextual scenes and signed
course packs. Candidate image coverage is not production artwork approval.

Remaining Phase F work includes comprehensive per-skill progress presentation,
full local export/download controls, localization review of newly introduced
labels, and manual accessibility/visual review across devices. Do not mark the
phase released merely because development regression passes.

## Re-audit follow-up: progress and export

The course vocabulary screen adds a scoped saved-word filter and detail
save/remove action. The course progress page distinguishes approved eligible
skills, exposure, attempted and at-least-once recall, and actionable vs blocked
due rows. Unsupported scene exercises are not counted as usable. Learners may
explicitly save a local, course-specific JSON history report (not a full
backup/restore) excluding profile identity, raw answers, catalog and keys.
Legacy full data export, course onboarding/feature parity, native locale
review, physical Android picker/accessibility and full reviewed content
remain open. The twelve approved legacy golden baselines are unchanged.
See V3_REQUIREMENTS_REAUDIT.md for all 62 IDs and 12 V3 requirements.
