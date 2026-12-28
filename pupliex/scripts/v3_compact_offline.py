"""Index already encoded WebP assets in a disposable, staged Android build."""
import argparse
import hashlib
import json
import re
import shutil
from pathlib import Path

from PIL import Image


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def save(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, separators=(',', ':')), encoding='utf8')


def compact(root, converted):
    # Never replace a tracked image. The Android build uses a clean git archive.
    if any((p / '.git').exists() for p in (root, *root.parents)):
        raise ValueError('Use a disposable git archive outside the checkout')
    base = root / 'assets/generated_words'
    images = base / 'bundled'
    index = base / 'private-scenes.json'
    manifest = images / 'manifest.json'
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
            if page and (row['format'] != 'png' or row['kind'] == 'reference-gallery'):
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
                image.verify()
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
    compact(Path.cwd().resolve(), parser.parse_args().converted.resolve())
