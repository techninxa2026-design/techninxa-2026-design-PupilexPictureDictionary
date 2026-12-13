"""Render original vocabulary PNGs and validate the complete raster inventory."""
import json,hashlib
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_accessories_laundry import accessory,description,laundry
ROWS=[
  [
    "t052_01",
    "salesclerk",
    "word",
    0,
    "salesclerk"
  ],
  [
    "t052_02",
    "suspenders",
    "word",
    0,
    "suspenders"
  ],
  [
    "t052_05",
    "hats",
    "word",
    0,
    "hats"
  ],
  [
    "t052_012",
    "sole",
    "word",
    0,
    "sole"
  ],
  [
    "t052_013",
    "heel",
    "word",
    0,
    "heel"
  ],
  [
    "t052_014",
    "shoelace",
    "word",
    0,
    "shoelace"
  ],
  [
    "t052_015",
    "toe",
    "word",
    0,
    "toe"
  ],
  [
    "t052_016",
    "pumps",
    "word",
    0,
    "pumps"
  ],
  [
    "t052_017",
    "high heels",
    "word",
    0,
    "high heels"
  ],
  [
    "t052_018",
    "boots",
    "word",
    0,
    "boots"
  ],
  [
    "t052_019",
    "loafers",
    "word",
    0,
    "loafers"
  ],
  [
    "t052_020",
    "oxfords",
    "word",
    0,
    "oxfords"
  ],
  [
    "t052_021",
    "hiking boots",
    "word",
    0,
    "hiking boots"
  ],
  [
    "t052_022",
    "tennis shoes",
    "word",
    0,
    "tennis shoes"
  ],
  [
    "t052_023",
    "athletic shoes",
    "word",
    0,
    "athletic shoes"
  ],
  [
    "t052_024",
    "sandals",
    "word",
    0,
    "sandals"
  ],
  [
    "t052_16",
    "purses/handbags",
    "word",
    1,
    "purses/handbags"
  ],
  [
    "t052_17",
    "display case",
    "word",
    1,
    "display case"
  ],
  [
    "t052_18",
    "jewelry",
    "word",
    1,
    "jewelry"
  ],
  [
    "t052_19",
    "necklaces",
    "word",
    1,
    "necklaces"
  ],
  [
    "t052_110",
    "ties",
    "word",
    1,
    "ties"
  ],
  [
    "t052_111",
    "belts",
    "word",
    1,
    "belts"
  ],
  [
    "t052_125",
    "change purse",
    "word",
    1,
    "change purse"
  ],
  [
    "t052_126",
    "wallet",
    "word",
    1,
    "wallet"
  ],
  [
    "t052_127",
    "shoulder bag",
    "word",
    1,
    "shoulder bag"
  ],
  [
    "t052_129",
    "tote bag",
    "word",
    1,
    "tote bag"
  ],
  [
    "t052_130",
    "string of pearls",
    "word",
    1,
    "string of pearls"
  ],
  [
    "t052_131",
    "chain",
    "word",
    1,
    "chain"
  ],
  [
    "t052_132",
    "beads",
    "word",
    1,
    "beads"
  ],
  [
    "t052_133",
    "locket",
    "word",
    1,
    "locket"
  ],
  [
    "t052_134",
    "(wristwatch",
    "word",
    1,
    "(wristwatch"
  ],
  [
    "t052_135",
    "bracelet",
    "word",
    1,
    "bracelet"
  ],
  [
    "t052_136",
    "pin",
    "word",
    1,
    "pin"
  ],
  [
    "t052_137",
    "pierced earrings",
    "word",
    1,
    "pierced earrings"
  ],
  [
    "t052_138",
    "clip-on earrings",
    "word",
    1,
    "clip-on earrings"
  ],
  [
    "t052_139",
    "ring",
    "word",
    1,
    "ring"
  ],
  [
    "t052_140",
    "bow tie",
    "word",
    1,
    "bow tie"
  ],
  [
    "t052_141",
    "belt buckle",
    "word",
    1,
    "belt buckle"
  ],
  [
    "t052_142",
    "handkerchief",
    "word",
    1,
    "handkerchief"
  ],
  [
    "t052_143",
    "key chain",
    "word",
    1,
    "key chain"
  ],
  [
    "t052_03",
    "shoe department",
    "word",
    0,
    "shoe department"
  ],
  [
    "t052_04",
    "silk scarves",
    "word",
    0,
    "silk scarves"
  ],
  [
    "t052_128",
    "backpack/bookbag",
    "word",
    1,
    "backpack/bookbag"
  ],
  [
    "t053_01",
    "extra small",
    "word",
    0,
    "extra small"
  ],
  [
    "t053_02",
    "small",
    "word",
    0,
    "small"
  ],
  [
    "t053_03",
    "medium",
    "word",
    0,
    "medium"
  ],
  [
    "t053_04",
    "large",
    "word",
    0,
    "large"
  ],
  [
    "t053_05",
    "extra large",
    "word",
    0,
    "extra large"
  ],
  [
    "t053_06",
    "solid green",
    "word",
    0,
    "solid green"
  ],
  [
    "t053_07",
    "striped",
    "word",
    0,
    "striped"
  ],
  [
    "t053_08",
    "polka-dotted",
    "word",
    0,
    "polka-dotted"
  ],
  [
    "t053_09",
    "plaid",
    "word",
    0,
    "plaid"
  ],
  [
    "t053_010",
    "print",
    "word",
    0,
    "print"
  ],
  [
    "t053_011",
    "checked",
    "word",
    0,
    "checked"
  ],
  [
    "t053_012",
    "floral",
    "word",
    0,
    "floral"
  ],
  [
    "t053_013",
    "paisley",
    "word",
    0,
    "paisley"
  ],
  [
    "t053_014",
    "wool sweater",
    "word",
    0,
    "wool sweater"
  ],
  [
    "t053_015",
    "silk scarf",
    "word",
    0,
    "silk scarf"
  ],
  [
    "t053_016",
    "cotton T-shirt",
    "word",
    0,
    "cotton T-shirt"
  ],
  [
    "t053_017",
    "linen jacket",
    "word",
    0,
    "linen jacket"
  ],
  [
    "t053_018",
    "leather boots",
    "word",
    0,
    "leather boots"
  ],
  [
    "t053_019",
    "nylon stockings",
    "word",
    0,
    "nylon stockings"
  ],
  [
    "t053_020",
    "too small",
    "word",
    0,
    "too small"
  ],
  [
    "t053_022",
    "stain",
    "word",
    0,
    "stain"
  ],
  [
    "t053_024",
    "broken zipper",
    "word",
    0,
    "broken zipper"
  ],
  [
    "t053_126",
    "crewneck sweater",
    "word",
    1,
    "crewneck sweater"
  ],
  [
    "t053_127",
    "V-neck sweater",
    "word",
    1,
    "V-neck sweater"
  ],
  [
    "t053_128",
    "turtleneck sweater",
    "word",
    1,
    "turtleneck sweater"
  ],
  [
    "t053_129",
    "sleeveless shirt",
    "word",
    1,
    "sleeveless shirt"
  ],
  [
    "t053_130",
    "short-sleeved shirt",
    "word",
    1,
    "short-sleeved shirt"
  ],
  [
    "t053_131",
    "long-sleeved shirt",
    "word",
    1,
    "long-sleeved shirt"
  ],
  [
    "t053_132",
    "new shoes",
    "word",
    1,
    "new shoes"
  ],
  [
    "t053_133",
    "old shoes",
    "word",
    1,
    "old shoes"
  ],
  [
    "t053_134",
    "long skirt",
    "word",
    1,
    "long skirt"
  ],
  [
    "t053_135",
    "short skirt",
    "word",
    1,
    "short skirt"
  ],
  [
    "t053_136",
    "formal dress",
    "word",
    1,
    "formal dress"
  ],
  [
    "t053_137",
    "casual dress",
    "word",
    1,
    "casual dress"
  ],
  [
    "t053_138",
    "plain blouse",
    "word",
    1,
    "plain blouse"
  ],
  [
    "t053_139",
    "fancy blouse",
    "word",
    1,
    "fancy blouse"
  ],
  [
    "t053_140",
    "light jacket",
    "word",
    1,
    "light jacket"
  ],
  [
    "t053_141",
    "heavy jacket",
    "word",
    1,
    "heavy jacket"
  ],
  [
    "t053_142",
    "loose pants/baggy pants",
    "word",
    1,
    "loose pants/baggy pants"
  ],
  [
    "t053_143",
    "tight pants",
    "word",
    1,
    "tight pants"
  ],
  [
    "t053_144",
    "wide tie",
    "word",
    1,
    "wide tie"
  ],
  [
    "t053_145",
    "narrow tie",
    "word",
    1,
    "narrow tie"
  ],
  [
    "t053_146",
    "low heels",
    "word",
    1,
    "low heels"
  ],
  [
    "t053_147",
    "high heels",
    "word",
    1,
    "high heels"
  ],
  [
    "t053_021",
    "too big",
    "word",
    0,
    "too big"
  ],
  [
    "t053_023",
    "rip/tear",
    "word",
    0,
    "rip/tear"
  ],
  [
    "t053_025",
    "missing button",
    "word",
    0,
    "missing button"
  ],
  [
    "t054_01",
    "laundry",
    "word",
    0,
    "laundry"
  ],
  [
    "t054_02",
    "laundry basket",
    "word",
    0,
    "laundry basket"
  ],
  [
    "t054_03",
    "washer",
    "word",
    0,
    "washer"
  ],
  [
    "t054_04",
    "dryer",
    "word",
    0,
    "dryer"
  ],
  [
    "t054_05",
    "dryer sheets",
    "word",
    0,
    "dryer sheets"
  ],
  [
    "t054_06",
    "fabric softener",
    "word",
    0,
    "fabric softener"
  ],
  [
    "t054_07",
    "laundry detergent",
    "word",
    0,
    "laundry detergent"
  ],
  [
    "t054_08",
    "bleach",
    "word",
    0,
    "bleach"
  ],
  [
    "t054_09",
    "clothesline",
    "word",
    0,
    "clothesline"
  ],
  [
    "t054_010",
    "clothespin",
    "word",
    0,
    "clothespin"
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
            {"t052":accessory,"t053":description,"t054":laundry}[id.split("_")[0]](a,k);a.save(p)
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
