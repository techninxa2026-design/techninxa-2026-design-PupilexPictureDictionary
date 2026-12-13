"""Render original vocabulary PNGs and validate the complete raster inventory."""
import json,hashlib
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_grocery_measures import market,container_art,measure
ROWS=[
  [
    "t041_01",
    "bottle return",
    "word",
    0,
    "bottle return"
  ],
  [
    "t041_02",
    "meat and poultry section",
    "word",
    0,
    "meat and poultry section"
  ],
  [
    "t041_03",
    "shopping cart",
    "word",
    0,
    "shopping cart"
  ],
  [
    "t041_04",
    "canned goods",
    "word",
    0,
    "canned goods"
  ],
  [
    "t041_05",
    "aisle",
    "word",
    0,
    "aisle"
  ],
  [
    "t041_06",
    "baked goods",
    "word",
    0,
    "baked goods"
  ],
  [
    "t041_07",
    "shopping basket",
    "word",
    0,
    "shopping basket"
  ],
  [
    "t041_08",
    "manager",
    "word",
    0,
    "manager"
  ],
  [
    "t041_09",
    "dairy section",
    "word",
    0,
    "dairy section"
  ],
  [
    "t041_010",
    "pet food",
    "word",
    0,
    "pet food"
  ],
  [
    "t041_011",
    "produce section",
    "word",
    0,
    "produce section"
  ],
  [
    "t041_024",
    "soup",
    "word",
    0,
    "soup"
  ],
  [
    "t041_025",
    "tuna",
    "word",
    0,
    "tuna"
  ],
  [
    "t041_028",
    "rice",
    "word",
    0,
    "rice"
  ],
  [
    "t041_029",
    "bread",
    "word",
    0,
    "bread"
  ],
  [
    "t041_032",
    "cake",
    "word",
    0,
    "cake"
  ],
  [
    "t041_033",
    "yogurt",
    "word",
    0,
    "yogurt"
  ],
  [
    "t041_036",
    "butter",
    "word",
    0,
    "butter"
  ],
  [
    "t041_037",
    "sour cream",
    "word",
    0,
    "sour cream"
  ],
  [
    "t041_112",
    "frozen foods",
    "word",
    1,
    "frozen foods"
  ],
  [
    "t041_113",
    "baking products",
    "word",
    1,
    "baking products"
  ],
  [
    "t041_114",
    "paper products",
    "word",
    1,
    "paper products"
  ],
  [
    "t041_115",
    "beverages",
    "word",
    1,
    "beverages"
  ],
  [
    "t041_116",
    "snack foods",
    "word",
    1,
    "snack foods"
  ],
  [
    "t041_117",
    "checkstand",
    "word",
    1,
    "checkstand"
  ],
  [
    "t041_118",
    "cash register",
    "word",
    1,
    "cash register"
  ],
  [
    "t041_119",
    "checker",
    "word",
    1,
    "checker"
  ],
  [
    "t041_120",
    "line",
    "word",
    1,
    "line"
  ],
  [
    "t041_121",
    "bagger",
    "word",
    1,
    "bagger"
  ],
  [
    "t041_122",
    "paper bag",
    "word",
    1,
    "paper bag"
  ],
  [
    "t041_123",
    "plastic bag",
    "word",
    1,
    "plastic bag"
  ],
  [
    "t041_140",
    "potato chips",
    "word",
    1,
    "potato chips"
  ],
  [
    "t041_141",
    "candy bar",
    "word",
    1,
    "candy bar"
  ],
  [
    "t041_144",
    "ice cream",
    "word",
    1,
    "ice cream"
  ],
  [
    "t041_145",
    "flour",
    "word",
    1,
    "flour"
  ],
  [
    "t041_148",
    "sugar",
    "word",
    1,
    "sugar"
  ],
  [
    "t041_149",
    "oil",
    "word",
    1,
    "oil"
  ],
  [
    "t041_152",
    "soda",
    "word",
    1,
    "soda"
  ],
  [
    "t041_153",
    "bottled water",
    "word",
    1,
    "bottled water"
  ],
  [
    "t041_026",
    "beans",
    "word",
    0,
    "beans"
  ],
  [
    "t041_027",
    "spaghetti",
    "word",
    0,
    "spaghetti"
  ],
  [
    "t041_030",
    "rolls",
    "word",
    0,
    "rolls"
  ],
  [
    "t041_031",
    "cookies",
    "word",
    0,
    "cookies"
  ],
  [
    "t041_034",
    "eggs",
    "word",
    0,
    "eggs"
  ],
  [
    "t041_035",
    "milk",
    "word",
    0,
    "milk"
  ],
  [
    "t041_038",
    "cheese",
    "word",
    0,
    "cheese"
  ],
  [
    "t041_039",
    "margarine",
    "word",
    0,
    "margarine"
  ],
  [
    "t041_142",
    "gum",
    "word",
    1,
    "gum"
  ],
  [
    "t041_143",
    "frozen vegetables",
    "word",
    1,
    "frozen vegetables"
  ],
  [
    "t041_146",
    "spices",
    "word",
    1,
    "spices"
  ],
  [
    "t041_147",
    "cake mix",
    "word",
    1,
    "cake mix"
  ],
  [
    "t041_150",
    "apple juice",
    "word",
    1,
    "apple juice"
  ],
  [
    "t041_151",
    "instant coffee",
    "word",
    1,
    "instant coffee"
  ],
  [
    "t041_154",
    "plastic wrap",
    "word",
    1,
    "plastic wrap"
  ],
  [
    "t041_155",
    "aluminum foil",
    "word",
    1,
    "aluminum foil"
  ],
  [
    "t042_01",
    "bottle",
    "word",
    0,
    "bottle"
  ],
  [
    "t042_02",
    "jar",
    "word",
    0,
    "jar"
  ],
  [
    "t042_03",
    "can",
    "word",
    0,
    "can"
  ],
  [
    "t042_04",
    "carton",
    "word",
    0,
    "carton"
  ],
  [
    "t042_05",
    "container",
    "word",
    0,
    "container"
  ],
  [
    "t042_06",
    "box",
    "word",
    0,
    "box"
  ],
  [
    "t042_07",
    "bag",
    "word",
    0,
    "bag"
  ],
  [
    "t042_08",
    "package",
    "word",
    0,
    "package"
  ],
  [
    "t042_09",
    "six-pack",
    "word",
    0,
    "six-pack"
  ],
  [
    "t042_010",
    "loaf",
    "word",
    0,
    "loaf"
  ],
  [
    "t042_011",
    "roll",
    "word",
    0,
    "roll"
  ],
  [
    "t042_012",
    "tube",
    "word",
    0,
    "tube"
  ],
  [
    "t042_013",
    "a bottle of soda",
    "word",
    0,
    "a bottle of soda"
  ],
  [
    "t042_014",
    "a jar of jam",
    "word",
    0,
    "a jar of jam"
  ],
  [
    "t042_015",
    "a can of soup",
    "word",
    0,
    "a can of soup"
  ],
  [
    "t042_016",
    "a carton of eggs",
    "word",
    0,
    "a carton of eggs"
  ],
  [
    "t042_017",
    "a container of cottage cheese",
    "phrase",
    0,
    "a container of cottage cheese"
  ],
  [
    "t042_018",
    "a box of cereal",
    "word",
    0,
    "a box of cereal"
  ],
  [
    "t042_019",
    "a bag of flour",
    "word",
    0,
    "a bag of flour"
  ],
  [
    "t042_020",
    "a package of cookies",
    "word",
    0,
    "a package of cookies"
  ],
  [
    "t042_021",
    "a six-pack of soda",
    "word",
    0,
    "a six-pack of soda"
  ],
  [
    "t042_022",
    "a loaf of bread",
    "word",
    0,
    "a loaf of bread"
  ],
  [
    "t042_023",
    "a roll of paper towels",
    "phrase",
    0,
    "a roll of paper towels"
  ],
  [
    "t042_024",
    "a tube of toothpaste",
    "word",
    0,
    "a tube of toothpaste"
  ],
  [
    "t043_01",
    "a fluid ounce of water",
    "phrase",
    0,
    "a fluid ounce of water"
  ],
  [
    "t043_02",
    "teaspoon (tsp.)",
    "word",
    0,
    "teaspoon (tsp.)"
  ],
  [
    "t043_03",
    "a pint of yogurt",
    "word",
    0,
    "a pint of yogurt"
  ],
  [
    "t043_04",
    "a quart of milk",
    "word",
    0,
    "a quart of milk"
  ],
  [
    "t043_05",
    "a gallon of apple juice",
    "phrase",
    0,
    "a gallon of apple juice"
  ],
  [
    "t043_06",
    "a teaspoon of salt",
    "word",
    0,
    "a teaspoon of salt"
  ],
  [
    "t043_07",
    "a tablespoon of sugar",
    "word",
    0,
    "a tablespoon of sugar"
  ],
  [
    "t043_08",
    "a 1/4 cup of brown sugar",
    "phrase",
    0,
    "a 1/4 cup of brown sugar"
  ],
  [
    "t043_09",
    "a 1/2 cup of raisins",
    "phrase",
    0,
    "a 1/2 cup of raisins"
  ],
  [
    "t043_010",
    "a cup of flour",
    "word",
    0,
    "a cup of flour"
  ],
  [
    "t043_011",
    "an ounce of cheese",
    "word",
    0,
    "an ounce of cheese"
  ],
  [
    "t043_012",
    "a pound of roast beef",
    "phrase",
    0,
    "a pound of roast beef"
  ],
  [
    "t043_030",
    "milliliters (ml.)",
    "word",
    0,
    "milliliters (ml.)"
  ],
  [
    "t043_0A",
    "Measure the ingredients",
    "action",
    0,
    "Measure the ingredients"
  ],
  [
    "t043_0B",
    "Weigh the food",
    "action",
    0,
    "Weigh the food"
  ],
  [
    "t043_0C",
    "Convert the measurements",
    "action",
    0,
    "Convert the measurements"
  ],
  [
    "t043_02_add1",
    "a cup of oil",
    "word",
    0,
    "a cup of oil"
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
            {"t041":market,"t042":container_art,"t043":measure}[id.split("_")[0]](a,k);a.save(p)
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
