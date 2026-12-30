# V3 Phase G — Complete content (development checkpoint)

## 28 December 2026 · Standalone Android dictionary

The [Android test guide](../README.md) covers the default owner build. All dictionary content is embedded during the build. A fresh install goes straight to onboarding. Opening the study library, searching and playing the five picture activities require no imported file.

| Checkpoint 23 content | Pages | Word links |
|---|---:|---:|
| Contextual illustrations and teaching diagrams | 82 | 1,579 |
| Topic maps in 384 groups | 84 | 1,768 |
| Reference galleries | 2 | 0 |
| Total | 168 | 3,347 |

The build uses 12 units, 128 topics, 390 study sets, 3,347 individual word pictures and 6,694 draft meanings. The WebP conversion preserves dimensions and region coordinates. The build binds the page index, source, glossary and image manifest to the installed edition. The app checks each image against its expected digest on use. The edition is isolated from signed courses, release signing and content approval.

The owner-only Flutter tests exercise the real startup entry point with empty preferences, navigation to a translated deck, all five unscored activities, both translation search directions, page decoding and all 3,347 regions. Independent review of the language, artwork and rights, device acceptance and production signing remain open.

## Earlier portable development build

The alternate developer-only import flow is retained for testing portable files on a clean checkout. It uses a different installation ID. No portable file is needed by the standalone app.

| Checkpoint 22 content | Pages | Word links |
|---|---:|---:|
| Contextual illustrations and teaching diagrams | 80 | 1,532 |
| Topic maps in 393 groups | 86 | 1,815 |
| Reference galleries | 2 | 0 |
| Total | 168 | 3,347 |

The private pack contains 6,694 draft meanings across Bengali and Spanish. It is 51,915,006 bytes. Its SHA-256 is `8f92fe9cfedebeb9bb8fee12ad13aef29a7a8a1c0da27be725379c407aebdc72`. The app reads all 3,347 individual word pictures from the Git build. Do not commit the private input files or distribute this app.

### Development changes and checks

| Existing features | Entry point and validation |
|---|---|
| F-17, F-104 | `study_path.dart` and `progress_store.dart` keep one next-word ID per direction. The full path follows topic order in 390 sets of at most ten words. Search and saved-only practice preserve the regular bookmark. Reset clears the bookmarks. Attempts and repeat queues stay in memory. |
| F-21, F-23, F-30 to F-35 | `study_file.dart` reads bounded byte ranges. The portable tests check the 12 units, 128 topics, all page decodes, picture hashes, group order and every region center. The home test opens an actual translated set and all five visual activities at 360 × 720. |
| F-41, F-42, F-43, F-45 to F-48, F-52, F-62, F-63 | `study_games.dart`, `picture_study.dart`, topic and practice routes supply self-check activities with picture selection, word selection, zoomable scene hunt, normal and slow audio, matching with move and time counters, a pausable 60-second round and multilingual recall. Tests assert no XP, wins or learning records for draft activities. Reviewed routes and signed exercises stay separate. |
| F-110, F-112 | `main.dart`, `study_start.dart`, Android debug resources and the Python builder support one-time import. A corrupt, cancelled, oversized or unexpected revision fails before replacing the active file. Checksums are verified before first use and on reopening. Debug backup rules exclude the installed study file. |

### Reproduce the checks

Run in `pupliex/` in a clean checkout with no privately staged Flutter resources. Use a separate owner-local directory for the portable file. The public test suite skips its one staged-source test when the raw corpus is absent. The portable tests use the actual dictionary and check coverage separately.

```sh
flutter analyze
flutter test --reporter expanded
flutter test visual_tests/redesign_golden_test.dart
python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/check_generated_rasters.py
PUPILEX_STUDY_FILE=/private/Pupilex_22.pxstudy flutter test quality_tests/v3_portable_study_test.dart
```

For an authorized future revision, run the following with Python 3.11 or newer and a new output filename. Supply the corrected input and the extracted checkpoint containing the matching queue, ledger, glossary and scene candidates. The script validates their identities and leaves Flutter assets untouched. Check the new file privately and pin the returned digest at build time with `--dart-define=PUPILEX_STUDY_SHA256=<verified digest>`. Never take a hash from the file picker or use a study hash as release authorization.

```sh
python3 scripts/v3_phase_g_preview.py --source /private/pupilex_corrected.json --checkpoint /private/checkpoint --portable /private/new.pxstudy
```

### Acceptance boundary

The private Android ARM64 build passed debug signature verification. The APK audit verified each bundled word raster against its manifest and found no raw dictionary, private glossary, scene pack, signing inputs or review ledger. The original visual baselines remain unchanged. See [PR #97](https://github.com/techninxa2026-design/techninxa-2026-design-PupilexPictureDictionary/pull/97) for the exact Git revision and CI results.

Physical-device checks include the Android file picker, cold start in airplane mode, compact and enlarged text, speech permissions and installed voices. Independent language and rights review, approved release scope, signed courses and device evidence remain open. The release guard continues to reject the development bundle. The remaining 86 topic maps are usable interactive material. They are counted separately from contextual artwork.

## 27 December 2026 · Pupilex Study, private checkpoint 14

The Study preview includes the geography, apartment and city pages from checkpoints 10–13. Fourteen new illustrations and diagrams replace another 239 grouped pictures. They cover school, studying, conversation, weather, cooking, a café, transit, air travel, education, science, a hotel and a factory. This is a private development build on draft PR #97, stacked on #96.

| Page type | Pages | Word links |
|---|---:|---:|
| Contextual illustration or teaching diagram | 57 | 975 |
| Topic map, with 499 groups in total | 109 | 2,372 |
| Reference gallery | 2 | 0 |
| Total | 168 | 3,347 |

### Study a page

Open **Page preview** from a topic. Hide or show picture numbers on an illustration. A hidden number leaves the underlying object selectable. Use **Study this page** or choose a group on a map. Picture first remains the default. With complete draft meanings for the selection, the direction menu also offers English to Bengali, Bengali to English and English to Spanish. The interface language stays independent.

Type an optional answer and reveal the draft to compare. Before revealing, audio uses the prompt language. After revealing, listen to the answer. Changing directions or advancing clears the answer and stops audio. Each requested repeat appears once at the end. The preview keeps no written answers, grades, mastery or XP.

### Engineering checks

| Existing features | Change and check |
|---|---|
| F-21, F-23, F-30 to F-35 | The explorer toggles numbers while retaining the region list and hit testing. The private tests decode all 168 pages and test the center of every bound word against the correct topic and page. |
| F-33, F-43, F-45, F-62, F-63 | Picture study and the three localization files add ungraded recall, normal and slow audio, an optional keyboard response and a one-time repeat. The private preview widget test covers direction changes, target concealment, input clearing and no progress writes. Existing graded activities stay separate. |
| F-110, F-112 | Private staging rejects unexpected private files, stale page totals and altered glossary identities before publishing the local index. The debug package keeps local assets. Installed voice availability still needs physical-device checks. |

Use a clean owner checkout following the private staging steps below. Select the Study package with this command from the Flutter project directory.

```sh
(cd android && gradle :app:assembleDebug -Ptarget-platform=android-arm64 -PpupilexStudyPreview=true)
```

The opt-in package `com.cytech.pupliex.preview.study` has its own local data. Keep previous apps installed to retain their progress. The approved visual comparison baselines remain unchanged. The checkpoint stores private build and review evidence. PR #97 records the exact implementation commit and checks.

The local build passed static analysis, all six private corpus checks and 57 Python tests including the browser tests. The Android signature and embedded source, assets, glossary, region and page hashes were checked against the staged input. These checks establish file integrity only. The dictionary and the three pilot courses remain pending independent language, editorial and rights review. The 109 maps still need contextual replacements. Keep graded content, release signing, publication and merge blocked pending review, owner scope, verified packs and physical device evidence.

## 27 December 2026 · Atlas private preview

Owner checkpoint 9 groups 2,738 pictures into 596 named groups on 133 topic maps. The other 609 words use 33 contextual scenes and diagrams. Two reference galleries have no vocabulary. All 168 pages are available for development study. Map headings and group names are English learning material. The controls follow the English, Bengali or Spanish interface setting.

Open a topic and choose Page preview. Use the group menu to zoom and filter the accessible word list, or select an individual picture and open the word card. Use **Study this page** or **Study this group** to practise with the original word pictures, listen, and reveal the English term with Bengali and Spanish meanings. **Show again at the end** adds the current card to one extra pass. The session discards its local queue on exit. It never updates activity, XP, mastery, graded attempts or signed course progress.

The new opt-in ARM64 debug package uses `-PpupilexAtlasPreview=true` in the build command below. **Pupilex Atlas** installs as `com.cytech.pupliex.preview.atlas`. Its data stays separate from the previous previews. Keep the earlier installation to retain its local progress. Use the matching private checkpoint for the full owner-only tests.

All twelve month pictures now mark an ordinal in a year without printing a month name. The old decisions are archived and each replacement awaits independent review. Seven broken English labels now have exact-ID display and speech repairs. Raw dictionary bytes, vocabulary IDs, existing progress keys and the two owner-confirmed bathroom corrections remain unchanged.

Map components, ordered groups and numbered regions must match. A topic map cannot substitute for an approved contextual scene. All drafts remain excluded from grading and release. Independent review, content rights, signed course packs, device testing and release approval remain open. Keep the diagram masters, language files and owner APK outside Git.

## 27 December 2026 · Private multilingual dictionary

The owner build adds draft Bengali and Spanish meanings to the existing English topic and search cards. The private index covers all 3,347 entries in 127 vocabulary topics. On 27 December the owner confirmed the bathroom terms “toilet” and “mirror” in order. Both exact-match corrections preserve the original IDs, picture fingerprints and progress keys. The approved wording does not imply approval of translations or art. Each meaning is keyed by its word ID and source identity, so different senses of the same spelling can have different translations. Search ranks exact matches first, then prefixes and substrings. Saved and weak filters constrain the same multilingual lookup. Spanish searches can omit accent marks while keeping ñ distinct. Bengali signs and conjuncts are preserved.

The private build process below accepts a language file alongside the scene folder. It verifies the source hash, individual identities, completeness and preview flags. It binds the file digest to the page index. Install with `-PpupilexLanguagePreview=true` for **Pupilex Languages** under `com.cytech.pupliex.preview.languages`. This isolates app data from earlier previews with different debug signatures. Keep the prior installation for its local progress. A clean public build continues to provide the original sample lessons.

Run `flutter test quality_tests/v3_private_glossary_test.dart` after staging to verify the authorized private inventory. Public CI uses synthetic records only. The tests cover source holds, search, tampered and incomplete drafts, voice failure, English voice restoration, large-text interaction and unchanged scoring. The separate private language review CSV contains per-language revision fingerprints and is never packaged. Review the English source and relevant illustration before accepting any meaning. The app withholds proposed translations for unresolved rows in older previews. The current private test requires zero holds, looks up all 6,694 draft meanings and requires every search to recover its own entry.

These dictionary meanings are for lookup and audio study. They do not extend signed course enrollment or graded capabilities. Keep all native-speaker review, rights clearance, device tests and production checks in place.

In Spanish, the saved filter and result count can exceed one line at 200% text size. The search field stays in place while the filters wrap and scroll with the results. A shorter header preserves input focus with an open keyboard. Regression coverage includes 360 × 640 portrait and 640 × 320 landscape layouts, the owner glossary, and the English saved and weak lists.

### Owner checkpoint 8 on draft PR #97

Thirteen new illustrated pages replace picture grids for 253 terms. They cover registration, currency, shopping, two family diagrams, a house, a bathroom, postal services, banking, streets, writing, geography and computers. The private review archive now has 33 contextual diagrams and scenes with 609 links, 133 provisional study boards with 2,738 links, and two reference galleries without vocabulary. Prior page versions and decisions are archived. Original materials, language drafts and private application binaries stay out of Git.

The English correction test checks stable IDs, spelling, speech and exact source matching. Local verification on the editorial change passed 225 Flutter tests and 12 unchanged visual comparisons with clean analysis. The previous engineering commit `ef12e8b4b644c96d9ddcf338e37bccb00eae4cd6` passed both content runs, Android, visuals and raster checks. Current CI evidence belongs to the commit on PR #97. Keep this PR in draft until independent content and rights review, signed packs, physical Android checks and release authorization are complete.

## 27 December 2026 · Offline preview on PR #97

The draft branch now opens sample lessons without a private resource pack. In an owner build, open Language courses to reach the samples. Select a course, open a lesson or search in either language, then reveal translations and play examples with installed voices. There are 100 concepts with English, Bengali and Spanish examples, ten lessons in each of en→bn, bn→en and en→es. The samples do not grant XP, create a course enrollment or modify the progress database.

**Months of the year** is a separate listening and recall exercise in the same language directions. A learner can write a guess and compare it with the hidden next month. It uses the independent Gregorian sequence, never scores a picture and preserves all 12 pending revision decisions.

The version 7 owner checkpoint had 20 draft scenes (356 regions), 146 study boards (2,991 regions) and two reference galleries. Ten of the scenes are new educational diagrams covering 239 words. All 168 pages remain subject to review. The previous engineering commit `25cc105e860f2f9b42ac569ed7d06e86f26859cb` passed Android, visual, raster and content workflows, including browser and release-guard jobs. New revisions require their own checks.

On a separate private checkout, first unpack the owner checkpoint **outside the repository**. From `pupliex/` with Flutter 3.50.2, JDK 17, Gradle 9.3.1 and Pillow installed, run the following commands.

```sh
flutter pub get
python3 scripts/v3_phase_g_preview.py --source /private/pupilex_corrected.json --checkpoint /private/review
flutter analyze
flutter test
flutter test quality_tests/v3_corrected_corpus_test.dart quality_tests/v3_private_pages_test.dart quality_tests/v3_private_glossary_test.dart
flutter test visual_tests/redesign_golden_test.dart
(cd android && gradle :app:assembleDebug -Ptarget-platform=android-arm64 -PpupilexPrivatePreview=true)
```

The opt-in ARM64 build installs as **Pupilex Preview** under `com.cytech.pupliex.preview` with separate local storage. Keep it on owner devices. A public rebuild needs a fresh checkout free of owner resources. Never upload owner APKs, source files, page candidates, generated private indexes or review records to CI, GitHub or public storage.

| Coverage | Verification | Status |
|---|---|---|
| Dictionary and topic navigation | Bind original text before any display corrections. Verify 3,347 unique image revisions and a region per word across 168 pages, including two galleries with no words. | Local corpus test |
| Page preview | Validate queue, ledger, source and image hashes. Pinch, pan, reset, select from the image or the accessible list and open word details. | Synthetic failure and interaction tests, private full-page decode |
| Sample lessons | Bilingual search, examples, reveal, pronunciation and text scaling on a clean install | Bengali, Spanish and media tests |
| Safety and compatibility | Preserve existing practice and progress. Restrict drafts to debug. Reject draft assets in both release checks. | Regression suite and 12 approved UI snapshots |

The page viewer validates one image on demand. Failed validation leaves the other topic views available. Study boards are provisional picture grids. They still require contextual artwork. Neither preview path can approve a visual or supply graded answers. The local evidence above does not replace independent review, native-language review, rights, signed packs, owner release consent or physical Android testing. See the checks on the PR for its current commit. Historical notes below describe earlier snapshots.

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

## Owner-local detached pack tooling

`scripts/v3_phase_g_pack.py` implements the runtime's `v3-exchange-1`
manifest format. It prepares a stable sorted inventory, refuses unsafe paths,
links, case conflicts, key-like files, oversized payloads and invalid versions,
then computes the exact canonical unsigned manifest digest. Before signing,
the operator must independently validate catalog semantics, dependencies,
accessibility, coverage, editorial and rights clearance; the tool does not
perform these human judgments. An approval receipt is a private record, not
proof of those judgments. Signing requires the exact manifest digest in the
receipt, matching rights IDs, explicit reviewer/evidence fields, an explicit
owner confirmation, and the locally held Ed25519 key matching the separately
pinned trusted public key. The verification command rehashes every payload
file, checks the signature and enforces the minimum app version. The manifest
and receipt must remain outside the payload directory; output files are never
overwritten. Files must remain unchanged throughout approval, signing and
transport. No production key is created or supplied by this repository.

Prepare a **reviewed-candidate** payload on the owner's machine; the header
JSON contains exactly packId, version, locale, minimumAppVersion,
licenseRightsIds (array), dependencies (array of packId/version records).

```sh
python -m pip install cryptography==45.0.7
python scripts/v3_phase_g_pack.py prepare --payload /private/payload --config /private/header.json --output /private/unsigned.json
# Independent review of the exact payload and unsigned manifest follows.
# Approval receipt fields: status (owner-approved-for-release), manifestSha256,
# editorialReviewer, rightsReviewer, editorialEvidence, rightsEvidence,
# licenseRightsIds (exact matching array). Do not create a receipt before review.
python scripts/v3_phase_g_pack.py sign --payload /private/payload --manifest /private/unsigned.json --approval /private/approved.json --key-id OWNER_KEY_ID --public-key-base64 OWNER_PINNED_PUBLIC_KEY --private-key /private/owner-ed25519.pem --confirm-owner-reviewed --output /private/signed.json
python scripts/v3_phase_g_pack.py verify --payload /private/payload --manifest /private/signed.json --key-id OWNER_KEY_ID --public-key-base64 OWNER_PINNED_PUBLIC_KEY --app-version 0.1.0
```

No actual approval or signature of real content is claimed. Runtime catalog
validation, pack installation/activation and release gate verification remain
mandatory. Nine new Python tests and a synthetic Dart interop fixture cover
the detached pack format; the fixture has no production trust or private key.

## Inherited visual regression remediation

The Phase F Settings screenshot shows missing avatar glyphs in the deterministic
capture environment. Profile, onboarding, home and earned badge artwork now
uses local PNG bitmaps extracted without pixel changes from Noto Color Emoji
2.051 (SIL OFL 1.1; attribution and license bundled and registered in the app).
Stored avatar IDs and earned badge records are unchanged. Unknown avatar IDs
use a deterministic icon. The 25 expected assets have a Flutter decode test.
New capture review and strict regression checks are still required; old
goldens have not been replaced or waived.


## Updated private triage checkpoint

All 52 OCR flags were directly visually inspected: all 52 have literal answer
text or an accepted variant visible. They require revision or an explicitly
different assessment modality before graded-picture use. The other 3,295
word pictures remain pending independent editorial review. The private ledger
was validated against the exact corpus and image fingerprints; all 168 pages,
300 pilot lexemes and three course scopes remain pending. This is not content
approval. The candidate workflow now also captures the 30 review-only UI
screenshots at the exact head; the strict baseline gate remains separate.

### Private review desk

The new owner-local review desk uses the same revision-bound queue and ledger
validator. It serves only loopback on the owner's own computer, with a random
session token, no external requests, no analytics, no public server, and no
approval decision. Review individual word images against their exact SHA-256;
filter by content kind, decision or search, record reviewer/evidence/notes and
export a complete new CSV. Missing scenes/courses cannot be marked reviewed.
Export before quitting; unexported edits exist only in process memory. Keep
the original ledger and checkpoint; validate the new export before adopting it.
Do not expose or tunnel the local server.

```sh
python scripts/v3_phase_g_review_desk.py --source /private/pupilex.json --output /private/phase-g
# Open the printed loopback URL on the same computer.
# Save the exported ledger as a new version, keeping the original.
# Run the Phase G check on the chosen new review directory before use.
```

Four synthetic tests cover authorization, exact-image validation, complete
exports, and blocked release approval/stale or unavailable candidates.

## Approved screenshot baseline update

The product owner explicitly approved the 12 replacement strict screenshot
baselines on 2026-12-22. The capture artifact and the strict actual-image
artifact were SHA-256 verified and all 12 images compared pixel-for-pixel
before commit. The approval record `docs/v3/phase_g_visual_approval.json`
binds the exact files and evidence. This is UI approval only.

## Offline signed-course import

The Language courses screen now imports uncompressed PXPK1 (.pxpack)
transports through the file picker when a build-pinned course key exists.
The binary format is an eight-byte magic, four-byte big-endian manifest
size, UTF-8 signed manifest, then exact file bytes in manifest order.
No ZIP, untrusted filenames, embedded keys or network access. Manifest and
payload are bounded, every hash is verified, and trailing bytes fail
before activation. The import can be cancelled. Media pack upgrades must use
new pack IDs so an already installed catalog is not broken; the catalog
uses reserved ID `pupilex-course-catalog` and a single `catalog.json` payload.
Its reviewed courses, approved signing rights, exact active dependencies and
immutable records are validated before atomic database activation. Previously
owner-installed catalog directories remain supported. A pending catalog cannot
activate.

After genuinely reviewed manifest signing, the owner can produce the
transport with:

```sh
python scripts/v3_phase_g_pack.py bundle --payload /private/payload --manifest /private/signed.json --key-id OWNER_KEY_ID --public-key-base64 OWNER_PINNED_PUBLIC_KEY --app-version 0.1.0 --output /private/content.pxpack
```

Import dependency/media transports first and the reserved catalog transport
last; no production key or content is supplied here. Synthetic transport
tests exercise malformed magic, truncation, extra bytes, cancellation,
tampering, missing dependencies, immutable catalog conflicts and stable
progress, with no real content approvals. Physical Android file-picker
testing remains required.

## Parallel Phase H engineering (not Phase H acceptance)

Catalog validation now indexes lexeme locale membership per sense instead of
repeatedly traversing every lexeme for every lesson objective. Multilingual
search normalizes reviewed forms once, normalizes a query once per language,
and stops after the requested result page. The vocabulary screen retains
already-loaded pages; direct sense lookup uses a map. Search aliases and
accent-insensitive discovery still cannot award an accent-insensitive grade.
A full-scale 3,347-sense synthetic fixture (not the private corpus) tests
ordered pagination, language-specific matching, and exact production grading.
No frame-rate, startup or physical-device performance claim is made.

## Revised artwork and alternate assessment proposals

Of the 52 previously confirmed literal-answer flags, 18 received original
label-free replacements: twelve independently generated contextual pictures
and six exact-pattern calendar diagrams. All eighteen revised 320×320 raster
files were personally visually inspected by the assistant and OCR rescanned:
no literal source answer matcher was triggered on the new bytes. The
remaining 34 literal-answer flags are retained as pending editorial revision
with a private proposal for teaching/context, sequence, text or listening
assessment where image-only grading is inappropriate. This is not approval
of the suggested modality or content. The same 3,347 IDs and identity hashes
remain intact; 18 image hashes were revised and their previous decisions
archived privately. New review totals: 3,313 word candidates pending, 34
requiring revision/alternative assessment; 168 page, 300 pilot lexeme and
three course reviews still pending. No private text, bindings, OCR text or
review evidence is published here. No candidate gains graded eligibility.

Owner-approved strict UI baselines, complete offline pack transport and
atomic activation plus full-scale index tests passed CI on the preceding
engineering head 2011b62. The artwork revision head requires its own exact
CI verification. No production content pack or APK is authorized by
these technical passes.

## Parallel Phase I engineering

The independent course route can now start when the legacy corpus is absent
and a course trust root is actually pinned in the build. It neither loads
unreviewed legacy media nor invents learning content. With normal authorized
legacy resources the regular dictionary path remains unchanged. Explicit
`PUPILEX_COURSE_ONLY=true` is available for an independently approved
course-only distribution; it is not approval to drop legacy product features.
Fresh launch with no trusted key remains ungraded and does not offer import.

`scripts/v3_phase_i_release_gate.py` reports exact public structural blockers
without creating a release. The Gradle release task independently rejects
missing rights/scope/course clearance, preview asset declarations (the
development bundle is roughly 261 MiB), stale UI baseline hashes or missing
private owner receipt. It stays separate from the existing keystore guard.
CI verifies the guard with its task only, never building an APK. The
Python structural gate supports `--require-ready` to exit nonzero if blocked.
Four synthetic safeguards check a complete fixture, preview exclusion, stale
scope/device evidence and changed golden/legacy files.

For a future owner-approved release, use an isolated release staging checkout
(no source-controlled preview PNGs embedded in the distributable pubspec),
independently verify actual signed catalog and media transports, and pin
their owner public key in the app build. The private local
`android/release_approval.json` must record status owner-approved-for-release,
ownerReviewer, contentScopeSha256, pubspecSha256, visualApprovalSha256,
signedCatalogManifestSha256, independentReviewEvidence, engineeringCommit,
exactHeadCiEvidence, deviceChecks (named checks with pass status and
evidence), and approvedLegacyAssets (exact file SHA-256 for any retained
legacy file). It is ignored by Git. This guard checks structural consistency;
a claimed receipt is not a substitute for actual independent review, real
signed packs, CI verification or device testing. No receipt was created.

Real device gates remain: fresh install; offline pack import and learning;
English, Bengali and Spanish TTS; denied microphone permission; TalkBack and
large text; rotation; process death and resume; upgrade progress preservation;
startup/frame/memory profiling. The complete approved content distribution
and release size acceptance are not yet established. No APK was built.

A separate headless-browser CI job exercises the private review desk on
synthetic data: exact image rendering, descriptive review fields, filtering,
unbound-page review prevention and complete CSV export. The actual private
corpus is never uploaded for this test. Browser and Gradle configuration
checks are separate from physical-device and content approval gates.


## 2026-12-22 additional preview-art revisions and scene authoring
Nine additional previously flagged items received newly generated, independently composed candidate thumbnails. Cropped original artwork was inspected visually and OCR rescanned at the exact encoded revision. No literal target variant was detected in the nine replacements (one no-text detection, eight other OCR detections); OCR is fallible and this does not approve a cue, a semantic mapping, provenance rights, or accessibility. The full local inventory verified all 3,347 raster identities, hashes, dimensions and decoding. In total 27 of the original 52 flagged candidates have revised images; 25 remain flagged for revision or alternative modality (including the 12 month names). The private queue now contains 3,322 pending word candidates and 25 needs-revision decisions, 168 pending pages, 300 pending pilot lexemes and three pending courses. Prior decisions and exact revisions are archived privately. No licensed source, private OCR text, or ledger is committed.

The private review desk supports local original-master selection, visual/keyboard polygon drafting and JSON export, registration with exact source/scene revision and geometry checks, archival migration of review decisions, and scene preview. See `docs/V3_PRIVATE_SCENE_AUTHORING.md`. Candidate artwork still requires independent editorial, rights and device acceptance. Engineering head `0acfcc04c0426cfc84c1e512e5a67de404e65a92` passed all four exact-head workflows (Android 51064559970, visual 51064559918, raster 51064559925, content 51064559860). This art-only follow-up requires its own exact-head CI. No release or merge authorization.


### Final non-month OCR-flag candidate replacement pass
13 additional independently generated, context-specific candidate thumbnails were visually examined and exact encoded images OCR re-scanned. All 13 had no literal target/accepted-variant matches (one no-text detection, 12 other OCR detections). All 3,347 mapped images passed full local ID, hash, size, dimensions and decoding checks. **40 of the original 52 literal-answer flags now have revised candidates; the remaining 12 are month names**, with private proposals for sequence and listening/text recall instead of ambiguous picture-only grading. Current owner-local queue: 3,335 pending word candidates, 12 needs-revision/alternative-modality decisions, 168 pending context pages, 300 pending pilot lexemes, three pending course scopes. All candidate content is unapproved; exact cue meaning, accessibility, rights, real scene coverage, native-language lexemes, signed pack and physical device tests remain required. Previous decisions, source and OCR text stay private. Prior artwork head `f496e7b2ab3c872a8766edde1408dad6d8e0d67f` passed 4/4 exact-head workflows: Android 51065591714, visual 51065591426, raster 51065592000, content 51065592222. No release artifact or main merge. This new artwork revision needs its own CI.


## Private study-board and pilot learning drafts (2026-12-22)

- Compiled **166 review-only study boards** covering 3,347 exact word-to-tile regions, plus two original reference-gallery candidates for the history-only pages. This means 168/168 pages have a private candidate, not 168 approved contextual scenes. Study boards are an independently reordered thumbnail layout, not replacement contextual artwork.
- Each board binds the exact component image SHA-256 and word fingerprint, with scale-safe geometry. A changed component invalidates its binding. Review desk clearly marks study boards and rejects their contextual candidate approval. The two history galleries require source objective, historical accuracy and rights review.
- Prepared 300 original example sentence drafts (100 English, 100 Bengali, 100 Spanish), three independent pilot curriculum proposals, 30 lessons total. All remain pending native/editorial/rights review. Each curriculum pins the lexeme and media revisions; none is signed or eligible for grading. The 100-concept pilot does not imply full-scope language coverage.
- Added a separate independent Gregorian month sequence proposal for all 12 month names in three languages, with text/listening/sequence review suggestions and picture-only grading explicitly disabled. These are not added to the 100-concept course or accepted for grading; preserve the 12 existing needs-revision decisions.
- The protected owner-local checkpoint contains every page draft, component revision, updated ledger, prior decision archive and original reference masters. No private page data or candidate images are committed. Review against the owner's licensed source remains necessary.
- Remaining work: author actual original contextual artwork for all 166 word pages, confirm history gallery objectives, independent semantic/rights/native reviews, signed production scope and packs, and physical Android QA/release approval. No merge, signing, APK/AAB publication or release authorization is implied.

## Automatic offline reviewed-course setup

Production is now designed to contain the complete explicitly approved signed
course bundle, not require users to download or choose vocabulary files.
In a private isolated release staging checkout place already independently
reviewed and signed canonical PXPK1 transports in
`assets/reviewed_courses/` named `<packId>.<version>.pxpack`.
Run `python scripts/v3_bundle_reviewed_courses.py <media packs in dependency order> <signed catalog last>`
with the actual paths; this checks exact transport/payload bytes and creates
`index.json`. It never signs or approves content. Declare only
`assets/reviewed_courses/` in the reviewed-course asset staging pubspec (in
addition to ordinary approved UI assets); do not include unapproved private
content. The private owner receipt must also contain
`bundledCourseIndexSha256` matching the generated index, and the exact
catalog manifest SHA-256. The build requires the same index pin using
`--dart-define=PUPILEX_BUNDLED_COURSE_INDEX_SHA256=<digest>`,
`--dart-define=PUPILEX_COURSE_ONLY=true`, and the trusted owner Ed25519 key ID
and public key defines. On first launch the app verifies the pin, signed
pack identities and dependency sequence and automatically installs the
included packs; it verifies and reuses exact active packs on restart.
An incomplete or invalid bundle fails closed without a manual-import
fallback. A new required physical-device receipt check,
`offline-bundled-course-setup`, must demonstrate fresh offline setup and
automatic access to the complete approved scope. The manual owner/development
test path remains separate. This implementation is not approval of the
corpus or a release receipt.


## Reviewed multilingual scene practice

The reviewed course route now resolves 2D scene variants only from an exact
signed active dependency whose rights ID and file digest match the catalog.
The scene asset must explicitly approve scene grading, retain its image
revision, and pass strict non-overlapping polygon validation. The requested
target-language term must be unambiguous among the registered objects; all
scene regions must be represented by approved course lexemes. References,
pending assets, missing or ambiguous dependencies and homographs remain
ungraded. Word cards expose the scene exercise when the above requirements
are satisfied. It checks the exact image digest, single-frame decode and
dimensions, supports zoom/tap, and allows skipping or refusing ambiguous hits
without scoring. Exact polygons take priority over the unique 7% normalized
edge tolerance. The exercise records the scene skill separately for each
language direction with first-attempt/due-date safeguards and updates
eligible per-word mastery. Synthetic fixtures verify the engineering path,
not actual approved artwork, content rights, native translations or device
performance. No release or grading authorization is implied.


The reviewed course header also opens a scene-practice picker with actual
eligible counts, course lesson scope, due-only and saved-word filters.
Due scenes sort first, then unattempted words, then not-yet-due self-checks.
The picker refreshes after each exercise and cannot introduce unsigned or
ambiguous scene cues. This is independent of unapproved private images.

## Reviewed picture quiz and find-the-picture practice

The reviewed course header opens a shared visual-recognition practice setup
with exact available counts, curriculum lesson scope, due-only and saved-word
filters. It deliberately does not expose the next answer in the scope picker.
Pictures must come from the course's verified active signed image dependencies.
Both modes require four distinct target-language choices; image identity
collisions and ambiguous word prompts are withheld rather than guessed.
Picture-to-word uses a verified image prompt and four distinct accepted
target-label options; word-to-picture uses a unique target-language prompt,
optional matching-locale speech, and four distinct verified image cues.
All displayed cues must decode and pass their exact asset hash before the
answer controls are enabled. Missing or failed cues support a penalty-free
skip. First attempts share the per-course recognition skill's due-date/XP
rules across the two modes so revisiting them cannot farm rewards. The
implementation is tested with synthetic reviewed fixtures and does not
approve any actual Pupilex lexical or visual asset.


## Reviewed six-pair memory matching

The visual-practice scope offers Memory match only if six distinct eligible
reviewed word-to-picture targets are available under its lesson/due/saved
filters. Each pair has one target-language label card and one verified picture
card, with twelve shuffled, face-down cards. Before the first move all six
signed picture byte hashes and bounded single-frame image decodes are checked.
Matching locks each pair, incorrect selections flip back, and moves/time and
completion are displayed. Each correct pair uses the same recognition skill's
first-attempt and due-date reward safeguard; failed or incomplete assets do
not award progress and can be skipped. Synthetic six-pair and corrupt-cue
tests establish the engineering path, not actual content approval.


## Reviewed Lightning practice

The visual practice scope offers a 60-second active-answer Lightning round
whose targets follow the same reviewed curriculum/saved/due filters. The
planner alternates safe picture-to-word and word-to-picture questions when
both are available, never repeating a sense in the same round. The monotonic
timer only runs while the current verified cues are ready and the app is
active. Asset loading, saving an answer and background time do not consume
the learner's answering window. A valid answer automatically advances after
brief feedback; missing cues may be skipped without penalty. A timeout
stops all further scoring, preserves previously recorded recognition
events, and shows attempts, correct answers and actual earned course XP.
Synthetic fixtures test the clock, mixed reviewed question selection and
auto-advance/timeout, without approving actual content or device performance.


## Reviewed illustrated dictionary browsing

The course header now exposes actual reviewed picture-dictionary pages
independently of graded scene exercises. A scene needs exact verified signed
dependency bytes, acquired/mapped status, explicit visual and rights approval,
and matching image revision. Graded approval is not required just to study
an otherwise reviewed page. Only approved lexemes in the chosen course are
shown. Reference-only galleries remain browsable without hotspots. The list
has verified small raster thumbnails and exact approved word counts; page
navigation stays visible while scrolling. Global page numbers preserve the signed catalog order rather than sorting topic-local page indices. The page list supports reviewed lesson selection and multilingual word search, with exact filtered counts. Decoded dimensions and exact
signed asset hashes are checked before interactive browsing. Numbered
hotspots and a keyboard/screen-reader reachable word list select the exact
sense, focus its image region respecting reduced motion, and open the shared
word card. If scene bytes fail validation the approved text list remains
available, but the interactive map is withheld. Studying a page does not
record a grade or XP. Synthetic signed, reference-only, and corrupt-asset
fixtures verify the engineering; no actual content is approved by this work.

## Reviewed offline opening experience

The actual verified-course opening path now uses an ocean-theme Pupilex
landing view with a clear selected language direction, exact approved word
and available illustrated-page counts, a primary picture dictionary action
(only when real reviewed pages exist), and direct Words, Guided learning and
Progress actions. Course preference is remembered locally without changing
learning progress. The bundled production configuration keeps language and
appearance choices in the app bar rather than a manual-vocabulary setup
form. Synthetic English/Bengali/Spanish course cards exercise direction
selection, page availability and dark 200% text layout; no unapproved
dictionary content or prior visual baselines are included or replaced.

## Reviewed flashcard self-review reminders

Database schema 3 adds a `flashcard_reviews` ledger keyed by local profile,
course direction and approved sense. Existing schema 1 and 2 data are
upgraded in place. Flashcards and reviewed word-card self-ratings update
only this reminder box and due time, while actual graded recognition,
production, listening, speech and scene events remain separate. A repeated
early "I know it" cannot advance the box; "Practice again" may deliberately
schedule a sooner review. Ratings show no grade or XP, and still count the
explicit study exposure. Export includes a distinct flashcard review section;
a confirmed selected-course reset clears only that course's reminders and
history.

The reviewed flashcard picker uses actual approved lexical scope, selected
lesson, due and saved-word filters, with a short round up to twenty cards.
Each card presents the source term (and an exact verified optional picture),
reveals the target before enabling its two self-ratings, and supports
matching-locale speech and reduced-motion reveal. The progress screen shows
flashcard due counts separately from graded skill mastery. Tests verify DB
migration, pending-course rejection, course isolation, no graded event or XP
from self-rating, and scoped card navigation. These engineering tests do not
independently approve dictionary content.

## Unified reviewed practice entry

The reviewed Words screen opens one activity menu instead of a crowded set
of overlapping controls. Guided learning, flashcards, picture quiz, find
the picture, scene hunt, memory match and Lightning display counts derived
from the approved course and mode-specific planner. Ineligible modes are
disabled, not replaced with unverified draft material. A selected visual
mode opens its own lesson/due/saved picker, without unrelated game buttons.
The reviewed picture dictionary remains independently accessible for study.
Synthetic fixtures check absent scenes, insufficient memory pairs, available
visual choices, actual route wiring and small-screen 200% text accessibility.

## Dedicated reviewed listening, typing and letter-tile rounds

The reviewed home and Words screen now share the Practice menu. Listening,
Type it and Letter tiles open separate lesson/due/saved review pickers and
resumable short rounds of up to ten eligible tasks. Each mode uses the
existing reviewed exercise planner, unique prompts and atomic guided
checkpoint/event validation. Listening requires successful target-locale
playback before an answer can be graded; typing respects target IME
composition and accepted variants; letter tiles use shuffled graphemes,
undo and correction and omit words with unusable tile arrangements.
Typing and tiles share production mastery and due scheduling, not duplicate
XP. A learner can skip unavailable cues without penalty.

Schema 4 adds a scoped checkpoint table, keyed by profile, course and
selected mode/lesson/filter. It preserves mixed guided sessions and prior
flashcard reminders, grades and bookmarks. A confirmed course reset removes
only its own checkpoints. Synthetic tests cover progress isolation,
real resume after reopening, unavailable/early exercises, and v1/v2/v3
migration. These checks do not approve actual translations or device voice.

## Dedicated reviewed speaking

Speak it is available from the same Practice menu when the reviewed course
contains unambiguous, speech-capable source prompts. The saved/due/lesson
picker counts and opens only eligible fresh or due speech exercises without
showing the target answer; other skill history cannot make a speech task
due. The word route opens with the target hidden, read-only transcript and
matching-locale microphone. The learner explicitly confirms a recognized
transcript before scoring; a failed or cancelled microphone is never an
answer. An explicit Type it fallback is shown only when approved production
is available, clears the transcript and uses the separate typing skill.
Reveal remains an ungraded option. Synthetic tests cover saved scope,
confirmed recognized speech, unavailable microphone with typed fallback and
remaining-word ordering. Actual Android permission and microphone acceptance
still require physical verification.

## Reviewed page state and accessible marker motion

Switching dictionary pages retains each page's exact selected approved sense
and its independent zoom/transformation in the current browsing session.
Returning to an illustrated page restores its view only after the matching
image frame has decoded; a reference gallery retains its own zoom without
creating word markers. View translations adapt proportionately to changed
viewport dimensions. Missing bytes still leave the reviewed vocabulary
list usable. A short, nonrepeating entrance or selection pulse on each
numbered hotspot is disabled completely under reduced-motion preferences.
Synthetic tests cover round-trip selected object and zoom, reference page
isolation, both motion preferences, exact word selection and corrupt-cue
fallback. No content review is implied.

## Reviewed profile, voice and feedback settings

The reviewed home presents a settings action for the selected course and a
greeting/avatar when the learner has supplied a profile. The settings route
edits persistent local profile, pronunciation speed/pitch, automatic
pronunciation, haptics and appearance, without exposing the legacy English
dictionary reset or claiming legacy XP as reviewed progress. The voice
sample is a real approved target lexeme in that course, with a matching
installed locale and a clear unavailable-voice fallback. Flashcards
pronounce only an explicitly revealed target when automatic pronunciation
is enabled; leaving the card stops voice playback. Study selection and
reviewed exercise feedback honor the shared haptic preference independently
of motion preference.

Synthetic tests verify persisted profile/voice settings, selected Bengali
voice, a small dark 200% settings layout, and flashcard sound/haptic
preferences. The existing 640×360 large-text navigation test now scrolls
the adaptive rail into view and checks the actual selected tab, rather
than treating a missed off-screen tap as a pass. These are engineering
checks, not physical Android voice, vibration, or TalkBack acceptance.

## Reviewed XP, daily goals, level and activity history

Reviewed Home and Progress use actual earned course-event XP and the existing
level formula and titles, never the legacy dictionary's XP. The profile's
daily target (30/60/100/150 presets and a previously chosen value) is synced
to the reviewed database; course achievements record the exact goal crossed
on that local calendar day in the same transaction as the reward. Changing
a goal can achieve today's real threshold but cannot fabricate or remove
historical goal days. Lowering a goal preserves an already achieved day;
raising the target changes the current XP fraction without erasing that
achievement. Profile activity streaks count actual local activity across
courses, whereas goal streaks and XP are course-specific. A flashcard
self-rating records activity only, never earned XP or a grade.

Schema 5 adds indexed event-date lookup, profile reviewed-goal preference
and per-course goal-day records. Migration preserves existing scores and
checkpoint data without inventing previous goals. Home refreshes the correct
course's real reward summary after course switching or route return;
Progress displays separate per-skill mastery, activity, a 14-day XP calendar
with today marked, and scoped export/reset. Synthetic tests cover goal change,
course isolation, migration, self-rated activity without XP, course-switch
display and settings persistence. Actual Android clock, installed voice,
content approval and device acceptance are still required.

## Reviewed daily word, daily challenge and mixed lesson rounds

The home presents a stable word of the local calendar day, rotating through
each signed course's actual approved word order without borrowing unreviewed
terms. Its verified thumbnail when available, exact source/target terms,
matching-locale speaker and word card are independent of grades. The home
refreshes at local midnight or when brought back to the foreground. No
speech cue is played without an explicit speaker action.

Daily challenge selects at most ten unique eligible reviewed senses across
recognition, listening and production, giving oldest due tasks priority then
rotating through valid fresh skills. A smaller course produces an explicit
shorter round instead of fabricated or duplicate questions. Each daily
round has its own local-day checkpoint, separate from mixed guidance, other
focused modes and other courses. Once completed it cannot be restarted for
repeated rewards that same day. Mixed practice also supports the lesson,
saved and due filters in the practice hub. Synthetic tests cover local-day
rotation, actual target voice and word route, course home action wiring,
unique mixed round and persisted daily checkpoint. Real content approvals
and physical-device clock/voice checks still apply.

## Guided and mixed cue safety

Guided, focused and daily recognition now require a digest unique among
the actual approved senses before using a picture as a graded prompt.
If a shared digest is detected, the planner may use unambiguous approved
source text instead; if neither identifies one sense, no recognition task
is generated. Existing saved checkpoints revalidate their exact cue and
stored distinct answer choices before grading against the current reviewed
catalog. A revoked/ambiguous prompt is skippable without penalty rather
than recording a false score. Study access is unaffected. Synthetic duplicate
digest and resumed checkpoint tests exercise both rejection and safe fallback.

## Reviewed lesson library and scoped practice

The reviewed home opens the signed curriculum's actual lesson order and
objectives rather than an assumed inherited unit taxonomy. Lesson cards
display exact available approved words, studied/mastered counts, matching
illustrated-page counts and an optional verified thumbnail. The selected
lesson opens a word list whose indexed search and saved filter intersect
the lesson's approved sense IDs; verified thumbnails and existing skill
mastery are shown. Picture dictionary browsing opens with the matching
lesson filter and reference galleries remain available from the global
dictionary route.

Practice menus calculate actual mode eligibility in the selected lesson and
open focused, visual, scene, flashcard and speaking pickers pre-scoped to it.
Teach-first guided practice uses a separate lesson checkpoint and scopes
its selected tasks rather than modifying the global mixed or daily rounds.
The Lightning count is the exact bounded union of eligible distinct visual
questions without planning the same set twice. Synthetic split-lesson tests
verify actual mode counts, exact lesson navigation, scoped Words and the
selected practice picker. Taxonomy/content acceptance is not implied.

## Actionable reviewed due, weak and saved lists

Course progress exposes exact eligible due-skill rows and their distinct
sense IDs, independently from weak (wrong history with a low current box)
and saved words. Unavailable reviewed capability is still counted as
blocked rather than offered as a score. Home presents actual due skills and
words, a direct due-list action, and resumes the existing incomplete mixed
guided session instead of replacing it. The zero-due action is disabled;
blocked due counts remain visible. Progress links actual saved/weak/due lists
and refreshes after returning.

Words can filter to actual stored saved or reviewed weak/due senses, intersect
the selected signed lesson, search and paginate, keep the header scrollable
on compact screens, and use verified thumbnails. A due-word practice action
opens a resumable mixed exercise explicitly scoped to that sense and due
skill, or the approved speech/word/scene path when appropriate. Previous
lesson/mode checkpoints keep their existing scope keys. Synthetic tests
cover actual due/weak distinction, single-sense review, filtered saved/weak
lists, exact progress action and home due/resume routing. Content and actual
Android acceptance remain separate.

## Reviewed guided round rewards

Reviewed guided, focused, mixed and daily rounds retain the original
first-attempt reward formula without mixing bonuses into skill mastery:
10 base XP for an eligible first correct response, 5 additional XP on each
third consecutive first correct response, and 20 for a perfect completed
round of at least five graded questions. Incorrect or skipped initial
prompts break the combo; retries never earn another reward. The session
checkpoint persists the combo and exact resulting XP, with the current
combo visible and final summary including the earned total.

Schema 6 records separately keyed combo/perfect bonus events and actual
completed reviewed round metadata. A reward claim is independently checked
against the previous CAS checkpoint and actual distinct first-attempt
events inside the same database transaction. A replay cannot award XP
again; a perfect bonus requires all planned graded questions to have
eligible earned attempts, not just a UI success counter. XP totals, calendar,
daily goal crossings and scoped progress export/reset include the earned
bonus ledger without altering recall boxes. Migration preserves existing
scores and goals, creates no historical bonus/session result, and defaults
old checkpoints to a fresh combo. Synthetic tests cover concurrent third
answers, perfect-round bonus, broken combo and retry, migration and the
original guided course regression. Actual content/device acceptance remains.

## Offline course selection and practice

The bundled study edition has three course defaults. Select English to
Bengali, Bengali to English or English to Spanish on the profile page,
Home or Practice. A course default is independent of the interface locale,
a picture-only reading bookmark and temporary changes within a game.
An existing language bookmark supplies the initial default on upgrade.

Home and topic Learn start five-word discovery followed by recall. Flashcards,
mixed practice and the daily challenge use the selected language pair.
The daily round prioritizes up to five due words, two weak words and three
new words, filling available places without repeating IDs. A day, lesson,
flashcard scope and mixed scope have separate checkpoints. Reopening a
round checks word identities, source and target revisions, scope, phase,
step and pending retries. Text clues keep practice usable without audio.
Only a successfully played listening prompt can create a listening reminder.

The offline goal counts distinct practiced words per local day and course.
The four onboarding presets correspond to 3, 6, 10 or 15 words. Existing
English XP and approved course achievements stay separate. A self-rating
updates a reminder. It cannot award XP, promote mastery or approve content.
Course progress opens each review skill, exports a local count summary, and
allows a confirmed reset for the selected course. Saved dictionary words,
other courses, reading bookmarks and profile settings are preserved.
Typed answers and transcripts are excluded from these records.

Run the public regression tests in test/v3_study_round_test.dart and
test/v3_private_preview_test.dart. The full offline corpus tests require
the owner-private staging copy and the exact index pin. Keep the dictionary,
private review records, package keys and compiled APK out of version control.
