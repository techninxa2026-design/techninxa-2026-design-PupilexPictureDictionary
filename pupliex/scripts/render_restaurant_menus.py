"""Original fast food, cafe and restaurant vocabulary illustrations."""
from render_grocery_measures import *
from render_cooking_utensils import steam,knife,spoon
from render_household_objects import couch,cloth,chair,appliance,sink,WATER
from render_household_rooms import tray,utensil
def burger(a,x,y,s=1,cheesy=False):
    rect(a,x-83*s,y+24*s,166*s,23*s,GOLD,BROWN,12)
    rect(a,x-83*s,y+5*s,166*s,23*s,ROAST,BROWN,11)
    if cheesy:poly(a,[(x-80*s,y),(x+80*s,y),(x+50*s,y+17*s),(x+10*s,y+7*s),(x-20*s,y+16*s)],GOLD,BROWN)
    for i in range(7):ellipse(a,x+(i-3)*22*s,y-3*s,19*s,8*s,GREEN,TEAL)
    rect(a,x-82*s,y-15*s,164*s,12*s,RED,BROWN,4)
    ellipse(a,x,y-26*s,85*s,41*s,"#dc9d50",BROWN)
    rect(a,x-83*s,y-25*s,166*s,13*s,"#dc9d50",None)
    for i in range(13):ellipse(a,x+(-61+(i*29)%122)*s,y+(-40+(i*13)%26)*s,3*s,2*s,CREAM,None)
def fries(a,x,y,s):
    for i in range(8):rect(a,x+(-56+i*15)*s,y-78*s+(i%3)*9*s,11*s,100*s,GOLD,BROWN,2)
    poly(a,[(x-63*s,y-22*s),(x+63*s,y-22*s),(x+48*s,y+76*s),(x-48*s,y+76*s)],RED,BROWN)
    a.text("FRIES",x,y+24*s,17*s,WHITE)
def pizza(a,x,y,r=100):
    circle(a,x,y,r,ROAST,BROWN);circle(a,x,y,r-11,GOLD,ORANGE)
    for i in range(8):
        t=i*math.pi/4;line(a,x,y,x+(r-4)*math.cos(t),y+(r-4)*math.sin(t),BROWN,1.6)
    for i in range(9):
        t=i*2*math.pi/9;circle(a,x+(r-36)*math.cos(t),y+(r-36)*math.sin(t),11,RED,BROWN)
    circle(a,x,y,11,RED,BROWN)
def salad(a,x,y,r=91,chef=False):
    bowl(a,x,y,r)
    for i in range(18):
        xx=x-r*.65+(i*23)%(r*1.3);yy=y-25+(i*17)%43
        ellipse(a,xx,yy,14,9,[GREEN,"#b3c67d",LEAF][i%3],TEAL)
    for i in range(5):tomato(a,x-r*.58+i*r*.29,y+7*(i%2),10)
    if chef:
        for i in range(4):rect(a,x-r*.55+i*r*.35,y-18,22,13,CREAM,BROWN,3)
def tallglass(a,x=160,y=151,c=ORANGE,style="drink",s=1):
    w=95*s;h=143*s
    poly(a,[(x-w/2,y-h/2),(x+w/2,y-h/2),(x+w*.36,y+h/2),(x-w*.36,y+h/2)],LIGHT,GRAY)
    poly(a,[(x-w*.42,y-h*.26),(x+w*.42,y-h*.26),(x+w*.32,y+h*.46),(x-w*.32,y+h*.46)],c,GRAY)
    ellipse(a,x,y-h/2,w/2,11*s,WHITE,GRAY)
    if style in ("ice","soda"):
        for i in range(3):a.cube(x-w*.32+i*w*.22,y-h*.2+(i%2)*h*.15,15*s,LIGHT)
    if style=="shake":
        circle(a,x,y-h/2,27*s,PINK,BROWN)
    if style!="water":line(a,x+9*s,y-h/2+15*s,x+39*s,y-h/2-41*s,RED,6*s)
def cond(a,k):
    c={"ketchup":RED,"mustard":GOLD,"mayonnaise":CREAM,"relish":GREEN,"salad dressing":ORANGE,"syrup":ROAST}[k]
    if k in ("mayonnaise","relish"):
        jar(a,90,74,140,171,c,k.upper())
    else:drinkbottle(a,100,62,120,194,c,k.upper(),c)
def muffin(a,x,y,s=1):
    poly(a,[(x-48*s,y),(x+48*s,y),(x+32*s,y+69*s),(x-32*s,y+69*s)],PINK,BROWN)
    for j in range(6):line(a,x+(-39+j*15)*s,y+6*s,x+(-26+j*10)*s,y+63*s,shade(PINK,.75),2)
    ellipse(a,x,y,58*s,34*s,"#cc9a63",BROWN)
    for j in range(6):circle(a,x+(-41+(j*19)%82)*s,y-13*s+(j%2)*18*s,4*s,BROWN)
def sandwich(a,x,y,s=1,grilled=False):
    poly(a,[(x-69*s,y+20*s),(x+69*s,y+20*s),(x+69*s,y-42*s)],GOLD,BROWN)
    poly(a,[(x-69*s,y+10*s),(x+69*s,y+10*s),(x+69*s,y-52*s)],CREAM,BROWN)
    poly(a,[(x-65*s,y+1*s),(x+66*s,y+1*s),(x+66*s,y-61*s)],GOLD if grilled else GREEN,BROWN)
    if grilled:
        for i in range(3):line(a,x+(20+i*15)*s,y-15*s,x+(45+i*7)*s,y-36*s,ROAST,3)
def menu_food(a,k,topic):
    a.panel()
    if k in ("hamburger","cheeseburger"):burger(a,160,158,1.15,k=="cheeseburger")
    elif k=="french fries":fries(a,160,160,1.18)
    elif k in ("soda","iced tea","milk shake"):tallglass(a,160,164,ROAST if k=="iced tea" else PINK if k=="milk shake" else "#bf8870","ice" if k=="iced tea" else "shake" if k=="milk shake" else "soda")
    elif k=="hot dog":
        ellipse(a,160,170,110,51,GOLD,BROWN)
        rect(a,61,135,198,45,ROAST,BROWN,22)
        a.line([(77+i*15,151+(i%2)*13) for i in range(11)],GOLD,5)
    elif k=="pizza":pizza(a,160,157,103)
    elif k in ("green salad","chef's salad"):salad(a,160,163,99,k=="chef's salad")
    elif k=="taco":
        ellipse(a,160,186,108,56,GOLD,BROWN)
        for i in range(12):ellipse(a,75+i*15,139+(i%3)*8,14,9,[GREEN,RED,ROAST][i%3],BROWN)
        poly(a,[(52,166),(268,166),(235,217),(160,241),(85,217)],GOLD,BROWN)
    elif k=="nachos":
        plate(a,160,167,104,False)
        for i in range(11):
            x=83+(i*39)%153;y=91+(i*29)%122
            poly(a,[(x,y),(x-22,y+38),(x+22,y+38)],GOLD,ORANGE)
        for i in range(5):circle(a,97+i*32,168+(i%2)*27,7,GREEN,TEAL)
    elif k=="frozen yogurt":
        tub(a,90,153,140,94,TEAL,"FROZEN YOGURT")
        for j in range(4):ellipse(a,160,144-j*20,63-j*12,16,PINK,BROWN)
        poly(a,[(145,87),(175,87),(163,57)],PINK,BROWN)
    elif k=="counter":
        rect(a,48,140,224,106,WOOD,BROWN);rect(a,42,123,236,21,SILVER,GRAY)
        burger(a,102,108,.35);tallglass(a,223,99,ROAST,"soda",.39)
    elif k=="muffin":muffin(a,109,141,.96);muffin(a,216,160,.82)
    elif k=="doughnut":
        for x,y,r in [(104,130,56),(207,199,54)]:
            circle(a,x,y,r,"#e1b174",BROWN);circle(a,x,y,r-9,PINK,BROWN);circle(a,x,y,r*.29,LIGHT,BROWN)
            for j in range(12):
                t=j*math.pi/6;line(a,x+(r*.6)*math.cos(t),y+(r*.6)*math.sin(t),x+(r*.78)*math.cos(t+.08),y+(r*.78)*math.sin(t+.08),[WHITE,BLUE,GOLD][j%3],2.2)
    elif k=="salad bar":
        desk(a,40,203,240,51)
        for j in range(3):
            for i in range(3):
                x=79+i*81;y=87+j*41;ellipse(a,x,y,34,18,[GREEN,RED,ORANGE][(i+j)%3],GRAY)
        rect(a,44,73,232,132,None,GRAY)
    elif k=="lettuce":
        for i in range(9):
            t=i*math.pi*2/9;vegleaf(a,160+55*math.cos(t),151+39*math.sin(t),.85,LEAF)
        vegleaf(a,160,154,1.1,"#a7c979")
    elif k=="booth":
        couch(a,46,95,94,148,RED);couch(a,180,95,94,148,RED);desk(a,119,155,82,72)
    elif k=="straw":
        for j,c in enumerate([RED,BLUE,TEAL]):
            a.line([(90+j*62,248),(113+j*62,100),(98+j*62,66)],c,13)
            for i in range(4):line(a,108+j*62,105+i*8,118+j*62,106+i*8,WHITE,2)
    elif k in ("sugar","sugar substitute"):
        for i in range(3):pack(a,67+i*68,104+i%2*21,59,109,WHITE if k=="sugar" else PINK,"SUGAR" if k=="sugar" else "SWEET","bag")
        if k=="sugar":
            for j in range(3):a.cube(112+j*37,220,24,WHITE)
    elif k in ("ketchup","mustard","mayonnaise","relish","salad dressing","syrup"):cond(a,k)
    elif k in ("eat","drink"):
        person(a,135,120,48,BLUE)
        if k=="eat":burger(a,210,184,.52);arm(a,168,174,196,180)
        else:tallglass(a,215,184,ORANGE,"drink",.62);arm(a,168,172,211,183)
    elif k=="scrambled eggs":
        plate(a,160,161,101,False)
        for i in range(17):
            x=100+(i*29)%123;y=107+(i*17)%103;ellipse(a,x,y,18,11,GOLD,ORANGE)
    elif k=="sausage":sausage(a,152,154,1.6,"#a76640");plate(a,222,219,43,False)
    elif k=="toast":
        bread(a,105,126,1.04,"#d9a96b");bread(a,207,187,1.04,"#c9975c");rect(a,189,174,29,23,GOLD,BROWN)
    elif k in ("waffles","pancakes"):
        for i in range(3):
            ellipse(a,160,194-i*29,91,31,"#d9a45e",BROWN)
        if k=="waffles":
            for i in range(5):
                for j in range(3):rect(a,95+i*27,122+j*14,20,12,"#b47d44",BROWN,2)
        rect(a,140,102,38,22,GOLD,BROWN)
    elif k=="bacon":strips(a,65,91,1.36);steam(a,160,77)
    elif k=="grilled cheese":sandwich(a,141,137,1.23,True);sandwich(a,194,221,.74,True)
    elif k=="soup of the day":
        bowl(a,160,158,103);ellipse(a,160,154,86,20,ORANGE,BROWN)
        for j in range(5):circle(a,110+j*24,154+(j%2)*9,6,LEAF,None)
        steam(a,160,117)
    elif k=="mashed potatoes":
        bowl(a,160,191,95);ellipse(a,160,158,69,42,CREAM,BROWN)
        for i in range(4):arc(a,160,156+i*9,40+i*6,10,180,360,WOOD,1.5)
        rect(a,145,125,31,19,GOLD,BROWN)
    elif k=="roast chicken":bird(a,160,161,1.39,ROAST,"chicken");steam(a,160,89)
    elif k=="steak":meatcut(a,160,160,1.5,ROAST);forbidden=False
    elif k=="baked potato":
        ellipse(a,160,166,105,62,ROAST,BROWN)
        poly(a,[(80,161),(160,120),(240,161),(160,190)],CREAM,BROWN)
        rect(a,144,148,33,22,GOLD,BROWN)
    elif k=="pasta":
        bowl(a,160,158,99)
        for i in range(25):arc(a,92+(i*29)%135,130+(i*17)%56,19,12,0,300,GOLD,4)
        for i in range(6):circle(a,101+i*23,158+(i%2)*11,8,RED,BROWN)
    elif k=="garlic bread":
        for x,y in [(110,125),(200,195)]:
            bread(a,x,y,1.03,GOLD)
            for i in range(6):ellipse(a,x-24+(i*17)%48,y-11+(i*13)%32,3,2,GREEN)
    elif k=="fried fish":fish(a,139,160,1.07,"#c39351");steam(a,153,112)
    elif k=="rice pilaf":
        bowl(a,160,170,97)
        for i in range(40):
            xx=88+(i*29)%144;yy=135+(i*17)%48
            ellipse(a,xx,yy,7,3,CREAM if i%4 else GREEN,WOOD)
    elif k=="cake":cake(a,160,151,1.14);plate(a,220,225,38,False)
    elif k=="pudding":
        poly(a,[(96,132),(224,132),(205,224),(115,224)],"#d5a56f",BROWN);ellipse(a,160,132,64,21,ROAST,BROWN)
        ellipse(a,160,224,82,13,WHITE,GRAY);circle(a,160,112,12,RED)
    elif k=="pie":
        ellipse(a,160,188,107,56,SILVER,GRAY);ellipse(a,160,152,105,46,"#c69554",BROWN)
        for i in range(5):line(a,80+i*33,135,118+i*26,174,CREAM,5)
        for i in range(4):line(a,80+i*39,168,119+i*28,128,CREAM,5)
    elif k in ("coffee","decaf coffee","tea"):
        cup(a,146,160,66,WHITE)
        ellipse(a,146,138,59,9,ROAST if k!="tea" else ORANGE,BROWN)
        steam(a,146,109)
        if k=="decaf coffee":a.text("DECAF",147,174,19,BLUE)
        if k=="tea":rect(a,183,170,24,29,TEAL);line(a,195,170,199,137,GRAY,1.5)
    else:raise ValueError(k)
    if k=="steak":
        for i in range(5):line(a,106+i*26,131,125+i*26,184,BROWN,3)
def menu_card(a,x,y,w,h):
    rect(a,x,y,w,h,WHITE,BROWN,5);a.text("MENU",x+w/2,y+17,16,BLUE,max_width=w-6)
    for i in range(5):line(a,x+10,y+35+i*12,x+w-10,y+35+i*12,GRAY,1.4)
def setting(a,x=160,y=161,s=1):
    plate(a,x,y,59*s,False)
    utensil(a,"fork",x-77*s,y-54*s,.64*s)
    utensil(a,"knife",x+77*s,y-54*s,.64*s)
    ellipse(a,x+65*s,y-68*s,17*s,8*s,WATER,GRAY)
def restaurant(a,k):
    a.panel()
    if k in ("hostess","patron/diner","server/waitress","server/waiter","busperson","chef"):
        figure(a,124,254,186,shirtcol=BLUE if k in ("hostess","patron/diner") else WHITE)
        if k=="hostess":desk(a,173,176,103,75);menu_card(a,184,83,81,100)
        elif k=="patron/diner":desk(a,171,179,106,73);plate(a,224,177,32,False)
        elif k=="chef":
            for i in range(3):circle(a,100+i*23,64,22,WHITE,GRAY)
            rect(a,95,68,60,24,WHITE,GRAY);pot(a,184,182,78,58,GRAY,False)
        else:
            tray(a,165,155,102,43);arm(a,144,161,179,180)
            if k=="busperson":
                plate(a,213,169,27,False);cloth(a,175,197,77,43,TEAL)
            elif k=="server/waitress":rect(a,110,165,29,64,TEAL,GRAY)
            else:poly(a,[(122,117),(132,138),(122,152),(112,138)],NAVY,INK)
    elif k=="dining room":
        for x,y in [(91,119),(218,119),(91,213),(218,213)]:
            ellipse(a,x,y,49,22,WOOD,BROWN);plate(a,x,y,18,False)
            for d in [-1,1]:rect(a,x+d*44-9,y-12,18,35,BLUE,INK)
    elif k=="menu":menu_card(a,61,54,198,203)
    elif k in ("set the table","seat the customer","pour the water","order from the menu","take the order","clear the table","carry the tray","leave a tip","pay the check","serve the meal"):
        person(a,87,114,33,BLUE);person(a,237,113,33,TEAL)
        desk(a,42,200,236,53)
        if k=="set the table":setting(a,160,193,.67)
        elif k=="seat the customer":chair(a,137,161,53,86);a.arrow(104,167,146,182)
        elif k=="pour the water":
            tallglass(a,177,192,LIGHT,"water",.45);drinkbottle(a,111,130,42,80,LIGHT);line(a,156,159,177,177,WATER,3)
        elif k in ("order from the menu","take the order"):menu_card(a,119 if k=="order from the menu" else 184,151,71,82);arm(a,111,154,148,173)
        elif k=="clear the table":plate(a,159,193,44,False);tray(a,192,179,78,46);a.arrow(162,177,215,178)
        elif k=="carry the tray":tray(a,114,152,108,49);plate(a,169,165,30,False);arm(a,107,154,132,178)
        elif k=="leave a tip":bill(a,119,162,82,44,5);plate(a,239,197,29,False)
        elif k=="pay the check":receipt(a,130,152,74,82,"CHECK");bill(a,189,183,72,41,20)
        else:plate(a,160,187,48,False);meatcut(a,160,184,.44,ROAST);arm(a,215,153,187,182)
    elif k=="dessert tray":tray(a,44,110,232,137);cake(a,106,148,.64);muffin(a,214,157,.58)
    elif k=="bread basket":
        basket(a,49,137,222,102,WOOD);rollbread(a,101,137,.75);rollbread(a,207,141,.72);rollbread(a,156,111,.75)
    elif k in ("kitchen","dishroom","dishwasher"):
        if k=="kitchen":appliance(a,49,100,115,143,GRAY,True);pot(a,177,152,80,72,GRAY,True)
        elif k=="dishroom":sink(a,49,147,222,87);forbidden=False
        else:appliance(a,69,58,182,196,GRAY)
    elif k=="place setting":setting(a,160,161,1.02)
    elif k in ("dinner plate","bread-and-butter plate","salad plate","saucer"):
        r={"dinner plate":99,"bread-and-butter plate":65,"salad plate":80,"saucer":51}[k]
        plate(a,160,159,r,False)
        if k=="bread-and-butter plate":bread(a,160,155,.48)
        elif k=="salad plate":salad(a,160,155,55)
        elif k=="saucer":ellipse(a,160,159,28,19,None,GRAY)
    elif k=="soup bowl":bowl(a,160,158,93);ellipse(a,160,155,77,17,ORANGE,BROWN)
    elif k=="water glass":tallglass(a,160,160,LIGHT,"water")
    elif k=="wine glass":
        poly(a,[(105,70),(215,70),(205,140),(160,167),(115,140)],LIGHT,GRAY)
        poly(a,[(116,111),(204,111),(196,139),(160,160),(124,139)],PURPLE,GRAY)
        line(a,160,167,160,237,GRAY,5);ellipse(a,160,240,40,7,LIGHT,GRAY)
    elif k=="cup":cup(a,147,151,68,TEAL)
    elif k=="napkin":cloth(a,70,82,180,158,WHITE,True)
    elif k in ("salad fork","dinner fork","steak knife","knife","teaspoon","soupspoon"):
        typ="fork" if "fork" in k else "knife" if "knife" in k else "spoon"
        s={"salad fork":.82,"dinner fork":1.06,"steak knife":1.1,"knife":.95,"teaspoon":.75,"soupspoon":1.05}[k]
        utensil(a,typ,155,67,s)
        if k=="steak knife":
            for i in range(7):line(a,174,80+i*9,181,84+i*9,GRAY,2)
    else:raise ValueError(k)
    if k=="dishroom":
        for i in range(4):plate(a,75+i*29,104+i%2*10,23,False)
    elif k=="dishwasher":
        for i in range(4):ellipse(a,108+i*31,173,13,32,WHITE,GRAY)
def fastfood(a,k):menu_food(a,k,"fast")
def coffee_shop(a,k):menu_food(a,k,"coffee")
