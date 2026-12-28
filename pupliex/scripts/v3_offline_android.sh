#!/usr/bin/env bash
# Owner-local, ARM64, development signing. Never publish this output.
set -euo pipefail
umask 077
if (( $# != 3 )); then
  echo "Usage: bash scripts/v3_offline_android.sh SOURCE_JSON CHECKPOINT_DIRECTORY NEW_APK" >&2
  exit 2
fi
source_json=$(realpath "$1")
checkpoint=$(realpath "$2")
out=$(realpath -m "$3")
repository=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
[[ -f "$source_json" && -d "$checkpoint" && "$out" == *.apk && ! -e "$out" && ! -L "$3" ]]
case "$out" in "$repository"/*) echo 'Choose an output outside Git.' >&2; exit 2;; esac
for tool in flutter python3 magick sha256sum; do command -v "$tool" >/dev/null; done
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
git -C "$repository" archive HEAD pupliex | tar -x -C "$scratch"
cd "$scratch/pupliex"
flutter pub get
python3 scripts/v3_phase_g_preview.py --source "$source_json" --checkpoint "$checkpoint"
mkdir "$scratch/webp"
words=assets/generated_words
find "$words/bundled" -maxdepth 1 -name '*.png' -print0 |
  xargs -0 -r -n 16 -P 3 magick mogrify -limit thread 1 -path "$scratch/webp" -strip -quality 82 -define webp:method=5 -format webp
find "$words" -maxdepth 1 -name 'private-*.png' -print0 |
  xargs -0 -r -n 2 -P 2 magick mogrify -limit thread 1 -path "$scratch/webp" -strip -quality 85 -define webp:method=5 -format webp
python3 scripts/v3_compact_offline.py "$scratch/webp"
python3 scripts/check_generated_rasters.py
index=$(sha256sum "$words/private-scenes.json" | cut -d' ' -f1)
pin="--dart-define=PUPILEX_OFFLINE_INDEX=$index"
flutter test --no-pub "$pin" quality_tests/v3_bundled_study_test.dart \
  quality_tests/v3_corrected_corpus_test.dart quality_tests/v3_private_glossary_test.dart \
  quality_tests/v3_private_pages_test.dart
flutter build apk --no-pub --profile --target-platform android-arm64 "$pin"
apk=build/app/outputs/flutter-apk/app-profile.apk
python3 - "$apk" "$index" <<'PY'
from hashlib import sha256
from pathlib import Path
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as z:
    prefix = 'assets/flutter_assets/'
    index = z.read(prefix + 'assets/generated_words/private-scenes.json')
    if (z.testzip() or sha256(index).hexdigest() != sys.argv[2]
            or sys.argv[2].encode() not in z.read('lib/arm64-v8a/libapp.so')):
        raise SystemExit('APK integrity check failed')
    for path in [Path('assets/data/pupilex.json'), *Path('assets/generated_words').rglob('*')]:
        if path.is_file() and path.suffix in {'.webp', '.png', '.json'}:
            if z.read(prefix + path.as_posix()) != path.read_bytes():
                raise SystemExit('APK asset mismatch')
PY
(set -o noclobber; cat "$apk" > "$out")
sha256sum "$out"
