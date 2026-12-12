"""Original development artwork for time, calendars, money and shopping.
Identity-set digests independently derived from the owner's corrected corpus.
No source book artwork or private dictionary file is included.
"""
from pathlib import Path
import calendar
import datetime as dt
import hashlib
import json
import math
from PIL import Image
from render_numeric_vocabulary import Art, identity, shade, BG, INK, WHITE, BLUE, TEAL, RED, GOLD, GRAY, PALE, LIGHT, WOOD, BROWN, FOLDER, MANIFEST

SKIN="#f5c99f"
PURPLE="#8454b5"
PINK="#eb91ae"
NAVY="#153b72"
GREEN="#78b887"
ORANGE="#ef9850"
SILVER="#c5ccd2"
EXPECTED={
"t001":(25,"4e1c515dcaf3197e0d64bc7c5c0e6fde4b59475b1500bf1857d44672c041d65f"),
"t002":(22,"0be40f83971b3155ac03243ad206d8d67f9a6c8d83018f35fb1ee6e6d4893127"),
"t003":(18,"bdde84f9cc195d01fdeb7ae9c2088491bd39e462d48bdbad07706fd981fd4f53"),
"t004":(26,"a37f2205b052f57cc9907e8e0e9d494b514d2cb87d1c8f86ba9610381eb2c0c7"),
"t005":(9,"846132bb67424679da6a3deb5c46ea660ee20d5a2a8678fb9613b9c8dcb5ab95"),
"t006":(22,"49ef0ca3cb7f38eaef8845f07aac61a4bebe49748278b765e22b0e9eccb303db"),
"t007":(21,"39c60e03f00e6bd5c5b2c8aa85457b1dcd85d22a76d3e5178018e346f1528301"),
"t008":(24,"bf83837d0120ef9379fb191e66635ffadcf8bb5c6d292150d487bc9e4e4ea1c3"),
"t009":(15,"55d7df70f30792b2f9dd4d986429aed393623d17e3917611c1d241f5a68244da"),
"t010":(10,"f7dd0992f9f43dec4dca30cd52d7647c2e64296443e2fbfaf2e158a7a4a959ee"),
"t011":(78,"07efee61e8fe476e74361fdda5de62a82cda5e0e382221bfd80ab365298b8ae3"),
"t012":(35,"6b3e8e39abcd1643ead579aed1e8d5bcd5f1970a303c9635f59d7c8bce959506"),
"t013":(46,"ceb5ae7333dca39f154128d92ebc2730a3a9f4441d7645b4d47275719782b993"),
"t014":(17,"99a16e800e73c5baaea5ce8285216abb588990bbdd91bf2fcfb5b954b02e82b4"),
"t015":(16,"994d19bc7fa2b30bcef8292d9ae3d37bc5b4d59c85890fa05bab5b2c8a6463be")
}
def digest_set(rows):
    return len(rows),hashlib.sha256("\n".join(i+":"+h for i,h in sorted(rows)).encode()).hexdigest()

def clock(a,x,y,r,h,m,s=None,color=BLUE,highlight=None):
    a.ellipse(x,y,r+3,r+3,INK)
    a.ellipse(x,y,r,r,color)
    a.ellipse(x,y,r-6,r-6,WHITE)
    if highlight:
        start,end=highlight
        pts=[(x,y)]+[(x+(r-8)*math.sin(math.radians(start+(end-start)*i/80)),y-(r-8)*math.cos(math.radians(start+(end-start)*i/80))) for i in range(81)]
        a.poly(pts,shade(GOLD,1.55))
    for i in range(60):
        ang=2*math.pi*i/60
        a.line([(x+(r-9)*math.sin(ang),y-(r-9)*math.cos(ang)),(x+(r-(17 if i%5==0 else 12))*math.sin(ang),y-(r-(17 if i%5==0 else 12))*math.cos(ang))],INK if i%5==0 else GRAY,1.4 if i%5==0 else .6)
    for i in range(1,13):
        ang=i*math.pi/6
        a.text(str(i),x+(r-25)*math.sin(ang),y-(r-25)*math.cos(ang),max(7,r*.145),INK,max_width=35)
    for angle,length,width,col in [(30*(h%12+m/60),r*.45,5,INK),(6*m,r*.68,3.3,TEAL)]+([(6*s,r*.72,1.6,RED)] if s is not None else []):
        ang=math.radians(angle)
        a.line([(x,y),(x+length*math.sin(ang),y-length*math.cos(ang))],col,width)
    a.ellipse(x,y,4,4,RED)

def clock_example(a,h,m):
    a.shadow();clock(a,160,145,103,h,m,highlight=(0,m*6) if m else None)
    a.box(85,253,150,34,9,INK)
    a.text(f"{h}:{m:02}",160,270,23,WHITE)

def duration(a,unit):
    a.panel()
    if unit=="second":
        a.box(124,56,72,22,5,GRAY,INK)
        a.box(149,48,22,14,3,GRAY,INK)
        clock(a,160,155,80,12,0,1,RED)
        a.text("00:01",160,248,32,BLUE)
        a.text("1 s",160,95,12,RED)
    elif unit=="minute":
        clock(a,160,145,81,12,1,0,TEAL)
        a.text("60 seconds",160,244,26,BLUE)
    else:
        clock(a,100,148,57,1,0)
        clock(a,221,148,57,2,0,color=TEAL)
        a.arrow(150,71,202,71,RED)
        a.text("60 minutes",160,246,25,BLUE)

def sun(a,x,y,r=24):
    for i in range(12):
        z=i*math.pi/6
        a.line([(x+(r+5)*math.cos(z),y+(r+5)*math.sin(z)),(x+(r+12)*math.cos(z),y+(r+12)*math.sin(z))],ORANGE,2.5)
    a.ellipse(x,y,r,r,GOLD,ORANGE,2)
def moon(a,x,y,r,sky):
    a.ellipse(x,y,r,r,"#fff3ce")
    a.ellipse(x+r*.43,y-r*.25,r*.88,r*.88,sky)
def star(a,x,y,r=4,color=GOLD):
    pts=[(x+math.cos(-math.pi/2+i*math.pi/5)*(r if i%2==0 else r*.45),y+math.sin(-math.pi/2+i*math.pi/5)*(r if i%2==0 else r*.45)) for i in range(10)]
    a.poly(pts,color)
def home(a,x,y,s=1,color=WOOD):
    a.box(x,y+22*s,64*s,47*s,2,color,INK,1.8)
    a.poly([(x-6*s,y+24*s),(x+32*s,y-9*s),(x+70*s,y+24*s)],RED,INK,1.8)
    a.box(x+25*s,y+39*s,14*s,30*s,2,NAVY,INK,1)
    for k in (8,46):a.box(x+k*s,y+32*s,11*s,14*s,1,PALE,INK,1)
def day_scene(a,kind):
    a.shadow();night=kind in ("night","midnight","A.M.")
    sky=NAVY if night else "#f6bc91" if kind=="evening" else "#b7e2fa"
    a.box(27,38,266,230,15,sky,GRAY,2)
    settings={"morning":(66,154,7,0),"noon":(160,84,12,0),"afternoon":(232,118,15,0),"evening":(246,169,18,0),"night":(100,96,21,0),"midnight":(160,77,0,0),"A.M.":(85,105,6,0),"P.M.":(236,129,18,0)}
    x,y,h,m=settings[kind]
    if night:
        if kind=="A.M.":
            a.box(30,145,260,74,2,"#f4c5a7")
        moon(a,x,y,28,sky)
        for xx,yy in [(47,67),(114,65),(189,92),(241,57),(264,118)]:star(a,xx,yy,5,"#fff3ce")
    else:sun(a,x,y,23)
    a.ellipse(97,229,68,51,GREEN)
    a.ellipse(235,227,66,54,TEAL)
    a.box(30,222,260,43,5,"#8dbd7d" if not night else "#47776d")
    home(a,132,172,.95)
    clock(a,252,234,29,h,m,color=PURPLE if night else BLUE)
    a.box(39,232,89,29,6,WHITE,GRAY,1)
    a.text(f"{h%12 or 12}:{m:02} {'AM' if h<12 else 'PM'}",83,247,12,INK,max_width=82)
def early_late(a,early):
    a.panel()
    a.text("Arrival",86,63,16,BLUE)
    a.text("Starts",232,63,16,BLUE)
    clock(a,86,131,57,8,45 if early else 15,color=TEAL if early else RED)
    # Late example is 9:15, not 8:15.
    if not early:clock(a,86,131,57,9,15,color=RED)
    clock(a,232,131,57,9,0)
    a.arrow(144,132,173,132,TEAL if early else RED)
    a.box(51,215,218,39,8,LIGHT,GRAY,1)
    a.text("15 min before" if early else "15 min after",160,235,21,TEAL if early else RED)

ZONES=[("HST/HAST",-600),("AKST",-540),("PST",-480),("MST",-420),("CST",-360),("EST",-300),("AST",-240),("NST",-210)]
def zone(a,i):
    a.panel()
    label,mins=ZONES[i]
    local=12*60+mins
    a.text(label,160,63,22,BLUE)
    clock(a,160,146,68,local//60,local%60)
    a.box(46,221,228,37,6,LIGHT,GRAY,1)
    a.text(f"UTC -{abs(mins)//60:02}:{abs(mins)%60:02}",160,240,22,INK)
    a.text("Standard-time example",160,273,11,BLUE)
    # A 12:00 UTC reference is deliberately fixed; no live-time claim.
    a.text("12:00 UTC reference",160,287,10,INK)
def dst(a,on):
    a.panel();a.text("Summer example" if on else "Winter example",160,59,19,BLUE)
    clock(a,89,140,57,2,0,color=BLUE)
    clock(a,231,140,57,3 if on else 2,0,color=TEAL)
    a.arrow(148,139,172,139,RED if on else GRAY)
    a.text("+1 hour" if on else "Base offset",160,220,25,TEAL if on else BLUE)
    if on:sun(a,160,257,11)
    else:
        for z in range(6):
            angle=z*math.pi/3;a.line([(160,258),(160+16*math.cos(angle),258+16*math.sin(angle))],BLUE,2)

MONTHS=list(calendar.month_name)[1:]
DAYS=["Sun","Mon","Tue","Wed","Thu","Fri","Sat"]
def cal(a,x,y,w,h,year=2026,month=12,marked=(),weekdays=(),color=TEAL,heading=True):
    a.box(x,y,w,h,7,WHITE,GRAY,1.7)
    bar=max(19,h*.18)
    a.box(x+1,y+1,w-2,bar,5,BLUE)
    if heading:a.text(f"{calendar.month_abbr[month]} {year}",x+w/2,y+bar/2+1,max(9,min(19,w*.082)),WHITE,max_width=w-12)
    top=y+bar+6
    cell=(w-12)/7
    week_rows=calendar.Calendar(firstweekday=6).monthdayscalendar(year,month)
    rh=(h-bar-23)/max(5,len(week_rows))
    for i,s in enumerate(DAYS):
        a.text(s[0],x+6+(i+.5)*cell,top+3,max(7,w*.045),INK,max_width=cell)
    for r,row in enumerate(week_rows):
        for col,n in enumerate(row):
            if not n:continue
            xx=x+6+col*cell; yy=top+13+r*rh
            on=n in marked or col in weekdays
            if on:a.box(xx+1,yy,cell-2,rh-2,3,color,shade(color,.78),.8)
            a.text(str(n),xx+cell/2,yy+(rh-2)/2,max(7,min(14,rh*.62)),WHITE if on else INK,max_width=cell-2)
def week_strip(a,highlight,title=None):
    a.panel()
    if title:a.text(title,160,67,24,BLUE)
    for i,d in enumerate(DAYS):
        x=39+i*35
        a.text(d,x+16,126,12,INK,max_width=33)
        on=i in highlight
        a.box(x,146,32,59,5,TEAL if on else LIGHT,TEAL if on else GRAY,1.5)
        a.text(str(6+i),x+16,167,15,WHITE if on else INK)
        if on:
            a.line([(x+8,185),(x+14,192),(x+24,179)],WHITE,2.6)
    a.text("Dec 6–12, 2026",160,246,16,BLUE)
    if title:
        a.text(f"{len(highlight)} days",160,99,14,TEAL)
def day_art(a,i):
    week_strip(a,[i])
def calendar_concept(a,k):
    a.panel()
    if k=="year":
        a.text("2026",160,61,32,BLUE)
        for i in range(12):
            x=39+i%4*61;y=91+i//4*55
            a.box(x,y,57,48,4,LIGHT,GRAY,1)
            a.text(calendar.month_abbr[i+1],x+28,y+11,11,BLUE)
            for j in range(14):a.ellipse(x+7+j%7*7,y+22+j//7*9,1.8,1.8,TEAL)
    elif k=="month":cal(a,43,52,234,204,2026,12,marked=range(1,32))
    elif k=="week":
        cal(a,43,52,234,204,2026,12,marked=range(6,13))
    elif k=="day":
        a.box(83,65,154,174,12,WHITE,GRAY,2)
        a.box(84,65,152,43,7,BLUE)
        a.text("DEC",160,85,23,WHITE);a.text("9",160,159,78,BLUE)
        sun(a,160,218,12)
    elif k=="date":
        cal(a,43,52,234,204,2026,12,marked=[9])
        a.box(83,242,154,33,6,WHITE,GRAY,1)
        a.text("Dec 9, 2026",160,259,18,BLUE)
    else:
        sel={"today":[9],"tomorrow":[10],"yesterday":[8],"last week":list(range(1,6)),"this week":list(range(6,13)),"next week":list(range(13,20))}
        if k=="last week":
            cal(a,43,52,234,204,2026,12,marked=sel[k],color=PURPLE)
            # Last week runs Nov 29–Dec 5; December shows only its December dates.
            a.text("Nov 29–Dec 5",160,271,13,BLUE)
        else:cal(a,43,52,234,204,2026,12,marked=sel[k],color=PURPLE if k=="yesterday" else TEAL)
        if k in ("today","tomorrow","yesterday"):
            a.text("Example: Wed Dec 9 = today",160,269,11,BLUE)
        elif k=="this week":a.text("Dec 6–12",160,269,13,BLUE)
        elif k=="next week":a.text("Dec 13–19",160,269,13,BLUE)
def month_art(a,n):
    a.panel()
    a.text(MONTHS[n-1],160,58,25,BLUE)
    cal(a,43,79,234,181,2026,n)
def leaf(a,x,y,col,angle=0):
    a.poly([(x,y),(x+15*math.cos(angle-.55),y+15*math.sin(angle-.55)),(x+26*math.cos(angle),y+26*math.sin(angle)),(x+15*math.cos(angle+.55),y+15*math.sin(angle+.55))],col,BROWN,1)
def season(a,k):
    a.shadow();a.box(27,38,266,230,15,"#c6e6fa" if k!="fall" else "#f5d9aa",GRAY,2)
    a.box(30,225,260,40,6,WHITE if k=="winter" else GREEN)
    if k=="summer":sun(a,232,83,27)
    elif k=="spring":sun(a,74,82,19)
    a.line([(153,233),(153,142)],BROWN,15)
    for x,y in [(103,110),(141,94),(191,107),(207,153),(104,159)]:
        a.line([(153,174),(x,y)],BROWN,7)
        if k!="winter":
            a.ellipse(x,y,39,30,("#de9651" if k=="fall" else "#70b975" if k=="summer" else "#a8d8a0"),BROWN if k=="fall" else TEAL,1.5)
            if k=="spring":
                for j in range(5):a.ellipse(x-19+j*9,y-8+(j%2)*14,5,5,PINK)
    if k=="spring":
        for j in range(7):
            x=46+j*34;y=247-(j%2)*7
            a.line([(x,y),(x,y-16)],TEAL,2);a.ellipse(x,y-18,6,6,PINK)
    elif k=="summer":
        a.ellipse(76,243,25,12,"#79cbdf");a.poly([(56,214),(75,181),(96,214)],GOLD,ORANGE);a.line([(75,213),(75,245)],INK,2)
    elif k=="fall":
        for j in range(9):leaf(a,42+j*27,245-(j%3)*15,ORANGE if j%2 else RED,-.3+j*.3)
    else:
        for j in range(18):
            x=40+(j*53)%239;y=55+(j*29)%167
            star(a,x,y,4,WHITE)
        a.ellipse(225,234,23,23,WHITE,GRAY,1.5);a.ellipse(225,201,16,16,WHITE,GRAY,1.5);a.ellipse(220,198,2,2,INK);a.ellipse(230,198,2,2,INK);a.poly([(225,201),(239,204),(225,207)],ORANGE)
def gift(a,x,y,w=80,h=64,color=RED):
    a.box(x,y,w,h,5,color,INK,2);a.box(x-3,y-6,w+6,15,4,shade(color,1.2),INK,1.5)
    a.box(x+w*.44,y-6,w*.12,h+6,1,GOLD)
    a.ellipse(x+w*.38,y-15,w*.14,9,GOLD,BROWN,1);a.ellipse(x+w*.62,y-15,w*.14,9,GOLD,BROWN,1)
def heart(a,x,y,r,col=RED):
    a.ellipse(x-r*.44,y-r*.25,r*.57,r*.57,col);a.ellipse(x+r*.44,y-r*.25,r*.57,r*.57,col);a.poly([(x-r,y-r*.04),(x+r,y-r*.04),(x,y+r*1.02)],col)
def event_art(a,k):
    a.panel();cal(a,40,52,136,133,2026,12,marked=[9])
    if k=="birthday":
        a.box(168,164,103,74,10,PINK,INK,2)
        a.box(168,164,103,22,6,WHITE,GRAY,1)
        for x in [185,219,252]:
            a.box(x,143,6,21,2,BLUE);a.ellipse(x+3,139,3,7,GOLD)
        gift(a,59,209,72,44,TEAL)
    elif k=="anniversary":
        heart(a,224,121,33);a.ellipse(205,214,31,30,GOLD,BROWN,2);a.ellipse(205,214,20,20,WHITE);a.ellipse(239,218,31,30,GOLD,BROWN,2);a.ellipse(239,218,20,20,WHITE)
        star(a,254,177,11)
    elif k=="legal holiday":
        a.box(184,76,87,112,7,LIGHT,GRAY,1);a.line([(199,90),(199,169)],INK,3);a.poly([(200,92),(258,92),(247,109),(258,127),(200,127)],BLUE,INK,1)
        a.box(53,208,214,36,6,TEAL);a.text("PUBLIC HOLIDAY",160,226,18,WHITE)
    elif k=="religious holiday":
        a.box(184,75,90,108,8,NAVY);moon(a,225,119,25,NAVY);star(a,251,99,9)
        a.box(78,217,32,38,5,PURPLE,INK,1.5);a.ellipse(94,211,7,13,GOLD);a.ellipse(94,211,3,8,ORANGE)
        a.text("HOLIDAY",206,229,22,BLUE)
    elif k=="appointment":
        clock(a,230,137,47,10,30,color=TEAL);a.box(57,207,210,42,7,LIGHT,GRAY,1.5);a.text("10:30",118,228,25,BLUE);a.line([(207,226),(216,235),(232,214)],TEAL,3)
    else:
        a.box(184,147,90,96,10,ORANGE,INK,2);a.box(207,128,42,20,5,INK);a.box(214,134,28,12,3,LIGHT);a.line([(208,157),(208,231)],BROWN,3);a.line([(250,157),(250,231)],BROWN,3)
        sun(a,242,86,17);a.poly([(43,231),(107,208),(125,242),(43,250)],GOLD,BROWN,1.5);a.text("TRIP",86,233,15,INK)
def coin(a,x,y,r,value,metal,label=None):
    a.ellipse(x,y+5,r,r,shade(metal,.65),INK,2)
    a.ellipse(x,y,r,r,metal,INK,2)
    a.ellipse(x,y,r-8,r-8,shade(metal,1.3),shade(metal,.68),1.6)
    for i in range(28):
        q=i*math.pi/14
        a.line([(x+(r-4)*math.sin(q),y+(r-4)*math.cos(q)),(x+(r-7)*math.sin(q),y+(r-7)*math.cos(q))],shade(metal,.66),1)
    a.text(value,x,y-5,int(r*.58),INK,max_width=r*1.55)
    if label:a.text(label,x,y+r*.47,max(8,r*.18),INK,max_width=r*1.5)
def money_coin(a,i):
    values=["1¢","5¢","10¢","25¢","50¢","$1"]
    labels=["ONE CENT","FIVE CENTS","TEN CENTS","QUARTER","HALF DOLLAR","DOLLAR"]
    sizes=[73,82,70,88,97,104]
    a.shadow();coin(a,160,158,sizes[i],values[i],"#c98755" if i==0 else SILVER,labels[i])
    a.text("Illustration",160,279,12,GRAY)
def bill(a,x,y,w,h,value,color="#77ac81"):
    a.box(x,y,w,h,5,color,INK,1.8)
    a.box(x+6,y+6,w-12,h-12,4,shade(color,1.65),shade(color,.7),1.5)
    a.text(str(value),x+18,y+16,max(9,h*.16),INK,max_width=28)
    a.text(str(value),x+w-18,y+h-15,max(9,h*.16),INK,max_width=28)
    a.ellipse(x+w/2,y+h/2,w*.29,h*.33,WHITE,shade(color,.7),1)
    a.text("$"+str(value),x+w/2,y+h/2,max(14,h*.4),TEAL,max_width=w*.5)
    a.text("SAMPLE",x+w/2,y+h-12,max(7,h*.10),INK,max_width=w*.5)
def money_bill(a,value):
    a.shadow();bill(a,37,92,246,134,value)
    a.text("Educational sample",160,260,14,GRAY)
def checkpaper(a,x,y,w,h,k):
    a.box(x,y,w,h,5,WHITE,GRAY,2)
    a.box(x+4,y+4,w-8,22,3,LIGHT)
    a.text(k,x+w/2,y+15,min(17,w*.083),BLUE,max_width=w-14)
    for j in range(3):a.line([(x+13,y+37+j*20),(x+w-13,y+37+j*20)],GRAY,1.5)
    a.box(x+w*.68,y+35,w*.25,24,3,WHITE,GRAY,1)
    a.text("$25",x+w*.80,y+47,13,TEAL,max_width=w*.24)
    a.line([(x+w*.52,y+h-14),(x+w*.56,y+h-25),(x+w*.60,y+h-14),(x+w*.65,y+h-22),(x+w*.74,y+h-13),(x+w*.87,y+h-19)],BLUE,1.5)
    a.text("SAMPLE",x+w*.24,y+h-10,9,GRAY)
def cash(a):
    a.shadow()
    bill(a,42,68,225,111,10)
    bill(a,53,95,225,111,20)
    coin(a,82,220,36,"25¢",SILVER)
    coin(a,138,234,30,"5¢",SILVER)
    coin(a,199,222,38,"$1",SILVER)
def card(a,x,y,w=222,h=130):
    a.box(x,y,w,h,11,BLUE,INK,2)
    a.box(x+17,y+28,35,27,4,GOLD,BROWN,1)
    a.line([(x+17,y+41),(x+52,y+41)],BROWN,1);a.line([(x+34,y+28),(x+34,y+55)],BROWN,1)
    a.text("••••  ••••  ••••  0000",x+w/2,y+h*.65,18,WHITE,max_width=w-22)
    a.text("SAMPLE",x+w*.28,y+h*.86,12,WHITE)
    a.ellipse(x+w-41,y+h-24,13,13,GOLD);a.ellipse(x+w-25,y+h-24,13,13,ORANGE)
def money_doc(a,k):
    a.shadow()
    if k=="credit card":card(a,49,88)
    elif k=="personal check":checkpaper(a,33,88,254,139,"PERSONAL CHECK")
    elif k=="money order":
        checkpaper(a,33,67,254,158,"MONEY ORDER")
        a.box(45,243,230,29,6,TEAL);a.text("PREPAID",160,257,18,WHITE)
    else:
        checkpaper(a,39,78,242,145,"TRAVELER'S CHECK")
        a.box(92,227,136,29,6,LIGHT,GRAY,1);a.text("SIGN TWICE",160,242,15,BLUE)
def price_tag(a,x,y,w,h,value,col=WHITE):
    a.poly([(x,y+h*.5),(x+18,y),(x+w,y),(x+w,y+h),(x+18,y+h)],col,INK,2)
    a.ellipse(x+13,y+h*.5,4,4,GRAY)
    a.text(value,x+(w+18)/2,y+h/2,22,TEAL if col==WHITE else INK,max_width=w-25)
def bag(a,x,y,w,h,col=WOOD):
    a.box(x,y,w,h,6,col,BROWN,2)
    a.line([(x+w*.28,y+2),(x+w*.28,y-19),(x+w*.72,y-19),(x+w*.72,y+2)],BROWN,4)
    a.poly([(x+w-14,y+4),(x+w,y+4),(x+w,y+h),(x+w-14,y+h-5)],shade(col,.75))
def receipt(a,x,y,w,h,k="RECEIPT"):
    pts=[(x,y),(x+w,y),(x+w,y+h-6)]
    for j in range(12,-1,-1):pts.append((x+w*j/12,y+h-(0 if j%2 else 7)))
    pts.append((x,y))
    a.poly(pts,WHITE,GRAY,1.5)
    a.text(k,x+w/2,y+16,15,BLUE,max_width=w-12)
    for j,(label,v) in enumerate([("Item A","8.00"),("Item B","12.00"),("Tax","1.60"),("Total","21.60")]):
        yy=y+36+j*(h-51)/4
        if j==3:a.line([(x+8,yy-9),(x+w-8,yy-9)],GRAY,1.5)
        a.text(label,x+10,yy,11,INK,anchor="lm",max_width=w*.49)
        a.text(v,x+w-9,yy,11,TEAL,anchor="rm",max_width=w*.43)
def barcode(a,x,y,w,h):
    a.box(x,y,w,h,6,WHITE,GRAY,1.5)
    widths=[2,1,3,1,2,4,1,3,2,1,1,4,3,1,2,3,1,4,2,1,3,2,1,2,4,1,2,1]
    scale=(w-22)/(sum(widths)+len(widths))
    pos=x+11
    for bar in widths:
        a.box(pos,y+10,bar*scale,h-30,0,INK)
        pos+=(bar+1)*scale
    a.text("000 12345 000",x+w/2,y+h-12,10,INK,max_width=w-12)
def shopping_word(a,k):
    a.panel()
    if k in ("price tag","regular price","sale price","price/cost"):
        bag(a,52,118,121,130)
        if k=="price tag":
            a.line([(174,124),(191,119),(202,146)],GRAY,2)
            price_tag(a,153,150,121,64,"$20")
        elif k=="regular price":
            price_tag(a,164,141,111,58,"$30",LIGHT)
            a.text("REGULAR",223,218,14,BLUE)
        elif k=="sale price":
            price_tag(a,163,82,113,56,"$30",LIGHT);a.line([(180,109),(269,109)],RED,3)
            price_tag(a,163,157,113,58,"$20",GOLD);a.text("SALE",223,234,21,RED)
        else:
            price_tag(a,160,149,116,61,"$20");coin(a,227,232,22,"$1",SILVER)
    elif k=="bar code":
        a.box(56,59,208,198,9,PALE,BROWN,2);a.box(122,59,76,198,2,WOOD);barcode(a,75,108,170,97)
    elif k=="receipt":receipt(a,74,51,172,205)
    elif k in ("sales tax","total"):
        receipt(a,45,52,151,210)
        y=52+36+(2 if k=="sales tax" else 3)*(210-51)/4
        a.box(40,y-13,162,26,4,shade(GOLD,1.6),ORANGE,2)
        a.text("Tax  $1.60" if k=="sales tax" else "Total $21.60",121,y,14,INK)
        a.arrow(204,y,239,y,RED)
        a.text("+8%" if k=="sales tax" else "$21.60",247,y-25,18,BLUE,max_width=80)
    else:
        bill(a,52,58,216,91,20);price_tag(a,96,152,125,45,"$17")
        a.arrow(160,200,160,217)
        coin(a,105,242,23,"$1",SILVER);coin(a,160,242,23,"$1",SILVER);coin(a,215,242,23,"$1",SILVER)
def person(a,x,y,r=33,shirt=TEAL,hair=INK,skin=SKIN):
    a.ellipse(x,y+r*1.38,r*1.2,r*.68,shirt,INK,2)
    a.ellipse(x,y+r*.77,r*.25,r*.27,skin,INK,1)
    a.ellipse(x,y,r,r*1.08,skin,INK,2)
    a.ellipse(x,y-r*.62,r,r*.47,hair)
    for dx in [-.3,.3]:a.ellipse(x+r*dx,y,r*.08,r*.1,INK)
    a.line([(x-r*.16,y+r*.4),(x,y+r*.48),(x+r*.16,y+r*.4)],BROWN,1.8)
def arm(a,x,y,X,Y):
    a.line([(x,y),(X,Y)],INK,12);a.line([(x,y),(X,Y)],SKIN,8);a.ellipse(X,Y,5,5,SKIN,INK,1)
def shirt(a,x,y,w,h,col):
    a.poly([(x+w*.33,y),(x+w*.13,y+h*.12),(x,y+h*.35),(x+w*.19,y+h*.44),(x+w*.25,y+h*.28),(x+w*.25,y+h),(x+w*.75,y+h),(x+w*.75,y+h*.28),(x+w*.81,y+h*.44),(x+w,y+h*.35),(x+w*.87,y+h*.12),(x+w*.67,y),(x+w*.5,y+h*.10)],col,INK,1.5)
def shopping_action(a,k):
    a.panel()
    if k=="shop for":
        a.box(39,58,242,141,4,PALE,BROWN,2)
        for j in range(2):
            for i in range(4):shirt(a,50+i*57,65+j*64,48,52,[BLUE,RED,TEAL,PURPLE][(i+j)%4])
        person(a,157,207,26,ORANGE);arm(a,177,235,204,190)
        a.ellipse(221,173,25,25,None,TEAL,3);a.line([(237,192),(259,218)],TEAL,7)
    elif k in ("sell","pay for/buy","give"):
        person(a,72,122,31,BLUE);person(a,248,122,31,TEAL)
        a.box(36,216,248,41,5,WOOD,BROWN,2)
        if k=="give":
            gift(a,127,144,66,58,PURPLE);arm(a,95,166,127,178);arm(a,224,167,194,178);a.arrow(105,91,215,91)
        elif k=="sell":
            bag(a,128,142,64,64,ORANGE);arm(a,95,166,128,177);arm(a,224,166,195,178);a.arrow(109,86,211,86);bill(a,119,219,82,31,10)
        else:
            card(a,114,177,92,45);arm(a,93,166,115,190);arm(a,224,166,205,187);a.arrow(105,89,215,89);bag(a,211,220,45,35)
    elif k=="keep":
        person(a,160,118,45,PURPLE)
        gift(a,107,167,106,81,TEAL);arm(a,110,181,130,221);arm(a,210,181,190,221)
        heart(a,245,81,17);a.box(112,256,96,27,6,LIGHT,GRAY,1);a.text("KEEP",160,270,14,BLUE)
    elif k=="return":
        person(a,72,122,31,BLUE);person(a,248,122,31,TEAL);a.box(34,216,252,41,5,WOOD,BROWN,2)
        bag(a,124,144,66,66,ORANGE);arm(a,96,166,125,179);arm(a,224,166,192,178);a.arrow(102,88,216,88,RED);receipt(a,50,209,66,45,"RETURN")
        a.text("REFUND",210,241,14,BLUE)
    else:
        shirt(a,49,93,88,104,BLUE);shirt(a,183,93,88,104,RED)
        a.arrow(135,77,183,77,TEAL);a.arrow(183,216,135,216,BLUE)
        a.text("Exchange",160,255,22,BLUE)
def build_plan():
    rows=[]
    def add(t,s,word,page,fn,kind="word"):
        id=t+"_"+s
        rows.append((id,identity(id,word,kind,page),fn))
    for i,w in enumerate(["second","minute","hour"]):add("t012","0"+str(i+1),w,0,lambda a,w=w:duration(a,w))
    words=["one o'clock","one-oh-five/five after one","one-ten/ten after one","one-fifteen/a quarter after one","one-twenty/twenty after one","one twenty-five/twenty-five after one","one-thirty/half past one","one thirty-five/twenty-five to two","one-forty/twenty to two","one forty-five/a quarter to two","one-fifty/ten to two","one fifty-five/five to two"]
    for i,w in enumerate(words):add("t012","0"+str(i+4),w,0,lambda a,i=i:clock_example(a,1,i*5))
    for s,w in [("0AM","A.M."),("0PM","P.M.")]:add("t012",s,w,0,lambda a,w=w:day_scene(a,w))
    for i,w in enumerate(["morning","noon","afternoon","evening","night","midnight"]):add("t012","1"+str(i+16),w,1,lambda a,w=w:day_scene(a,w))
    for s,w,on in [("122","early",True),("123","late",False)]:add("t012",s,w,1,lambda a,on=on:early_late(a,on))
    for i,w in enumerate(["Hawaii-Aleutian time","Alaska time","Pacific time","mountain time","central time","eastern time","Atlantic time","Newfoundland time"]):add("t012","1"+str(i+24),w,1,lambda a,i=i:zone(a,i))
    for s,w,on in [("132","standard time",False),("133","daylight saving time",True)]:add("t012",s,w,1,lambda a,on=on:dst(a,on))
    for i,w in enumerate(["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"]):add("t013","0"+str(i+1),w,0,lambda a,i=i:day_art(a,i))
    for s,w in [("08","year"),("09","month"),("010","day"),("011","week"),("014","date"),("015","today"),("016","tomorrow"),("017","yesterday"),("018","last week"),("019","this week"),("020","next week")]:add("t013",s,w,0,lambda a,w=w:calendar_concept(a,w))
    for s,w,days in [("012","weekdays",[1,2,3,4,5]),("013","weekend",[0,6]),("021","every day",list(range(7))),("022","once a week",[2]),("023","twice a week",[1,4]),("024","three times a week",[1,3,5])]:add("t013",s,w,0,lambda a,days=days,w=w:week_strip(a,days,w.capitalize()))
    for i,w in enumerate(MONTHS):add("t013","1"+str(i+25),w,1,lambda a,i=i:month_art(a,i+1))
    for i,w in enumerate(["spring","summer","fall","winter"]):add("t013","1"+str(i+37),w,1,lambda a,w=w:season(a,w))
    for i,w in enumerate(["birthday","anniversary","legal holiday","religious holiday","appointment","vacation"]):add("t013","1"+str(i+41),w,1,lambda a,w=w:event_art(a,w))
    for i,w in enumerate(["a penny/1 cent","a nickel/5 cents","a dime/10 cents","a quarter/25 cents","a half dollar","a silver dollar"]):add("t014","0"+str(i+1),w,0,lambda a,i=i:money_coin(a,i))
    for i,(w,v) in enumerate([("a dollar",1),("five dollars",5),("ten dollars",10),("twenty dollars",20),("fifty dollars",50),("one hundred dollars",100)]):add("t014","0"+str(i+7),w,0,lambda a,v=v:money_bill(a,v))
    add("t014","013","cash",0,cash)
    for i,w in enumerate(["personal check","credit card","money order","traveler's check"]):add("t014","0"+str(i+14),w,0,lambda a,w=w:money_doc(a,w))
    for i,w in enumerate(["price tag","regular price","sale price","bar code","receipt","price/cost","sales tax","total","change"]):add("t015","0"+str(i+1),w,0,lambda a,w=w:shopping_word(a,w))
    for s,w in zip("ABCDEFG",["shop for","sell","pay for/buy","give","keep","return","exchange"]):
        add("t015","0"+s,w,0,lambda a,w=w:shopping_action(a,"pay for/buy" if w=="pay for/buy" else w),"action")
    assert len(rows)==114 and len({r[0] for r in rows})==114
    for t in ["t012","t013","t014","t015"]:
        actual=digest_set([(i,h) for i,h,_ in rows if i.startswith(t+"_")])
        assert actual==EXPECTED[t], f"Corpus identity mismatch {t}: {actual}"
    return rows
def main():
    rows=build_plan()
    manifest=json.loads(MANIFEST.read_text(encoding="utf-8"))
    ids={e["wordId"]:e for e in manifest["entries"]}
    hashes={e["sha256"] for e in manifest["entries"]}
    new=[]
    for id,digest,draw in rows:
        if id in ids:
            assert ids[id]["identitySha256"]==digest
            continue
        path=FOLDER/(id+".png")
        assert not path.exists()
        a=Art();draw(a);a.save(path)
        data=path.read_bytes();sha=hashlib.sha256(data).hexdigest()
        assert sha not in hashes, f"Duplicate raster {id}"
        hashes.add(sha)
        with Image.open(path) as im:
            im.load()
            assert im.size==(320,320) and len(im.getcolors(maxcolors=1000000))>8
        new.append({"wordId":id,"identitySha256":digest,"file":path.name,"sha256":sha,"bytes":len(data),"width":320,"height":320,"reviewStatus":"pending","origin":"Original AI-assisted educational 2D raster illustration; individually composed clock, calendar, money or shopping scene"})
    manifest["entries"].extend(new)
    MANIFEST.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Generated {len(new)} new distinct PNGs. Total {len(manifest['entries'])}.")
    for t,expected in EXPECTED.items():
        actual=digest_set([(e["wordId"],e["identitySha256"]) for e in manifest["entries"] if e["wordId"].startswith(t+"_")])
        print(f"{t}: {actual[0]} mapped; identity-set {'PASS' if actual==expected else 'MISMATCH'}")
        if t in ["t012","t013","t014","t015"]:assert actual==expected
if __name__=="__main__":main()
