#!/usr/bin/env python3
"""Audit native registry IDs against the private local vocabulary. Never writes source text."""
import argparse
import collections
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = re.compile(r"const\s+(\w+Art)\s*=\s*<String,\s*(?:String|Color|int)>\s*\{(.*?)\};", re.S)
ID = re.compile(r"'(t\d{3}_[A-Z0-9]+)'\s*:")

def audit(dataset, source_dir):
    data = json.loads(dataset.read_text(encoding="utf-8-sig"))
    registry = collections.Counter()
    for source in sorted(source_dir.glob("*.dart")):
        for _, body in REGISTRY.findall(source.read_text(encoding="utf-8")):
            registry.update(ID.findall(body))
    topics = data["topics"]
    words = [word for topic in topics for word in topic["words"]]
    source_ids = {word["id"] for word in words}
    if len(source_ids) != len(words):
        raise ValueError("Duplicate vocabulary ID")
    missing = sorted(source_ids - registry.keys())
    extra = sorted(registry.keys() - source_ids)
    duplicates = sorted(key for key, count in registry.items() if count > 1)
    no_words = [topic["id"] for topic in topics if not topic["words"]]
    rows = []
    for topic in topics:
        ids = {word["id"] for word in topic["words"]}
        rows.append({"topic_id": topic["id"], "registered": len(ids & registry.keys()),
                     "total": len(ids), "missing_ids": sorted(ids - registry.keys())})
    return {"entries": len(words), "registered": len(source_ids & registry.keys()),
            "topic_count": len(topics), "missing_ids": missing,
            "unknown_ids": extra, "duplicate_registry_ids": duplicates,
            "reference_topics_without_words": no_words, "topics": rows,
            "note": "Registry coverage is not semantic, animation, visual or source-extraction approval."}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dataset", type=Path, default=ROOT / "assets/data/pupilex.json")
    parser.add_argument("--source-dir", type=Path, default=ROOT / "lib/illustrations")
    parser.add_argument("--json", action="store_true", help="Output local report as JSON (IDs only).")
    parser.add_argument("--require-complete", action="store_true", help="Fail if any extracted entry has no registry mapping.")
    args = parser.parse_args()
    report = audit(args.dataset, args.source_dir)
    if args.json:
        print(json.dumps(report, indent=2))
    else:
        n, total = report["registered"], report["entries"]
        print(f"Native registry: {n}/{total} ({100*n/total if total else 0:.2f}%)")
        print("Missing:", len(report["missing_ids"]))
        print("Unknown IDs:", len(report["unknown_ids"]))
        print("Duplicate IDs:", len(report["duplicate_registry_ids"]))
        print("Reference topics without extracted words:", len(report["reference_topics_without_words"]))
        print(report["note"])
    if report["unknown_ids"] or report["duplicate_registry_ids"] or (args.require_complete and report["missing_ids"]):
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
