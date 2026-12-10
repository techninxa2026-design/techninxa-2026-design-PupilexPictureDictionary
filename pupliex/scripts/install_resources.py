#!/usr/bin/env python3
"""Install only the expected locally authorized resource files; never extract arbitrary ZIP paths."""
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
        prefix = path[:-len("assets/data/pupilex.json")]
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
        with tempfile.TemporaryDirectory(prefix="pupilex-") as tmp:
            stage = Path(tmp)
            (stage / "data").mkdir()
            (stage / "art").mkdir()
            (stage / "data/pupilex.json").write_bytes(data)
            for name in sorted(pages):
                entry = archive.getinfo(prefix + "assets/art/" + name)
                if entry.file_size > 10_000_000:
                    raise ValueError("Unexpected artwork size: " + name)
                content = archive.read(entry)
                if content[:4] != b"RIFF" or content[8:12] != b"WEBP":
                    raise ValueError("Invalid WebP: " + name)
                (stage / "art" / name).write_bytes(content)
            for rel in [Path("data/pupilex.json"), *[Path("art") / n for n in sorted(pages)]]:
                destination = root / "assets" / rel
                destination.parent.mkdir(parents=True, exist_ok=True)
                # Replace each file atomically on the destination filesystem.
                fd, temp = tempfile.mkstemp(prefix=".pupilex-", dir=destination.parent)
                try:
                    with os.fdopen(fd, "wb") as out:
                        out.write((stage / rel).read_bytes())
                    os.replace(temp, destination)
                finally:
                    if os.path.exists(temp):
                        os.unlink(temp)
    print("Installed 2,786 entries and 168 WebP illustrations locally.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path)
    args = parser.parse_args()
    install(args.zip)
