#!/usr/bin/env python3
"""Owner-local candidate review queue; never create approved or signed bindings."""
import argparse
import json
import re
import unicodedata
from collections import defaultdict
from pathlib import Path
from install_resources import ROOT, inspect, atomic_write

def normalize(text):
    return re.sub(r"\s+", " ", unicodedata.normalize("NFKC", text).casefold().strip().rstrip("."))

def build(data, manifest):
    summary, words = inspect(data)
    dictionary = json.loads(data)
    if manifest.get("schemaVersion") != 1 or manifest.get("status") != "candidate-review-only":
        raise ValueError("Expected review-only pilot manifest")
    candidates = defaultdict(list)
    assets = [a for a in manifest["media"] if a["type"] != "scene"]
    if len(assets) != 100 or len({a["assetId"] for a in assets}) != 100:
        raise ValueError("Invalid pilot scope")
    for a in assets:
        if a["semanticType"] not in {"noun","action","abstract"}:
            raise ValueError("Invalid pilot semantic type")
        kind = "action" if a["semanticType"] == "action" else "word"
        candidates[(kind,normalize(a["label"]))].append(a)
    matched_assets=set()
    rows=[]
    for t in dictionary["topics"]:
        for w in t["words"]:
            forms = {normalize(w["text"]), *(normalize(x) for x in w["text"].split("/"))}
            possible = {a["assetId"]:a for label in forms for a in candidates.get((w["kind"],label),[])}
            matched_assets.update(possible)
            rows.append({
                "wordId":w["id"],"topicId":t["id"],"topicTitle":t["title"],"page":w["page"],
                "bookPage":t["pages"][w["page"]]["book"],"label":str(w["label"]),
                "sourceText":w["text"],"kind":w["kind"],"reviewStatus":"pending",
                "proposals":[{"assetId":a["assetId"],"senseId":a["senseId"],
                              "imageRevision":a["revision"],"masterSha256":a["masterSha256"],
                              "reason":"exact text or slash variant only; meaning unverified"}
                             for a in sorted(possible.values(),key=lambda x:x["assetId"])],
            })
    pages=[{"topicId":t["id"],"page":i,"bookPage":p["book"],"reviewStatus":"pending",
            "requiredWordIds":[w["id"] for w in t["words"] if w["page"]==i],
            "sceneId":None,"note":"No automatic scene binding or reused source coordinates"}
           for t in dictionary["topics"] for i,p in enumerate(t["pages"])]
    assert len(rows)==len(words)
    counts={**summary,"suggestedSourceEntries":sum(bool(r["proposals"]) for r in rows),
            "suggestedPilotAssets":len(matched_assets),"unmatchedPilotAssets":100-len(matched_assets),
            "approvedWordBindings":0,"approvedPageBindings":0}
    return {"schemaVersion":1,"status":"private-candidate-review-only","counts":counts,
            "words":rows,"pages":pages,
            "unmatchedPilotAssets":[a["assetId"] for a in assets if a["assetId"] not in matched_assets]}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--source",type=Path,default=ROOT/"assets/data/pupilex.json")
    p.add_argument("--manifest",type=Path,default=ROOT/"content/v3_pilot/compiled/manifest.json")
    p.add_argument("--output",type=Path,default=ROOT/"content/v3_private_review/review_queue.json")
    args=p.parse_args()
    result=build(args.source.read_bytes(),json.loads(args.manifest.read_bytes()))
    # Private source labels must never be stored in a tracked repository path.
    out=args.output.resolve()
    base=ROOT.resolve()
    if out.is_relative_to(base) and not out.is_relative_to(base/"content/v3_private_review"):
        raise ValueError("Choose an ignored private review folder or a location outside the repository")
    atomic_write(out,(json.dumps(result,ensure_ascii=False,indent=2)+"\n").encode())
    print(json.dumps(result["counts"],sort_keys=True))

if __name__=="__main__":
    main()
