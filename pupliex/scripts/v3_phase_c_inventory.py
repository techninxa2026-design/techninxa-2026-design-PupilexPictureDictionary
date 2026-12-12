#!/usr/bin/env python3
"""Read-only migration inventory. No copyrighted content is read or exported."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PATTERNS = {
    "renderer_import": re.compile(r"^\s*(import|export)\s+['\"][^'\"]*(?:worlds/|illustrations/)"),
    "renderer_symbol": re.compile(r"\b(?:MeshObjectPreview|MeshWorldPreview|MeshWorldScreen|WorldMeshPainter|MeshObjectPainter|VectorWordArt|VectorTopicPreview|VectorRoom|VectorClassroom|meshForTopic|hasMeshObject|hasVectorArt|supports3DTopic|supportsMeshWorld|meshArt|meshOnly|nativeArt|vectorSceneContains|vectorSceneHit|vectorQuizEligible)\b"),
    "stale_3d_string": re.compile(r"['\"][^'\"\n]*(?:\b3D\b|\b3-D\b|\bnative illustrations\b|\bvector illustrations\b)[^'\"\n]*['\"]", re.I),
}
def scan():
    hits = []
    internal = []
    for file in sorted((ROOT / "lib").rglob("*.dart")):
        rel = file.relative_to(ROOT).as_posix()
        if rel.startswith(("lib/worlds/", "lib/illustrations/")):
            internal.append(rel)
            continue
        for i, line in enumerate(file.read_text(encoding="utf-8").splitlines(), 1):
            if line.lstrip().startswith("//"):
                continue
            for kind, pattern in PATTERNS.items():
                if pattern.search(line):
                    hits.append({"path":rel,"line":i,"kind":kind,"source":line.strip()})
    matrix = (ROOT / "docs/V3_PHASE_0.md").read_text(encoding="utf-8")
    ids = re.findall(r"^\| (F-\d+) \|",matrix,re.M)
    if len(ids)!=62 or len(set(ids))!=62:
        raise ValueError("Original 62 feature IDs not preserved")
    return {"featureIds":ids,"runtimeCallsites":hits,"legacyRendererFiles":internal,
            "runtimeFiles":sorted({x["path"] for x in hits}),"readyForRemoval":not hits and not internal}

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--require-removed",action="store_true")
    parser.add_argument("--output",type=Path)
    args=parser.parse_args()
    report=scan()
    raw=json.dumps(report,indent=2)+"\n"
    if args.output:
        args.output.write_text(raw,encoding="utf-8")
    print(json.dumps({"featureIds":len(report["featureIds"]),"runtimeFiles":len(report["runtimeFiles"]),"callsiteHits":len(report["runtimeCallsites"]),"rendererFiles":len(report["legacyRendererFiles"]),"readyForRemoval":report["readyForRemoval"]}))
    if args.require_removed and not report["readyForRemoval"]:
        raise SystemExit("BLOCKED: legacy renderer references or source files remain; complete parity before deletion")
if __name__=="__main__":
    main()
