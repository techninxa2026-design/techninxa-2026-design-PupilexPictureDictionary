#!/usr/bin/env python3
"""Validate/install a private local vocabulary dataset. No artwork or release approval."""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import re
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
MAX_BYTES = 4_000_000
SUPPORTED_COUNTS = {2786, 3347}
CORRECTED_SHA256 = "c64a3666e9ee08a720497abb26fa60d4762132af4466db1158b56e3b0955c5e1"

def require(ok, message):
    if not ok:
        raise ValueError(message)

def text(value):
    return isinstance(value, str) and bool(value.strip())

def integer(value):
    return type(value) is int

def strict_object(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result, "Duplicate JSON property")
        result[key] = value
    return result

def inspect(data, *, enforce_scope=True):
    require(0 < len(data) <= MAX_BYTES, "Unexpected dataset size")
    parsed = json.loads(data, object_pairs_hook=strict_object)
    require(isinstance(parsed, dict) and parsed.get("version") == 1, "Unsupported dictionary version")
    units, topics = parsed["units"], parsed["topics"]
    require(isinstance(units, list) and isinstance(topics, list), "Invalid dictionary structure")
    unit_ids, topic_ids, page_ids, words, linked = set(), set(), set(), {}, {}
    for u in units:
        require(text(u["id"]) and u["id"] not in unit_ids and text(u["title"]), "Invalid unit")
        require(isinstance(u["color"], str) and re.fullmatch(r"[0-9a-fA-F]{6}", u["color"]), "Invalid unit color")
        unit_ids.add(u["id"])
        require(isinstance(u["topics"], list) and u["topics"], "Invalid topic membership")
        for t in u["topics"]:
            require(text(t) and t not in linked, "Duplicate topic membership")
            linked[t] = u["id"]
    for t in topics:
        tid = t["id"]
        require(text(tid) and tid not in topic_ids and text(t["title"]) and t["unit"] in unit_ids and linked.get(tid) == t["unit"], "Invalid topic relation")
        topic_ids.add(tid)
        require(isinstance(t["pages"], list) and t["pages"], "Missing topic pages")
        for p in t["pages"]:
            require(isinstance(p["image"], str) and re.fullmatch(r"p[0-9]+\.webp", p["image"]) and p["image"] not in page_ids, "Invalid/duplicate page reference")
            require(all(integer(p[k]) and p[k] > 0 for k in ("w", "h", "book")), "Invalid page dimensions or number")
            page_ids.add(p["image"])
        require(isinstance(t["words"], list), "Invalid vocabulary list")
        for w in t["words"]:
            wid = w["id"]
            require(text(wid) and wid not in words and text(w["text"]) and text(str(w["label"])), "Invalid/duplicate word")
            require(w["kind"] in {"word","action","phrase"} and integer(w["page"]) and 0 <= w["page"] < len(t["pages"]), "Invalid word relation")
            require(("hx" in w) == ("hy" in w), "Incomplete coordinates")
            if "hx" in w:
                require(all(type(w[k]) in (float,int) and math.isfinite(w[k]) and 0 <= w[k] <= 1 for k in ("hx","hy")), "Invalid coordinates")
            words[wid] = (tid,w)
    require(set(linked) == topic_ids and words, "Unlinked topic or empty dictionary")
    if enforce_scope:
        require((len(units),len(topics),len(page_ids)) == (12,128,168) and len(words) in SUPPORTED_COUNTS, "Unexpected audited dictionary scope")
    digest = hashlib.sha256(data).hexdigest()
    return {"units":len(units),"topics":len(topics),"pages":len(page_ids),"entries":len(words),
            "sha256":digest,"exactCorrectedRevision":digest == CORRECTED_SHA256,
            "locatedEntries":sum("hx" in w for _,w in words.values())}, words

def read_source(source):
    if source.suffix.lower() == ".json":
        require(source.stat().st_size <= MAX_BYTES, "Unexpected dataset size")
        return source.read_bytes()
    with zipfile.ZipFile(source) as archive:
        names = archive.namelist()
        require(len(names) == len(set(names)), "ZIP has duplicate entries")
        candidates = [n for n in names if n.endswith("assets/data/pupilex.json")]
        require(len(candidates) == 1, "Expected exactly one assets/data/pupilex.json")
        require(archive.getinfo(candidates[0]).file_size <= MAX_BYTES, "Unexpected dataset size")
        return archive.read(candidates[0])

def atomic_write(path, data):
    path.parent.mkdir(parents=True,exist_ok=True)
    fd,temp = tempfile.mkstemp(prefix=".pupilex-",dir=path.parent)
    try:
        with os.fdopen(fd,"wb") as out:
            out.write(data)
            out.flush()
            os.fsync(out.fileno())
        os.replace(temp,path)
    finally:
        if os.path.exists(temp):
            os.unlink(temp)

def install(source, root=ROOT, *, inspect_only=False):
    data = read_source(source)
    report, incoming = inspect(data)
    destination = root / "assets/data/pupilex.json"
    if destination.exists():
        previous = destination.read_bytes()
        old_report, old = inspect(previous)
        require(set(old) <= set(incoming), "Refusing to remove existing learner word IDs")
        require(all(old[k][0] == incoming[k][0] for k in old), "Refusing to move existing word IDs to another topic")
        report["addedEntries"] = len(incoming.keys()-old.keys())
        report["changedEntries"] = sum(old[k]!=incoming[k] for k in old)
        if not inspect_only and previous != data:
            backup = root / ".private-corpus" / (old_report["sha256"]+".json")
            if not backup.exists():
                atomic_write(backup,previous)
            else:
                require(backup.read_bytes()==previous,"Backup checksum mismatch")
    if not inspect_only:
        atomic_write(destination,data)
    print(json.dumps(report,sort_keys=True))
    return report

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source",type=Path,help="Private JSON or original resource ZIP")
    parser.add_argument("--inspect-only",action="store_true")
    args=parser.parse_args()
    install(args.source,inspect_only=args.inspect_only)
