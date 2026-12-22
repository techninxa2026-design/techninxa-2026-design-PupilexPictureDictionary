#!/usr/bin/env python3
"""Optional English OCR triage of exact candidate images; never a semantic or rights review."""
import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import unicodedata

from install_resources import ROOT, atomic_write
from v3_phase_g_review import digest, make_queue, private_path, require


def normalize(value):
    return " ".join(re.findall(r"[^\W_]+", unicodedata.normalize("NFKC", value).casefold()))


def possible_leakage(source_text, recognized):
    """Exact normalized words/phrases or slash aliases, never automatic rejection."""
    text = f" {normalize(recognized)} "
    variants = {normalize(s) for s in re.split(r"/|\n", source_text)}
    # Single letters/short numeric labels are too noisy to flag by exact match.
    return sorted(v for v in variants if len(v) >= 3 and f" {v} " in text)


def scan(row, root, executable):
    path = root / row["image"]
    require(digest(path.read_bytes()) == row["imageSha256"], "Raster changed during OCR triage")
    try:
        process = subprocess.run([executable, str(path), "stdout", "-l", "eng", "--psm", "11"],
                                 capture_output=True, text=True, timeout=25,
                                 env={**os.environ, "OMP_THREAD_LIMIT": "1"})
    except (OSError, subprocess.TimeoutExpired, UnicodeError):
        return {"id":row["id"], "imageSha256":row["imageSha256"], "status":"ocr_error"}
    if process.returncode:
        return {"id":row["id"], "imageSha256":row["imageSha256"], "status":"ocr_error"}
    text = process.stdout.strip()
    matches = possible_leakage(row["sourceText"], text)
    return {"id":row["id"], "imageSha256":row["imageSha256"],
            "status":"possible_answer_leakage" if matches else ("text_detected" if text else "no_text_detected"),
            "recognizedText":text,"matchedVariants":matches}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=ROOT)
    p.add_argument("--source", type=Path, required=True)
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--jobs", type=int, default=4)
    p.add_argument("--offset", type=int, default=0)
    p.add_argument("--limit", type=int)
    args = p.parse_args()
    require(1 <= args.jobs <= 8 and args.offset >= 0 and (args.limit is None or args.limit > 0), "Invalid OCR range")
    executable = shutil.which("tesseract")
    require(executable is not None, "Tesseract with English language data is required")
    version = subprocess.run([executable,"--version"],capture_output=True,text=True,check=True).stdout.splitlines()[0]
    root = args.root.resolve()
    output = private_path(args.output, root)
    require(not output.exists(),"Choose a new OCR output filename; existing review evidence is preserved")
    queue = make_queue(root,args.source,decode=False)
    rows = [r for r in queue["rows"] if r["kind"] == "word"]
    selected = rows[args.offset:None if args.limit is None else args.offset + args.limit]
    require(bool(selected),"OCR range is empty")
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results = list(pool.map(lambda row: scan(row,root,executable), selected))
    report = {"schemaVersion":1,"status":"private-ocr-triage-only","engine":version,"sourceSha256":queue["sourceSha256"],
              "totalCandidates":len(rows),"offset":args.offset,"scanned":len(results),
              "counts":dict(Counter(r["status"] for r in results)),"results":results,
              "limitations":"English OCR is fallible. Detected text can be appropriate; absent text is not visual clearance. Review every candidate separately."}
    atomic_write(output,(json.dumps(report,ensure_ascii=False,indent=2)+"\n").encode())
    print(json.dumps({k:v for k,v in report.items() if k != "results"},sort_keys=True))


if __name__ == "__main__":
    main()
