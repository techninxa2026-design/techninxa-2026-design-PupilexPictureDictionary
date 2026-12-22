"""Render original vocabulary PNGs and validate the complete raster inventory."""
import json,hashlib
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_restaurant_menus import fastfood,coffee_shop,restaurant
ROWS=[
  [
    "t046_01",
    "hamburger",
    "word",
    0,
    "hamburger"
  ],
  [
    "t046_02",
    "french fries",
    "word",
    0,
    "french fries"
  ],
  [
    "t046_03",
    "cheeseburger",
    "word",
    0,
    "cheeseburger"
  ],
  [
    "t046_04",
    "soda",
    "word",
    0,
    "soda"
  ],
  [
    "t046_05",
    "iced tea",
    "word",
    0,
    "iced tea"
  ],
  [
    "t046_06",
    "hot dog",
    "word",
    0,
    "hot dog"
  ],
  [
    "t046_07",
    "pizza",
    "word",
    0,
    "pizza"
  ],
  [
    "t046_08",
    "green salad",
    "word",
    0,
    "green salad"
  ],
  [
    "t046_09",
    "taco",
    "word",
    0,
    "taco"
  ],
  [
    "t046_010",
    "nachos",
    "word",
    0,
    "nachos"
  ],
  [
    "t046_011",
    "frozen yogurt",
    "word",
    0,
    "frozen yogurt"
  ],
  [
    "t046_012",
    "milk shake",
    "word",
    0,
    "milk shake"
  ],
  [
    "t046_013",
    "counter",
    "word",
    0,
    "counter"
  ],
  [
    "t046_014",
    "muffin",
    "word",
    0,
    "muffin"
  ],
  [
    "t046_015",
    "doughnut",
    "word",
    0,
    "doughnut"
  ],
  [
    "t046_016",
    "salad bar",
    "word",
    0,
    "salad bar"
  ],
  [
    "t046_017",
    "lettuce",
    "word",
    0,
    "lettuce"
  ],
  [
    "t046_018",
    "salad dressing",
    "word",
    0,
    "salad dressing"
  ],
  [
    "t046_019",
    "booth",
    "word",
    0,
    "booth"
  ],
  [
    "t046_020",
    "straw",
    "word",
    0,
    "straw"
  ],
  [
    "t046_021",
    "sugar",
    "word",
    0,
    "sugar"
  ],
  [
    "t046_022",
    "sugar substitute",
    "word",
    0,
    "sugar substitute"
  ],
  [
    "t046_023",
    "ketchup",
    "word",
    0,
    "ketchup"
  ],
  [
    "t046_024",
    "mustard",
    "word",
    0,
    "mustard"
  ],
  [
    "t046_025",
    "mayonnaise",
    "word",
    0,
    "mayonnaise"
  ],
  [
    "t046_026",
    "relish",
    "word",
    0,
    "relish"
  ],
  [
    "t046_0A",
    "eat",
    "action",
    0,
    "eat"
  ],
  [
    "t046_0B",
    "drink",
    "action",
    0,
    "drink"
  ],
  [
    "t047_01",
    "scrambled eggs",
    "word",
    0,
    "scrambled eggs"
  ],
  [
    "t047_02",
    "sausage",
    "word",
    0,
    "sausage"
  ],
  [
    "t047_03",
    "toast",
    "word",
    0,
    "toast"
  ],
  [
    "t047_04",
    "waffles",
    "word",
    0,
    "waffles"
  ],
  [
    "t047_05",
    "syrup",
    "word",
    0,
    "syrup"
  ],
  [
    "t047_06",
    "pancakes",
    "word",
    0,
    "pancakes"
  ],
  [
    "t047_07",
    "bacon",
    "word",
    0,
    "bacon"
  ],
  [
    "t047_08",
    "grilled cheese",
    "word",
    0,
    "grilled cheese"
  ],
  [
    "t047_09",
    "chef's salad",
    "word",
    0,
    "chef's salad"
  ],
  [
    "t047_010",
    "soup of the day",
    "word",
    0,
    "soup of the day"
  ],
  [
    "t047_011",
    "mashed potatoes",
    "word",
    0,
    "mashed potatoes"
  ],
  [
    "t047_012",
    "roast chicken",
    "word",
    0,
    "roast chicken"
  ],
  [
    "t047_013",
    "steak",
    "word",
    0,
    "steak"
  ],
  [
    "t047_014",
    "baked potato",
    "word",
    0,
    "baked potato"
  ],
  [
    "t047_015",
    "pasta",
    "word",
    0,
    "pasta"
  ],
  [
    "t047_016",
    "garlic bread",
    "word",
    0,
    "garlic bread"
  ],
  [
    "t047_017",
    "fried fish",
    "word",
    0,
    "fried fish"
  ],
  [
    "t047_018",
    "rice pilaf",
    "word",
    0,
    "rice pilaf"
  ],
  [
    "t047_019",
    "cake",
    "word",
    0,
    "cake"
  ],
  [
    "t047_020",
    "pudding",
    "word",
    0,
    "pudding"
  ],
  [
    "t047_021",
    "pie",
    "word",
    0,
    "pie"
  ],
  [
    "t047_022",
    "coffee",
    "word",
    0,
    "coffee"
  ],
  [
    "t047_023",
    "decaf coffee",
    "word",
    0,
    "decaf coffee"
  ],
  [
    "t047_024",
    "tea",
    "word",
    0,
    "tea"
  ],
  [
    "t048_01",
    "hostess",
    "word",
    0,
    "hostess"
  ],
  [
    "t048_02",
    "dining room",
    "word",
    0,
    "dining room"
  ],
  [
    "t048_03",
    "menu",
    "word",
    0,
    "menu"
  ],
  [
    "t048_05",
    "patron/diner",
    "word",
    0,
    "patron/diner"
  ],
  [
    "t048_0A",
    "set the table",
    "action",
    0,
    "set the table"
  ],
  [
    "t048_0B",
    "seat the customer",
    "action",
    0,
    "seat the customer"
  ],
  [
    "t048_0C",
    "pour the water",
    "action",
    0,
    "pour the water"
  ],
  [
    "t048_0D",
    "order from the menu",
    "action",
    0,
    "order from the menu"
  ],
  [
    "t048_0E",
    "take the order",
    "action",
    0,
    "take the order"
  ],
  [
    "t048_0G",
    "clear the table",
    "action",
    0,
    "clear the table"
  ],
  [
    "t048_0H",
    "carry the tray",
    "action",
    0,
    "carry the tray"
  ],
  [
    "t048_0J",
    "leave a tip",
    "action",
    0,
    "leave a tip"
  ],
  [
    "t048_0L",
    "pay the check",
    "action",
    0,
    "pay the check"
  ],
  [
    "t048_16",
    "server/waitress",
    "word",
    1,
    "server/waitress"
  ],
  [
    "t048_17",
    "dessert tray",
    "word",
    1,
    "dessert tray"
  ],
  [
    "t048_18",
    "bread basket",
    "word",
    1,
    "bread basket"
  ],
  [
    "t048_19",
    "busperson",
    "word",
    1,
    "busperson"
  ],
  [
    "t048_110",
    "kitchen",
    "word",
    1,
    "kitchen"
  ],
  [
    "t048_111",
    "chef",
    "word",
    1,
    "chef"
  ],
  [
    "t048_112",
    "dishroom",
    "word",
    1,
    "dishroom"
  ],
  [
    "t048_113",
    "dishwasher",
    "word",
    1,
    "dishwasher"
  ],
  [
    "t048_114",
    "place setting",
    "word",
    1,
    "place setting"
  ],
  [
    "t048_115",
    "dinner plate",
    "word",
    1,
    "dinner plate"
  ],
  [
    "t048_116",
    "bread-and-butter plate",
    "word",
    1,
    "bread-and-butter plate"
  ],
  [
    "t048_117",
    "salad plate",
    "word",
    1,
    "salad plate"
  ],
  [
    "t048_118",
    "soup bowl",
    "word",
    1,
    "soup bowl"
  ],
  [
    "t048_119",
    "water glass",
    "word",
    1,
    "water glass"
  ],
  [
    "t048_120",
    "wine glass",
    "word",
    1,
    "wine glass"
  ],
  [
    "t048_121",
    "cup",
    "word",
    1,
    "cup"
  ],
  [
    "t048_122",
    "saucer",
    "word",
    1,
    "saucer"
  ],
  [
    "t048_123",
    "napkin",
    "word",
    1,
    "napkin"
  ],
  [
    "t048_124",
    "salad fork",
    "word",
    1,
    "salad fork"
  ],
  [
    "t048_125",
    "dinner fork",
    "word",
    1,
    "dinner fork"
  ],
  [
    "t048_126",
    "steak knife",
    "word",
    1,
    "steak knife"
  ],
  [
    "t048_127",
    "knife",
    "word",
    1,
    "knife"
  ],
  [
    "t048_128",
    "teaspoon",
    "word",
    1,
    "teaspoon"
  ],
  [
    "t048_129",
    "soupspoon",
    "word",
    1,
    "soupspoon"
  ],
  [
    "t048_04",
    "server/waiter",
    "word",
    0,
    "server/waiter"
  ],
  [
    "t048_0F",
    "serve the meal",
    "action",
    0,
    "serve the meal"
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
            {"t046":fastfood,"t047":coffee_shop,"t048":restaurant}[id.split("_")[0]](a,k);a.save(p)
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
