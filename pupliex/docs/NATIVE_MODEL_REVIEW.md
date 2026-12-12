# Native artwork review — Phase 2

Mapping is not editorial approval. Existing conservative built-in picture cues remain eligible. Every additional original 3D model requires a model-specific review.

## Owner workflow
1. Install the authorized local vocabulary dataset and run `flutter test quality_tests/full_mapping_acceptance_test.dart`.
2. Run `flutter test quality_tests/native_model_review_export_test.dart`. It creates the local **unapproved** inventory `build/native_model_review_draft.json`, with IDs, labels and geometry fingerprints. Keep the inventory private.
3. Open each model on a real device. Check that the label, shape, colors and context are correct; ensure no answer text is visible and alternatives are visually distinct. Reject unclear or misleading models. Five provisional readings are deliberately ineligible until the source is resolved.
4. After individual review, create local `assets/data/approved_native_models.json` using only approved entries, in this format: `{"version":1,"entries":[{"id":"<reviewed ID>","fingerprint":"<matching fingerprint>"}]}`. Do not copy the draft wholesale or reuse scan approvals. Rebuild after updating the manifest.
5. A stale fingerprint, duplicate, unknown ID, or malformed manifest rejects all additional approvals; built-in cues remain available. The fingerprint detects changed label/mesh geometry, not visual correctness, and is not a security signature. Re-review after any renderer change.
6. Approved models become eligible for picture quiz, find-picture, lightning and memory (six distinct approved words required). Scene hunt still requires a real shared scene and object picking. SRS and XP logic are unchanged.

No additional models are automatically approved by this PR. Full-corpus semantic review, actual device verification, remaining shared environments, and distribution rights remain outstanding.

Practice menus now explain missing prerequisites per visual activity; the review parser rejects unreviewed draft inventories explicitly.
