"""Ten original basic fruit and vegetable illustrations."""
import json,hashlib,math
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST,shade,INK,WHITE,BLUE,TEAL,RED,GOLD,GRAY,PALE,LIGHT,WOOD,BROWN
from render_household_objects import rect,line,circle,poly,arc
from render_time_calendar_money_shopping import GREEN,ORANGE,PINK,PURPLE
ROWS=[
("t037_017","strawberries","strawberry"),
("t037_027","raisins","raisin"),
("t038_01","lettuce","lettuce"),
("t038_02","cabbage","cabbage"),
("t038_03","carrots","carrot"),
("t038_04","zucchini","zucchini"),
("t038_05","radishes","radish"),
("t038_06","beets","beet"),
("t038_07","sweet peppers","sweet"),
("t038_08","chili peppers","chili")]
def leafy(a,x,y,s,col=GREEN):
    for d in [-1,0,1]:
        pts=[(x,y),(x+(d*17-9)*s,y-25*s),(x+(d*29-9)*s,y-57*s),(x+d*38*s,y-71*s),(x+(d*29+9)*s,y-53*s),(x+(d*17+9)*s,y-20*s)]
        poly(a,pts,col,TEAL)
        line(a,x,y,x+d*38*s,y-65*s,shade(col,.7),2)
def strawberry(a,x,y,s):
    pts=[(0,54),(-24,35),(-41,5),(-40,-22),(-25,-36),(0,-31),(25,-36),(40,-22),(41,5),(24,35)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],"#db4149","#8c2d36")
    for i in range(17):
        u=-31+(i*19)%62;v=-23+(i*23)%64
        if abs(u)<36-abs(v)*.38:a.ellipse(x+u*s,y+v*s,1.7*s,3*s,GOLD)
    poly(a,[(x-29*s,y-35*s),(x-9*s,y-32*s),(x,y-49*s),(x+11*s,y-33*s),(x+29*s,y-36*s),(x+13*s,y-20*s),(x,y-28*s),(x-12*s,y-20*s)],GREEN,TEAL)
def carrot(a,x,y,s):
    leafy(a,x,y-45*s,.7*s,GREEN)
    poly(a,[(x-25*s,y-45*s),(x+25*s,y-45*s),(x+21*s,y+5*s),(x+8*s,y+70*s),(x,y+91*s),(x-14*s,y+58*s),(x-22*s,y+5*s)],ORANGE,BROWN)
    for i in range(5):
        yy=y-27*s+i*19*s;line(a,x-19*s+i*2*s,yy,x-6*s,yy+3*s,"#b56936",2)
def zucchini(a,x,y,s):
    a.ellipse(x,y,32*s,88*s,"#426a36",TEAL,2)
    a.ellipse(x-11*s,y-5*s,12*s,74*s,"#659657")
    rect(a,x-10*s,y-99*s,20*s,23*s,"#527940",TEAL,3)
    for i in range(9):line(a,x-20*s,y-63*s+i*15*s,x-18*s,y-60*s+i*15*s,"#aec383",2)
def root(a,x,y,s,beet):
    c="#833456" if beet else "#d64d72"
    leafy(a,x,y-32*s,.8*s,"#689657")
    a.ellipse(x,y+3*s,35*s,39*s,c,INK,1.7)
    a.ellipse(x-11*s,y-6*s,11*s,20*s,shade(c,1.45))
    poly(a,[(x-13*s,y+34*s),(x+13*s,y+34*s),(x+2*s,y+65*s)],c,INK)
    if not beet:a.ellipse(x,y+31*s,22*s,9*s,"#f2d7d4")
    else:
        for i in range(4):line(a,x-20*s,y+5*s+i*7*s,x-10*s,y+7*s+i*7*s,"#54283c",1.2)
def pepper(a,x,y,s,c):
    for u in [-21,0,21]:
        a.ellipse(x+u*s,y,27*s,55*s,c,shade(c,.65),1.5)
    a.ellipse(x-25*s,y-12*s,10*s,28*s,shade(c,1.32))
    line(a,x,y-47*s,x+8*s,y-69*s,GREEN,8*s)
def chili(a,x,y,s,c):
    poly(a,[(x-22*s,y-50*s),(x+8*s,y-46*s),(x+25*s,y-23*s),(x+32*s,y+17*s),(x+19*s,y+46*s),(x-9*s,y+62*s),(x+2*s,y+35*s),(x+3*s,y+7*s),(x-13*s,y-18*s)],c,shade(c,.65))
    arc(a,x-1*s,y-6*s,13*s,33*s,-90,74,shade(c,1.4),2)
    line(a,x-9*s,y-46*s,x-20*s,y-66*s,GREEN,6*s)
def draw(a,k):
    a.panel()
    if k=="strawberry":
        strawberry(a,99,135,1.05);strawberry(a,212,151,1.03);strawberry(a,160,211,.85)
    elif k=="raisin":
        for i in range(16):
            x=77+(i*47)%167;y=90+(i*29)%139;s=.9+(i%3)*.13
            a.ellipse(x,y,19*s,14*s,"#61445d","#443344",1.4)
            a.line([(x-9*s,y-6*s),(x-3*s,y-1*s),(x-5*s,y+6*s)],"#997b93",1.4)
    elif k=="lettuce":
        for i in range(10):
            t=i*math.pi/5;x=160+54*math.cos(t);y=161+49*math.sin(t)
            a.ellipse(x,y,39,48,["#72a94c","#93bd65","#b2d784"][i%3],TEAL,1.4)
            line(a,160,162,x,y,"#d7e8b1",2)
        a.ellipse(160,154,43,53,"#bedc8b",TEAL,1.5)
        for d in [-1,0,1]:line(a,160,198,160+d*26,114,"#e1edc4",2)
    elif k=="cabbage":
        circle(a,160,161,91,"#a1bd75",TEAL)
        for i in range(5):
            a.ellipse(160,161,85-i*10,69-i*7,None,"#668c58",1.7)
        for d in [-1,1]:
            arc(a,160+d*23,166,50,77,90 if d==-1 else -90,270 if d==-1 else 90,"#d5e7ad",4)
        a.ellipse(160,160,30,43,"#c0d78b",TEAL,1)
    elif k=="carrot":carrot(a,105,161,.84);carrot(a,211,160,.9)
    elif k=="zucchini":zucchini(a,106,150,.88);zucchini(a,202,163,1.0)
    elif k=="radish":root(a,101,159,.92,False);root(a,210,166,.9,False)
    elif k=="beet":root(a,108,160,1.02,True);root(a,214,172,.78,True)
    elif k=="sweet":pepper(a,99,143,.92,RED);pepper(a,219,156,.92,GOLD);pepper(a,159,211,.72,"#6d9f45")
    elif k=="chili":chili(a,95,145,1.05,RED);chili(a,169,167,1.15,"#c7443b");chili(a,236,145,1.05,"#699f47")
    else:raise ValueError(k)
def main():
    m=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"] for e in m["entries"]};hashes={e["sha256"] for e in m["entries"]}
    new=[]
    for id,word,k in ROWS:
        assert id not in ids
        p=FOLDER/(id+".png");assert not p.exists()
        a=Art();draw(a,k);a.save(p)
        data=p.read_bytes();h=hashlib.sha256(data).hexdigest()
        assert h not in hashes,id
        hashes.add(h)
        with Image.open(p) as im:
            im.load();assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":identity(id,word,"word",0),"file":p.name,"sha256":h,"bytes":len(data),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted programmatically drawn basic educational 2D illustration"})
    assert len(new)==10
    m["entries"].extend(new)
    MANIFEST.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated 10 unique PNGs; {len(m['entries'])} total.")
if __name__=="__main__":main()
