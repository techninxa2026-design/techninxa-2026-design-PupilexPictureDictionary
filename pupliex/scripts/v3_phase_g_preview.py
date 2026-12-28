"""Stage verified private page previews in a local Flutter debug checkout.

The written resources are private. Use a dedicated checkout, never distribute
this build. No ledger, source art, legacy hotspot, or approval enters the index.
"""
import argparse
import hashlib
import os
import struct
import tempfile
import json
import re
from pathlib import Path

from install_resources import ROOT, atomic_write
from v3_phase_g_review import (digest, make_queue, private_path, read_json,
                               require, validate_ledger)
from v3_phase_g_scene_author import enrich_queue


def glossary_bytes(folder, queue):
    """Older checkpoints without language drafts remain usable."""
    path = folder / "private-glosses.json"
    require(not path.is_symlink(), "Linked glossary")
    if not path.exists():
        return None
    raw = path.read_bytes()
    require(len(raw) <= 2 * 1024 * 1024, "Oversized glossary")
    data = read_json(path)
    require(raw == path.read_bytes() and data["schemaVersion"] == 1
            and data["status"] == "pending-language-and-rights-review"
            and data["gradedEligibility"] is False and data["releaseEligible"] is False
            and data["sourceSha256"] == queue["sourceSha256"], "Invalid draft revision")
    require(set(data) == {"schemaVersion", "sourceSha256", "status", "gradedEligibility",
                          "releaseEligible", "origin", "entries"}, "Unexpected private fields")
    remaining = {r["id"]: r["identitySha256"] for r in queue["rows"] if r["kind"] == "word"}
    require(isinstance(data["entries"], list), "Invalid glossary")
    for row in data["entries"]:
        require(isinstance(row, dict) and row["id"] in remaining and
                row["identity"] == remaining.pop(row["id"]), "Mismatched word")
        keys = {"id", "identity", "status"}
        if row["status"] == "source-unclear":
            require(set(row) == keys, "Unclear source must not supply a translation")
            continue
        require(row["status"] == "pending" and set(row) == keys | {"bn", "es"},
                "Expected ungraded draft pair")
        for code in ("bn", "es"):
            s = row[code]
            require(isinstance(s, str) and 0 < len(s) <= 256 and s.strip() == s and
                    not re.search(r"[\x00-\x1f\x7f\u202a-\u202e\u2066-\u2069]", s),
                    "Invalid draft text")
        require(re.search(r"[\u0980-\u09ff]", row["bn"]) and
                re.search(r"[a-záéíóúüñ]", row["es"], re.I) and
                not re.search(r"[\u0980-\u09ff]", row["es"]), "Wrong script")
    require(not remaining, "Incomplete draft coverage")
    return raw


def write_study_file(root, destination, corpus, glosses, index, images):
    """Portable development data for a matching Git checkout. No review ledger or key."""
    require(not destination.is_symlink(), "Use a new file")
    destination = private_path(destination, root)
    require(destination.suffix == ".pxstudy" and not destination.exists(), "Use a new .pxstudy file")
    require(glosses and 0 < len(corpus) <= 8 * 1024 * 1024, "Study needs a glossary and source")
    require(0 < len(images) <= 512, "Invalid page count")
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent) as temp:
        draft = Path(temp) / "study"
        with draft.open("xb") as handle:
            handle.write(struct.pack(">8sIII", b"PXSTUDY1", len(corpus), len(glosses), len(index)))
            for payload in (corpus, glosses, index):
                handle.write(payload)
            for path, _, expected in images:
                data = path.read_bytes()
                require(not path.is_symlink() and digest(data) == expected, "Image changed")
                handle.write(data)
                require(handle.tell() <= 192 * 1024 * 1024, "Study file too large")
        with draft.open("rb") as handle:
            revision = hashlib.file_digest(handle, "sha256").hexdigest()
        os.link(draft, destination)
    return {"studySha256": revision, "studyBytes": destination.stat().st_size}


def stage(root, source, checkpoint, *, enforce_scope=True, portable=None):
    root = root.resolve()
    folder = private_path(checkpoint, root)
    scenes = folder / "scene_candidates"
    require(not scenes.is_symlink(), "Invalid scene folder")
    data = source.read_bytes()
    queue = enrich_queue(make_queue(root, source, enforce_scope=enforce_scope), scenes)
    require(queue["sourceSha256"] == digest(data), "Source changed during verification")
    require(read_json(folder / "review_queue.json") == queue, "Stale review queue")
    validate_ledger(queue, (folder / "review_ledger.csv").read_bytes())
    assets = root / "assets"
    target = assets / "generated_words"
    corpus = assets / "data/pupilex.json"
    for p in (assets, target, corpus.parent, corpus):
        require(not p.is_symlink(), "Linked output path")
    require(not corpus.exists() or corpus.read_bytes() == data,
            "Existing dictionary differs. Use a clean private checkout.")
    pages = []
    images = []
    for row in queue["rows"]:
        if row["kind"] != "page":
            continue
        item = row["sceneBinding"]
        require(item and item["gradedEligibility"] is False, "Every page needs a draft")
        meta = item["asset"]
        require(meta["bytes"] <= 32 * 1024 * 1024, "Image too large")
        origin = item["provenance"]
        pages.append({
            "topic": row["topicId"], "page": row["page"],
            "kind": origin.get("candidateKind", "context-scene"),
            **({"groups": origin["groups"]} if origin.get("candidateKind") == "topic-map" else {}),
            "alt": origin["altText"], "regions": item["regions"], **meta,
        })
        images.append((scenes / item["image"], f"private-{meta['sha256']}.{meta['format']}", meta["sha256"]))
    # Flutter bundles every file in this directory. A fresh index alone
    # cannot prevent a superseded page from being shipped alongside it.
    expected_images = {name for _, name, _ in images}
    allowed = expected_images | {"private-scenes.json", "private-glosses.json"}
    require(all(not p.is_symlink() and p.is_file() and p.name in allowed
                for p in target.glob("private-*")),
            "Unrelated private files in the asset directory. Archive the previous preview outside the checkout before staging.")
    manifest = {
        "version": 1, "mode": "development-preview", "gradedEligibility": False,
        "sourceSha256": digest(data),
        "wordManifestSha256": digest((target / "bundled/manifest.json").read_bytes()),
        "pages": pages,
    }
    glosses = glossary_bytes(folder, queue)
    glossary_file = target / "private-glosses.json"
    require(not glossary_file.is_symlink(), "Linked glossary output")
    if glosses is not None:
        manifest["glossarySha256"] = digest(glosses)
    else:
        require(not glossary_file.exists(), "Old glossary in checkout. Use a fresh preview directory.")
    metadata = folder / "checkpoint.json"
    if metadata.exists() or metadata.is_symlink():
        require(metadata.is_file() and not metadata.is_symlink(), "Invalid checkpoint")
        saved = read_json(metadata)
        summary = saved["reviewSummary"]
        require(isinstance(summary, dict), "Checkpoint coverage must be an object")
        maps = [p for p in pages if p["kind"] == "topic-map"]
        scenes_only = [p for p in pages if p["kind"] == "context-scene"]
        actual = {
            "privatePageCandidates": len(pages),
            "studyBoardDrafts": sum(p["kind"] == "study-board" for p in pages),
            "referenceGalleryCandidates": sum(p["kind"] == "reference-gallery" for p in pages),
            "topicMapDrafts": len(maps),
            "topicMapGroups": sum(len(p["groups"]) for p in maps),
            "topicMapHotspots": sum(len(p["regions"]) for p in maps),
            "contextualSceneCandidates": len(scenes_only),
            "contextualSceneHotspots": sum(len(p["regions"]) for p in scenes_only),
            "exactTotalRegionBindings": sum(len(p["regions"]) for p in pages),
        }
        require(saved["sourceRevision"] == digest(data) and summary.get("releaseReady") is False
                and all((not maps and k.startswith("topicMap") and k not in summary) or
                        (type(summary.get(k)) is int and summary[k] == v)
                        for k, v in actual.items()), "Checkpoint coverage does not match staged pages")
    index = json.dumps(manifest, ensure_ascii=False, separators=(",", ":")).encode()
    require(len(index) <= 4 * 1024 * 1024, "Index too large")
    if portable is not None:
        report = write_study_file(root, portable, data, glosses, index, images)
        return {**report, "pages": len(pages), "hotspots": sum(len(p["regions"]) for p in pages),
                "gradedEligibility": False, "releaseReady": False}
    # Immutable, content-addressed files first. The old index remains usable
    # until the last atomic write even if a copy is interrupted.
    for src, name, expected in images:
        raw = src.read_bytes()
        require(not src.is_symlink() and digest(raw) == expected, "Raster changed")
        dst = target / name
        require(not dst.is_symlink(), "Linked preview destination")
        if not dst.exists() or digest(dst.read_bytes()) != expected:
            atomic_write(dst, raw)
    if not corpus.exists():
        corpus.parent.mkdir(parents=True, exist_ok=True)
        with corpus.open("xb") as handle:
            handle.write(data)
    if glosses is not None:
        atomic_write(glossary_file, glosses)
    atomic_write(target / "private-scenes.json", index)
    return {"pages": len(pages), "hotspots": sum(len(p["regions"]) for p in pages),
            "gradedEligibility": False, "releaseReady": False}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--checkpoint", required=True, type=Path)
    parser.add_argument("--portable", type=Path, help="Create one private .pxstudy file outside Git without staging any assets")
    args = parser.parse_args()
    try:
        print(json.dumps(stage(ROOT, args.source, args.checkpoint, portable=args.portable)))
    except (ValueError, OSError, TypeError, KeyError) as error:
        parser.exit(2, f"Private preview rejected ({type(error).__name__}). Check source, ledger and asset revisions.\n")
