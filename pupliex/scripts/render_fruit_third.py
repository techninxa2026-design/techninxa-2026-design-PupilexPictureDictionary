"""Ten individually composed original 2D fruit illustrations."""
import hashlib,json,math
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST,shade,INK,WHITE,BLUE,TEAL,RED,GOLD,GRAY,PALE,LIGHT,WOOD,BROWN
from render_household_objects import rect,line,circle,poly,arc
from render_time_calendar_money_shopping import GREEN,ORANGE,PINK,PURPLE
from render_rodents_fruit import leaf
ROWS=[
("t037_021","mangoes","mango"),
("t037_022","coconuts","coconut"),
("t037_023","nuts","nuts"),
("t037_024","watermelons","watermelon"),
("t037_025","dates","dates"),
("t037_026","prunes","prunes"),
("t037_028","not ripe","unripe"),
("t037_029","ripe","ripe"),
("t037_030","rotten","rotten"),
("t037_08","plums","plum")]
def mango(a,x,y,s):
    pts=[(-43,-45),(-22,-64),(10,-61),(38,-43),(56,-8),(49,28),(28,53),(-4,68),(-33,53),(-54,28),(-56,-6)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],"#e9a73d",BROWN)
    a.ellipse(x-18*s,y-15*s,30*s,40*s,"#f1c65d")
    a.ellipse(x+17*s,y+13*s,24*s,30*s,"#db7d42")
    line(a,x,y-60*s,x+3*s,y-76*s,BROWN,4*s)
    leaf(a,x+3*s,y-70*s,.8*s)
def coconut(a,x,y,r,cut=False):
    circle(a,x,y,r,"#966240",BROWN)
    if cut:
        circle(a,x,y,r-10,"#f7eee1",BROWN)
        circle(a,x,y,r-23,WHITE,"#dad0c0")
        a.ellipse(x-12,y-17,15,7,LIGHT)
    else:
        for i in range(36):
            xx=x-r+7+(i*31)%(2*r-14)
            yy=y-r+7+(i*17)%(2*r-14)
            if math.hypot(xx-x,yy-y)<r-12:
                line(a,xx,yy,xx+7,yy+12,"#72472f",1.6)
        for xx,yy in [(x-13,y-r*.43),(x+7,y-r*.36),(x-4,y-r*.13)]:
            circle(a,xx,yy,4,"#51372e",BROWN)
def nut(a,x,y,s,kind):
    if kind=="almond":
        pts=[(0,-35),(-17,-15),(-22,5),(-16,24),(0,34),(16,24),(22,5),(17,-15)]
        poly(a,[(x+u*s,y+v*s) for u,v in pts],"#bd895c",BROWN)
        for j in [-9,0,9]:arc(a,x+j*s,y,9*s,26*s,-85,85,"#98623c",1.4)
    elif kind=="walnut":
        a.ellipse(x,y,31*s,29*s,"#d2ac75",BROWN,2)
        for j in range(5):
            u=x-19*s+j*9*s
            a.line([(u,y-20*s),(u+5*s,y-8*s),(u-3*s,y+4*s),(u+5*s,y+19*s)],BROWN,1.7)
    else:
        a.ellipse(x,y,30*s,15*s,"#e7cf98",BROWN,1.7)
        a.ellipse(x-5*s,y-2*s,19*s,9*s,"#c49d66")
        line(a,x-16*s,y+2*s,x+17*s,y-5*s,BROWN,2)
def date(a,x,y,s,prune=False):
    c="#55405d" if prune else "#9c5738"
    a.ellipse(x,y,(35 if prune else 24)*s,(40 if prune else 45)*s,c,INK,1.7)
    for i in range(5):
        u=x-13*s+i*6*s
        a.line([(u,y-26*s),(u+7*s,y-10*s),(u-3*s,y+8*s),(u+5*s,y+24*s)],shade(c,1.32),1.4)
    a.ellipse(x-9*s,y-21*s,6*s,10*s,shade(c,1.18))
def maturity(a,k):
    colors={"unripe":"#8cba59","ripe":"#dc4540","rotten":"#986746"}
    c=colors[k]
    a.ellipse(132,157,77,65,c,BROWN,2)
    a.ellipse(186,157,57,65,c,BROWN,2)
    a.ellipse(160,169,72,54,c)
    a.ellipse(110,130,22,10,shade(c,1.35))
    line(a,160,99,164,70,BROWN,6)
    if k=="rotten":
        for x,y,r in [(112,163,21),(151,196,15),(200,141,25),(184,187,10),(135,119,11)]:
            circle(a,x,y,r,"#624b39",BROWN)
            a.ellipse(x-3,y-2,r*.7,r*.6,"#b6a18a")
        for i in range(6):
            x=114+(i*21)%83;y=150+(i*17)%43
            a.ellipse(x,y,4,4,"#71865d")
        poly(a,[(155,95),(137,77),(139,65),(157,75),(169,93)],BROWN,BROWN)
    else:leaf(a,164,80,1.05)
    if k=="unripe":
        a.ellipse(160,240,28,12,LIGHT,GRAY,1)
        a.text("NOT RIPE",160,240,12,INK)
    elif k=="ripe":
        a.ellipse(160,240,28,12,LIGHT,GRAY,1)
        a.text("RIPE",160,240,12,INK)
def draw(a,k):
    a.panel()
    if k=="mango":
        mango(a,103,146,.94);mango(a,208,175,.86)
    elif k=="coconut":
        coconut(a,108,134,62);coconut(a,207,198,59,True)
    elif k=="nuts":
        for x,y,s,t in [(85,110,.83,"almond"),(150,110,1,"walnut"),(227,110,.83,"almond"),(108,197,.9,"walnut"),(183,191,.92,"almond"),(233,212,.7,"pistachio"),(71,221,.62,"pistachio")]:nut(a,x,y,s,t)
    elif k=="watermelon":
        a.ellipse(139,134,91,66,"#68984c",TEAL,2)
        for i in range(7):
            u=60+i*25
            a.line([(u,83),(u+8,111),(u-6,137),(u+8,159),(u,177)],"#365f3a",6)
        poly(a,[(107,181),(269,181),(249,223),(212,250),(171,255),(131,230)],"#60964d",TEAL)
        poly(a,[(116,181),(260,181),(242,219),(212,242),(172,247),(139,224)],"#d8e59a",TEAL)
        poly(a,[(124,181),(252,181),(235,214),(210,235),(173,240),(145,220)],"#eb7770",RED)
        for x,y in [(147,194),(172,207),(198,196),(223,207),(187,229),(231,190)]:a.ellipse(x,y,2.7,6,INK)
    elif k in ("dates","prunes"):
        for x,y,s in [(82,126,.79),(154,107,.89),(229,135,.86),(112,210,.9),(199,211,1.01)]:
            date(a,x,y,s,k=="prunes")
        if k=="dates":
            line(a,146,68,166,54,BROWN,3);leaf(a,164,55,.65)
    elif k in ("unripe","ripe","rotten"):
        maturity(a,k)
    elif k=="plum":
        for x,y,s in [(104,137,1),(205,160,.9),(157,216,.74)]:
            a.ellipse(x,y,44*s,49*s,"#645087","#483760",2)
            a.ellipse(x-13*s,y-17*s,14*s,12*s,"#a193be")
            arc(a,x+8*s,y,15*s,36*s,-90,90,"#483760",1.5)
            line(a,x,y-47*s,x+3*s,y-62*s,BROWN,4)
            leaf(a,x+3*s,y-56*s,.5*s)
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
