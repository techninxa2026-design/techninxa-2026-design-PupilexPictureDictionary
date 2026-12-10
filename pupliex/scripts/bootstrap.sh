#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ $# -ne 1 ]]; then
  echo "Usage: bash scripts/bootstrap.sh /absolute/path/pupilex_project.zip" >&2
  exit 2
fi
pack="$(realpath "$1")"
command -v flutter >/dev/null || { echo 'Flutter SDK is required.' >&2; exit 1; }
command -v python3 >/dev/null || { echo 'Python 3 is required.' >&2; exit 1; }
cd "$root"
test -f android/app/build.gradle.kts && test -f lib/main.dart || { echo 'Existing Pupilex scaffold required.' >&2; exit 1; }
python3 scripts/install_resources.py "$pack"
flutter pub get
flutter analyze --no-fatal-infos
flutter test
echo 'Setup complete. Run flutter run or follow PHASE8_ANDROID.md for signed builds.'
