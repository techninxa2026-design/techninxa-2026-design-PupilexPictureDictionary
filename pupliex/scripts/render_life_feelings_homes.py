"""Original flat 2D educational candidate images for five everyday topics.
Source identities were independently calculated from the corrected corpus.
The private corpus and book illustrations are not included.
"""
import json, hashlib, math
from PIL import Image
from render_numeric_vocabulary import Art, shade, INK, WHITE, BLUE, TEAL, RED, GOLD, GRAY, PALE, LIGHT, WOOD, BROWN, FOLDER, MANIFEST
from render_time_calendar_money_shopping import sun, moon, home, heart, star, gift, bag, bill, card, price_tag, clock, person, arm, SKIN, PURPLE, PINK, NAVY, GREEN, ORANGE, SILVER
from render_people_routines import face, figure, baby, bed, desk, laptop, book, plate, mug, school, vehicle, chair, SKINS
HAIR="#49332a"
def line(a,p,c=INK,w=2):a.line(p,c,w)
def bubble(a,x,y,w,h,c=WHITE):
    a.box(x,y,w,h,12,c,GRAY,1.5)
    a.poly([(x+17,y+h-1),(x+8,y+h+12),(x+37,y+h-1)],c,GRAY,1.2)
    a.line([(x+18,y+h-1),(x+35,y+h-1)],c,2)
def key(a,x,y,s=1):
    a.ellipse(x,y,19*s,19*s,GOLD,BROWN,2)
    a.ellipse(x,y,8*s,8*s,WHITE,BROWN,1.5)
    a.box(x+16*s,y-5*s,73*s,11*s,2,GOLD,BROWN,1.5)
    a.box(x+63*s,y+4*s,10*s,12*s,1,GOLD,BROWN,1.5)
    a.box(x+81*s,y+4*s,8*s,9*s,1,GOLD,BROWN,1.5)
def sign(a,x,y,w,h,label,color=TEAL):
    a.box(x,y,w,h,6,color,INK,1.5);a.text(label,x+w/2,y+h/2,min(22,h*.52),WHITE,max_width=w-10)
def docs(a,k):
    a.shadow()
    titles={"birth_doc":"BIRTH CERTIFICATE","diploma_doc":"DIPLOMA","residency_doc":"RESIDENT CARD","license_doc":"DRIVER LICENSE","security_doc":"SOCIAL SECURITY","naturalization_doc":"NATURALIZATION","degree_doc":"COLLEGE DEGREE","marriage_doc":"MARRIAGE LICENSE"}
    if k=="passport":
        a.box(77,48,166,221,9,NAVY,INK,3);a.text("PASSPORT",160,88,20,GOLD)
        a.ellipse(160,155,36,36,None,GOLD,2);a.ellipse(160,155,18,36,None,GOLD,1.5);line(a,[(124,155),(196,155)],GOLD,1.5);line(a,[(131,140),(189,140)],GOLD,1.5);line(a,[(131,170),(189,170)],GOLD,1.5)
        a.text("SAMPLE",160,221,15,GOLD);return
    if k in ("residency_doc","license_doc","security_doc"):
        color={"residency_doc":"#bce0c1","license_doc":"#e9d6a9","security_doc":"#bcd9f5"}[k]
        a.box(36,91,248,148,12,color,GRAY,2)
        a.box(41,96,238,31,5,TEAL if k=="residency_doc" else BLUE)
        a.text(titles[k],160,111,17,WHITE,max_width=226)
        if k!="security_doc":
            a.box(51,142,72,73,4,WHITE,GRAY,1);person(a,87,166,16,BLUE)
            for j in range(4):line(a,[(139,150+j*17),(263,150+j*17)],GRAY,2)
        else:
            a.text("000 - 00 - 0000",160,172,23,NAVY)
            line(a,[(61,190),(259,190)],BLUE,1.5)
        a.text("FICTIONAL SAMPLE",160,229,10,NAVY);return
    a.box(44,43,232,231,7,WHITE,BROWN,2);a.box(52,51,216,215,4,None,GOLD,2)
    a.text(titles[k],160,78,21,BLUE,max_width=194)
    for j in range(5):line(a,[(73,111+j*20),(247,111+j*20)],GRAY,1.4)
    a.ellipse(230,229,22,22,GOLD,BROWN,1.5)
    star(a,230,229,12,BROWN);a.text("SAMPLE",120,242,14,GRAY)
    if k=="birth_doc":baby(a,105,173,.64)
    elif k=="marriage_doc":heart(a,105,180,20,PINK)
    else:
        a.poly([(92,205),(105,249),(117,232),(127,248),(139,205)],RED,BROWN,1)
        a.ellipse(115,202,19,19,GOLD,BROWN,1);star(a,115,202,12,BROWN)
def plane(a,x,y,s=1):
    q=[(0,16),(69,9),(88,-22),(102,-22),(95,10),(134,14),(146,23),(134,29),(96,29),(103,61),(89,61),(69,30),(18,31),(0,24)]
    a.poly([(x+u*s,y+v*s) for u,v in q],WHITE,BLUE,2)
    for j in range(5):a.ellipse(x+(28+j*12)*s,y+20*s,2.5*s,2.5*s,BLUE)
def mortar(a,x,y,s=1):
    a.box(x-29*s,y,w=58*s,h=28*s,r=5*s,fill=NAVY,edge=INK)
    a.poly([(x-56*s,y-6*s),(x,y-29*s),(x+56*s,y-6*s),(x,y+18*s)],NAVY,INK,2)
    line(a,[(x,y-6*s),(x+43*s,y+4*s),(x+43*s,y+39*s)],GOLD,2.5)
    a.box(x+39*s,y+34*s,8*s,16*s,2*s,GOLD,BROWN,1)
def scroll(a,x,y,w,h):
    a.box(x,y,w,h,5,WHITE,BROWN,2);a.ellipse(x+3,y+h/2,6,h/2,PALE,BROWN,1);a.ellipse(x+w-3,y+h/2,6,h/2,PALE,BROWN,1)
    a.box(x+w*.48,y-1,w*.10,h+2,2,RED,BROWN,1)
    a.poly([(x+w*.53,y+h),(x+w*.42,y+h+18),(x+w*.53,y+h+13),(x+w*.64,y+h+18)],RED,BROWN,1)
def graduate(a,x,y,r=35,skin=SKIN):
    a.poly([(x-r*.7,y+r*.8),(x-r*1.5,y+r*2),(x+r*1.5,y+r*2),(x+r*.7,y+r*.8)],NAVY,INK,1.8)
    a.poly([(x-r*.46,y+r*.86),(x,y+r*1.55),(x+r*.46,y+r*.86),(x+r*.23,y+r*.75),(x,y+r*1.15),(x-r*.23,y+r*.75)],GOLD)
    a.ellipse(x,y,r,r*1.05,skin,INK,1.5)
    for side in [-1,1]:a.ellipse(x+side*r*.33,y,r*.075,r*.09,INK)
    line(a,[(x-r*.2,y+r*.43),(x,y+r*.53),(x+r*.2,y+r*.43)],BROWN,1.5)
    mortar(a,x,y-r*.86,r/47)
def life(a,k):
    if k.endswith("_doc") or k=="passport":docs(a,k);return
    a.panel()
    if k=="born":
        a.box(47,145,226,95,10,LIGHT,GRAY,2);baby(a,160,128,1.24)
        for x in [62,258]:line(a,[(x,240),(x,257)],GRAY,6)
        a.text("NEWBORN",160,72,17,BLUE)
    elif k in ("school","college"):
        school(a,128,53,146);figure(a,78,252,127 if k=="school" else 173,shirtcol=ORANGE if k=="school" else BLUE)
        bag(a,103,190,42,48,TEAL)
        if k=="college":sign(a,143,196,127,27,"COLLEGE")
        else:a.arrow(102,116,146,126)
    elif k in ("immigrate","travel"):
        plane(a,72,62,1.15)
        a.box(38,164,244,89,10,LIGHT,GRAY,1)
        home(a,48,170,.72);home(a,218,170,.72)
        a.arrow(109,194,211,194,TEAL)
        if k=="immigrate":
            a.box(130,211,51,37,3,NAVY,INK,1);a.text("VISA",155,229,12,WHITE)
        else:
            bag(a,125,211,64,35,ORANGE);sun(a,253,112,13)
    elif k=="graduate":
        graduate(a,151,126,47);scroll(a,110,218,100,24);star(a,62,85,13);star(a,260,95,14)
    elif k=="drive":
        vehicle(a,46,183,228,64,BLUE)
        a.ellipse(158,117,53,53,None,INK,8);a.ellipse(158,117,16,16,GRAY,INK,2)
        for q in [-math.pi/2,math.pi/6,math.pi*5/6]:line(a,[(158,117),(158+45*math.cos(q),117+45*math.sin(q))],INK,5)
        sign(a,205,54,61,29,"L",TEAL)
    elif k=="army":
        figure(a,160,252,190,shirtcol="#6d8157",hair=HAIR)
        a.box(130,61,60,19,5,"#6d8157",INK,1);a.box(137,175,45,12,2,BROWN)
        for j in range(4):a.box(205,92+j*19,49,14,3,"#8d9e70",GRAY,1)
        star(a,229,71,16,GOLD)
    elif k=="job":
        person(a,81,116,32,BLUE);person(a,239,116,32,TEAL)
        desk(a,40,200,240,53)
        a.box(106,169,106,57,5,WHITE,GRAY,1.5);a.text("JOB OFFER",159,184,14,BLUE)
        line(a,[(118,205),(201,205)],GRAY,1);arm(a,105,157,139,193);arm(a,215,158,181,193)
    elif k=="citizen":
        figure(a,95,254,185,shirtcol=BLUE)
        a.box(160,73,110,131,5,WHITE,GOLD,2)
        a.text("CITIZEN",215,95,15,BLUE);a.ellipse(215,158,20,20,GOLD,BROWN,1);star(a,215,158,13,BROWN)
        a.arrow(146,209,203,228)
    elif k in ("love","marry"):
        person(a,93,132,35,TEAL);person(a,227,132,35,PURPLE)
        arm(a,117,179,154,201);arm(a,203,179,166,201)
        heart(a,160,83,28,PINK)
        if k=="marry":
            a.ellipse(145,238,23,21,None,GOLD,5);a.ellipse(176,238,23,21,None,GOLD,5)
        else:star(a,160,239,18,GOLD)
    elif k in ("rent","buyhome"):
        home(a,92,72,1.9)
        sign(a,59,215,103,30,"FOR RENT" if k=="rent" else "SOLD",TEAL if k=="rent" else BLUE)
        key(a,193,226,.85)
    elif k in ("newbaby","grandchild"):
        face(a,79,112,31,"short","#a6aab0" if k=="grandchild" else HAIR,SKIN,BLUE,old=k=="grandchild")
        face(a,240,112,31,"shoulder","#a6aab0" if k=="grandchild" else HAIR,SKINS[1],PURPLE,old=k=="grandchild")
        baby(a,160,173,.95);arm(a,105,154,132,191);arm(a,215,154,188,191)
        heart(a,160,75,20)
    elif k=="move":
        vehicle(a,48,183,225,63,ORANGE,True);a.box(61,192,139,39,5,PALE,INK,1)
        for j in range(3):a.cube(57+j*76,75+j%2*17,46,WOOD)
        a.arrow(109,145,230,145)
    elif k=="death":
        a.box(43,55,234,204,11,"#e1e9ed",GRAY,1)
        a.box(110,93,100,137,22,GRAY,INK,2);a.text("In memory",160,138,15,WHITE);a.text("1940–2020",160,163,13,WHITE)
        a.box(75,226,170,21,4,"#a9ba97",GRAY,1.5)
        for i in range(5):
            x=103+i*28;line(a,[(x,237),(x,211)],TEAL,2);a.ellipse(x,209,7,6,PINK)
    else:raise ValueError(k)

def expression(a,k):
    # Distinct eyes, eyebrows, mouth and contextual objects communicate each emotion.
    a.panel()
    x,y,r=139,132,63; skin=SKIN
    col=BLUE if k in ("cold","sad","lonely","homesick","sleepy","tired") else TEAL
    a.ellipse(x,y+76,77,45,col,INK,2);a.ellipse(x,y,r,r*1.04,skin,INK,2)
    a.ellipse(x,y-43,64,34,HAIR)
    eyes={"sleepy":"closed","tired":"half","bored":"half","calm":"closed","happy":"smile","laugh":"smile","well":"smile","proud":"smile","relieved":"closed","scared":"wide","surprised":"wide","excited":"wide","nervous":"wide","confused":"uneven","disgust":"squint","angry":"squint","frustrated":"squint","pain":"closed","hurt":"closed"}
    m=eyes.get(k,"normal")
    sad=k in ("sad","homesick","lonely","worried","hurt","pain","upset","sick","nervous","uncomfortable")
    angry=k in ("angry","frustrated","disgust")
    positive=k in ("happy","well","proud","relieved","excited","comfortable","calm","love","full")
    for side in [-1,1]:
        ex=x+side*22
        if m in ("closed","smile"):
            line(a,[(ex-8,y+1),(ex,y-4),(ex+8,y+1)],INK,2.3)
        elif m=="half":
            a.ellipse(ex,y+3,7,5,WHITE,INK,1.4);a.ellipse(ex,y+4,3,3,INK);line(a,[(ex-8,y),(ex+8,y)],INK,2)
        elif m=="wide":
            a.ellipse(ex,y,10,13,WHITE,INK,1.5);a.ellipse(ex,y+1,4,6,INK)
        elif m=="squint":
            line(a,[(ex-8,y-2),(ex+8,y+3)],INK,2.6)
        else:a.ellipse(ex,y,5 if m!="uneven" or side<0 else 8,7,INK)
        by=y-20
        if angry:line(a,[(ex-9,by-4*side),(ex+9,by+4*side)],HAIR,3)
        elif sad:line(a,[(ex-9,by+4*side),(ex+9,by-4*side)],HAIR,2.3)
        else:line(a,[(ex-8,by),(ex+8,by-2)],HAIR,2)
    line(a,[(x,y+4),(x-4,y+17),(x+4,y+17)],shade(skin,.75),1.5)
    if k in ("surprised","scared","excited","sleepy","hot","thirsty"):
        a.ellipse(x,y+37,12,15,HAIR);a.ellipse(x,y+44,7,5,PINK)
    elif positive:
        a.poly([(x-18,y+27),(x+18,y+27),(x+10,y+41),(x,y+44),(x-10,y+41)],HAIR)
        line(a,[(x-12,y+30),(x+12,y+30)],WHITE,3)
    elif sad or angry:
        line(a,[(x-16,y+42),(x-8,y+33),(x+8,y+33),(x+16,y+42)],BROWN,3)
    else:line(a,[(x-14,y+34),(x+14,y+34)],BROWN,3)
    def droplet(xx,yy):
        a.poly([(xx,yy-8),(xx-5,yy+3),(xx+5,yy+3)],BLUE);a.ellipse(xx,yy+3,5,6,BLUE)
    if k=="hot":
        sun(a,249,75,21)
        for xx,yy in [(82,119),(188,108),(192,140)]:droplet(xx,yy)
    elif k=="cold":
        a.box(91,188,99,19,5,RED,INK,1);a.box(171,205,20,49,3,RED,INK,1)
        for j in range(3):
            xx=235+j%2*30;yy=79+j*37
            for t in range(3):
                q=t*math.pi/3;line(a,[(xx-12*math.cos(q),yy-12*math.sin(q)),(xx+12*math.cos(q),yy+12*math.sin(q))],BLUE,2)
    elif k in ("hungry","full","disgust"):
        plate(a,247,224,34,k!="hungry")
        if k=="hungry":a.arrow(239,174,239,198,ORANGE)
        elif k=="full":arm(a,91,201,133,229);arm(a,184,201,145,229)
        else:
            a.ellipse(246,217,12,8,GREEN,BROWN,1)
            for i in range(3):line(a,[(228+i*16,196),(224+i*16,184),(228+i*16,174)],GREEN,2)
    elif k=="thirsty":
        a.poly([(222,166),(274,166),(266,241),(230,241)],LIGHT,BLUE,2)
        a.poly([(226,189),(270,189),(265,238),(231,238)],"#79c7e6")
    elif k in ("sleepy","tired"):
        clock(a,248,79,27,11 if k=="sleepy" else 6,0)
        a.text("Z z" if k=="sleepy" else "…",247,149,25,NAVY)
        if k=="tired":a.box(220,206,56,19,3,WHITE,GRAY,1.5);a.box(224,210,11,11,1,RED)
    elif k in ("comfortable","uncomfortable"):
        a.box(55,222,168,34,10,PURPLE,INK,1)
        if k=="comfortable":a.box(212,167,64,64,13,PALE,GRAY,1);heart(a,243,79,15,PINK)
        else:a.poly([(220,227),(236,206),(250,227),(264,206),(279,227)],GRAY,INK,2)
    elif k=="calm":
        a.ellipse(244,211,32,20,LIGHT,TEAL,1);line(a,[(220,210),(234,204),(248,213),(268,208)],TEAL,2)
        a.text("…",246,83,25,TEAL)
    elif k in ("nervous","worried"):
        if k=="nervous":
            for yy in [105,134,163]:droplet(208,yy)
            a.text("…",250,224,25,BLUE)
        else:
            bubble(a,208,61,75,65,LIGHT);a.text("?",245,93,34,BLUE)
    elif k=="sick":
        a.box(209,170,15,73,6,WHITE,GRAY,1);a.box(214,201,5,35,2,RED);a.ellipse(216,239,10,10,RED,BROWN,1)
    elif k=="well":
        a.ellipse(244,92,29,29,LIGHT,TEAL,2);line(a,[(229,92),(239,103),(259,80)],TEAL,5)
    elif k=="relieved":
        for i in range(3):line(a,[(212,148+i*9),(230,145+i*9),(250,149+i*9)],TEAL,2)
        arm(a,90,201,139,216)
    elif k in ("hurt","pain"):
        a.box(209,185,62,32,8,PALE,BROWN,1)
        a.box(230,189,19,24,4,WHITE,GRAY,1)
        if k=="pain":
            a.poly([(230,82),(251,82),(239,107),(257,107),(227,150),(235,118),(219,118)],GOLD,RED,2)
        else:droplet(110,148)
    elif k in ("lonely","homesick","sad","upset"):
        if k=="lonely":a.box(221,183,54,66,5,LIGHT,GRAY,1);a.box(230,191,36,39,4,None,GRAY,1)
        elif k=="homesick":
            bubble(a,210,66,72,76,LIGHT);home(a,220,91,.65)
        elif k=="sad":
            droplet(117,151);droplet(161,150)
        else:
            droplet(116,150);a.poly([(229,82),(239,98),(254,82),(247,114),(263,120),(236,136),(225,112)],PINK,RED,2)
    elif k=="love":
        for xx,yy,rr in [(236,77,18),(262,125,14),(240,188,24)]:heart(a,xx,yy,rr,PINK)
    elif k=="proud":
        a.ellipse(245,114,29,29,GOLD,BROWN,2);star(a,245,114,18,BROWN)
        a.poly([(230,138),(229,181),(245,168),(261,181),(260,138)],BLUE,INK,1)
    elif k=="excited":
        for xx,yy in [(226,80),(261,131),(241,186)]:star(a,xx,yy,15)
        arm(a,89,198,62,144);arm(a,187,198,208,142)
    elif k=="scared":
        a.poly([(243,67),(278,134),(208,134)],GOLD,RED,2);a.text("!",243,112,28,INK)
    elif k=="embarrassed":
        for xx in [109,169]:a.ellipse(xx,154,12,7,PINK)
        arm(a,91,198,118,157);a.text("…",248,98,28,GRAY)
    elif k=="bored":
        arm(a,89,206,102,164);clock(a,249,93,29,3,0);a.text("…",248,192,28,GRAY)
    elif k=="confused":
        a.text("?",238,88,48,BLUE);a.text("?",262,147,27,TEAL)
    elif k=="frustrated":
        a.box(212,170,62,67,4,WHITE,GRAY,1);a.text("×",243,198,35,RED);line(a,[(224,223),(264,223)],GRAY,1)
        for i in range(3):line(a,[(216+i*16,80),(222+i*16,99)],RED,2)
    elif k=="angry":
        for i in range(3):
            xx=223+i*18;line(a,[(xx,84),(xx+5,67),(xx+10,84)],RED,3)
    elif k=="surprised":
        a.text("!",249,99,56,ORANGE);star(a,248,177,18)
    elif k=="happy":
        star(a,242,95,20);sun(a,242,195,18)
    else:raise ValueError(k)
def podium(a,x,y,w,h):
    a.poly([(x,y),(x+w,y),(x+w*.87,y+h),(x+w*.13,y+h)],WOOD,BROWN,2);a.box(x-7,y-8,w+14,15,4,BROWN,INK,1.5)
    line(a,[(x+w*.69,y-9),(x+w*.69,y-35),(x+w*.44,y-42)],INK,3);a.ellipse(x+w*.42,y-42,8,4,INK)
def camera(a,x,y,w,h):
    a.box(x,y,w,h,8,NAVY,INK,2);a.box(x+w*.16,y-12,w*.29,15,4,GRAY,INK,1)
    a.ellipse(x+w*.55,y+h*.54,h*.37,h*.37,GRAY,INK,2);a.ellipse(x+w*.55,y+h*.54,h*.25,h*.25,BLUE,INK,1)
    a.box(x+w*.78,y+8,w*.14,h*.18,2,WHITE,GRAY,1)
def stage(a):
    a.box(37,49,246,164,5,PALE,GRAY,1)
    for x in [37,250]:a.box(x,49,33,164,5,PURPLE,INK,1)
    a.box(37,49,246,20,4,PURPLE,INK,1)
    a.box(39,202,242,31,3,WOOD,BROWN,2)
    for i in range(2):a.box(106-i*12,234+i*11,108+i*24,11,2,WOOD,BROWN,1)
def grad_art(a,k):
    a.panel()
    if k=="class":
        for row in range(2):
            for j in range(4):graduate(a,60+j*66,90+row*100,22,SKINS[(row+j)%4])
    elif k=="gown":
        a.poly([(119,67),(201,67),(248,242),(72,242)],NAVY,INK,2.5)
        a.poly([(119,67),(160,121),(201,67),(185,58),(160,90),(135,58)],GOLD,BROWN,1.5)
        a.poly([(119,81),(78,98),(46,164),(80,183),(112,145)],NAVY,INK,2)
        a.poly([(201,81),(242,98),(274,164),(240,183),(208,145)],NAVY,INK,2)
        line(a,[(160,120),(160,235)],GRAY,2)
    elif k=="cap":mortar(a,160,139,1.85)
    elif k=="stage":stage(a)
    elif k=="podium":podium(a,100,108,120,151)
    elif k in ("graduate","graduate_action"):
        if k=="graduate":
            graduate(a,160,139,55)
        else:
            stage(a);graduate(a,109,127,31);person(a,232,120,28,BLUE)
            scroll(a,143,160,65,19);arm(a,209,156,193,171)
    elif k=="diploma":scroll(a,45,123,230,59);a.text("DIPLOMA",160,87,26,BLUE)
    elif k in ("valedictorian","speaker","speech"):
        stage(a)
        if k=="valedictorian":graduate(a,160,104,32);star(a,226,83,17)
        else:person(a,160,104,33,BLUE if k=="speaker" else PURPLE)
        podium(a,109,163,102,87)
        if k=="speech":bubble(a,216,66,63,55,LIGHT);a.text("…",247,92,25,BLUE)
    elif k=="audience":
        for row in range(3):
            for j in range(4):
                x=57+j*68;y=83+row*66
                a.box(x-23,y+5,46,35,6,PURPLE,INK,1)
                a.ellipse(x,y,16,18,SKINS[(row+j)%4],INK,1.2)
                a.ellipse(x,y-10,16,8,HAIR)
    elif k in ("photographer","photo"):
        person(a,131,119,43,BLUE);camera(a,105,151,113,69)
        arm(a,98,167,117,193);arm(a,169,167,205,193)
        if k=="photo":
            a.box(218,64,59,68,4,WHITE,GRAY,1);graduate(a,247,86,15);star(a,243,152,16)
        else:a.line([(138,219),(138,256)],INK,4);a.line([(138,241),(109,261)],INK,3);a.line([(138,241),(167,261)],INK,3)
    elif k in ("clap","cry","laugh"):
        person(a,160,118,50,TEAL)
        if k=="clap":
            arm(a,109,185,150,170);arm(a,211,185,171,164)
            for i in range(4):line(a,[(133+i*18,142),(130+i*18,128)],GOLD,2)
        elif k=="cry":
            for x in [143,177]:
                a.poly([(x,132),(x-5,145),(x+5,145)],BLUE);a.ellipse(x,145,5,6,BLUE)
            a.box(182,190,49,37,4,WHITE,GRAY,1)
        else:
            a.ellipse(160,139,17,12,HAIR);a.ellipse(160,145,10,5,PINK)
            for xx in [68,250]:star(a,xx,101,13)
    elif k in ("caterer","buffet"):
        if k=="caterer":
            person(a,160,108,36,WHITE);a.box(124,59,72,27,11,WHITE,GRAY,1);a.ellipse(160,62,38,20,WHITE,GRAY,1)
            arm(a,129,154,105,182);arm(a,191,154,216,182)
            a.ellipse(160,201,85,14,GRAY,INK,1.5);a.ellipse(160,176,60,31,SILVER,GRAY,2);a.ellipse(160,143,8,8,GRAY,INK,1)
        else:
            desk(a,39,199,242,61)
            for j in range(3):
                x=78+j*81;a.box(x-33,151,66,52,6,SILVER,GRAY,1.5);plate(a,x,151,31)
            for j in range(5):a.ellipse(52+j*15,232,16,6,WHITE,GRAY,1)
    elif k=="guests":
        for i in range(3):person(a,79+i*81,141,29,[BLUE,TEAL,PURPLE][i],skin=SKINS[i])
        gift(a,124,211,70,43,ORANGE)
    elif k=="banner":
        line(a,[(44,63),(276,63)],BROWN,3);a.poly([(47,66),(273,66),(273,195),(160,181),(47,195)],BLUE,INK,2)
        a.text("CONGRATS!",160,119,31,WHITE,max_width=206)
        for x in [84,160,236]:star(a,x,163,13)
    elif k=="floor":
        a.poly([(58,103),(262,103),(290,250),(30,250)],GRAY,INK,2)
        for j in range(4):
            y=106+j*36;line(a,[(56-j*7,y),(264+j*7,y)],WHITE,2)
        for i in range(5):line(a,[(58+i*51,104),(30+i*65,250)],WHITE,2)
        for i in range(3):a.ellipse(82+i*76,72,15,11,[PINK,GOLD,TEAL][i],INK,1)
    elif k=="dj":
        person(a,160,101,35,PURPLE)
        a.box(115,87,13,30,6,NAVY,INK,1);a.box(192,87,13,30,6,NAVY,INK,1)
        desk(a,40,188,240,67)
        for x in [94,226]:
            a.ellipse(x,207,39,26,NAVY,INK,2);a.ellipse(x,207,14,10,GRAY);a.ellipse(x,207,4,4,WHITE)
        a.box(137,181,46,55,4,GRAY,INK,1)
        for i in range(3):line(a,[(147+i*12,191),(147+i*12,225)],INK,2)
    elif k in ("kiss","hug","dance"):
        person(a,96,125,39,BLUE);person(a,222,125,39,PURPLE,skin=SKINS[1])
        if k=="kiss":heart(a,160,81,24,PINK);a.ellipse(139,135,5,4,RED);a.ellipse(181,135,5,4,RED)
        elif k=="hug":arm(a,122,172,200,195);arm(a,196,172,120,198)
        else:
            arm(a,119,166,157,124);arm(a,199,166,161,124);line(a,[(88,198),(65,251)],NAVY,13);line(a,[(229,198),(256,251)],PURPLE,13);a.text("♫",251,72,29,BLUE)
    elif k=="gifts":
        gift(a,50,146,99,91,RED);gift(a,162,97,100,140,TEAL);gift(a,125,196,77,53,PURPLE)
    elif k=="toast":
        for xx in [93,227]:
            a.poly([(xx-28,83),(xx+28,83),(xx+17,143),(xx,157),(xx-17,143)],LIGHT,GRAY,2)
            a.poly([(xx-22,110),(xx+22,110),(xx+12,142),(xx,150),(xx-12,142)],GOLD)
            line(a,[(xx,157),(xx,226)],GRAY,4);a.ellipse(xx,229,25,7,LIGHT,GRAY,1)
        star(a,160,95,17);a.arrow(125,128,155,128);a.arrow(195,128,165,128)
    else:raise ValueError(k)

def building(a,x,y,w,h,rows=4,cols=3,color=GRAY,label=None):
    a.box(x,y,w,h,3,color,INK,1.7)
    for r in range(rows):
        for c in range(cols):
            ww=(w-14)/cols;hh=(h-25)/rows
            a.box(x+7+c*ww+2,y+9+r*hh,ww-5,hh*.55,2,LIGHT,BLUE,1)
    a.box(x+w*.4,y+h-24,w*.2,24,1,NAVY,INK,1)
    if label:sign(a,x+3,y+h-47,w-6,19,label,BLUE)
def tree(a,x,y,s=1):
    line(a,[(x,y),(x,y-40*s)],BROWN,6*s)
    a.ellipse(x,y-45*s,22*s,29*s,GREEN,TEAL,1.5)
    a.ellipse(x-13*s,y-31*s,16*s,21*s,GREEN,TEAL,1)
def landscape(a):
    a.box(29,40,262,226,13,"#bde3f4",GRAY,1.5)
    a.ellipse(92,209,65,62,GREEN);a.ellipse(224,208,65,55,"#9ac48a")
    a.box(31,216,258,48,5,"#a9c993")
def barn(a,x,y,s=1):
    a.box(x,y+25*s,90*s,63*s,3,RED,BROWN,1.5)
    a.poly([(x-5*s,y+28*s),(x+45*s,y-9*s),(x+95*s,y+28*s)],BROWN,INK,1.5)
    a.box(x+27*s,y+46*s,36*s,42*s,2,WHITE,BROWN,1.4)
    line(a,[(x+27*s,y+46*s),(x+63*s,y+88*s)],BROWN,2)
    line(a,[(x+63*s,y+46*s),(x+27*s,y+88*s)],BROWN,2)
def place(a,k):
    a.shadow();landscape(a)
    if k=="city":
        for x,y,w,h,r in [(36,101,54,124,5),(93,57,67,168,7),(164,84,49,141,5),(216,115,68,110,4)]:building(a,x,y,w,h,r,2)
        a.box(31,228,258,33,4,GRAY);line(a,[(40,245),(280,245)],WHITE,2)
    elif k in ("suburb","town","rural"):
        if k=="suburb":
            for j in range(3):home(a,38+j*86,136+(j%2)*-20,1.05)
            a.box(31,236,258,24,3,GRAY);line(a,[(40,248),(280,248)],WHITE,2)
            for x in [46,274]:tree(a,x,230,.65)
        elif k=="town":
            home(a,40,140,.95);building(a,110,107,76,119,3,2,WOOD,"STORE");home(a,209,140,.99)
            a.box(31,231,258,27,3,GRAY);clock(a,148,91,24,10,0)
        else:
            home(a,185,151,1.1)
            for j in range(5):line(a,[(40+j*23,230),(69+j*25,186)],BROWN,2)
            for x in [60,98,145]:tree(a,x,211,.75)
            sun(a,237,80,20)
    elif k=="apartment":
        building(a,81,57,158,191,6,4,"#b7c6d0")
    elif k=="house":home(a,79,104,2.35);tree(a,51,245,.8)
    elif k=="townhouse":
        for j in range(3):
            x=36+j*83
            a.box(x,104,81,144,2,[WOOD,"#dbb5a3",PALE][j],BROWN,1.6)
            a.poly([(x-2,106),(x+40,68),(x+83,106)],NAVY,INK,1.5)
            for t in range(2):a.box(x+12+t*37,120,22,25,2,LIGHT,BLUE,1)
            a.box(x+30,198,24,50,2,BLUE,INK,1)
    elif k=="mobile":
        a.box(47,116,226,104,12,WHITE,GRAY,2)
        a.box(51,174,218,16,3,TEAL)
        for x in [73,141,210]:a.box(x,134,39,29,4,LIGHT,BLUE,1)
        for x in [87,230]:a.ellipse(x,227,18,18,INK);a.ellipse(x,227,8,8,GRAY)
        line(a,[(273,207),(289,217)],INK,4)
    elif k in ("dorm","shelter","nursing"):
        building(a,55,85,210,157,4,4,PALE)
        sign(a,73,151,174,29,{"dorm":"STUDENT HOUSING","shelter":"SHELTER","nursing":"CARE HOME"}[k])
        if k=="dorm":book(a,113,227,94,27)
        elif k=="shelter":heart(a,160,222,19,PINK)
        else:
            a.box(146,205,28,43,3,RED);a.box(138,214,44,19,3,RED)
    elif k in ("ranch","farm"):
        barn(a,181,116,.95)
        if k=="farm":
            for j in range(5):
                line(a,[(37+j*28,254),(70+j*19,188)],BROWN,3)
                for z in range(3):
                    xx=37+j*28+(70+j*19-(37+j*28))*z/4;yy=254-z*16
                    a.ellipse(xx,yy,6,4,TEAL)
        else:
            a.ellipse(105,191,47,26,BROWN,INK,1.5);a.ellipse(145,176,21,17,BROWN,INK,1.5)
            for x in [76,124]:line(a,[(x,202),(x,239)],BROWN,8)
            line(a,[(65,181),(53,160)],HAIR,5)
            for x in [39,96,153]:line(a,[(x,224),(x,256)],WOOD,5)
            line(a,[(38,230),(176,230)],WOOD,5)
    else:raise ValueError(k)
def contract(a,x,y,w,h,title):
    a.box(x,y,w,h,5,WHITE,GRAY,1.5);a.text(title,x+w/2,y+17,14,BLUE,max_width=w-10)
    for j in range(4):line(a,[(x+10,y+35+j*13),(x+w-10,y+35+j*13)],GRAY,1.3)
    line(a,[(x+w*.5,y+h-20),(x+w*.57,y+h-28),(x+w*.64,y+h-18),(x+w*.73,y+h-25),(x+w*.87,y+h-20)],BLUE,1.5)
def housing(a,k):
    a.panel()
    if k=="search":
        building(a,58,64,135,172,5,3,PALE);a.ellipse(220,155,41,41,None,TEAL,5);line(a,[(249,183),(275,217)],TEAL,12);sign(a,43,234,150,23,"AVAILABLE")
    elif k in ("manager","realtor","offer","loan"):
        person(a,84,116,32,BLUE);person(a,236,116,32,PURPLE)
        desk(a,39,204,242,52)
        if k=="manager":sign(a,185,55,95,27,"MANAGER");key(a,130,191,.55)
        elif k=="realtor":home(a,125,57,.9);sign(a,184,178,89,24,"REALTOR")
        elif k=="offer":contract(a,107,156,106,86,"OFFER");a.text("$",160,139,21,TEAL)
        else:contract(a,105,154,110,89,"HOME LOAN");a.box(188,54,81,24,4,BLUE);a.text("BANK",228,66,14,WHITE)
        arm(a,106,157,140,186);arm(a,214,157,182,186)
    elif k=="rent_sign":
        contract(a,50,56,220,198,"RENTAL AGREEMENT");line(a,[(256,173),(173,234)],BLUE,8);a.poly([(173,234),(158,247),(179,241)],GOLD,BROWN,1)
    elif k in ("unpack","movein"):
        home(a,168,63,1.4)
        if k=="movein":
            figure(a,91,251,171,shirtcol=TEAL);a.cube(100,170,65,WOOD);a.arrow(155,146,213,146)
        else:
            a.poly([(52,163),(161,163),(196,204),(85,204)],shade(WOOD,.72),BROWN,1.5);a.poly([(85,204),(196,204),(196,251),(85,251)],WOOD,BROWN,2)
            a.poly([(52,163),(85,204),(85,251),(52,211)],shade(WOOD,.9),BROWN,1.5)
            a.box(94,133,43,44,5,TEAL,INK,1);mug(a,144,139,27,35);a.arrow(117,137,117,84)
    elif k in ("rent_pay","mortgage"):
        if k=="rent_pay":building(a,49,62,113,142,4,3,PALE)
        else:home(a,49,80,1.55)
        bill(a,169,155,102,56,20);a.arrow(174,139,141,139)
        sign(a,67,224,186,31,"RENT PAYMENT" if k=="rent_pay" else "MORTGAGE")
    elif k=="furniture":
        a.box(45,56,230,204,5,PALE,GRAY,2);a.box(58,70,204,176,3,LIGHT)
        a.box(78,84,109,47,8,PURPLE,INK,1.5);a.box(78,77,109,20,7,PURPLE,INK,1)
        a.box(99,157,65,42,7,WOOD,BROWN,1.5);a.box(207,185,37,44,6,TEAL,INK,1.5)
        a.arrow(230,167,230,103);a.arrow(187,220,109,220)
    elif k=="ownership":
        home(a,82,61,2.1);key(a,86,228,1.15);a.ellipse(244,231,21,21,LIGHT,TEAL,2);line(a,[(232,231),(240,240),(256,221)],TEAL,4)
    else:raise ValueError(k)

ROWS = [
  [
    "t020_0A",
    "06cdf1decb5967e197ba85ffe5a400884ebf442e66c255d5a546b54a07c8dd2f",
    "born"
  ],
  [
    "t020_0B",
    "b1b464847fa079798c4300a4ea1fd071ef96c6aba1d918ae12701aec64b4a6c8",
    "school"
  ],
  [
    "t020_0C",
    "2c6cf3b77716e4bc461a48e4527e844b1b56ced330cb78bf464e46d1ce8f23eb",
    "immigrate"
  ],
  [
    "t020_0D",
    "29413410ff2374a1be4c16061819d28b0a79255b5bbcda2e45881a1662c2fa0d",
    "graduate"
  ],
  [
    "t020_0E",
    "27c582985c69c116618e9976df33bf9f23c615322c612c4c8c3f4b40898fe639",
    "drive"
  ],
  [
    "t020_0F",
    "4125a4b235c3421ca88c33f07d07a953e6203104460de6001a8588506924e97f",
    "army"
  ],
  [
    "t020_0G",
    "6f150e4b449a32e19875f44800d0a1cc49a818426f991bea959ff0f8950b05b4",
    "job"
  ],
  [
    "t020_0H",
    "059eead82c5af0b581c372c41952fa5e791b253d604e881be0dfce9c0d65f43f",
    "citizen"
  ],
  [
    "t020_0J",
    "54e9965073627d20f1d18f38f236f4a0b401454922fc6ab68847c00693d2577d",
    "college"
  ],
  [
    "t020_0K",
    "830099b83ff2cae5777a2476615ea05ffe503dcd06607d72192eb9437977d508",
    "love"
  ],
  [
    "t020_0L",
    "3b32a097c0c52c781cfa9edd68f6c8fd74ea51aec34b2730f6bfce7dcd267d14",
    "marry"
  ],
  [
    "t020_11",
    "3dacf04a40a0c22f5e543d968fe5b4c5b875d79487f21944a86528aad0614098",
    "birth_doc"
  ],
  [
    "t020_12",
    "b1227ffa98cbfec75ed1e5cb2550ff82ccf22f8284af639313a4e948106c4285",
    "diploma_doc"
  ],
  [
    "t020_13",
    "1b732f1a5f59004405895ffdb21432b2a4fe9d983f5f430d3a6c5c0625b30d24",
    "residency_doc"
  ],
  [
    "t020_14",
    "75145e767f3f989df3fa132693d57b46f95a8ff622baec29a312de5d7399c8ce",
    "license_doc"
  ],
  [
    "t020_15",
    "f512081dce7cedac0e2ab18c1e1a4ae2cac5b7bf7bfdf4dd55494823f39a326c",
    "security_doc"
  ],
  [
    "t020_16",
    "fbb10e3be5be06914b5458ffcbec03310bac99a83a10e221d233fe767cf7c331",
    "naturalization_doc"
  ],
  [
    "t020_17",
    "293f19ef714963c754a21da9068b761b3cdd9cb34e363492269457b09f07e826",
    "degree_doc"
  ],
  [
    "t020_18",
    "29c11563a866d853d8c5645bded17ed4a640baddad4496dd4a0818afdee17063",
    "marriage_doc"
  ],
  [
    "t020_19",
    "4590505f86c787a833e2cb18ace563abf9b5bb98c507faabc8ef05a5f60f2fd1",
    "passport"
  ],
  [
    "t020_0I",
    "0bb88fa6a1e5273d7f6d3e55eeca586eaacf742072288ba0094603fcce80fd0c",
    "rent"
  ],
  [
    "t020_1M",
    "d0ea5b7939f2e99ddea15f7656476f5b5882efa0ec7fda2e6b562ede4789a9e4",
    "newbaby"
  ],
  [
    "t020_1N",
    "38154fbda6cc09dfd234dafd36a2aa5a0d786126f2a0e47d9ba5dade0eac55c5",
    "travel"
  ],
  [
    "t020_1O",
    "8b8174aefa154d7971d401eb72541352ebd49ace77109a7e0e2b0720f998de3d",
    "buyhome"
  ],
  [
    "t020_1P",
    "91cef21a212d996bbabbd1c9f858530a6318f4e97f3c891c343ecd38483c6660",
    "move"
  ],
  [
    "t020_1Q",
    "987b6602aaf39919c099f0926d4d4119994ea401f4f14abd98eb6d59d82f3ab7",
    "grandchild"
  ],
  [
    "t020_1R",
    "c33c4ec4db9bb990b5269c72fc4a816ecaba7cb5b3bd5290a9561b565aa84825",
    "death"
  ],
  [
    "t021_01",
    "fa898b7b21c49fe85750ffe31746f049860ca40be896c603b501b35731139016",
    "hot"
  ],
  [
    "t021_04",
    "8c39966ed4c3237a5173df970ca9c745d66b407eaecdc3f53168a8e9f9ad8616",
    "cold"
  ],
  [
    "t021_05",
    "55069c03e70a95a56bae624d43a4ee40f983cd9cfa768420b90825785324ef66",
    "hungry"
  ],
  [
    "t021_06",
    "5c9d493eaf13f8c397c249b851022820704f16b56622f499ce929be8ee7ecc1e",
    "full"
  ],
  [
    "t021_07",
    "f307c33fca9c6fb7fd8a62fbee1590f419c2d0f3cebd8e3669c02c7d80f8cf67",
    "comfortable"
  ],
  [
    "t021_08",
    "8dc1c7169f03fb0e3ca6ff5413994d28bc6a13e29eab9d59cc1ac237d0c3b66e",
    "uncomfortable"
  ],
  [
    "t021_09",
    "846981d35eafe1dbe3c0fbec1b543e79be5e4f0bba032578d4c37d4863adb5c0",
    "disgust"
  ],
  [
    "t021_010",
    "19d5cf0e20de443b903e77a0eaa90383b224df271983ac542ae894e0619cf84c",
    "calm"
  ],
  [
    "t021_011",
    "9cf65cb405afe8d5a60ee9a035c74ff45aa9d33f7edbf66021c601b7a631a722",
    "nervous"
  ],
  [
    "t021_013",
    "a022134c0c7bc1a81bc5f26c403672b4582a5bd7f1b9ca1ebc9c65fbf57dd10d",
    "worried"
  ],
  [
    "t021_014",
    "c2dc41e103e64fb34da0cfab3ce6d9c380be53c54117a44f71d0f736e2cb26ea",
    "sick"
  ],
  [
    "t021_015",
    "d41cbcf4c550492101b449d6307ee9855bc4f170439916168ca8e68a587c9153",
    "well"
  ],
  [
    "t021_016",
    "1c671f47a3b7dab861aabfa43ec039565c20f0467c8dbc8ffff9af103ce81ecb",
    "relieved"
  ],
  [
    "t021_017",
    "ad0344da9bb0fd676eddbc72721f7d80d6aff84e718b3779340c3b8ea92e40bc",
    "hurt"
  ],
  [
    "t021_018",
    "b6df1ed003b0997f207a4d87dd3d2355b3530b0aa6cba8743bb9015edbc8408b",
    "lonely"
  ],
  [
    "t021_019",
    "803d39c3a8403bafff81fcd13d2901757deda0436fb6a6b2bcccad137f2b3e7d",
    "love"
  ],
  [
    "t021_120",
    "6ce5dcb4d10857a4f9e133a9a0c6de344d2dbded7b1aa2f2f71b2942e1ea7cff",
    "sad"
  ],
  [
    "t021_121",
    "da4a8e592ecad94f2e2f39b684974d65c28b8f8fd469649a92323cad9d9d3a9f",
    "homesick"
  ],
  [
    "t021_123",
    "9ccf36d54d2678648f5e7ff43f24f1364b9e8b3bd2a3713117da648b79b02cd0",
    "excited"
  ],
  [
    "t021_124",
    "e8ecc655aeb30234c7c1945d6f9a74301e23744576f974bf2f52e53ac62281d6",
    "scared"
  ],
  [
    "t021_127",
    "1eaaeb50c5174cd9894c08918385e3b4e21b760461d2a813139bb66157d8c1c1",
    "confused"
  ],
  [
    "t021_128",
    "c684641b5a6473c2463c3b5fef12148d8fe1e379671cfbb1aa06df75dcd50a5c",
    "frustrated"
  ],
  [
    "t021_129",
    "ecd82f40b7a1916177109ad59fe0d2cb99a4961a96e606c548351173c9c17048",
    "angry"
  ],
  [
    "t021_131",
    "03a58f3683c2465523cb62b2e1a9fc1c2a2ad788aa9c567afdf8b27ed027cc8e",
    "surprised"
  ],
  [
    "t021_02",
    "32d5b035ca1554698b81c04f5a35ef5ea0e164fdbae9f10a0708ec7647190b07",
    "thirsty"
  ],
  [
    "t021_03",
    "9af6a9546fa3f33173b5bccad4e75c2020a9a482346d4bd5b432dd022c81408d",
    "sleepy"
  ],
  [
    "t021_012",
    "03253a0c14009e50de2ef12e8f9c77e829b1c9ad14304d984d3064e986ed8925",
    "pain"
  ],
  [
    "t021_122",
    "263bba2e8594354c600a1d830c6357e6e78ff58f1a89fafbead2c5d84e726072",
    "proud"
  ],
  [
    "t021_125",
    "c39fdc9b439272304f78a81360183016e130c7110821f9452fe05c2d39ab24ce",
    "embarrassed"
  ],
  [
    "t021_126",
    "52ab8d35e9cfaff4d6eb7f5e5c1a1a4626d0a964725f8758552c64df33b449c0",
    "bored"
  ],
  [
    "t021_130",
    "60a739324daace91fb44ef4e3998e441436625ae853119fc4e7286eae67f4e21",
    "upset"
  ],
  [
    "t021_132",
    "9b15c17eeca80a51e2b0f734a87ee53e3e675e79e3a6ac8af328aafdb6228eec",
    "happy"
  ],
  [
    "t021_133",
    "9eaf85beea2b674750739e517238f2ff26b05469c13a374aa4a88be26ce1cbeb",
    "tired"
  ],
  [
    "t022_01",
    "5f2f3a2ee15f5678d1c287fba549ad4fbff27b65c3017bd337536ed580f161a9",
    "class"
  ],
  [
    "t022_02",
    "c7f8e3a1836dbfd4276954df9f1cb683b970cbcc18571b7a93d31433076b68f4",
    "gown"
  ],
  [
    "t022_03",
    "983afb30dcc9dda3bd56d5e9460b7234fda3a5589565a0d2a45a3fe4a49188cb",
    "cap"
  ],
  [
    "t022_04",
    "11a46cbb71d768e3b0b5994acb0bced1f68db2dc7ed2f6c581618ac04c22c0ab",
    "stage"
  ],
  [
    "t022_05",
    "b67f2ed8d1517cd50f1ba771c18851451501b2a4980288aca8c89d867f5dfb9f",
    "podium"
  ],
  [
    "t022_06",
    "7397810d21f5a4c1ab8a35744bc4d4a3a7ec8ef76dc1e719d5d5551b456f70a5",
    "graduate"
  ],
  [
    "t022_07",
    "fc7d38d7fd94772a74b56d5d92d51f6fb32906f5c35b1f2ecc519312a3691bce",
    "diploma"
  ],
  [
    "t022_08",
    "f95f6d6077c073a3232f4ffba544c50c32980b4f680543ea9b19d4c5bb7d4393",
    "valedictorian"
  ],
  [
    "t022_09",
    "7f1624ce906f9d239b476b43a94796f56a106df198a9a8847404620185c22012",
    "speaker"
  ],
  [
    "t022_010",
    "70b47475cb06c7332ae1f8cda9c418a59a3101012a744d1dffe69a108bfb8653",
    "audience"
  ],
  [
    "t022_011",
    "3cdb554dae4c8e631a2ab1ce91a44b3a9e27dfe5a365315955db7bf89c5aa606",
    "photographer"
  ],
  [
    "t022_0B",
    "787aaea542d44c02d3bdd736ad8461f7e4de7b00a76c950fdc7da83d7d68dc67",
    "clap"
  ],
  [
    "t022_0C",
    "9fef62b96ecbb42c01900e829dabb07884b6f8bc9bded97935222b8d3bbeb159",
    "cry"
  ],
  [
    "t022_0D",
    "2787530edbf3f6ff1ac06033f9dcf788995a959df3feb1a406bfa0485ea9fb61",
    "photo"
  ],
  [
    "t022_0E",
    "51546ca975e24efd4abf6fc4d18c4ec91e471ecf5c01fb1abffdda048041eb7b",
    "speech"
  ],
  [
    "t022_112",
    "526f6dae2f0f4ad90d69f5501b583c27bab643d118040d4b1796ad8d0f4cd5a4",
    "caterer"
  ],
  [
    "t022_114",
    "a9f4a75f0849d1fef2a95ddc10215e9d1f9845bc3c741a02840c17fdffb62d19",
    "guests"
  ],
  [
    "t022_115",
    "8b6f7842aeb1cb755ce443c1478efe4174951004e9e04c3f6641e103207ea62d",
    "banner"
  ],
  [
    "t022_116",
    "010b3b9ae78fa7bb744327c9a825f23a790d615cf443520896f87ff2764d9fa2",
    "floor"
  ],
  [
    "t022_117",
    "00dc4658b84a44c32f9267b2bdfd36fd1aa54844ed73d6b017f1f8871b44ce3e",
    "dj"
  ],
  [
    "t022_1F",
    "2258b89ead0a8220e177430df8908e6dc2e8f285d4dfc3b5ae2ed8d66495279f",
    "kiss"
  ],
  [
    "t022_1G",
    "fb6b0e650b4f4762226c2a37ffa2c58f23fccd713309714a3b4bc6f4f93d7b76",
    "hug"
  ],
  [
    "t022_1H",
    "5f374f00f04d9208b4bac13bdb756dec3b23110996523768c333b1741a01a4f5",
    "laugh"
  ],
  [
    "t022_1J",
    "be9d73fe8737c81d9d750e6e1c4f7da9a6790174f2d4bbbbe9f6d5d054699095",
    "dance"
  ],
  [
    "t022_0A",
    "5f567edd1f5f66f64ee542a70add2b220abd80168c121cf50d678e87f0317c1f",
    "graduate_action"
  ],
  [
    "t022_113",
    "bb24de0cecc4a44b6c8319197d0d5dac3233c83c48ab81a5441e9c5031b12bee",
    "buffet"
  ],
  [
    "t022_118",
    "0828e0f28ff66aabe0dd0f6947eca2ff1a5fa9edf2a2b4f069b8c452ffb66362",
    "gifts"
  ],
  [
    "t022_1I",
    "99e79fad7c9b16afc2f5f9ad2242c1580c3e96fb92a49b6885e9a7bf543ac4c2",
    "toast"
  ],
  [
    "t023_01",
    "63909118ae8c0edcb9efb2b107e65cd59e565eebb41f055b1d221fe7232b79c8",
    "city"
  ],
  [
    "t023_02",
    "6528f8b67364e44448047471f2fa94a7bbe76fa21485564f9a334159c65979e2",
    "suburb"
  ],
  [
    "t023_03",
    "4907e4cfb42a0cdc6f2217000998a458874eb4c0af31f18a7439008d3d00336d",
    "town"
  ],
  [
    "t023_04",
    "6abcdfdb37407159a093ecc83d6a15209b6a4bbb2fa4bae64f3c177d91e487f3",
    "rural"
  ],
  [
    "t023_05",
    "06a44af427005aac126a6b34a354be864a7fb938dded1e4468004b8af415c92a",
    "apartment"
  ],
  [
    "t023_06",
    "2c8763ad22384ddc9c305dc088c7a3ef672549e379a4ed40596664f7ad4235b0",
    "house"
  ],
  [
    "t023_07",
    "ae1d9562bdced0f8b7c9f4a37953a652b6fc4a1d0d21405c97cee0f2bd999e3b",
    "townhouse"
  ],
  [
    "t023_08",
    "673aa08e5e06893ed2a495bee4f89f5ab10c6099ffbace378914ba18fe89f7eb",
    "mobile"
  ],
  [
    "t023_09",
    "7f3e2a817efcf381f3d271ccc18bbe2c887ebe00526e5c8ce28964733330b56c",
    "dorm"
  ],
  [
    "t023_010",
    "96f503cf25de897341e56a2a81fc7a3ebd1e44be0195d8bfd31f061fa47f2aad",
    "shelter"
  ],
  [
    "t023_011",
    "9f661b71c998130675ea5c06751dcbed250bff82ab77b6e624785e72ae559d66",
    "nursing"
  ],
  [
    "t023_012",
    "30f6293b48fd6dcc1bcd8ff6a3d2208d6573765514eec7a295b92d1babbf71c1",
    "ranch"
  ],
  [
    "t023_013",
    "78f8aa83e4794d40dc726f556fff3772bd1ff85bff2a9263485cc760e844c79a",
    "farm"
  ],
  [
    "t024_04",
    "55566ad63367b3090469ffdfa7f120335578ac9156fdffa5ddd8e8c67bb88cee",
    "search"
  ],
  [
    "t024_0B",
    "e62ed31f8d0618cfe7ad0d23ead20b199921760cb9f88a83787d937c4123bde0",
    "manager"
  ],
  [
    "t024_0C",
    "3aa6cdfdb54e10571a65721a4507433ba937463f95d3c2aae8cc9fafac22e3f7",
    "rent_sign"
  ],
  [
    "t024_0E",
    "ed541863e8dee82f98c598764733da545677ab6b040d588fb49b9dd70a3f4c9c",
    "unpack"
  ],
  [
    "t024_0F",
    "fc90dace4bf6793dec501aff02036a99b29469e39d7684a7aa745285626b75e8",
    "rent_pay"
  ],
  [
    "t024_0H",
    "e15be0a6bef1b0b613cf40341b3f3fb65222e76e37072d94dc33936251f06989",
    "offer"
  ],
  [
    "t024_0I",
    "48a46c7d67e67f9519fb636aa051f69d7e785b884884ca03b8a48395e27a4c9d",
    "loan"
  ],
  [
    "t024_0K",
    "9717397e778ebda301fe8d685113d80499deb2e8d32674636201d6fec8a42e4b",
    "furniture"
  ],
  [
    "t024_0L",
    "7d02e67e2d28684362f693ee400b051c927bea93292688eb8203ed751f244d1d",
    "mortgage"
  ],
  [
    "t024_0D",
    "86c42bb18d386ededde3f04adfb8329cd3b298c16f5c8fb1ec233c18cd5307e1",
    "movein"
  ],
  [
    "t024_0G",
    "5c78b98bd97c62e6e7a37afb5309c1ef0e72541e37a485c5f2a9ca74652946c0",
    "realtor"
  ],
  [
    "t024_0J",
    "3d4d7bdfaf57a6f96ad06e41217d0b4989424f3fc0d1d49e8184d825ac06f4ee",
    "ownership"
  ]
]
def main():
    manifest=json.loads(MANIFEST.read_text(encoding="utf-8"))
    assert len(ROWS)==113 and len({r[0] for r in ROWS})==113
    ids={e["wordId"]:e for e in manifest["entries"]}
    hashes={e["sha256"] for e in manifest["entries"]}
    draw={"t020":life,"t021":expression,"t022":grad_art,"t023":place,"t024":housing}
    new=[]
    for id,digest,k in ROWS:
        assert len(digest)==64
        if id in ids:
            assert ids[id]["identitySha256"]==digest
            continue
        path=FOLDER/(id+".png")
        assert not path.exists()
        a=Art();draw[id.split("_")[0]](a,k);a.save(path)
        data=path.read_bytes();sha=hashlib.sha256(data).hexdigest()
        assert sha not in hashes, f"Duplicate raster {id}"
        hashes.add(sha)
        with Image.open(path) as im:
            im.load();assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":digest,"file":path.name,"sha256":sha,"bytes":len(data),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted programmatically drawn 2D educational illustration; individually composed scene or diagram"})
    manifest["entries"].extend(new)
    MANIFEST.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    expected={r[0]:r[1] for r in ROWS}
    assert {e["wordId"]:e["identitySha256"] for e in manifest["entries"] if e["wordId"] in expected}==expected
    print(f"Generated {len(new)} images; total {len(manifest['entries'])}; 113 source identities verified.")
if __name__=="__main__":main()
