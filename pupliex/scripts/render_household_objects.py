"""Original simplified household artwork. All geometry is rendered to PNG.
Each scene is explicitly selected for its vocabulary concept, never by a random ID.
"""
import math
from render_numeric_vocabulary import Art, shade, INK, WHITE, BLUE, TEAL, RED, GOLD, GRAY, PALE, LIGHT, WOOD, BROWN
from render_time_calendar_money_shopping import person, arm, home, sun, star, bag, SKIN, PURPLE, PINK, NAVY, GREEN, ORANGE, SILVER, gift
from render_people_routines import figure, face, bed, desk, laptop, book, plate, mug, chair, vehicle, school
from render_life_feelings_homes import building, tree, key, sign, landscape
DARK="#334b60"
WATER="#80c9ec"
LEAF="#519b62"
CLOTH="#c5b2e3"
def line(a,x,y,X,Y,c=INK,w=3):a.line([(x,y),(X,Y)],c,w)
def rect(a,x,y,w,h,c,edge=INK,r=4):a.box(x,y,w,h,r,c,edge,1.6)
def circle(a,x,y,r,c,edge=INK):a.ellipse(x,y,r,r,c,edge,1.7)
def poly(a,p,c,edge=INK):a.poly(p,c,edge,1.8)
def arc(a,x,y,rx,ry,start,end,c=INK,w=3):
    a.line([(x+rx*math.cos(math.radians(start+(end-start)*i/50)),y+ry*math.sin(math.radians(start+(end-start)*i/50))) for i in range(51)],c,w)
def arrow(a,x,y,X,Y):a.arrow(x,y,X,Y,RED)
def drop(a,x,y,s=1):
    poly(a,[(x,y-12*s),(x-7*s,y+2*s),(x+7*s,y+2*s)],WATER,BLUE);a.ellipse(x,y+4*s,7*s,8*s,WATER,BLUE,1)
def win(a,x,y,w,h):
    rect(a,x,y,w,h,WOOD);rect(a,x+7,y+7,w-14,h-14,WATER,BLUE)
    line(a,x+w/2,y+7,x+w/2,y+h-7,WHITE,4);line(a,x+7,y+h/2,x+w-7,y+h/2,WHITE,4)
def door(a,x,y,w,h,c=WOOD):
    rect(a,x-5,y-5,w+10,h+5,BROWN);rect(a,x,y,w,h,c)
    rect(a,x+9,y+12,w-18,h*.33,shade(c,1.3),BROWN)
    rect(a,x+9,y+h*.5,w-18,h*.38,shade(c,.88),BROWN)
    circle(a,x+w-12,y+h*.53,6,GOLD,BROWN)
def house(a,x=61,y=84,w=194,h=158):
    rect(a,x,y+31,w,h-31,PALE,BROWN);poly(a,[(x-13,y+38),(x+w/2,y-18),(x+w+13,y+38)],RED,BROWN)
    win(a,x+13,y+57,51,52);win(a,x+w-64,y+57,51,52);door(a,x+w/2-23,y+78,46,h-78)
def ladder(a,x,y,w,h,c=SILVER):
    line(a,x,y,x,y+h,c,8);line(a,x+w,y,x+w,y+h,c,8)
    for j in range(7):line(a,x,y+7+j*(h-14)/6,x+w,y+7+j*(h-14)/6,c,5)
def steps(a,x=57,y=99,w=205,h=145):
    for i in range(5):
        xx=x+i*w/5;yy=y+h-(i+1)*h/5
        rect(a,xx,yy,w/5,h/5*(i+1),GRAY,INK,1)
        line(a,xx,yy,xx+w/5,yy,WHITE,3)
def bin_(a,x=89,y=99,w=142,h=148,c=GRAY,lid=True):
    poly(a,[(x,y),(x+w,y),(x+w*.87,y+h),(x+w*.13,y+h)],c,INK)
    for j in range(1,4):line(a,x+w*j/5,y+17,x+w*(.13+.74*j/5),y+h-9,shade(c,.75),2)
    if lid:rect(a,x-8,y-12,w+16,20,shade(c,1.25));rect(a,x+w*.37,y-23,w*.26,13,DARK)
def plant(a,x=160,y=155,s=1,flower=False,pot=True):
    if pot:poly(a,[(x-38*s,y+22*s),(x+38*s,y+22*s),(x+28*s,y+93*s),(x-28*s,y+93*s)],ORANGE,BROWN)
    for side in [-1,1]:
        line(a,x,y+22*s,x+side*28*s,y-28*s,TEAL,4*s)
        a.ellipse(x+side*28*s,y-28*s,17*s,10*s,GREEN,TEAL,1)
        a.ellipse(x+side*14*s,y-3*s,17*s,10*s,LEAF,TEAL,1)
    line(a,x,y+23*s,x,y-60*s,TEAL,4*s)
    if flower:
        for i in range(7):
            t=i*math.pi*2/7;a.ellipse(x+17*s*math.cos(t),y-60*s+17*s*math.sin(t),12*s,12*s,PINK,RED,1)
        circle(a,x,y-60*s,10*s,GOLD,BROWN)
    else:a.ellipse(x,y-57*s,13*s,21*s,LEAF,TEAL,1)
def hedge(a,x=42,y=120,w=236,h=107):
    rect(a,x,y+20,w,h-20,GREEN,TEAL,10)
    for i in range(8):a.ellipse(x+15+i*(w-30)/7,y+20,20,24,LEAF,TEAL,1)
    line(a,x,y+h,x+w,y+h,TEAL,3)
def fence(a,x=39,y=115,w=242,h=120):
    for i in range(8):
        xx=x+i*(w-20)/7;poly(a,[(xx,y+13),(xx+10,y),(xx+20,y+13),(xx+20,y+h),(xx,y+h)],WOOD,BROWN)
    for yy in [y+45,y+88]:rect(a,x-4,yy,w+8,13,shade(WOOD,.85),BROWN,1)
def mailbox(a,x=85,y=95,s=1):
    rect(a,x+45*s,y+59*s,13*s,104*s,BROWN)
    rect(a,x,y,105*s,66*s,BLUE)
    a.ellipse(x+53*s,y+6*s,53*s,28*s,BLUE,INK,1.5)
    rect(a,x+5*s,y+32*s,95*s,31*s,BLUE)
    line(a,x+14*s,y+45*s,x+87*s,y+45*s,INK,3)
    line(a,x+93*s,y+17*s,x+93*s,y-27*s,RED,4);rect(a,x+93*s,y-27*s,23*s,14*s,RED)
def lamp(a,x=160,y=100,s=1,floor=False):
    h=140 if floor else 87
    line(a,x,y+36*s,x,y+h*s,BROWN,6*s)
    a.ellipse(x,y+h*s,34*s,8*s,WOOD,BROWN,1.5)
    poly(a,[(x-35*s,y),(x+35*s,y),(x+50*s,y+55*s),(x-50*s,y+55*s)],GOLD,BROWN)
    a.ellipse(x,y+55*s,50*s,7*s,PALE,BROWN,1)
def bulb(a,x=160,y=120,s=1):
    circle(a,x,y,40*s,GOLD,BROWN)
    poly(a,[(x-24*s,y+22*s),(x+24*s,y+22*s),(x+17*s,y+54*s),(x-17*s,y+54*s)],GOLD,BROWN)
    rect(a,x-17*s,y+51*s,34*s,25*s,SILVER)
    for j in range(3):line(a,x-15*s,y+(56+j*6)*s,x+15*s,y+(56+j*6)*s,GRAY,2)
    for j in range(8):
        t=j*math.pi/4;line(a,x+49*s*math.cos(t),y+49*s*math.sin(t),x+60*s*math.cos(t),y+60*s*math.sin(t),ORANGE,3)
def tap(a,x=160,y=118,s=1,water=False,hot=False):
    rect(a,x-40*s,y+65*s,27*s,46*s,SILVER)
    arc(a,x-3*s,y+42*s,25*s,37*s,180,360,GRAY,12*s)
    line(a,x-28*s,y+42*s,x-28*s,y+76*s,GRAY,12*s)
    line(a,x+22*s,y+42*s,x+22*s,y+56*s,GRAY,12*s)
    line(a,x-52*s,y+69*s,x-4*s,y+69*s,DARK,6*s)
    circle(a,x-28*s,y+70*s,7*s,RED if hot else BLUE)
    if water:
        for j in range(4):drop(a,x+22*s,y+(68+j*15)*s,.65*s)
def sink(a,x=52,y=140,w=216,h=86,c=WHITE):
    rect(a,x,y,w,h,c,GRAY,10)
    a.ellipse(x+w/2,y+h*.45,w*.38,h*.3,LIGHT,GRAY,2)
    a.ellipse(x+w/2,y+h*.53,12,8,GRAY,INK,1.5)
    tap(a,x+w*.50,y-85,.66)
def cup(a,x=160,y=150,r=46,c=WHITE,handle=True):
    if handle:a.ellipse(x+r+13,y+13,22,26,None,shade(c,.7) if c!=WHITE else GRAY,9)
    poly(a,[(x-r,y-22),(x+r,y-22),(x+r*.78,y+48),(x-r*.78,y+48)],c,GRAY)
    a.ellipse(x,y-22,r,12,LIGHT,GRAY,1.5);a.ellipse(x,y+47,r*.78,8,c,GRAY,1)
def bowl(a,x=160,y=157,r=80,c=WHITE):
    a.ellipse(x,y+30,r*.77,33,c,GRAY,2)
    a.ellipse(x,y,r,25,c,GRAY,2)
    a.ellipse(x,y,r*.85,18,LIGHT,GRAY,1)
def pot(a,x=78,y=127,w=164,h=100,c=SILVER,lid=True):
    rect(a,x,y,w,h,c,INK,15)
    for xx in [x-19,x+w]:rect(a,xx,y+22,22,16,DARK)
    a.ellipse(x+w/2,y,w/2,15,shade(c,1.3),INK,1.5)
    if lid:rect(a,x+w*.38,y-25,w*.24,14,DARK)
def pan(a,x=130,y=162,r=71):
    a.ellipse(x,y,r,r*.65,DARK,INK,2)
    a.ellipse(x,y-4,r*.84,r*.50,GRAY,INK,2)
    line(a,x+r-3,y,x+r+70,y-37,DARK,14)
def appliance(a,x,y,w,h,c=SILVER,glass=False):
    rect(a,x,y,w,h,c,INK,9)
    rect(a,x+10,y+9,w-20,25,DARK)
    for j in range(3):circle(a,x+22+j*17,y+21,4,[RED,GREEN,WHITE][j])
    rect(a,x+14,y+43,w-28,h-57,NAVY if glass else shade(c,1.4),INK,6)
    if glass:line(a,x+23,y+54,x+w-24,y+54,BLUE,3)
def fridge(a,freezer=False):
    rect(a,86,49,148,213,SILVER,INK,12)
    yy=129 if not freezer else 155;line(a,89,yy,231,yy,INK,3)
    rect(a,99,78,9,35,DARK);rect(a,99,yy+15,9,53,DARK)
    if freezer:
        for j in range(3):
            x=166;y=102
            t=j*math.pi/3;line(a,x-16*math.cos(t),y-16*math.sin(t),x+16*math.cos(t),y+16*math.sin(t),BLUE,2)
def cabinet(a,x=65,y=64,w=190,h=184,china=False,drawers=0):
    rect(a,x,y,w,h,WOOD,BROWN,5)
    if drawers:
        for j in range(drawers):
            hh=(h-16)/drawers;yy=y+8+j*hh
            rect(a,x+8,yy,w-16,hh-4,shade(WOOD,1.25),BROWN)
            line(a,x+w*.39,yy+hh*.44,x+w*.61,yy+hh*.44,BROWN,5)
    else:
        for j in range(2):
            xx=x+8+j*(w-16)/2;ww=(w-20)/2
            rect(a,xx,y+8,ww,h-16,LIGHT if china else shade(WOOD,1.25),BROWN)
            circle(a,xx+ww*(.8 if j==0 else .2),y+h*.5,4,BROWN)
            if china:
                for t in range(3):
                    yy=y+23+t*(h-44)/3
                    a.ellipse(xx+ww/2,yy+12,ww*.29,10,WHITE,GRAY,1)
                    line(a,xx+4,yy+24,xx+ww-4,yy+24,BROWN,2)
def shelf(a,x=49,y=59,w=222,h=201,books=False):
    rect(a,x,y,w,h,WOOD,BROWN,3);rect(a,x+10,y+8,w-20,h-16,PALE,BROWN)
    for j in range(3):
        yy=y+8+(j+1)*(h-16)/3;line(a,x+10,yy,x+w-10,yy,BROWN,6)
        if books:
            for i in range(7):
                xx=x+16+i*(w-31)/7;hh=31+(i%3)*9
                rect(a,xx,yy-hh-4,(w-38)/7,hh,[BLUE,RED,TEAL,GOLD,PURPLE][(i+j)%5],INK,1)
def cloth(a,x=64,y=80,w=192,h=167,c=CLOTH,fold=False):
    poly(a,[(x,y),(x+w,y+7),(x+w-12,y+h),(x+13,y+h-7)],c,shade(c,.65))
    for j in range(4):line(a,x+24+j*(w-48)/3,y+12,x+26+j*(w-52)/3,y+h-14,shade(c,.83),2)
    if fold:poly(a,[(x+13,y+h-7),(x+w-12,y+h),(x+w-33,y+h-40),(x+34,y+h-44)],shade(c,1.25),shade(c,.7))
def couch(a,x=48,y=105,w=224,h=141,c=PURPLE):
    rect(a,x+16,y,w-32,h*.71,c,INK,18)
    rect(a,x+7,y+h*.5,w-14,h*.36,shade(c,1.3),INK,15)
    for xx in [x,x+w-31]:rect(a,xx,y+h*.34,31,h*.51,c,INK,12)
    for xx in [x+17,x+w-17]:line(a,xx,y+h*.86,xx,y+h,BROWN,7)
    line(a,x+w/2,y+10,x+w/2,y+h*.81,shade(c,.76),2)
def pillow(a,x=65,y=103,w=190,h=116,c=CLOTH):
    rect(a,x,y,w,h,c,shade(c,.66),20);rect(a,x+9,y+9,w-18,h-18,shade(c,1.18),shade(c,.85),16)
def tv(a,x=46,y=81,w=228,h=139):
    rect(a,x,y,w,h,DARK,INK,11);rect(a,x+10,y+10,w-20,h-23,NAVY,INK,5)
    poly(a,[(x+13,y+h-16),(x+w*.31,y+h*.36),(x+w*.51,y+h-16)],TEAL,BLUE)
    circle(a,x+w*.76,y+h*.3,13,GOLD)
    line(a,x+w/2,y+h,x+w/2,y+h+21,DARK,7);rect(a,x+w*.29,y+h+20,w*.42,9,DARK)
def drapes(a,blinds=False,shade_=False):
    win(a,69,60,182,187)
    line(a,48,53,272,53,BROWN,6)
    if blinds or shade_:
        rect(a,76,65,168,16,GRAY)
        if shade_:rect(a,78,81,164,109,PALE,BROWN,1);line(a,160,190,160,221,BROWN,2);circle(a,160,223,4,BROWN)
        else:
            for i in range(10):rect(a,78,83+i*14,164,9,WHITE,GRAY,1)
            line(a,237,81,237,239,GRAY,2)
    else:
        for side in [0,1]:
            xx=49 if side==0 else 208;rect(a,xx,59,63,197,CLOTH,PURPLE,7)
            for j in range(4):line(a,xx+10+j*13,65,xx+10+j*13,249,PURPLE,2)
            rect(a,xx,156,63,10,GOLD,BROWN)
def basket(a,x=65,y=108,w=190,h=132,c=WOOD):
    poly(a,[(x,y),(x+w,y),(x+w*.84,y+h),(x+w*.16,y+h)],c,BROWN)
    for j in range(6):line(a,x+12+j*(w-24)/5,y+6,x+w*.16+7+j*(w*.68-14)/5,y+h-5,BROWN,1.5)
    for j in range(7):line(a,x+10+j*3,y+10+j*17,x+w-10-j*3,y+10+j*17,shade(c,.7),2)
    arc(a,x+w/2,y+6,w*.34,59,180,360,BROWN,6)
def broom(a,x=160,y=57,s=1,mop=False,dust=False):
    line(a,x,y,x-22*s,y+143*s,BROWN,8*s)
    if mop:
        rect(a,x-45*s,y+132*s,49*s,20*s,BLUE)
        for i in range(9):line(a,x-42*s+i*5*s,y+149*s,x-52*s+i*8*s,y+194*s,CLOTH if dust else GRAY,5*s)
    else:
        poly(a,[(x-40*s,y+135*s),(x-3*s,y+135*s),(x+12*s,y+197*s),(x-57*s,y+197*s)],GOLD,BROWN)
        for i in range(8):line(a,x-38*s+i*5*s,y+147*s,x-54*s+i*9*s,y+193*s,BROWN,1.4)
def bottle(a,x=114,y=91,w=92,h=152,c=TEAL,spray=False,label=None):
    rect(a,x,y+30,w,h-30,c,INK,15)
    rect(a,x+w*.30,y+8,w*.4,26,shade(c,.72))
    if spray:
        poly(a,[(x+w*.2,y+9),(x+w*.86,y+9),(x+w*.92,y+23),(x+w*.51,y+24),(x+w*.39,y+42),(x+w*.24,y+39),(x+w*.29,y+21)],DARK)
    else:rect(a,x+w*.27,y,w*.46,18,DARK)
    rect(a,x+9,y+h*.46,w-18,h*.33,WHITE,GRAY)
    if label:a.text(label,x+w/2,y+h*.62,15,BLUE,max_width=w-24)
    else:circle(a,x+w/2,y+h*.61,12,BLUE)
def tool(a,k,x=160,y=62,s=1):
    # Tools are defined in a canonical upright pose.
    if k in ("rake","shovel","trowel","duster","mower","clippers","shears","squeegee","brush","ladder","blower"):
        pass
    if k=="rake":
        line(a,x,y,x,y+146*s,BROWN,7*s);line(a,x-53*s,y+143*s,x+53*s,y+143*s,GRAY,8*s)
        for i in range(9):line(a,x-49*s+i*12*s,y+144*s,x-49*s+i*12*s,y+182*s,GRAY,4*s)
    elif k in ("shovel","trowel"):
        h=121*s if k=="shovel" else 66*s
        line(a,x,y,x,y+h,BROWN,11*s)
        poly(a,[(x-39*s,y+h),(x+39*s,y+h),(x+30*s,y+h+48*s),(x,y+h+72*s),(x-30*s,y+h+48*s)],SILVER)
        line(a,x,y+h+3*s,x,y+h+57*s,GRAY,2)
        if k=="shovel":arc(a,x,y+2*s,18*s,17*s,180,360,BROWN,6)
    elif k in ("clippers","shears"):
        for side in [-1,1]:
            line(a,x+side*34*s,y+166*s,x,y+94*s,BROWN,13*s)
            poly(a,[(x,y+95*s),(x+side*13*s,y+85*s),(x+side*39*s,y),(x+side*5*s,y+66*s)],SILVER)
        circle(a,x,y+95*s,7*s,GRAY)
    elif k=="duster":
        line(a,x,y+67*s,x,y+194*s,BROWN,9*s)
        for i in range(9):
            xx=x+(i%3-1)*20*s;yy=y+(i//3)*24*s
            a.ellipse(xx,yy+15*s,23*s,33*s,CLOTH,PURPLE,1)
    elif k=="squeegee":
        line(a,x,y+32*s,x,y+186*s,BLUE,11*s);rect(a,x-65*s,y,130*s,23*s,DARK);rect(a,x-60*s,y+20*s,120*s,6*s,GRAY)
    elif k=="brush":
        rect(a,x-69*s,y+52*s,138*s,48*s,WOOD,BROWN,14)
        for i in range(13):line(a,x-63*s+i*10*s,y+99*s,x-63*s+i*10*s,y+132*s,GRAY,4*s)
        arc(a,x,y+50*s,30*s,30*s,180,360,BROWN,9*s)
    elif k=="ladder":
        ladder(a,x-45*s,y,90*s,193*s);line(a,x-45*s,y,x-90*s,y+193*s,GRAY,6);line(a,x+45*s,y,x+90*s,y+193*s,GRAY,6)
    elif k=="blower":
        rect(a,x-87*s,y+64*s,82*s,58*s,ORANGE)
        arc(a,x-47*s,y+64*s,23*s,23*s,180,360,INK,7)
        poly(a,[(x-9*s,y+75*s),(x+100*s,y+102*s),(x+100*s,y+125*s),(x-9*s,y+116*s)],DARK)
    elif k=="mower":
        rect(a,x-73*s,y+110*s,145*s,50*s,RED)
        for xx in [x-47*s,x+48*s]:circle(a,xx,y+160*s,18*s,DARK);circle(a,xx,y+160*s,8*s,GRAY)
        line(a,x+42*s,y+111*s,x+89*s,y+20*s,GRAY,7);line(a,x+89*s,y+20*s,x+53*s,y+10*s,INK,8)
    else:raise ValueError(k)
def pail(a,x=160,y=158,r=63,c=BLUE):
    poly(a,[(x-r,y-39),(x+r,y-39),(x+r*.76,y+76),(x-r*.76,y+76)],c)
    a.ellipse(x,y-39,r,16,shade(c,1.35),INK,1.5);arc(a,x,y-39,r*.8,53,180,360,GRAY,4)
def roll(a,x=160,y=144,w=105,h=133,c=WHITE):
    rect(a,x-w/2,y-h/2,w,h,c,GRAY,8)
    a.ellipse(x,y-h/2,w/2,17,c,GRAY,1.5);a.ellipse(x,y-h/2,w*.22,8,BROWN,GRAY,1)
    a.ellipse(x,y+h/2,w/2,12,c,GRAY,1)
    poly(a,[(x+w/2-5,y-30),(x+w/2+47,y-19),(x+w/2+47,y+h/2),(x+w/2-5,y+h/2-5)],c,GRAY)
def lock(a,x=160,y=141,s=1,dead=False):
    if dead:
        rect(a,x-73*s,y-40*s,146*s,80*s,SILVER)
        circle(a,x-26*s,y,23*s,DARK);rect(a,x-29*s,y-8*s,6*s,16*s,WHITE)
        rect(a,x+39*s,y-15*s,65*s,30*s,GOLD)
    else:
        arc(a,x,y-29*s,38*s,42*s,180,360,GRAY,12*s)
        rect(a,x-51*s,y-28*s,102*s,100*s,GOLD,BROWN,11)
        circle(a,x,y+9*s,10*s,DARK);rect(a,x-4*s,y+10*s,8*s,23*s,DARK)
def detector(a,x=160,y=150,s=1):
    a.ellipse(x,y+11*s,88*s,43*s,GRAY,INK,1.5)
    a.ellipse(x,y,88*s,43*s,WHITE,GRAY,2)
    for i in range(7):line(a,x-52*s+i*17*s,y-9*s,x-52*s+i*17*s,y+12*s,GRAY,3*s)
    circle(a,x,y+26*s,5*s,RED)
def room(a):
    rect(a,32,44,256,217,LIGHT,GRAY,9);rect(a,35,205,250,53,PALE,GRAY,2)
    line(a,35,205,285,205,GRAY,2)
def exterior(a):
    landscape(a)
def focus_floor(a,n):
    exterior(a);building(a,85,56,150,192,4,3,PALE)
    y=56+(4-n)*(192-25)/4+4
    rect(a,81,y,158,39,None,RED,1)
    a.text(str(n),56,y+20,25,RED);arrow(a,65,y+20,81,y+20)
def apartments(a,k):
    if k in ["floor1","floor2","floor3","floor4"]:focus_floor(a,int(k[-1]));return
    if k in ("roofgarden","playground","escape","parking","pool","balcony","court","alley"):
        exterior(a)
        if k=="roofgarden":
            building(a,75,108,170,141,3,3,PALE)
            rect(a,66,97,188,14,WOOD)
            for xx in [103,160,217]:plant(a,xx,65,.44,True)
        elif k=="playground":
            for xx in [70,167]:line(a,xx,92,xx-21,232,RED,7);line(a,xx,92,xx+21,232,RED,7)
            line(a,67,92,170,92,RED,7)
            for xx in [96,144]:line(a,xx,96,xx,171,GRAY,2)
            rect(a,91,170,58,12,BLUE)
            poly(a,[(190,131),(218,131),(272,231),(244,231)],GOLD,BROWN);ladder(a,176,133,26,99)
        elif k=="escape":
            building(a,51,59,161,184,5,3,PALE)
            for j in range(4):
                y=88+j*36;rect(a,193,y,81,9,DARK);line(a,193,y-17,274,y-17,DARK,3)
                if j<3:line(a,202,y+7,263,y+36,GRAY,6)
        elif k=="parking":
            rect(a,37,103,246,148,GRAY)
            for xx in [43,120,198,277]:line(a,xx,105,xx,249,WHITE,3)
            vehicle(a,122,148,73,52,BLUE);rect(a,42,109,78,139,None,GOLD,1);a.text("P",78,177,38,WHITE)
        elif k=="pool":
            rect(a,45,102,230,137,WATER,BLUE,18)
            for j in range(4):arc(a,160,127+j*29,87,7,0,180,WHITE,2)
            ladder(a,65,84,28,62);circle(a,219,151,23,GOLD);circle(a,219,151,12,WATER)
        elif k=="balcony":
            building(a,79,58,162,190,3,3,PALE);rect(a,65,137,190,12,WOOD)
            for xx in range(76,251,19):line(a,xx,109,xx,142,GRAY,4)
            line(a,66,109,255,109,DARK,5);plant(a,223,91,.48,True)
        elif k=="court":
            building(a,40,62,71,160,5,2,PALE);building(a,209,62,71,160,5,2,PALE)
            a.ellipse(160,219,52,29,WATER,BLUE,1.5);tree(a,135,187,.55);tree(a,183,187,.55)
        else:
            building(a,35,62,79,192,5,2,GRAY);building(a,208,62,79,192,5,2,WOOD)
            poly(a,[(114,123),(208,123),(269,262),(51,262)],GRAY,INK)
            line(a,161,143,161,250,WHITE,2)
        return
    a.panel()
    if k=="security":
        rect(a,65,76,150,111,DARK);rect(a,77,88,126,78,LIGHT);home(a,111,105,.8);circle(a,183,104,5,RED)
        rect(a,220,125,47,102,SILVER);circle(a,243,145,10,DARK)
        for j in range(9):circle(a,232+j%3*10,169+j//3*14,3,GRAY)
    elif k in ("doorman","manager","neighbor","landlord","tenant"):
        person(a,91,122,38,BLUE);person(a,229,122,38,PURPLE,skin=SKIN)
        if k=="doorman":door(a,128,66,63,172);a.box(57,78,69,15,4,NAVY,INK,1)
        elif k=="neighbor":door(a,48,184,64,63);door(a,210,184,64,63);arm(a,116,174,146,142);arm(a,202,174,174,142)
        else:
            desk(a,47,204,226,48);key(a,139,192,.65)
            sign(a,74,55,172,28,{"manager":"MANAGER","landlord":"OWNER","tenant":"TENANT"}[k])
            if k=="tenant":bag(a,208,217,54,36)
    elif k=="vacancy":sign(a,48,89,224,91,"VACANCY");building(a,111,190,98,65,2,2,PALE)
    elif k=="gate":
        for xx in [49,271]:rect(a,xx-9,67,18,185,WOOD,BROWN)
        for xx in range(65,271,20):line(a,xx,91,xx,246,DARK,5)
        for yy in [93,174,245]:line(a,63,yy,267,yy,DARK,5)
        lock(a,160,175,.39)
    elif k=="locker":
        for j in range(3):
            rect(a,46+j*77,65,72,183,GRAY)
            for t in range(4):line(a,55+j*77,87+t*7,99+j*77,87+t*7,INK,2)
            circle(a,100+j*77,163,6,GOLD)
    elif k=="ac":
        rect(a,49,92,222,92,WHITE,GRAY,14)
        rect(a,61,143,198,26,DARK)
        for j in range(4):line(a,65,149+j*5,255,149+j*5,GRAY,2)
        for j in range(3):arc(a,102+j*57,188,16,40,0,90,BLUE,3)
    elif k=="trash":bin_(a,c=GREEN)
    elif k=="exit":door(a,88,90,144,161,NAVY);sign(a,95,53,130,28,"EXIT");arrow(a,143,169,204,169)
    elif k=="chute":rect(a,73,57,174,202,GRAY);rect(a,93,99,134,88,DARK);poly(a,[(93,188),(227,188),(206,222),(114,222)],SILVER);arrow(a,160,65,160,123)
    elif k=="smoke":detector(a)
    elif k in ("stairway","stairs"):steps(a);line(a,70,152,260,58,WOOD,8) if k=="stairway" else arrow(a,62,222,258,90)
    elif k in ("peephole","chain","deadbolt","knob"):
        door(a,63,53,194,207)
        if k=="peephole":circle(a,160,111,22,GOLD);circle(a,160,111,10,DARK);arrow(a,234,78,182,100)
        elif k=="chain":
            rect(a,98,109,24,63,SILVER);rect(a,192,111,34,52,SILVER)
            for j in range(7):a.ellipse(123+j*11,145+15*math.sin(j*math.pi/6),9,5,None,GRAY,3)
        elif k=="deadbolt":lock(a,160,144,.74,True)
        else:circle(a,160,157,36,GOLD,BROWN);circle(a,160,157,24,shade(GOLD,1.22),BROWN)
    elif k=="key":key(a,83,158,1.55)
    elif k=="elevator":
        rect(a,57,52,206,207,DARK);rect(a,73,81,170,174,SILVER);line(a,158,81,158,255,INK,3);sign(a,129,56,61,21,"3",BLUE)
        for i in range(2):circle(a,254,139+i*23,7,GOLD)
    elif k=="mailboxes":
        for j in range(4):
            for i in range(3):
                x=44+i*78;y=58+j*48;rect(a,x,y,74,44,SILVER)
                a.text(str(j*3+i+1),x+20,y+16,12,INK);circle(a,x+56,y+24,4,DARK)
    elif k=="intercom":
        rect(a,91,65,138,183,SILVER)
        for j in range(8):line(a,109,81+j*8,211,81+j*8,GRAY,3)
        circle(a,160,200,20,BLUE);a.text("CALL",160,236,14,INK)
    else:raise ValueError(k)
def houseparts(a,k):
    if k=="floorplan":
        a.panel();rect(a,51,55,218,205,WHITE,INK,1)
        for p in [(51,145,269,145),(160,55,160,145),(125,145,125,260),(205,145,205,260)]:line(a,*p,INK,6)
        for x,y in [(75,79),(179,79),(65,175),(145,175),(218,175)]:rect(a,x,y,40,28,LIGHT,GRAY)
        a.text("PLAN",160,248,14,BLUE);return
    if k in ("backyard","frontyard","driveway","garage","walk","deck","roof","chimney","gutter","antenna"):
        exterior(a);house(a,65,79,180,147)
        if k=="backyard":fence(a,39,170,242,86);plant(a,80,147,.65,True)
        elif k=="frontyard":rect(a,37,227,246,32,GREEN);forbidden=False;arrow(a,160,207,160,243)
        elif k=="driveway":
            poly(a,[(190,197),(244,197),(278,261),(146,261)],GRAY);vehicle(a,169,203,94,38,BLUE)
        elif k=="garage":
            rect(a,39,138,106,94,PALE,BROWN);rect(a,47,162,90,70,GRAY);arrow(a,62,108,88,156)
        elif k=="walk":poly(a,[(136,222),(184,222),(198,263),(122,263)],GRAY);arrow(a,102,249,143,241)
        elif k=="deck":
            rect(a,45,204,230,48,WOOD,BROWN)
            for j in range(9):line(a,50+j*27,206,50+j*27,250,BROWN,1)
            fence(a,43,178,233,46)
        elif k=="roof":poly(a,[(49,115),(155,61),(261,115)],RED,BROWN);arrow(a,255,57,203,85)
        elif k=="chimney":rect(a,203,51,26,58,WOOD,BROWN);forbidden=False;arrow(a,266,68,229,68)
        elif k=="gutter":line(a,51,119,259,119,GRAY,9);line(a,254,119,254,225,GRAY,8);arrow(a,271,75,258,111)
        else:line(a,160,40,160,102,GRAY,5);line(a,115,50,205,50,GRAY,5);line(a,127,65,193,65,GRAY,4);arrow(a,240,46,201,51)
        return
    a.panel()
    if k=="fence":fence(a)
    elif k=="mailbox":mailbox(a,94,91,1.2)
    elif k=="garage_door":
        rect(a,49,67,222,192,WOOD,BROWN);rect(a,61,83,198,173,SILVER)
        for i in range(6):line(a,62,96+i*28,258,96+i*28,GRAY,2)
    elif k in ("screen","storm","frontdoor"):
        door(a,88,55,144,204,BLUE if k=="frontdoor" else WOOD)
        if k=="screen":
            rect(a,100,67,120,129,GRAY)
            for i in range(13):line(a,104+i*9,69,104+i*9,193,DARK,1)
            for i in range(14):line(a,102,71+i*9,218,71+i*9,DARK,1)
        elif k=="storm":rect(a,100,67,120,152,WATER,GRAY);line(a,102,190,218,70,WHITE,3)
    elif k=="porchlight":
        rect(a,143,54,34,37,GRAY);poly(a,[(115,91),(205,91),(190,202),(130,202)],GOLD,BROWN);line(a,128,94,142,198,BROWN,5);line(a,192,94,178,198,BROWN,5);circle(a,160,146,17,WHITE)
    elif k=="bell":
        rect(a,104,58,112,200,WOOD,BROWN,9);rect(a,132,94,56,127,SILVER);circle(a,160,159,17,BLUE);forbidden=False;arrow(a,246,161,182,161)
    elif k=="steps":steps(a)
    elif k=="window":win(a,63,58,194,196)
    elif k=="shutter":win(a,101,63,118,190)
    else:raise ValueError(k)
    if k=="shutter":
        for x in [43,222]:
            rect(a,x,63,55,190,TEAL)
            for i in range(12):line(a,x+6,75+i*14,x+49,75+i*14,shade(TEAL,.65),2)
def yard(a,k):
    a.panel()
    if k=="hedge":hedge(a)
    elif k=="hammock":
        for xx in [55,265]:line(a,xx,63,xx,250,BROWN,12)
        poly(a,[(62,101),(160,165),(258,101),(221,188),(160,214),(99,188)],CLOTH,PURPLE)
        for j in range(5):arc(a,160,100,95-j*10,90+j*3,18,162,PURPLE,1.5)
    elif k=="garbage":bin_(a,c=GRAY)
    elif k=="blower":tool(a,"blower")
    elif k=="patiofurniture":
        chair(a,44,122,66,120);chair(a,210,122,66,120);desk(a,115,157,90,72)
    elif k=="patio":
        exterior(a);poly(a,[(75,114),(250,114),(287,252),(35,252)],PALE,BROWN)
        for i in range(4):line(a,62-i*7,147+i*32,261+i*7,147+i*32,BROWN,2)
        for i in range(5):line(a,75+i*44,114,35+i*63,252,BROWN,2)
    elif k=="grill":
        a.ellipse(160,137,82,50,DARK,INK,2);a.ellipse(160,114,82,27,GRAY,INK,2);rect(a,138,76,44,14,DARK)
        for xx in [112,208]:line(a,xx,170,xx,247,GRAY,7)
        for i in range(6):line(a,92,113+i*5,229,113+i*5,INK,2)
    elif k=="sprinkler":
        rect(a,106,211,108,20,TEAL);rect(a,151,180,18,35,BLUE)
        for j in range(5):
            for side in [-1,1]:arc(a,160+side*(28+j*8),171-j*13,29+j*8,37+j*8,200 if side==1 else 180,330 if side==1 else 340,BLUE,2)
    elif k=="hose":
        for i in range(4):a.ellipse(155,175,91-i*13,59-i*9,None,TEAL,7)
        line(a,222,135,249,91,TEAL,8);rect(a,240,73,29,20,GRAY)
    elif k=="compost":
        poly(a,[(45,234),(78,183),(108,193),(148,130),(199,161),(226,155),(277,234)],BROWN)
        for i in range(18):a.ellipse(70+(i*47)%190,177+(i*23)%52,12,5,[GREEN,GOLD,ORANGE,WOOD][i%4],BROWN,1)
    elif k in ("rake","clippers","shovel","trowel","shears","mower"):
        if k=="shears":tool(a,k,160,90,.83)
        else:tool(a,k)
    elif k=="wheelbarrow":
        poly(a,[(53,112),(226,112),(202,193),(85,193)],TEAL)
        line(a,199,181,270,97,GRAY,7);line(a,88,185,51,244,GRAY,7);circle(a,99,228,28,DARK);circle(a,99,228,12,GRAY)
    elif k=="wateringcan":
        rect(a,88,121,126,111,BLUE,INK,15);arc(a,214,171,40,47,270,450,BLUE,10)
        poly(a,[(88,143),(35,92),(27,111),(88,181)],BLUE)
        rect(a,25,86,29,20,GRAY);arc(a,151,121,32,27,180,360,BLUE,8)
    elif k=="flowerpot":poly(a,[(72,89),(248,89),(218,246),(102,246)],ORANGE,BROWN);a.ellipse(160,89,88,18,BROWN,INK,1.5);rect(a,65,86,190,25,ORANGE,BROWN)
    elif k=="flower":plant(a,160,143,1.38,True,False)
    elif k=="bush":
        for x,y,r in [(86,192,45),(131,145,58),(189,148,60),(232,192,43)]:circle(a,x,y,r,LEAF,TEAL)
    elif k=="lawn":
        exterior(a);rect(a,36,124,248,136,GREEN)
        for i in range(55):
            x=43+(i*47)%232;y=138+(i*29)%115
            line(a,x,y,x-3,y-8,TEAL,1);line(a,x,y,x+4,y-7,TEAL,1)
    elif k.startswith("act_"):
        exterior(a);figure(a,91,253,170,shirtcol=BLUE)
        q=k[4:]
        if q=="weed":plant(a,224,170,.9,True,False);tool(a,"trowel",176,141,.45);arrow(a,155,202,191,225)
        elif q=="water":plant(a,227,150,.84,True);rect(a,140,160,63,45,BLUE);poly(a,[(202,167),(230,188),(221,198),(200,180)],BLUE);drop(a,232,205,.8)
        elif q=="mow":tool(a,"mower",201,104,.72)
        elif q=="plant":tree(a,230,246,1.2);tool(a,"shovel",172,141,.57)
        elif q=="trim":hedge(a,171,132,101,106);tool(a,"clippers",159,93,.56)
        elif q=="rake":
            tool(a,"rake",208,89,.77)
            for j in range(12):a.ellipse(158+j%4*28,229+j//4*10,12,5,ORANGE,BROWN,1)
    else:raise ValueError(k)
def kitchen(a,k):
    a.panel()
    if k=="cabinet":cabinet(a)
    elif k=="towels":roll(a,w=119,h=159)
    elif k=="drainer":
        rect(a,51,143,218,99,SILVER)
        for j in range(6):
            a.ellipse(81+j*28,148,14,67,WHITE,GRAY,1.4)
            line(a,81+j*28,211,81+j*28,238,GRAY,2)
    elif k=="dishwasher":appliance(a,71,54,178,207,WHITE);a.ellipse(160,159,55,30,LIGHT,GRAY,1);forbidden=False
    elif k=="disposal":
        sink(a,49,101,222,63);rect(a,129,161,62,84,DARK);rect(a,146,235,28,21,GRAY);arrow(a,232,211,191,211)
    elif k=="sink":sink(a)
    elif k=="toaster":
        rect(a,58,117,204,116,SILVER,INK,18)
        for xx in [111,208]:rect(a,xx-33,113,66,12,DARK);rect(a,xx-27,76,54,48,GOLD,BROWN,10)
        circle(a,231,198,12,DARK);rect(a,249,145,15,9,DARK)
    elif k=="shelf":shelf(a)
    elif k=="fridge":fridge(a)
    elif k=="freezer":fridge(a,True)
    elif k=="coffee":
        rect(a,87,60,146,184,DARK);rect(a,101,80,118,44,GRAY);rect(a,104,129,112,91,LIGHT)
        pot(a,127,151,69,61,BROWN,False);rect(a,99,221,122,16,GRAY)
    elif k=="blender":
        rect(a,106,190,108,62,BLUE);circle(a,160,220,15,DARK)
        poly(a,[(107,70),(213,70),(197,187),(123,187)],WATER,GRAY);rect(a,102,62,116,14,DARK);arc(a,211,124,30,40,270,450,GRAY,5)
        poly(a,[(124,157),(198,157),(193,184),(129,184)],ORANGE)
    elif k in ("microwave","toasteroven"):
        appliance(a,42,93,236,145,GRAY,True)
        if k=="microwave":rect(a,223,132,45,87,GRAY);forbidden=False
        else:
            for yy in [163,196]:line(a,61,yy,259,yy,GRAY,3)
    elif k=="pot":pot(a)
    elif k=="kettle":
        circle(a,160,165,72,SILVER);arc(a,160,98,41,42,180,360,DARK,11);poly(a,[(95,156),(42,93),(32,107),(93,193)],SILVER);rect(a,139,84,42,13,DARK)
    elif k in ("stove","oven","broiler","burner"):
        if k=="burner":
            for rr in [78,58,37,19]:a.ellipse(160,157,rr,rr,None,DARK,7)
            for i in range(8):
                t=i*math.pi/4;x=160+43*math.cos(t);y=157+43*math.sin(t)
                a.ellipse(x,y,6,10,BLUE,RED,1)
        else:
            appliance(a,63,69,194,186,WHITE,True)
            for xx in [114,206]:a.ellipse(xx,71,35,10,DARK,GRAY,1)
            if k=="broiler":
                line(a,85,133,235,133,RED,6);forbidden=False
                for j in range(5):line(a,87+j*28,137,87+j*28,149,ORANGE,2)
            if k=="oven":rect(a,91,144,138,77,None,RED)
    elif k=="counter":rect(a,43,134,234,109,WOOD,BROWN);rect(a,36,119,248,21,SILVER);forbidden=False
    elif k=="drawer":cabinet(a,56,88,208,145,False,2);poly(a,[(70,130),(250,130),(276,167),(96,167)],PALE,BROWN);rect(a,96,167,180,36,WOOD,BROWN);line(a,148,186,219,186,BROWN,6)
    elif k=="pan":pan(a)
    elif k=="mixer":
        rect(a,56,85,170,73,BLUE,INK,24);arc(a,126,85,44,26,180,360,BLUE,10)
        for xx in [133,188]:line(a,xx,155,xx,209,GRAY,5);a.ellipse(xx,214,15,25,None,GRAY,3)
        bowl(a,161,241,64)
    elif k=="processor":
        rect(a,104,188,112,65,BLUE);circle(a,160,219,12,DARK)
        rect(a,98,90,124,101,WATER,GRAY,8);rect(a,94,82,132,16,DARK);rect(a,141,52,36,31,GRAY);line(a,160,109,160,177,GRAY,5);line(a,126,158,193,169,GRAY,6)
    elif k=="board":rect(a,48,74,224,178,WOOD,BROWN,18);circle(a,245,100,9,PALE,BROWN);forbidden=False
    elif k=="opener":
        rect(a,106,58,108,194,GRAY);rect(a,124,79,72,32,DARK);rect(a,132,121,60,92,SILVER);a.ellipse(162,121,30,9,SILVER,INK,1);circle(a,177,112,13,DARK)
    else:raise ValueError(k)
    if k=="microwave":
        for j in range(6):circle(a,235+j%2*17,145+j//2*18,4,INK)
    if k=="dishwasher":
        for j in range(5):a.ellipse(115+j*22,159,10,23,WHITE,GRAY,1)
    if k=="counter":
        for xx in [120,200]:line(a,xx,142,xx,242,BROWN,2)
    if k=="board":
        for j in range(5):line(a,63,103+j*26,254,103+j*26,shade(WOOD,.85),1)
