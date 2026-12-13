"""Render original vocabulary PNGs and validate the complete raster inventory."""
import json,hashlib
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_food_ingredients import vegetable,meat,seafood
ROWS=[
  [
    "t038_09",
    "celery",
    "word",
    0,
    "celery"
  ],
  [
    "t038_010",
    "parsley",
    "word",
    0,
    "parsley"
  ],
  [
    "t038_011",
    "spinach",
    "word",
    0,
    "spinach"
  ],
  [
    "t038_012",
    "cucumbers",
    "word",
    0,
    "cucumber"
  ],
  [
    "t038_013",
    "squash",
    "word",
    0,
    "squash"
  ],
  [
    "t038_014",
    "turnips",
    "word",
    0,
    "turnip"
  ],
  [
    "t038_015",
    "broccoli",
    "word",
    0,
    "broccoli"
  ],
  [
    "t038_016",
    "cauliflower",
    "word",
    0,
    "cauliflower"
  ],
  [
    "t038_017",
    "scallions",
    "word",
    0,
    "scallions"
  ],
  [
    "t038_018",
    "eggplants",
    "word",
    0,
    "eggplant"
  ],
  [
    "t038_019",
    "peas",
    "word",
    0,
    "peas"
  ],
  [
    "t038_020",
    "artichokes",
    "word",
    0,
    "artichoke"
  ],
  [
    "t038_021",
    "potatoes",
    "word",
    0,
    "potato"
  ],
  [
    "t038_022",
    "yams",
    "word",
    0,
    "yam"
  ],
  [
    "t038_023",
    "tomatoes",
    "word",
    0,
    "tomato"
  ],
  [
    "t038_024",
    "asparagus",
    "word",
    0,
    "asparagus"
  ],
  [
    "t038_025",
    "string beans",
    "word",
    0,
    "beans"
  ],
  [
    "t038_026",
    "mushrooms",
    "word",
    0,
    "mushroom"
  ],
  [
    "t038_027",
    "corn",
    "word",
    0,
    "corn"
  ],
  [
    "t038_028",
    "onions",
    "word",
    0,
    "onion"
  ],
  [
    "t038_029",
    "garlic",
    "word",
    0,
    "garlic"
  ],
  [
    "t039_01",
    "roast beef",
    "word",
    0,
    "roast beef"
  ],
  [
    "t039_02",
    "steak",
    "word",
    0,
    "steak"
  ],
  [
    "t039_03",
    "stewing beef",
    "word",
    0,
    "stewing beef"
  ],
  [
    "t039_04",
    "ground beef",
    "word",
    0,
    "ground beef"
  ],
  [
    "t039_05",
    "beef ribs",
    "word",
    0,
    "beef ribs"
  ],
  [
    "t039_06",
    "veal cutlets",
    "word",
    0,
    "veal cutlets"
  ],
  [
    "t039_07",
    "liver",
    "word",
    0,
    "liver"
  ],
  [
    "t039_08",
    "tripe",
    "word",
    0,
    "tripe"
  ],
  [
    "t039_09",
    "ham",
    "word",
    0,
    "ham"
  ],
  [
    "t039_010",
    "pork chops",
    "word",
    0,
    "pork chops"
  ],
  [
    "t039_011",
    "bacon",
    "word",
    0,
    "bacon"
  ],
  [
    "t039_012",
    "sausage",
    "word",
    0,
    "sausage"
  ],
  [
    "t039_013",
    "lamb shanks",
    "word",
    0,
    "lamb shanks"
  ],
  [
    "t039_014",
    "leg of lamb",
    "word",
    0,
    "leg of lamb"
  ],
  [
    "t039_015",
    "lamb chops",
    "word",
    0,
    "lamb chops"
  ],
  [
    "t039_016",
    "chicken",
    "word",
    0,
    "chicken"
  ],
  [
    "t039_017",
    "turkey",
    "word",
    0,
    "turkey"
  ],
  [
    "t039_018",
    "duck",
    "word",
    0,
    "duck"
  ],
  [
    "t039_019",
    "breasts",
    "word",
    0,
    "breasts"
  ],
  [
    "t039_020",
    "wings",
    "word",
    0,
    "wings"
  ],
  [
    "t039_021",
    "thighs",
    "word",
    0,
    "thighs"
  ],
  [
    "t039_022",
    "drumsticks",
    "word",
    0,
    "drumsticks"
  ],
  [
    "t039_023",
    "gizzards",
    "word",
    0,
    "gizzards"
  ],
  [
    "t039_024",
    "raw chicken",
    "word",
    0,
    "raw chicken"
  ],
  [
    "t039_025",
    "cooked chicken",
    "word",
    0,
    "cooked chicken"
  ],
  [
    "t040_01",
    "white bread",
    "word",
    0,
    "white bread"
  ],
  [
    "t040_02",
    "wheat bread",
    "word",
    0,
    "wheat bread"
  ],
  [
    "t040_03",
    "rye bread",
    "word",
    0,
    "rye bread"
  ],
  [
    "t040_04",
    "smoked turkey",
    "word",
    0,
    "smoked turkey"
  ],
  [
    "t040_05",
    "salami",
    "word",
    0,
    "salami"
  ],
  [
    "t040_06",
    "pastrami",
    "word",
    0,
    "pastrami"
  ],
  [
    "t040_07",
    "roast beef",
    "word",
    0,
    "roast beef"
  ],
  [
    "t040_08",
    "corned beef",
    "word",
    0,
    "corned beef"
  ],
  [
    "t040_09",
    "American cheese",
    "word",
    0,
    "American cheese"
  ],
  [
    "t040_010",
    "cheddar cheese",
    "word",
    0,
    "cheddar cheese"
  ],
  [
    "t040_011",
    "Swiss cheese",
    "word",
    0,
    "Swiss cheese"
  ],
  [
    "t040_012",
    "jack cheese",
    "word",
    0,
    "jack cheese"
  ],
  [
    "t040_013",
    "potato salad",
    "word",
    0,
    "potato salad"
  ],
  [
    "t040_014",
    "coleslaw",
    "word",
    0,
    "coleslaw"
  ],
  [
    "t040_015",
    "pasta salad",
    "word",
    0,
    "pasta salad"
  ],
  [
    "t040_016",
    "trout",
    "word",
    0,
    "trout"
  ],
  [
    "t040_017",
    "catfish",
    "word",
    0,
    "catfish"
  ],
  [
    "t040_018",
    "whole salmon",
    "word",
    0,
    "whole salmon"
  ],
  [
    "t040_019",
    "salmon steak",
    "word",
    0,
    "salmon steak"
  ],
  [
    "t040_020",
    "halibut",
    "word",
    0,
    "halibut"
  ],
  [
    "t040_021",
    "filet of sole",
    "word",
    0,
    "filet of sole"
  ],
  [
    "t040_022",
    "crab",
    "word",
    0,
    "crab"
  ],
  [
    "t040_023",
    "lobster",
    "word",
    0,
    "lobster"
  ],
  [
    "t040_024",
    "shrimp",
    "word",
    0,
    "shrimp"
  ],
  [
    "t040_025",
    "scallops",
    "word",
    0,
    "scallops"
  ],
  [
    "t040_026",
    "mussels",
    "word",
    0,
    "mussels"
  ],
  [
    "t040_027",
    "oysters",
    "word",
    0,
    "oysters"
  ],
  [
    "t040_028",
    "clams",
    "word",
    0,
    "clams"
  ],
  [
    "t040_029",
    "fresh fish",
    "word",
    0,
    "fresh fish"
  ],
  [
    "t040_030",
    "frozen fish",
    "word",
    0,
    "frozen fish"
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
            {"t038":vegetable,"t039":meat,"t040":seafood}[id.split("_")[0]](a,k);a.save(p)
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
