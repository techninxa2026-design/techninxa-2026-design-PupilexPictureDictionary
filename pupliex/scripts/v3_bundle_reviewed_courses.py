"""Prepare/check a local, already reviewed signed-pack bundle. Never signs or approves content."""
import argparse
import hashlib
import json
from pathlib import Path
import re

CATALOG = "pupilex-course-catalog"
ASSETS = "assets/reviewed_courses"
MAGIC = b"PXPK1\r\n\0"
MAX_PACK = 32 * 1024 * 1024
MAX_TOTAL = 256 * 1024 * 1024
MAX_INDEX = 64 * 1024
SHA = re.compile(r"[0-9a-f]{64}\Z")
ID = re.compile(r"[a-z0-9][a-z0-9._-]{0,79}\Z")
VERSION = re.compile(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\Z")


def canonical(value):
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")


def sha(data):
    return hashlib.sha256(data).hexdigest()


def require(ok, message):
    if not ok:
        raise ValueError(message)


def inspect_pack(path, planned):
    require(path.is_file() and not path.is_symlink(), "Missing or linked pack")
    size = path.stat().st_size
    require(12 < size <= MAX_PACK, "Pack size out of bounds")
    data = path.read_bytes()
    require(data[:8] == MAGIC, "Invalid transport")
    length = int.from_bytes(data[8:12], "big")
    require(0 < length <= 8 * 1024 * 1024 and 12+length < size, "Invalid manifest length")
    manifest = json.loads(data[12:12+length])
    require(canonical(manifest) == data[12:12+length], "Pack manifest must use canonical JSON")
    pid, version = manifest["packId"], manifest["version"]
    require(ID.fullmatch(pid) and not pid.endswith(".") and VERSION.fullmatch(version)
            and all(int(v) <= 1000000 for v in version.split(".")), "Invalid identity")
    require(path.name == f"{pid}.{version}.pxpack" and pid not in planned, "Unexpected pack filename or duplicate ID")
    require(all(planned.get(d["packId"]) == d["version"] for d in manifest["dependencies"]),
            "Dependency missing or out of order")
    signature = manifest["signature"]
    require(signature["algorithm"] == "Ed25519" and bool(signature["keyId"]) and bool(signature["value"]),
            "Missing signed manifest")
    cursor = 12 + length
    files = manifest["files"]
    require(bool(files) and len({f["path"].lower() for f in files}) == len(files), "Invalid file inventory")
    require((pid == CATALOG) == any(f["path"] == "catalog.json" for f in files), "Invalid catalog identity")
    for f in files:
        n = f["bytes"]
        require(type(n) is int and n >= 0 and cursor+n <= size and SHA.fullmatch(f["sha256"])
                and sha(data[cursor:cursor+n]) == f["sha256"], "Payload mismatch")
        cursor += n
    require(cursor == size and manifest["bytes"] == size - 12 - length, "Trailing or truncated payload")
    planned[pid] = version
    return {"packId":pid,"version":version,"asset":f"{ASSETS}/{path.name}",
            "bytes":size,"sha256":sha(data),"manifestSha256":sha(canonical(manifest))}


def make_index(paths):
    paths = list(paths)
    require(0 < len(paths) <= 32, "Invalid pack count")
    planned = {}
    packs = [inspect_pack(p, planned) for p in paths]
    require(packs[-1]["packId"] == CATALOG and sum(p["bytes"] for p in packs) <= MAX_TOTAL,
            "Catalog must be last; total size must fit release limits")
    raw = canonical({"format":"pupilex-bundled-courses-v1","packs":packs})
    require(len(raw) <= MAX_INDEX, "Index exceeds size limit")
    return raw


def verify_index(root, index_sha, catalog_sha):
    folder = Path(root) / ASSETS
    index = folder / "index.json"
    require(folder.is_dir() and not folder.is_symlink() and index.is_file() and not index.is_symlink()
            and 0 < index.stat().st_size <= MAX_INDEX, "Missing or malformed bundled index")
    raw = index.read_bytes()
    require(sha(raw) == index_sha, "Bundled index approval mismatch")
    data = json.loads(raw)
    require(data["format"] == "pupilex-bundled-courses-v1" and set(data) == {"format","packs"},
            "Invalid index format")
    paths = []
    for pack in data["packs"]:
        filename = f'{pack["packId"]}.{pack["version"]}.pxpack'
        require("/" not in filename and "\\" not in filename and pack["asset"] == f"{ASSETS}/{filename}",
                "Invalid asset path")
        paths.append(folder / filename)
    require(raw == make_index(paths), "Bundled transport/hash/index mismatch")
    require(data["packs"][-1]["manifestSha256"] == catalog_sha, "Catalog approval mismatch")
    require(set(folder.iterdir()) == {index, *paths}, "Unexpected file in reviewed bundle")
    return data


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("packs", nargs="+", type=Path, help="Exact pack filenames, dependencies first, signed catalog last; already in assets/reviewed_courses")
    a = p.parse_args()
    folder = a.packs[0].parent
    require(folder.name == "reviewed_courses" and folder.parent.name == "assets" and
            not folder.is_symlink() and all(x.parent == folder for x in a.packs), "Use one isolated assets/reviewed_courses directory")
    raw = make_index(a.packs)
    destination = folder / "index.json"
    require(not destination.is_symlink(), "Do not overwrite a linked index")
    destination.write_bytes(raw)
    print("PUPILEX_BUNDLED_COURSE_INDEX_SHA256=" + sha(raw))
    print("signedCatalogManifestSha256=" + json.loads(raw)["packs"][-1]["manifestSha256"])
    print("Structural check only. Verify actual signatures, reviews, rights and device acceptance independently before use.")


if __name__ == "__main__":
    main()
