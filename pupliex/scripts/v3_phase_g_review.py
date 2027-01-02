#!/usr/bin/env python3
"""Phase G editorial triage. No runtime bindings, private content publication or signing."""
import argparse
import csv
import hashlib
import io
import json
from collections import Counter
from pathlib import Path
import re
import sys

from PIL import Image
from install_resources import ROOT, atomic_write, inspect, strict_object

LOCALES = ("en", "bn", "es")
ID = re.compile(r"[A-Za-z0-9_-]{1,100}\Z")
SHA = re.compile(r"[0-9a-f]{64}\Z")
FIELDS = ("kind", "id", "fingerprint", "decision", "reviewer", "evidence", "notes")
DECISIONS = {"pending", "needs_revision", "reviewed_candidate"}
CRITERIA = {
    "word": "Correct meaning and variant; readable at thumbnail size; no answer leakage; provenance/rights and accessibility; independent sense mapping.",
    "page": "Original context or reference gallery; exact word coverage; revision-matched hotspots; no reused book pixels or coordinates; accessibility and provenance.",
    "lexeme": "Native-language review of meaning, spelling, register, grammar, variants, examples and provenance; no machine-only approval.",
    "course": "Verified independent scope; full reviewed sense/lexeme/media coverage; approved eligibility; signed pack and dependency/device verification.",
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def fingerprint(value):
    return digest(json.dumps(value, ensure_ascii=False, separators=(",", ":"), sort_keys=True).encode())


def read_json(path):
    return json.loads(path.read_bytes(), object_pairs_hook=strict_object)


def unique(rows, key, label):
    out = {}
    for row in rows:
        k = row[key]
        require(isinstance(k, str) and ID.fullmatch(k) and k not in out, f"Invalid or duplicate {label}")
        out[k] = row
    return out


def inventory(root, *, decode=True):
    folder = root / "assets/generated_words/bundled"
    manifest = read_json(folder / "manifest.json")
    require(manifest["schemaVersion"] == 1 and manifest["status"] == "development-preview", "Not a development-preview manifest")
    words = unique(manifest["entries"], "wordId", "word ID")
    require(bool(words), "Empty candidate inventory")
    hashes = set()
    for wid, row in words.items():
        name = row["file"]
        require(name in (wid + ".png", wid + ".webp"), "Unsafe or mismatched image path")
        require(type(row["bytes"]) is int and 0 < row["bytes"] <= 2 * 1024 * 1024, "Invalid raster length")
        require(isinstance(row["identitySha256"], str) and SHA.fullmatch(row["identitySha256"]), "Missing identity digest")
        require(row["reviewStatus"] == "pending", "Preview cannot carry editorial approval")
        path = folder / name
        require(path.is_file() and not path.is_symlink(), "Missing or linked raster")
        raw = path.read_bytes()
        h = digest(raw)
        require(row["sha256"] == h and h not in hashes and len(raw) == row["bytes"], "Invalid or duplicate raster bytes")
        hashes.add(h)
        if decode:
            with Image.open(path) as image:
                require(image.format == {".png": "PNG", ".webp": "WEBP"}[path.suffix], "Raster extension/format mismatch")
                require(image.size == (row["width"], row["height"]) and min(image.size) >= 256, "Invalid raster dimensions")
                image.load()
                require(len(image.getcolors(maxcolors=1000000) or []) > 8, "Raster lacks visual detail")
    require({r["file"] for r in words.values()} == {p.name for p in folder.iterdir() if p.suffix.lower() in (".png", ".webp")}, "Unexpected raster file")

    pilot = read_json(root / "content/v3_pilot/compiled/manifest.json")
    require(pilot["schemaVersion"] == 1 and pilot["status"] == "candidate-review-only", "Invalid pilot status")
    media = unique(pilot["media"], "assetId", "pilot media")
    for row in media.values():
        require(all(row[k] == "pending" for k in ("visualReview", "rightsReview", "gradedReview")), "Pilot carries an unexpected review state")
        require(not row["gradedCapabilities"], "Pilot graded eligibility must be empty")
    scenes = unique(pilot["scenes"], "sceneId", "pilot scene")
    for scene in scenes.values():
        asset = media.get(scene["assetId"])
        require(asset is not None and asset["type"] == "scene" and asset["revision"] == scene["imageRevision"], "Invalid scene revision")
    drafts = read_json(root / "content/v3_pilot/lexeme_review_candidates.json")
    require(drafts["schemaVersion"] == 1 and drafts["reviewStatus"] == "pending" and drafts["kind"] == "editorial-candidates-only", "Invalid lexeme draft state")
    senses = unique(drafts["records"], "senseId", "pilot sense")
    has_examples=drafts.get("exampleStatus")=="machine-draft-pending-native-review"
    require("exampleStatus" not in drafts or has_examples,"Invalid example review status")
    lexemes = {}
    pilot_ids = {row["senseId"] for row in media.values() if row["type"] != "scene"}
    require(set(senses) == pilot_ids, "Pilot translation/media scope disagreement")
    for sid, sense in senses.items():
        languages = {item["locale"] for item in sense["lexemes"]}
        require(languages == set(LOCALES) and len(sense["lexemes"]) == len(LOCALES), "Missing or duplicate language draft")
        for item in sense["lexemes"]:
            require(item["reviewStatus"] == "pending" and not item.get("reviewerId") and isinstance(item["headword"], str) and item["headword"].strip(), "Invalid lexeme draft")
            if has_examples:
                require(isinstance(item.get("examples"),list) and len(item["examples"])==1 and
                        isinstance(item["examples"][0],str) and item["examples"][0].strip(),
                        "One pending example draft is required per pilot lexeme")
            lexemes[f"{sid}:{item['locale']}"] = {"senseId": sid, "context": sense["context"], "partOfSpeech": sense["partOfSpeech"], "lexeme": item}
    scope = read_json(root / "docs/v3/content_scope.json")
    courses = scope["approvedCoursePairs"]
    pairs = {(c["sourceLocale"], c["targetLocale"]) for c in courses}
    require(pairs == {("en", "bn"), ("en", "es"), ("bn", "en")} and len(courses) == 3, "Unexpected initial course scope")
    course_path=root/"content/v3_pilot/course_review_candidates.json"
    proposals=None
    if has_examples or course_path.exists():
        from v3_phase_g_course_drafts import build
        proposals=read_json(course_path)
        require(proposals==build(root),"Stale or modified pilot course proposal")
    month_path = root / "content/v3_pilot/month_sequence_review_candidates.json"
    month_drafts = 0
    if month_path.exists():
        from v3_phase_g_month_drafts import build as build_months
        months = read_json(month_path)
        require(months == build_months(), "Stale or modified month sequence proposal")
        month_drafts = len(months["records"])
    report = {
        "monthSequenceDrafts": month_drafts,
        "pilotExampleDrafts":sum(len(v["lexeme"].get("examples",[])) for v in lexemes.values()),
        "pilotCourseDrafts":len(proposals["courses"]) if proposals else 0,
        "pilotLessonDrafts":sum(len(c["lessons"]) for c in proposals["courses"]) if proposals else 0,
        "previewImages": len(words),
        "previewImageRightsOrEditorialApprovals": 0,
        "unboundPilotSceneCandidates": len(scenes),
        "pilotSenses": len(senses),
        "pilotLexemeDrafts": len(lexemes),
        "lexemeDraftsByLocale": dict(Counter(v["lexeme"]["locale"] for v in lexemes.values())),
        "coursePairs": sorted(f"{a}-{b}" for a,b in pairs),
        "approvedReleaseSenseCount": scope["approvedReleaseSenseCount"],
        "approvedCourseIds": len(scope["approvedCourseIds"]),
        "releaseScopeRightsRecords": len(scope["approvedRightsRecords"]),
        "releaseReady": False,
        "note": "Candidate counts and integrity only; no semantic, rights, pack, or release approval.",
    }
    return words, scenes, lexemes, pairs, report


def make_queue(root, source, *, decode=True, enforce_scope=True):
    manifest, scenes, lexemes, pairs, public = inventory(root, decode=decode)
    data = source.read_bytes()
    summary, source_words = inspect(data, enforce_scope=enforce_scope)
    require(set(manifest) == set(source_words), "Private source and raster IDs differ")
    rows = []
    def add(kind, key, payload, available=True):
        rows.append({"kind": kind, "id": key, "fingerprint": fingerprint(payload), "candidateAvailable": available, "criteria": CRITERIA[kind], **payload})
    corpus = json.loads(data, object_pairs_hook=strict_object)
    for topic in corpus["topics"]:
        tid = topic["id"]
        for item in topic["words"]:
            wid = item["id"]
            image = manifest[wid]
            identity = digest(json.dumps([wid, item["text"], item["kind"], tid, item["page"]], ensure_ascii=False, separators=(",", ":")).encode())
            require(identity == image["identitySha256"], "Private vocabulary identity does not match raster")
            add("word", wid, {
                "topicId": tid, "topicTitle": topic["title"], "page": item["page"],
                "sourceText": item["text"], "sourceKind": item["kind"],
                "image": f"assets/generated_words/bundled/{image['file']}",
                "identitySha256": identity, "imageSha256": image["sha256"],
                "requiredLocales": list(LOCALES),
                "independentSenseMapping": None,
            })
        for page in range(len(topic["pages"])):
            ids = [w["id"] for w in topic["words"] if w["page"] == page]
            add("page", f"{tid}:{page}", {
                "topicId": tid, "topicTitle": topic["title"], "page": page,
                "requiredWordIds": ids, "referenceOnly": not ids,
                "sceneBinding": None, "sourceRevision": summary["sha256"],
            }, available=False)
    for key, payload in sorted(lexemes.items()):
        add("lexeme", key, payload)
    course_path=root/"content/v3_pilot/course_review_candidates.json"
    proposal_data=read_json(course_path) if course_path.exists() else None
    proposals={c["courseId"]:c for c in proposal_data["courses"]} if proposal_data else {}
    for source_lang, target in sorted(pairs):
        key=f"{source_lang}-{target}"
        payload={"sourceLocale":source_lang,"targetLocale":target,"signedPack":None,"approvedScope":None}
        if key in proposals:
            payload["draftScope"]={**proposals[key],"lexemeRevision":proposal_data["lexemeRevision"],
                                   "mediaRevision":proposal_data["mediaRevision"]}
        add("course",key,payload,available=False)
    counts = dict(Counter(row["kind"] for row in rows))
    return {
        "schemaVersion": 1, "status": "owner-private-editorial-triage-only",
        "sourceSha256": summary["sha256"], "counts": counts,
        "referenceOnlyPages": sum(r["referenceOnly"] for r in rows if r["kind"] == "page"),
        "unboundPilotScenes": sorted(scenes),
        "publicInventory": public, "rows": rows,
    }


def private_path(path, root=ROOT):
    path = path.resolve()
    base = root.resolve()
    checkout = base.parent if base.name == "pupliex" else base
    require(not path.is_relative_to(checkout) or path.is_relative_to(base / "content/v3_private_review"), "Use ignored content/v3_private_review or a directory outside the app checkout")
    return path


def initial_ledger(queue):
    out = io.StringIO(newline="")
    writer = csv.DictWriter(out, fieldnames=FIELDS)
    writer.writeheader()
    for row in queue["rows"]:
        writer.writerow({"kind": row["kind"], "id": row["id"], "fingerprint": row["fingerprint"], "decision": "pending"})
    return out.getvalue().encode("utf-8")


def validate_ledger(queue, data):
    reader = csv.DictReader(io.StringIO(data.decode("utf-8-sig"), newline=""))
    require(tuple(reader.fieldnames or ()) == FIELDS, "Unexpected ledger fields")
    current = {(row["kind"], row["id"]): row for row in queue["rows"]}
    seen = set()
    counts = {}
    for row in reader:
        require(set(row) == set(FIELDS) and all(isinstance(v, str) for v in row.values()), "Malformed ledger row")
        key = row["kind"], row["id"]
        require(key in current and key not in seen, "Unknown or duplicate ledger row")
        seen.add(key)
        require(row["fingerprint"] == current[key]["fingerprint"], "Stale or modified review fingerprint")
        status = row["decision"]
        require(status in DECISIONS, "Invalid decision; release approval is not supported")
        if status != "pending":
            require(all(row[k].strip() for k in ("reviewer", "evidence", "notes")), "Review requires named reviewer, evidence and notes")
        if status == "reviewed_candidate":
            require(current[key]["candidateAvailable"], "Cannot review an unbound scene or missing signed course")
            scene=current[key].get("sceneBinding")
            require(not scene or scene["provenance"].get("candidateKind") not in {"study-board","topic-map"},
                    "A study board or topic map cannot receive contextual scene acceptance")
        counts.setdefault(key[0], Counter())[status] += 1
    require(seen == set(current), "Ledger omitted review rows")
    return {"reviewCounts": {k: dict(v) for k,v in counts.items()}, "releaseReady": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("inventory")
    for name in ("init", "check"):
        cmd = sub.add_parser(name)
        cmd.add_argument("--source", required=True, type=Path)
        cmd.add_argument("--output", type=Path, required=True)
        cmd.add_argument("--scene-candidates", type=Path)
    args = parser.parse_args()
    root = args.root.resolve()
    try:
        if args.command == "inventory":
            result = inventory(root)[-1]
        else:
            output = private_path(args.output, root)
            queue = make_queue(root, args.source)
            if args.scene_candidates:
                from v3_phase_g_scene_author import enrich_queue
                queue = enrich_queue(queue, private_path(args.scene_candidates, root))
            ledger = output / "review_ledger.csv"
            queue_path = output / "review_queue.json"
            if args.command == "init":
                require(not ledger.exists() and not queue_path.exists(), "Review already exists; use check or a new output directory")
                atomic_write(queue_path, (json.dumps(queue, ensure_ascii=False, indent=2)+"\n").encode())
                atomic_write(ledger, initial_ledger(queue))
            else:
                require(read_json(queue_path) == queue, "Queue revision changed; preserve old decisions and initialize a new queue")
            result = {"counts": queue["counts"], "referenceOnlyPages": queue["referenceOnlyPages"],
                      **validate_ledger(queue, ledger.read_bytes())}
        print(json.dumps(result, ensure_ascii=False, sort_keys=True))
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
        # No raw private source text or reviewer details in logs.
        print(f"Phase G review rejected ({type(exc).__name__}): {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
