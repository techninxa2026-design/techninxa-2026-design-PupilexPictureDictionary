# Pupilex Flutter application

## Test the standalone Android app

Install the single owner-built APK on an ARM64 Android phone running Android 7.0 or later. Open **Pupilex**, complete onboarding and start studying. The dictionary is already inside the app, including all 3,347 pictures, the Bengali and Spanish meanings and all 168 pages. No file import, account or network connection is needed for dictionary access. Speech availability depends on voices and recognition services on the phone.

- **Home → Practice the whole dictionary** opens 390 short sets. Choose picture first, English → Bengali, Bengali → English or English → Spanish. Search in all three languages, filter saved words, reveal answers, listen and repeat. Ordinary sets remember your place independently in each direction.
- **Library → topic → Page preview** opens the illustrated page or topic map with selectable regions.
- **Practice** includes picture quiz, find the picture, scene hunt, memory match and timed true/false as unscored activities when the private dictionary is present. Existing graded activities retain their own eligibility rules.

The test package uses `com.cytech.pupliex.preview.offline`. It can coexist with previous installations and keeps its own progress. Keep this build private while language, artwork and rights reviews are pending.

## Build from a private checkpoint

The build machine needs Flutter 3.50.2, JDK 17, the Android SDK, Git, GNU coreutils, Bash, ImageMagick 7, Python 3.12 and Pillow. From the repo root on `development/v3-phase-g-complete-content`, run the following with absolute paths to the authorized source and the extracted review directory.

```sh
bash pupliex/scripts/v3_offline_android.sh \
  /private/pupilex_corrected.json /private/checkpoint /private/Pupilex-Offline.apk
```

The script builds the committed revision in a temporary archive. Use a new output path outside Git. It validates the source, prepares the images, checks first launch and study activities, builds a profile APK and compares the packaged assets to the staged files. The original artwork and checkpoint stay untouched. A clean checkout alone contains only public development fixtures and artwork.

See [Phase G](docs/V3_PHASE_G.md) for the coverage and outstanding review work. See the [repository README](../README.md) for credits and copyright conditions and [Android export](../PHASE8_ANDROID.md) for production signing.
