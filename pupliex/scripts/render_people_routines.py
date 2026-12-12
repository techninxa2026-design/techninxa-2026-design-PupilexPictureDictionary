"""Development artwork for people, family and everyday activities.
Original flat educational illustrations. Exact corpus identity sets are checked
against independently calculated digests from the supplied corrected JSON.
"""
import math, json, hashlib
from PIL import Image
from render_numeric_vocabulary import Art, identity, shade, INK, WHITE, BLUE, TEAL, RED, GOLD, GRAY, PALE, LIGHT, WOOD, BROWN, FOLDER, MANIFEST
from render_time_calendar_money_shopping import clock, sun, moon, home, heart, star, gift, bag, shirt, person, arm, SKIN, PURPLE, PINK, NAVY, GREEN, ORANGE, SILVER

EXPECTED={
"t016":(27,"562790c3c99ced3f0ebc27cc0cd2bf7d948d4eec90641aa984ef6a347769959c"),
"t017":(26,"539107150f74a04bf661088fce15eafbff6b23da3de00de4ed4b16231abc4c6b"),
"t018":(33,"b1f7eb42a3e7d35f324420c4cf0568a923e70459d258000e760df11d777a192d"),
"t019":(25,"857f3a2beb03096addadcb7f407932b083d9ca00de1fb7beef16567fd32a8476")}
def digest(rows):
    return len(rows),hashlib.sha256("\n".join(i+":"+h for i,h in sorted(rows)).encode()).hexdigest()
HAIR="#4b3026"
SKINS=["#f5c99f","#c68d64","#94623f","#e1ab80"]
def face(a,x,y,r=32,style="short",hair=HAIR,skin=SKIN,shirtcol=TEAL,old=False,beard=False,mustache=False):
    long=style in ("long","shoulder","straight","wavy","curly","part")
    if long:
        hh=r*(3.05 if style in ("long","straight","wavy") else 2.0)
        a.box(x-r*1.15,y-r*.65,r*2.3,hh,r*.8,hair,INK,1.5)
        if style in ("wavy","curly"):
            for j in range(5 if style=="wavy" else 3):
                for side in [-1,1]:
                    a.ellipse(x+side*r*(1.06+.13*math.sin(j*1.9)),y+j*r*.47,r*.37,r*.45,hair,shade(hair,.77),1)
    a.ellipse(x,y+r*1.42,r*1.18,r*.68,shirtcol,INK,1.5)
    a.box(x-r*.23,y+r*.65,r*.46,r*.52,r*.14,skin,INK,1)
    for s in [-1,1]:a.ellipse(x+s*r*.96,y+r*.05,r*.15,r*.25,skin,INK,1)
    a.ellipse(x,y,r,r*1.1,skin,INK,1.5)
    if style!="bald":
        a.ellipse(x,y-r*.65,r*1.015,r*.52,hair)
        if style=="bangs":
            a.poly([(x-r*.93,y-r*.65),(x+r*.95,y-r*.65),(x+r*.83,y+r*.02),(x+r*.47,y-r*.08),(x+r*.12,y+r*.06),(x-r*.25,y-r*.09),(x-r*.63,y+r*.01)],hair)
        elif style=="part":
            a.poly([(x-r*.97,y-r*.6),(x-r*.62,y+r*.04),(x-r*.13,y-r*.82),(x+r*.87,y-r*.35),(x+r*.98,y-r*.6)],hair)
            a.line([(x-r*.13,y-r*1.05),(x-r*.13,y-r*.55)],skin,2)
        elif style=="curly":
            for j in range(7):
                ang=math.pi+j*math.pi/6
                a.ellipse(x+r*.85*math.cos(ang),y+r*.8*math.sin(ang),r*.28,r*.29,hair,shade(hair,.8),1)
        else:
            a.poly([(x-r,y-r*.55),(x-r*.72,y+r*.02),(x-r*.45,y-r*.52),(x+r*.14,y-r*.31),(x+r*.83,y-r*.62),(x+r*.97,y-r*.24),(x+r*.97,y-r*.8)],hair)
        if long:
            for side in [-1,1]:
                a.line([(x+side*r*.94,y-r*.31),(x+side*r*1.06,y+r*.75),(x+side*r*.98,y+r*(1.98 if style in ("long","straight","wavy") else 1.25))],hair,r*.29)
    if style=="sideburns":
        for side in [-1,1]:a.box(x+side*r*.83-r*.10,y-r*.4,r*.2,r*.82,2,hair)
    for s in [-1,1]:
        a.ellipse(x+s*r*.34,y+r*.05,r*.075,r*.095,INK)
        a.line([(x+s*r*.34-r*.12,y-r*.2),(x+s*r*.34+r*.12,y-r*.2)],HAIR,1.4)
    a.line([(x,y+r*.1),(x-r*.07,y+r*.31),(x+r*.07,y+r*.31)],shade(skin,.73),1.4)
    if beard:
        a.poly([(x-r*.86,y+r*.4),(x-r*.59,y+r*.91),(x,y+r*1.13),(x+r*.59,y+r*.91),(x+r*.86,y+r*.4),(x+r*.32,y+r*.62),(x-r*.32,y+r*.62)],hair,shade(hair,.8),1)
    if mustache:
        a.ellipse(x-r*.16,y+r*.4,r*.19,r*.10,hair);a.ellipse(x+r*.16,y+r*.4,r*.19,r*.10,hair)
    a.line([(x-r*.18,y+r*.49),(x,y+r*.58),(x+r*.18,y+r*.49)],BROWN,1.7)
    if old:
        for s in [-1,1]:
            a.line([(x+s*r*.46,y+r*.22),(x+s*r*.66,y+r*.28)],shade(skin,.76),1)
            a.line([(x+s*r*.46,y+r*.33),(x+s*r*.64,y+r*.39)],shade(skin,.76),1)
        a.line([(x-r*.33,y-r*.35),(x+r*.33,y-r*.35)],shade(skin,.75),1)
def figure(a,x,ground,h=178,w=1,skin=SKIN,hair=HAIR,style="short",shirtcol=TEAL,old=False,preg=False,pose="stand"):
    r=h*.115
    hy=ground-h+r
    shoulder=hy+r*1.14; hip=ground-h*.39
    half=h*.105*w
    a.ellipse(x,ground+1,h*.16,4,PALE)
    for side in [-1,1]:
        xx=x+side*half*.49
        a.line([(xx,hip),(xx+side*h*.015,ground-h*.05)],NAVY,h*.065)
        a.box(xx+side*h*.015-h*.05,ground-h*.06,h*.11,h*.06,3,INK)
        a.line([(x+side*half,shoulder+7),(x+side*(half+h*.046),hip-h*.04)],INK,h*.047+2)
        a.line([(x+side*half,shoulder+7),(x+side*(half+h*.046),hip-h*.04)],skin,h*.047)
    a.box(x-half,shoulder,2*half,hip-shoulder+5,half*.45,shirtcol,INK,1.8)
    if preg:a.ellipse(x+half*.3,hip-h*.12,half*1.06,h*.145,shirtcol,INK,1.6)
    face(a,x,hy,r,style,hair,skin,shirtcol,old)
    if old:
        a.line([(x+half+h*.045,hip-h*.04),(x+half+h*.07,ground)],BROWN,3)
def baby(a,x,y,s=1):
    a.ellipse(x,y+35*s,32*s,36*s,LIGHT,BLUE,2)
    a.ellipse(x,y,26*s,27*s,SKIN,INK,1.6)
    a.line([(x-8*s,y-21*s),(x+5*s,y-26*s),(x+11*s,y-19*s)],HAIR,2)
    for side in [-1,1]:a.ellipse(x+side*9*s,y+1*s,2*s,2*s,INK)
    a.ellipse(x,y+12*s,7*s,5*s,PINK,RED,1)
    a.line([(x-26*s,y+26*s),(x+21*s,y+50*s)],BLUE,1.4)
    a.line([(x+26*s,y+24*s),(x-20*s,y+51*s)],BLUE,1.4)
def height_grid(a):
    for i in range(6):
        y=62+i*32;a.line([(40,y),(280,y)],LIGHT,1)
        a.line([(43,y),(52,y)],GRAY,1.5)
    a.line([(43,62),(43,254)],GRAY,2)
def age_art(a,k):
    a.panel()
    if k=="baby":baby(a,160,116,1.7)
    elif k=="toddler":
        figure(a,160,252,142,1.18,shirtcol=ORANGE)
        a.ellipse(242,230,16,16,RED,INK,1.5);a.line([(229,220),(255,241)],WHITE,2)
    elif k in ("children","teenagers","adults"):
        hs={"children":(127,142,114),"teenagers":(174,185,169),"adults":(190,205,196)}[k]
        for i,h in enumerate(hs):
            figure(a,77+i*83,251,h,skin=SKINS[i],style="shoulder" if i==1 else "short",shirtcol=[BLUE,ORANGE,TEAL][i])
    elif k in ("6-year-old boy","10-year-old girl","13-year-old boy","19-year-old girl"):
        n=int(k.split("-")[0]);h={6:135,10:157,13:180,19:197}[n]
        figure(a,153,251,h,skin=SKINS[n%4],style="shoulder" if "girl" in k else "short",shirtcol=PURPLE if n%2 else BLUE)
        a.box(211,77,68,43,7,LIGHT,GRAY,1);a.text(str(n),245,98,30,BLUE)
        a.text("years",245,135,13,INK)
    elif k in ("tall","average height","short"):
        height_grid(a)
        hs=[195,165,132];idx=["tall","average height","short"].index(k)
        for i,h in enumerate(hs):
            figure(a,88+77*i,252,h,shirtcol=TEAL if i==idx else GRAY,skin=SKINS[i])
        a.arrow(87+77*idx,45,87+77*idx,250-hs[idx]-4,RED)
    elif k in ("heavyset","average weight","thin/slim"):
        i=["heavyset","average weight","thin/slim"].index(k)
        for j,w in enumerate([1.55,1,.67]):
            figure(a,78+j*83,251,177,w,skin=SKINS[j],shirtcol=TEAL if i==j else GRAY)
        a.arrow(78+i*83,47,78+i*83,67,RED)
    elif k=="pregnant":
        figure(a,154,252,194,1.22,style="shoulder",shirtcol=PURPLE,preg=True)
        a.arrow(259,164,186,170,TEAL)
    elif k=="physically challenged":
        a.ellipse(164,248,79,8,PALE)
        a.ellipse(148,199,55,55,WHITE,INK,6)
        a.ellipse(148,199,43,43,LIGHT,GRAY,2)
        for i in range(8):
            z=i*math.pi/4;a.line([(148,199),(148+42*math.cos(z),199+42*math.sin(z))],GRAY,1.5)
        a.line([(106,183),(106,139),(167,139),(197,203),(223,203)],NAVY,8)
        a.ellipse(224,229,13,13,GRAY,INK,3)
        face(a,146,102,30,"short",HAIR,SKINS[1],TEAL)
        a.line([(145,145),(182,176),(201,215)],NAVY,14)
        a.line([(163,142),(185,165)],SKINS[1],9)
    elif k=="sight impaired/blind":
        figure(a,132,250,194,skin=SKINS[2],shirtcol=BLUE)
        a.line([(150,164),(233,249)],WHITE,5);a.line([(150,164),(233,249)],INK,1)
        a.line([(220,236),(233,249)],RED,5)
        a.box(57,246,220,12,3,GOLD);a.arrow(190,111,151,163,TEAL)
    elif k=="hearing impaired/deaf":
        face(a,149,137,67,"short",HAIR,SKINS[1],BLUE)
        a.ellipse(216,145,18,27,SKINS[1],BROWN,2)
        a.line([(220,121),(233,124),(236,142),(226,153)],TEAL,7)
        a.ellipse(226,153,5,5,TEAL,INK,1)
        a.arrow(278,101,239,127,RED)
    else:
        old=k in ("senior citizen","elderly")
        style="shoulder" if k in ("woman","attractive","middle-aged") else "short"
        hair="#c1c5c8" if old else "#8b5e42" if k=="middle-aged" else HAIR
        if k=="cute":
            baby(a,160,133,1.3);heart(a,242,82,18,PINK)
        elif k=="attractive":
            face(a,160,141,59,"wavy",hair,SKINS[2],PURPLE);star(a,69,97,14);star(a,253,87,16)
        elif k=="young":
            figure(a,160,251,176,shirtcol=ORANGE,skin=SKINS[1])
        else:
            figure(a,160,251,193 if not old else 175,skin=SKINS[2] if k=="man" else SKIN,hair=hair,style=style,shirtcol=PURPLE if style=="shoulder" else BLUE,old=old)
            if k=="middle-aged":a.box(210,67,62,34,5,LIGHT,GRAY,1);a.text("45",241,84,22,BLUE)
            if old:a.box(210,67,62,34,5,LIGHT,GRAY,1);a.text("70+" if k=="senior citizen" else "85+",241,84,20,BLUE)

def comb(a,x,y,w,h):
    a.box(x,y,w,h*.26,5,ORANGE,BROWN,2)
    for i in range(19):
        xx=x+7+i*(w-14)/18
        a.box(xx-1.5,y+h*.24,3,h*.73,1,ORANGE,BROWN,.7)
def brush(a,x,y,w,h):
    a.box(x+w*.36,y+h*.45,w*.28,h*.55,8,BROWN,INK,2)
    a.box(x,y,w,h*.54,18,WOOD,BROWN,2)
    for j in range(5):
        for i in range(6):
            xx=x+12+i*(w-24)/5;yy=y+10+j*(h*.54-20)/4
            a.ellipse(xx,yy,3,3,NAVY)
def scissors(a,x,y,s):
    a.ellipse(x,y+36*s,13*s,18*s,None,RED,7*s)
    a.ellipse(x+35*s,y+36*s,13*s,18*s,None,RED,7*s)
    a.poly([(x+3*s,y+19*s),(x+45*s,y-65*s),(x+27*s,y+9*s),(x+16*s,y+23*s)],SILVER,INK,1.4)
    a.poly([(x+32*s,y+19*s),(x-12*s,y-65*s),(x+7*s,y+9*s),(x+21*s,y+23*s)],SILVER,INK,1.4)
    a.ellipse(x+17*s,y+7*s,4*s,4*s,GRAY,INK,1)
def dryer(a,x,y,s):
    a.box(x,y,107*s,39*s,14*s,BLUE,INK,2)
    a.poly([(x+29*s,y+32*s),(x+58*s,y+32*s),(x+49*s,y+94*s),(x+28*s,y+94*s)],NAVY,INK,2)
    a.box(x+104*s,y+5*s,23*s,28*s,4,GRAY,INK,1.5)
    for i in range(3):
        a.line([(x+137*s,y+(8+i*12)*s),(x+161*s,y+(8+i*12)*s)],TEAL,2)
def rollers(a,x,y,w,h):
    for i,col in enumerate([PINK,TEAL,PURPLE]):
        xx=x+i*(w+12)
        a.box(xx,y+(i%2)*14,w,h,8,col,INK,2)
        a.ellipse(xx+w/2,y+(i%2)*14+4,w/2,10,shade(col,1.4),INK,1.3)
        for j in range(4):a.line([(xx+7,y+17+(i%2)*14+j*(h-24)/4),(xx+w-7,y+17+(i%2)*14+j*(h-24)/4)],shade(col,.72),1)
def hair_art(a,k):
    a.panel()
    if k=="brush":brush(a,93,55,134,195);return
    if k=="comb":comb(a,56,107,208,94);return
    if k=="scissors":scissors(a,127,158,1.65);return
    if k=="blow dryer":dryer(a,57,96,1.4);return
    if k=="rollers":rollers(a,61,92,58,143);return
    if k in ("cut hair","perm hair","set hair","color hair/dye hair"):
        face(a,124,137,54,"curly" if k=="perm hair" else "shoulder",HAIR,SKIN,TEAL)
        if k=="cut hair":
            scissors(a,229,150,.9);a.line([(185,203),(214,203)],RED,2)
            for i in range(4):a.line([(186+i*11,218),(177+i*11,238)],HAIR,2)
        elif k=="perm hair":
            rollers(a,207,102,19,58);a.arrow(245,193,182,161,TEAL)
        elif k=="set hair":
            for xx,yy in [(86,83),(124,73),(162,83)]:
                a.box(xx-12,yy-9,24,20,6,PINK,INK,1.3)
            dryer(a,210,155,.51)
        else:
            a.box(210,166,62,65,7,PURPLE,INK,1.5)
            a.ellipse(241,169,29,7,WHITE,INK,1)
            a.line([(259,97),(231,165)],BROWN,7)
            a.box(220,151,22,20,3,RED,INK,1)
            a.line([(143,74),(165,89),(178,119)],"#a84831",9)
        return
    styles={"short hair":"short","shoulder-length hair":"shoulder","long hair":"long","sideburns":"sideburns","bangs":"bangs","straight hair":"straight","wavy hair":"wavy","curly hair":"curly","bald":"bald","part":"part"}
    colors={"gray hair":"#a8afb8","red hair":"#ae4929","black hair":"#222631","blond hair":"#dcb55d","brown hair":"#805338"}
    sty=styles.get(k,"shoulder" if k in colors else "short")
    h=colors.get(k,HAIR)
    if sty=="long":face(a,160,111,62,sty,h,SKINS[1],PURPLE)
    else:face(a,160,134,59,sty,h,SKINS[1],TEAL,beard=k=="beard",mustache=k=="mustache")
    if k in ("sideburns","bangs","part","beard","mustache"):
        xx,yy={"sideburns":(210,132),"bangs":(160,112),"part":(151,82),"beard":(160,190),"mustache":(160,158)}[k]
        a.arrow(268,yy-32,xx+4,yy,RED)
    if k in colors:a.box(226,222,49,31,7,h,INK,1.5)

# Family diagrams: each target is identified by an outlined portrait and a
# labeled relationship path. Neutral diagrams depict several family structures.
def node(a,x,y,label,role="adult",focus=False,col=TEAL,skin=SKIN):
    rr=19 if role=="child" else 22
    a.ellipse(x,y,rr+6,rr+6,WHITE,TEAL if focus else GRAY,3 if focus else 1.2)
    a.ellipse(x,y+6,rr*.73,rr*.61,col,INK,1)
    a.ellipse(x,y-4,rr*.57,rr*.66,skin,INK,1)
    a.ellipse(x,y-rr*.35,rr*.57,rr*.3,"#c1c5c8" if role=="elder" else HAIR)
    for dx in [-1,1]:a.ellipse(x+dx*rr*.18,y-3,1.1,1.3,INK)
    a.box(x-43,y+rr+7,86,22,4,TEAL if focus else LIGHT,TEAL if focus else GRAY,1)
    a.text(label,x,y+rr+18,11.5,WHITE if focus else INK,max_width=82)
def connect(a,p,q,color=GRAY):
    x,y=p;X,Y=q
    if y==Y:a.line([(x+27,y),(X-27,Y)],color,2)
    else:a.line([(x,y+51),(x,(y+Y)/2+16),(X,(y+Y)/2+16),(X,Y-28)],color,1.8)
def pair(a,l,r,focus=(False,False),child=False,broken=False,step=False):
    a.panel();a.line([(106,95),(214,95)],RED if broken else TEAL,3)
    if broken:
        a.line([(153,85),(166,105)],WHITE,8);a.line([(154,87),(166,103)],RED,2)
    node(a,81,95,l,focus=focus[0],col=BLUE);node(a,239,95,r,focus=focus[1],col=PURPLE,skin=SKINS[1])
    if child:
        a.line([(160,96),(160,170)],GRAY,2);node(a,160,199,"Child","child",col=ORANGE)
    else:
        if broken:
            a.arrow(147,191,83,191,RED);a.arrow(173,191,237,191,RED)
        else:heart(a,160,198,34)
def relation(a,k):
    a.panel()
    # The map positions are chosen by the meaning, not by word ID.
    if k in ("married","divorced","husband","(Tito's) wife"):
        pair(a,"Husband","Wife",(k=="husband",k=="(Tito's) wife"),broken=k=="divorced");return
    if k in ("grandparents","grandmother","grandfather","grandson"):
        a.line([(81,81),(239,81)],TEAL,2);a.line([(160,81),(160,141)],GRAY,2);a.line([(160,174),(160,204)],GRAY,2)
        node(a,81,80,"Grandmother","elder",k in ("grandparents","grandmother"),PURPLE)
        node(a,239,80,"Grandfather","elder",k in ("grandparents","grandfather"),BLUE,SKINS[1])
        # Smaller middle generation connects generations visually.
        a.ellipse(160,143,16,16,WHITE,GRAY,1.5);a.ellipse(160,139,7,9,SKIN,INK,1)
        a.text("Parent",160,165,11,INK)
        node(a,160,218,"Grandson","child",k=="grandson",ORANGE);return
    if k in ("parents","mother","father","daughter","son","sister","brother"):
        a.line([(107,76),(213,76)],TEAL,2);a.line([(160,76),(160,158),(80,158),(80,174)],GRAY,2);a.line([(160,158),(240,158),(240,174)],GRAY,2)
        node(a,81,76,"Mother",focus=k in ("parents","mother"),col=PURPLE)
        node(a,239,76,"Father",focus=k in ("parents","father"),col=BLUE,skin=SKINS[1])
        labels=("Sister","Brother") if k in ("sister","brother") else ("Daughter","Son")
        node(a,81,207,labels[0],"child",k==labels[0].lower(),ORANGE)
        node(a,239,207,labels[1],"child",k==labels[1].lower(),TEAL,SKINS[1]);return
    if k in ("aunt","uncle","cousin","niece","nephew"):
        a.line([(81,76),(239,76)],GRAY,2)
        a.line([(81,128),(81,178)],GRAY,2);a.line([(239,128),(239,178)],GRAY,2)
        if k in ("niece","nephew"):
            node(a,81,76,"You",col=BLUE);node(a,239,76,"Sibling",col=PURPLE)
            node(a,81,207,"Your child","child",col=ORANGE)
            node(a,239,207,"Niece" if k=="niece" else "Nephew","child",True,TEAL)
        else:
            node(a,81,76,"Your parent",col=BLUE)
            node(a,239,76,"Aunt" if k=="aunt" else "Uncle",focus=k!="cousin",col=PURPLE)
            node(a,81,207,"You","child",col=ORANGE);node(a,239,207,"Cousin","child",k=="cousin",TEAL)
        return
    if k.endswith("-in-law"):
        role=k.replace("-"," ").title()
        a.line([(81,191),(239,191)],TEAL,3);a.line([(239,160),(239,108)],GRAY,2)
        node(a,81,191,"You",col=BLUE);node(a,239,191,"Spouse",col=PURPLE)
        node(a,239,75,role,"elder" if k.startswith(("mother","father")) else "adult",True,ORANGE)
        a.text("Spouse's family",98,73,16,BLUE,max_width=115)
        return
    if k in ("single mother","single father"):
        a.line([(160,104),(160,173)],GRAY,2)
        node(a,160,83,"Mother" if k=="single mother" else "Father",focus=True,col=PURPLE if k=="single mother" else BLUE)
        node(a,160,207,"Child","child",col=ORANGE);return
    if k=="remarried":
        a.line([(105,78),(215,78)],RED,2);a.line([(155,70),(165,86)],WHITE,6)
        node(a,81,78,"Former spouse",col=GRAY);node(a,239,78,"Adult",col=BLUE)
        a.line([(239,130),(239,157),(81,157),(81,181)],TEAL,3)
        node(a,81,207,"New spouse",focus=True,col=PURPLE);heart(a,220,212,23);return
    if k in ("stepfather","stepmother","stepsister","stepbrother"):
        a.line([(107,76),(213,76)],TEAL,3)
        a.line([(81,130),(81,178)],GRAY,2);a.line([(239,130),(239,178)],GRAY,2)
        node(a,81,76,"Your parent",col=BLUE)
        node(a,239,76,"Stepfather" if k=="stepfather" else "Stepmother" if k=="stepmother" else "New spouse",focus=k in ("stepfather","stepmother"),col=PURPLE)
        node(a,81,207,"You","child",col=ORANGE)
        node(a,239,207,"Stepsister" if k=="stepsister" else "Stepbrother" if k=="stepbrother" else "Their child","child",k in ("stepsister","stepbrother"),TEAL);return
    if k in ("half brother","half sister"):
        # Shared parent, different other parents.
        a.line([(72,77),(160,77),(248,77)],TEAL,2)
        a.line([(72,127),(72,177)],GRAY,2);a.line([(248,127),(248,177)],GRAY,2)
        a.line([(160,127),(160,155),(72,155)],TEAL,2);a.line([(160,155),(248,155)],TEAL,2)
        node(a,65,75,"Other parent",col=GRAY);node(a,160,75,"Shared parent",focus=True,col=BLUE);node(a,255,75,"Other parent",col=GRAY)
        node(a,72,207,"You","child",col=ORANGE);node(a,248,207,"Half brother" if k=="half brother" else "Half sister","child",True,TEAL);return
    raise ValueError(k)

def bed(a,x=47,y=166,w=226,h=82):
    a.box(x,y,w,h,8,WOOD,BROWN,2)
    a.box(x+4,y+3,w-8,h*.7,6,WHITE,GRAY,1.5)
    a.box(x+8,y+9,w*.3,h*.29,8,LIGHT,GRAY,1)
    a.box(x+w*.36,y+7,w*.59,h*.63,6,BLUE,INK,1.5)
    a.line([(x+w*.39,y+19),(x+w*.91,y+19)],"#77acd4",3)
    for xx in [x+15,x+w-15]:a.line([(xx,y+h),(xx,y+h+15)],BROWN,6)
def desk(a,x=48,y=192,w=224,h=60):
    a.box(x,y,w,h,5,WOOD,BROWN,2)
    a.line([(x+15,y+h),(x+15,y+h+11)],BROWN,6)
    a.line([(x+w-15,y+h),(x+w-15,y+h+11)],BROWN,6)
def laptop(a,x,y,w=95,h=62):
    a.box(x,y,w,h,5,NAVY,INK,2);a.box(x+5,y+5,w-10,h-11,3,LIGHT)
    a.poly([(x,y+h),(x+w,y+h),(x+w+12,y+h+9),(x-12,y+h+9)],GRAY,INK,1.2)
def book(a,x,y,w,h):
    a.poly([(x,y),(x+w/2,y+8),(x+w,y),(x+w,y+h),(x+w/2,y+h+8),(x,y+h)],WHITE,GRAY,1.5)
    a.line([(x+w/2,y+8),(x+w/2,y+h+8)],GRAY,1.4)
    for j in range(3):
        for side in [0,1]:
            xx=x+side*w/2+6;yy=y+14+j*h*.2
            a.line([(xx,yy),(xx+w/2-12,yy)],GRAY,1)
def plate(a,x,y,r=34,food=True):
    a.ellipse(x,y,r,r*.55,WHITE,GRAY,1.5)
    a.ellipse(x,y,r*.73,r*.38,LIGHT,GRAY,1)
    if food:
        a.ellipse(x-7,y,15,9,GOLD,BROWN,1)
        for i in range(3):a.ellipse(x+12+i*4,y-4+i*3,5,5,GREEN,TEAL,1)
def mug(a,x,y,w=27,h=33):
    a.ellipse(x+w,y+h*.4,9,10,None,BLUE,3);a.box(x,y,w,h,4,LIGHT,BLUE,1.5)
    a.ellipse(x+w/2,y+3,w*.46,5,BROWN,INK,1)
def pot(a,x,y,w=87,h=50):
    a.box(x,y,w,h,8,GRAY,INK,2);a.line([(x-11,y+13),(x,y+13)],INK,6);a.line([(x+w,y+13),(x+w+11,y+13)],INK,6)
    a.ellipse(x+w/2,y,w/2,8,SILVER,INK,1.5);a.box(x+w*.42,y-9,w*.16,10,3,INK)
    for i in range(3):a.line([(x+20+i*23,y-16),(x+16+i*23,y-28),(x+22+i*23,y-40)],GRAY,2)
def school(a,x,y,w=140):
    a.box(x,y+33,w,90,4,PALE,BROWN,2)
    a.poly([(x-9,y+36),(x+w/2,y),(x+w+9,y+36)],RED,INK,2)
    a.box(x+w*.4,y+77,w*.2,46,3,BLUE,INK,1)
    for i in [0,1]:a.box(x+16+i*(w-57),y+54,27,22,2,LIGHT,GRAY,1)
    a.text("SCHOOL",x+w/2,y+44,13,INK,max_width=w-8)
def vehicle(a,x,y,w,h,col,bus=False):
    a.box(x,y,w,h,12,col,INK,2)
    if not bus:
        a.poly([(x+w*.21,y),(x+w*.35,y-h*.55),(x+w*.7,y-h*.55),(x+w*.87,y)],col,INK,2)
        a.poly([(x+w*.36,y-3),(x+w*.4,y-h*.43),(x+w*.62,y-h*.43),(x+w*.73,y-3)],LIGHT,INK,1.5)
    else:
        for i in range(4):a.box(x+10+i*(w-18)/4,y+9,(w-24)/4-4,h*.42,3,LIGHT,INK,1.3)
        a.text("SCHOOL BUS",x+w/2,y+h*.73,13,INK,max_width=w-15)
    for xx in [x+w*.18,x+w*.82]:a.ellipse(xx,y+h,14,14,INK);a.ellipse(xx,y+h,6,6,GRAY)
def chair(a,x,y,w=80,h=95):
    a.box(x,y,w,h*.67,12,PURPLE,INK,2)
    a.box(x-6,y+h*.53,w+12,h*.35,10,shade(PURPLE,1.25),INK,2)
    for xx in [x+5,x+w-5]:a.line([(xx,y+h*.86),(xx,y+h)],BROWN,5)
def routine(a,k):
    a.panel()
    if k in ("wake up","get up","go to bed","go to sleep"):
        night=k in ("go to bed","go to sleep")
        a.box(44,55,87,77,6,NAVY if night else "#b7e2fa",GRAY,1.5)
        if night:moon(a,85,86,17,NAVY);star(a,111,68,5,WHITE)
        else:sun(a,85,89,16)
        clock(a,248,90,31,10 if night else 7,0)
        bed(a)
        if k=="wake up":
            a.ellipse(89,177,21,22,SKIN,INK,1.5)
            for i in [-1,1]:a.ellipse(89+i*7,176,2,3,INK)
            a.arrow(89,151,89,135,TEAL)
        elif k=="go to sleep":
            a.ellipse(89,177,21,22,SKIN,INK,1.5)
            for i in [-1,1]:a.line([(89+i*7-3,176),(89+i*7+3,176)],INK,1.5)
            a.text("Z z z",144,140,19,NAVY)
        else:
            figure(a,191,256,172,shirtcol=PURPLE if night else ORANGE)
            a.arrow(139 if night else 193,133,193 if night else 139,157,TEAL)
        return
    if k=="take a shower":
        a.box(61,57,198,202,6,LIGHT,GRAY,1.5)
        for j in range(5):a.line([(62,91+j*32),(258,91+j*32)],WHITE,2)
        a.line([(234,71),(234,91),(192,91)],GRAY,7);a.ellipse(184,96,23,7,GRAY,INK,1.2)
        for j in range(6):
            for i in range(4):a.line([(157+i*17,110+j*17),(155+i*17,118+j*17)],BLUE,1.5)
        # Privacy curtain obscures the body.
        face(a,119,126,24,"short",HAIR,SKIN,TEAL)
        a.box(67,157,183,91,4,"#79c7ca",TEAL,1.5)
        return
    if k=="get dressed":
        figure(a,103,251,185,shirtcol=LIGHT)
        shirt(a,171,80,102,126,RED);a.arrow(217,217,146,192,TEAL);return
    if k in ("eat breakfast","make lunch","cook dinner","have dinner"):
        if k=="have dinner":
            person(a,88,120,31,BLUE);person(a,232,120,31,PURPLE)
            desk(a,40,193,240,59);plate(a,88,215,31);plate(a,232,215,31);pot(a,125,174,70,38)
        elif k=="eat breakfast":
            person(a,122,120,38,TEAL);desk(a)
            plate(a,120,214,38);mug(a,201,193);a.ellipse(120,211,14,9,WHITE);a.ellipse(120,211,6,6,GOLD);arm(a,152,165,167,204)
        elif k=="make lunch":
            person(a,111,117,37,BLUE);desk(a)
            a.box(156,174,107,66,6,TEAL,INK,2);a.box(161,178,97,24,4,LIGHT)
            a.poly([(58,226),(109,183),(150,226)],GOLD,BROWN,2);a.line([(68,218),(141,218)],GREEN,5)
            arm(a,142,166,176,188)
        else:
            person(a,108,109,37,ORANGE);desk(a)
            a.box(139,178,125,65,5,NAVY,INK,2)
            pot(a,158,164,87,56);arm(a,134,158,166,183)
        return
    if k in ("take the children to school","pick up the children"):
        school(a,150,63,122)
        figure(a,78,252,167,shirtcol=BLUE);figure(a,144,252,111,shirtcol=ORANGE)
        a.arrow(137 if k=="take the children to school" else 252,139,199 if k=="take the children to school" else 188,139,TEAL)
        a.box(151,183,22,40,5,RED,INK,1.5);return
    if k=="take the bus to school":
        school(a,151,54,122);vehicle(a,50,175,222,67,GOLD,True);return
    if k in ("drive to work/go to work","leave work"):
        a.box(195,61,72,122,4,GRAY,INK,1.5)
        for j in range(4):
            for i in range(2):a.box(204+i*29,72+j*23,21,15,2,LIGHT,INK,1)
        a.box(220,153,25,30,2,NAVY)
        vehicle(a,43,193,158,49,BLUE if k.startswith("drive") else RED)
        a.arrow(125 if k.startswith("drive") else 240,119,188 if k.startswith("drive") else 151,119,TEAL);return
    if k in ("be in school","work","do homework"):
        if k=="be in school":
            a.box(54,59,212,64,5,TEAL,INK,2);a.text("2 + 3 = 5",160,90,23,WHITE)
            for i in range(3):person(a,83+i*77,163,24,[BLUE,PURPLE,ORANGE][i])
            desk(a,43,218,234,32);book(a,111,211,97,30)
        else:
            person(a,140,120,39,BLUE if k=="work" else ORANGE);desk(a)
            if k=="work":laptop(a,143,141,106,65);a.box(59,205,60,33,4,WHITE,GRAY,1)
            else:book(a,105,174,137,66);a.line([(230,163),(185,208)],GOLD,7);arm(a,168,165,186,204)
        return
    if k=="go to the market":
        a.box(47,74,226,115,3,PALE,BROWN,2)
        for i in range(6):a.box(47+i*37,65,37,29,3,RED if i%2==0 else WHITE,INK,1)
        for j in range(2):
            for i in range(6):a.ellipse(65+i*35,117+j*38,12,10,[RED,ORANGE,GREEN][(i+j)%3],BROWN,1)
        figure(a,99,254,130,shirtcol=BLUE);bag(a,180,194,74,62,WOOD);return
    if k=="clean the house":
        a.box(39,57,242,203,5,LIGHT,GRAY,1)
        a.box(39,207,242,53,3,PALE);figure(a,129,249,172,shirtcol=TEAL)
        a.line([(173,145),(229,237)],BROWN,5);a.poly([(209,225),(245,226),(259,245),(211,250)],GOLD,BROWN,1.5)
        for i in range(4):star(a,221+i%2*29,87+i//2*24,7,GOLD)
        return
    if k=="come home/get home":
        home(a,138,84,1.95)
        figure(a,70,252,162,shirtcol=BLUE);bag(a,96,202,46,42,WOOD);a.arrow(115,148,177,148,TEAL);return
    if k=="watch TV":
        a.box(159,65,121,86,7,NAVY,INK,2);a.box(166,72,107,68,4,LIGHT)
        sun(a,245,95,10);a.poly([(169,133),(193,100),(222,133)],TEAL)
        a.line([(219,152),(219,169)],INK,4);a.box(188,168,62,7,3,INK)
        chair(a,47,145,100,105);person(a,96,144,29,ORANGE)
        a.box(131,192,24,9,2,INK);return
    if k=="relax":
        chair(a,78,121,164,139)
        person(a,154,123,35,TEAL);a.line([(143,168),(196,209)],NAVY,18);a.line([(196,209),(234,218)],NAVY,16)
        mug(a,235,177,25,31);a.ellipse(123,124,5,2,INK);a.ellipse(165,124,5,2,INK)
        return
    if k=="read the paper":
        person(a,160,110,42,BLUE)
        a.poly([(50,155),(160,167),(270,155),(270,243),(160,255),(50,243)],WHITE,GRAY,2)
        a.text("NEWS",106,177,22,BLUE)
        for j in range(4):
            a.line([(63,197+j*10),(144,197+j*10)],GRAY,1.5);a.line([(176,197+j*10),(256,197+j*10)],GRAY,1.5)
        a.box(176,172,80,19,3,LIGHT,GRAY,1);arm(a,105,157,57,204);arm(a,213,157,263,204);return
    if k=="exercise":
        face(a,156,83,27,"short",HAIR,SKIN,TEAL)
        a.line([(156,121),(156,184)],TEAL,32)
        for side in [-1,1]:
            a.line([(156+side*7,179),(156+side*39,250)],NAVY,14)
            a.line([(156+side*17,130),(156+side*63,103)],SKIN,12)
            x=156+side*63;a.line([(x-20,101),(x+20,101)],INK,5)
            for dx in [-1,1]:a.box(x+dx*20-6,86,12,30,3,GRAY,INK,2)
        return
    raise ValueError(k)

def plan():
    rows=[]
    def add(t,s,k,draw,kind="word",page=0):
        id=t+"_"+s;rows.append((id,identity(id,k,kind,page),draw))
    ages=["children","baby","toddler","6-year-old boy","10-year-old girl","teenagers","13-year-old boy","19-year-old girl","adults","woman","man","senior citizen","young","middle-aged","elderly","tall","average height","short","pregnant","heavyset","average weight","thin/slim","attractive","cute","physically challenged","sight impaired/blind","hearing impaired/deaf"]
    for i,k in enumerate(ages):add("t016","0"+str(i+1),k,lambda a,k=k:age_art(a,k))
    hairs=[("03","long hair"),("04","short hair"),("05","shoulder-length hair"),("06","beard"),("07","sideburns"),("08","bangs"),("09","straight hair"),("010","wavy hair"),("011","curly hair"),("012","bald"),("013","gray hair"),("014","red hair"),("015","black hair"),("016","blond hair"),("017","brown hair"),("018","brush"),("019","scissors"),("020","blow dryer"),("021","rollers"),("022","comb"),("04_add1","part"),("05_add1","mustache")]
    for s,k in hairs:add("t017",s,k,lambda a,k=k:hair_art(a,k))
    for s,k in zip("ABCD",["cut hair","perm hair","set hair","color hair/dye hair"]):add("t017","0"+s,k,lambda a,k=k:hair_art(a,k),"action")
    family=["grandparents","grandmother","grandfather","parents","mother","father","grandson","sister","brother","aunt","uncle","cousin","mother-in-law","father-in-law","sister-in-law","brother-in-law","niece","nephew","husband","(Tito's) wife","daughter","son","married","divorced","single mother","single father","remarried","stepfather","half brother","half sister","stepmother","stepsister","stepbrother"]
    for i,k in enumerate(family):
        page=int(i>=22);add("t018",str(page)+str(i+1),k,lambda a,k=k:relation(a,k),page=page)
    routines=["wake up","get up","take a shower","get dressed","eat breakfast","make lunch","take the children to school","take the bus to school","drive to work/go to work","be in school","work","go to the market","leave work","clean the house","pick up the children","cook dinner","come home/get home","have dinner","watch TV","do homework","relax","read the paper","exercise","go to bed","go to sleep"]
    for i,k in enumerate(routines):
        page=int(i>=13);add("t019",str(page)+chr(65+i),k,lambda a,k=k:routine(a,k),"phrase" if i in (6,7,8) else "action",page)
    assert len(rows)==111 and len(set(r[0] for r in rows))==111
    for t,expected in EXPECTED.items():
        actual=digest([(i,h) for i,h,_ in rows if i.startswith(t+"_")])
        print(f"{t}: expected {expected}, calculated {actual}",flush=True)
        assert actual==expected,f"Corpus identity mismatch {t}: {actual}"
    return rows
def main():
    rows=plan()
    m=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"]:e for e in m["entries"]}; hashes={e["sha256"] for e in m["entries"]}
    new=[]
    for id,h,draw in rows:
        if id in ids:
            assert ids[id]["identitySha256"]==h
            continue
        path=FOLDER/(id+".png")
        assert not path.exists()
        a=Art();draw(a);a.save(path)
        raw=path.read_bytes();sha=hashlib.sha256(raw).hexdigest()
        assert sha not in hashes,f"Duplicate raster {id}"
        hashes.add(sha)
        with Image.open(path) as im:
            im.load();assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":h,"file":path.name,"sha256":sha,"bytes":len(raw),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted educational 2D raster artwork; custom vector-drawn people, relationships or activity scene"})
    m["entries"].extend(new)
    MANIFEST.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated {len(new)} new PNGs; total {len(m['entries'])}")
    for t,expected in EXPECTED.items():
        actual=digest([(e["wordId"],e["identitySha256"]) for e in m["entries"] if e["wordId"].startswith(t+"_")])
        assert actual==expected
        print(f"{t}: {actual[0]} exact identities PASS")
if __name__=="__main__":main()
