"""Index already encoded WebP assets in a disposable, staged Android build."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
from pathlib import Path

from PIL import Image


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def save(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, separators=(',', ':')), encoding='utf8')


def assert_disposable(root):
    # A Git worktree may use an indirection file. Never touch it. Empty
    # read-only sandbox placeholders are not repositories, but still verify
    # Git discovery itself fails before allowing a staged archive.
    for parent in (root, *root.parents):
        marker = parent / '.git'
        if marker.is_symlink() or marker.is_file() or (
                marker.is_dir() and any(marker.iterdir())):
            raise ValueError('Use a disposable git archive outside the checkout')
    found = subprocess.run(['git', '-C', str(root), 'rev-parse', '--is-inside-work-tree'],
                           capture_output=True, check=False)
    if found.returncode == 0:
        raise ValueError('Use a disposable git archive outside the checkout')


def assert_staged_paths(root, *paths):
    for path in paths:
        if not path.is_relative_to(root) or not path.resolve().is_relative_to(root):
            raise ValueError('Refusing symlinked staged assets')
        current = path
        while current != root:
            if current.is_symlink():
                raise ValueError('Refusing symlinked staged assets')
            current = current.parent


def compact(root, converted, *, preserve_context_scenes=False):
    assert_disposable(root)
    base = root / 'assets/generated_words'
    images = base / 'bundled'
    index = base / 'private-scenes.json'
    manifest = images / 'manifest.json'
    assert_staged_paths(root, base, images, index, manifest,
                        base / 'private-glosses.json', root / 'assets/data/pupilex.json')
    catalog = json.loads(index.read_bytes())
    words = json.loads(manifest.read_bytes())
    if (catalog['mode'] != 'development-preview' or catalog['gradedEligibility'] is not False
            or words['status'] != 'development-preview'
            or catalog['wordManifestSha256'] != digest(manifest)
            or catalog['glossarySha256'] != digest(base / 'private-glosses.json')
            or catalog['sourceSha256'] != digest(root / 'assets/data/pupilex.json')):
        raise ValueError('Expected freshly staged private assets')

    replacements = []
    for page, rows in [(False, words['entries']), (True, catalog['pages'])]:
        for row in rows:
            if page and (row['format'] != 'png' or row['kind'] == 'reference-gallery'
                         or preserve_context_scenes and row['kind'] == 'context-scene'):
                continue
            stem = 'private-' + row['sha256'] if page else row['wordId']
            if not re.fullmatch(r'[a-zA-Z0-9_-]{1,100}', stem):
                raise ValueError('Invalid asset identifier')
            src = (base if page else images) / (stem + '.png')
            if src.is_symlink() or digest(src) != row['sha256']:
                raise ValueError('Source changed after staging')
            webp = converted / (stem + '.webp')
            if webp.is_symlink() or not webp.is_file():
                raise ValueError('Missing encoded image')
            length = webp.stat().st_size
            if page and length >= row['bytes']:
                continue
            with Image.open(webp) as image:
                if image.format != 'WEBP' or image.size != (row['width'], row['height']):
                    raise ValueError('Unexpected encoded dimensions or format')
                # Decode before replacing the authorized staged raster. WebP
                # colour may be lossy, but preserve the original alpha plane.
                with Image.open(src) as original:
                    if original.size != image.size:
                        raise ValueError('Source dimensions changed after staging')
                    if (original.convert('RGBA').getchannel('A').tobytes()
                            != image.convert('RGBA').getchannel('A').tobytes()):
                        raise ValueError('Encoded alpha differs from staged source')
            row.update(sha256=digest(webp), bytes=length)
            if page:
                row['format'] = 'webp'
                dst = base / ('private-' + row['sha256'] + '.webp')
            else:
                row['file'] = webp.name
                dst = images / webp.name
            if dst.exists() or dst.is_symlink():
                raise ValueError('Unexpected existing raster')
            replacements.append((src, webp, dst))
    if len({dst for _, _, dst in replacements}) != len(replacements):
        raise ValueError('Duplicate image')
    for src, webp, dst in replacements:
        shutil.copyfile(webp, dst)
        src.unlink()
    save(manifest, words)
    catalog['wordManifestSha256'] = digest(manifest)
    save(index, catalog)
    print(digest(index))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('converted', type=Path)
    parser.add_argument('--preserve-context-scenes', action='store_true')
    args = parser.parse_args()
    compact(Path.cwd().resolve(), args.converted.resolve(),
            preserve_context_scenes=args.preserve_context_scenes)
