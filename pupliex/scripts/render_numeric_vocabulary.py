"""One-shot original educational raster batch: color, spatial and numeric concepts.

No source dictionary or book images are required. Identity hashes use the
previously verified vocabulary IDs, standard vocabulary and fixed phrase digests.
Each image is a real 320x320 PNG, not a placeholder or a runtime icon.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import hashlib
import json
import math

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "assets/generated_words/bundled"
MANIFEST = FOLDER / "manifest.json"
S = 2
BG, INK, WHITE, BLUE, TEAL, RED, GOLD, GRAY = (
    "#fff9ee", "#26384a", "#ffffff", "#2166a2", "#2d816c",
    "#d7473f", "#f5c84c", "#8fa1ad"
)
PALE, LIGHT, WOOD, BROWN = "#f1e1c4", "#e8f4fc", "#dba367", "#915a36"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

def shade(hexcolor, factor):
    rgb = [int(hexcolor[i:i+2], 16) for i in (1,3,5)]
    return "#" + "".join(f"{max(0,min(255,round(v*factor if factor<=1 else v+(255-v)*(factor-1)))):02x}" for v in rgb)

class Art:
    def __init__(self):
        self.img = Image.new("RGB", (320*S,320*S), BG)
        self.d = ImageDraw.Draw(self.img)
    def box(self,x,y,w,h,r,fill,edge=None,stroke=2):
        self.d.rounded_rectangle(tuple(round(v*S) for v in (x,y,x+w,y+h)), radius=round(r*S), fill=fill, outline=edge, width=max(1,round(stroke*S)))
    def ellipse(self,x,y,rx,ry,fill,edge=None,stroke=2):
        self.d.ellipse(tuple(round(v*S) for v in (x-rx,y-ry,x+rx,y+ry)), fill=fill, outline=edge, width=max(1,round(stroke*S)))
    def line(self,points,fill=INK,width=2):
        self.d.line([(round(x*S),round(y*S)) for x,y in points],fill=fill,width=max(1,round(width*S)),joint="curve")
    def poly(self,points,fill,edge=None,width=2):
        self.d.polygon([(round(x*S),round(y*S)) for x,y in points],fill=fill)
        if edge: self.line([*points,points[0]],edge,width)
    def text(self,s,x,y,size,fill=INK,anchor="mm",max_width=245):
        font=ImageFont.truetype(FONT, max(2,round(size*S)))
        while font.getlength(s)>max_width*S:
            size-=1
            font=ImageFont.truetype(FONT, max(2,round(size*S)))
        self.d.text((round(x*S),round(y*S)),s,font=font,fill=fill,anchor=anchor)
    def shadow(self,x=160,y=272,rx=110):
        self.ellipse(x,y,rx,8,"#ede2ce")
    def panel(self):
        self.shadow()
        self.box(28,39,264,231,15,WHITE,GRAY,2)
    def arrow(self,x,y,X,Y,color=TEAL,width=4):
        self.line([(x,y),(X,Y)],color,width)
        a=math.atan2(Y-y,X-x)
        self.poly([(X,Y),(X-12*math.cos(a-.52),Y-12*math.sin(a-.52)),(X-12*math.cos(a+.52),Y-12*math.sin(a+.52))],color)
    def measure(self,x,y,X,Y,color=BLUE):
        self.arrow(x,y,X,Y,color,2.5)
        self.arrow(X,Y,x,y,color,2.5)
    def cube(self,x,y,s,color):
        z=s*.23
        self.poly([(x,y),(x+s,y),(x+s+z,y-z),(x+z,y-z)],shade(color,1.3),INK,2)
        self.poly([(x+s,y),(x+s+z,y-z),(x+s+z,y+s-z),(x+s,y+s)],shade(color,.8),INK,2)
        self.box(x,y,s,s,3,color,INK,2)
        self.line([(x+7,y+7),(x+s-8,y+7)],shade(color,1.35),2)
    def bead(self,x,y,r,color=TEAL):
        self.ellipse(x,y,r,r,color,shade(color,.72),1.2)
        self.ellipse(x-r*.25,y-r*.3,r*.28,r*.2,shade(color,1.55))
    def focus(self,x,y,s,color=TEAL):
        for dx,dy,sgnX,sgnY in [(-9,-9,1,1),(s+9,-9,-1,1),(-9,s+9,1,-1),(s+9,s+9,-1,-1)]:
            xx,yy=x+dx,y+dy
            self.line([(xx+sgnX*13,yy),(xx,yy),(xx,yy+sgnY*13)],color,3)
    def save(self,path):
        self.img.resize((320,320),Image.Resampling.LANCZOS).save(path,"PNG",optimize=True)

HUES = ["#2479cc","#17396c","#82cbf5","#30bfb7","#9aa2aa","#f28c28","#8454b5","#3b9a4d","#d8c5a2","#ef8bb2","#8a5433","#f5d23e","#d83b3f","#ffffff","#1f232a"]
COLOR_WORDS = ["blue","dark blue","light blue","turquoise","gray","orange","purple","green","beige","pink","brown","yellow","red","white","black"]
PHRASE_HASHES = [
"db78ca98dc24c655a1399dc534c4a4cf1e300bf9563f0b4e01c41c7e8e153fcf",
"ffef24df45b7c91dd6f534c49ab9198f405b53751cd1e804e675abc183a97c98",
"9414785cc11a5fac07792a3c8354d6dd1a9f4421c07a7b23d4ee8b36e2db9749",
"3407ff945de40154d1938f551282efb313d6d73e445e9645dc82a8efab824ee7",
"c93b8c2023b4dc46f93c4d51831e47164173dbeb658bca454384717c3b4fcfb0",
"0f2742e5c7fcc0907b98ee1398a1ee0ea56df837cd427b8a570a7e2c1bfca86c",
"22a999898d137502dc9059187375cf8753623bd8619eba9942337b883c7b0e35",
"e8c1e5611b1f9fba92e2d58cd85da4943e4d41312bba3134b5344308620dcdc0",
"34c703b277104b1b337c4362f1a1641006ee4b84b0c5e06c906207e5c58d3241",
"cff5d089a46f87f244ee2f47be085dc85ecb0bcb0a89ae8d7a789a90e9deb94e",
]

def color_art(a,i):
    c=HUES[i]
    a.shadow()
    a.box(42,45,236,226,16,shade(c,1.8),GRAY,2)
    a.box(58,60,204,132,10,c,shade(c,.65),2)
    a.ellipse(96,228,26,25,shade(c,.75),GRAY,1)
    a.ellipse(96,225,23,22,c)
    a.ellipse(89,216,8,5,shade(c,1.35))
    a.box(142,203,92,47,7,c,shade(c,.7),2)
    a.box(148,207,80,7,3,shade(c,1.3))
    a.line([(150,241),(226,241)],shade(c,.72),2)

def spatial(a,i):
    h=HUES
    a.panel()
    a.box(31,224,258,42,5,PALE)
    if i in (0,1):
        a.cube(43,143,81,h[12]); a.cube(169,143,81,h[11])
        x=43 if i==0 else 169
        a.focus(x,143,81);a.arrow(x+39,81,x+39,122)
    elif i in (2,3):
        a.cube(155,88,92,h[3]);a.cube(81,142,108,h[4])
        if i==2: a.arrow(253,58,219,79)
        else: a.arrow(56,99,107,129);a.focus(81,142,108)
    elif i==4:
        a.poly([(59,142),(221,142),(261,100),(99,100)],shade(h[8],.7),INK)
        a.poly([(59,142),(99,100),(99,210),(59,246)],shade(h[8],.8),INK)
        a.cube(122,87,74,h[1])
        a.poly([(59,142),(221,142),(221,246),(59,246)],h[8],INK)
        a.poly([(221,142),(261,100),(261,206),(221,246)],shade(h[8],.8),INK)
        a.arrow(162,48,162,69)
    elif i in (5,6):
        a.cube(122,78,73,h[7]);a.cube(122,188,73,h[5])
        y=78 if i==5 else 188
        a.focus(122,y,73);a.arrow(75,185 if i==5 else 100,75,y+35)
    elif i in (7,8):
        a.cube(122,167,85,h[14]);a.cube(122,82,85,h[13])
        y=82 if i==7 else 167
        a.arrow(52,y+40,105,y+40);a.line([(99,y-3),(99,y+85)],TEAL,3)
    else:
        a.cube(35,161,61,h[6]);a.cube(125,161,61,h[9]);a.cube(215,161,61,h[10])
        a.focus(125,161,61);a.arrow(155,88,155,139)

CARDINALS = list(enumerate(["zero","one","two","three","four","five","six","seven","eight","nine","ten","eleven","twelve","thirteen","fourteen","fifteen","sixteen","seventeen","eighteen","nineteen","twenty","twenty-one","twenty-two"]))
CARDINALS += [(30,"thirty"),(40,"forty"),(50,"fifty"),(60,"sixty"),(70,"seventy"),(80,"eighty"),(90,"ninety"),(100,"one hundred"),(101,"one hundred one"),(1000,"one thousand"),(1001,"one thousand one"),(10000,"ten thousand"),(100000,"one hundred thousand"),(1000000,"one million"),(1000000000,"one billion")]
ORDINALS=["first","second","third","fourth","fifth","sixth","seventh","eighth","ninth","tenth","eleventh","twelfth","thirteenth","fourteenth","fifteenth","sixteenth","seventeenth","eighteenth","nineteenth","twentieth"]

def cardinal(a,n):
    a.panel()
    a.text(f"{n:,}",160,91,57,BLUE)
    if n==0:
        a.ellipse(160,215,76,28,PALE,GRAY)
        a.ellipse(160,211,69,22,WHITE)
        a.ellipse(160,211,56,15,LIGHT)
    elif n<=22:
        cols=min(6,n) if n>5 else n
        nr=math.ceil(n/cols)
        r=min(17,105/cols,49/nr)
        for i in range(n):
            j=i//cols; count=min(cols,n-j*cols)
            x=160+(i%cols-(count-1)/2)*(2*r+9)
            y=195+(j-(nr-1)/2)*(2*r+5)
            a.bead(x,y,r,GOLD if j%2 else TEAL)
    elif n<=101:
        tens=n//10
        for i in range(tens):
            x=40+i%5*48;y=145+i//5*48
            a.box(x,y,44,43,4,LIGHT,GRAY,1)
            for j in range(10): a.bead(x+7+(j%2)*20,y+5+j//2*8,3.2)
        if n%10: a.bead(160,255,5,GOLD)
    else:
        digits=str(n); cw=min(33,245/len(digits));x=(320-cw*len(digits))/2
        for i,d in enumerate(digits):
            is_one=d=="1"
            a.box(x+i*cw,165,cw-2,58,4,TEAL if is_one else LIGHT,TEAL if is_one else GRAY,1.5)
            a.text(d,x+i*cw+(cw-2)/2,194,min(24,cw*.7),WHITE if is_one else INK,max_width=cw-3)
        a.line([(42,246),(278,246)],GRAY,2)

def ordinal(a,n,suffix):
    a.panel();a.text(f"{n}{suffix}",160,91,54,BLUE)
    count=math.ceil(n/5)*5
    for i in range(count):
        x=51+i%5*54;y=145+i//5*29
        on=i+1==n
        a.box(x-19,y-12,38,26,6,GOLD if on else LIGHT,RED if on else GRAY,2.5 if on else 1)
        a.text(str(i+1),x,y+1,15,INK)
        if on:a.poly([(x-5,y-19),(x+5,y-19),(x,y-12)],RED)

def fraction(a,n,d):
    a.panel();a.text("1" if d==1 else f"{n}/{d}",160,88,54,BLUE)
    x,y,r=160,194,68
    if d==1:
        a.ellipse(x,y,r,r,GOLD,BROWN,2)
    else:
        for i in range(d):
            a0=-math.pi/2+i*2*math.pi/d;a1=a0+2*math.pi/d
            pts=[(x,y)]+[(x+r*math.cos(a0+(a1-a0)*j/64),y+r*math.sin(a0+(a1-a0)*j/64)) for j in range(65)]
            a.poly(pts,GOLD if i<n else LIGHT,BROWN if i<n else GRAY,2)
    for j in range(d if d>1 else 8):
        if j>=n and d>1: break
        ang=-math.pi/2+(j+.5)*2*math.pi/(d if d>1 else 8)
        a.ellipse(x+r*.64*math.cos(ang),y+r*.64*math.sin(ang),5,5,RED,BROWN,1)

def percent(a,n):
    a.panel();a.text(f"{n}%",160,82,51,BLUE)
    for i in range(100):
        x=65+i%10*19;y=119+i//10*14
        a.box(x,y,16,11,2,TEAL if i<n else LIGHT,shade(TEAL,.8) if i<n else GRAY,.8)

def ruler(a,n,mark,label,caption):
    a.panel();a.text(caption,160,79,30,BLUE)
    a.box(40,139,240,61,5,GOLD,BROWN,2)
    for i in range(n+1):
        xx=49+222*i/n
        a.line([(xx,142),(xx,142+(33 if i%2==0 else 19))],BROWN,1.5)
    a.measure(49,123,49+222*mark/n,123)
    a.text(label,160,231,27,BLUE)

def dimensional(a,kind):
    a.panel()
    if kind=="depth":
        a.poly([(69,120),(224,120),(263,84),(108,84)],shade(WOOD,.62),BROWN)
        a.poly([(69,120),(108,84),(108,212),(69,248)],shade(WOOD,.85),BROWN)
        a.poly([(69,120),(224,120),(224,248),(69,248)],WOOD,BROWN)
        a.poly([(224,120),(263,84),(263,212),(224,248)],shade(WOOD,.8),BROWN)
        # Section view: a dashed indicator runs from the rim to the interior base.
        a.box(113,128,71,108,4,PALE,BROWN,1)
        a.measure(149,116,149,230)
    else:
        a.cube(82,110,125,WOOD)
        if kind=="height":
            a.measure(51,110,51,235);a.line([(57,110),(77,110)],BLUE);a.line([(57,235),(77,235)],BLUE)
        elif kind=="length":
            a.measure(82,253,207,253);a.line([(82,237),(82,248)],BLUE);a.line([(207,237),(207,248)],BLUE)
        else:
            a.measure(218,246,248,216);a.line([(208,235),(218,246)],BLUE);a.line([(236,205),(248,216)],BLUE)

def mile(a):
    a.panel();a.box(32,43,256,223,11,LIGHT)
    a.poly([(34,228),(78,145),(170,160),(237,83),(290,98),(290,267),(34,267)],shade(TEAL,1.62),TEAL)
    p=[(49,244),(93,173),(165,193),(235,105),(270,106)]
    a.line(p,GRAY,22);a.line(p,WHITE,2)
    for x,y in (p[0],p[-1]):a.ellipse(x,y,10,10,RED,INK,1.5)
    a.box(53,55,115,40,6,WHITE,GRAY,1)
    a.text("1 mi",110,75,26,BLUE)

def feet(a):
    a.panel();a.text("3 ft",160,79,36,BLUE)
    for i in range(3):
        x=42+i*78
        a.box(x,127,75,83,4,GOLD,BROWN,2)
        for j in range(13):a.line([(x+4+j*5.5,130),(x+4+j*5.5,130+(24 if j%3==0 else 14))],BROWN,1)
        a.text("1 ft",x+37,185,20,INK)
    a.measure(43,234,274,234)

def identity(id,word,kind,page):
    return hashlib.sha256(json.dumps([id,word,kind,id.split("_")[0],page],ensure_ascii=False,separators=(",",":")).encode()).hexdigest()

def plan():
    rows=[]
    def add(id,word,page,renderer):
        rows.append((id,identity(id,word,"word",page),renderer))
    for i,word in enumerate(COLOR_WORDS):
        add(f"t009_0{i+1}",word,0,lambda a,i=i:color_art(a,i))
    for i,digest in enumerate(PHRASE_HASHES):
        rows.append((f"t010_0{i+1}",digest,lambda a,i=i:spatial(a,i)))
    for n,word in CARDINALS:
        add(f"t011_0{n}",word,0,lambda a,n=n:cardinal(a,n))
    for i,word in enumerate(ORDINALS):
        n=i+1;suffix={1:"st",2:"nd",3:"rd"}.get(n,"th")
        add(f"t011_0{n}{suffix}",word,0,lambda a,n=n,suffix=suffix:ordinal(a,n,suffix))
    for id,word,n,d in [
        ("t011_11_add1","1/8 one-eighth",1,8),("t011_12_add1","1/4 one-fourth",1,4),
        ("t011_13","1/3 one-third",1,3),("t011_14","1/2 one-half",1,2),
        ("t011_15","3/4 three-fourths",3,4),("t011_16","1 whole",1,1)]:
        add(id,word,1,lambda a,n=n,d=d:fraction(a,n,d))
    for id,word,n in [("t011_17","10% ten percent",10),("t011_18","20% twenty percent",20),
        ("t011_19","50% fifty percent",50),("t011_110","80% eighty percent",80),
        ("t011_111","100% one hundred percent",100)]:
        add(id,word,1,lambda a,n=n:percent(a,n))
    add("t011_11","foot",1,lambda a:ruler(a,12,12,"12 in","1 ft"))
    add("t011_12","mile",1,mile)
    add("t011_112","centimeter [cm]",1,lambda a:ruler(a,10,10,"10 mm","1 cm"))
    add("t011_113","feet",1,feet)
    add("t011_113_add1","inch [in.]",1,lambda a:ruler(a,8,8,"8 equal parts","1 in"))
    for id,word in [("t011_114","height"),("t011_115","depth"),("t011_116","length"),("t011_117","width")]:
        add(id,word,1,lambda a,word=word:dimensional(a,word))
    assert len(rows)==103 and len({r[0] for r in rows})==103
    return rows

def main():
    manifest=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"]:e for e in manifest["entries"]}
    hashes={e["sha256"] for e in manifest["entries"]}
    new=[]
    for id,digest,draw in plan():
        if id in ids:
            assert ids[id]["identitySha256"]==digest
            continue
        path=FOLDER/(id+".png")
        assert not path.exists(), f"Untracked asset already exists: {path.name}"
        a=Art();draw(a);a.save(path)
        data=path.read_bytes();sha=hashlib.sha256(data).hexdigest()
        assert sha not in hashes, f"Duplicate raster: {id}"
        hashes.add(sha)
        with Image.open(path) as img:
            img.load()
            assert img.size==(320,320) and len(img.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":digest,"file":path.name,
            "sha256":sha,"bytes":len(data),"width":320,"height":320,"reviewStatus":"pending",
            "origin":"Original AI-assisted educational 2D raster illustration; color, spatial or mathematical diagram"})
    manifest["entries"].extend(new)
    MANIFEST.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated {len(new)} new original images; total {len(manifest['entries'])}.")
if __name__=="__main__":
    main()
