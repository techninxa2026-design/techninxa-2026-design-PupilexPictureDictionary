"""Validate every bundled development raster; no private source corpus required."""
import hashlib
import json
from pathlib import Path
from PIL import Image

folder = Path(__file__).resolve().parents[1] / "assets/generated_words/bundled"
manifest = json.loads((folder / "manifest.json").read_text(encoding="utf-8"))
assert manifest["schemaVersion"] == 1 and manifest["status"] == "development-preview"
ids, names, hashes = set(), set(), set()
for row in manifest["entries"]:
    ident, name = row["wordId"], row["file"]
    assert ident not in ids and name in (ident + ".png", ident + ".webp")
    ids.add(ident)
    names.add(name)
    data = (folder / name).read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    assert digest == row["sha256"] and digest not in hashes
    assert len(data) == row["bytes"] and row["reviewStatus"] == "pending"
    hashes.add(digest)
    with Image.open(folder / name) as image:
        image.load()
        assert image.format in ("PNG", "WEBP")
        assert image.size == (row["width"], row["height"])
        assert image.width >= 256 and image.height >= 256
        assert len(image.getcolors(maxcolors=1000000)) > 8
assert names == {p.name for p in folder.iterdir() if p.suffix in (".png", ".webp")}
print(f"Verified {len(ids)} distinct raster files and their checksums.")
