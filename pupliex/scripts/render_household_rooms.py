"""Additional original household object and activity artwork."""
from render_household_objects import *
def tray(a,x=43,y=113,w=234,h=113):
    rect(a,x,y,w,h,WOOD,BROWN,14);rect(a,x+11,y+11,w-22,h-22,PALE,BROWN,10)
    for xx in [x+2,x+w-13]:rect(a,xx,y+h*.35,11,h*.3,DARK)
def utensil(a,k,x=160,y=65,s=1):
    if k=="fork":
        for i in range(4):line(a,x-18*s+i*12*s,y,x-18*s+i*12*s,y+52*s,GRAY,5*s)
        rect(a,x-22*s,y+40*s,44*s,21*s,SILVER);line(a,x,y+58*s,x,y+183*s,GRAY,11*s)
    elif k=="knife":
        poly(a,[(x-11*s,y),(x+24*s,y+28*s),(x+18*s,y+99*s),(x-11*s,y+99*s)],SILVER)
        rect(a,x-15*s,y+96*s,30*s,90*s,DARK)
    else:
        a.ellipse(x,y+34*s,26*s,35*s,SILVER,GRAY,2)
        a.ellipse(x,y+31*s,18*s,24*s,WHITE,GRAY,1)
        line(a,x,y+62*s,x,y+187*s,GRAY,11*s)
def candle(a,x=160,y=93,s=1,holder=False):
    if holder:
        a.ellipse(x,y+139*s,45*s,10*s,GOLD,BROWN,1.5)
        line(a,x,y+95*s,x,y+139*s,BROWN,12*s)
        a.ellipse(x,y+92*s,35*s,10*s,GOLD,BROWN,1.5)
    rect(a,x-22*s,y+18*s,44*s,77*s,WHITE,GRAY)
    line(a,x,y+18*s,x,y+4*s,INK,2)
    poly(a,[(x,y-30*s),(x-13*s,y-6*s),(x,y+8*s),(x+13*s,y-6*s)],ORANGE,RED)
    a.ellipse(x,y-4*s,5*s,9*s,GOLD)
def vase(a,x=160,y=150,s=1):
    poly(a,[(x-22*s,y-51*s),(x+22*s,y-51*s),(x+16*s,y-7*s),(x+45*s,y+37*s),(x+31*s,y+94*s),(x-31*s,y+94*s),(x-45*s,y+37*s),(x-16*s,y-7*s)],TEAL,INK)
    a.ellipse(x,y-51*s,22*s,7*s,LIGHT,GRAY,1.5)
    for i in range(3):
        xx=x+(i-1)*35*s;yy=y-99*s-(i%2)*14*s
        line(a,x,y-45*s,xx,yy,GREEN,3)
        for j in range(5):
            t=j*math.pi*2/5;circle(a,xx+9*s*math.cos(t),yy+9*s*math.sin(t),7*s,PINK,RED)
        circle(a,xx,yy,5*s,GOLD,BROWN)
def teapot(a,k):
    if k=="sugar":
        bowl(a,160,164,76);a.ellipse(160,151,78,22,WHITE,GRAY,2);circle(a,160,127,12,GOLD);return
    a.ellipse(153,168,76,66,WHITE,GRAY,2)
    arc(a,224,162,37,44,270,450,GRAY,10)
    poly(a,[(89,161),(44,105),(31,119),(77,186)],WHITE,GRAY)
    if k=="teapot":a.ellipse(153,105,59,14,WHITE,GRAY,2);circle(a,153,92,11,GOLD)
    else:poly(a,[(89,114),(211,114),(195,137),(107,137)],LIGHT,GRAY)
    for j in range(3):circle(a,119+j*34,178,7,TEAL)
def dining(a,k):
    a.panel()
    if k=="china":cabinet(a,66,52,188,205,True)
    elif k=="dishes":
        for j in range(4):a.ellipse(110,196-j*13,64,23,WHITE,GRAY,1.5)
        bowl(a,222,166,48);cup(a,217,90,26,TEAL)
    elif k in ("platter","serving","plate"):
        if k=="platter":a.ellipse(160,161,116,66,WHITE,GRAY,2);a.ellipse(160,161,97,47,LIGHT,GRAY,1)
        elif k=="serving":bowl(a,160,161,105);forbidden=False
        else:a.ellipse(160,157,98,98,WHITE,GRAY,2);a.ellipse(160,157,76,76,LIGHT,GRAY,1.8)
    elif k=="fan":
        line(a,160,55,160,126,GRAY,8)
        for i in range(3):
            t=i*2*math.pi/3
            poly(a,[(160+u*math.cos(t)-v*math.sin(t),146+u*math.sin(t)+v*math.cos(t)) for u,v in [(12,-11),(93,-25),(111,-9),(105,13),(12,12)]],WOOD,BROWN)
        circle(a,160,146,22,GRAY);line(a,160,168,160,224,GRAY,2);circle(a,160,227,6,GOLD)
    elif k=="fixture":
        rect(a,115,60,90,17,GRAY);line(a,160,77,160,118,GRAY,6)
        poly(a,[(115,118),(205,118),(253,202),(67,202)],GOLD,BROWN)
        a.ellipse(160,202,93,20,WHITE,GRAY,2)
    elif k in ("candle","candlestick"):candle(a,s=1.4,holder=k=="candlestick")
    elif k=="vase":vase(a)
    elif k=="tray":tray(a)
    elif k in ("teapot","sugar","creamer"):teapot(a,k)
    elif k in ("salt","pepper"):
        color=WHITE if k=="salt" else BROWN
        rect(a,109,110,102,134,color,GRAY,21);a.ellipse(160,110,51,23,SILVER,GRAY,2)
        for i in range(5):circle(a,140+i*10,108+(i%2)*6,2.7,DARK)
        a.text("S" if k=="salt" else "P",160,183,48,BLUE if k=="salt" else WHITE)
    elif k=="chair":
        for xx in [96,224]:line(a,xx,66,xx,257,BROWN,9)
        rect(a,92,65,136,76,WOOD,BROWN);rect(a,75,174,170,22,WOOD,BROWN)
        for xx in [83,237]:line(a,xx,193,xx,256,BROWN,8)
        for i in range(4):line(a,107+i*34,144,107+i*34,173,BROWN,4)
    elif k in ("table","tablecloth"):
        for xx in [79,241]:line(a,xx,163,xx,254,BROWN,12)
        a.ellipse(160,149,119,44,WOOD,BROWN,2)
        if k=="tablecloth":
            poly(a,[(41,149),(279,149),(255,233),(220,216),(182,237),(143,218),(103,238),(65,220)],CLOTH,PURPLE)
            for i in range(5):line(a,62+i*48,164,77+i*42,217,PURPLE,1.5)
    elif k=="napkin":poly(a,[(69,205),(160,80),(251,205)],CLOTH,PURPLE);line(a,160,80,160,205,PURPLE,2)
    elif k=="mat":
        rect(a,45,101,230,136,TEAL,INK,9)
        for i in range(9):line(a,51,112+i*13,269,112+i*13,shade(TEAL,1.4),1.5)
        plate(a,160,165,62,False)
    elif k in ("fork","knife","spoon"):utensil(a,k)
    elif k=="bowl":bowl(a)
    elif k=="glass":
        poly(a,[(91,76),(229,76),(210,244),(110,244)],LIGHT,GRAY)
        a.ellipse(160,76,69,15,WHITE,GRAY,2)
        line(a,106,92,120,226,WHITE,5)
    elif k=="cup":cup(a,149,158,53,WHITE);a.ellipse(149,205,85,15,WHITE,GRAY,1.5)
    elif k=="mug":cup(a,144,154,62,BLUE)
    else:raise ValueError(k)
    if k=="serving":
        for j in range(4):a.ellipse(117+j*29,159,17,9,GREEN,TEAL,1)
def hearth(a,k):
    rect(a,59,72,202,179,WOOD,BROWN,2)
    rect(a,91,111,138,140,DARK,INK,4)
    if k in ("fireplace","fire","screen"):
        for i in range(3):
            xx=117+i*42;poly(a,[(xx-19,222),(xx-25,188),(xx,141+i%2*19),(xx+6,183),(xx+21,176),(xx+23,222)],ORANGE,RED)
            a.ellipse(xx,216,16,25,GOLD)
        for j in range(3):rect(a,100+j*38,222,60,13,BROWN)
    rect(a,45,71,230,18,shade(WOOD,.8),BROWN)
    if k=="screen":
        for i in range(8):line(a,94+i*19,112,94+i*19,248,GRAY,2)
        for i in range(8):line(a,92,116+i*18,229,116+i*18,GRAY,1)
    if k=="mantel":arrow(a,160,42,160,69)
def picture(a,x=52,y=62,w=216,h=185,photo=False):
    rect(a,x,y,w,h,BROWN,INK,3);rect(a,x+9,y+9,w-18,h-18,WHITE,GRAY)
    rect(a,x+18,y+18,w-36,h-36,LIGHT,GRAY)
    if photo:
        person(a,x+w*.5,y+h*.40,min(35,w*.16),TEAL)
    else:
        poly(a,[(x+19,y+h-19),(x+w*.35,y+h*.35),(x+w*.62,y+h-19)],TEAL)
        poly(a,[(x+w*.47,y+h-19),(x+w*.73,y+h*.39),(x+w-19,y+h-19)],GREEN)
        circle(a,x+w*.76,y+h*.25,17,GOLD)
def rug(a,x=47,y=107,w=226,h=132,c=TEAL):
    rect(a,x,y,w,h,c,INK,3);rect(a,x+9,y+9,w-18,h-18,None,GOLD,1)
    for i in range(3):
        xx=x+w*(i+1)/4;poly(a,[(xx,y+19),(xx+25,y+h/2),(xx,y+h-19),(xx-25,y+h/2)],shade(c,1.4),GOLD)
    for j in range(12):
        for side in [-1,1]:line(a,x+8+j*(w-16)/11,y if side==-1 else y+h,x+8+j*(w-16)/11,y-10 if side==-1 else y+h+10,GOLD,2)
def living(a,k):
    a.panel()
    if k=="bookcase":shelf(a,books=True)
    elif k=="basket":basket(a)
    elif k=="track":
        line(a,48,81,272,81,GRAY,9)
        for j in range(3):
            x=78+j*81;line(a,x,81,x,116,GRAY,5);poly(a,[(x-15,113),(x+15,113),(x+26,162),(x-26,162)],DARK)
            poly(a,[(x-24,165),(x+24,165),(x+42,234),(x-42,234)],GOLD,None)
    elif k=="bulb":bulb(a,s=1.25)
    elif k in ("ceiling","wall","carpet"):
        room(a)
        if k=="ceiling":poly(a,[(35,47),(285,47),(252,87),(68,87)],PALE,GRAY);arrow(a,160,135,160,79)
        elif k=="wall":picture(a,107,76,107,80);arrow(a,65,144,104,144)
        else:rug(a,52,207,216,42,BLUE)
    elif k in ("mantel","fireplace","fire","screen"):
        hearth(a,k)
        if k=="fire":arrow(a,242,140,206,185)
    elif k=="logs":
        for x,y in [(63,182),(117,143),(88,108)]:
            rect(a,x,y,160,47,BROWN,INK,14);a.ellipse(x+160,y+23,22,23,WOOD,BROWN,2)
            for r in [7,15]:a.ellipse(x+160,y+23,r,r,None,BROWN,1)
    elif k=="wallunit":
        cabinet(a,39,56,242,202,True);tv(a,107,126,106,65)
    elif k=="stereo":
        rect(a,119,106,82,124,GRAY);rect(a,128,118,64,21,DARK)
        for xx in [43,211]:
            rect(a,xx,87,66,157,DARK);circle(a,xx+33,124,17,GRAY);circle(a,xx+33,194,25,GRAY);circle(a,xx+33,194,12,INK)
        for i in range(3):circle(a,138+i*21,172,6,BLUE)
    elif k=="floorlamp":lamp(a,y=71,s=1.25,floor=True)
    elif k=="drapes":drapes(a)
    elif k=="window":win(a,64,70,192,165);rect(a,51,235,218,15,WOOD)
    elif k=="plant":plant(a,160,155,1.1)
    elif k=="sofa":couch(a)
    elif k=="pillow":pillow(a,c=PINK)
    elif k in ("endtable","coffeetable"):
        w=121 if k=="endtable" else 222;x=(320-w)/2
        y=105 if k=="endtable" else 154
        for xx in [x+13,x+w-13]:line(a,xx,y+20,xx,250,BROWN,10)
        rect(a,x,y,w,28,WOOD,BROWN)
        if k=="endtable":lamp(a,160,55,.5)
        else:book(a,109,126,104,28)
    elif k=="magazine":
        poly(a,[(61,129),(259,129),(231,248),(89,248)],WOOD,BROWN)
        for j in range(4):rect(a,87+j*41,74+j%2*15,39,131,[BLUE,RED,TEAL,PURPLE][j],INK,2)
        line(a,72,158,248,158,BROWN,5)
    elif k=="armchair":couch(a,81,77,158,169,BLUE)
    elif k=="loveseat":couch(a,66,103,188,142,TEAL)
    elif k=="tv":tv(a)
    elif k=="painting":picture(a)
    else:raise ValueError(k)
def tub(a):
    rect(a,52,141,216,96,WHITE,GRAY,21)
    a.ellipse(160,141,108,29,WHITE,GRAY,2);a.ellipse(160,141,88,18,WATER,BLUE,1)
    for xx in [81,239]:line(a,xx,235,xx,251,GRAY,8)
    tap(a,240,66,.48)
def mat(a,c=TEAL,texture=True):
    rect(a,44,103,232,124,c,INK,12)
    for i in range(8):
        for j in range(4):
            xx=59+i*28;yy=120+j*28
            if texture:a.ellipse(xx,yy,6,6,shade(c,1.3),shade(c,.8),1)
            else:line(a,xx-7,yy,xx+7,yy,shade(c,1.4),2)
def bathroom(a,k):
    a.panel()
    if k=="hamper":basket(a,69,93,182,154,PALE);rect(a,62,83,196,18,WOOD,BROWN)
    elif k=="tub":tub(a)
    elif k=="rubbermat":mat(a,GRAY)
    elif k=="drain":
        circle(a,160,157,87,SILVER,GRAY);circle(a,160,157,69,GRAY,DARK)
        for i in range(5):
            for j in range(5):
                x=108+i*26;y=105+j*26
                if math.hypot(x-160,y-157)<62:circle(a,x,y,8,DARK)
    elif k in ("hot","cold","faucet"):
        tap(a,160,85,1.1,k!="faucet",k=="hot")
        if k!="faucet":
            a.box(215,68,56,30,5,RED if k=="hot" else BLUE);a.text("H" if k=="hot" else "C",243,83,20,WHITE)
            if k=="hot":
                for i in range(3):arc(a,215+i*13,168,6,19,90,270,GRAY,2)
    elif k=="rack":
        for x in [60,260]:circle(a,x,100,12,GRAY)
        line(a,60,100,260,100,GRAY,7);cloth(a,93,104,134,130,TEAL,True)
    elif k=="tile":
        for i in range(4):
            for j in range(4):rect(a,48+i*56,55+j*50,53,47,[WHITE,LIGHT,WATER][(i+j)%3],GRAY,1)
    elif k=="shower":
        line(a,94,63,208,63,GRAY,8);line(a,208,63,208,99,GRAY,8)
        a.ellipse(208,111,53,21,SILVER,GRAY,2)
        for j in range(5):
            for i in range(5):drop(a,163+i*22,143+j*23,.38)
    elif k=="blinds":drapes(a,True)
    elif k in ("bathtowel","handtowel","washcloth"):
        w,h,c={"bathtowel":(208,170,TEAL),"handtowel":(137,155,BLUE),"washcloth":(121,106,PINK)}[k]
        cloth(a,(320-w)/2,(320-h)/2,w,h,c,True)
        for j in range(3):line(a,(320-w)/2+14,(320+h)/2-15-j*7,(320+w)/2-15,(320+h)/2-15-j*7,WHITE,2)
    elif k=="medicine":
        rect(a,66,52,188,202,WHITE,GRAY);rect(a,76,63,79,179,LIGHT,GRAY)
        for j in range(3):
            yy=116+j*58;line(a,161,yy,243,yy,GRAY,4);bottle(a,171,yy-50,25,49,[BLUE,TEAL,RED][j])
    elif k=="toothbrush":
        line(a,153,241,169,114,BLUE,15)
        rect(a,147,58,44,67,BLUE,INK,12)
        for j in range(6):line(a,153,65+j*9,184,65+j*9,WHITE,5)
    elif k=="holder":
        cup(a,160,183,69,TEAL,False)
        for xx,col in [(126,BLUE),(163,RED),(198,GREEN)]:
            line(a,xx,172,xx,72,col,10);rect(a,xx-10,57,20,39,col)
            for j in range(4):line(a,xx-7,62+j*7,xx+7,62+j*7,WHITE,3)
    elif k=="sink":sink(a,58,151,204,75)
    elif k=="soap":rect(a,66,106,188,113,PINK,RED,27);rect(a,83,121,154,83,None,WHITE,17)
    elif k=="soapdish":
        a.ellipse(160,182,109,50,WHITE,GRAY,2);rect(a,101,139,118,58,TEAL,INK,17)
    elif k=="waste":bin_(a,101,105,118,142,BLUE,False)
    elif k=="scale":
        rect(a,60,65,200,185,GRAY,INK,22);rect(a,81,87,158,54,WHITE,GRAY,12)
        a.text("65 kg",160,113,25,BLUE);rect(a,82,155,156,73,DARK,INK,12)
    elif k=="bathmat":mat(a,PINK,False)
    elif k=="paper":roll(a,w=132,h=104)
    elif k=="toiletbrush":
        rect(a,99,151,122,101,WHITE,GRAY,18);a.ellipse(160,151,61,19,LIGHT,GRAY,2);line(a,160,70,160,203,GRAY,10)
        a.ellipse(160,151,39,26,BLUE,INK,1.5)
        for j in range(8):line(a,129+j*9,138,129+j*9,166,WHITE,2)
    else:raise ValueError(k)
def mirror(a):
    a.ellipse(160,154,88,107,WOOD,BROWN,3);a.ellipse(160,154,77,96,LIGHT,GRAY,2)
    line(a,112,180,190,99,WHITE,5);line(a,128,201,205,119,WHITE,3)
def sheet(a,k):
    if k=="fitted":
        rect(a,55,101,210,133,TEAL,INK,22);rect(a,70,113,180,105,LIGHT,GRAY,18)
        for side in [-1,1]:line(a,160+side*93,122,160+side*66,151,BLUE,3)
    else:
        cloth(a,48,79,224,177,{"bedspread":PURPLE,"blanket":BLUE,"flat":WHITE,"pillowcase":LIGHT}[k],True)
        if k=="bedspread":
            for i in range(3):
                for j in range(3):circle(a,88+i*70,116+j*50,9,PINK,PURPLE)
        elif k=="blanket":
            for j in range(8):line(a,57,93+j*19,259,93+j*19,shade(BLUE,1.5),3)
        elif k=="pillowcase":line(a,223,92,223,238,GRAY,5)
def mattress(a,k):
    for xx in [65,255]:line(a,xx,207,xx,254,BROWN,8)
    c=WHITE if k=="mattress" else GRAY if k=="spring" else WOOD
    poly(a,[(48,134),(219,90),(275,132),(103,180)],shade(c,1.22),GRAY)
    poly(a,[(48,134),(103,180),(103,226),(48,181)],shade(c,.86),GRAY)
    poly(a,[(103,180),(275,132),(275,179),(103,226)],c,GRAY)
    if k=="mattress":
        for i in range(7):line(a,117+i*21,177-i*6,117+i*21,218-i*6,GRAY,1)
    elif k=="spring":
        for i in range(5):arc(a,121+i*30,197-i*8,9,13,0,360,WHITE,2)
    else:
        for i in range(6):line(a,70+i*26,129-i*7,121+i*26,165-i*7,BROWN,5)
def bedroom(a,k):
    a.panel()
    if k=="mirror":mirror(a)
    elif k=="drawer":cabinet(a,57,99,206,139,False,2);arrow(a,160,72,160,105)
    elif k=="closet":cabinet(a,53,52,214,205);rect(a,65,65,101,177,PALE,BROWN);line(a,72,85,159,85,GRAY,4)
    elif k=="curtains":drapes(a);rect(a,104,55,112,13,PINK)
    elif k=="shade":drapes(a,shade_=True)
    elif k=="photo":picture(a,60,71,200,175,True)
    elif k=="bed":bed(a,46,125,228,112)
    elif k=="pillow":pillow(a,c=WHITE)
    elif k in ("pillowcase","bedspread","blanket","flat","fitted"):sheet(a,k)
    elif k=="headboard":
        rect(a,60,63,200,143,WOOD,BROWN,18)
        for i in range(4):rect(a,72+i*47,76,39,111,shade(WOOD,1.3),BROWN,6)
        rect(a,49,202,222,38,WHITE,GRAY)
    elif k=="clockradio":
        rect(a,48,99,224,128,DARK,INK,15);rect(a,62,118,142,56,NAVY);a.text("7:00",133,146,32,RED)
        for i in range(7):line(a,217,122+i*12,258,122+i*12,GRAY,2)
        rect(a,109,87,102,14,GRAY)
    elif k=="lamp":lamp(a,s=1.45)
    elif k=="shade_lamp":poly(a,[(110,84),(210,84),(267,219),(53,219)],CLOTH,PURPLE);a.ellipse(160,219,107,13,LIGHT,GRAY,1)
    elif k=="switch":
        rect(a,95,55,130,205,WHITE,GRAY,14);rect(a,136,105,48,107,SILVER,GRAY)
        poly(a,[(142,113),(177,113),(177,156),(142,184)],GRAY)
        for yy in [76,237]:circle(a,160,yy,4,GRAY)
    elif k=="outlet":
        rect(a,95,55,130,205,WHITE,GRAY,14)
        for y in [115,205]:
            a.ellipse(160,y,40,34,LIGHT,GRAY,1.5)
            for x in [147,173]:rect(a,x,y-12,7,20,DARK)
            circle(a,160,y+15,5,DARK)
    elif k=="nighttable":cabinet(a,87,105,146,143,False,2);lamp(a,160,54,.45)
    elif k=="ruffle":
        bed(a,45,110,230,99)
        poly(a,[(48,181),(272,181),(272,253),(48,253)],PINK,PURPLE)
        for i in range(12):line(a,54+i*19,184,54+i*19,250,PURPLE,2)
    elif k=="rug":rug(a,c=PURPLE)
    elif k=="floor":
        room(a)
        for j in range(8):line(a,35+j*36,205,35+j*36,258,BROWN,2)
        arrow(a,160,163,160,235)
    elif k in ("mattress","spring","frame"):mattress(a,k)
    elif k=="dresser":cabinet(a,57,75,206,178,False,4)
    else:raise ValueError(k)
def teddy(a,x=160,y=156,s=1,c=WOOD):
    for xx in [x-38*s,x+38*s]:circle(a,xx,y-65*s,23*s,c,BROWN)
    a.ellipse(x,y+50*s,52*s,61*s,c,BROWN,2)
    circle(a,x,y-26*s,53*s,c,BROWN)
    for xx in [x-18*s,x+18*s]:circle(a,xx,y-34*s,5*s,INK)
    a.ellipse(x,y-10*s,24*s,16*s,PALE,BROWN,1)
    circle(a,x,y-17*s,7*s,BROWN)
    for xx in [x-52*s,x+52*s]:a.ellipse(xx,y+40*s,17*s,37*s,c,BROWN,1.5)
    for xx in [x-29*s,x+29*s]:a.ellipse(xx,y+99*s,24*s,20*s,c,BROWN,1.5)
def crib(a,x=48,y=109,w=224,h=133,cradle=False):
    rect(a,x,y,w,h,WOOD,BROWN)
    rect(a,x+8,y+8,w-16,h-20,LIGHT,GRAY)
    for i in range(10):line(a,x+11+i*(w-22)/9,y+6,x+11+i*(w-22)/9,y+h-4,BROWN,4)
    for yy in [y,y+h-10]:rect(a,x,yy,w,12,WOOD,BROWN)
    if cradle:arc(a,x+w/2,y+h,108,26,0,180,BROWN,8)
    else:
        for xx in [x+12,x+w-12]:line(a,xx,y+h,xx,y+h+18,BROWN,7)
def toyblock(a,x,y,s,c):
    a.cube(x,y,s,c)
def toyball(a,x=160,y=157,r=84):
    circle(a,x,y,r,RED)
    a.ellipse(x,y,r*.48,r,None,WHITE,9)
    a.ellipse(x,y,r,r*.36,None,GOLD,10)
def childroom(a,k):
    a.panel()
    if k=="bunk":
        for xx in [60,260]:line(a,xx,51,xx,257,BROWN,9)
        bed(a,62,62,196,59);bed(a,62,164,196,59);ladder(a,225,77,35,180)
    elif k=="comforter":pillow(a,50,72,220,179,CLOTH)
    elif k=="nightlight":
        rect(a,102,93,116,143,WHITE,GRAY,15);poly(a,[(126,128),(194,128),(208,196),(112,196)],GOLD,ORANGE);star(a,160,163,22,WHITE)
        for xx in [144,176]:line(a,xx,236,xx,251,GRAY,6)
    elif k=="mobile":
        line(a,160,53,160,92,GRAY,4);line(a,65,93,255,93,WOOD,5)
        for i in range(3):
            xx=82+i*78;yy=171+(i%2)*33;line(a,xx,94,xx,yy-20,GRAY,2)
            star(a,xx,yy,21,[GOLD,PINK,BLUE][i])
    elif k=="wallpaper":
        rect(a,46,59,228,192,CLOTH,PURPLE,2)
        for i in range(5):
            for j in range(4):star(a,65+i*47,80+j*47,12,WHITE if (i+j)%2 else PINK)
    elif k in ("crib","bumper","cradle"):
        crib(a,48,108,224,133,k=="cradle")
        if k=="bumper":rect(a,54,142,212,48,PINK,PURPLE,7);arrow(a,160,71,160,142)
    elif k=="chest":cabinet(a,76,52,168,204,False,5)
    elif k=="monitor":
        rect(a,48,86,104,154,GRAY,INK,13);rect(a,60,105,80,69,LIGHT);circle(a,100,137,20,DARK)
        for i in range(4):line(a,68,192+i*7,132,192+i*7,GRAY,2)
        rect(a,176,109,98,130,WHITE,GRAY,13);rect(a,185,120,80,69,NAVY);star(a,225,155,14,GOLD)
        circle(a,225,213,12,BLUE)
    elif k=="bear":teddy(a,s=.85)
    elif k=="smoke":detector(a,s=.86);arrow(a,242,86,220,121)
    elif k=="changing":
        cabinet(a,66,132,188,117,False,2);pillow(a,60,77,200,54,PINK)
    elif k=="pail":bin_(a,91,105,138,140,WHITE);rect(a,86,85,148,28,GRAY);rect(a,130,241,60,12,DARK)
    elif k=="dollhouse":
        house(a,64,74,192,176);rect(a,77,117,166,125,LIGHT,GRAY)
        line(a,77,179,243,179,BROWN,4);line(a,160,118,160,242,BROWN,4)
        for xx,yy in [(91,145),(174,200)]:rect(a,xx,yy,50,21,PINK,PURPLE)
    elif k=="blocks":
        for xx,yy,s,col in [(54,182,63,BLUE),(129,182,63,RED),(205,182,55,GREEN),(110,111,62,GOLD)]:toyblock(a,xx,yy,s,col)
    elif k=="ball":toyball(a)
    elif k in ("picturebook","coloring"):
        book(a,42,85,236,153)
        if k=="picturebook":
            home(a,67,111,.78);sun(a,218,139,22)
        else:
            a.ellipse(105,155,36,48,None,GRAY,2);star(a,220,142,25,GRAY)
            for i in range(3):line(a,201+i*16,210,247+i*9,238,[BLUE,RED,GOLD][i],9)
    elif k=="doll":
        figure(a,160,256,201,skin=SKIN,style="shoulder",shirtcol=PINK)
        poly(a,[(138,151),(182,151),(209,211),(111,211)],PINK,RED)
    elif k=="crayons":
        for i,col in enumerate([RED,ORANGE,GOLD,GREEN,BLUE,PURPLE]):
            xx=45+i*39;y=75+(i%2)*16
            poly(a,[(xx,y+28),(xx+14,y),(xx+28,y+28)],col,INK)
            rect(a,xx,y+28,28,137,col)
            rect(a,xx,y+65,28,54,shade(col,1.55),GRAY)
    elif k=="puzzle":
        rect(a,49,64,222,189,PALE,BROWN,7)
        for i in range(3):
            for j in range(3):
                x=58+i*69;y=72+j*58
                if (i,j)==(2,2):continue
                rect(a,x,y,65,54,[BLUE,RED,GREEN,GOLD][(i+j)%4],INK,4)
                circle(a,x+65,y+27,8,[BLUE,RED,GREEN,GOLD][(i+j)%4])
        rect(a,218,226,55,39,PURPLE)
    elif k=="stuffed":
        teddy(a,98,158,.62,WOOD);teddy(a,215,158,.62,CLOTH)
    elif k=="chesttoy":
        rect(a,48,137,224,107,WOOD,BROWN,9)
        poly(a,[(48,137),(78,79),(252,79),(272,137)],shade(WOOD,1.3),BROWN)
        toyball(a,208,129,31);toyblock(a,84,110,38,BLUE);rect(a,145,165,30,25,GOLD)
    else:raise ValueError(k)
def vacuum(a,x=160,y=144,s=1):
    a.ellipse(x-25*s,y+65*s,63*s,40*s,RED,INK,2)
    circle(a,x-51*s,y+88*s,17*s,DARK);circle(a,x+12*s,y+88*s,17*s,DARK)
    arc(a,x+22*s,y+5*s,57*s,68*s,180,360,GRAY,9*s)
    line(a,x+79*s,y+5*s,x+78*s,y+111*s,GRAY,8*s)
    rect(a,x+40*s,y+109*s,77*s,18*s,DARK)
def dustpan(a,x=160,y=170,s=1):
    poly(a,[(x-79*s,y+72*s),(x+79*s,y+72*s),(x+51*s,y-20*s),(x-51*s,y-20*s)],BLUE,INK)
    rect(a,x-14*s,y-97*s,28*s,82*s,BLUE)
    line(a,x-72*s,y+68*s,x+72*s,y+68*s,GRAY,4)
def sponge(a,x=160,y=155,w=150,h=84):
    rect(a,x-w/2,y-h/2,w,h,GOLD,BROWN,14)
    rect(a,x-w/2,y-h/2,w,16,TEAL)
    for i in range(17):
        xx=x-w/2+13+(i*31)%(w-26);yy=y-h/2+22+(i*19)%(h-28)
        a.ellipse(xx,yy,3,3,ORANGE)
def cleaning(a,k):
    a.panel()
    if k=="duster":tool(a,"duster")
    elif k=="recycle":
        bin_(a,c=BLUE);a.text("♻",160,177,63,WHITE)
    elif k in ("oven","glass","polish","liquid","cleanser"):
        c={"oven":ORANGE,"glass":BLUE,"polish":PURPLE,"liquid":TEAL,"cleanser":RED}[k]
        bottle(a,108,65,104,184,c,k=="glass",{"oven":"OVEN","glass":"GLASS","polish":"POLISH","liquid":"DISH","cleanser":"CLEAN"}[k])
    elif k=="gloves":
        for x,y in [(58,92),(178,79)]:
            poly(a,[(x,y+136),(x-8,y+55),(x+4,y+42),(x+14,y+63),(x+16,y+8),(x+29,y+2),(x+35,y+52),(x+44,y),(x+57,y+2),(x+60,y+55),(x+70,y+15),(x+82,y+21),(x+79,y+75),(x+91,y+39),(x+103,y+49),(x+91,y+110),(x+76,y+136)],GOLD,BROWN)
    elif k=="pads":
        for i in range(3):
            x=64+i*64;y=116+i%2*45
            rect(a,x,y,91,58,GRAY,DARK,12)
            for j in range(18):arc(a,x+8+(j*23)%75,y+7+(j*17)%44,7,4,0,360,SILVER,1)
    elif k=="rags":
        cloth(a,55,77,157,119,BLUE,True);cloth(a,109,133,155,105,PINK,True)
    elif k=="ladder":tool(a,"ladder")
    elif k=="squeegee":tool(a,k)
    elif k=="broom":broom(a)
    elif k=="dustpan":dustpan(a)
    elif k=="bags":
        for x,y,c in [(112,158,DARK),(210,174,GRAY)]:
            a.ellipse(x,y,62,78,c,INK,2);poly(a,[(x-22,y-62),(x+22,y-62),(x+8,y-95),(x-7,y-95)],c)
    elif k=="vacuum":vacuum(a,145,120)
    elif k=="attachments":
        rect(a,53,84,102,29,DARK);line(a,104,110,104,225,GRAY,9);rect(a,65,220,79,19,DARK)
        rect(a,188,85,29,148,GRAY);rect(a,223,149,45,71,DARK)
    elif k=="vacbag":
        rect(a,76,85,168,159,PALE,BROWN,10);rect(a,120,59,80,59,WOOD,BROWN);circle(a,160,88,19,DARK)
        for i in range(5):line(a,91,125+i*21,229,125+i*21,BROWN,1)
    elif k=="wetmop":broom(a,mop=True)
    elif k=="dustmop":broom(a,mop=True,dust=True)
    elif k=="brush":tool(a,"brush")
    elif k=="bucket":pail(a)
    elif k=="towel":cloth(a,69,87,182,151,RED,True);forbidden=False
    elif k=="sponge":sponge(a)
    else:raise ValueError(k)
    if k=="towel":
        for j in range(6):line(a,81,97+j*23,238,97+j*23,WHITE,3)
def action(a,k):
    room(a)
    figure(a,87,251,173,shirtcol=BLUE)
    if k in ("dust","polish"):
        desk(a,143,181,133,65)
        if k=="dust":tool(a,"duster",203,101,.5)
        else:bottle(a,220,116,39,65,PURPLE);cloth(a,159,176,53,22,PINK)
        arm(a,109,153,167,184)
    elif k=="recycle":
        bin_(a,184,163,87,91,BLUE);a.text("♻",227,205,31,WHITE)
        for j in range(3):rect(a,132+j*8,108+j*12,61,40,WHITE,GRAY);line(a,140+j*8,119+j*12,186+j*8,119+j*12,GRAY,2)
        arrow(a,190,150,210,175)
    elif k=="oven":
        appliance(a,147,83,132,168,WHITE,True);arm(a,109,155,168,178);sponge(a,174,179,39,24)
    elif k=="windows":
        win(a,155,58,122,148);tool(a,"squeegee",187,95,.45);arm(a,110,149,186,138)
    elif k in ("sweep","mop","scrub"):
        if k=="sweep":broom(a,200,106,.73)
        elif k=="mop":broom(a,197,106,.73,True);pail(a,252,210,25)
        else:tool(a,"brush",209,170,.55);pail(a,255,196,26)
        arm(a,112,157,183,175)
    elif k in ("empty","garbage"):
        bin_(a,181,161,86,93,GRAY)
        if k=="empty":dustpan(a,153,133,.45);arrow(a,167,151,211,175)
        else:a.ellipse(163,162,32,49,DARK,INK,2);poly(a,[(147,123),(179,123),(163,101)],DARK);arm(a,110,150,151,114)
    elif k in ("bed","sheets"):
        bed(a,136,163,141,76)
        cloth(a,143,159,129,56,PINK if k=="sheets" else BLUE,True)
        arm(a,108,153,160,178)
        if k=="sheets":arrow(a,229,151,229,101)
    elif k=="toys":
        rect(a,177,173,99,71,WOOD,BROWN);toyball(a,190,138,21);toyblock(a,135,191,30,GOLD);arrow(a,153,158,207,187)
    elif k=="vacuum":
        rug(a,142,213,134,33,TEAL);vacuum(a,199,164,.63);arm(a,109,152,197,146)
    elif k in ("wash","dry"):
        sink(a,150,161,128,64)
        plate(a,196,174,27,False)
        if k=="wash":
            for j in range(4):drop(a,205,120+j*14,.5)
        else:cloth(a,185,148,66,60,RED,True)
        arm(a,110,154,181,173)
    elif k=="counter":
        rect(a,141,183,136,66,WOOD,BROWN);rect(a,137,174,144,15,GRAY);cloth(a,164,167,66,19,TEAL);arm(a,110,153,180,177)
    else:raise ValueError(k)
def crack(a,x,y,s=1,c=RED):
    a.line([(x,y),(x+17*s,y+20*s),(x+9*s,y+40*s),(x+33*s,y+64*s),(x+22*s,y+89*s)],c,3)
    line(a,x+17*s,y+20*s,x+45*s,y+15*s,c,2)
def repair(a,k):
    a.panel()
    if k=="heater":
        rect(a,90,66,140,190,SILVER,INK,18);rect(a,106,80,108,16,GRAY)
        rect(a,136,189,48,29,DARK);line(a,119,67,119,42,GRAY,7);line(a,200,67,200,42,GRAY,7)
        a.text("×",160,144,55,RED)
    elif k=="power":
        bulb(a,160,135,.9);a.ellipse(160,135,72,72,None,RED,5);line(a,108,83,212,187,RED,5)
    elif k=="roof":
        house(a,52,86,216,159);crack(a,150,80,.5);forbidden=False
        for j in range(4):drop(a,166,121+j*23,.6)
    elif k=="wall":
        rect(a,52,62,216,189,PALE,BROWN,1);crack(a,132,75,1.5,DARK)
    elif k=="window":
        win(a,58,57,204,196);crack(a,155,83,1.5,DARK)
        poly(a,[(159,113),(198,151),(178,169),(143,141)],WHITE,GRAY)
    elif k=="lock":
        lock(a,160,150,1.15,True);crack(a,162,115,.68,DARK)
    elif k=="steps":
        steps(a);crack(a,150,145,.65,DARK)
    elif k in ("roofer","electrician","repair","locksmith","carpenter"):
        figure(a,91,254,182,shirtcol=BLUE)
        if k=="roofer":poly(a,[(151,150),(216,86),(279,150)],RED,BROWN);ladder(a,201,158,50,95)
        elif k=="electrician":
            rect(a,177,99,86,131,GRAY);a.text("⚡",220,154,47,GOLD);line(a,188,208,246,208,RED,3)
        elif k=="repair":
            rect(a,152,181,121,64,RED);arc(a,211,181,26,20,180,360,INK,6);line(a,172,215,252,215,GRAY,6)
        elif k=="locksmith":lock(a,221,153,.65);key(a,166,225,.75)
        else:
            rect(a,160,189,109,39,WOOD,BROWN);line(a,199,98,199,183,BROWN,10);rect(a,173,87,62,26,GRAY)
    elif k=="fuse":
        rect(a,74,57,172,200,GRAY,INK,5)
        for j in range(5):
            for i in range(2):
                x=90+i*72;y=73+j*34;rect(a,x,y,62,29,DARK);rect(a,x+20,y+5,21,18,WHITE,GRAY)
    elif k=="meter":
        rect(a,69,105,182,124,GRAY);rect(a,95,119,130,44,WHITE,GRAY);a.text("01234",160,141,25,INK)
        for xx in [103,217]:line(a,xx,105,xx,60,GRAY,12)
        rect(a,134,184,52,29,BLUE)
    elif k=="furnace":
        rect(a,80,58,160,196,GRAY);rect(a,93,72,134,66,DARK)
        for j in range(7):line(a,97,158+j*11,223,158+j*11,GRAY,2)
        a.text("×",160,105,47,RED)
    else:raise ValueError(k)
