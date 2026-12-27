#!/usr/bin/env python3
"""Atomically upgrade private boards and topic maps without approving artwork.

This is a revision migration, never a rights/editorial approval or runtime import.
Existing scene files, queue and ledger are kept unchanged; replaced raster,
descriptor and ledger decision are archived in the fresh output directory.
"""
import argparse
import json
from pathlib import Path
import shutil
import tempfile

from PIL import Image
from install_resources import ROOT, atomic_write
from v3_phase_g_review import digest, private_path, read_json, require, validate_ledger
from v3_phase_g_scene_author import binding, enrich_queue, migrate_ledger, page_key
from v3_phase_g_study_boards import checked_words


def json_bytes(data):
    return (json.dumps(data, ensure_ascii=False, indent=2)+"\n").encode()


def upgrade(root, base, old, old_ledger, old_folder, batch_folder, replacements, output):
    """Migrate matching board revisions only, with all-or-nothing validation."""
    root=root.resolve()
    old_folder=private_path(old_folder,root)
    batch_folder=private_path(batch_folder,root)
    output=private_path(output,root)
    require(not output.exists() and not output.is_symlink(), "Choose a fresh output directory")
    require(all(not output.is_relative_to(p) and not p.is_relative_to(output)
                for p in (old_folder,batch_folder)), "Output must be separate from input folders")
    checked_words(root,base)
    require(enrich_queue(base,old_folder)==old,"Saved queue and registered scene revisions differ")
    validate_ledger(old,old_ledger)
    require(isinstance(replacements,list) and replacements,"Provide at least one replacement")
    base_pages={r["id"]:r for r in base["rows"] if r["kind"]=="page"}
    old_pages={r["id"]:r for r in old["rows"] if r["kind"]=="page"}
    seen=set()
    prepared=[]
    for entry in replacements:
        require(isinstance(entry,dict) and set(entry)=={
            "pageId","previousImageSha256","image","imageSha256","regions","provenance"
        },"Unexpected replacement fields")
        pid=entry["pageId"]
        require(pid in base_pages and pid not in seen,"Unknown or duplicate replacement page")
        seen.add(pid)
        prior=old_pages[pid]["sceneBinding"]
        previous_kind=prior and prior["provenance"].get("candidateKind")
        require(previous_kind in {"study-board","topic-map"},
                "Only study boards and topic maps can be upgraded")
        require(prior["imageRevision"]==entry["previousImageSha256"],"Stale board revision")
        replacement=entry["provenance"].get("candidateKind")
        require(replacement=="context-scene" or
                (previous_kind=="study-board" and replacement=="topic-map"),
                "Replace a board with a map or scene, or a map with a contextual scene")
        name=entry["image"]
        require(isinstance(name,str) and name==Path(name).name and name not in ("",".",".."),
                "Use a local candidate filename")
        image=batch_folder/name
        require(not image.is_symlink() and image.resolve().parent==batch_folder,
                "Candidate must be a real local file")
        raw,manifest=binding(base_pages[pid],image,entry["regions"],entry["provenance"])
        require(digest(raw)==entry["imageSha256"] and manifest["imageRevision"]!=prior["imageRevision"],
                "Candidate raster revision differs or is unchanged")
        prepared.append((pid,prior,raw,manifest))
    output.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="pupilex-scene-upgrade-",dir=output.parent) as tmp:
        stage=Path(tmp)/"revision"
        scene_folder=stage/"scene_candidates"
        shutil.copytree(old_folder,scene_folder)
        archive=stage/"superseded_scene_candidates"
        archive.mkdir()
        for pid,prior,raw,manifest in prepared:
            descriptor=page_key(base_pages[pid])+".json"
            for name in (descriptor,prior["image"]):
                (scene_folder/name).rename(archive/name)
            require(not (scene_folder/manifest["image"]).exists(),"Replacement raster already exists")
            atomic_write(scene_folder/manifest["image"],raw)
            atomic_write(scene_folder/descriptor,json_bytes(manifest))
        queue=enrich_queue(base,scene_folder)  # all untouched and replaced page bindings
        ledger,history=migrate_ledger(old,old_ledger,queue)
        require({(d["kind"],d["id"]) for d in history}=={("page",pid) for pid in seen},
                "Unexpected changed review rows")
        counts=validate_ledger(queue,ledger)
        atomic_write(stage/"review_queue.json",json_bytes(queue))
        atomic_write(stage/"review_ledger.csv",ledger)
        atomic_write(stage/"superseded_decisions.json",json_bytes(history))
        atomic_write(stage/"superseded_page_rows.json",json_bytes([old_pages[pid] for pid in sorted(seen)]))
        report={"replacedStudyBoards":sum(p["provenance"]["candidateKind"]=="study-board"
                                          for _,p,_,_ in prepared),
                "replacedTopicMaps":sum(p["provenance"]["candidateKind"]=="topic-map"
                                         for _,p,_,_ in prepared),
                "topicMapDrafts":sum(
                    r["kind"]=="page" and r["sceneBinding"] is not None and
                    r["sceneBinding"]["provenance"].get("candidateKind")=="topic-map" for r in queue["rows"]),
                "contextualSceneCandidates":sum(
                    r["kind"]=="page" and r["sceneBinding"] is not None and
                    r["sceneBinding"]["provenance"].get("candidateKind","context-scene")=="context-scene" and
                    not r["referenceOnly"] for r in queue["rows"]),
                "studyBoardDrafts":sum(
                    r["kind"]=="page" and r["sceneBinding"] is not None and
                    r["sceneBinding"]["provenance"].get("candidateKind")=="study-board" for r in queue["rows"]),
                "replacedHotspotBindings":sum(len(m["regions"]) for _,_,_,m in prepared),
                **counts}
        atomic_write(stage/"revision_summary.json",json_bytes(report))
        require(not output.exists(),"Output was created concurrently")
        stage.rename(output)
    return report


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    parser.add_argument("--unbound-queue",type=Path,required=True)
    parser.add_argument("--previous-queue",type=Path,required=True)
    parser.add_argument("--previous-ledger",type=Path,required=True)
    parser.add_argument("--previous-scenes",type=Path,required=True)
    parser.add_argument("--batch",type=Path,required=True,help="Private JSON array; rasters alongside it")
    parser.add_argument("--output",type=Path,required=True)
    args=parser.parse_args()
    try:
        root=args.root.resolve()
        batch=private_path(args.batch,root)
        report=upgrade(root,read_json(private_path(args.unbound_queue,root)),
            read_json(private_path(args.previous_queue,root)),private_path(args.previous_ledger,root).read_bytes(),
            args.previous_scenes,batch.parent,read_json(batch),args.output)
        print(json.dumps(report,sort_keys=True))
        return 0
    except (OSError,ValueError,KeyError,TypeError,AttributeError,Image.DecompressionBombError):
        print("Scene upgrade rejected: verify private input paths, scene/queue revisions, precise geometry and pending-only provenance.")
        return 2


if __name__=="__main__":
    raise SystemExit(main())
