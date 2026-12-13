"""Render original vocabulary PNGs and validate the complete raster inventory."""
import json,hashlib
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_clothing_shapes import clothing1,clothing2,clothing3
ROWS=[
  [
    "t049_01",
    "three-piece suit",
    "word",
    0,
    "three-piece suit"
  ],
  [
    "t049_02",
    "suit",
    "word",
    0,
    "suit"
  ],
  [
    "t049_03",
    "dress",
    "word",
    0,
    "dress"
  ],
  [
    "t049_04",
    "shirt",
    "word",
    0,
    "shirt"
  ],
  [
    "t049_05",
    "jeans",
    "word",
    0,
    "jeans"
  ],
  [
    "t049_06",
    "sports coat",
    "word",
    0,
    "sports coat"
  ],
  [
    "t049_07",
    "turtleneck",
    "word",
    0,
    "turtleneck"
  ],
  [
    "t049_09",
    "blouse",
    "word",
    0,
    "blouse"
  ],
  [
    "t049_010",
    "skirt",
    "word",
    0,
    "skirt"
  ],
  [
    "t049_011",
    "pullover sweater",
    "word",
    0,
    "pullover sweater"
  ],
  [
    "t049_012",
    "T-shirt",
    "word",
    0,
    "T-shirt"
  ],
  [
    "t049_013",
    "shorts",
    "word",
    0,
    "shorts"
  ],
  [
    "t049_014",
    "sweatshirt",
    "word",
    0,
    "sweatshirt"
  ],
  [
    "t049_015",
    "sweatpants",
    "word",
    0,
    "sweatpants"
  ],
  [
    "t049_116",
    "jumpsuit",
    "word",
    1,
    "jumpsuit"
  ],
  [
    "t049_117",
    "uniform",
    "word",
    1,
    "uniform"
  ],
  [
    "t049_118",
    "jumper",
    "word",
    1,
    "jumper"
  ],
  [
    "t049_119",
    "maternity dress",
    "word",
    1,
    "maternity dress"
  ],
  [
    "t049_120",
    "knit shirt",
    "word",
    1,
    "knit shirt"
  ],
  [
    "t049_121",
    "overalls",
    "word",
    1,
    "overalls"
  ],
  [
    "t049_122",
    "tunic",
    "word",
    1,
    "tunic"
  ],
  [
    "t049_123",
    "leggings",
    "word",
    1,
    "leggings"
  ],
  [
    "t049_124",
    "vest",
    "word",
    1,
    "vest"
  ],
  [
    "t049_125",
    "split skirt",
    "word",
    1,
    "split skirt"
  ],
  [
    "t049_126",
    "sports shirt",
    "word",
    1,
    "sports shirt"
  ],
  [
    "t049_127",
    "cardigan sweater",
    "word",
    1,
    "cardigan sweater"
  ],
  [
    "t049_128",
    "tuxedo",
    "word",
    1,
    "tuxedo"
  ],
  [
    "t049_129",
    "evening gown",
    "word",
    1,
    "evening gown"
  ],
  [
    "t049_08",
    "slacks/pants",
    "word",
    0,
    "slacks/pants"
  ],
  [
    "t050_01",
    "hat",
    "word",
    0,
    "hat"
  ],
  [
    "t050_02",
    "overcoat",
    "word",
    0,
    "overcoat"
  ],
  [
    "t050_03",
    "leather jacket",
    "word",
    0,
    "leather jacket"
  ],
  [
    "t050_04",
    "wool",
    "word",
    0,
    "wool"
  ],
  [
    "t050_05",
    "gloves",
    "word",
    0,
    "gloves"
  ],
  [
    "t050_06",
    "cap",
    "word",
    0,
    "cap"
  ],
  [
    "t050_07",
    "jacket",
    "word",
    0,
    "jacket"
  ],
  [
    "t050_08",
    "parka",
    "word",
    0,
    "parka"
  ],
  [
    "t050_09",
    "mittens",
    "word",
    0,
    "mittens"
  ],
  [
    "t050_010",
    "ski cap",
    "word",
    0,
    "ski cap"
  ],
  [
    "t050_011",
    "tights",
    "word",
    0,
    "tights"
  ],
  [
    "t050_012",
    "earmuffs",
    "word",
    0,
    "earmuffs"
  ],
  [
    "t050_013",
    "down vest",
    "word",
    0,
    "down vest"
  ],
  [
    "t050_014",
    "ski mask",
    "word",
    0,
    "ski mask"
  ],
  [
    "t050_015",
    "down jacket",
    "word",
    0,
    "down jacket"
  ],
  [
    "t050_016",
    "umbrella",
    "word",
    0,
    "umbrella"
  ],
  [
    "t050_017",
    "raincoat",
    "word",
    0,
    "raincoat"
  ],
  [
    "t050_018",
    "poncho",
    "word",
    0,
    "poncho"
  ],
  [
    "t050_019",
    "rain boots",
    "word",
    0,
    "rain boots"
  ],
  [
    "t050_020",
    "trench coat",
    "word",
    0,
    "trench coat"
  ],
  [
    "t050_021",
    "sunglasses",
    "word",
    0,
    "sunglasses"
  ],
  [
    "t050_022",
    "swimming trunks",
    "word",
    0,
    "swimming trunks"
  ],
  [
    "t050_023",
    "straw hat",
    "word",
    0,
    "straw hat"
  ],
  [
    "t050_024",
    "windbreaker",
    "word",
    0,
    "windbreaker"
  ],
  [
    "t050_025",
    "cover-up",
    "word",
    0,
    "cover-up"
  ],
  [
    "t050_026",
    "swimsuit/bathing suit",
    "word",
    0,
    "swimsuit/bathing suit"
  ],
  [
    "t050_027",
    "baseball cap",
    "word",
    0,
    "baseball cap"
  ],
  [
    "t051_01",
    "leotard",
    "word",
    0,
    "leotard"
  ],
  [
    "t051_02",
    "tank top",
    "word",
    0,
    "tank top"
  ],
  [
    "t051_03",
    "bike shorts",
    "word",
    0,
    "bike shorts"
  ],
  [
    "t051_04",
    "pajamas",
    "word",
    0,
    "pajamas"
  ],
  [
    "t051_05",
    "nightgown",
    "word",
    0,
    "nightgown"
  ],
  [
    "t051_06",
    "slippers",
    "word",
    0,
    "slippers"
  ],
  [
    "t051_07",
    "blanket sleeper",
    "word",
    0,
    "blanket sleeper"
  ],
  [
    "t051_08",
    "bathrobe",
    "word",
    0,
    "bathrobe"
  ],
  [
    "t051_09",
    "nightshirt",
    "word",
    0,
    "nightshirt"
  ],
  [
    "t051_010",
    "undershirt",
    "word",
    0,
    "undershirt"
  ],
  [
    "t051_011",
    "long underwear",
    "word",
    0,
    "long underwear"
  ],
  [
    "t051_012",
    "boxer shorts",
    "word",
    0,
    "boxer shorts"
  ],
  [
    "t051_013",
    "briefs",
    "word",
    0,
    "briefs"
  ],
  [
    "t051_014",
    "athletic supporter/jockstrap",
    "word",
    0,
    "athletic supporter/jockstrap"
  ],
  [
    "t051_015",
    "socks",
    "word",
    0,
    "socks"
  ],
  [
    "t051_016",
    "(bikini) panties",
    "word",
    0,
    "(bikini) panties"
  ],
  [
    "t051_017",
    "briefs",
    "word",
    0,
    "women's briefs"
  ],
  [
    "t051_018",
    "girdle",
    "word",
    0,
    "girdle"
  ],
  [
    "t051_019",
    "garter belt",
    "word",
    0,
    "garter belt"
  ],
  [
    "t051_020",
    "bra",
    "word",
    0,
    "bra"
  ],
  [
    "t051_021",
    "camisole",
    "word",
    0,
    "camisole"
  ],
  [
    "t051_022",
    "full slip",
    "word",
    0,
    "full slip"
  ],
  [
    "t051_023",
    "half slip",
    "word",
    0,
    "half slip"
  ],
  [
    "t051_024",
    "knee-highs",
    "word",
    0,
    "knee-highs"
  ],
  [
    "t051_025",
    "kneesocks",
    "word",
    0,
    "kneesocks"
  ],
  [
    "t051_026",
    "stockings",
    "word",
    0,
    "stockings"
  ],
  [
    "t051_027",
    "pantyhose",
    "word",
    0,
    "pantyhose"
  ]
]
def main():
    m=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"]:e for e in m["entries"]}
    hashes={e["sha256"]:e["wordId"] for e in m["entries"]}
    new=[]
    for id,word,kind,page,k in ROWS:
        digest=identity(id,word,kind,page)
        if id in ids:
            assert ids[id]["identitySha256"]==digest
            continue
        p=FOLDER/(id+".png");assert not p.exists()
        a=Art()
        try:
            {"t049":clothing1,"t050":clothing2,"t051":clothing3}[id.split("_")[0]](a,k);a.save(p)
        except Exception as e:raise RuntimeError(f"Failed {id} {k}") from e
        raw=p.read_bytes();h=hashlib.sha256(raw).hexdigest()
        assert h not in hashes,f"Duplicate {id} {k}: {hashes.get(h)}"
        hashes[h]=id
        with Image.open(p) as im:
            im.load();assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8,id
        new.append({"wordId":id,"identitySha256":digest,"file":p.name,"sha256":h,"bytes":len(raw),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted programmatically drawn basic educational 2D illustration"})
        print(f"Rendered {id}",flush=True)
    m["entries"].extend(new)
    MANIFEST.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated {len(new)} PNGs; {len(m['entries'])} total.")
if __name__=="__main__":main()
