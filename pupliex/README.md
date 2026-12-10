# Pupilex – Picture Dictionary

Android-first Flutter vocabulary learning app by Cytech Engineering. Offline local study, adaptive review, bookmarks, search, native pronunciation, original source PDF import and zoom, and multiple generated exercises.

## Run on Android
Install Flutter stable (Dart 3.13.5 or compatible) and Android Studio/SDK. From the repository root:
```sh
cd pupliex
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run
```
The existing Android platform scaffold and application ID com.cytech.pupliex are preserved.

For the PDF, copy your own authorized 181-page Oxford Picture Dictionary file to the phone, then import it from the app. The source is not distributed in this public repository. Page links use physical PDF pages (1-based), not the printed page numbers.

## Content status
The catalog links the 168 illustrated lesson pages (PDF 11–178) and includes 2318 curated vocabulary entries across all 168 illustrated pages. Learners can add words to any lesson. The app now includes 59 preset illustration regions, a zoomable tap-to-discover scene, category matching, a 50 XP daily goal and a persistent study streak. Seed spelling and coverage are not a complete editorial transcription; picture-level crops are provided only for selected examples requiring device-level crop verification. Use a word's overflow menu → Link an object picture to select a region of the source page and add it to picture practice. No paid API, account, advertisements, or cloud database is required. Device TTS needs an installed English voice; availability and offline behavior depend on the device.

## Learning research
- Mobile vocabulary learning meta-analysis: https://www.cambridge.org/core/journals/recall/article/metaanalysis-on-mobileassisted-vocabulary-learning-do-mobile-applications-help/79C8F00E48D521ED3BCFE0625B5549F3
- Word-picture pretesting and corrective feedback: https://doi.org/10.1186/s41235-026-00708-y
- Retrieval and spaced practice: https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/abs/review-of-laboratory-studies-of-adult-second-language-vocabulary-training/18F0A5D1FFC829CE05931B2EEE83124A

## Release gate
Run analysis, unit and widget tests, then test PDF import with the actual scan, TTS, quizzes, persistence, accessibility, and small-screen layout on physical Android hardware. No production-readiness claim until verified. Use a licensed or original art/content pack before public distribution of the source illustrations.
