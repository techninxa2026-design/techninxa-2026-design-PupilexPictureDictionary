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
    owner = scope.get("ownerApproval") or {}
    expected_pairs = [
        {"sourceLocale": "en", "targetLocale": "bn"},
        {"sourceLocale": "en", "targetLocale": "es"},
        {"sourceLocale": "bn", "targetLocale": "en"},
    ]
    signed_scope = (
        bool(owner.get("verbatim") and owner.get("evidenceUrl"))
        and scope.get("approvedCoursePairs") == expected_pairs
        and owner.get("scope", {}).get("coursePairs") == expected_pairs
        and owner.get("scope", {}).get("uiLocales") == ["en"]
        and owner.get("scope", {}).get("pilot") == {"concepts": 100, "scenes": 5}
    )
    if signed_scope:
        print("PASS: product-owner language, pilot and content strategy scope")
    else:
        print("BLOCKED: product-owner scope approval missing or inconsistent")
    # A missing legacy pack is inventory evidence, not permission to invent
    # counts or to publish it. Independent release rights still require review.
    rights = load(ROOT / "docs/v3/rights_inventory.json")
    reviewed = rights.get("reviewedReleaseContentRecords", [])
    reviewed_ids = {record.get("rightsId") for record in reviewed
                    if record.get("reviewStatus") == "approved"
                    and record.get("commercialUse") is True
                    and record.get("redistribution") is True
                    and record.get("evidenceRef")
                    and record.get("reviewerId")}
    approved_ids = set(scope.get("approvedRightsRecords", []))
    rights_ready = (scope.get("rightsStatus") == "approved"
                    and bool(approved_ids)
                    and approved_ids.issubset(reviewed_ids)
                    and isinstance(scope.get("approvedReleaseSenseCount"), int)
                    and scope["approvedReleaseSenseCount"] > 0)
    if not rights_ready:
        print("BLOCKED: independently reviewed content provenance/rights and release denominator missing")
    if not corpus:
        print("NOTE: legacy corpus inventory unavailable; no historical counts certified")
    if args.require_content and not (signed_scope and rights_ready):
        raise SystemExit(2)



if __name__ == "__main__":
    main()
