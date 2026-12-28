# Pupilex Flutter application

## Test the full dictionary on Android

Use Flutter 3.50.2, JDK 17, an Android SDK and a connected phone or emulator. From the repository root on `development/v3-phase-g-complete-content`, run

```sh
cd pupliex
flutter pub get
flutter run --debug --dart-define=PUPILEX_DEVICE_TEST=true
```

This opens **Pupilex Dev** in its own Android installation. Keep the same flag and local debug signing key on later runs. Your existing Pupilex installations and their progress stay separate.

Save the owner-provided `Pupilex_22.pxstudy` on the phone. Choose **Import dictionary** once and complete onboarding. The dictionary reopens offline. The private file stays outside Git. Without the file, use **Explore sample lessons** or **Explore illustrated scenes**.

- **Home → Practice the whole dictionary** opens 390 short sets. Choose picture first, English → Bengali, Bengali → English or English → Spanish. Search in all three languages, filter saved words, reveal answers, listen and repeat. Ordinary sets remember your place independently in each direction.
- **Library → topic → Page preview** opens the illustrated page or topic map with selectable regions.
- **Practice** includes picture quiz, find the picture, scene hunt, memory match and timed true/false as unscored activities when the private dictionary is present. Existing graded activities retain their own eligibility rules.

See [Phase G](docs/V3_PHASE_G.md) for content counts, tests, file integrity and approval status. Use this development build privately.

See the [repository README](../README.md) for the current features, local resource installation, testing, credits and copyright conditions. See [Android export](../PHASE8_ANDROID.md) for signing and builds. The original PDF is not imported at runtime by this version.
