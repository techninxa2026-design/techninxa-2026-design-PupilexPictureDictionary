# Phase 8 — Android build and release

This is the existing Android app, not a newly generated scaffold. Package com.cytech.pupliex, Java activity, Flutter SDK constraint, Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.0 and Flutter-managed compile/min/target SDK values are preserved. Do not run flutter create over this project. All previously written tests remain.

## Local setup

From repository root:
```powershell
git fetch origin
git switch feat/pupilex-app
git pull --ff-only origin feat/pupilex-app
cd pupliex
powershell -NoProfile -ExecutionPolicy RemoteSigned -File scripts/bootstrap.ps1 -ResourceZip "C:/path/to/pupilex_project.zip"
flutter run
```
Linux/macOS:
```sh
cd pupliex
bash scripts/bootstrap.sh /path/to/pupilex_project.zip
flutter run
```
The scripts require Flutter and Python 3. They copy only the expected dictionary JSON and 168 WebP files, validate the resource counts and file signatures, then run dependency resolution, analysis and tests. They do not copy any other files from the ZIP. Existing local approval manifests are not modified. Run flutter doctor -v before setup if the Android toolchain is missing.

## Android microphone and TTS
The main manifest declares RECORD_AUDIO and INTERNET, an optional microphone feature, and TTS/RecognitionService queries. The app requests on-device recognition and handles absence/denial; actual offline voice and recognition support depend on the installed Android services. INTERNET is included for plugin compatibility, not a Pupilex backend. No application-level recording is saved. Do not claim a particular device service never transmits data without verifying it. Current Flutter documentation supports Android API 24 or later; the project uses flutter.minSdkVersion rather than lowering or overriding it. Check the merged manifest for the actual build's minimum SDK.

## Branding
Original native vector icon resources, including an API 26+ adaptive icon and legacy vector, are already wired in. No launcher plugin is needed. Optional high-resolution PNG exports: python -m pip install Pillow; python scripts/generate_icons.py. The files appear in branding/generated.

## Signing
Never publish a debug-signed release. Generate an upload key only if this app has no existing signing identity. If already distributed, reuse the appropriate existing key or Play upload-key process.
```sh
keytool -genkeypair -v -keystore pupilex-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias pupilex
```
Keep the keystore outside the repo and back it up securely. Copy android/key.properties.example to android/key.properties and set the four values locally. Use absolute forward-slash paths on Windows. Passwords must not be committed or pasted in chat. Gradle checks the local key file and refuses release pre-build without complete credentials; debug builds remain unsigned by the release key.

## Export (from pupliex, with authorized resource pack installed)
```sh
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release --split-per-abi
flutter build appbundle --release
```
APK paths: build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk, app-arm64-v8a-release.apk, app-x86_64-release.apk. AAB: build/app/outputs/bundle/release/app-release.aab. For a single sideload APK use flutter build apk --release instead. Split APKs reduce per-device binary size; illustrations remain in every APK. Use the AAB for Play delivery. Inspect APK size before removing features or changing compression. Optional --obfuscate --split-debug-info=/secure/path is not DRM; retain symbols securely. Verify release signature using Android SDK apksigner verify --verbose --print-certs <apk>. Increase pubspec version code for each published update.

The public CI build deliberately contains no original book data or illustration pack. It cannot validate a complete dictionary APK, device microphones, or private release signing. Do not distribute the authorized resource pack or bundled APK without appropriate rights. Phase 9 is the full engineering audit.

Official references: https://docs.flutter.dev/deployment/android ; https://pub.dev/packages/speech_to_text ; https://developer.android.com/develop/ui/compose/system/icon_design_adaptive
