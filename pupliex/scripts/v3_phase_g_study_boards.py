#!/usr/bin/env python3
"""Compile owner-private, native-scale study-board drafts, never release scenes.

The inputs are already generated vocabulary candidates. This does not establish
independent sense mapping, replace contextual scenes, or grant editorial/rights
approval. Output belongs outside Git.
"""
import argparse
from collections import Counter
import hashlib
import io
import json
import math
from pathlib import Path
import tempfile

from PIL import Image, ImageDraw

from install_resources import ROOT, atomic_write
from v3_phase_g_review import (digest, fingerprint, inventory, make_queue,
                                private_path, read_json, require)
from v3_phase_g_scene_author import (base_payload, binding, enrich_queue, page_key)

TILE = 320
GAP = 24
MARGIN = 32
MAX_COLS = 7
BUILD_VERSION = "native-study-grid-v1"


def checked_words(root, queue):
    """Verify checkpoint bindings against the exact preview inventory and page map."""
    manifest,_,_,_,public=inventory(root,decode=False)
    require(queue.get("status")=="owner-private-editorial-triage-only" and
            queue.get("schemaVersion")==1 and queue.get("publicInventory")==public,
            "Queue must be a matching owner-private review checkpoint")
    rows=queue["rows"]
    require(len({(r["kind"],r["id"]) for r in rows})==len(rows) and
            dict(Counter(r["kind"] for r in rows))==queue["counts"],
            "Checkpoint row/count mismatch")
    words={r["id"]:r for r in rows if r["kind"]=="word"}
    require(set(words)==set(manifest),"Checkpoint word IDs differ from asset inventory")
    for r in rows:
        require(fingerprint(base_payload(r))==r["fingerprint"],"Modified checkpoint fingerprint")
    for wid,row in words.items():
        m=manifest[wid]
        identity=digest(json.dumps([wid,row["sourceText"],row["sourceKind"],row["topicId"],row["page"]],
                                   ensure_ascii=False,separators=(",",":")).encode())
        require(row["candidateAvailable"] and row["imageSha256"]==m["sha256"] and
                row["identitySha256"]==m["identitySha256"]==identity and
                row["image"]=="assets/generated_words/bundled/"+m["file"],
                "Checkpoint word revision or image identity differs")
    pages=[r for r in rows if r["kind"]=="page"]
    wanted=[]
    for page in pages:
        require(page["sceneBinding"] is None and not page["candidateAvailable"] and
                page["sourceRevision"]==queue["sourceSha256"] and
                page["referenceOnly"]==(not page["requiredWordIds"]),
                "Expected unbound exact source page")
        ids=page["requiredWordIds"]
        require(len(ids)==len(set(ids)) and all(w in words and
                words[w]["topicId"]==page["topicId"] and words[w]["page"]==page["page"]
                for w in ids),"Page word membership differs")
        wanted.extend(ids)
    require(Counter(wanted)==Counter({w:1 for w in words}),"Page coverage is not exactly once")
    return words,pages


def layout(page, words):
    # New layout: reorder independently by a stable cryptographic sort, not the
    # licensed source's presentation order or object coordinates.
    ids=sorted(page["requiredWordIds"],
               key=lambda wid: hashlib.sha256((BUILD_VERSION+"|"+page["id"]+"|"+wid).encode()).digest())
    require(ids and all(w in words for w in ids),"Study board requires exact nonempty word IDs")
    cols=min(MAX_COLS,len(ids),max(2,math.ceil(math.sqrt(len(ids)*1.25))))
    rows=math.ceil(len(ids)/cols)
    return ids,cols,rows


def build_board(root,page,words,destination):
    ids,cols,rows=layout(page,words)
    width=cols*TILE+(cols-1)*GAP+2*MARGIN
    height=rows*TILE+(rows-1)*GAP+2*MARGIN
    require(width*height<=30_000_000,"Oversized study board")
    canvas=Image.new("RGB",(width,height),"#e8eff1")
    draw=ImageDraw.Draw(canvas)
    regions=[]
    components=[]
    for i,wid in enumerate(ids):
        word=words[wid]
        path=root/word["image"]
        require(path.is_file() and not path.is_symlink() and
                path.resolve().is_relative_to((root/"assets/generated_words/bundled").resolve()),
                "Candidate image path is unsafe")
        raw=path.read_bytes()
        require(digest(raw)==word["imageSha256"],"Candidate image revision changed")
        with Image.open(io.BytesIO(raw)) as image:
            require(TILE<=image.width==image.height<=4096 and getattr(image,"n_frames",1)==1,
                    "Study boards require static square pictures at least 320px wide")
            tile=image.convert("RGB")
            tile.thumbnail((TILE,TILE), Image.Resampling.LANCZOS)
        x=MARGIN+(i%cols)*(TILE+GAP)
        y=MARGIN+(i//cols)*(TILE+GAP)
        draw.rectangle((x-2,y-2,x+TILE+1,y+TILE+1),fill="#c0d2d7")
        canvas.paste(tile,(x,y))
        regions.append({"wordId":wid,"polygon":[[x/width,y/height],[(x+TILE)/width,y/height],
                         [(x+TILE)/width,(y+TILE)/height],[x/width,(y+TILE)/height]],
                        "accessibleLabel":word["sourceText"]})
        components.append({"wordId":wid,"imageSha256":word["imageSha256"]})
    canvas.save(destination,format="WEBP",quality=86,method=4)
    return regions,{"creator":"Pupilex owner-local AI-assisted candidate compiler",
        "origin":"New independently ordered layout of existing generated 320px candidate thumbnails, compressed as WebP; no source book pixels, page arrangement, or original hotspot coordinates. Native-scale study-board draft, not a contextual master.",
        "creationEvidence":BUILD_VERSION+" component fingerprint "+fingerprint(components),
        "altText":f"Study board for {page['topicTitle']}, with {len(ids)} separately selectable illustrated vocabulary tiles; contextual equivalence and individual cues remain unreviewed.",
        "independentOriginal":True,"candidateKind":"study-board","components":components}


def compile_boards(root, queue, output):
    root=root.resolve()
    output=private_path(output,root)
    require(not output.exists() and not output.is_symlink(),"Use a fresh private output directory")
    words,pages=checked_words(root,queue)
    output.parent.mkdir(parents=True,exist_ok=True)
    # Build in a private staging directory. A validation failure leaves no partial
    # registered scene directory and does not overwrite previous editorial work.
    with tempfile.TemporaryDirectory(prefix="pupilex-study-",dir=output.parent) as tmp:
        folder=Path(tmp)/"scenes"
        folder.mkdir()
        for page in pages:
            if page["referenceOnly"]:
                continue
            image=Path(tmp)/(page_key(page)+".webp")
            regions,origin=build_board(root,page,words,image)
            raw,descriptor=binding(page,image,regions,origin)
            atomic_write(folder/descriptor["image"],raw)
            atomic_write(folder/(page_key(page)+".json"),
                         (json.dumps(descriptor,ensure_ascii=False,indent=2)+"\n").encode())
            image.unlink()
        enriched=enrich_queue(queue,folder)
        count=sum(r["kind"]=="page" and r.get("sceneBinding",{} ) is not None and
                  r["sceneBinding"]["provenance"].get("candidateKind")=="study-board"
                  for r in enriched["rows"])
        require(count==sum(not r["referenceOnly"] for r in pages),"Incomplete study-board compilation")
        require(not output.exists(),"Output created concurrently")
        folder.rename(output)
    return {"studyBoards":count,"referencePagesStillUnbound":sum(r["referenceOnly"] for r in pages),
            "exactTileBindings":len(words),"contextualScenesApproved":0,"releaseReady":False}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    source=parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--source",type=Path,help="Authorized owner-local source; preferred")
    source.add_argument("--checkpoint-queue",type=Path,help="Verified saved unbound queue; not new source authentication")
    parser.add_argument("--output",type=Path,required=True)
    args=parser.parse_args()
    try:
        root=args.root.resolve()
        queue=make_queue(root,args.source,decode=False) if args.source else read_json(private_path(args.checkpoint_queue,root))
        print(json.dumps(compile_boards(root,queue,args.output),sort_keys=True))
        return 0
    except (OSError,ValueError,KeyError,TypeError,AttributeError,Image.DecompressionBombError):
        print("Study board rejected: check private checkpoint, exact candidate revisions and output path.")
        return 2


if __name__=="__main__":
    raise SystemExit(main())
