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
for tool in flutter python3 magick sha256sum git; do command -v "$tool" >/dev/null; done
python3 -c 'import PIL, numpy' || { echo "Install Pillow (WebP support) and numpy for the private runtime variants." >&2; exit 2; }
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
git -C "$repository" archive HEAD pupliex | tar -x -C "$scratch"
cd "$scratch/pupliex"
flutter pub get
python3 scripts/v3_phase_g_preview.py --source "$source_json" --checkpoint "$checkpoint"
python3 scripts/v3_adaptive_scene_variants.py > "$scratch/adaptive-scene-metrics.json"
python3 - "$scratch/adaptive-scene-metrics.json" <<'PYMETRIC'
import json, sys
data = json.load(open(sys.argv[1]))
print(f"Context variants: {data['applied']}/{data['contexts']}; "
      f"{data['sceneBytesBefore']} -> {data['sceneBytesAfter']} bytes "
      "(staged assets, not installed size).")
PYMETRIC
mkdir "$scratch/webp"
words=assets/generated_words
find "$words/bundled" -maxdepth 1 -name '*.png' -print0 |
  xargs -0 -r -n 16 -P 3 magick mogrify -limit thread 1 -path "$scratch/webp" -strip -quality 82 -define webp:method=5 -format webp
python3 - "$words" <<'PYMAP' |
import json, sys
from pathlib import Path
base = Path(sys.argv[1])
for row in json.loads((base / 'private-scenes.json').read_bytes())['pages']:
    if row['kind'] == 'topic-map' and row['format'] == 'png':
        sys.stdout.buffer.write(str(base / ('private-' + row['sha256'] + '.png')).encode() + b'\0')
PYMAP
  xargs -0 -r -n 2 -P 2 magick mogrify -limit thread 1 -path "$scratch/webp" -strip -quality 85 -define webp:method=5 -format webp
python3 scripts/v3_compact_offline.py "$scratch/webp" --preserve-context-scenes
python3 scripts/check_generated_rasters.py
index=$(sha256sum "$words/private-scenes.json" | cut -d' ' -f1)
pin="--dart-define=PUPILEX_OFFLINE_INDEX=$index"
flutter test --no-pub -j 1 --timeout 270s "$pin" --dart-define=PUPILEX_RUNTIME_SCENE_VARIANTS=true \
  quality_tests/v3_bundled_study_test.dart quality_tests/v3_corrected_corpus_test.dart \
  quality_tests/v3_private_*test.dart quality_tests/v3_full_private_navigation_test.dart
flutter build apk --no-pub --profile --target-platform android-arm64 \
  --build-name 0.1.2 --build-number 3 "$pin"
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
