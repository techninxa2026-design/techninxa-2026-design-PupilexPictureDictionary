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
#author{margin-top:18px;border:1px solid #8886;border-radius:12px;padding:14px}
#author summary{cursor:pointer;font-weight:650}#author-preview{position:relative;margin:12px 0;max-width:100%}
#author-preview img{width:100%;display:block;cursor:crosshair}#author-preview svg{position:absolute;inset:0;width:100%;height:100%;pointer-events:none}
#author-preview polygon{fill:#36bdde50;stroke:#006a83;stroke-width:2;vector-effect:non-scaling-stroke}
#author-preview polyline{fill:#eda23b44;stroke:#e09017;stroke-width:2;vector-effect:non-scaling-stroke}
#author-preview circle{fill:#e09017;stroke:white;stroke-width:1;vector-effect:non-scaling-stroke}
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
<details id="author" hidden>
<summary>Draft scene hotspots</summary>
<p class="caption">Choose an independently authored master stored on this computer. The image is not uploaded, and this draft cannot approve a scene. Export regions and register them with the private scene-authoring command. Keep the original master and creation evidence.</p>
<label for="author-image">Original static PNG or WebP master (at least 2400px wide)</label>
<input id="author-image" type="file" accept="image/png,image/webp">
<div id="author-preview"></div>
<label for="author-word">Page word to mark</label><select id="author-word"></select>
<label for="author-label">Accessible description of the object</label><input id="author-label" maxlength="240">
<label for="author-points">Normalized polygon vertices (or click the original image to add points)</label>
<textarea id="author-points" rows="3" aria-describedby="author-help">[]</textarea>
<p id="author-help" class="caption">Use 3–40 points around the object, e.g. [[0.1,0.1],[0.3,0.1],[0.2,0.3]]. Each required word needs one region; reference-only pages need none.</p>
<div class="actions"><button id="author-undo">Undo point</button><button id="author-region">Save region</button><button id="author-remove">Remove region</button><button id="author-export">Export regions JSON</button></div>
<p id="author-status" role="status"></p>
</details>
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
// Local draft only: original files are never sent to the HTTP server.
const drafts=new Map();
let authorURL=null, authorSerial=0;
const draft=()=>current?.kind==='page'?drafts.get(current.id):null;
function authorNote(message){$('author-status').textContent=message}
function readPoints(){
 const value=JSON.parse($('author-points').value);
 if(!Array.isArray(value)||value.length>40||!value.every(p=>Array.isArray(p)&&p.length===2&&p.every(v=>typeof v==='number'&&Number.isFinite(v)&&v>=0&&v<=1)))throw new Error('Enter up to 40 normalized points from 0 to 1.');
 return value;
}
function paintAuthor(){
 const d=draft(), svg=$('author-preview').querySelector('svg');if(!d||!svg)return;
 svg.replaceChildren();
 const ns='http://www.w3.org/2000/svg';
 const draw=(tag,points)=>{const el=document.createElementNS(ns,tag);el.setAttribute('points',points.map(p=>p.map(v=>v*1000).join(',')).join(' '));svg.append(el)};
 for(const region of d.regions.values())draw('polygon',region.polygon);
 try{
   const points=readPoints();if(points.length)draw('polyline',points);
   for(const p of points){const c=document.createElementNS(ns,'circle');c.setAttribute('cx',p[0]*1000);c.setAttribute('cy',p[1]*1000);c.setAttribute('r',5);svg.append(c)}
 }catch(_){}
}
function authorState(){
 const d=draft(), hasWord=!!$('author-word').value, ready=!!d?.valid;
 for(const id of ['author-word','author-label','author-points','author-undo','author-region','author-remove'])$(id).disabled=!ready||!hasWord;
 $('author-export').disabled=!ready||d.regions.size!==current.requiredWordIds.length;
 if(d)authorNote(d.error||((d.regions.size)+' / '+current.requiredWordIds.length+' required regions saved in this tab. Geometry and rights are checked separately.'));
}
function selectAuthorWord(){
 const d=draft();if(!d)return;
 const region=d.regions.get($('author-word').value);
 $('author-label').value=region?.accessibleLabel||'';
 $('author-points').value=JSON.stringify(region?.polygon||[]);
 paintAuthor();authorState();
}
function previewAuthor(){
 const serial=++authorSerial,d=draft();if(authorURL){URL.revokeObjectURL(authorURL);authorURL=null}
 $('author-preview').replaceChildren();
 if(!d?.file){authorState();return}
 d.valid=false;authorState();
 const im=new Image();im.alt='Local independent master for hotspot authoring';
 const svg=document.createElementNS('http://www.w3.org/2000/svg','svg');
 svg.setAttribute('viewBox','0 0 1000 1000');svg.setAttribute('preserveAspectRatio','none');svg.setAttribute('aria-hidden','true');
 im.onload=()=>{if(serial!==authorSerial)return;d.valid=im.naturalWidth>=2400&&im.naturalHeight>=600&&im.naturalWidth*im.naturalHeight<=30000000;d.error=d.valid?'':'Master must be 2400px wide, at least 600px high, and at most 30 million pixels. Do not upscale.';paintAuthor();authorState()};
 im.onerror=()=>{if(serial!==authorSerial)return;d.error='Cannot decode the local image.';authorState()};
 im.onclick=e=>{if(!d.valid||!$('author-word').value)return;
   try{const points=readPoints(), bounds=im.getBoundingClientRect();if(points.length>=40)throw new Error('Maximum 40 vertices.');
   points.push([Math.max(0,Math.min(1,(e.clientX-bounds.left)/bounds.width)),Math.max(0,Math.min(1,(e.clientY-bounds.top)/bounds.height))].map(v=>Math.round(v*1000000)/1000000));
   $('author-points').value=JSON.stringify(points);paintAuthor()}catch(error){authorNote(error.message)}
 };
 authorURL=URL.createObjectURL(d.file);im.src=authorURL;$('author-preview').append(im,svg);
}
function openAuthor(){
 const visible=current?.kind==='page'&&Array.isArray(current.requiredWordIds);$('author').hidden=!visible;$('author-image').value='';
 if(!visible){$('author').open=false;++authorSerial;if(authorURL)URL.revokeObjectURL(authorURL);authorURL=null;$('author-preview').replaceChildren();return}
 if(!drafts.has(current.id))drafts.set(current.id,{file:null,valid:false,regions:new Map(),error:''});
 const words=new Map(rows.filter(r=>r.kind==='word').map(r=>[r.id,r.sourceText]));
 $('author-word').replaceChildren(...current.requiredWordIds.map(wid=>{const o=document.createElement('option');o.value=wid;o.textContent=(words.get(wid)||wid)+' · '+wid;return o}));
 selectAuthorWord();previewAuthor();
}
$('author-image').onchange=()=>{
 const d=draft(),file=$('author-image').files[0];if(!d||!file)return;
 if(!['image/png','image/webp'].includes(file.type)||file.size>32*1024*1024){authorNote('Choose a PNG or WebP no larger than 32 MiB.');return}
 if(d.file&&d.regions.size&&!confirm('Replace this master and clear all draft regions for this page?')){$('author-image').value='';return}
 d.file=file;d.regions.clear();d.error='';selectAuthorWord();previewAuthor();
};
$('author-word').onchange=selectAuthorWord;
$('author-points').oninput=paintAuthor;
$('author-undo').onclick=()=>{try{const points=readPoints();points.pop();$('author-points').value=JSON.stringify(points);paintAuthor()}catch(error){authorNote(error.message)}};
$('author-region').onclick=()=>{
 const d=draft(),wid=$('author-word').value,label=$('author-label').value.trim();if(!d?.valid||!wid)return;
 try{const points=readPoints();if(points.length<3||new Set(points.map(p=>p.join(','))).size!==points.length||!label)throw new Error('Provide an accessible label and at least three distinct vertices.');
 d.regions.set(wid,{wordId:wid,polygon:points,accessibleLabel:label});paintAuthor();authorState()}catch(error){authorNote(error.message)}
};
$('author-remove').onclick=()=>{const d=draft();if(d){d.regions.delete($('author-word').value);selectAuthorWord()}};
$('author-export').onclick=()=>{
 const d=draft();if(!d?.valid||d.regions.size!==current.requiredWordIds.length)return;
 const json=JSON.stringify(current.requiredWordIds.map(wid=>d.regions.get(wid)),null,2);
 const url=URL.createObjectURL(new Blob([json],{type:'application/json'})),a=document.createElement('a');a.href=url;a.download=current.id.replace(':','-')+'-regions.json';a.click();setTimeout(()=>URL.revokeObjectURL(url),1000);
 authorNote('Draft exported. Register against the exact source page and master; this is not a review decision.');
};
function clearPicture(t){if(pictureURL){URL.revokeObjectURL(pictureURL);pictureURL=null}$('picture').replaceChildren(document.createTextNode(t));}
async function show(){
 const id=++generation;current=list[pos]??null;$('position').textContent=list.length?(pos+1)+' / '+list.length:'0 items';
 $('prev').disabled=pos<=0;$('next').disabled=pos>=list.length-1;$('save').disabled=!current;clearPicture('No picture available');openAuthor();
 if(!current){$('item').textContent='No matching candidates';$('meta').textContent='';$('detail').textContent='';$('criteria').textContent='';return}
 const r=current,l=ledger.get(key(r));$('item').textContent=r.sourceText??r.lexeme?.headword??r.id;
 $('meta').textContent=r.kind+' · '+r.id+(r.topicTitle?' · '+r.topicTitle:'');
 $('criteria').textContent=r.criteria;$('decision').value=l.decision;
 $('decision').querySelector('[value="reviewed_candidate"]').disabled=!r.candidateAvailable||['study-board','topic-map'].includes(r.sceneBinding?.provenance.candidateKind);
 if(r.sceneBinding?.provenance.candidateKind==='topic-map')$('meta').textContent+=' · Topic map draft · Contextual review unavailable';
 if(r.sceneBinding?.provenance.candidateKind==='study-board')$('meta').textContent+=' · Study board draft — contextual review unavailable';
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
