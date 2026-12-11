#!/usr/bin/env python3
"""Audit authored 3D mesh IDs without publishing private vocabulary text."""
import argparse
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
MESH_FILES = ("kitchen_world.dart", "living_room_world.dart", "expanded_worlds.dart", "fruit_meshes.dart", "utensil_meshes.dart", "vegetable_meshes.dart", "meat_meshes.dart", "deli_meshes.dart", "package_meshes.dart")
ID = re.compile(r"'(t\d{3}_[A-Z0-9]+)'")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dataset", type=Path, default=ROOT / "assets/data/pupilex.json")
    parser.add_argument("--require-complete", action="store_true")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    authored = set()
    for name in MESH_FILES:
        authored.update(ID.findall((ROOT / "lib/worlds" / name).read_text(encoding="utf-8")))
    if not args.dataset.is_file():
        print(f"Authored mesh ID inventory: {len(authored)}")
        print("Local vocabulary pack missing. Full coverage cannot be verified.")
        return 1 if args.require_complete else 0
    data = json.loads(args.dataset.read_text(encoding="utf-8-sig"))
    rows = []
    source = set()
    for topic in data["topics"]:
        ids = [word["id"] for word in topic["words"]]
        if len(set(ids)) != len(ids) or source.intersection(ids):
            raise ValueError("Duplicate vocabulary ID")
        source.update(ids)
        rows.append({"topic_id": topic["id"], "modeled": len(set(ids) & authored),
                     "total": len(ids), "missing_ids": sorted(set(ids) - authored)})
    report = {"authored_ids": len(authored), "modeled": len(source & authored),
              "total": len(source), "missing_ids": sorted(source - authored),
              "unknown_ids": sorted(authored - source), "topics": rows,
              "note": "Static authored-ID inventory only. Runtime visibility, semantic correctness, device rendering and graded cue approval require separate checks."}
    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(f"3D mesh inventory: {report['modeled']}/{report['total']}")
        print(f"Missing: {len(report['missing_ids'])}; unknown: {len(report['unknown_ids'])}")
        print(report["note"])
    return int(bool(report["unknown_ids"] or (args.require_complete and report["missing_ids"])))

if __name__ == "__main__":
    sys.exit(main())
