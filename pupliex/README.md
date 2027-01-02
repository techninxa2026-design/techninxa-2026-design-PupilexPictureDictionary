# Pupilex Flutter application

## Test the standalone Android app

Install the single owner-built APK on an ARM64 Android phone running Android 7.0 or later. Open **Pupilex**, complete onboarding and start studying. The dictionary is already inside the app, including all 3,347 pictures, the Bengali and Spanish meanings and all 168 pages. No file import, account or network connection is needed for dictionary access. Speech recognition uses Android 12+ dedicated on-device recognition only. It requires an available local model in the selected language and permission; otherwise use text self-checks. Text-to-speech voices depend on the device.

- Choose English to Bengali, Bengali to English or English to Spanish on the profile page, Home or Practice. The interface language has its own selector. Home and the middle Learn button open the same resumable lesson with up to five new words followed by recall. Daily challenge, mixed practice and flashcards each remember their place.
- **Home → Full picture dictionary** opens 390 short sets. Choose picture first, English → Bengali, Bengali → English or English → Spanish. Search in all three languages, filter saved words, reveal answers, listen and repeat. Ordinary sets remember your place independently in each direction.
- **Library → topic → Page preview** opens the illustrated page or topic map with selectable regions.
- **Practice** includes picture quiz, find the picture, scene hunt, memory match and timed true/false as unscored activities when the private dictionary is present. Each visual mode follows the selected study direction, uses distinct target labels for choices and memory pairs, and skips ambiguous scene prompts while keeping those entries available for reading. Existing graded activities retain their own eligibility rules.
- The weekly strip, unit cards, topic paths and Progress tab show words practiced in the selected course. Tap a day in the two-week calendar to inspect the count. Expand Unit progress to jump to a unit. Repeating a word on the same day counts once toward that day's goal. The separate English review is available when English reviews are scheduled.
- **Progress → Course self-check progress** separates the three learning directions and four private reminder skills. Draft self-ratings never count as reviewed mastery.

The default test package uses `com.cytech.pupliex.preview.offline`. It is separate from the normal app. An update to this same preview package requires the same signing key; do not uninstall a previous preview if you need to preserve its progress. For a separate install, set `ORG_GRADLE_PROJECT_pupilexOfflinePlus=true` when running the build script. The resulting Pupilex Plus package uses `com.cytech.pupliex.preview.plus` with independent local storage. Keep this build private while language, artwork and rights reviews are pending.

## Build from a private checkpoint

The build machine needs Flutter 3.50.2, JDK 17, the Android SDK, Git, GNU coreutils, Bash, ImageMagick 7, Python 3.12, Pillow with WebP support, and numpy. From the repo root on `development/v3-phase-g-complete-content`, run the following with absolute paths to the authorized source and the extracted review directory.

```sh
bash pupliex/scripts/v3_offline_android.sh \
  /private/pupilex_corrected.json /private/checkpoint /private/Pupilex-Offline.apk
```

The script builds the committed revision in a temporary archive. Use a new output path outside Git. It validates the source, prepares the images, checks first launch and study activities, builds a profile APK and compares the packaged assets to the staged files. Contextual runtime rasters use a maximum width of 1,600 pixels, proportional Lanczos resizing and WebP candidates with exact resized alpha and PSNR of at least 34 dB against the resized source (lossless fallback when needed). The stage keeps smaller originals and leaves reference galleries unchanged. The runtime-page test uses an explicit pinned preview-only flag; the normal master-page test still requires contextual master images at least 2400 px wide. Word compaction preserves the exact alpha channel as well as dimensions. This is a runtime-size measurement, not visual review or physical-device acceptance. The original artwork and checkpoint stay untouched. A clean checkout alone contains only public development fixtures and artwork.

See [Phase G](docs/V3_PHASE_G.md) for the coverage and outstanding review work. See the [repository README](../README.md) for credits and copyright conditions and [Android export](../PHASE8_ANDROID.md) for production signing.
