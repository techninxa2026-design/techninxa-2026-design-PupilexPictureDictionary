#!/usr/bin/env python3
"""Install the authorized vocabulary JSON only; illustrations are native Dart code."""
import argparse
import json
import os
from pathlib import Path
import re
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]

def install(source, root=ROOT):
    with zipfile.ZipFile(source) as archive:
        entries = archive.infolist()
        names = [item.filename for item in entries]
        if len(names) != len(set(names)):
            raise ValueError("ZIP has duplicate entries")
        candidates = [name for name in names if name.endswith("assets/data/pupilex.json")]
        if len(candidates) != 1:
            raise ValueError("Expected exactly one assets/data/pupilex.json")
        path = candidates[0]
        if archive.getinfo(path).file_size > 4_000_000:
            raise ValueError("Unexpected dataset size")
        data = archive.read(path)
        parsed = json.loads(data)
        topics = parsed["topics"]
        pages = {p["image"] for t in topics for p in t["pages"]}
        words = [w for t in topics for w in t["words"]]
        if (len(parsed["units"]), len(topics), len(words), len(pages)) != (12,128,2786,168):
            raise ValueError("Resource pack does not match the Phase 2 dataset")
        if len({w["id"] for w in words}) != len(words):
            raise ValueError("Duplicate word IDs")
        if any(not re.fullmatch(r"p[0-9]+\.webp", name) for name in pages):
            raise ValueError("Invalid illustration path")
        destination = root / "assets/data/pupilex.json"
        destination.parent.mkdir(parents=True, exist_ok=True)
        fd, temp = tempfile.mkstemp(prefix=".pupilex-", dir=destination.parent)
        try:
            with os.fdopen(fd, "wb") as out:
                out.write(data)
            os.replace(temp, destination)
        finally:
            if os.path.exists(temp):
                os.unlink(temp)
    print("Installed 2,786 vocabulary entries. No scanned artwork was extracted.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path)
    args = parser.parse_args()
    install(args.zip)
