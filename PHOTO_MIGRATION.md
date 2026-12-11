# Pupilex licensed photograph migration — pilot, not release

Policy review: December 11, 2026. Google Play permits photographs, subject to intellectual property, appropriate content and (if children are included in the audience) Families requirements. Bundled assets do not require access to a user's photo library. See:
- https://support.google.com/googleplay/android-developer/answer/19029379
- https://support.google.com/googleplay/android-developer/answer/9888072
- https://support.google.com/googleplay/android-developer/answer/9893335
- https://support.google.com/googleplay/android-developer/answer/15800983

## Pilot
Three source photographs were visually inspected and their CC0 file-page declarations checked: grapes, bananas and apple. Author, pinned source page, original checksum and license are recorded in pupliex/scripts/photo_sources.json. Credits: MartinThoma (grapes), Pdpics.com (bananas), mali maeder (apple). CC0 deed: https://creativecommons.org/publicdomain/zero/1.0/. Local derivative: resize and metadata removal.

From pupliex, run `python -m pip install Pillow`, then `python scripts/install_study_photos.py`, then `flutter pub get` and `flutter run`. The downloader verifies each original checksum, removes EXIF and re-encodes JPEGs. Files are bundled through existing assets/data/ registration. Runtime makes no image requests. If an image is absent or cannot decode, the original drawing remains. The private vocabulary installation and progress are unchanged. No photo binaries have been committed in this pilot; local download and device validation are required.

The topic study cards, details, word list and collection previews prefer the three photos. Existing visual quiz and scene interactions stay on their original renderer until a complete, balanced, reviewed photo set is available. New photos must not automatically become graded question content.

## Release gates
- Current baseline: 580 vector IDs in 24 topics out of 2,786 vocabulary entries. Pilot: 3 source photos, not 580 replacements.
- Add only source-specific, licensed, unambiguous, age-appropriate photographs; record creator, source, license, hash, edits and review.
- Do not source from random Google Images, book scans, watermarked stock, or unidentified people. Review depicted trademarks and other rights separately.
- For abstract terms, quantities, colors and interactive scenes, use accurate photos of real examples where meaningful, and retain clear educational diagrams where a literal photograph would misteach. Scene redesign and photo-based grading require separate review.
- A photo license does not authorize redistributing the extracted Oxford dictionary text, selection or arrangement. Confirm necessary rights or independently author the public vocabulary before publication.
- Verify app audience, privacy disclosures, content ratings, all required CI checks, actual Android device behavior and asset credits. APK remains manual-only. No full Play approval claim.
