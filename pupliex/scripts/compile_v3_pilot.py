#!/usr/bin/env python3
"""Compile original static 2D review candidates. Never grant editorial approval."""
import argparse
import hashlib
import io
import json
import re
import shutil
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path
import cairosvg
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "content/v3_pilot"
ALLOWED = {"svg", "rect", "circle", "ellipse", "path", "g"}
ATTRS = set("width height viewBox x y rx ry cx cy r d fill stroke stroke-width stroke-linecap stroke-linejoin transform".split())

def check(ok, message):
    if not ok:
        raise ValueError(message)

def sha(data):
    return hashlib.sha256(data).hexdigest()

def safe_path(path):
    check(isinstance(path,str) and 0 < len(path) <= 240 and all(re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*",p) and not p.endswith(".") for p in path.split("/")), "unsafe path")
    return path

def source_image(path, scene):
    check(path.is_file() and not path.is_symlink(), f"missing master {path}")
    raw = path.read_bytes()
    check(len(raw)<500000 and b"<!DOCTYPE" not in raw.upper() and b"<!ENTITY" not in raw.upper(), "unsafe XML")
    root=ET.fromstring(raw)
    for node in root.iter():
        check(node.tag in {"{http://www.w3.org/2000/svg}"+x for x in ALLOWED}, "unsafe SVG element")
        check(set(node.attrib)<=ATTRS, "unsafe SVG attribute")
        check(all(not any(x in v.lower() for x in ("url(","javascript:","http:","https:","data:")) for v in node.attrib.values()), "external reference")
    w,h=int(root.attrib["width"]),int(root.attrib["height"])
    check(0<w<=4096 and 0<h<=4096 and (w>=2400 if scene else max(w,h)>=1600),"invalid master size")
    im=Image.open(io.BytesIO(cairosvg.svg2png(bytestring=raw,unsafe=False))).convert("RGB")
    check(im.size==(w,h) and im.getcolors(maxcolors=4) is None, "blank or inadequate master")
    return im,sha(raw)

def bounds(poly):
    check(len(poly)>=3 and all(len(p)==2 and all(isinstance(v,(int,float)) and 0<=v<=1 for v in p) for p in poly),"invalid polygon")
    area=abs(sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(poly,poly[1:]+poly[:1])))/2
    check(area>1e-6,"degenerate hotspot")
    return min(p[0] for p in poly),min(p[1] for p in poly),max(p[0] for p in poly),max(p[1] for p in poly)

def validate(reg):
    check(reg["schemaVersion"]==1,"unknown pilot version")
    media,scenes=reg["media"],reg["scenes"]
    lookup={m["assetId"]:m for m in media}
    rights={r["rightsId"]:r for r in reg["rights"]}
    words=[m for m in media if m["type"]!="scene"]
    check(len(lookup)==len(media)==105 and len(rights)==len(reg["rights"]),"duplicate/scope mismatch")
    check(len(words)==reg["conceptTarget"]==100 and len({m["conceptId"] for m in words})==len({m["senseId"] for m in words})==100,"concept count")
    check({m["semanticType"] for m in words}=={"noun","action","abstract"},"semantic group")
    check(len(scenes)==reg["sceneTarget"]==5 and len({s["sceneId"] for s in scenes})==5,"scene count")
    check(len({m["master"] for m in media})==105,"reused master")
    for m in media:
        safe_path(m["master"])
        check(m["acquired"] and m["mapped"] and m["revision"]>0,"missing mapping")
        check(m["type"] in {"illustration","sequence","scene","photo"},"invalid type")
        check(all(m[k] in {"pending","approved","rejected"} for k in ("visualReview","rightsReview","gradedReview")),"invalid review")
        r=rights[m["rightsId"]]
        check(all(r[k] for k in ("creator","sourceUrl","license","licenseVersion","attribution","evidenceRef")),"missing provenance")
        if r["reviewStatus"]=="approved":
            check(r["commercialUse"] and r["redistribution"] and r["modificationsAllowed"] and r["modelRelease"]!="missing" and r["propertyRelease"]!="missing" and r["reviewerId"] and r["reviewedAt"] is not None,"invalid rights approval")
        if m["rightsReview"]=="approved":
            check(r["reviewStatus"]=="approved","asset rights not cleared")
        if m["gradedReview"]=="approved":
            check(m["visualReview"]==m["rightsReview"]=="approved" and m["gradedCapabilities"],"unreviewed graded asset")
        else:
            check(not m["gradedCapabilities"],"ungraded capability")
        if "approved" in (m["visualReview"],m["rightsReview"],m["gradedReview"]):
            check(m["reviewerId"] and m["reviewedAt"] is not None and m.get("reviewedMasterSha256"),"missing revision-bound review")
    senses={m["senseId"] for m in words}
    for s in scenes:
        m=lookup[s["assetId"]]
        check(m["type"]=="scene" and m["revision"]==s["imageRevision"],"stale scene")
        check(len({h["order"] for h in s["hotspots"]})==len(s["hotspots"]),"duplicate hotspot")
        regions=[]
        for h in s["hotspots"]:
            check(h["senseId"] in senses and h["label"] and h["accessibleLabelKey"] and h["overlapRule"]=="reject","invalid hotspot relation")
            x,y,X,Y=bounds(h["polygon"])
            check(all(min(X,b[2])<=max(x,b[0]) or min(Y,b[3])<=max(y,b[1]) for b in regions),"overlapping bounds")
            regions.append((x,y,X,Y))
    return words

def compile_pilot(reg,target):
    words=validate(reg)
    with tempfile.TemporaryDirectory(prefix="pilot-",dir=target.parent) as tmp:
        stage=Path(tmp)
        out=[]; source_hashes=set(); pixel_hashes=set(); cards=[]
        for m in reg["media"]:
            scene=m["type"]=="scene"
            im,source_hash=source_image(ROOT/safe_path(m["master"]),scene)
            pixel_hash=sha(im.tobytes())
            check(source_hash not in source_hashes and pixel_hash not in pixel_hashes,"duplicate artwork")
            source_hashes.add(source_hash);pixel_hashes.add(pixel_hash)
            variants=[]
            for role,edge in (("low",1280),("normal",2048)) if scene else (("thumb",192),("low",512),("normal",1024)):
                scale=edge/(im.width if scene else max(im.size))
                dims=tuple(round(v*scale) for v in im.size)
                check(dims[0]<=im.width and dims[1]<=im.height,"upscale forbidden")
                rel=f"images/{m['assetId']}-{role}.webp"
                path=stage/rel;path.parent.mkdir(exist_ok=True)
                im.resize(dims,Image.Resampling.LANCZOS).save(path,"WEBP",quality=86,method=4)
                raw=path.read_bytes()
                with Image.open(path) as decoded:
                    check(decoded.format=="WEBP" and decoded.size==dims,"invalid WebP")
                    decoded.verify()
                variants.append(dict(role=role,path=rel,width=dims[0],height=dims[1],bytes=len(raw),sha256=sha(raw)))
            if m.get("reviewedMasterSha256"):
                check(m["reviewedMasterSha256"]==source_hash and m.get("reviewedVariantHashes")==[v["sha256"] for v in variants],"stale review")
            out.append(dict(m,masterSha256=source_hash,masterWidth=im.width,masterHeight=im.height,variants=variants))
            im.thumbnail((170,135));cards.append((m["label"],im))
        report=dict(reg,media=out)
        report["counts"]=dict(conceptTarget=100,sceneTarget=5,acquiredConcepts=sum(m["acquired"] for m in words),mappedConcepts=sum(m["mapped"] for m in words),rightsClearedConcepts=sum(m["rightsReview"]=="approved" for m in words),visuallyApprovedConcepts=sum(m["visualReview"]=="approved" for m in words),gradedApprovedConcepts=sum(m["gradedReview"]=="approved" for m in words),acquiredScenes=sum(m["type"]=="scene" and m["acquired"] for m in out),approvedScenes=sum(m["type"]=="scene" and m["rightsReview"]==m["visualReview"]=="approved" for m in out),hotspots=sum(len(s["hotspots"]) for s in reg["scenes"]),variants=sum(len(m["variants"]) for m in out),variantBytes=sum(v["bytes"] for m in out for v in m["variants"]))
        (stage/"manifest.json").write_text(json.dumps(report,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
        (stage/"SHA256SUMS").write_text("".join(f"{v['sha256']}  {v['path']}\n" for m in out for v in m["variants"]),encoding="utf-8")
        for page,start in enumerate(range(0,len(cards),25),1):
            sheet=Image.new("RGB",(1000,850),"#f4f8fa");draw=ImageDraw.Draw(sheet)
            for j,(label,im) in enumerate(cards[start:start+25]):
                x=j%5*200;y=j//5*170
                sheet.paste(im,(x+(200-im.width)//2,y+4));draw.text((x+8,y+142),label,fill="#173b50")
            sheet.save(stage/f"review-{page}.png")
        if target.exists():
            shutil.rmtree(target)
        shutil.copytree(stage,target)
    print(json.dumps(report["counts"],sort_keys=True))
    return report

def main():
    parser=argparse.ArgumentParser();parser.add_argument("--require-approved",action="store_true")
    args=parser.parse_args()
    report=compile_pilot(json.loads((ROOT/"candidates.json").read_text(encoding="utf-8")),ROOT/"compiled")
    if args.require_approved:
        c=report["counts"]
        check(c["rightsClearedConcepts"]==c["visuallyApprovedConcepts"]==c["gradedApprovedConcepts"]==100 and c["approvedScenes"]==5,"BLOCKED: candidate artwork lacks real human rights/editorial approval")
    print("PASS: actual 2D image bytes, dimensions and hashes")

if __name__=="__main__":
    main()
