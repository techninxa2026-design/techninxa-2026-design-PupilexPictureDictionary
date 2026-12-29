"""Make measured runtime-only variants of private contextual draft scenes.

Only a disposable, verified development archive may be rewritten. Original
masters, reference galleries, the word glossary, and normalized regions stay
untouched. The caller must separately pin the resulting index in the APK.
"""
import argparse
import concurrent.futures
import hashlib
import io
import json
import math
import os
import re
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

from v3_compact_offline import assert_disposable, assert_staged_paths, digest, save

WIDTH = 1600
MIN_PSNR = 34


def _checked_source(base, row):
    if (not re.fullmatch(r'[0-9a-f]{64}', row['sha256'])
            or row['format'] not in {'png', 'webp'}):
        raise ValueError('Invalid scene raster identity')
    src = base / f"private-{row['sha256']}.{row['format']}"
    if (src.is_symlink() or not src.is_file()
            or src.stat().st_size != row['bytes']
            or digest(src) != row['sha256']):
        raise ValueError('Source scene changed after staging')
    return src


def _composite(rgba):
    alpha = rgba[:, :, 3, None] / 255.0
    return rgba[:, :, :3].astype(np.float32) * alpha + 255 * (1 - alpha)


def _encode(task):
    src, row, temp = task
    raw = src.read_bytes()
    if hashlib.sha256(raw).hexdigest() != row['sha256']:
        raise ValueError('Source scene changed after staging')
    with Image.open(io.BytesIO(raw)) as im:
        if im.size != (row['width'], row['height']) or im.format.lower() != row['format']:
            raise ValueError('Source scene dimensions or format changed')
        if im.width <= 0 or im.height <= 0 or im.width * im.height > 30_000_000:
            raise ValueError('Unsupported contextual image dimensions')
        im = im.convert('RGBA')
        width = min(WIDTH, im.width)
        height = max(1, round(im.height * width / im.width))
        reference = np.asarray(im.resize((width, height), Image.Resampling.LANCZOS))
    background = _composite(reference)
    choices = []
    for quality in (85, 90):
        out = io.BytesIO()
        Image.fromarray(reference).save(out, format='WEBP', quality=quality, method=4, exact=True)
        payload = out.getvalue()
        with Image.open(io.BytesIO(payload)) as image:
            decoded = np.asarray(image.convert('RGBA'))
        if not np.array_equal(reference[:, :, 3], decoded[:, :, 3]):
            continue
        mse = float(np.mean((background - _composite(decoded)) ** 2))
        psnr = 99.0 if mse == 0 else 10 * math.log10(255 ** 2 / mse)
        if psnr >= MIN_PSNR:
            choices.append((payload, quality, psnr))
    if choices:
        payload, quality, psnr = min(choices, key=lambda value: len(value[0]))
    else:
        out = io.BytesIO()
        Image.fromarray(reference).save(out, format='WEBP', lossless=True, method=4, exact=True)
        payload = out.getvalue()
        with Image.open(io.BytesIO(payload)) as image:
            decoded = np.asarray(image.convert('RGBA'))
        visible = reference[:, :, 3] > 0
        if not (np.array_equal(reference[:, :, 3], decoded[:, :, 3])
                and np.array_equal(reference[:, :, :3][visible], decoded[:, :, :3][visible])):
            raise ValueError('Lossless visible-pixel or alpha mismatch')
        quality, psnr = 'lossless', 99.0
    result = {'topic': row['topic'], 'page': row['page'],
              'sourceBytes': len(raw), 'candidateBytes': len(payload),
              'sourceDimensions': [row['width'], row['height']],
              'candidateDimensions': [width, height],
              'quality': quality, 'psnr': psnr, 'alphaExact': True,
              'applied': len(payload) < len(raw)}
    if not result['applied']:
        return result, None, None
    encoded_hash = hashlib.sha256(payload).hexdigest()
    encoded = temp / f'private-{encoded_hash}.webp'
    # Two sources producing the same transformed raster are not safe to
    # delete independently; reject the collision instead of silently sharing.
    with encoded.open('xb') as stream:
        stream.write(payload)
    with Image.open(encoded) as image:
        if image.format != 'WEBP' or image.size != (width, height):
            raise ValueError('Runtime variant format or dimensions changed')
        image.verify()
    updated = dict(row, sha256=encoded_hash, bytes=len(payload), width=width,
                   height=height, format='webp')
    return result, updated, encoded


def adaptive_contexts(root, *, workers=3):
    root = root.resolve()
    assert_disposable(root)
    base = root / 'assets/generated_words'
    index = base / 'private-scenes.json'
    manifest = base / 'bundled/manifest.json'
    glossary = base / 'private-glosses.json'
    source = root / 'assets/data/pupilex.json'
    assert_staged_paths(root, base, index, manifest, glossary, source)
    original_index = index.read_bytes()
    catalog = json.loads(original_index)
    words = json.loads(manifest.read_bytes())
    if (catalog.get('version') != 1 or catalog.get('mode') != 'development-preview'
            or catalog.get('gradedEligibility') is not False
            or words.get('status') != 'development-preview'
            or catalog.get('wordManifestSha256') != digest(manifest)
            or catalog.get('glossarySha256') != digest(glossary)
            or catalog.get('sourceSha256') != digest(source)):
        raise ValueError('Expected freshly staged private assets')
    checked = []
    seen = set()
    pages = set()
    for row in catalog['pages']:
        key = (row['topic'], row['page'])
        if key in pages:
            raise ValueError('Duplicate page identity')
        pages.add(key)
        path = _checked_source(base, row)
        if path in seen:
            raise ValueError('Duplicate scene raster')
        seen.add(path)
        if row['kind'] == 'context-scene':
            checked.append((path, row))
    if not checked:
        return {'contexts': 0, 'applied': 0, 'sceneBytesBefore': 0, 'sceneBytesAfter': 0, 'rows': []}

    with tempfile.TemporaryDirectory(prefix='.runtime-variants-', dir=base) as scratch:
        scratch = Path(scratch)
        with concurrent.futures.ProcessPoolExecutor(max_workers=workers) as pool:
            completed = list(pool.map(_encode, ((p, row, scratch) for p, row in checked)))
        replacements = []
        updated_rows = {}
        metrics = []
        for (src, row), (report, updated, encoded) in zip(checked, completed):
            metrics.append(report)
            if updated is None:
                continue
            dst = base / encoded.name
            if dst.exists() or dst.is_symlink() or digest(encoded) != updated['sha256']:
                raise ValueError('Unexpected runtime raster destination or digest')
            replacements.append((src, encoded, dst))
            updated_rows[(row['topic'], row['page'])] = updated
        if len(updated_rows) != len(replacements):
            raise ValueError('Duplicate contextual page identity')

        # All conversions and validations finish before modifying the stage.
        # Install new files first; swap the index atomically; then retire
        # the now-unreferenced stage copies. The source/master checkpoint
        # lives outside this disposable archive and is never touched.
        new_catalog = dict(catalog, pages=[
            updated_rows.get((row['topic'], row['page']), row)
            if row['kind'] == 'context-scene' else row
            for row in catalog['pages']
        ])
        if replacements:
            if index.read_bytes() != original_index:
                raise ValueError('Scene index changed after staging')
            for path, row in checked:
                _checked_source(base, row)
            next_index = scratch / 'private-scenes.json'
            save(next_index, new_catalog)
            installed = []
            try:
                for _, encoded, dst in replacements:
                    # Hard-link within the same staging filesystem; unlike
                    # replace this cannot overwrite a competing destination.
                    os.link(encoded, dst)
                    installed.append(dst)
                os.replace(next_index, index)
            except OSError:
                for dst in installed:
                    dst.unlink(missing_ok=True)
                raise
            for src, _, _ in replacements:
                src.unlink()
    return {'contexts': len(metrics), 'applied': len(replacements),
            'sceneBytesBefore': sum(row['sourceBytes'] for row in metrics),
            'sceneBytesAfter': sum(row['candidateBytes'] if row['applied'] else row['sourceBytes']
                                   for row in metrics),
            'rows': metrics}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--workers', type=int, default=3, choices=(1, 2, 3))
    args = parser.parse_args()
    report = adaptive_contexts(Path.cwd(), workers=args.workers)
    print(json.dumps(report, ensure_ascii=False, separators=(',', ':')))
