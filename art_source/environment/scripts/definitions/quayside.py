"""Fittings from the Greybay shipwright's yard, drawn at their installed sizes."""
import math
from architecture_mesh import Assembly

ASSETS = {
    "ENV_Lamp_Tideway_01": "props/lighting",
    "ENV_Sign_Sailmakers_01": "props/decorations",
    "ENV_Anvil_Shipwright_01": "props/tools",
    "ENV_Dock_OuterLanding_01": "harbor/docks",
    "ENV_Salvage_Hawser_01": "harbor/fishing_equipment",
    "ENV_Salvage_Sheave_01": "harbor/harbor_props",
    "ENV_Salvage_Shackle_01": "harbor/harbor_props",
}
OAK, DARK, TEAL = "MAT_Wood_Oak","MAT_Wood_Shadow","MAT_Wood_Teal"
IRON, BRASS = "MAT_Metal_Iron","MAT_Metal_Brass"
IVORY, STONE = "MAT_Plaster_Ivory","MAT_Stone_Coastal"
CLOTH, RUST = "MAT_Flower_Linen","MAT_Flower_Coral"
GLASS = "MAT_Glass_Honey"


def turned(m, x, y, rows, paint, sides=10):
    m.rings([[(x+r*math.cos(i*math.tau/sides),y+r*math.sin(i*math.tau/sides),z)
              for i in range(sides)] for z,r in rows],paint)


def tube(m, pts, r, paint):
    for a,b in zip(pts,pts[1:]):
        m.rod(a,b,r,paint,6)


def lantern():
    m=Assembly("TidewayFrame")
    turned(m,0,0,[(0,.236),(.06,.244),(.33,.185),(.39,.145)],STONE,8)
    turned(m,0,0,[(.35,.135),(.42,.136),(.47,.107),(1.36,.086),(2.80,.070),(2.98,.064)],TEAL,8)
    for a,z in [( .123,.45),(.097,1.28),(.093,1.41),(.079,2.65)]:
        turned(m,0,0,[(z,a),(z+.042,a+.002)],BRASS)
    turned(m,0,0,[(2.88,.102),(2.99,.10),(3.09,.048),(3.20,.017)],BRASS)
    tube(m,[(-.08,0,2.82),(.13,0,2.83),(.34,0,2.99),(.57,0,3.03),
            (.76,0,2.97),(.83,0,2.84),(.82,0,2.75)],.034,IRON)
    tube(m,[(.03,0,2.54),(.15,0,2.64),(.34,0,2.75),(.43,0,2.88),(.45,0,3.00)],.022,BRASS)
    # The split mantle widens through its shoulder to a flared spun-copper cap.
    x=.82
    turned(m,x,0,[(2.14,.044),(2.20,.105),(2.24,.146),(2.28,.155)],TEAL,8)
    turned(m,x,0,[(2.24,.149),(2.267,.157)],BRASS,8)
    turned(m,x,0,[(2.57,.219),(2.60,.225),(2.62,.216),(2.67,.145),(2.71,.105),(2.74,.055)],TEAL,8)
    turned(m,x,0,[(2.57,.220),(2.587,.228)],BRASS,8)
    for i in range(8):
        c,s=math.cos(i*math.pi/4),math.sin(i*math.pi/4)
        tube(m,[(x+.148*c,.148*s,2.265),(x+.19*c,.19*s,2.487),
                (x+.18*c,.18*s,2.58)],.012,IRON)
    m.finish()
    glass=Assembly("TidewayMantle")
    turned(glass,0,0,[(-.165,.142),(.056,.182),(.147,.171)],GLASS,8)
    glass.finish().location=(x,0,2.43)


def sign():
    m=Assembly("SmithsBurgee")
    turned(m,0,0,[(0,.235),(.08,.226),(.35,.147)],STONE)
    m.rod((0,0,.26),(.03,0,2.91),.103,TEAL,8,.068)
    turned(m,.03,0,[(2.80,.095),(2.88,.102),(3.05,.018)],BRASS)
    m.rod((-.10,0,2.60),(.96,0,2.60),.051,OAK,8,.038)
    for i in range(5):
        x1=.14+i*.143
        x2=x1+.143
        def pt(x,z):
            return (x,.11*math.sin(x*6)+.038*(2.54-z),z)
        def bottom(x):
            return 1.62+.26*(abs(x-.497)/.358)
        m.prism([pt(x1,2.55),pt(x2,2.55),pt(x2,bottom(x2)),pt(x1,bottom(x1))],
                (0,.024,0),RUST if i%4 else CLOTH)
    # Sailcloth yard mark, a copper fish with a split tail.
    shape=[(.27,2.13),(.38,2.10),(.50,2.04),(.70,2.15),(.55,2.24),(.42,2.19),(.28,2.25)]
    m.prism([(x,.11*math.sin(x*6)-.049,z) for x,z in shape],(0,-.028,0),BRASS)
    m.finish()


def anvil():
    m=Assembly("RivetersStake")
    turned(m,0,0,[(0,.435),(.075,.44),(.14,.40),(.56,.36),(.62,.37)],OAK,9)
    for z,r in [(.10,.426),(.50,.378)]:
        turned(m,0,0,[(z,r),(z+.053,r-.003)],IRON,9)
    def rim(z,hw,hd):
        return [(-hw,-hd,z),(hw,-hd,z),(hw,hd,z),(-hw,hd,z)]
    m.rings([rim(.62,.32,.19),rim(.69,.29,.18),rim(.75,.17,.104),
             rim(.85,.183,.11),rim(.91,.32,.152),rim(.999,.33,.155)],IRON)
    m.rod((-.29,0,.93),(-.71,0,.953),.114,IRON,8,.019)
    m.box((.358,0,.945),(.22,.23,.093),IRON)
    for x in [-.241,.239]:
        m.box((x,-.21,.632),(.085,.20,.045),BRASS)
    m.rod((.08,-.25,.34),(.41,-.15,.72),.025,OAK)
    m.box((.40,-.15,.72),(.21,.095,.10),IRON)
    m.finish()


def jetty():
    m=Assembly("BreakwaterLanding")
    # Panels run fore and aft over transverse bearers. Each butt joint sits on a bearer.
    for row in range(11):
        x=-1.646+row*.329
        edges=([-5.57,-3.72,-.02,3.68,5.57] if row%2 else [-5.57,-1.87,1.83,5.57])
        for a,b in zip(edges,edges[1:]):
            m.box((x,(a+b)/2,-.106),(.319,b-a-.012,.212),OAK,.014)
        for y in [-5.38,-1.86,1.81,5.37]:
            turned(m,x-.08,y,[(.002,.016),(.009,.015)],IRON,6)
    for side in [-1,1]:
        m.box((side*1.81,0,-.148),(.125,11.16,.304),TEAL,.021)
        m.box((side*1.81,0,-.079),(.133,11.17,.039),IVORY,.007)
    for i in range(7):
        y=-5.5+i*1.83
        m.box((0,y,-.308),(3.73,.20,.25),DARK)
    for side in [-1,1]:
        for j in range(5):
            x,y=side*1.71,-4.96+j*2.48
            turned(m,x,y,[(-3.31,.145),(-1.51,.171),(-.46,.184)],DARK)
            top=.31 if j in [0,2,4] else .11
            turned(m,x,y,[(-.46,.184),(top,.172),(top+.045,.142)],OAK)
            turned(m,x,y,[(top-.07,.18),(top-.022,.18)],IRON)
            if j<4:
                m.beam((x,y,-1.48),(x,y+2.40,-.32),.12,DARK)
    # Low mooring cleats leave both edges open to a boat.
    for x,y in [(-1.44,-4.85),(1.45,2.48)]:
        m.box((x,y,.045),(.23,.43,.09),IRON)
        for d in [-1,1]:
            m.rod((x,y+.09*d,.095),(x,y+d*.17,.227),.052,IRON)
        m.rod((x,y-.30,.235),(x,y+.30,.235),.043,BRASS,8)
    for side in [-1,1]:
        x=1.915
        y=-2.74+side*.24
        tube(m,[(1.59,y,.105),(1.65,y,.46),(1.79,y,.54),
                (x,y,.46),(x,y,-1.51)],.041,BRASS)
    for k in range(6):
        m.rod((1.915,-2.98,.27-k*.30),(1.915,-2.50,.27-k*.30),.032,IRON)
    m.finish()


def salvage(asset):
    tray=Assembly("Dunnage")
    for i in range(4):
        tray.box((0,-.287+i*.19,.105),(1.06,.179,.122),TEAL)
    for side in [-1,1]:
        tray.box((side*.37,0,.055),(.11,.77,.11),DARK)
        tray.box((0,side*.373,.203),(1.06,.055,.154),OAK)
    tray.finish()
    m=Assembly("Supply")
    if "Hawser" in asset:
        points=[]
        for j in range(104):
            a=j*.24
            r=.23+.032*math.sin(j*.074)
            points.append((math.cos(a)*r*1.23,math.sin(a)*r,.195+j*.0014))
        points.extend([(.32,-.13,.24),(.42,-.29,.18)])
        tube(m,points,.032,OAK)
        for j in range(3):
            m.rod((-.205,-.096,.186+j*.06),(-.25,-.14,.231+j*.06),.033,DARK)
    elif "Sheave" in asset:
        for x in [-.15,.15]:
            m.rod((x-.031,0,.382),(x+.031,0,.382),.218,OAK,14)
        m.rod((-.108,0,.382),(.105,0,.382),.177,BRASS,12)
        m.rod((-.21,0,.382),(.21,0,.382),.051,IRON,8)
        m.rod((-.15,0,.535),(0,0,.701),.042,IRON)
        m.rod((.15,0,.535),(0,0,.701),.042,IRON)
    else:
        for offset in [-.20,.20]:
            pts=[(offset-.14,-.16,.255)]
            pts.extend([(offset+.14*math.cos(math.pi-i*math.pi/12),
                         .055+.17*math.sin(math.pi-i*math.pi/12),.255) for i in range(13)])
            pts.append((offset+.14,-.16,.255))
            tube(m,pts,.043,IRON)
            m.rod((offset-.20,-.16,.255),(offset+.20,-.16,.255),.037,BRASS)
    m.finish()


def build(asset):
    if "Salvage" in asset:
        salvage(asset)
        return
    {"ENV_Lamp_Tideway_01":lantern,"ENV_Sign_Sailmakers_01":sign,
     "ENV_Anvil_Shipwright_01":anvil,"ENV_Dock_OuterLanding_01":jetty}[asset]()
