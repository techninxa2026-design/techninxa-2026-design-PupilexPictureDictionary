"""Original illustrated grocery products, retail scenes, packaging and measures."""
from render_food_ingredients import *
from render_household_rooms import utensil
from render_time_calendar_money_shopping import clock,price_tag,bill,receipt
from render_household_objects import basket,cabinet,SILVER
def can(a,x,y,w,h,c=BLUE,label="",symbol=None):
    rect(a,x,y+6,w,h-6,c,GRAY,5)
    ellipse(a,x+w/2,y+6,w/2,9,"#d2d8d8",GRAY)
    ellipse(a,x+w/2,y+h,w/2,6,c,GRAY)
    rect(a,x+4,y+h*.29,w-8,h*.43,WHITE,GRAY,2)
    if label:a.text(label,x+w/2,y+h*.42,min(16,w*.21),INK,max_width=w-12)
    if symbol:
        if symbol=="fish":fish(a,x+w*.46,y+h*.61,.24 if w>60 else .13,BLUE)
        elif symbol=="soup":ellipse(a,x+w/2,y+h*.61,w*.26,7,ORANGE,BROWN)
        else:circle(a,x+w/2,y+h*.61,8,c,None)
def pack(a,x,y,w,h,c,label="",kind="box"):
    if kind=="bag":
        poly(a,[(x+6,y),(x+w-6,y),(x+w,y+h),(x,y+h)],c,INK)
        line(a,x+5,y+8,x+w-5,y+8,shade(c,.7),2)
        line(a,x+4,y+h-9,x+w-4,y+h-9,shade(c,.7),2)
    elif kind=="carton":
        rect(a,x,y+22,w,h-22,c,INK,2)
        poly(a,[(x,y+22),(x+w*.18,y),(x+w*.82,y),(x+w,y+22)],shade(c,1.22),INK)
        line(a,x+w*.18,y+3,x+w*.82,y+3,INK,3)
    else:
        rect(a,x,y,w,h,c,INK,5)
        poly(a,[(x+w,y),(x+w+9,y-8),(x+w+9,y+h-8),(x+w,y+h)],shade(c,.75),INK)
    rect(a,x+7,y+h*.35,w-14,h*.39,WHITE,GRAY,4)
    if label:a.text(label,x+w/2,y+h*.5,min(w*.21,19),INK,max_width=w-20)
def jar(a,x,y,w,h,c,label):
    rect(a,x,y+17,w,h-17,c,BROWN,13)
    rect(a,x+2,y,w-4,23,SILVER,GRAY,5)
    rect(a,x+5,y+h*.37,w-10,h*.34,WHITE,GRAY)
    if label:a.text(label,x+w/2,y+h*.54,min(18,w*.22),INK,max_width=w-14)
def drinkbottle(a,x,y,w,h,c,label="",cap=BLUE):
    poly(a,[(x+w*.35,y+19),(x+w*.65,y+19),(x+w*.72,y+45),(x+w,y+65),(x+w,y+h-7),(x+w*.86,y+h),(x+w*.14,y+h),(x,y+h-7),(x,y+65),(x+w*.28,y+45)],c,GRAY)
    rect(a,x+w*.33,y,w*.34,21,cap,INK,3)
    rect(a,x+4,y+h*.46,w-8,h*.27,WHITE,GRAY)
    if label:a.text(label,x+w/2,y+h*.59,min(18,w*.23),INK,max_width=w-12)
def egg(a,x,y,s=1):
    ellipse(a,x,y,19*s,25*s,CREAM,BROWN)
    ellipse(a,x-5*s,y-8*s,5*s,9*s,WHITE,None)
def eggcarton(a,x=45,y=126,w=230,h=106):
    rect(a,x,y+40,w,h-40,"#c9c8b0",GRAY,6)
    for i in range(6):egg(a,x+20+i*(w-40)/5,y+28,.82)
    rect(a,x,y+h-20,w,20,PALE,GRAY)
def tub(a,x,y,w,h,c,label=""):
    poly(a,[(x,y),(x+w,y),(x+w*.87,y+h),(x+w*.13,y+h)],c,INK)
    ellipse(a,x+w/2,y,w/2,13,shade(c,1.32),GRAY)
    rect(a,x+w*.13,y+h*.34,w*.74,h*.41,WHITE,GRAY,2)
    if label:a.text(label,x+w/2,y+h*.54,min(18,w*.19),INK,max_width=w*.69)
def cookie(a,x,y,s):
    circle(a,x,y,31*s,"#d9ae71",BROWN)
    for i in range(6):
        t=i*math.pi*2/6;circle(a,x+18*s*math.cos(t),y+18*s*math.sin(t),3.5*s,BROWN)
def cake(a,x,y,s=1):
    rect(a,x-75*s,y-8*s,150*s,65*s,"#e7b0aa",BROWN,6)
    ellipse(a,x,y-8*s,75*s,24*s,"#f5d9d2",BROWN)
    line(a,x-70*s,y+19*s,x+70*s,y+19*s,CREAM,8*s)
    for i in range(5):circle(a,x+(i-2)*25*s,y-12*s,8*s,RED,BROWN)
def rollbread(a,x,y,s):
    ellipse(a,x,y,50*s,28*s,GOLD,BROWN)
    for i in range(3):line(a,x-23*s+i*22*s,y-15*s,x-13*s+i*22*s,y+4*s,CREAM,3)
def loaf(a,x,y,s):
    rect(a,x-70*s,y-25*s,140*s,65*s,"#bd8551",BROWN,18)
    ellipse(a,x,y-25*s,70*s,23*s,"#e0b078",BROWN)
    for i in range(4):line(a,x-43*s+i*28*s,y-40*s,x-32*s+i*28*s,y-14*s,CREAM,3)
def cart(a,x=44,y=79,s=1):
    line(a,x,y,x+22*s,y,GRAY,8);line(a,x+22*s,y,x+52*s,y+145*s,GRAY,6)
    poly(a,[(x+27*s,y+28*s),(x+224*s,y+28*s),(x+193*s,y+123*s),(x+48*s,y+123*s)],LIGHT,GRAY)
    for i in range(5):line(a,x+(54+i*35)*s,y+32*s,x+(61+i*28)*s,y+119*s,GRAY,2)
    for j in range(3):line(a,x+37*s,y+(55+j*28)*s,x+210*s,y+(55+j*28)*s,GRAY,2)
    line(a,x+52*s,y+145*s,x+202*s,y+145*s,GRAY,6)
    for xx in [x+67*s,x+184*s]:circle(a,xx,y+159*s,14*s,DARK);circle(a,xx,y+159*s,6*s,GRAY)
def checkout(a,k):
    desk(a,48,194,224,62)
    rect(a,152,143,96,53,GRAY);rect(a,162,149,76,18,NAVY)
    for i in range(6):circle(a,169+i%3*23,176+i//3*9,3,INK)
    if k!="cash register":person(a,80,114,33,TEAL)
    if k=="checker":pack(a,113,172,34,35,GOLD,"RICE")
    elif k=="bagger":bag(a,106,162,61,69,WOOD)
    elif k=="checkstand":rect(a,43,187,91,13,DARK)
def market_scene(a,k):
    if k=="bottle return":
        rect(a,69,61,182,196,GRAY)
        rect(a,95,92,130,82,DARK);drinkbottle(a,133,91,49,83,LIGHT)
        rect(a,101,194,118,26,TEAL);a.text("RETURN",160,207,16,WHITE)
    elif k in ("manager","checker","bagger","cash register","checkstand"):
        checkout(a,k)
        if k=="manager":a.box(45,64,112,23,5,BLUE);a.text("MANAGER",101,75,13,WHITE)
    elif k=="line":
        for i in range(3):figure(a,78+i*81,250,145,shirtcol=[BLUE,TEAL,PURPLE][i])
        a.arrow(61,71,260,71)
    elif k=="aisle":
        for x in [41,194]:
            rect(a,x,53,85,206,WOOD,BROWN)
            for j in range(4):
                yy=91+j*47
                for i in range(3):pack(a,x+4+i*26,yy-29,22,28,[BLUE,RED,GOLD][i])
                line(a,x,yy,x+85,yy,BROWN,5)
        poly(a,[(130,87),(190,87),(240,259),(80,259)],PALE,GRAY)
    else:
        rect(a,40,56,240,194,PALE,BROWN)
        a.box(49,64,222,31,4,TEAL);a.text(k.upper(),160,79,18,WHITE,max_width=211)
        for j in range(2):
            y=105+j*75
            for i in range(4):
                x=55+i*54
                if k=="produce section":tomato(a,x+16,y+27,16) if i%2 else bulbveg(a,x+16,y+26,.35)
                elif k=="meat and poultry section":meatcut(a,x+22,y+25,.3,RAW,i%2==0)
                elif k=="baked goods":rollbread(a,x+22,y+29,.38)
                elif k=="canned goods":can(a,x+8,y+5,34,55,[BLUE,ORANGE,TEAL,RED][i])
                elif k=="beverages":drinkbottle(a,x+9,y+1,28,59,[ORANGE,LIGHT,RED,TEAL][i])
                elif k=="dairy section":pack(a,x+8,y+2,34,60,LIGHT,"MILK","carton") if i%2==0 else tub(a,x+4,y+25,44,35,BLUE)
                elif k=="paper products":roll(a,x+22,y+27,31,42)
                else:pack(a,x+4,y+3,40,59,[BLUE,TEAL,ORANGE,PURPLE][i],{"pet food":"PET","frozen foods":"FROZEN","baking products":"BAKE","snack foods":"SNACK"}[k],"bag" if i%2==0 else "box")
            line(a,49,y+65,271,y+65,BROWN,4)
def market(a,k):
    a.panel()
    sections={"bottle return","meat and poultry section","canned goods","aisle","baked goods","manager","dairy section","pet food","produce section","frozen foods","baking products","paper products","beverages","snack foods","checkstand","cash register","checker","line","bagger"}
    if k in sections:market_scene(a,k)
    elif k=="shopping cart":cart(a)
    elif k=="shopping basket":basket(a,50,122,220,120,BLUE)
    elif k=="paper bag":bag(a,82,73,156,180,WOOD)
    elif k=="plastic bag":
        poly(a,[(80,96),(106,96),(106,55),(137,55),(137,96),(185,96),(185,55),(216,55),(216,96),(240,96),(235,249),(85,249)],LIGHT,GRAY)
        line(a,100,108,114,239,WHITE,3);line(a,223,108,210,239,WHITE,3)
    elif k in ("soup","tuna","beans"):
        c={"soup":ORANGE,"tuna":BLUE,"beans":TEAL}[k];can(a,93,77,134,165,c,k.upper(),"fish" if k=="tuna" else "soup" if k=="soup" else "beans")
        if k=="beans":
            for i in range(6):ellipse(a,68+i*37,255,10,6,BROWN,None)
    elif k in ("rice","flour","sugar","potato chips","frozen vegetables","cake mix","spaghetti"):
        colors={"rice":BLUE,"flour":PALE,"sugar":PINK,"potato chips":ORANGE,"frozen vegetables":GREEN,"cake mix":PURPLE,"spaghetti":GOLD}
        pack(a,79,61,162,194,colors[k],k.upper(),"bag" if k not in ("cake mix","spaghetti") else "box")
        if k=="potato chips":
            for i in range(3):ellipse(a,125+i*32,211,19,10,GOLD,BROWN)
        elif k=="frozen vegetables":
            for i in range(3):circle(a,127+i*33,213,10,GREEN,TEAL)
    elif k in ("bread","rolls","cookies","cake"):
        if k=="bread":loaf(a,160,152,1.35);bread(a,216,211,.68)
        elif k=="rolls":
            for i in range(4):rollbread(a,101+i%2*113,118+i//2*95,.98)
        elif k=="cookies":
            for i in range(5):cookie(a,93+i%3*67,116+i//3*91,.94)
        else:cake(a,160,151,1.32)
    elif k in ("yogurt","sour cream","ice cream"):
        tub(a,74,105,172,132,BLUE if k=="yogurt" else WHITE if k=="sour cream" else PINK,k.upper())
        if k=="ice cream":circle(a,160,86,43,PINK,BROWN)
    elif k in ("butter","margarine"):
        if k=="butter":rect(a,70,130,180,76,GOLD,BROWN,5);poly(a,[(70,130),(91,105),(271,105),(250,130)],CREAM,BROWN);a.text("BUTTER",160,167,22,BROWN)
        else:tub(a,68,116,184,114,GOLD,"MARGARINE")
    elif k=="candy bar":
        pack(a,62,101,196,62,RED,"CHOCOLATE");rect(a,74,185,171,57,BROWN,INK)
        for i in range(5):line(a,81+i*32,190,81+i*32,237,ROAST,3)
    elif k=="gum":
        pack(a,56,94,208,83,TEAL,"GUM");forbidden=False
        for i in range(4):rect(a,78+i*43,193,33,46,WHITE,GRAY,6)
    elif k in ("oil","soda","bottled water","apple juice","milk"):
        c={"oil":GOLD,"soda":"#be7063","bottled water":LIGHT,"apple juice":ORANGE,"milk":WHITE}[k]
        if k=="milk":pack(a,92,61,136,196,BLUE,"MILK","carton")
        else:drinkbottle(a,102,55,116,202,c,k.upper())
    elif k=="eggs":eggcarton(a)
    elif k=="cheese":cheese(a,160,151,1.5)
    elif k=="spices":
        for i in range(3):jar(a,51+i*77,103,64,137,[RED,BROWN,GOLD][i],["CHILI","PEPPER","CURRY"][i])
    elif k=="instant coffee":jar(a,93,78,134,166,ROAST,"COFFEE")
    elif k in ("plastic wrap","aluminum foil"):
        c=LIGHT if k=="plastic wrap" else SILVER
        pack(a,43,96,234,64,BLUE if k=="plastic wrap" else GRAY,k.upper());rect(a,68,172,183,44,c,GRAY,4);ellipse(a,68,194,9,22,WHITE,GRAY)
        poly(a,[(89,216),(250,216),(265,251),(105,251)],c,GRAY)
    else:raise ValueError(k)
def container_art(a,k):
    a.panel()
    if k=="bottle":drinkbottle(a,104,57,112,198,LIGHT)
    elif k=="jar":jar(a,86,80,148,172,"#d6e5e8","")
    elif k=="can":can(a,90,78,140,171,SILVER)
    elif k=="carton":pack(a,92,55,136,201,WHITE,"","carton")
    elif k=="container":tub(a,61,108,198,125,LIGHT)
    elif k=="box":a.cube(70,84,151,WOOD)
    elif k=="bag":bag(a,88,64,144,189,WOOD)
    elif k=="package":pack(a,61,93,198,133,TEAL,"","bag")
    elif k=="six-pack":
        for i in range(6):can(a,63+i%3*69,73+i//3*81,55,100,RED,"SODA")
        rect(a,55,165,210,74,PALE,BROWN);a.text("6",160,202,33,INK)
    elif k=="loaf":loaf(a,160,162,1.55)
    elif k=="roll":rollbread(a,160,163,1.9)
    elif k in ("tube","a tube of toothpaste"):
        c=WHITE if k=="tube" else TEAL
        poly(a,[(96,57),(224,57),(198,221),(122,221)],c,GRAY)
        rect(a,130,221,60,35,SILVER,GRAY);line(a,100,65,220,65,GRAY,4)
        if k!="tube":a.text("TOOTHPASTE",160,136,17,WHITE,max_width=95)
    elif k=="a bottle of soda":drinkbottle(a,102,58,116,197,RED,"SODA")
    elif k=="a jar of jam":jar(a,88,81,144,171,PURPLE,"JAM")
    elif k=="a can of soup":can(a,87,83,146,164,ORANGE,"SOUP","soup")
    elif k=="a carton of eggs":eggcarton(a,47,115,226,129)
    elif k=="a container of cottage cheese":tub(a,64,102,192,140,LIGHT,"COTTAGE CHEESE")
    elif k=="a box of cereal":pack(a,83,56,150,197,GOLD,"CEREAL");ellipse(a,158,214,49,16,ORANGE,BROWN)
    elif k=="a bag of flour":pack(a,78,66,164,182,WHITE,"FLOUR","bag")
    elif k=="a package of cookies":pack(a,51,81,218,119,BLUE,"COOKIES","bag");cookie(a,124,219,.72);cookie(a,201,218,.65)
    elif k=="a six-pack of soda":
        for i in range(6):drinkbottle(a,51+i%3*77,64+i//3*54,56,127,ORANGE,"SODA")
        rect(a,45,166,230,80,RED);a.text("6 PACK",160,205,24,WHITE)
    elif k=="a loaf of bread":
        loaf(a,153,148,1.25);rect(a,64,90,191,125,None,BLUE,12);a.text("BREAD",160,227,16,BLUE)
    elif k=="a roll of paper towels":roll(a,154,146,121,171,WHITE);a.text("PAPER TOWELS",160,251,13,BLUE)
    else:raise ValueError(k)
def measuringcup(a,x,y,w,h,c,label):
    poly(a,[(x,y),(x+w,y),(x+w*.87,y+h),(x+w*.13,y+h)],LIGHT,BLUE)
    poly(a,[(x+9,y+h*.48),(x+w-9,y+h*.48),(x+w*.85,y+h-4),(x+w*.15,y+h-4)],c,BLUE)
    arc(a,x+w,y+h*.45,27,42,-90,90,GRAY,7)
    for j in range(5):line(a,x+13,y+15+j*(h-30)/5,x+34,y+15+j*(h-30)/5,BLUE,2)
    a.text(label,x+w*.56,y+h*.74,min(19,w*.22),INK,max_width=w*.7)
def scale(a,label):
    rect(a,81,156,158,85,BLUE,INK,15)
    rect(a,99,185,122,41,WHITE,GRAY,7);a.text(label,160,204,19,INK)
    ellipse(a,160,150,102,25,SILVER,GRAY)
def measure(a,k):
    a.panel()
    if k in ("a fluid ounce of water","milliliters (ml.)","a cup of flour","a cup of oil","a 1/4 cup of brown sugar","a 1/2 cup of raisins"):
        labels={"a fluid ounce of water":"1 fl oz","milliliters (ml.)":"mL","a cup of flour":"1 CUP","a cup of oil":"1 CUP","a 1/4 cup of brown sugar":"1/4 CUP","a 1/2 cup of raisins":"1/2 CUP"}
        c={"a fluid ounce of water":LIGHT,"milliliters (ml.)":BLUE,"a cup of flour":CREAM,"a cup of oil":GOLD,"a 1/4 cup of brown sugar":WOOD,"a 1/2 cup of raisins":PURPLE}[k]
        measuringcup(a,70,84,167,151,c,labels[k])
    elif k in ("teaspoon (tsp.)","a teaspoon of salt","a tablespoon of sugar"):
        utensil(a,"spoon",160,61,1)
        if k!="teaspoon (tsp.)":ellipse(a,160,99,20,27,WHITE,GRAY)
        a.text("1 tbsp" if k=="a tablespoon of sugar" else "1 tsp",220,164,17,BLUE)
    elif k in ("a pint of yogurt","a quart of milk","a gallon of apple juice"):
        if k=="a pint of yogurt":tub(a,65,96,190,146,TEAL,"1 PINT")
        elif k=="a quart of milk":pack(a,91,58,138,195,BLUE,"1 QUART","carton")
        else:drinkbottle(a,77,61,166,194,GOLD,"1 GALLON");arc(a,196,105,24,27,0,360,WHITE,8)
    elif k in ("an ounce of cheese","a pound of roast beef","Weigh the food"):
        scale(a,"1 oz" if k=="an ounce of cheese" else "1 lb" if k=="a pound of roast beef" else "250 g")
        if k=="an ounce of cheese":cheese(a,160,121,.67)
        elif k=="a pound of roast beef":meatcut(a,160,114,.75,ROAST)
        else:tomato(a,160,115,42)
    elif k=="Measure the ingredients":
        measuringcup(a,48,101,109,133,CREAM,"1 CUP");utensil(a,"spoon",236,91,.72)
    elif k=="Convert the measurements":
        measuringcup(a,40,102,86,109,BLUE,"1 CUP");measuringcup(a,192,102,86,109,BLUE,"237 mL");a.arrow(146,159,182,159)
    else:raise ValueError(k)
