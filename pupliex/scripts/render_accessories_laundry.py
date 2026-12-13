"""Original accessory, clothing-description and laundry diagrams."""
from render_clothing_shapes import *
from render_household_objects import cloth,appliance,basket
from render_time_calendar_money_shopping import clock
def tie(a,x=160,y=150,s=1,c=BLUE,w=1):
    poly(a,[(x-20*s,y-81*s),(x+20*s,y-81*s),(x+13*s,y-52*s),(x-13*s,y-52*s)],c,INK)
    poly(a,[(x-13*s,y-52*s),(x+13*s,y-52*s),(x+26*s*w,y+82*s),(x,y+106*s),(x-26*s*w,y+82*s)],c,INK)
    for i in range(4):line(a,x-15*s*w,y+(-27+i*28)*s,x+15*s*w,y+(-40+i*28)*s,shade(c,1.4),3)
def purse(a,x,y,w,h,c,style="hand"):
    if style=="shoulder":arc(a,x+w/2,y+15,w*.46,h*.8,180,360,BROWN,8)
    elif style=="backpack":
        for d in [-1,1]:arc(a,x+w/2+d*w*.32,y+h*.45,w*.25,h*.49,0,360,GRAY,6)
        arc(a,x+w/2,y+5,w*.22,h*.2,180,360,BROWN,6)
    else:arc(a,x+w/2,y+10,w*.3,h*.35,180,360,BROWN,7)
    rect(a,x,y,w,h,c,INK,16)
    if style=="backpack":
        rect(a,x+12,y+h*.56,w-24,h*.33,shade(c,.84),INK,8)
        line(a,x+19,y+h*.57,x+w-19,y+h*.57,GRAY,3)
    elif style=="tote":
        line(a,x+8,y+13,x+w-8,y+13,shade(c,.7),3)
    else:
        poly(a,[(x+2,y+7),(x+w-2,y+7),(x+w*.58,y+h*.56),(x+w*.42,y+h*.56)],shade(c,1.14),INK)
        rect(a,x+w*.42,y+h*.49,w*.16,15,GOLD,BROWN)
def necklace(a,x,y,rx,ry,c,kind):
    if kind=="chain":
        for i in range(27):
            t=math.pi*(.04+i*.92/26)
            ellipse(a,x+rx*math.cos(t),y+ry*math.sin(t),9,6,None,GOLD)
    else:
        for i in range(22):
            t=math.pi*(.05+i*.9/21)
            circle(a,x+rx*math.cos(t),y+ry*math.sin(t),9 if kind=="beads" else 7,c if kind!="beads" else [TEAL,PINK,GOLD,BLUE][i%4],BROWN)
def buckle(a,x=160,y=155,s=1):
    rect(a,x-48*s,y-37*s,96*s,74*s,GOLD,BROWN,10)
    rect(a,x-32*s,y-23*s,64*s,46*s,LIGHT,BROWN,5)
    line(a,x-33*s,y,x+29*s,y,BROWN,6)
def watch(a):
    rect(a,139,55,42,210,BROWN,INK,7)
    circle(a,160,155,48,GOLD,BROWN);circle(a,160,155,40,WHITE,GRAY)
    for j in range(12):
        t=j*math.pi/6;line(a,160+33*math.cos(t),155+33*math.sin(t),160+38*math.cos(t),155+38*math.sin(t),GRAY,2)
    line(a,160,155,160,130,INK,4);line(a,160,155,180,165,INK,3)
def scarf(a,c=PURPLE):
    poly(a,[(76,70),(240,70),(224,126),(132,126),(118,243),(58,243)],c,INK)
    for i in range(5):line(a,68+i*12,243,65+i*13,254,shade(c,.6),2)
    line(a,90,85,222,85,GOLD,3);line(a,80,226,117,226,GOLD,3)
def accessory(a,k):
    a.panel()
    if k in ("sole","heel","shoelace","toe"):
        shoe(a,160,154,1.43,BROWN,"oxford")
        if k=="sole":rect(a,73,204,175,11,GOLD,BROWN);a.arrow(160,247,160,219)
        elif k=="heel":rect(a,72,203,40,24,GOLD,BROWN);a.arrow(56,247,86,225)
        elif k=="toe":ellipse(a,245,179,24,20,None,RED);a.arrow(263,111,247,158)
        else:a.arrow(161,86,139,130)
    elif k in ("pumps","high heels","boots","loafers","oxfords","hiking boots","tennis shoes","athletic shoes","sandals"):
        typ={"pumps":"pump","high heels":"heel","boots":"boot","loafers":"loafer","oxfords":"oxford","hiking boots":"hiking","tennis shoes":"tennis","athletic shoes":"athletic","sandals":"sandal"}[k]
        c={"pumps":PURPLE,"high heels":RED,"boots":BROWN,"loafers":"#8b633d","oxfords":DARK,"hiking boots":WOOD,"tennis shoes":WHITE,"athletic shoes":BLUE,"sandals":TEAL}[k]
        shoe(a,103,135,.89,c,typ);shoe(a,211,210,.87,c,typ)
    elif k=="salesclerk":
        figure(a,89,250,170,shirtcol=BLUE)
        desk(a,150,180,118,72);shoe(a,207,151,.53,TEAL,"athletic")
    elif k=="suspenders":
        for d in [-1,1]:
            a.line([(160+d*43,69),(160+d*43,158),(160+d*17,237)],BLUE,19)
            rect(a,160+d*43-11,111,22,20,GOLD,BROWN);rect(a,160+d*17-9,234,18,22,SILVER)
        rect(a,147,171,26,20,BLUE)
    elif k=="hats":
        cap(a,101,117,.72,BROWN,"hat");cap(a,216,145,.69,BLUE,"cap");cap(a,151,222,.52,PURPLE,"ski")
    elif k in ("purses/handbags","shoulder bag","tote bag","backpack/bookbag","change purse"):
        if k=="purses/handbags":
            purse(a,48,120,112,96,RED);purse(a,166,150,108,91,PURPLE)
        elif k=="change purse":purse(a,88,130,144,96,TEAL);line(a,95,136,225,136,GOLD,5)
        else:
            purse(a,83,119 if k=="shoulder bag" else 95,154,123 if k=="shoulder bag" else 155,TEAL if k=="shoulder bag" else WOOD if k=="tote bag" else BLUE,{"shoulder bag":"shoulder","tote bag":"tote","backpack/bookbag":"backpack"}[k])
    elif k in ("display case","shoe department"):
        rect(a,45,67,230,183,LIGHT,GRAY,4)
        for j in range(2):
            for i in range(3):
                x=80+i*80;y=110+j*88
                if k=="shoe department":shoe(a,x,y,.44,[BROWN,BLUE,RED][i],"loafer" if j==0 else "boot")
                else:circle(a,x,y,13,GOLD,BROWN);circle(a,x,y-7,6,BLUE,GRAY)
            line(a,47,144+j*87,273,144+j*87,GRAY,4)
    elif k in ("jewelry","necklaces","string of pearls","chain","beads","locket"):
        if k=="jewelry":
            necklace(a,160,70,88,104,GOLD,"chain");circle(a,104,223,25,GOLD,BROWN);circle(a,104,223,15,LIGHT,BROWN);circle(a,211,223,20,GOLD,BROWN)
        elif k=="necklaces":necklace(a,160,76,91,146,GOLD,"chain");necklace(a,160,77,55,91,CREAM,"pearls")
        elif k=="string of pearls":necklace(a,160,78,95,154,CREAM,"pearls")
        elif k=="chain":necklace(a,160,66,90,178,GOLD,"chain")
        elif k=="beads":necklace(a,160,72,95,150,PINK,"beads")
        else:
            necklace(a,160,65,80,105,GOLD,"chain");ellipse(a,160,211,30,41,GOLD,BROWN);ellipse(a,160,211,20,28,CREAM,BROWN);line(a,160,179,160,244,BROWN,1)
    elif k=="ties":tie(a,98,150,.81,BLUE);tie(a,220,154,.91,RED)
    elif k=="belts":
        rect(a,54,122,212,60,BROWN,INK,10);buckle(a,103,152,.67)
        for j in range(5):circle(a,166+j*19,152,4,DARK)
    elif k=="wallet":
        rect(a,56,102,208,125,BROWN,INK,13);line(a,159,110,159,219,shade(BROWN,.7),3)
        rect(a,72,116,75,50,LIGHT,GRAY,4);rect(a,174,130,75,32,GREEN,TEAL)
    elif k=="(wristwatch":watch(a)
    elif k=="bracelet":
        ellipse(a,160,158,99,64,None,GOLD)
        for i in range(18):
            t=i*math.pi/9;circle(a,160+97*math.cos(t),158+62*math.sin(t),9,GOLD,BROWN)
    elif k=="pin":
        poly(a,[(160,79),(183,125),(238,132),(197,169),(207,223),(160,198),(113,223),(123,169),(82,132),(137,125)],GOLD,BROWN)
        circle(a,160,154,25,BLUE,GRAY)
    elif k in ("pierced earrings","clip-on earrings"):
        for x in [101,219]:
            arc(a,x,92,15,23,180,420,GOLD,5)
            if k=="clip-on earrings":rect(a,x-17,111,34,20,GOLD,BROWN)
            else:circle(a,x,124,8,GOLD)
            poly(a,[(x,132),(x-30,182),(x,228),(x+30,182)],BLUE if k=="pierced earrings" else PINK,GOLD)
    elif k=="ring":
        ellipse(a,160,176,75,59,None,GOLD);ellipse(a,160,176,60,44,None,BROWN)
        poly(a,[(130,105),(145,86),(175,86),(190,105),(160,142)],LIGHT,BLUE)
        line(a,145,86,160,142,BLUE,1.5);line(a,175,86,160,142,BLUE,1.5)
    elif k=="bow tie":
        poly(a,[(55,95),(145,137),(145,177),(55,219)],NAVY,INK);poly(a,[(265,95),(175,137),(175,177),(265,219)],NAVY,INK)
        rect(a,139,128,42,59,BLUE,INK,8)
    elif k=="belt buckle":buckle(a,160,154,1.65)
    elif k=="handkerchief":cloth(a,65,74,190,170,WHITE,True);line(a,78,85,241,85,BLUE,3)
    elif k=="key chain":
        ellipse(a,122,95,38,38,None,SILVER)
        line(a,135,130,196,204,GOLD,12);circle(a,135,130,17,GOLD,BROWN);circle(a,135,130,6,LIGHT,BROWN);rect(a,185,190,39,20,GOLD,BROWN)
    elif k=="silk scarves":scarf(a,PINK);rect(a,183,127,65,88,PURPLE,INK,4)
    else:raise ValueError(k)
def patterned(a,k):
    c=GREEN if k=="solid green" else BLUE
    top(a,160,155,1.03,c,"short","round","plain")
    if k=="solid green":return
    if k in ("striped","plaid","checked"):
        for j in range(6):
            y=124+j*18
            line(a,119,y,201,y,WHITE if k=="striped" else GOLD,5 if k=="striped" else 2)
        if k!="striped":
            for j in range(5):line(a,126+j*17,112,126+j*17,219,RED if k=="plaid" else WHITE,3 if k=="plaid" else 6)
    else:
        for i in range(4):
            for j in range(4):
                x=127+i*22;y=122+j*24
                if k=="polka-dotted":circle(a,x,y,4,WHITE,None)
                elif k=="floral":
                    for q in range(4):circle(a,x+4*math.cos(q*math.pi/2),y+4*math.sin(q*math.pi/2),3,PINK,None)
                    circle(a,x,y,2,GOLD,None)
                elif k=="paisley":ellipse(a,x,y,6,9,GOLD,WHITE);circle(a,x+2,y+2,3,BLUE)
                else:poly(a,[(x,y-5),(x-5,y+5),(x+5,y+5)],WHITE,None)
def description(a,k):
    a.panel()
    sizes={"extra small":("XS",.68),"small":("S",.79),"medium":("M",.90),"large":("L",1.01),"extra large":("XL",1.12)}
    if k in sizes:
        label,s=sizes[k];top(a,160,143,s,TEAL,"short")
        a.text(label,160,247,25,BLUE)
    elif k in ("solid green","striped","polka-dotted","plaid","print","checked","floral","paisley"):patterned(a,k)
    elif k in ("wool sweater","cotton T-shirt","linen jacket","crewneck sweater","V-neck sweater","turtleneck sweater","sleeveless shirt","short-sleeved shirt","long-sleeved shirt","plain blouse","fancy blouse","light jacket","heavy jacket"):
        cfg={"wool sweater":(GRAY,"long","round","knit"),"cotton T-shirt":(WHITE,"short","round","plain"),"linen jacket":(CREAM,"long","collar","jacket"),"crewneck sweater":(GOLD,"long","round","knit"),"V-neck sweater":(TEAL,"long","v","knit"),"turtleneck sweater":(RED,"long","turtle","knit"),"sleeveless shirt":(BLUE,"none","round","plain"),"short-sleeved shirt":(TEAL,"short","collar","buttons"),"long-sleeved shirt":(RED,"long","collar","buttons"),"plain blouse":(WHITE,"long","collar","buttons"),"fancy blouse":(PINK,"long","collar","buttons"),"light jacket":(LIGHT,"long","round","buttons"),"heavy jacket":(NAVY,"long","round","puffer")}
        c,sl,n,st=cfg[k];top(a,160,151,1.07,c,sl,n,st)
        if k=="fancy blouse":
            for j in range(5):circle(a,126+j*17,140+(j%2)*12,5,GOLD)
        if k=="wool sweater":
            for j in range(4):arc(a,160,133+j*17,29,8,0,360,WOOD,1)
    elif k=="silk scarf":scarf(a,TEAL)
    elif k=="leather boots":shoe(a,115,140,.95,BROWN,"boot");shoe(a,208,211,.92,BROWN,"boot");line(a,92,109,123,109,GOLD,3)
    elif k=="nylon stockings":sock(a,91,190,.85,GRAY,1.43);sock(a,200,211,.79,GRAY,1.43)
    elif k in ("too small","too big"):
        figure(a,160,249,181,shirtcol=BLUE)
        if k=="too small":top(a,160,140,.52,RED,"short")
        else:top(a,160,137,1.0,BLUE,"short","round","plain",1.32)
        a.arrow(64,147,101,147);a.arrow(255,147,218,147)
    elif k in ("stain","broken zipper","rip/tear","missing button"):
        top(a,160,154,1.1,PALE,"long","collar","buttons")
        if k=="stain":ellipse(a,184,165,25,19,BROWN,None);ellipse(a,177,181,16,10,ROAST,None)
        elif k=="broken zipper":
            for j in range(5):line(a,155,118+j*13,160,122+j*13,GRAY,2);line(a,167,183+j*10,172,178+j*10,GRAY,2)
            rect(a,160,162,18,23,RED,INK)
        elif k=="rip/tear":
            poly(a,[(180,132),(168,155),(193,149),(171,188),(204,166),(185,159),(207,137)],WHITE,RED)
        else:circle(a,164,160,9,PALE,RED);a.arrow(220,160,179,160)
    elif k in ("new shoes","old shoes"):
        shoe(a,155,150,1.46,BLUE,"athletic")
        if k=="old shoes":
            for j in range(5):line(a,115+j*20,166,130+j*20,169,GRAY,2)
            poly(a,[(204,205),(245,205),(235,221),(201,213)],BROWN,INK)
        else:
            for x,y in [(67,78),(248,93)]:a.text("✦",x,y,27,GOLD)
    elif k in ("long skirt","short skirt"):skirt(a,160,109,1.0,BLUE if k=="long skirt" else RED,1.17 if k=="long skirt" else .49)
    elif k in ("formal dress","casual dress"):dress(a,160,121,1.03,NAVY if k=="formal dress" else TEAL,"formal" if k=="formal dress" else "casual",1.36 if k=="formal dress" else .73)
    elif k in ("loose pants/baggy pants","tight pants"):pants(a,160,136,1.1,BLUE,1.0,1.27 if k=="loose pants/baggy pants" else .54)
    elif k in ("wide tie","narrow tie"):tie(a,160,142,1.04,RED if k=="wide tie" else TEAL,1.45 if k=="wide tie" else .56)
    elif k in ("low heels","high heels"):
        shoe(a,160,155,1.45,TEAL if k=="low heels" else PURPLE,"lowheel" if k=="low heels" else "heel")
        a.arrow(74,236,82,206)
    else:raise ValueError(k)
def peg(a,x,y,s=1,c=WOOD):
    for d in [-1,1]:poly(a,[(x+d*4*s,y-62*s),(x+d*18*s,y-58*s),(x+d*12*s,y+65*s),(x+d*3*s,y+64*s)],c,BROWN)
    circle(a,x,y+8*s,10*s,SILVER,GRAY)
def laundry(a,k):
    a.panel()
    if k in ("laundry","laundry basket"):
        basket(a,53,133,214,116,WOOD if k=="laundry basket" else BLUE)
        if k=="laundry":
            for i in range(3):rect(a,77+i*56,94+i%2*13,64,54,[PINK,TEAL,WHITE][i],GRAY,7)
    elif k in ("washer","dryer"):
        appliance(a,63,59,194,194,WHITE)
        circle(a,160,171,62,GRAY,INK);circle(a,160,171,48,LIGHT,GRAY)
        if k=="washer":
            ellipse(a,160,189,42,18,WATER if "WATER" in globals() else BLUE,GRAY)
            for i in range(3):circle(a,131+i*28,164,9,WHITE,BLUE)
        else:rect(a,141,141,38,57,TEAL,INK,4);line(a,214,142,214,195,GRAY,4)
    elif k=="dryer sheets":
        pack(a,67,76,186,112,PURPLE,"DRYER SHEETS")
        cloth(a,99,153,139,93,WHITE,True)
    elif k in ("fabric softener","laundry detergent","bleach"):
        drinkbottle(a,94,60,132,195,PINK if k=="fabric softener" else TEAL if k=="laundry detergent" else WHITE,k.upper(),BLUE)
    elif k=="clothesline":
        line(a,40,81,280,81,BROWN,4)
        top(a,99,137,.53,BLUE,"short");cloth(a,167,90,91,123,PINK)
        for x in [73,124,181,242]:peg(a,x,83,.15)
    elif k=="clothespin":peg(a,108,143,1.35,WOOD);peg(a,211,159,1.2,BLUE)
    else:raise ValueError(k)
