"""Original flat garment diagrams for clothing vocabulary."""
from render_grocery_measures import *
from render_household_objects import cloth
def top(a,x,y,s=1,c=BLUE,sleeve="long",neck="round",style="plain",length=1):
    # coordinates local to a garment, with sleeves, neckline, and front seam
    bottom=72*length
    cuff=80 if sleeve=="long" else 12 if sleeve=="short" else -35
    if sleeve=="none":
        pts=[(-38,-65),(-17,-65),(-12,-40),(12,-40),(17,-65),(38,-65),(44,-29),(40,0),(47,bottom),(-47,bottom),(-40,0),(-44,-29)]
    else:
        pts=[(-25,-65),(-61,-52),(-86,-21),(-78,cuff),(-53,cuff),(-48,-12),(-43,bottom),(43,bottom),(48,-12),(53,cuff),(78,cuff),(86,-21),(61,-52),(25,-65)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],c,INK)
    if neck=="v":poly(a,[(x-22*s,y-65*s),(x,y-27*s),(x+22*s,y-65*s)],WHITE,INK)
    elif neck=="collar":
        poly(a,[(x-25*s,y-64*s),(x-7*s,y-40*s),(x-28*s,y-24*s),(x-44*s,y-56*s)],shade(c,1.24),INK)
        poly(a,[(x+25*s,y-64*s),(x+7*s,y-40*s),(x+28*s,y-24*s),(x+44*s,y-56*s)],shade(c,1.24),INK)
    elif neck=="turtle":rect(a,x-26*s,y-81*s,52*s,23*s,c,INK,5)
    else:arc(a,x,y-65*s,24*s,18*s,0,180,INK,2)
    if style in ("buttons","jacket","suit","uniform","cardigan","robe"):
        line(a,x,y-38*s,x,y+bottom*s,shade(c,.7),2)
        for j in range(5):
            yy=y+(-25+j*21)*s
            if yy<y+bottom*s:circle(a,x+3*s,yy,2.9*s,GOLD if style=="uniform" else shade(c,.65),INK)
    if style in ("jacket","suit","uniform","cardigan"):
        for d in [-1,1]:
            poly(a,[(x+d*25*s,y-60*s),(x+d*41*s,y-28*s),(x,y+8*s),(x+d*12*s,y-41*s)],shade(c,.8),INK)
            rect(a,x+d*25*s-13*s,y+31*s,26*s,18*s,c,INK,2)
    if style in ("knit","sweat","puffer"):
        for j in range(5):
            yy=y+(-20+j*18)*s
            if yy<y+bottom*s:line(a,x-39*s,yy,x+39*s,yy,shade(c,.8),1.3)
        rect(a,x-42*s,y+bottom*s-13*s,84*s,13*s,shade(c,.82),INK,1)
    if style=="pocket":rect(a,x+13*s,y-15*s,25*s,27*s,shade(c,1.1),INK,2)
    if style=="robe":
        line(a,x-42*s,y+9*s,x+42*s,y+9*s,shade(c,.72),8)
        line(a,x+4*s,y+10*s,x+23*s,y+50*s,shade(c,.72),5)
def pants(a,x,y,s=1,c=BLUE,length=1,width=1,style="plain"):
    h=151*length
    pts=[(-55,-69),(55,-69),(59,1),(47*width,h-69),(9,h-69),(0,-12),(-9,h-69),(-47*width,h-69),(-59,1)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],c,INK)
    rect(a,x-55*s,y-69*s,110*s,15*s,shade(c,.83),INK,2)
    line(a,x,y-53*s,x,y-15*s,shade(c,.66),2)
    for d in [-1,1]:
        arc(a,x+d*38*s,y-48*s,17*s,23*s,0,180,shade(c,.66),2)
        if style=="jeans":line(a,x+d*43*s,y-22*s,x+d*36*s,y+(h-75)*s,GOLD,1.3)
    if style=="drawstring":
        line(a,x,y-51*s,x-13*s,y-34*s,WHITE,3);line(a,x,y-51*s,x+13*s,y-34*s,WHITE,3)
def dress(a,x,y,s=1,c=PURPLE,kind="dress",length=1):
    h=99*length
    sleeved=kind in ("maternity","tunic","nightgown","nightshirt","casual")
    pts=[(-22,-75),(-47,-65),(-70,-36),(-47,-20),(-33,-41),(-27,-3),(-78,h),(78,h),(27,-3),(33,-41),(47,-20),(70,-36),(47,-65),(22,-75)] if sleeved else [(-35,-75),(-19,-75),(-13,-50),(13,-50),(19,-75),(35,-75),(42,-34),(27,-4),(77,h),(-77,h),(-27,-4),(-42,-34)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],c,INK)
    arc(a,x,y-75*s,22*s,18*s,0,180,INK,2)
    if kind=="maternity":
        ellipse(a,x,y+30*s,53*s,42*s,shade(c,1.1),shade(c,.83))
    else:line(a,x-28*s,y-3*s,x+28*s,y-3*s,shade(c,.68),3)
    for d in [-1,1]:line(a,x+d*15*s,y+3*s,x+d*42*s,y+(h-8)*s,shade(c,.82),1.7)
    if kind in ("gown","formal"):circle(a,x,y-5*s,6*s,GOLD,BROWN)
    if kind=="jumper":rect(a,x-21*s,y-49*s,42*s,28*s,shade(c,1.2),INK,2)
def skirt(a,x,y,s=1,c=PURPLE,length=1,split=False):
    h=115*length
    poly(a,[(x-49*s,y-54*s),(x+49*s,y-54*s),(x+81*s,y+h*s),(x-81*s,y+h*s)],c,INK)
    rect(a,x-49*s,y-54*s,98*s,14*s,shade(c,.8),INK)
    for d in [-1,1]:line(a,x+d*24*s,y-37*s,x+d*51*s,y+(h-4)*s,shade(c,.74),2)
    if split:poly(a,[(x,y+54*s),(x-13*s,y+h*s),(x+13*s,y+h*s)],PALE,INK)
def shoe(a,x,y,s=1,c=BROWN,kind="loafer"):
    if kind in ("boot","hiking","rain"):
        pts=[(-42,-77),(10,-77),(16,-9),(48,9),(65,32),(64,47),(-48,47),(-52,5)]
    elif kind in ("heel","pump","lowheel"):
        pts=[(-56,-24),(-23,-10),(12,15),(50,17),(67,32),(62,45),(-3,45),(-35,10),(-45,45),(-57,45)]
    elif kind=="sandal":
        pts=[(-62,24),(-20,11),(40,12),(66,24),(62,42),(-62,42)]
    else:pts=[(-60,-19),(-27,-33),(4,-5),(47,10),(65,25),(65,42),(-60,42)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],c,INK)
    line(a,x-55*s,y+40*s,x+60*s,y+40*s,shade(c,.6),6*s)
    if kind in ("athletic","tennis","oxford","hiking"):
        for i in range(4):line(a,x+(-29+i*11)*s,y+(-13+i*6)*s,x+(-13+i*11)*s,y+(-22+i*6)*s,WHITE if kind in ("tennis","athletic") else GOLD,2.5)
    if kind=="athletic":poly(a,[(x-17*s,y+3*s),(x+41*s,y+21*s),(x+1*s,y+25*s)],WHITE,GRAY)
    elif kind=="sandal":
        for i in range(2):line(a,x+(-13+i*28)*s,y+14*s,x+(-25+i*28)*s,y+39*s,c,12*s)
    elif kind=="loafer":rect(a,x-18*s,y+3*s,49*s,12*s,shade(c,1.32),INK,3)
    if kind=="lowheel":rect(a,x-57*s,y+31*s,15*s,15*s,c,INK)
def cap(a,x,y,s=1,c=BLUE,kind="cap"):
    if kind in ("hat","straw"):
        ellipse(a,x,y+29*s,79*s,23*s,c,BROWN)
        rect(a,x-43*s,y-45*s,86*s,76*s,c,INK,20)
        rect(a,x-43*s,y+11*s,86*s,17*s,shade(c,.7),INK)
        if kind=="straw":
            for j in range(4):line(a,x-37*s,y+(-31+j*12)*s,x+37*s,y+(-31+j*12)*s,BROWN,1.2)
    elif kind in ("ski","mask"):
        rect(a,x-48*s,y-65*s,96*s,110*s,c,INK,30)
        rect(a,x-50*s,y+16*s,100*s,27*s,shade(c,.83),INK,5)
        if kind=="mask":
            rect(a,x-34*s,y-26*s,68*s,24*s,PALE,INK,12)
            ellipse(a,x,y+9*s,13*s,8*s,PALE,INK)
        else:circle(a,x,y-67*s,15*s,c,INK)
    else:
        ellipse(a,x,y,64*s,49*s,c,INK);rect(a,x-64*s,y,128*s,21*s,c,INK,7)
        ellipse(a,x+46*s,y+22*s,65*s,14*s,shade(c,.82),INK)
        line(a,x,y-46*s,x,y+16*s,shade(c,.7),2)
def sock(a,x,y,s=1,c=BLUE,long=1):
    h=95*long
    poly(a,[(x-24*s,y-h*s),(x+24*s,y-h*s),(x+23*s,y+10*s),(x+64*s,y+20*s),(x+70*s,y+42*s),(x+26*s,y+54*s),(x-26*s,y+34*s)],c,INK)
    rect(a,x-24*s,y-h*s,48*s,15*s,shade(c,.74),INK)
def glove(a,x,y,s,c,mitten=False):
    if mitten:pts=[(-28,58),(-34,-5),(-49,-30),(-35,-43),(-21,-20),(-19,-57),(0,-69),(24,-62),(33,-33),(28,58)]
    else:pts=[(-31,58),(-38,-2),(-54,-22),(-46,-36),(-25,-17),(-23,-59),(-10,-66),(-3,-31),(0,-76),(14,-76),(18,-28),(25,-68),(38,-65),(36,-21),(47,-47),(57,-38),(42,6),(31,58)]
    poly(a,[(x+u*s,y+v*s) for u,v in pts],c,INK)
    rect(a,x-30*s,y+34*s,60*s,24*s,shade(c,.8),INK)
def glasses(a,x=160,y=149,s=1):
    for d in [-1,1]:
        rect(a,x+d*53*s-43*s,y-32*s,86*s,64*s,DARK,INK,18)
        line(a,x+d*53*s-30*s,y-17*s,x+d*53*s+13*s,y-17*s,GRAY,4)
    line(a,x-10*s,y-13*s,x+10*s,y-13*s,INK,5)
    for d in [-1,1]:line(a,x+d*96*s,y-17*s,x+d*112*s,y-48*s,INK,5)
def clothing1(a,k):
    a.panel()
    if k in ("three-piece suit","suit","uniform","tuxedo"):
        c=GRAY if k=="three-piece suit" else NAVY if k=="suit" else TEAL if k=="uniform" else DARK
        top(a,106,128,.79,c,"long","collar","uniform" if k=="uniform" else "suit")
        pants(a,225,167,.62,c)
        if k=="three-piece suit":top(a,161,218,.35,GRAY,"none","v","buttons",.8)
        if k=="tuxedo":poly(a,[(92,93),(106,99),(120,93),(120,110),(106,104),(92,110)],INK)
    elif k in ("dress","jumper","maternity dress","tunic","evening gown"):
        dress(a,160,132,.97,PURPLE if k=="dress" else BLUE if k=="jumper" else PINK if k=="maternity dress" else TEAL if k=="tunic" else NAVY,{"dress":"dress","jumper":"jumper","maternity dress":"maternity","tunic":"tunic","evening gown":"gown"}[k],1.2 if k=="evening gown" else .87)
    elif k in ("jeans","slacks/pants","shorts","sweatpants","leggings"):
        pants(a,160,137,1.15,BLUE if k=="jeans" else GRAY if k in ("slacks/pants","sweatpants") else PURPLE if k=="leggings" else TEAL,.52 if k=="shorts" else 1.0,.65 if k=="leggings" else 1,"jeans" if k=="jeans" else "drawstring" if k in ("shorts","sweatpants") else "plain")
    elif k in ("skirt","split skirt"):skirt(a,160,121,.82,PINK if k=="skirt" else TEAL,.88,k=="split skirt")
    elif k in ("jumpsuit","overalls"):
        pants(a,160,181,.85,BLUE)
        top(a,160,111,.68,BLUE if k=="overalls" else TEAL,"none" if k=="overalls" else "long","round","pocket" if k=="overalls" else "buttons",.67)
    else:
        cfg={"shirt":(BLUE,"long","collar","buttons"),"sports coat":(BROWN,"long","collar","jacket"),"turtleneck":(PURPLE,"long","turtle","knit"),"blouse":(PINK,"long","collar","buttons"),"pullover sweater":(TEAL,"long","round","knit"),"T-shirt":(ORANGE,"short","round","plain"),"sweatshirt":(GRAY,"long","round","sweat"),"knit shirt":(LEAF,"short","collar","knit"),"vest":(BROWN,"none","v","buttons"),"sports shirt":(RED,"short","collar","pocket"),"cardigan sweater":(GOLD,"long","v","cardigan")}
        c,sl,n,st=cfg[k];top(a,160,158,1.13,c,sl,n,st)
def clothing2(a,k):
    a.panel()
    if k in ("hat","cap","ski cap","ski mask","straw hat","baseball cap"):
        cap(a,160,154,1.27,GOLD if k=="straw hat" else BROWN if k=="hat" else RED if k=="baseball cap" else PURPLE if k=="ski cap" else DARK if k=="ski mask" else BLUE,{"hat":"hat","cap":"cap","ski cap":"ski","ski mask":"mask","straw hat":"straw","baseball cap":"cap"}[k])
    elif k in ("overcoat","leather jacket","jacket","parka","down vest","down jacket","raincoat","trench coat","windbreaker","cover-up"):
        c,sl,n,st,l={"overcoat":(GRAY,"long","collar","jacket",1.45),"leather jacket":(BROWN,"long","collar","jacket",.9),"jacket":(BLUE,"long","collar","jacket",.95),"parka":(GREEN,"long","round","puffer",1.3),"down vest":(RED,"none","round","puffer",.95),"down jacket":(PURPLE,"long","round","puffer",1),"raincoat":(GOLD,"long","round","buttons",1.36),"trench coat":(WOOD,"long","collar","robe",1.45),"windbreaker":(TEAL,"long","round","buttons",.85),"cover-up":(PINK,"short","v","robe",1.05)}[k]
        top(a,160,145,1.05,c,sl,n,st,l)
        if k in ("parka","raincoat"):arc(a,160,77,30,31,180,360,c,11)
        if k=="leather jacket":line(a,161,115,194,197,GRAY,3)
    elif k=="wool":
        for x,y,c in [(104,142,CREAM),(208,174,GRAY)]:
            circle(a,x,y,61,c,BROWN)
            for j in range(5):arc(a,x,y,55-j*8,56,0,360,shade(c,.7),2)
            line(a,x+33,y+48,x+65,y+73,c,5)
    elif k in ("gloves","mittens"):
        glove(a,97,159,.92,TEAL,k=="mittens");glove(a,218,159,.88,PURPLE,k=="mittens")
    elif k=="tights":pants(a,160,143,1.08,PURPLE,1.12,.55)
    elif k=="earmuffs":
        arc(a,160,158,83,91,180,360,GRAY,12)
        for d in [-1,1]:ellipse(a,160+d*83,163,31,47,PINK,INK)
    elif k=="umbrella":
        poly(a,[(44,137),(64,91),(110,57),(160,48),(211,57),(255,91),(276,137),(233,128),(191,137),(160,128),(126,137),(84,128)],BLUE,INK)
        for d in [-1,1]:line(a,160,48,160+d*72,132,WHITE,2)
        line(a,160,132,160,234,GRAY,6);arc(a,180,235,20,21,0,180,GRAY,6)
    elif k=="poncho":
        poly(a,[(137,65),(183,65),(276,213),(160,252),(44,213)],ORANGE,INK);arc(a,160,66,22,19,0,180,BROWN,2)
    elif k=="rain boots":shoe(a,112,174,.91,GOLD,"rain");shoe(a,218,196,.78,TEAL,"rain")
    elif k=="sunglasses":glasses(a)
    elif k=="swimming trunks":pants(a,160,153,1.05,TEAL,.53,1,"drawstring")
    elif k=="swimsuit/bathing suit":
        poly(a,[(118,64),(139,64),(143,108),(177,108),(181,64),(202,64),(205,124),(185,162),(205,206),(178,234),(160,203),(142,234),(115,206),(135,162),(115,124)],RED,INK)
    else:raise ValueError(k)
def underpants(a,x,y,s,c,kind):
    h=39 if kind in ("brief","bikini","jock") else 69
    poly(a,[(x-57*s,y-37*s),(x+57*s,y-37*s),(x+49*s,y+9*s),(x+25*s,y+h*s),(x,y+20*s),(x-25*s,y+h*s),(x-49*s,y+9*s)],c,INK)
    rect(a,x-57*s,y-37*s,114*s,13*s,shade(c,.76),INK)
    if kind=="jock":
        poly(a,[(x-20*s,y-17*s),(x+20*s,y-17*s),(x+15*s,y+32*s),(x-15*s,y+32*s)],WHITE,GRAY)
    elif kind=="boxer":line(a,x,y-17*s,x,y+17*s,shade(c,.65),2)
def clothing3(a,k):
    a.panel()
    if k in ("leotard","tank top","undershirt","camisole"):
        if k=="leotard":
            poly(a,[(112,61),(135,61),(140,105),(180,105),(185,61),(208,61),(207,124),(181,171),(197,218),(173,249),(160,220),(147,249),(123,218),(139,171),(113,124)],PURPLE,INK)
        else:top(a,160,158,1.13,TEAL if k=="tank top" else WHITE if k=="undershirt" else PINK,"none" if k!="undershirt" else "short","round","plain")
    elif k in ("bike shorts","boxer shorts","briefs","women's briefs","athletic supporter/jockstrap","(bikini) panties","girdle"):
        if k=="bike shorts":pants(a,160,146,1.1,DARK,.6,.7)
        elif k=="women's briefs":underpants(a,160,165,1.4,CREAM,"brief");rect(a,80,77,160,39,CREAM,BROWN,3);line(a,84,115,236,115,BROWN,2)
        elif k=="girdle":underpants(a,160,173,1.36,CREAM,"boxer");rect(a,94,82,132,41,CREAM,BROWN)
        else:underpants(a,160,153,1.4,BLUE if k=="boxer shorts" else PINK if k=="women's briefs" else WHITE if k=="briefs" else PINK if k=="(bikini) panties" else GRAY,"boxer" if k=="boxer shorts" else "jock" if "jockstrap" in k else "bikini" if "panties" in k else "brief")
    elif k in ("pajamas","long underwear","blanket sleeper"):
        c=PURPLE if k=="pajamas" else PALE if k=="long underwear" else BLUE
        top(a,108,127,.76,c,"long","collar" if k=="pajamas" else "round","buttons" if k=="pajamas" else "plain")
        pants(a,227,164,.67,c)
        if k=="blanket sleeper":
            for xx in [202,249]:ellipse(a,xx,223,20,14,c,INK)
    elif k in ("nightgown","nightshirt","full slip"):
        dress(a,160,132,1.0,PINK if k=="nightgown" else LIGHT if k=="nightshirt" else CREAM,"nightgown" if k=="nightgown" else "nightshirt" if k=="nightshirt" else "dress",1 if k!="nightshirt" else .67)
    elif k=="half slip":skirt(a,160,118,.91,CREAM,.85)
    elif k=="bathrobe":top(a,160,141,1.04,TEAL,"long","collar","robe",1.4)
    elif k=="slippers":shoe(a,105,134,.82,PINK,"loafer");shoe(a,207,216,.82,PINK,"loafer")
    elif k in ("socks","knee-highs","kneesocks","stockings"):
        l={"socks":.65,"knee-highs":1.15,"kneesocks":1.12,"stockings":1.55}[k];c=TEAL if k=="socks" else CREAM if k in ("knee-highs","stockings") else BLUE
        sock(a,90,192,.85,c,l);sock(a,199,207,.79,c,l)
    elif k=="pantyhose":pants(a,160,130,1.02,WOOD,1.28,.48)
    elif k=="bra":
        for d in [-1,1]:
            ellipse(a,160+d*49,169,48,44,PINK,INK)
            line(a,160+d*69,135,160+d*69,72,PINK,11)
        line(a,68,193,252,193,PINK,15)
    elif k=="garter belt":
        poly(a,[(80,86),(240,86),(226,151),(94,151)],PINK,INK)
        for xx in [99,137,183,221]:line(a,xx,150,xx,224,PINK,7);rect(a,xx-5,222,10,15,GRAY)
    else:raise ValueError(k)
def clothing(a,k):
    clothing1(a,k)
