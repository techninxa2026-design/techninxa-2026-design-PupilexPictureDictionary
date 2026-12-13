"""Ten original basic 2D fruit illustrations."""
import json,hashlib,math
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST,shade,INK,WHITE,BLUE,TEAL,RED,GOLD,GRAY,PALE,LIGHT,WOOD,BROWN
from render_household_objects import rect,line,circle,poly,arc,DARK
from render_time_calendar_money_shopping import GREEN,ORANGE,PINK,PURPLE
from render_rodents_fruit import leaf
ROWS=[
("t037_010","oranges","orange"),
("t037_011","lemons","lemon"),
("t037_012","limes","lime"),
("t037_013","tangerines","tangerine"),
("t037_014","avocadoes","avocado"),
("t037_015","cantaloupes","cantaloupe"),
("t037_016","cherries","cherry"),
("t037_018","raspberries","raspberry"),
("t037_019","blueberries","blueberry"),
("t037_020","papayas","papaya")]
def citrus(a,x,y,r,c,inside=None):
    circle(a,x,y,r,c,shade(c,.7))
    if inside:
        circle(a,x,y,r-7,PALE,shade(c,.8))
        circle(a,x,y,r-13,inside,shade(c,.8))
        for i in range(10):
            t=math.pi*2*i/10
            line(a,x,y,x+(r-14)*math.cos(t),y+(r-14)*math.sin(t),PALE,2)
        circle(a,x,y,4,PALE)
    else:
        for i in range(37):
            xx=x-r+8+(i*23)%(2*r-16);yy=y-r+8+(i*17)%(2*r-16)
            if math.hypot(xx-x,yy-y)<r-7:a.ellipse(xx,yy,1.4,1.2,shade(c,.83))
        a.ellipse(x-r*.32,y-r*.45,r*.17,r*.09,shade(c,1.3))
        leaf(a,x,y-r,.7)
def lemon(a,x,y,s,c):
    a.ellipse(x,y,66*s,43*s,c,BROWN,1.8)
    poly(a,[(x-61*s,y-10*s),(x-74*s,y),(x-61*s,y+10*s)],c,BROWN)
    poly(a,[(x+61*s,y-10*s),(x+74*s,y),(x+61*s,y+10*s)],c,BROWN)
    a.ellipse(x-22*s,y-17*s,17*s,7*s,shade(c,1.3))
def avocado(a,x,y,s,cut=False):
    pts=[(0,-69),(-23,-57),(-39,-24),(-56,18),(-49,46),(-29,63),(0,70),(29,63),(49,46),(56,18),(39,-24),(23,-57)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],"#315f37",INK)
    if cut:
        poly(a,[(x+u*s*.86,y+v*s*.86) for u,v in pts],"#bdd675",TEAL)
        a.ellipse(x,y+20*s,35*s,35*s,"#dfdf9a")
        a.ellipse(x,y+20*s,28*s,30*s,"#9b5a33",BROWN,1.8)
        a.ellipse(x-9*s,y+10*s,10*s,9*s,WOOD)
    else:
        for i in range(29):
            u=-37+(i*19)%74;v=-44+(i*27)%100
            if (u/40)**2+(v/59)**2<.9:a.ellipse(x+u*s,y+v*s,2*s,2*s,"#4a7840")
        line(a,x,y-68*s,x+4*s,y-77*s,BROWN,4)
def cherry(a,x,y,s):
    circle(a,x,y,29*s,"#bb2747","#7c233d")
    a.ellipse(x-10*s,y-9*s,7*s,12*s,"#e77a8c")
def berry(a,x,y,s,rasp):
    if rasp:
        for i in range(4):
            n=[3,4,3,2][i]
            for j in range(n):
                xx=x+(j-(n-1)/2)*18*s;yy=y+i*15*s
                circle(a,xx,yy,11*s,"#c63f67","#983052")
                a.ellipse(xx-3*s,yy-4*s,3*s,3*s,"#ef94a6")
    else:
        circle(a,x,y,22*s,"#536cb5","#354d89")
        a.ellipse(x-5*s,y-8*s,7*s,5*s,"#90a7df")
        pts=[(x+(7 if i%2==0 else 3)*s*math.cos(i*math.pi/5),y+(7 if i%2==0 else 3)*s*math.sin(i*math.pi/5)) for i in range(10)]
        poly(a,pts,"#34487c",None)
def draw(a,k):
    a.panel()
    if k=="orange":
        citrus(a,110,136,66,ORANGE);citrus(a,211,192,62,ORANGE,"#efb04e")
    elif k=="lemon":
        lemon(a,119,113,1.02,GOLD);leaf(a,123,72,.8);lemon(a,173,185,.95,GOLD);citrus(a,222,222,38,GOLD,"#fbe08c")
    elif k=="lime":
        citrus(a,110,137,57,"#83b84c");citrus(a,211,196,57,"#7da540","#b9d778")
    elif k=="tangerine":
        for x,y,r in [(104,125,48),(205,128,45),(159,202,51)]:
            a.ellipse(x,y,r,r*.82,"#ec8135","#c56831",2)
            a.ellipse(x-r*.3,y-r*.24,r*.18,r*.08,"#f5b66a")
            for j in range(17):
                xx=x-r+6+(j*21)%(2*r-12);yy=y-r+9+(j*13)%(2*r-18)
                if math.hypot(xx-x,yy-y)<r*.7:a.ellipse(xx,yy,1.1,1.1,"#ce692e")
            leaf(a,x,y-r*.82,.55)
    elif k=="avocado":
        avocado(a,105,151,1.08);avocado(a,212,179,1.04,True)
    elif k=="cantaloupe":
        circle(a,111,137,66,"#d2bc8c",BROWN)
        for j in range(12):
            t=j*math.pi/6
            a.line([(111+u*math.cos(t),137+u*math.sin(t)+4*math.sin(u*.3)) for u in range(8,63,4)],"#a38d66",1.3)
        for r in range(13,64,10):
            arc(a,111,137,r,r,0,360,"#b39a72",1.5)
        circle(a,213,196,61,"#b3bb71",BROWN)
        circle(a,213,196,53,"#f0a04d",ORANGE)
        a.ellipse(213,196,25,35,"#f4cd87",BROWN,1)
        for i in range(13):
            x=197+(i*13)%34;y=174+(i*19)%47
            a.ellipse(x,y,3,6,"#dbba73",BROWN,.7)
    elif k=="cherry":
        for x,y in [(102,188),(164,207),(226,174)]:
            a.line([(x,y-22),(x-7,124),(160,66)],TEAL,4);cherry(a,x,y,1.05)
        leaf(a,160,74,1.1)
    elif k=="raspberry":
        berry(a,103,121,1.12,True);berry(a,204,133,1.05,True);berry(a,157,195,.95,True);leaf(a,155,97,.75)
    elif k=="blueberry":
        for x,y,s in [(83,135,1),(131,115,.95),(186,124,1.1),(236,151,.91),(110,195,1.12),(166,200,1),(219,213,.9)]:
            berry(a,x,y,s,False)
        leaf(a,163,89,.85)
    elif k=="papaya":
        a.ellipse(107,148,53,94,"#c5ae49",BROWN,2)
        a.ellipse(94,146,30,76,"#e1bc46")
        line(a,109,55,111,47,BROWN,4)
        a.ellipse(214,172,59,92,"#729e50",TEAL,1.7)
        a.ellipse(214,172,52,84,"#f29c54",ORANGE,1.8)
        a.ellipse(214,177,29,53,"#f5cc85",BROWN,1)
        for j in range(24):
            x=191+(j*19)%46;y=132+(j*17)%90
            if ((x-214)/25)**2+((y-177)/49)**2<.9:circle(a,x,y,4,"#4c362b",INK)
    else:raise ValueError(k)
def main():
    m=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"] for e in m["entries"]}
    hashes={e["sha256"] for e in m["entries"]}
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
