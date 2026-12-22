"""Ten original basic household repair and pest vocabulary PNGs."""
import json,hashlib,math
from PIL import Image
from render_numeric_vocabulary import Art,identity,FOLDER,MANIFEST
from render_household_objects import rect,line,circle,poly,arc,drop,tap,sink,tool,door,DARK,WATER,INK,WHITE,BLUE,TEAL,RED,GOLD,GRAY,PALE,LIGHT,WOOD,BROWN,ORANGE,SILVER
from render_people_routines import figure
from render_time_calendar_money_shopping import arm

ROWS=[
("t036_116","The faucet is dripping","word","drip"),
("t036_117","The sink is overflowing","word","overflow"),
("t036_118","The toilet is stopped up","phrase","clog"),
("t036_119","The pipes are frozen","word","frozen"),
("t036_120","plumber","word","plumber"),
("t036_121","exterminator","word","exterminator"),
("t036_122","termite(s)","word","termite"),
("t036_123","flea(s)","word","flea"),
("t036_124","ant(s)","word","ant"),
("t036_125","cockroach(es)","word","roach")]

def bug(a,k,x,y,s=1):
    def E(u,v,rx,ry,c):a.ellipse(x+u*s,y+v*s,rx*s,ry*s,c,INK,1.5)
    def L(u,v,U,V,c=INK,w=3):line(a,x+u*s,y+v*s,x+U*s,y+V*s,c,w*s)
    if k=="termite":
        E(0,36,25,44,"#e4b985");E(0,-8,20,25,"#d1a06c");E(0,-43,23,24,BROWN)
        for d in [-1,1]:
            L(d*8,-64,d*25,-87);L(d*25,-87,d*40,-96)
            for j in range(3):L(d*13,-21+j*25,d*45,-33+j*25);L(d*45,-33+j*25,d*61,-14+j*25)
        for j in range(3):L(-19,15+j*16,19,15+j*16,BROWN,1.5)
    elif k=="flea":
        E(9,3,33,58,BROWN);E(-19,-32,20,24,"#9a6949");E(24,25,22,33,"#a9774a")
        for j in range(4):L(-8,0+j*13,31,7+j*13,DARK,1.2)
        L(-8,-52,-28,-78);L(-20,-8,-53,15);L(-53,15,-70,5);L(-12,20,-46,54);L(-46,54,-67,74)
        L(25,43,64,8);L(64,8,72,67);L(72,67,98,81)
    elif k=="ant":
        E(0,43,31,41,DARK);E(0,-1,16,23,BROWN);E(0,-40,22,23,DARK)
        for d in [-1,1]:
            L(d*9,-58,d*22,-78);L(d*22,-78,d*45,-73)
            for j in range(3):L(d*11,-19+j*19,d*46,-31+j*21);L(d*46,-31+j*21,d*63,-9+j*21)
    else:
        E(0,20,36,67,BROWN);E(0,-43,27,24,"#a76a39");E(0,-62,19,12,DARK)
        L(0,-22,0,81,INK,2);L(-19,-14,-27,53,"#e4b985",2);L(19,-14,27,53,"#e4b985",2)
        for d in [-1,1]:
            L(d*9,-71,d*30,-96);L(d*30,-96,d*58,-111)
            for j in range(3):L(d*26,-20+j*32,d*53,-34+j*37);L(d*53,-34+j*37,d*69,-16+j*37)

def draw(a,k):
    a.panel()
    if k=="drip":
        tap(a,150,70,1.3)
        drop(a,179,174,1.1);drop(a,179,216,.7)
        a.ellipse(179,248,34,6,WATER,BLUE,1)
    elif k=="overflow":
        sink(a,48,133,224,89)
        a.ellipse(160,171,90,24,WATER,BLUE,1.5)
        for xx in [77,119,208,253]:
            line(a,xx,179,xx-6,242,WATER,7);drop(a,xx-6,247,.52)
        a.ellipse(160,255,100,7,WATER,BLUE,1)
    elif k=="clog":
        rect(a,67,59,93,112,WHITE,GRAY,10)
        rect(a,61,54,105,14,LIGHT,GRAY)
        circle(a,144,80,5,GRAY)
        a.ellipse(184,180,87,49,WHITE,GRAY,2)
        a.ellipse(184,175,66,29,WATER,BLUE,2)
        poly(a,[(110,193),(258,193),(220,232),(220,256),(151,256),(151,232)],WHITE,GRAY)
        a.ellipse(184,171,25,7,PALE,BROWN,1)
        line(a,229,98,189,168,BROWN,8);a.ellipse(190,172,24,11,RED,INK,2)
    elif k=="frozen":
        line(a,70,83,70,173,SILVER,34);line(a,70,173,249,173,SILVER,34)
        rect(a,55,154,34,39,GRAY)
        for x,y in [(90,96),(130,172),(202,173),(250,222)]:
            for i in range(3):
                t=i*math.pi/3;line(a,x-18*math.cos(t),y-18*math.sin(t),x+18*math.cos(t),y+18*math.sin(t),BLUE,2)
        for i in range(5):poly(a,[(102+i*27,191),(117+i*27,191),(111+i*27,226+i%2*16)],WATER,BLUE)
    elif k=="plumber":
        figure(a,88,253,185,shirtcol=BLUE)
        sink(a,148,171,124,56)
        line(a,208,213,208,245,GRAY,10);line(a,208,245,253,245,GRAY,10)
        arm(a,109,154,166,181)
        line(a,166,181,190,135,GRAY,10)
        arc(a,191,129,15,17,15,280,GRAY,7)
    elif k=="exterminator":
        figure(a,91,253,180,shirtcol=TEAL)
        rect(a,133,133,59,94,ORANGE,BROWN,9)
        rect(a,150,115,24,22,GRAY);line(a,163,116,163,91,GRAY,5)
        arc(a,200,177,28,39,180,360,DARK,5)
        line(a,228,176,255,222,DARK,5)
        arm(a,109,157,223,179)
        bug(a,"roach",245,245,.22)
    elif k in ("termite","flea","ant","roach"):
        if k=="termite":
            rect(a,39,198,86,52,WOOD,BROWN);line(a,45,218,117,218,BROWN,3)
            for i in range(4):a.ellipse(54+i*17,237,5,3,BROWN)
            bug(a,k,180,153,.92)
        elif k=="flea":
            bug(a,k,155,150,1.05)
        elif k=="ant":
            bug(a,k,153,143,1.0)
            bug(a,k,239,231,.25)
        else:bug(a,k,160,158,.9)
    else:raise ValueError(k)

def main():
    m=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"] for e in m["entries"]}
    hashes={e["sha256"] for e in m["entries"]}
    new=[]
    for id,word,kind,k in ROWS:
        assert id not in ids
        path=FOLDER/(id+".png")
        assert not path.exists()
        a=Art();draw(a,k);a.save(path)
        raw=path.read_bytes();sha=hashlib.sha256(raw).hexdigest()
        assert sha not in hashes,id
        hashes.add(sha)
        with Image.open(path) as im:
            im.load();assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":identity(id,word,kind,1),"file":path.name,"sha256":sha,"bytes":len(raw),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted programmatically drawn basic educational 2D illustration"})
    assert len(new)==10
    m["entries"].extend(new)
    MANIFEST.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated 10 original PNGs; total {len(m['entries'])}.")
if __name__=="__main__":main()
