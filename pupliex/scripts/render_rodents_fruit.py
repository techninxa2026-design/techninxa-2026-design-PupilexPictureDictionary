"""Ten original 2D illustrations for rodents and fruit."""
import hashlib,json,math
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST,shade,INK,WHITE,BLUE,TEAL,RED,GOLD,GRAY,PALE,LIGHT,WOOD,BROWN
from render_household_objects import rect,line,circle,poly,arc,DARK,LEAF
from render_time_calendar_money_shopping import GREEN,ORANGE,PINK,PURPLE
ROWS=[
("t036_126","mice",1,"mice"),
("t036_127","rat(s)",1,"rat"),
("t037_01","grapes",0,"grapes"),
("t037_02","pineapples",0,"pineapple"),
("t037_03","bananas",0,"banana"),
("t037_04","apples",0,"apple"),
("t037_05","peaches",0,"peach"),
("t037_06","pears",0,"pear"),
("t037_07","apricots",0,"apricot"),
("t037_09","grapefruit",0,"grapefruit")]

def leaf(a,x,y,s=1,side=1):
    poly(a,[(x,y),(x+side*15*s,y-24*s),(x+side*43*s,y-29*s),(x+side*32*s,y-6*s)],GREEN,TEAL)
    line(a,x,y,x+side*32*s,y-20*s,TEAL,1.5)

def rodent(a,x,y,s=1,rat=False):
    c="#827b76" if rat else "#b1b2b8"
    tail="#b9908e"
    a.line([(x-44*s,y+12*s),(x-73*s,y+26*s),(x-105*s,y+20*s),(x-116*s,y-3*s),(x-103*s,y-21*s)],tail,5*s if rat else 3*s)
    a.ellipse(x,y+4*s,54*s,32*s,c,INK,1.8)
    a.ellipse(x+43*s,y-13*s,32*s,25*s,c,INK,1.5)
    for u,v in [(28,-31),(46,-35)]:
        a.ellipse(x+u*s,y+v*s,13*s if rat else 17*s,16*s,c,INK,1.5)
        a.ellipse(x+u*s,y+v*s,8*s,10*s,PINK)
    poly(a,[(x+55*s,y-23*s),(x+85*s,y-7*s),(x+57*s,y+7*s)],c,INK)
    circle(a,x+84*s,y-7*s,4*s,DARK)
    circle(a,x+57*s,y-19*s,4*s,DARK)
    a.ellipse(x-27*s,y+32*s,17*s,6*s,c,INK,1)
    a.ellipse(x+37*s,y+29*s,16*s,5*s,c,INK,1)
    for d in [-1,0,1]:line(a,x+75*s,y-5*s,x+101*s,y+(-5+d*13)*s,GRAY,1)

def apple(a,x,y,s=1,c=RED):
    a.ellipse(x-23*s,y,37*s,48*s,c,INK,1.7)
    a.ellipse(x+23*s,y,37*s,48*s,c,INK,1.7)
    a.ellipse(x,y+10*s,51*s,38*s,c)
    a.ellipse(x-29*s,y-15*s,9*s,20*s,shade(c,1.4))
    line(a,x,y-39*s,x+5*s,y-67*s,BROWN,5*s);leaf(a,x+4*s,y-52*s,.65*s)

def peach(a,x,y,s=1,apricot=False):
    c="#f3a94c" if apricot else "#f39b83"
    a.ellipse(x,y,48*s,44*s,c,BROWN,1.7)
    a.ellipse(x-14*s,y+2*s,27*s,36*s,shade(c,1.15))
    arc(a,x+9*s,y,18*s,36*s,-100,105,"#bd7045",2)
    line(a,x,y-42*s,x+2*s,y-52*s,BROWN,3)
    leaf(a,x+2*s,y-43*s,.56*s,-1)

def pear(a,x,y,s=1):
    c="#b3c75b"
    a.ellipse(x,y+22*s,43*s,42*s,c,BROWN,1.6)
    a.ellipse(x,y-25*s,24*s,36*s,c,BROWN,1.6)
    poly(a,[(x-23*s,y-27*s),(x+23*s,y-27*s),(x+37*s,y+15*s),(x-37*s,y+15*s)],c,None)
    a.ellipse(x-16*s,y+16*s,10*s,24*s,"#d3df8c")
    line(a,x,y-59*s,x+5*s,y-74*s,BROWN,4);leaf(a,x+4*s,y-65*s,.6*s)

def banana(a,x,y,s=1,offset=0):
    pts=[(x+u*s,y+v*s) for u,v in [(0,0),(9,37),(37,73),(82,91),(126,76),(155,38),(162,2),(145,-8),(132,23),(108,49),(79,58),(50,45),(27,16),(18,-5)]]
    poly(a,pts,GOLD,BROWN)
    a.line([(x+u*s,y+v*s) for u,v in [(14,10),(32,49),(61,67),(90,72),(125,49),(147,12)]],ORANGE,2.4)
    rect(a,x+145*s,y-11*s,18*s,15*s,BROWN,BROWN,2)
    rect(a,x-3*s,y-3*s,17*s,9*s,BROWN,BROWN,2)

def draw(a,k):
    a.panel()
    if k=="mice":
        rodent(a,101,111,.76);rodent(a,177,211,.82)
    elif k=="rat":rodent(a,158,164,1.15,True)
    elif k=="grapes":
        line(a,157,92,174,55,BROWN,7);leaf(a,161,82,1.25,-1)
        for r,n in enumerate([4,5,4,3,2,1]):
            for j in range(n):
                x=160+(j-(n-1)/2)*35;y=99+r*26
                circle(a,x,y,20,PURPLE,INK)
                a.ellipse(x-6,y-6,6,5,"#bf9ddd")
    elif k=="pineapple":
        for i in range(7):
            xx=160+(i-3)*13
            poly(a,[(150+(i-3)*9,119),(xx+(i-3)*13,49+(abs(i-3)*7)),(170+(i-3)*9,119)],GREEN,TEAL)
        a.ellipse(160,180,72,78,GOLD,BROWN,2)
        for y in range(122,239,22):
            for x in range(99,223,24):
                if ((x-160)/67)**2+((y-180)/72)**2<.85:
                    poly(a,[(x,y-12),(x+12,y),(x,y+12),(x-12,y)],ORANGE,BROWN)
                    circle(a,x,y,3,BROWN)
    elif k=="banana":
        banana(a,62,77,1.05);banana(a,78,112,1.03);banana(a,92,148,.99)
    elif k=="apple":
        apple(a,104,154,.92,RED);apple(a,214,175,.85,"#8cb65b")
    elif k=="peach":
        peach(a,105,147,1.16);peach(a,218,178,1.02)
    elif k=="pear":
        pear(a,105,169,1.01);pear(a,215,181,.85)
    elif k=="apricot":
        peach(a,109,126,.85,True);peach(a,202,123,.84,True)
        a.ellipse(160,214,49,38,ORANGE,BROWN,2)
        a.ellipse(160,214,43,33,"#ffd08a",ORANGE,1)
        a.ellipse(160,214,17,23,BROWN,INK,1.6)
        line(a,160,196,160,233,WOOD,2)
    elif k=="grapefruit":
        circle(a,114,134,69,GOLD,ORANGE);leaf(a,117,65,.8)
        for i in range(22):
            x=59+(i*23)%110;y=85+(i*19)%102
            if math.hypot(x-114,y-134)<57:circle(a,x,y,1.5,ORANGE,None)
        circle(a,207,200,66,GOLD,ORANGE);circle(a,207,200,58,PALE,ORANGE)
        circle(a,207,200,51,"#ef9c93",RED)
        for i in range(11):
            t=2*math.pi*i/11;line(a,207,200,207+50*math.cos(t),200+50*math.sin(t),WHITE,2)
        circle(a,207,200,6,PALE)
    else:raise ValueError(k)

def main():
    m=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"] for e in m["entries"]}
    hashes={e["sha256"] for e in m["entries"]}
    new=[]
    for id,word,page,k in ROWS:
        assert id not in ids
        p=FOLDER/(id+".png");assert not p.exists()
        a=Art();draw(a,k);a.save(p)
        data=p.read_bytes();h=hashlib.sha256(data).hexdigest()
        assert h not in hashes
        hashes.add(h)
        with Image.open(p) as im:
            im.load();assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":identity(id,word,"word",page),"file":p.name,"sha256":h,"bytes":len(data),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted programmatically drawn basic educational 2D illustration"})
    assert len(new)==10
    m["entries"].extend(new)
    MANIFEST.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated {len(new)} unique PNGs; {len(m['entries'])} total.")
if __name__=="__main__":main()
