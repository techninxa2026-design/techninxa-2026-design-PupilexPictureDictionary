"""Import the two 2026-12-13 Pupilex candidate archives into a review-only folder.

Usage: python pupliex/scripts/import_candidate_archives.py path/to/43.zip path/to/500.zip
No runtime manifest changes, no production approval, no automatic commit or push.
"""
import hashlib
import json
import struct
import sys
import tempfile
import zipfile
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "review_assets" / "generated_words" / "2026-12-13"
ARCHIVES = {
    "eccac82b7b9329be9b2482e2a03224d260bff8bea3121960069e30b05beb27a4": ("batch_43", 43, 43),
    "e97148b435fc3f04e4c53c11afbee80db707063f52bfaef01cef627c3ce9bae0": ("batch_500", 500, 50),
}

def digest(data):
    return hashlib.sha256(data).hexdigest()

def main():
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    if DEST.exists():
        raise SystemExit(f"Destination exists; refusing to overwrite: {DEST}")
    existing = json.loads((ROOT / "assets/generated_words/bundled/manifest.json").read_text(encoding="utf-8"))
    known_ids = {e["wordId"] for e in existing["entries"]}
    known_hashes = {e["sha256"] for e in existing["entries"]}
    new_ids, new_hashes, processed = set(), set(), set()
    DEST.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=DEST.parent) as temp:
        staging = Path(temp) / "review"
        staging.mkdir()
        for arg in sys.argv[1:]:
            archive = Path(arg)
            key = digest(archive.read_bytes())
            if key not in ARCHIVES or key in processed:
                raise ValueError(f"Unknown or duplicate archive: {archive}")
            processed.add(key)
            batch, expected, mapped = ARCHIVES[key]
            target = staging / batch
            target.mkdir()
            with zipfile.ZipFile(archive) as z:
                if z.testzip() is not None:
                    raise ValueError("Corrupt archive")
                files = [i for i in z.infolist() if not i.is_dir()]
                pngs = {}
                for i in files:
                    rel = PurePosixPath(i.filename)
                    if rel.is_absolute() or ".." in rel.parts or "\\" in i.filename:
                        raise ValueError(f"Unsafe member: {i.filename}")
                    if rel.suffix.lower() not in {".png", ".json", ".txt"}:
                        raise ValueError(f"Unexpected member: {i.filename}")
                    out = target.joinpath(*rel.parts)
                    if out.exists():
                        raise ValueError(f"Duplicate archive path: {i.filename}")
                    data = z.read(i)
                    if rel.suffix.lower() == ".png":
                        if data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR" or struct.unpack(">II", data[16:24]) != (320, 320):
                            raise ValueError(f"Not a 320x320 PNG: {i.filename}")
                        h = digest(data)
                        if h in new_hashes or h in known_hashes:
                            raise ValueError(f"Duplicate image checksum: {i.filename}")
                        new_hashes.add(h)
                        if rel.name in pngs:
                            raise ValueError(f"Duplicate filename: {rel.name}")
                        pngs[rel.name] = h
                    out.parent.mkdir(parents=True, exist_ok=True)
                    out.write_bytes(data)
                entries = json.loads((target / "manifest_delta.json").read_text(encoding="utf-8"))["entries"]
                if len(pngs) != expected or len(entries) != mapped:
                    raise ValueError(f"Count mismatch in {batch}")
                for e in entries:
                    ident = e["wordId"]
                    if ident in new_ids or ident in known_ids:
                        raise ValueError(f"Existing or duplicate word ID: {ident}")
                    if pngs.get(e["file"]) != e["sha256"] or e["reviewStatus"] != "pending":
                        raise ValueError(f"Invalid pending mapping: {ident}")
                    new_ids.add(ident)
        if len(new_hashes) != 543 or len(new_ids) != 93 or len(processed) != 2:
            raise ValueError("Final count mismatch")
        (staging / "README.md").write_text(
            "# Review-only generated candidates\n\n543 PNG files: 93 mapped, 450 unmapped. "
            "Cropped from contact sheets; upscaled to 320px, not native high resolution. "
            "No production approval or runtime manifest changes.\n",
            encoding="utf-8",
        )
        staging.rename(DEST)
    print(f"Imported 543 review-only PNGs (93 mapped, 450 unmapped) into {DEST}")

if __name__ == "__main__":
    main()
