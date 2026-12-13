"""Render original vocabulary PNGs and validate the complete raster inventory."""
import json,hashlib
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_cooking_utensils import cook,utensils
ROWS=[
  [
    "t044_045",
    "Bake at 350° for 45 minutes",
    "action",
    0,
    "bake"
  ],
  [
    "t044_0A",
    "Break 3 eggs",
    "action",
    0,
    "break"
  ],
  [
    "t044_0B",
    "Beat well",
    "action",
    0,
    "beat"
  ],
  [
    "t044_0C",
    "Grease the pan",
    "action",
    0,
    "grease"
  ],
  [
    "t044_0D",
    "Pour the eggs into the pan",
    "action",
    0,
    "pour"
  ],
  [
    "t044_0E",
    "Stir",
    "action",
    0,
    "stir"
  ],
  [
    "t044_0F",
    "Cook until done",
    "action",
    0,
    "done"
  ],
  [
    "t044_0G",
    "Chop the onions",
    "action",
    0,
    "chop"
  ],
  [
    "t044_0H",
    "Sauté the onions",
    "action",
    0,
    "saute"
  ],
  [
    "t044_0I",
    "Steam the broccoli",
    "action",
    0,
    "steam"
  ],
  [
    "t044_0J",
    "Grate the cheese",
    "action",
    0,
    "grate"
  ],
  [
    "t044_0K",
    "Mix the ingredients",
    "action",
    0,
    "mix"
  ],
  [
    "t044_0M",
    "Cut up the chicken",
    "action",
    0,
    "cut"
  ],
  [
    "t044_0N",
    "Peel the carrots",
    "action",
    0,
    "peel"
  ],
  [
    "t044_0O",
    "Slice the carrots",
    "action",
    0,
    "slice"
  ],
  [
    "t044_0P",
    "Boil the chicken",
    "action",
    0,
    "boil"
  ],
  [
    "t044_0Q",
    "Add the vegetables",
    "action",
    0,
    "add"
  ],
  [
    "t044_0R",
    "Simmer for 1 hour",
    "action",
    0,
    "simmer"
  ],
  [
    "t044_0S",
    "fry",
    "action",
    0,
    "fry"
  ],
  [
    "t044_0T",
    "barbecue/grill",
    "action",
    0,
    "grill"
  ],
  [
    "t044_0U",
    "roast",
    "action",
    0,
    "roast"
  ],
  [
    "t044_0V",
    "broil",
    "action",
    0,
    "broil"
  ],
  [
    "t044_0W",
    "stir-fry",
    "action",
    0,
    "stirfry"
  ],
  [
    "t045_01",
    "can opener",
    "word",
    0,
    "can opener"
  ],
  [
    "t045_02",
    "grater",
    "word",
    0,
    "grater"
  ],
  [
    "t045_03",
    "plastic storage container",
    "word",
    0,
    "plastic storage container"
  ],
  [
    "t045_04",
    "steamer",
    "word",
    0,
    "steamer"
  ],
  [
    "t045_05",
    "frying pan",
    "word",
    0,
    "frying pan"
  ],
  [
    "t045_06",
    "pot",
    "word",
    0,
    "pot"
  ],
  [
    "t045_07",
    "ladle",
    "word",
    0,
    "ladle"
  ],
  [
    "t045_08",
    "double boiler",
    "word",
    0,
    "double boiler"
  ],
  [
    "t045_09",
    "wooden spoon",
    "word",
    0,
    "wooden spoon"
  ],
  [
    "t045_010",
    "garlic press",
    "word",
    0,
    "garlic press"
  ],
  [
    "t045_011",
    "casserole dish",
    "word",
    0,
    "casserole dish"
  ],
  [
    "t045_012",
    "carving knife",
    "word",
    0,
    "carving knife"
  ],
  [
    "t045_013",
    "roasting pan",
    "word",
    0,
    "roasting pan"
  ],
  [
    "t045_014",
    "roasting rack",
    "word",
    0,
    "roasting rack"
  ],
  [
    "t045_015",
    "vegetable peeler",
    "word",
    0,
    "vegetable peeler"
  ],
  [
    "t045_016",
    "paring knife",
    "word",
    0,
    "paring knife"
  ],
  [
    "t045_017",
    "colander",
    "word",
    0,
    "colander"
  ],
  [
    "t045_018",
    "kitchen timer",
    "word",
    0,
    "kitchen timer"
  ],
  [
    "t045_019",
    "spatula",
    "word",
    0,
    "spatula"
  ],
  [
    "t045_020",
    "eggbeater",
    "word",
    0,
    "eggbeater"
  ],
  [
    "t045_021",
    "whisk",
    "word",
    0,
    "whisk"
  ],
  [
    "t045_022",
    "strainer",
    "word",
    0,
    "strainer"
  ],
  [
    "t045_023",
    "tongs",
    "word",
    0,
    "tongs"
  ],
  [
    "t045_024",
    "lid",
    "word",
    0,
    "lid"
  ],
  [
    "t045_025",
    "saucepan",
    "word",
    0,
    "saucepan"
  ],
  [
    "t045_026",
    "cake pan",
    "word",
    0,
    "cake pan"
  ],
  [
    "t045_027",
    "cookie sheet",
    "word",
    0,
    "cookie sheet"
  ],
  [
    "t045_028",
    "pie pan",
    "word",
    0,
    "pie pan"
  ],
  [
    "t045_029",
    "pot holders",
    "word",
    0,
    "pot holders"
  ],
  [
    "t045_030",
    "rolling pin",
    "word",
    0,
    "rolling pin"
  ],
  [
    "t045_031",
    "mixing bowl",
    "word",
    0,
    "mixing bowl"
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
            {"t044":cook,"t045":utensils}[id.split("_")[0]](a,k);a.save(p)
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
