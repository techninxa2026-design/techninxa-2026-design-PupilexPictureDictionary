# V3 Phase G — Complete content (development checkpoint)

Base: Phase F PR #96 exact head `912063bf7c0e0b1fc9492ac3f0d1601524df076c`. Phase G is a stacked, isolated development branch. Phase F's dedicated development and Android checks passed; its strict visual regression is still failing after the UI change. No golden, runtime, grading, signing, or release rules are changed here.

## Verified starting inventory (2026-12-22)

| Category | Candidate inventory | Editorial/release status |
|---|---:|---|
| Corrected owner-local vocabulary entries | 3,347 | Independent release sense scope not yet determined |
| Bundled original development-preview images | 3,347/3,347 | 0 editorially or rights approved |
| Local topic pages requiring contextual coverage | 168 (including 2 reference-only pages) | 0 bound approved contextual pages |
| Existing independent pilot scenes | 5 | Unbound candidates; not replacements for 168 pages |
| Pilot sense drafts | 100 | No automatic correspondence to legacy vocabulary IDs |
| Pilot lexemes (en/bn/es) | 100 each, 300 total | Pending native/editorial and rights review |
| Owner-approved initial course pairs | en→bn, en→es, bn→en | 0 approved signed production course IDs |

The owner-local review compared the full private source ID and identity-digest sets, checked every raster's exact bytes, SHA-256, unique digest, matching PNG/WebP format, dimensions and decoding. The corrected inventory has 12 units and 128 topics. The private source itself is neither redistributed nor treated as the approved release denominator. The independent sense-mapping/rights decision is unresolved. No source labels, book coordinates, sign-off, private review artifacts or pack signing keys are committed.

## Review tools

- `scripts/v3_phase_g_review.py inventory` checks tracked preview media and candidate-only pilot records without the private source. Used in the dedicated GitHub workflow.
- `init` creates a private JSON queue with revision fingerprints and a CSV reviewer ledger including every word, page, pilot lexeme and expected course; no omitted/rejected rows. Each word has the exact source identity and image digest; pages require independently bound original context/galleries; pilot lexemes remain separate from source entries.
- `check` reconstructs the current inventory and rejects missing, duplicate, stale or modified review rows. A recorded revision decision needs explicit reviewer ID, evidence and notes. Missing scene/course candidates cannot be recorded as reviewed. Candidate review is not pack approval and never changes runtime eligibility.
- `scripts/v3_phase_g_ocr.py` optionally uses local Tesseract English OCR to identify possible literal answer text in candidate pictures for prioritized human review. Text detection is neither semantic proof nor an automatic rejection/approval. No OCR text is shared in GitHub.
- Eleven synthetic tests cover complete queue scope, empty reference pages, changed corpus/image identity, path safety, preview approval rejection, stale/missing/duplicate entries, reviewer evidence, missing scene/course bindings and OCR false-positive reduction.

From `pupliex/` on a development checkout with Python 3.12 and Pillow:

```sh
python -m pip install Pillow==11.3.0
python -m unittest discover -s scripts -p test_v3_phase_g_review.py -v
python scripts/v3_phase_g_review.py inventory
python scripts/v3_phase_g_review.py init --source /path/to/authorized/pupilex.json --output content/v3_private_review/phase-g
python scripts/v3_phase_g_review.py check --source /path/to/authorized/pupilex.json --output content/v3_private_review/phase-g
# Optional, after installing Tesseract and English-language OCR data:
python scripts/v3_phase_g_ocr.py --source /path/to/authorized/pupilex.json --output content/v3_private_review/phase-g/ocr.json --jobs 4
```

For review, use the queue `kind/id` to see source context and candidate path, then record decisions in the associated ledger. Allowed decisions are `pending`, `needs_revision`, and `reviewed_candidate`; the latter is a candidate-review record, not cryptographic or release approval. Record which checklist items were inspected and the evidence. Preserve the existing ledger before any source or candidate revision; start a new queue for changed hashes. Do not upload private ledgers or datasets to Actions, issues or PRs. A tool validation pass means the records are well-formed, not that any reviewer actually performed the claimed review.

## Remaining Phase G acceptance

- Owner/rights reviewer determines and records the independent release scope; every retained sense and item has traceable, rights-cleared provenance (or a visible excluded/rejected reason in the audit).
- Review and, when necessary, regenerate each candidate image for exact meaning, clarity, inclusiveness, accessibility, answer leakage, and appropriate graded eligibility. Re-review any changed hash.
- Create original contextual coverage for all validated page objectives, including both reference-only pages; verify each hotspot and image revision, with text/audio alternatives. Five pilot scenes do not satisfy this gate.
- Complete independent multilingual content and native review for all approved senses, not just the 100-sense pilot. Preserve source/target distinctions, inflections, regional variations, examples and supported skills.
- Compile and independently validate signed owner-approved content/media/course packs and dependencies. No private signing key on GitHub. Review actual app output; exact-head tests and prior failing screenshot gates remain required.
- No APK publication, release, automatic approval, or merge into main. Maintain all 62 original F-IDs and current approved-content gating; no runtime path is modified by this checkpoint. Phases H/I remain dependent on actual Phase G acceptance.

## Verification

Local synthetic suite: 11/11 passing. Exact private-corpus audit: all 3,347 mapped raster identities, hashes and decode checks passed. Private queue: 3,347 words, 168 pages, 300 pilot lexemes and 3 course scopes; all initial decisions were pending. After exact visual inspection, six word images were marked needs-revision for graded-picture use, leaving 3,341 pending word-image decisions. Teaching-only use may still be appropriate. No content was approved. The complete local Tesseract 5.5.0 scan covered 3,347/3,347 images without OCR errors: 52 potential literal-answer matches, 1,960 other text detections, and 1,335 no-text detections. Six of the 52 flagged candidates were visually inspected and confirmed to contain their answer text. The remaining 46 require direct inspection, as do all other images; the OCR scan does not establish image quality or rights. Only aggregate findings are tracked. New dedicated CI verifies public candidate integrity and synthetic safeguards. Its result must be checked at the exact pushed head; no completion or release claim is made.
