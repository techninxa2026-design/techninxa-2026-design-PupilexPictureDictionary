#!/usr/bin/env python3
"""Private owner-local candidate review desk. No approvals, uploads or key access."""
from __future__ import annotations
import argparse
import csv
import io
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import secrets
from threading import Lock
from urllib.parse import urlsplit, parse_qs

from v3_phase_g_review import (
    FIELDS, DECISIONS, ROOT, digest, make_queue, private_path, read_json,
    require, validate_ledger,
)

PAGE = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Pupilex private review desk</title>
<style>
:root{color-scheme:light dark;font-family:system-ui,sans-serif;--accent:#087c91}
*{box-sizing:border-box}body{margin:0 auto;max-width:1100px;padding:24px}h1{font-size:1.55rem;margin:0 0 8px}
p{line-height:1.5}header{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap}
label{display:block;font-size:.9rem;margin:8px 0 4px;font-weight:650}button,input,select,textarea{font:inherit;padding:10px;border:1px solid #888;border-radius:8px}
input,textarea,select{width:100%}button{cursor:pointer}button.primary{background:var(--accent);color:white;border-color:var(--accent);font-weight:650}
button:disabled{opacity:.45;cursor:not-allowed}button:focus-visible,input:focus-visible,textarea:focus-visible,select:focus-visible{outline:3px solid #23aab4;outline-offset:2px}
.filters{display:grid;grid-template-columns:1fr 1fr 2fr;gap:12px;margin:20px 0}
.panel{border:1px solid #8886;border-radius:14px;padding:20px;display:grid;grid-template-columns:1fr 1fr;gap:24px}
.picture{min-height:280px;display:flex;align-items:center;justify-content:center;background:#8881;border-radius:12px}
.picture img{width:min(100%,420px);max-height:420px;object-fit:contain}
.scene-preview{width:100%;margin:0;position:relative}.scene-preview img{display:block;width:100%;max-height:none}
.scene-preview svg{position:absolute;inset:0;width:100%;height:100%;pointer-events:none}
.scene-preview polygon{fill:#09bad533;stroke:#087c91;stroke-width:2;vector-effect:non-scaling-stroke}
.scene-preview text{fill:white;stroke:#004d5c;paint-order:stroke;stroke-width:3px;vector-effect:non-scaling-stroke;font-size:14px;font-weight:700}
pre{white-space:pre-wrap;overflow-wrap:anywhere;margin:12px 0;font:inherit}
.actions{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px}#status{min-height:1.5em}#item{font-size:1.35rem;overflow-wrap:anywhere;margin:0 0 4px}
.caption{font-size:.9rem;opacity:.86}#detail{max-height:220px;overflow:auto;font-size:.88rem}
@media(max-width:650px){body{padding:14px}.panel{grid-template-columns:1fr;padding:14px}.filters{grid-template-columns:1fr 1fr}.filters>div:last-child{grid-column:1/-1}}
</style>
<body>
<header><div><h1>Pupilex private review desk</h1><div class="caption">Local candidate triage only — no graded or release approval.</div></div><button id="export">Export reviewed CSV</button></header>
<p id="counts" aria-live="polite">Loading validated queue…</p>
<div class="filters">
<div><label for="kind">Content type</label><select id="kind"><option value="word">Word pictures</option><option value="page">Context pages</option><option value="lexeme">Pilot lexemes</option><option value="course">Course scope</option></select></div>
<div><label for="state">Review status</label><select id="state"><option value="pending">Pending</option><option value="needs_revision">Needs revision</option><option value="reviewed_candidate">Reviewed candidate</option><option value="">All decisions</option></select></div>
<div><label for="search">Search ID, topic, word or language</label><input id="search" type="search" autocomplete="off"></div>
</div>
<div class="actions"><button id="prev">Previous</button><button id="next">Next</button><span id="position" aria-live="polite"></span></div>
<main class="panel">
<section><h2 id="item">No item selected</h2><div id="meta" class="caption"></div><div class="picture" id="picture">Select a candidate</div><pre id="detail"></pre></section>
<section><p id="criteria"></p><label for="reviewer">Reviewer ID</label><input id="reviewer" maxlength="160" autocomplete="off">
<label for="decision">Decision</label><select id="decision"><option value="pending">Pending</option><option value="needs_revision">Needs revision</option><option value="reviewed_candidate">Reviewed candidate (not release-approved)</option></select>
<label for="evidence">Evidence inspected</label><textarea id="evidence" rows="3" maxlength="2000"></textarea>
<label for="notes">Notes and remaining issues</label><textarea id="notes" rows="4" maxlength="4000"></textarea>
<div class="actions"><button class="primary" id="save">Record decision</button></div><p id="status" role="status"></p>
<p class="caption">Changes stay in this local process until exported. Keep the original checkpoint and validate the exported CSV with the existing check command before replacing any ledger.</p></section></main>
<script>
'use strict';
const $=id=>document.getElementById(id), token=new URLSearchParams(location.search).get('token');
let rows=[], ledger=new Map(), list=[], pos=0, current=null, generation=0, pictureURL=null;
const key=r=>JSON.stringify([r.kind,r.id]);
const status=t=>$('status').textContent=t;
async function api(path, options={}) {
 const r=await fetch(path,{...options,headers:{'X-Review-Token':token,...options.headers},cache:'no-store'});
 if(!r.ok) throw new Error(await r.text()); return r;
}
function total(){
 const counts={pending:0,needs_revision:0,reviewed_candidate:0};for(const r of ledger.values())counts[r.decision]++;
 $('counts').textContent=rows.length+' candidates · '+counts.pending+' pending · '+counts.needs_revision+' need revision · '+counts.reviewed_candidate+' reviewed candidates';
}
function filter(){
 let q=$('search').value.trim().toLocaleLowerCase(),k=$('kind').value,s=$('state').value;
 list=rows.filter(r=>r.kind===k&&(!s||ledger.get(key(r)).decision===s)&&(!q||JSON.stringify(r).toLocaleLowerCase().includes(q)));pos=0;show();
}
function clearPicture(t){if(pictureURL){URL.revokeObjectURL(pictureURL);pictureURL=null}$('picture').replaceChildren(document.createTextNode(t));}
async function show(){
 const id=++generation;current=list[pos]??null;$('position').textContent=list.length?(pos+1)+' / '+list.length:'0 items';
 $('prev').disabled=pos<=0;$('next').disabled=pos>=list.length-1;$('save').disabled=!current;clearPicture('No picture available');
 if(!current){$('item').textContent='No matching candidates';$('meta').textContent='';$('detail').textContent='';$('criteria').textContent='';return}
 const r=current,l=ledger.get(key(r));$('item').textContent=r.sourceText??r.lexeme?.headword??r.id;
 $('meta').textContent=r.kind+' · '+r.id+(r.topicTitle?' · '+r.topicTitle:'');
 $('criteria').textContent=r.criteria;$('decision').value=l.decision;
 $('decision').querySelector('[value="reviewed_candidate"]').disabled=!r.candidateAvailable;
 $('reviewer').value=l.reviewer||$('reviewer').value;$('evidence').value=l.evidence;$('notes').value=l.notes;
 const details={...r};delete details.criteria;delete details.sourceText;delete details.image;
 $('detail').textContent=JSON.stringify(details,null,2);status('');
 if(r.kind==='word'||(r.kind==='page'&&r.candidateAvailable)){
   clearPicture('Validating exact image revision…');
   try {const resp=await api('/image?id='+encodeURIComponent(r.id)+'&kind='+encodeURIComponent(r.kind));const blob=await resp.blob();
     if(id!==generation)return;pictureURL=URL.createObjectURL(blob);const im=new Image();im.src=pictureURL;im.alt=r.sceneBinding?.provenance.altText||('Candidate image for '+(r.sourceText||r.id));
     if(r.kind==='page'){
       const fig=document.createElement('figure');fig.className='scene-preview';fig.append(im);
       const ns='http://www.w3.org/2000/svg', svg=document.createElementNS(ns,'svg');
       const a=r.sceneBinding.asset;svg.setAttribute('viewBox','0 0 '+a.width+' '+a.height);
       svg.setAttribute('aria-label','Candidate hotspot overlay');svg.setAttribute('role','img');
       for(const [index,region] of r.sceneBinding.regions.entries()){
         const polygon=document.createElementNS(ns,'polygon');
         polygon.setAttribute('points',region.polygon.map(p=>p[0]*a.width+','+p[1]*a.height).join(' '));
         const title=document.createElementNS(ns,'title');title.textContent=region.wordId+': '+region.accessibleLabel;polygon.append(title);svg.append(polygon);
         const marker=document.createElementNS(ns,'text');
         marker.setAttribute('x',region.polygon[0][0]*a.width);marker.setAttribute('y',region.polygon[0][1]*a.height);
         marker.style.fontSize=Math.max(24,a.width/32)+'px';marker.textContent=String(index+1);svg.append(marker);
       }
       fig.append(svg);$('picture').replaceChildren(fig);
     }else $('picture').replaceChildren(im);
   }catch(e){if(id===generation){clearPicture('Image unavailable: '+e.message);$('save').disabled=true}}
 }else if(!r.candidateAvailable)clearPicture('Candidate not yet bound; cannot mark reviewed.');
}
async function save(){
 if(!current)return;const item=current,l=ledger.get(key(item));$('save').disabled=true;
 try{const changed={...l,decision:$('decision').value,reviewer:$('reviewer').value,evidence:$('evidence').value,notes:$('notes').value};
 await api('/decision',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(changed)});
 ledger.set(key(item),changed);total();
 if($('state').value&&$('state').value!==changed.decision){list.splice(pos,1);pos=Math.min(pos,Math.max(0,list.length-1));show()}
 status('Recorded locally. Export CSV to preserve this revision.');
 }catch(e){status(e.message)}finally{$('save').disabled=!current}
}
$('prev').onclick=()=>{if(pos>0){pos--;show()}};$('next').onclick=()=>{if(pos<list.length-1){pos++;show()}};
for(const id of ['kind','state','search'])$(id).addEventListener(id==='search'?'input':'change',filter);
$('save').onclick=save;$('export').onclick=async()=>{try{const data=await(await api('/export')).blob();const url=URL.createObjectURL(data);const a=document.createElement('a');a.href=url;a.download='review_ledger.reviewed.csv';a.click();setTimeout(()=>URL.revokeObjectURL(url),1000);status('CSV exported; validate it before replacing the original.')}catch(e){status(e.message)}};
(async()=>{try{const data=await(await api('/data')).json();rows=data.queue.rows;ledger=new Map(data.ledger.map(r=>[key(r),r]));total();filter()}catch(e){status('Could not open validated queue: '+e.message)}})();
</script></body></html>"""


def encode_ledger(rows):
    output = io.StringIO(newline="")
    writer = csv.DictWriter(output, fieldnames=FIELDS)
    writer.writeheader()
    writer.writerows(rows)
    return output.getvalue().encode("utf-8")


class ReviewSession:
    def __init__(self, root, queue, ledger_bytes, scene_folder=None):
        validate_ledger(queue, ledger_bytes)
        self.root = root.resolve()
        self.scene_folder = private_path(scene_folder, self.root) if scene_folder is not None else None
        self.queue = queue
        self.entries = {(r["kind"], r["id"]): r for r in queue["rows"]}
        self.ledger = {(r["kind"], r["id"]): r for r in csv.DictReader(
            io.StringIO(ledger_bytes.decode("utf-8-sig"), newline=""))}
        self.lock = Lock()
        self.token = secrets.token_urlsafe(32)

    def picture(self, item_id, kind="word"):
        if kind == "page":
            from v3_phase_g_scene_author import page_key, verify
            from v3_phase_g_review import fingerprint
            row = self.entries.get(("page", item_id))
            require(row is not None and row["candidateAvailable"] and self.scene_folder is not None,
                    "unknown or unbound page")
            bound = row["sceneBinding"]
            base = {**row, "sceneBinding":None, "candidateAvailable":False,
                    "fingerprint":bound["pageFingerprint"]}
            manifest, raw = verify(base, self.scene_folder, self.scene_folder/(page_key(base)+".json"))
            require(bound == manifest, "scene changed; initialize a new review queue")
            # queue fingerprint must bind this complete candidate
            from v3_phase_g_scene_author import base_payload
            require(row["fingerprint"] == fingerprint(base_payload(row)), "scene fingerprint changed")
            return raw, "image/png" if manifest["asset"]["format"]=="png" else "image/webp"
        require(kind == "word", "unknown picture kind")
        row = self.entries.get(("word", item_id))
        require(row is not None, "unknown word")
        base = self.root / "assets/generated_words/bundled"
        path = self.root / row["image"]
        require(path.parent == base and path.resolve().parent == base.resolve()
                and path.name in (item_id + ".png", item_id + ".webp") and not path.is_symlink(),
                "invalid candidate image path")
        data = path.read_bytes()
        require(0 < len(data) <= 2 * 1024 * 1024 and digest(data) == row["imageSha256"],
                "image changed; initialize a new review queue")
        return data, "image/png" if path.suffix == ".png" else "image/webp"

    def decision(self, updated):
        require(isinstance(updated, dict) and set(updated) == set(FIELDS), "invalid decision record")
        require(all(isinstance(v, str) for v in updated.values()), "invalid decision fields")
        k = updated["kind"], updated["id"]
        require(k in self.entries and updated["fingerprint"] == self.entries[k]["fingerprint"],
                "unknown or stale decision")
        require(updated["decision"] in DECISIONS, "release approval is not supported")
        require(len(updated["reviewer"]) <= 160 and len(updated["evidence"]) <= 2000
                and len(updated["notes"]) <= 4000, "review text exceeds limit")
        if updated["decision"] != "pending" and (k[0] == "word" or
                (k[0] == "page" and self.entries[k]["candidateAvailable"])):
            self.picture(k[1], k[0])
        with self.lock:
            proposed = {**self.ledger, k: updated}
            validate_ledger(self.queue, encode_ledger(proposed.values()))
            self.ledger = proposed

    def export(self):
        with self.lock:
            data = encode_ledger(self.ledger.values())
            validate_ledger(self.queue, data)
            return data

    def data(self):
        with self.lock:
            return json.dumps({"queue": self.queue, "ledger": list(self.ledger.values())},
                              ensure_ascii=False).encode("utf-8")


def handler_for(session):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *_):
            # Do not log private item IDs, token or review data.
            pass

        def permitted(self, *, initial=False):
            host = f"127.0.0.1:{self.server.server_port}"
            if self.headers.get("Host") != host:
                return False
            given = self.headers.get("X-Review-Token", "")
            if initial:
                given = parse_qs(urlsplit(self.path).query).get("token", [""])[0]
            return secrets.compare_digest(given, session.token)

        def send(self, code, body, mime="text/plain; charset=utf-8"):
            self.send_response(code)
            self.send_header("Content-Type", mime)
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.send_header("Referrer-Policy", "no-referrer")
            self.send_header("X-Content-Type-Options", "nosniff")
            self.send_header("X-Frame-Options", "DENY")
            self.send_header("Content-Security-Policy", "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; img-src blob:; frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
            self.end_headers()
            self.wfile.write(body)

        def do_GET(self):
            url = urlsplit(self.path)
            if not self.permitted(initial=url.path == "/"):
                return self.send(403, b"Local review authorization required.")
            try:
                if url.path == "/":
                    return self.send(200, PAGE.encode(), "text/html; charset=utf-8")
                if url.path == "/data":
                    return self.send(200, session.data(), "application/json; charset=utf-8")
                if url.path == "/image":
                    image, mime = session.picture(parse_qs(url.query).get("id", [""])[0], parse_qs(url.query).get("kind", ["word"])[0])
                    return self.send(200, image, mime)
                if url.path == "/export":
                    return self.send(200, session.export(), "text/csv; charset=utf-8")
                return self.send(404, b"Unknown local endpoint.")
            except (ValueError, KeyError, TypeError, OSError):
                return self.send(409, b"Invalid or changed candidate revision.")

        def do_POST(self):
            if not self.permitted():
                return self.send(403, b"Local review authorization required.")
            if self.path != "/decision":
                return self.send(404, b"Unknown local endpoint.")
            try:
                count = int(self.headers.get("Content-Length", "0"))
                require(0 < count <= 65536, "invalid decision length")
                require(self.headers.get("Content-Type") == "application/json", "JSON required")
                session.decision(json.loads(self.rfile.read(count)))
                return self.send(200, b"Recorded.")
            except (ValueError, KeyError, TypeError, OSError):
                return self.send(409, b"Decision refused: provide evidence and notes for the exact available candidate.")

    return Handler


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=ROOT)
    p.add_argument("--source", type=Path, required=True)
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--port", type=int, default=8765)
    p.add_argument("--scene-candidates", type=Path)
    a = p.parse_args()
    root = a.root.resolve()
    folder = private_path(a.output, root)
    queue = make_queue(root, a.source)
    scene_folder = private_path(a.scene_candidates, root) if a.scene_candidates else None
    if scene_folder:
        from v3_phase_g_scene_author import enrich_queue
        queue = enrich_queue(queue, scene_folder)
    require(read_json(folder / "review_queue.json") == queue, "stale private review queue")
    session = ReviewSession(root, queue, (folder / "review_ledger.csv").read_bytes(), scene_folder)
    with ThreadingHTTPServer(("127.0.0.1", a.port), handler_for(session)) as server:
        print(f"Open privately on this computer: http://127.0.0.1:{server.server_port}/?token={session.token}", flush=True)
        print("Export decisions before closing. No source or ledger is uploaded.", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass


if __name__ == "__main__":
    main()
