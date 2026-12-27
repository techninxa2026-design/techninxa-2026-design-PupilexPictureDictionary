#!/usr/bin/env python3
"""Register independently authored, private scene candidates for editorial review.

Never approves rights, maps a production sense, copies a source book page, or
creates a runtime binding. Scene files and private queues must stay outside Git.
"""
import argparse
import csv
import io
import json
import math
from pathlib import Path
import re

from PIL import Image

from install_resources import ROOT, atomic_write
from v3_phase_g_review import (FIELDS, digest, fingerprint, initial_ledger,
                               private_path, read_json, require, validate_ledger)

PAGE = re.compile(r"[A-Za-z0-9_-]{1,100}:[0-9]{1,5}\Z")
MAX_BYTES = 32 * 1024 * 1024
MIN_WIDTH = 2400


def page_key(row):
    key = row["id"]
    require(row["kind"] == "page" and PAGE.fullmatch(key), "Invalid page identity")
    return key.replace(":", "--")


def base_payload(row):
    return {k:v for k,v in row.items() if k not in ("kind","id","fingerprint","candidateAvailable","criteria")}


def cross(a,b,c):
    return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])


def intersects(a,b,c,d):
    def on(p,q,r):
        return (abs(cross(p,q,r)) <= 1e-10 and
                min(p[0],q[0])-1e-10 <= r[0] <= max(p[0],q[0])+1e-10 and
                min(p[1],q[1])-1e-10 <= r[1] <= max(p[1],q[1])+1e-10)
    if on(a,b,c) or on(a,b,d) or on(c,d,a) or on(c,d,b):
        return True
    return cross(a,b,c)*cross(a,b,d)<0 and cross(c,d,a)*cross(c,d,b)<0


def inside(point, polygon):
    x,y=point
    result=False
    for a,b in zip(polygon,polygon[1:]+polygon[:1]):
        if (a[1]>y)!=(b[1]>y) and x < (b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0]:
            result=not result
    return result


def polygons_overlap(a,b):
    return (any(intersects(p,q,r,s) for p,q in zip(a,a[1:]+a[:1])
                for r,s in zip(b,b[1:]+b[:1])) or inside(a[0],b) or inside(b[0],a))


def validate_regions(row, regions):
    require(isinstance(regions,list) and len(regions)==len(row["requiredWordIds"]),
            "A region is required for each exact page word; reference pages require none")
    ids=set()
    polygons=[]
    for region in regions:
        require(isinstance(region,dict) and set(region)=={"wordId","polygon","accessibleLabel"}, "Invalid region fields")
        wid=region["wordId"]
        require(isinstance(wid,str) and wid in row["requiredWordIds"] and wid not in ids,"Unknown or duplicate page word")
        ids.add(wid)
        label=region["accessibleLabel"]
        require(isinstance(label,str) and 0<len(label.strip())<=240,"Accessible label required")
        points=region["polygon"]
        require(isinstance(points,list) and 3<=len(points)<=40,"Polygon requires 3–40 vertices")
        for pt in points:
            require(isinstance(pt,list) and len(pt)==2 and all(type(v) in (int,float) and math.isfinite(v) and 0<=v<=1 for v in pt),
                    "Use finite normalized image coordinates")
        poly=[tuple(p) for p in points]
        require(len(set(poly))==len(poly),"Duplicate polygon vertex")
        n=len(poly)
        edges=list(zip(poly,poly[1:]+poly[:1]))
        area=abs(sum(a[0]*b[1]-a[1]*b[0] for a,b in edges))/2
        require(area>=0.0001,"Hotspot too small or degenerate")
        require(not any(intersects(*edges[i],*edges[j]) for i in range(n) for j in range(i+1,n)
                        if j!=i+1 and not(i==0 and j==n-1)),"Self-intersecting hotspot")
        require(not any(polygons_overlap(poly,p) for p in polygons),"Overlapping or touching hotspots")
        polygons.append(poly)
    require(ids==set(row["requiredWordIds"]),"Incomplete page word coverage")


def image_details(path, *, candidate_kind="context-scene"):
    require(path.is_file() and not path.is_symlink() and 0<path.stat().st_size<=MAX_BYTES,"Missing, linked or oversized scene")
    raw=path.read_bytes()
    with Image.open(io.BytesIO(raw)) as image:
        require(image.format in ("PNG","WEBP") and getattr(image,"n_frames",1)==1,"Use static PNG or WebP")
        width,height=image.size
        if candidate_kind == "study-board":
            require(width>=320 and height>=320 and width*height<=30_000_000,
                    "Study board must have a genuine native-scale canvas")
        else:
            require(width>=MIN_WIDTH and height>=600 and width*height<=30_000_000,
                    "Scene requires a genuine 2400px-wide master (no upscaling)")
        image.load()
        colors=image.getcolors(maxcolors=16)
        require(colors is None or len(colors)>8,"Scene lacks visual detail")
        fmt=image.format.lower()
    return raw,{"sha256":digest(raw),"bytes":len(raw),"width":width,"height":height,"format":fmt}


def provenance(value):
    required={"creator","origin","creationEvidence","altText","independentOriginal"}
    require(isinstance(value,dict) and required<=set(value)<=required|{"candidateKind","components","groups"},
            "Creator, origin, creation evidence and accessible scene description required")
    kind=value.get("candidateKind","context-scene")
    require(kind in {"context-scene","reference-gallery","study-board","topic-map"},"Invalid scene candidate type")
    if kind in {"study-board","topic-map"}:
        require(isinstance(value.get("components"),list) and bool(value["components"]),"Picture component revisions required")
        require(all(isinstance(c,dict) and set(c)=={"wordId","imageSha256"} and
                    isinstance(c["wordId"],str) and isinstance(c["imageSha256"],str) and
                    re.fullmatch(r"[0-9a-f]{64}",c["imageSha256"]) for c in value["components"]),
                "Invalid picture component revision")
    else:
        require("components" not in value,"Components are reserved for boards and maps")
    if kind!="topic-map":
        require("groups" not in value,"Only a topic map can define picture groups")
    require(value["independentOriginal"] is True,"Only independently authored candidates are eligible")
    for k in ("creator","origin","creationEvidence","altText"):
        require(isinstance(value[k],str) and 0<len(value[k].strip())<=2000,"Missing origin or accessibility evidence")


def binding(row,path,regions,origin):
    validate_regions(row,regions)
    provenance(origin)
    kind=origin.get("candidateKind","context-scene")
    if kind in {"study-board","topic-map"}:
        require(not row["referenceOnly"] and
                sorted(c["wordId"] for c in origin["components"])==sorted(row["requiredWordIds"]),
                "Draft must include each exact page word once")
        if kind=="topic-map":
            groups=origin.get("groups")
            require(isinstance(groups,list) and 2<=len(groups)<=8,"A topic map needs 2–8 groups")
            labels=set()
            ordered=[]
            for group in groups:
                require(isinstance(group,dict) and set(group)=={"label","wordIds"},"Invalid group")
                label=group["label"]
                require(isinstance(label,str) and label==label.strip() and 0<len(label)<=100
                        and not re.search(r"[\x00-\x1f\x7f\u202a-\u202e\u2066-\u2069]",label)
                        and label.lower() not in labels,"Missing, unsafe or repeated group name")
                labels.add(label.lower())
                ids=group["wordIds"]
                require(isinstance(ids,list) and ids,"Empty picture group")
                ordered.extend(ids)
            require(ordered==[r["wordId"] for r in regions]==[c["wordId"] for c in origin["components"]],
                    "Each picture must appear once in the same order as its numbered region and component")
    elif kind=="reference-gallery":
        require(row["referenceOnly"],"Reference galleries are for reference-only pages")
    raw,meta=image_details(path,candidate_kind=kind)
    name=page_key(row)+"-"+meta["sha256"]+"."+meta["format"]
    return raw, {
        "schemaVersion":1,"status":"private-editorial-candidate-only",
        "pageId":row["id"],"sourceRevision":row["sourceRevision"],
        "pageFingerprint":fingerprint(base_payload(row)),
        "image":name,"imageRevision":meta["sha256"],"asset":meta,
        "regions":regions,"provenance":origin,"rightsReview":"pending",
        "visualReview":"pending","gradedEligibility":False,
    }


def validate_component_revisions(manifest, word_hashes):
    if manifest["provenance"].get("candidateKind") in {"study-board","topic-map"}:
        require(all(word_hashes.get(c["wordId"])==c["imageSha256"]
                    for c in manifest["provenance"]["components"]),
                "A component image revision changed. Rebuild this draft.")


def register(queue, page_id, image, regions, origin, folder):
    rows=[r for r in queue["rows"] if r["kind"]=="page" and r["id"]==page_id]
    require(len(rows)==1,"Unknown page")
    row=rows[0]
    require(row["sceneBinding"] is None and row["fingerprint"]==fingerprint(base_payload(row)),"Register against the unbound source queue")
    raw,manifest=binding(row,image,regions,origin)
    validate_component_revisions(manifest,{r["id"]:r["imageSha256"] for r in queue["rows"] if r["kind"]=="word"})
    if folder.exists():
        existing=enrich_queue(queue,folder)
        require(not any(r.get("sceneBinding") and r["sceneBinding"]["imageRevision"]==manifest["imageRevision"]
                        for r in existing["rows"]),"Duplicate scene raster across pages")
    folder.mkdir(parents=True,exist_ok=True)
    file=folder/manifest["image"]
    descriptor=folder/(page_key(row)+".json")
    require(not descriptor.exists() and not descriptor.is_symlink(),"Page already registered; use new revision directory")
    require(not file.exists() and not file.is_symlink(),"Scene asset already exists")
    atomic_write(file,raw)
    try:
        atomic_write(descriptor,(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n").encode())
    except OSError:
        file.unlink(missing_ok=True)
        raise
    return manifest


def verify(row, folder, descriptor):
    require(descriptor.is_file() and not descriptor.is_symlink(),"Linked or missing scene descriptor")
    manifest=read_json(descriptor)
    require(isinstance(manifest,dict) and isinstance(manifest.get("image"),str),"Invalid scene descriptor")
    image=manifest["image"]
    require(re.fullmatch(re.escape(page_key(row))+r"-[0-9a-f]{64}\.(png|webp)",image),"Invalid scene file name")
    path=folder/image
    require(path.resolve().parent==folder.resolve(),"Scene escapes private directory")
    raw,expected=binding(row,path,manifest["regions"],manifest["provenance"])
    require(manifest==expected,"Scene revision, data or pending-only review status changed")
    return manifest,raw


def enrich_queue(queue, folder):
    """Deterministically derive a queue from a verified source plus candidates."""
    folder=folder.resolve()
    require(folder.is_dir(),"Private scene directory missing")
    allowed=set()
    rows=[]
    hashes=set()
    word_hashes={r["id"]:r["imageSha256"] for r in queue["rows"] if r["kind"]=="word"}
    for row in queue["rows"]:
        if row["kind"]!="page":
            rows.append(row)
            continue
        require(row["sceneBinding"] is None and row["fingerprint"]==fingerprint(base_payload(row)),"Expected unbound base source queue")
        descriptor=folder/(page_key(row)+".json")
        if not descriptor.exists() and not descriptor.is_symlink():
            rows.append(row)
            continue
        manifest,_=verify(row,folder,descriptor)
        validate_component_revisions(manifest,word_hashes)
        require(manifest["imageRevision"] not in hashes,"Duplicate scene raster across pages")
        hashes.add(manifest["imageRevision"])
        allowed.update((descriptor.name,manifest["image"]))
        bound={**row,"sceneBinding":manifest,"candidateAvailable":True}
        bound["fingerprint"]=fingerprint(base_payload(bound))
        rows.append(bound)
    require({p.name for p in folder.iterdir()}==allowed,"Unexpected scene directory contents")
    return {**queue,"rows":rows}


def migrate_ledger(old, old_bytes, new):
    validate_ledger(old,old_bytes)
    prior={(r["kind"],r["id"]):r for r in csv.DictReader(io.StringIO(old_bytes.decode("utf-8-sig")))}
    result=[]
    archived=[]
    for row in csv.DictReader(io.StringIO(initial_ledger(new).decode())):
        before=prior.pop((row["kind"],row["id"]),None)
        if before and before["fingerprint"]==row["fingerprint"]:
            result.append(before)
        else:
            result.append(row)
            if before:
                archived.append(before)
    archived.extend(prior.values())
    out=io.StringIO(newline="")
    writer=csv.DictWriter(out,fieldnames=FIELDS)
    writer.writeheader()
    writer.writerows(result)
    data=out.getvalue().encode()
    validate_ledger(new,data)
    return data,archived


def main():
    from v3_phase_g_review import make_queue
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT)
    parser.add_argument("--source",type=Path,required=True)
    parser.add_argument("--scenes",type=Path,required=True)
    sub=parser.add_subparsers(dest="command",required=True)
    r=sub.add_parser("register")
    r.add_argument("--page",required=True)
    r.add_argument("--image",type=Path,required=True)
    r.add_argument("--regions",type=Path,required=True)
    r.add_argument("--provenance",type=Path,required=True)
    sub.add_parser("check")
    q=sub.add_parser("requeue")
    q.add_argument("--previous",type=Path,required=True)
    q.add_argument("--output",type=Path,required=True)
    a=parser.parse_args()
    try:
        folder=private_path(a.scenes,a.root)
        base=make_queue(a.root,a.source)
        if a.command=="register":
            register(base,a.page,a.image,read_json(a.regions),read_json(a.provenance),folder)
        queue=enrich_queue(base,folder)
        if a.command=="requeue":
            previous=private_path(a.previous,a.root)
            output=private_path(a.output,a.root)
            require(not output.exists(),"Use a fresh private output folder")
            old=read_json(previous/"review_queue.json")
            require(old["sourceSha256"]==base["sourceSha256"],"Source changed; separate editorial migration required")
            data,archived=migrate_ledger(old,(previous/"review_ledger.csv").read_bytes(),queue)
            output.mkdir(parents=True)
            atomic_write(output/"review_queue.json",(json.dumps(queue,ensure_ascii=False,indent=2)+"\n").encode())
            atomic_write(output/"review_ledger.csv",data)
            atomic_write(output/"superseded_decisions.json",(json.dumps(archived,ensure_ascii=False,indent=2)+"\n").encode())
        pages=[r for r in queue["rows"] if r["kind"]=="page"]
        kinds = [r["sceneBinding"]["provenance"].get("candidateKind", "context-scene")
                 for r in pages if r["candidateAvailable"]]
        print(json.dumps({"candidatePages":len(kinds),
                          "studyBoardDrafts":kinds.count("study-board"),
                          "topicMapDrafts":kinds.count("topic-map"),
                          "referenceGalleryCandidates":kinds.count("reference-gallery"),
                          "contextSceneCandidates":kinds.count("context-scene"),
                          "contextualScenesApproved":0,
                          "totalPages":len(pages),"releaseReady":False}))
        return 0
    except (OSError,ValueError,KeyError,TypeError,AttributeError,Image.DecompressionBombError):
        print("Scene authoring rejected: check private paths, independent origin, exact word coverage, geometry, master size and revision.")
        return 2


if __name__=="__main__":
    raise SystemExit(main())
