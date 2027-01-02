# Private scene candidate registration (development only)

This workflow is for independently authored 2D context artwork. It does not grant
rights, approve editorial accuracy, create a production sense mapping or enable
graded activities. Never copy source-book pixels, typography, or hotspot
coordinates. Keep the licensed source, candidate scenes, original work evidence
and review ledgers outside the repository or under ignored
`content/v3_private_review`. Install Pillow in the Python environment.

From the `pupliex` directory, use an owner-local authorized corpus, original
scene master (static PNG or WebP, actually authored at least 2400px wide, not
upsampled) and a fresh private scene directory. First use the existing review
queue to identify the page and its exact required word IDs. For each word,
draw a simple polygon on the *new* image. The private review desk offers
**Draft scene hotspots** for page records: load your local original master,
select each required word, click around its object or enter normalized vertices
using the keyboard, add an accessible description and save that region. Export
the regions JSON only when all required IDs are present. The draft image never
goes to the review server. Drafts exist only in the current browser tab, so save
regions and export before closing. The registration command below is still
required; importing a local image for drafting does not bind or approve it. Vertices are normalized to [0,1]
relative to its full width/height, ordered around the perimeter. Use an
accessible descriptive label. Example synthetic region file:

```json
[
  {"wordId":"fixture-word","polygon":[[0.1,0.1],[0.3,0.1],[0.3,0.3],[0.1,0.3]],"accessibleLabel":"A sample object"}
]
```

Reference-only pages use exactly `[]`. Provide a provenance file, e.g.:

```json
{
  "creator":"Actual independent artist or generator operator",
  "origin":"Actual creation method",
  "creationEvidence":"Private evidence identifier for the unmodified master and applicable terms",
  "altText":"Meaningful description of this scene",
  "independentOriginal":true
}
```

This provenance declaration is a candidate attestation, not evidence of
copyright clearance or accessibility acceptance.

```bash
python scripts/v3_phase_g_scene_author.py --source /private/source.json --scenes /private/scenes register --page topic-id:0 --image /private/original.png --regions /private/regions.json --provenance /private/provenance.json

python scripts/v3_phase_g_scene_author.py --source /private/source.json --scenes /private/scenes check

python scripts/v3_phase_g_scene_author.py --source /private/source.json --scenes /private/scenes requeue --previous /private/old-review --output /private/review-with-scenes

python scripts/v3_phase_g_review.py check --source /private/source.json --output /private/review-with-scenes --scene-candidates /private/scenes

python scripts/v3_phase_g_review_desk.py --source /private/source.json --output /private/review-with-scenes --scene-candidates /private/scenes
```

Register each independently created scene against the same source revision.
Registration requires every exact page word ID exactly once, disallows touching,
overlapping, invalid or degenerate polygons, and rejects duplicate images across
pages. A registered candidate may be reviewed in the loopback-only desk, which
displays the image, polygons, numbered markers and region metadata. Comparing
dimensions and digests cannot establish semantic quality or prove that a master
was not upscaled. The independent reviewer must examine these separately.

For scene revisions, start a separate private scene directory, copy unchanged
verified descriptors/rasters, and register the changed scene with its new image
and regions. The fresh requeue preserves decisions for unchanged fingerprints;
changed candidates return to pending and previous decisions are archived instead
of being silently copied. The previous output is not overwritten. Export and
validate the new ledger before replacing any owner-local working ledger.

The production gate is unchanged: no scene, word, course or pack gains graded,
rights or release approval through candidate registration or the review-desk
`reviewed_candidate` decision.


## Study-board draft fallback

`scripts/v3_phase_g_study_boards.py` compiles deterministic, native-scale private grids from already registered per-word preview rasters. Each tile is tagged with the exact word/image revision. The CLI accepts the owner-local source or matching unbound private checkpoint; choose a fresh output directory outside the repository. Use `--help` for arguments. Never upload the generated boards or private queues.

Candidate provenance distinguishes `study-board`, `topic-map`, `reference-gallery` and `context-scene`. Study boards may be used to inspect coverage and selectable tile geometry, but cannot receive a contextual `reviewed_candidate` decision. Rebuild after any component revision changes. Reference-only galleries must use independent original artwork and exact source page scope; review history and rights before approval. The strict context scene master and geometry checks still apply.


## Transactional private board replacement

Use `scripts/v3_phase_g_scene_upgrade.py` for a batch of independently authored contextual scene candidates replacing existing study-board drafts. The private batch JSON array contains each `pageId`, `previousImageSha256`, local raster filename `image`, exact `imageSha256`, one valid normalized region per required word, and explicit `context-scene` provenance. Put candidate rasters beside that private batch file. Keep originals and the evidence of native raster compilation and visual annotation locally. Do not copy source artwork or use padding/upscaling to claim greater source resolution; record any native-resolution framing honestly.

The tool revalidates the unbound checkpoint against the exact public candidate inventory, checks the previous queue against every registered image, and validates the ledger. It rejects stale revisions, duplicate pages, missing geometry, unsupported replacements and image hash mismatch. A fresh separate output folder contains a new scene directory, migrated queue and ledger, old board rasters/descriptors, superseded page rows and decisions, and pending-only revision summary. Existing inputs are never overwritten. Use `--help` for arguments. Regenerate from the owner-authorized source if source identity changes. Do not upload the private outputs or mark these new drafts as independent semantic/native/rights approval. They are not runtime bindings and do not authorize release or grading.

## Private topic maps

A map uses a native master at least 2,400 pixels wide with independently arranged, named groups. Register a `topic-map` by providing the usual provenance fields, plus `components` and `groups`. The former contains a word ID and its current image digest for each picture. The latter contains two to eight unique groups with fields `label` and `wordIds`. Flattening the groups must yield the exact ordered IDs of the components and regions. Assign each term once, preserve numbering and check that the associated accessible description matches the picture. The private preview verifies this order when opening the index.

A study board can progress to a map or a new contextual scene. A map can progress to a new contextual scene. Preserve each prior version, including its ledger. The review desk blocks contextual acceptance for both boards and maps. A new revision of a component invalidates dependent maps until the matching artwork is recompiled. The legacy board compiler can shrink larger square pictures to a tile while retaining the original component digest.
