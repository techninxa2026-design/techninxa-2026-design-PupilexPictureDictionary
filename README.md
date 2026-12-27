# Pupilex — Picture Dictionary

> **V3 development branch**. Run `flutter pub get` and `flutter run` inside `pupliex/` for the ungraded offline samples. The three directions cover 100 concepts in 30 lessons. For the private, corrected 3,347-entry dictionary and 168 interactive draft pages see [Phase G](pupliex/docs/V3_PHASE_G.md). Keep that build and its inputs private. Production content approval is pending.
>
> The following resource-pack instructions and counts describe the older 2,786-entry edition.

An Android-first, offline-oriented English vocabulary learning app by Cytech Engineering. The Flutter project lives in `pupliex/` (existing folder and package spelling retained). Application ID: `com.cytech.pupliex`.

## Features

- Four tabs: Home, Library, Practice, Progress; onboarding, search, bookmarks and personalization.
- Explore 12 units, 128 topics, 2,786 extracted vocabulary entries and 168 illustrated pages when the authorized local resource pack is installed.
- Zoomable scenes, 2,023 extracted hotspots, normal/slow pronunciation, vocabulary list and page navigation.
- Flashcards, picture quiz, find the picture, listening, letter tiles, typing, scene hunt, timed true/false, memory match, spoken-word text matching, smart review, daily challenge, plus mixed practice.
- Leitner-style spaced review, first-attempt XP, mistake retries, daily goals, streaks and 13 badges.
- Light/dark/system themes, reduced-motion support and local preferences. No mandatory account, cloud database or paid API.

Visual grading is disabled until individual pictures are reviewed and approved; memory match requires six distinct reviewed pictures. Speech recognition requests on-device English recognition and compares recognized text, not phonetic pronunciation. Missing voices or images can be skipped without penalty. The extracted dataset is not a complete or editorially verified transcription.

## Setup — four commands

Prerequisites: Flutter 3.50.2 (CI toolchain), Android SDK, JDK 17, Python 3, an Android device/emulator, and your authorized `pupilex_project.zip` resource pack. Run from the repository root after checking out the desired branch.

Windows PowerShell:
```powershell
cd pupliex
python scripts/install_resources.py "C:/path/to/pupilex_project.zip"
flutter pub get
flutter run
```

Linux/macOS:
```sh
cd pupliex
python3 scripts/install_resources.py /path/to/pupilex_project.zip
flutter pub get
flutter run
```

The existing scaffold is ready; do not run flutter create over it. For setup plus analysis and tests use scripts/bootstrap.ps1 or scripts/bootstrap.sh. On Windows, use py -3 instead of python if needed. A clean public checkout intentionally shows the resource-setup screen until the pack is installed and the app rebuilt. The app does not import a PDF at runtime in this version.

## Screenshots

Device screenshots are not yet available. Capture the Home dashboard, Library, interactive topic scene, practice and results, progress/settings in light and dark modes after testing a build with authorized resources. Do not publish screenshots containing copyrighted artwork without permission. Earlier UI concepts are not APK screenshots.

## Data pipeline

Original authorized source PDF → local extraction/OCR and hotspot mapping (supplied resource pack) → validated JSON and compressed WebP → Flutter asset repository → practice engine and local progress store.

The supplied ZIP contains `repo/assets/data/pupilex.json` and 168 WebP illustrations. The installer validates counts, duplicate IDs and WebP signatures before copying only expected files. The application validates relationships and asset availability. The local pack test additionally decodes each illustration and verifies dimensions.

To enable graded visual games, create a local `pupliex/assets/data/approved_pictures.json`:
```json
{"version":1,"approvedWordIds":[]}
```
Add exact IDs only after verifying the hotspot, crop and full scene for correctness, ambiguity and visible answer leakage. Keep this manifest local. See [Phase 6](PHASE6_EXPLORER.md). No bulk approval has been performed.

## Engineering and testing

```sh
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
```
Run inside pupliex. GitHub Actions checks analysis, tests and the debug Android build without original assets or private signing keys. The full local resource test is intentionally skipped when the pack is absent. Informational material.dart deprecation remains documented in the audit; no change to SDK or application identity was made. The older PDF-import implementation is not the active app entry point.

- [Android setup, signing and APK/AAB export](PHASE8_ANDROID.md)
- [Engineering audit](PHASE9_AUDIT.md)
- [Final integration and release gate](PHASE10_RELEASE.md)

## Credits and copyright

Application code and original owl/book branding: Cytech Engineering. Source reference: *The Oxford Picture Dictionary*, Norma Shapiro and Jayme Adelson-Goldstein, Oxford University Press (1998), supplied by the user. The original illustrations and dictionary text remain subject to the publisher's rights. No license to redistribute the book is granted by this repository. Use only authorized local resources and obtain appropriate rights before public distribution, including APKs containing those assets. This app is not an official Oxford University Press product. No open-source license is asserted for the application code unless its owner supplies one. Third-party packages have their own licenses.
