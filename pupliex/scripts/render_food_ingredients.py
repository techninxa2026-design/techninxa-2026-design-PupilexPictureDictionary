"""Bulk original food illustrations, reusable illustrated ingredients."""
import math
from render_numeric_vocabulary import Art, shade, INK, WHITE, BLUE, TEAL, RED, GOLD, GRAY, PALE, LIGHT, WOOD, BROWN
from render_household_objects import rect,line,circle,poly,arc,bowl,plate,plant,cup,pot,pan,bin_,bottle,roll,shelf,door,desk
from render_time_calendar_money_shopping import GREEN,ORANGE,PINK,PURPLE,NAVY,SKIN,person,arm,bag,shirt
from render_fruit_vegetables import leafy
from render_rodents_fruit import leaf
from render_people_routines import figure
LEAF="#63974c"; DARK="#37495c"; CREAM="#f8e5b8"; RAW="#b95151"; ROAST="#9d603e"; FAT="#f5cabb"
def ellipse(a,x,y,rx,ry,c,edge=INK):a.ellipse(x,y,rx,ry,c,edge,1.5)
def vegleaf(a,x,y,s=1,c=GREEN):
    p=[(0,34),(-23,12),(-29,-16),(-8,-42),(7,-51),(25,-26),(28,-3),(12,21)]
    poly(a,[(x+u*s,y+v*s) for u,v in p],c,TEAL)
    line(a,x,y+34*s,x+7*s,y-42*s,shade(c,.7),1.6)
    for i in range(3):
        yy=y-25*s+i*17*s
        line(a,x,yy+8*s,x-18*s,yy,shade(c,.7),1.2)
        line(a,x,yy+8*s,x+19*s,yy,shade(c,.7),1.2)
def florets(a,x,y,s=1,cauli=False):
    c="#eddfb4" if cauli else "#477a42"
    poly(a,[(x-15*s,y+26*s),(x+15*s,y+26*s),(x+25*s,y+96*s),(x-25*s,y+96*s)],"#90b66c",TEAL)
    for i in range(7):
        xx=x+(i%4-1.5)*25*s;yy=y+(-17 if i<4 else 13)*s
        for j in range(3):
            circle(a,xx+(j-1)*9*s,yy+(j%2)*11*s,17*s,shade(c,.9+.1*(j%3)),TEAL if not cauli else BROWN)
    if cauli:
        vegleaf(a,x-38*s,y+39*s,.68*s);vegleaf(a,x+39*s,y+37*s,.68*s)
def tubeveg(a,x,y,w,h,c,ends=True):
    ellipse(a,x,y,w,h,c,TEAL)
    ellipse(a,x-w*.32,y,w*.18,h*.8,shade(c,1.26),None)
    if ends:rect(a,x-w*.28,y-h-12,w*.56,15,LEAF,TEAL,2)
def rootveg(a,x,y,s,c,pale=False):
    leafy(a,x,y-34*s,.7*s,LEAF)
    ellipse(a,x,y,40*s,39*s,c,BROWN)
    poly(a,[(x-17*s,y+30*s),(x+17*s,y+30*s),(x,y+56*s)],c,BROWN)
    if pale:ellipse(a,x,y+19*s,31*s,18*s,CREAM,None)
def bulbveg(a,x,y,s,garlic=False):
    c=CREAM if garlic else "#c99356"
    for u in [-17,0,17]:ellipse(a,x+u*s,y,28*s,39*s,c,BROWN)
    poly(a,[(x-13*s,y-29*s),(x-6*s,y-59*s),(x+8*s,y-59*s),(x+13*s,y-29*s)],c,BROWN)
    for i in range(3):arc(a,x+(i-1)*11*s,y,13*s,33*s,-85,85,BROWN,1)
def tomato(a,x,y,r):
    circle(a,x,y,r,RED,"#8d4034");ellipse(a,x-r*.29,y-r*.31,r*.19,r*.12,"#f18c78",None)
    poly(a,[(x-15,y-r+5),(x-4,y-r+1),(x,y-r-11),(x+7,y-r+1),(x+17,y-r+7),(x,y-r+10)],GREEN,TEAL)
def vegetable(a,k):
    a.panel()
    if k in ("celery","scallions","asparagus"):
        for i in range(5):
            x=78+i*41;y=79+(i%2)*23
            c="#b5d392" if k=="celery" else "#f0e8bf" if k=="scallions" else "#628e44"
            poly(a,[(x-10,y+48),(x+10,y+48),(x+17,246),(x-17,246)],c,TEAL)
            if k=="celery":leafy(a,x,y+58,.48,LEAF)
            elif k=="scallions":
                poly(a,[(x-10,y+75),(x+10,y+75),(x+8,y-15),(x-7,y-15)],GREEN,TEAL)
                for j in range(3):line(a,x-7+j*6,246,x-9+j*8,260,BROWN,1)
            else:
                poly(a,[(x-11,y+55),(x-17,y+29),(x,y-9),(x+17,y+29),(x+11,y+55)],"#829e59",TEAL)
                for j in range(4):line(a,x-10,y+22+j*9,x+10,y+13+j*9,TEAL,1.5)
    elif k in ("parsley","spinach"):
        for i in range(7):
            t=(i-3)*.36;xx=160+90*math.sin(t);yy=125-25*math.cos(t)
            line(a,160,250,xx,yy+28,TEAL,4)
            if k=="spinach":vegleaf(a,xx,yy,.9,shade(GREEN,.85+i*.035))
            else:
                for j in range(5):
                    t2=j*math.pi*2/5;circle(a,xx+15*math.cos(t2),yy+15*math.sin(t2),15,LEAF,TEAL)
        rect(a,149,213,22,11,GOLD,BROWN,2)
    elif k=="cucumber":
        tubeveg(a,108,152,38,93,"#4b7d41")
        for i in range(3):
            xx=198+(i%2)*26;yy=100+i*48
            ellipse(a,xx,yy,40,25,"#b8d3a0",TEAL);ellipse(a,xx,yy,29,18,"#dde8bb",TEAL)
            for j in range(6):ellipse(a,xx+(j-3)*7,yy,2,5,CREAM,None)
    elif k=="squash":
        for i in range(5):ellipse(a,109+i*25,176,34,71,["#dda34c",GOLD,"#e3b54d"][i%3],BROWN)
        rect(a,151,88,19,23,LEAF,TEAL,3)
    elif k=="turnip":
        rootveg(a,108,160,.92,"#a77eae",True);rootveg(a,213,166,.85,"#b798bc",True)
    elif k in ("broccoli","cauliflower"):
        florets(a,160,130,1.22,k=="cauliflower")
    elif k=="eggplant":
        for x,y,s in [(106,157,1.0),(209,170,.88)]:
            ellipse(a,x,y+25,44*s,64*s,PURPLE,INK);ellipse(a,x,y-29,24*s,42*s,PURPLE,INK)
            ellipse(a,x-14*s,y+15,11*s,38*s,"#a192bb",None)
            poly(a,[(x-23*s,y-47),(x,y-63),(x+23*s,y-47),(x+12*s,y-34),(x,y-44),(x-12*s,y-32)],GREEN,TEAL)
    elif k=="peas":
        for yy in [105,179]:
            ellipse(a,160,yy,103,29,GREEN,TEAL)
            ellipse(a,160,yy,89,19,"#afcd7c",TEAL)
            for j in range(6):circle(a,96+j*25,yy,13,"#6ba14c",TEAL)
    elif k=="artichoke":
        for r,n in [(0,3),(1,4),(2,5),(3,4)]:
            for j in range(n):
                x=160+(j-(n-1)/2)*30;y=91+r*36
                poly(a,[(x,y-29),(x-22,y+1),(x,y+33),(x+22,y+1)],["#8aaf67","#709a51"][r%2],TEAL)
        rect(a,151,227,18,31,LEAF,TEAL,3)
    elif k in ("potato","yam"):
        c="#cda77c" if k=="potato" else "#a9724f"
        for x,y,rx,ry in [(105,123,51,37),(210,145,44,48),(150,218,58,34)]:
            ellipse(a,x,y,rx,ry,c,BROWN)
            for j in range(6):ellipse(a,x+(j*17)%(rx)-rx/2,y+(j*13)%(ry)-ry/2,3,2,BROWN,None)
    elif k=="tomato":
        tomato(a,104,137,51);tomato(a,213,152,50);tomato(a,158,214,40)
    elif k=="beans":
        for j in range(6):
            x=52+j*35;y=79+(j%2)*33
            a.line([(x,y),(x+12,y+48),(x+5,y+95),(x+23,y+141)],LEAF,13)
            a.line([(x,y),(x+12,y+48),(x+5,y+95),(x+23,y+141)],"#9eb86d",3)
    elif k=="mushroom":
        for x,y,s in [(91,141,.9),(213,133,1),(159,211,.8)]:
            rect(a,x-11*s,y-2*s,22*s,41*s,CREAM,BROWN,6)
            ellipse(a,x,y,40*s,22*s,"#bf9b79",BROWN)
            ellipse(a,x,y+10*s,34*s,7*s,CREAM,BROWN)
    elif k=="corn":
        ellipse(a,160,151,44,105,GOLD,BROWN)
        for i in range(11):
            for j in range(5):
                x=130+j*15;y=75+i*14
                if ((x-160)/40)**2+((y-151)/99)**2<1:rect(a,x-5,y-5,11,12,"#efc352",ORANGE,4)
        poly(a,[(117,244),(107,105),(143,175),(160,250)],LEAF,TEAL)
        poly(a,[(160,250),(177,179),(216,109),(207,236)],GREEN,TEAL)
    elif k in ("onion","garlic"):
        bulbveg(a,104,151,1.1,k=="garlic");bulbveg(a,211,177,.9,k=="garlic")
    else:raise ValueError(k)
def meatcut(a,x,y,s,c=RAW,bone=False,kind="steak"):
    pts=[(-59,-22),(-36,-44),(12,-42),(52,-20),(61,9),(35,40),(-12,43),(-52,23)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],FAT,BROWN)
    poly(a,[(x+u*s*.84,y+v*s*.78) for u,v in pts],c,BROWN)
    for j in range(3):
        line(a,x-35*s,y+(-15+j*13)*s,x+29*s,y+(-19+j*14)*s,shade(c,1.4),2)
    if bone:
        ellipse(a,x+25*s,y+5*s,18*s,15*s,CREAM,BROWN)
        ellipse(a,x+25*s,y+5*s,8*s,7*s,ROAST,BROWN)
def drum(a,x,y,s,c=RAW):
    ellipse(a,x-19*s,y-21*s,41*s,31*s,c,BROWN)
    poly(a,[(x+7*s,y-23*s),(x+30*s,y+9*s),(x+52*s,y+29*s),(x+40*s,y+41*s),(x+10*s,y+25*s)],c,BROWN)
    line(a,x+39*s,y+28*s,x+57*s,y+45*s,CREAM,12*s)
    circle(a,x+58*s,y+41*s,8*s,CREAM,BROWN);circle(a,x+63*s,y+49*s,8*s,CREAM,BROWN)
def bird(a,x,y,s,c,kind="chicken"):
    ellipse(a,x,y,69*s,55*s,c,BROWN)
    ellipse(a,x-10*s,y+5*s,42*s,36*s,shade(c,.92),BROWN)
    drum(a,x-32*s,y+25*s,.55*s,c);drum(a,x+35*s,y+22*s,.55*s,c)
    if kind=="duck":ellipse(a,x-55*s,y-22*s,34*s,21*s,c,BROWN)
    if kind=="turkey":ellipse(a,x,y-10*s,55*s,46*s,shade(c,1.12),BROWN)
    for i in range(6):line(a,x-34*s+i*13*s,y-27*s,x-28*s+i*13*s,y-20*s,shade(c,.7),1.3)
def sausage(a,x,y,s,c=ROAST):
    a.line([(x-46*s,y-18*s),(x-22*s,y+23*s),(x+13*s,y+26*s),(x+46*s,y-12*s)],BROWN,26*s)
    a.line([(x-46*s,y-18*s),(x-22*s,y+23*s),(x+13*s,y+26*s),(x+46*s,y-12*s)],c,22*s)
    circle(a,x-46*s,y-18*s,10*s,c,BROWN);circle(a,x+46*s,y-12*s,10*s,c,BROWN)
def strips(a,x,y,s,bacon=True):
    for i in range(3):
        yy=y+i*35*s
        poly(a,[(x,yy),(x+48*s,yy-9*s),(x+91*s,yy+3*s),(x+146*s,yy-5*s),(x+146*s,yy+22*s),(x+91*s,yy+30*s),(x+48*s,yy+18*s),(x,yy+27*s)],RAW if bacon else ROAST,BROWN)
        line(a,x+5*s,yy+12*s,x+47*s,yy+4*s,FAT,4*s);line(a,x+48*s,yy+4*s,x+140*s,yy+10*s,FAT,4*s)
def meat(a,k):
    a.panel();ellipse(a,160,204,116,53,WHITE,GRAY)
    if k in ("roast beef","ham","leg of lamb"):
        c=ROAST if k!="ham" else "#d47c85"
        ellipse(a,143,148,89,57,c,BROWN);ellipse(a,207,148,29,52,FAT,BROWN)
        ellipse(a,207,148,24,45,shade(c,1.2),BROWN)
        if k=="ham":circle(a,209,150,10,CREAM,BROWN)
        elif k=="leg of lamb":line(a,74,149,48,176,CREAM,12);circle(a,45,176,10,CREAM,BROWN)
        for j in range(2):meatcut(a,144+j*31,219,.48,c)
    elif k in ("steak","veal cutlets","pork chops","lamb chops","breasts"):
        c=RAW if k=="steak" else "#d59091" if k!="breasts" else "#edb9a7"
        meatcut(a,110,134,.89,c,k in ("pork chops","lamb chops"))
        meatcut(a,209,208,.85,c,k=="lamb chops")
    elif k in ("stewing beef","gizzards"):
        for i in range(9):
            x=76+i%3*78;y=95+i//3*59
            if k=="stewing beef":a.cube(x,y,40,RAW)
            else:ellipse(a,x+18,y+18,23,15,"#865058",BROWN)
    elif k=="ground beef":
        ellipse(a,160,163,94,73,RAW,BROWN)
        for i in range(30):
            x=86+(i*31)%148;y=107+(i*23)%112
            if math.hypot((x-160)/1.2,y-163)<67:arc(a,x,y,13,8,0,220,FAT if i%3==0 else "#9e4949",3)
    elif k in ("beef ribs","bacon"):
        if k=="bacon":strips(a,62,100,1.3)
        else:
            for i in range(5):
                x=70+i*42;line(a,x,115,x+14,231,CREAM,13)
                ellipse(a,x,143,19,51,RAW,BROWN)
    elif k=="liver":
        poly(a,[(64,140),(89,97),(147,90),(212,112),(260,155),(222,202),(148,221),(87,191)],"#743f48",BROWN)
        line(a,142,111,174,196,"#ab6567",4)
    elif k=="tripe":
        rect(a,66,91,188,137,CREAM,BROWN,18)
        for i in range(6):
            for j in range(5):ellipse(a,83+i*29,109+j*24,11,9,None,WOOD)
    elif k=="sausage":
        sausage(a,153,112,.98);sausage(a,169,195,1.04,"#ac6749")
    elif k in ("lamb shanks","wings","thighs","drumsticks"):
        c=RAW if k=="lamb shanks" else "#edb4a3"
        for x,y,s in [(110,132,.85),(202,200,.85)]:
            drum(a,x,y,s,c)
            if k=="wings":poly(a,[(x-35,y-22),(x-55,y-63),(x-12,y-35)],c,BROWN)
            elif k=="thighs":ellipse(a,x-17,y-14,31,30,c,BROWN)
            elif k=="lamb shanks":line(a,x+30,y+30,x+63,y+65,CREAM,13)
    elif k in ("chicken","turkey","duck","raw chicken","cooked chicken"):
        c="#e6b3a0" if k=="raw chicken" else "#af6b38" if k=="cooked chicken" else "#d9a36e"
        bird(a,160,149,1.32,c,k)
    else:raise ValueError(k)
def bread(a,x,y,s=1,c=CREAM):
    poly(a,[(x-48*s,y+38*s),(x-48*s,y-17*s),(x-35*s,y-39*s),(x,y-45*s),(x+35*s,y-39*s),(x+48*s,y-17*s),(x+48*s,y+38*s)],ROAST,BROWN)
    poly(a,[(x-40*s,y+30*s),(x-40*s,y-14*s),(x-29*s,y-32*s),(x,y-36*s),(x+29*s,y-32*s),(x+40*s,y-14*s),(x+40*s,y+30*s)],c,BROWN)
def cheese(a,x,y,s,c=GOLD,holes=False):
    poly(a,[(x-63*s,y+30*s),(x+65*s,y+30*s),(x+65*s,y-8*s),(x-63*s,y-8*s)],c,BROWN)
    poly(a,[(x-63*s,y-8*s),(x+65*s,y-8*s),(x+23*s,y-55*s)],shade(c,1.2),BROWN)
    if holes:
        for xx,yy in [(-32,10),(10,15),(48,6),(15,-26)]:ellipse(a,x+xx*s,y+yy*s,8*s,5*s,shade(c,.78),BROWN)
def fish(a,x,y,s,c="#8fa9b4",kind="fish"):
    ellipse(a,x,y,75*s,33*s,c,INK)
    poly(a,[(x+60*s,y),(x+105*s,y-43*s),(x+96*s,y),(x+105*s,y+43*s)],c,INK)
    poly(a,[(x-8*s,y-30*s),(x+16*s,y-55*s),(x+45*s,y-27*s)],shade(c,.84),INK)
    circle(a,x-49*s,y-10*s,6*s,WHITE,INK);circle(a,x-50*s,y-10*s,3*s,INK)
    arc(a,x-37*s,y,13*s,29*s,-85,85,INK,1.7)
    for i in range(7):
        xx=x-10*s+i*9*s
        if kind=="trout":circle(a,xx,y-11*s+(i%2)*12*s,2.5*s,BROWN,None)
        else:arc(a,xx,y+3*s,8*s,13*s,-80,80,shade(c,.7),1.1)
    if kind=="catfish":
        for d in [-1,1]:line(a,x-68*s,y+5*s,x-97*s,y+5*s+d*17*s,INK,2)
def shell(a,x,y,s,k):
    c="#a6abb1" if k in ("oysters","clams") else "#665467" if k=="mussels" else "#e3ba96"
    ellipse(a,x,y,42*s,30*s,c,BROWN)
    for i in range(7):
        t=math.pi*(.15+i*.1)
        line(a,x,y+25*s,x+38*s*math.cos(t),y-28*s*math.sin(t),shade(c,.65),1.4)
    if k=="oysters":ellipse(a,x,y-1*s,28*s,17*s,CREAM,BROWN)
def seafood(a,k):
    a.panel()
    if k in ("white bread","wheat bread","rye bread"):
        c={"white bread":CREAM,"wheat bread":"#c99f6f","rye bread":"#927658"}[k]
        bread(a,119,126,1.25,c);bread(a,202,185,1.15,c)
    elif k in ("smoked turkey","salami","pastrami","roast beef","corned beef"):
        c={"smoked turkey":"#ddb48d","salami":"#ae5960","pastrami":"#8e4f43","roast beef":"#a36a52","corned beef":"#c37a7a"}[k]
        for i in range(4):
            x=101+i%2*91;y=104+i//2*88
            ellipse(a,x,y,50,32,c,FAT)
            for j in range(5):ellipse(a,x+(j*17)%46-23,y+(j*11)%28-14,4,3,FAT,None)
    elif "cheese" in k:
        c={"American cheese":"#edb749","cheddar cheese":"#e4a13e","Swiss cheese":"#e7d49b","jack cheese":"#f1dfba"}[k]
        cheese(a,160,165,1.56,c,k=="Swiss cheese")
    elif "salad" in k or k=="coleslaw":
        bowl(a,160,170,100)
        for i in range(24):
            x=87+(i*29)%146;y=116+(i*17)%75
            c=CREAM if k=="potato salad" else GREEN if k=="coleslaw" else ORANGE
            if k=="potato salad":rect(a,x-7,y-6,15,13,c,BROWN,3)
            else:line(a,x-8,y-4,x+8,y+5,c,5)
        if k=="pasta salad":
            for j in range(5):circle(a,105+j*23,150+(j%2)*15,6,RED,None)
    elif k in ("trout","catfish","whole salmon","halibut","fresh fish","frozen fish"):
        c="#b3b5a5" if k=="halibut" else "#ad7f7d" if k=="whole salmon" else "#7b999d"
        fish(a,137,143,1.04,c,k)
        if k in ("fresh fish","frozen fish"):
            for i in range(5):
                a.cube(65+i*41,207+(i%2)*14,25,LIGHT if k=="fresh fish" else BLUE)
            if k=="frozen fish":a.text("FROZEN",160,77,16,BLUE)
    elif k in ("salmon steak","filet of sole"):
        c="#e49a7c" if k=="salmon steak" else "#e5c9a8"
        meatcut(a,160,162,1.55,c,k=="salmon steak")
        if k=="filet of sole":line(a,91,158,229,170,CREAM,5)
    elif k in ("crab","lobster"):
        c=RED
        ellipse(a,160,162,50 if k=="crab" else 31,42 if k=="crab" else 69,c,BROWN)
        for d in [-1,1]:
            for j in range(4):
                line(a,160+d*30,140+j*17,160+d*76,124+j*24,c,9)
            line(a,160+d*32,130,160+d*68,91,c,12)
            ellipse(a,160+d*80,81,21,28,c,BROWN)
            poly(a,[(160+d*80,61),(160+d*92,51),(160+d*91,81)],LIGHT,BROWN)
        if k=="lobster":
            for j in range(4):line(a,135,166+j*17,185,166+j*17,BROWN,2)
            poly(a,[(160,229),(122,259),(198,259)],RED,BROWN)
    elif k=="shrimp":
        for x,y in [(108,122),(205,135),(152,211)]:
            arc(a,x,y,38,35,-135,145,ORANGE,21)
            for j in range(5):
                t=(-125+j*56)*math.pi/180;line(a,x+29*math.cos(t),y+29*math.sin(t),x+47*math.cos(t),y+47*math.sin(t),ROAST,2)
            poly(a,[(x-32,y-20),(x-55,y-41),(x-58,y-8)],ORANGE,BROWN)
    elif k in ("scallops","mussels","oysters","clams"):
        for x,y,s in [(105,119,.96),(211,144,.9),(153,216,.95)]:shell(a,x,y,s,k)
    else:raise ValueError(k)
