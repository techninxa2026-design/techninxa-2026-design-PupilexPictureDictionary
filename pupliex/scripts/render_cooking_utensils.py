"""Cooking actions and distinctive kitchen utensil diagrams."""
from render_grocery_measures import *
from render_household_objects import appliance,cloth,pan,pot,tool
from render_household_rooms import tray,utensil
from render_fruit_vegetables import carrot
def steam(a,x,y):
    for i in range(3):
        xx=x+(i-1)*26
        a.line([(xx,y),(xx-6,y-14),(xx+5,y-27),(xx,y-41)],GRAY,2)
def burner(a,x,y):
    rect(a,x-104,y-35,208,105,WHITE,GRAY,7)
    for r in [36,25,14]:ellipse(a,x,y,r,r*.53,None,GRAY)
    for i in range(3):circle(a,x+58+i*14,y+48,4,INK)
def board(a,x=55,y=128,w=210,h=121):
    rect(a,x,y,w,h,WOOD,BROWN,11);circle(a,x+w-19,y+17,6,PALE,BROWN)
def knife(a,x,y,s=1,short=False):
    poly(a,[(x,y),(x+105*s,y-17*s),(x+114*s,y+4*s),(x+90*s,y+15*s),(x,y+17*s)],SILVER,GRAY)
    rect(a,x-51*s,y-3*s,54*s,23*s,DARK,INK,3)
def grater(a,x=105,y=75,s=1):
    poly(a,[(x,y+25*s),(x+70*s,y+25*s),(x+95*s,y+174*s),(x-20*s,y+174*s)],SILVER,GRAY)
    arc(a,x+35*s,y+25*s,24*s,23*s,180,360,DARK,8)
    for j in range(6):
        for i in range(3):ellipse(a,x+8*s+i*24*s,y+(42+j*20)*s,6*s,5*s,DARK)
def spoon(a,x,y,s=1,c=WOOD,ladle=False):
    ellipse(a,x,y,27*s,34*s,c,BROWN)
    if ladle:ellipse(a,x,y-7*s,19*s,22*s,GRAY,INK)
    line(a,x,y+29*s,x+12*s,y+139*s,c,13*s)
def whisk(a,x,y,s=1):
    for rx in [9,18,27,36]:ellipse(a,x,y,rx*s,52*s,None,GRAY)
    rect(a,x-9*s,y+46*s,18*s,90*s,DARK,INK,5)
def strainer(a,x,y,r=65,colander=False):
    ellipse(a,x,y+22,r,r*.53,SILVER,GRAY)
    ellipse(a,x,y,r,r*.38,LIGHT,GRAY)
    for i in range(6):
        for j in range(4):
            xx=x-r*.68+i*r*.27;yy=y-r*.17+j*r*.13
            if ((xx-x)/r)**2+((yy-y)/(r*.36))**2<.9:circle(a,xx,yy,2.5,GRAY,None)
    if colander:
        for d in [-1,1]:ellipse(a,x+d*(r+15),y,18,12,None,GRAY)
        rect(a,x-29,y+44,58,10,GRAY)
    else:line(a,x+r,y,x+r+63,y+29,DARK,10)
def cook(a,k):
    a.panel()
    if k=="bake":
        appliance(a,64,58,192,190,GRAY,True)
        cake(a,158,161,.62);a.text("350°",159,86,17,WHITE)
        clock(a,247,230,25,12,45)
    elif k=="break":
        bowl(a,160,188,82)
        for x,y in [(87,85),(157,78),(228,87)]:egg(a,x,y,.84)
        poly(a,[(126,113),(151,130),(142,145),(113,132)],CREAM,BROWN)
        poly(a,[(194,113),(169,130),(178,145),(207,132)],CREAM,BROWN)
        ellipse(a,160,189,28,9,GOLD,ORANGE);a.arrow(160,140,160,170)
    elif k in ("beat","mix","stir"):
        bowl(a,160,182,93)
        ellipse(a,160,177,75,18,GOLD if k=="beat" else ORANGE,BROWN)
        if k=="beat":whisk(a,172,117,.67)
        else:spoon(a,208,154,.64,WOOD);a.arrow(94,146,139,130)
        if k=="mix":
            for i in range(4):circle(a,109+i*27,177+(i%2)*6,6,[GREEN,RED][i%2],None)
    elif k in ("grease","pour","done","saute","fry","stirfry"):
        burner(a,160,184)
        pan(a,133,173,69)
        if k=="grease":
            rect(a,98,146,52,24,GOLD,BROWN);line(a,154,138,217,92,WOOD,9)
        elif k=="pour":
            bowl(a,210,97,43);ellipse(a,203,91,29,9,GOLD,ORANGE)
            poly(a,[(182,106),(195,114),(157,160),(142,155)],GOLD,ORANGE)
        elif k in ("saute","stirfry"):
            for i in range(11):rect(a,89+(i*23)%87,153+(i*17)%36,14,9,CREAM if k=="saute" else [GREEN,ORANGE,RED][i%3],BROWN,3)
            spoon(a,209,109,.62)
            steam(a,121,126)
        else:
            ellipse(a,134,169,44,26,CREAM,BROWN);circle(a,134,168,17,GOLD,ORANGE)
            if k=="done":circle(a,252,91,17,TEAL);line(a,242,91,249,97,WHITE,3);line(a,249,97,261,82,WHITE,3)
            else:steam(a,132,134)
    elif k in ("chop","cut","peel","slice","grate"):
        board(a)
        if k=="chop":
            bulbveg(a,105,168,.72)
            for i in range(5):rect(a,168+(i%3)*26,183+i//3*20,18,13,CREAM,BROWN,3)
            knife(a,148,119,.85)
        elif k=="cut":bird(a,129,178,.72,"#e6b3a0");knife(a,162,119,.83)
        elif k in ("peel","slice"):
            carrot(a,103,159,.61)
            if k=="slice":
                for i in range(4):ellipse(a,174+i*21,202,12,9,ORANGE,BROWN)
                knife(a,146,119,.86)
            else:
                line(a,187,128,219,198,GRAY,12);rect(a,168,111,53,19,SILVER);a.line([(164,161),(187,177),(174,201),(195,218)],ORANGE,4)
        else:grater(a,129,64,.79);cheese(a,96,206,.55)
    elif k in ("steam","boil","add","simmer"):
        burner(a,160,207);pot(a,71,135,178,94,SILVER,False)
        ellipse(a,160,134,86,16,LIGHT,GRAY)
        if k=="steam":florets(a,160,111,.6);steam(a,160,80)
        elif k=="boil":bird(a,160,132,.55,"#e3b6a2");steam(a,160,101)
        elif k=="add":
            tomato(a,100,85,19);florets(a,208,76,.32);a.arrow(148,81,148,124)
        else:steam(a,145,114);clock(a,248,83,26,1,0)
    elif k=="grill":
        ellipse(a,160,157,101,75,DARK,INK)
        for j in range(8):line(a,76,112+j*12,244,112+j*12,SILVER,2)
        meatcut(a,160,153,1.1,ROAST);steam(a,160,92)
        for d in [-1,1]:line(a,160+d*61,213,160+d*79,254,GRAY,6)
    elif k in ("roast","broil"):
        appliance(a,60,62,200,190,GRAY,True)
        if k=="roast":bird(a,160,172,.82,ROAST)
        else:meatcut(a,160,172,1.1,RAW);line(a,84,120,236,120,RED,6)
    else:raise ValueError(k)
def utensils(a,k):
    a.panel()
    if k=="can opener":
        can(a,70,140,105,104,BLUE)
        circle(a,154,138,21,GRAY)
        for d in [-1,1]:line(a,154,138,232,138+d*50,DARK,15)
    elif k=="grater":grater(a,115,61,1)
    elif k=="plastic storage container":
        rect(a,55,126,210,110,LIGHT,GRAY,14);rect(a,49,103,222,25,TEAL,GRAY,6)
    elif k in ("steamer","double boiler","pot","saucepan"):
        if k=="steamer":
            pot(a,73,131,174,106,SILVER,False);strainer(a,160,127,70,True);steam(a,160,100)
        elif k=="double boiler":pot(a,65,154,190,83,SILVER,False);pot(a,92,84,136,81,GRAY,True)
        elif k=="pot":pot(a,71,122,178,119,TEAL,True)
        else:pot(a,60,129,152,111,SILVER,True);line(a,210,154,275,114,DARK,12)
    elif k=="frying pan":pan(a,126,160,80);egg(a,111,158,.7)
    elif k in ("ladle","wooden spoon"):spoon(a,151,105,1.15,SILVER if k=="ladle" else WOOD,k=="ladle")
    elif k=="garlic press":
        rect(a,74,76,91,64,SILVER,GRAY,7)
        for i in range(7):circle(a,86+i%3*22,88+i//3*16,4,DARK)
        line(a,156,114,263,205,GRAY,16);line(a,156,114,235,245,GRAY,16)
        bulbveg(a,100,207,.53,True)
    elif k in ("casserole dish","roasting pan","roasting rack","cake pan","cookie sheet","pie pan"):
        if k=="pie pan":ellipse(a,160,163,108,62,SILVER,GRAY);ellipse(a,160,163,92,47,LIGHT,GRAY)
        elif k=="cake pan":ellipse(a,160,192,101,41,SILVER,GRAY);ellipse(a,160,143,101,41,GRAY,INK);ellipse(a,160,143,87,31,LIGHT,GRAY)
        else:
            c=WHITE if k=="casserole dish" else SILVER
            rect(a,53,107,214,124,c,GRAY,14)
            rect(a,64,119,192,99,LIGHT,GRAY,8)
            if k=="roasting rack":
                for i in range(10):line(a,69+i*20,122,69+i*20,213,GRAY,3)
            elif k in ("roasting pan","casserole dish"):
                for d in [-1,1]:rect(a,160+d*111-10,149,20,40,c,GRAY,4)
            else:
                for i in range(6):cookie(a,95+i%3*65,146+i//3*43,.51)
    elif k in ("carving knife","paring knife"):knife(a,112,151,1.3 if k=="carving knife" else .82);board(a,72,208,176,32)
    elif k=="vegetable peeler":
        line(a,160,110,160,242,DARK,19)
        poly(a,[(132,61),(188,61),(188,116),(160,129),(132,116)],SILVER,GRAY)
        rect(a,142,78,36,10,DARK);carrot(a,231,178,.55)
    elif k in ("colander","strainer"):strainer(a,143 if k=="strainer" else 160,153,78,k=="colander")
    elif k=="kitchen timer":
        circle(a,160,164,79,TEAL);circle(a,160,164,65,WHITE,GRAY)
        for i in range(12):
            t=i*math.pi/6;line(a,160+54*math.sin(t),164-54*math.cos(t),160+62*math.sin(t),164-62*math.cos(t),GRAY,2)
        line(a,160,164,189,123,RED,5);circle(a,160,164,5,GRAY)
    elif k=="spatula":
        rect(a,117,64,86,83,GRAY,INK,5)
        for j in range(3):rect(a,130+j*22,76,8,56,LIGHT,GRAY,2)
        line(a,160,145,160,251,DARK,15)
    elif k=="eggbeater":
        rect(a,132,67,56,83,DARK,INK,9);circle(a,188,107,29,SILVER,GRAY);line(a,188,107,223,107,GRAY,8)
        for x in [143,179]:ellipse(a,x,193,17,54,None,GRAY)
    elif k=="whisk":whisk(a,160,118,1.0)
    elif k=="tongs":
        for d in [-1,1]:
            line(a,160,238,160+d*38,90,GRAY,10)
            ellipse(a,160+d*39,87,14,26,SILVER,GRAY)
        arc(a,160,238,10,12,0,180,DARK,4)
    elif k=="lid":
        ellipse(a,160,171,104,55,SILVER,GRAY)
        ellipse(a,160,151,85,31,GRAY,INK);rect(a,137,111,46,21,DARK)
    elif k=="pot holders":
        for x,y,c in [(52,83,RED),(153,131,BLUE)]:
            rect(a,x,y,113,113,c,INK,10)
            for j in range(5):
                line(a,x+8,y+12+j*20,x+105,y+12+j*20,shade(c,1.45),1.5);line(a,x+12+j*20,y+8,x+12+j*20,y+105,shade(c,1.45),1.5)
            ellipse(a,x+99,y-5,9,10,None,GRAY)
    elif k=="rolling pin":
        line(a,48,160,272,160,BROWN,14);rect(a,83,122,154,76,WOOD,BROWN,16)
        for j in range(4):line(a,93,137+j*15,227,137+j*15,shade(WOOD,.85),1.4)
    elif k=="mixing bowl":bowl(a,160,148,104,TEAL);whisk(a,190,114,.58)
    else:raise ValueError(k)
