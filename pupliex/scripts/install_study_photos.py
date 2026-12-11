#!/usr/bin/env python3
"""Install reviewed CC0 study photos, never the private vocabulary or scans."""
import hashlib
import io
import json
import os
from pathlib import Path
import re
import tempfile
from urllib.request import Request, urlopen

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[1]
CATALOG = Path(__file__).with_name("photo_sources.json")
LIMIT = 10_000_000


def install():
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    assert catalog["version"] == 1
    prepared = {}
    for item in catalog["photos"]:
        word_id = item["id"]
        if not re.fullmatch(r"t[0-9]+_[0-9A-Z]+", word_id):
            raise ValueError("Invalid vocabulary ID")
        if word_id in prepared or item["license"] != "CC0-1.0":
            raise ValueError("Duplicate ID or unapproved license")
        if not item["url"].startswith("https://upload.wikimedia.org/wikipedia/commons/"):
            raise ValueError("Unapproved host")
        req = Request(item["url"], headers={"User-Agent": "PupilexOfflinePhotoInstaller/1.0 (Cytech Engineering; cytech2026@gmail.com)"})
        with urlopen(req, timeout=40) as response:
            data = response.read(LIMIT + 1)
        if len(data) > LIMIT or hashlib.sha1(data).hexdigest() != item["sha1"]:
            raise ValueError(f"Source changed or oversized: {word_id}")
        with Image.open(io.BytesIO(data)) as original:
            if original.format != "JPEG":
                raise ValueError("Unexpected source format")
            image = ImageOps.exif_transpose(original).convert("RGB")
            image.thumbnail((768, 768), Image.Resampling.LANCZOS)
            clean = Image.new("RGB", image.size)
            clean.paste(image)
            buffer = io.BytesIO()
            clean.save(buffer, format="JPEG", quality=85, optimize=True)
            prepared[word_id] = buffer.getvalue()
    directory = ROOT / "assets" / "data"
    directory.mkdir(parents=True, exist_ok=True)
    for word_id, data in prepared.items():
        destination = directory / f"photo_{word_id}.jpg"
        fd, tmp = tempfile.mkstemp(dir=directory, prefix=".photo-")
        try:
            with os.fdopen(fd, "wb") as output:
                output.write(data)
            os.replace(tmp, destination)
        finally:
            if os.path.exists(tmp):
                os.unlink(tmp)
        print(f"Installed {destination.name}")
    print(f"Installed {len(prepared)} study photographs; no vocabulary or scans changed.")


if __name__ == "__main__":
    install()
