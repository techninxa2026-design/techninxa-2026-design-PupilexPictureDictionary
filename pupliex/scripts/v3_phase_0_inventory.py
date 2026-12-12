#!/usr/bin/env python3
"""Phase 0 inventory and design-contract checks; never publish corpus text."""
import argparse
import hashlib
import json
from pathlib import Path

from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def validate_contract():
    schema = load(ROOT / "docs/v3/schema_v1.json")
    Draft202012Validator.check_schema(schema)
    validator = Draft202012Validator(schema)
    # Empty collections are an exchange-format shape test, NOT a release pack.
    empty = {name: [] for name in schema["properties"] if name != "schemaVersion"}
    empty["schemaVersion"] = 1
    validator.validate(empty)
    assert not validator.is_valid({**empty, "schemaVersion": 999})
    assert not validator.is_valid({**empty, "concepts": [{"conceptId": "fixture"}]})
    fixture = load(ROOT / "test/fixtures/v3/legacy_progress_v1.json")
    assert fixture["schemaVersion"] == 1
    assert fixture["stats"]["xp"] == sum(fixture["stats"]["byDay"].values())
    assert fixture["words"]["fixture-unmapped"]["st"] == 1
    print("PASS: exchange schema shape/version checks and synthetic legacy fixture")


def inventory_corpus():
    path = ROOT / "assets/data/pupilex.json"
    if not path.is_file():
        print("BLOCKED: authorized local assets/data/pupilex.json absent")
        return False
    raw = path.read_bytes()
    data = json.loads(raw)
    units, topics = data["units"], data["topics"]
    words = [w for t in topics for w in t["words"]]
    ids = [w["id"] for w in words]
    unit_ids = [u["id"] for u in units]
    topic_ids = [t["id"] for t in topics]
    pages = {p["image"] for t in topics for p in t["pages"]}
    membership = [tid for u in units for tid in u["topics"]]
    assert len(set(unit_ids)) == len(unit_ids)
    assert len(set(topic_ids)) == len(topic_ids)
    assert len(set(ids)) == len(ids)
    assert sorted(membership) == sorted(topic_ids)
    topic_unit = {t["id"]: t["unit"] for t in topics}
    assert all(topic_unit[tid] == u["id"] for u in units for tid in u["topics"])
    assert all(0 <= w["page"] < len(t["pages"]) for t in topics for w in t["words"])
    print(json.dumps({
        "units": len(units), "topics": len(topics), "legacyEntries": len(words),
        "uniqueIds": len(set(ids)), "sourcePages": len(pages),
        "emptyTopics": sum(not t["words"] for t in topics),
        "sha256": hashlib.sha256(raw).hexdigest(),
        "rights": "not established by counts"
    }, sort_keys=True))
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--require-content", action="store_true")
    args = parser.parse_args()
    validate_contract()
    corpus = inventory_corpus()
    scope = load(ROOT / "docs/v3/content_scope.json")
    # Phase 0 has no independently reviewed content records or owner sign-off.
    # An assertion here is a fail-closed release-scope gate, not an approval engine.
    approved = (scope["status"] == "approved" and scope["ownerApproval"]
                and scope["approvedCourseIds"] and scope["approvedRightsRecords"]
                and scope["approvedReleaseSenseCount"] is not None
                and scope["approvedReleaseSenseCount"] > 0)
    if not approved:
        print("BLOCKED: independent rights evidence and owner-approved language/content scope missing")
    if args.require_content and (not corpus or not approved):
        raise SystemExit(2)


if __name__ == "__main__":
    main()
