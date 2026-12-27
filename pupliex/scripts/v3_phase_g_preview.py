"""Stage verified private page previews in a local Flutter debug checkout.

The written resources are private. Use a dedicated checkout, never distribute
this build. No ledger, source art, legacy hotspot, or approval enters the index.
"""
import argparse
import json
from pathlib import Path

from install_resources import ROOT, atomic_write
from v3_phase_g_review import (digest, make_queue, private_path, read_json,
                               require, validate_ledger)
from v3_phase_g_scene_author import enrich_queue


def stage(root, source, checkpoint, *, enforce_scope=True):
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
            "alt": origin["altText"], "regions": item["regions"], **meta,
        })
        images.append((scenes / item["image"], f"private-{meta['sha256']}.{meta['format']}", meta["sha256"]))
    manifest = {
        "version": 1, "mode": "development-preview", "gradedEligibility": False,
        "sourceSha256": digest(data),
        "wordManifestSha256": digest((target / "bundled/manifest.json").read_bytes()),
        "pages": pages,
    }
    index = json.dumps(manifest, ensure_ascii=False, separators=(",", ":")).encode()
    require(len(index) <= 4 * 1024 * 1024, "Index too large")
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
    atomic_write(target / "private-scenes.json", index)
    return {"pages": len(pages), "hotspots": sum(len(p["regions"]) for p in pages),
            "gradedEligibility": False, "releaseReady": False}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--checkpoint", required=True, type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps(stage(ROOT, args.source, args.checkpoint)))
    except (ValueError, OSError, TypeError, KeyError) as error:
        parser.exit(2, f"Private preview rejected ({type(error).__name__}). Check source, ledger and asset revisions.\n")
