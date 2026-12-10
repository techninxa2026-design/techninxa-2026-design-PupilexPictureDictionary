# Phase 2 — Pupilex foundation

The existing `pupliex/` Android project, SDK constraint and Java package are preserved. This development branch is intentionally separate from main. It uses the uploaded core schema and Provider. The full application and learning engine are completed in later phases.

## Local setup (Windows PowerShell, from repository root)

```powershell
git fetch origin
git switch feat/pupilex-app
git pull --ff-only origin feat/pupilex-app
$sourceZip = "C:\path\to\pupilex_project.zip"
$temp = Join-Path $env:TEMP ("pupilex-" + [guid]::NewGuid())
Expand-Archive -LiteralPath $sourceZip -DestinationPath $temp
Copy-Item -LiteralPath "$temp\repo\assets\data\pupilex.json" -Destination ".\pupliex\assets\data\pupilex.json"
Copy-Item -Path "$temp\repo\assets\art\*.webp" -Destination ".\pupliex\assets\art\"
Remove-Item -LiteralPath $temp -Recurse
Set-Location pupliex
flutter pub get
flutter analyze
flutter test
flutter run
```

Replace the ZIP path with its actual location. If the Git branch is not already local, use `git switch --track origin/feat/pupilex-app` instead.

## Asset and test policy

The original extracted vocabulary and 168 images are intentionally ignored in this public repository. They are supplied locally by the uploaded ZIP. With no source pack, the app shows a setup error rather than fake vocabulary. The fixture tests still run in public CI; the full resource-pack test explicitly skips without the local JSON. On a device with the authorized pack, the library is available without importing the PDF. The original image labels and hotspot accuracy still require review; no graded visual exercise is exposed by this foundation.

The older progress data remains in its original keys; this branch uses a new state key (pupilex.v1.state) and does not silently migrate incompatible old word IDs. Future migration needs an explicit mapping. Phase 3 finalizes spacing, XP and badges; the current shell exposes browse, audio, bookmarks and appearance only. Phase 6 replaces the foundation navigation with the full four-tab experience.

The optional voice and microphone behavior needs device verification. Current public CI cannot verify the real asset pack and must not be used to distribute the copyrighted images.
