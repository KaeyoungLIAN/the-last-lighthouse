"""Public furniture and the fish auction canopy of Greybay's tidal quay."""
import math
import random
from architecture_mesh import Assembly
from definitions.quayside import turned, tube, OAK, DARK, TEAL, IRON, BRASS, IVORY, STONE, CLOTH, RUST

ASSETS = {
    "ENV_Well_PilotSpring_01": "architecture/small_structures",
    "ENV_Market_AuctionSail_01": "architecture/shops",
    "ENV_Rack_NetLoft_01": "harbor/fishing_equipment",
    "ENV_Bench_HarborSeat_01": "props/furniture",
    "ENV_Planter_SeaHolly_01": "props/decorations",
}
MINT = "MAT_Wood_Seafoam"
RED = "MAT_Roof_Terracotta"
LEAF = "MAT_Leaves_Laurel"
SAGE = "MAT_Leaves_Sage"


def basket(m,x,y,z,r):
    wall=[(z,r*.62),(z+.07,r*.73),(z+r*1.27,r),(z+r*1.36,r*1.01)]
    turned(m,x,y,wall,OAK,14)
    turned(m,x,y,[(wall[-1][0]+.001,r*.89),(wall[-1][0]+.007,r*.89)],DARK,14)
    for k in range(5):
        t=k/4
        radius=r*(.73+.28*t)
        pts=[(x+radius*math.cos(i*math.tau/14),y+radius*math.sin(i*math.tau/14),
              z+.08+(r*1.36-.08)*t) for i in range(15)]
        tube(m,pts,.012,OAK if k%2 else DARK)
    for i in range(9):
        a=i*math.tau/9
        m.rod((x+r*.69*math.cos(a),y+r*.69*math.sin(a),z+.04),
              (x+r*math.cos(a),y+r*math.sin(a),z+r*1.36),.013,OAK,4)


def fish(m,x,y,z,length,angle):
    c,s=math.cos(angle),math.sin(angle)
    def point(l,w,h):
        return (x+l*c-w*s,y+l*s+w*c,z+h)
    m.rings([[point(l*length,math.cos(i*math.tau/7)*w*length,
                    math.sin(i*math.tau/7)*h*length) for i in range(7)]
             for l,w,h in [(-.35,.018,.018),(-.17,.105,.14),(.10,.125,.17),(.36,.038,.055)]],SAGE)
    m.prism([point(-.34*length,0,0),point(-.51*length,0,.12*length),point(-.49*length,0,-.1*length)],
            (.009,-.009,.002),TEAL)


def auction():
    m=Assembly("FishAuction")
    # Four raked uprights carry a splayed sail, highest at the seaward corner.
    for x,y,z in [(-2.2,-1.15,2.85),(2.2,-1.15,2.66),(-2.2,1.15,3.18),(2.2,1.15,3.48)]:
        turned(m,x,y,[(0,.205),(.12,.207),(.31,.14)],STONE,8)
        m.rod((x,y,.2),(x*1.03,y*1.12,z+.22),.106,OAK,8,.063)
        for lo in [.38,.53]:
            m.rod((x,y,lo),(x,y,lo+.034),.112,TEAL,8)
        m.rod((x*1.03,y*1.12,z+.12),(x*1.03,y*1.12,z+.26),.081,BRASS,8,.036)
    def sail(x,y):
        u=(x+2.25)/4.5
        v=(y+1.24)/2.48
        peak=(2.85-.19*u)*(1-v)+(3.18+.3*u)*v
        return (x,y,peak-.22*math.sin(math.pi*u)-.24*math.sin(math.pi*v))
    for j in range(11):
        lo,hi=-2.25+4.5*j/11,-2.25+4.5*(j+1)/11
        mat=CLOTH if j%4 in [1,2] else (RUST if j%4==0 else RED)
        for k in range(5):
            a,b=-1.24+k*2.48/5,-1.24+(k+1)*2.48/5
            m.prism([sail(lo,a),sail(hi,a),sail(hi,b),sail(lo,b)],(0,0,-.017),mat)
        a,b=sail(lo,-1.24),sail(hi,-1.24)
        m.prism([a,b,(hi,-1.24,b[2]-.11),((hi+lo)/2,-1.24,(a[2]+b[2])/2-.17),
                 (lo,-1.24,a[2]-.11)],(0,-.018,0),mat)
    # Split counterboards display the catch on two trays.
    for x in [-1.58,-.14]:
        for y in [-.44,.25]:
            m.box((x,y,.43),(.12,.13,.86),TEAL)
    for i in range(4):
        m.box((-.85,-.44+i*.23,.88),(1.86,.217,.089),OAK)
    m.box((-.85,-.54,.97),(1.86,.067,.18),MINT)
    for k in range(7):
        fish(m,-1.52+k*.204,-.14+.03*(k%3),1.035,.57,1.34+.09*(k%3))
    for x,y,r in [(1.34,.58,.37),(.92,-.04,.26),(1.64,-.22,.275),(-1.48,.64,.23)]:
        basket(m,x,y,.01,r)
    # The scale hangs from an adjustable balance on the back rail.
    m.rod((-.6,.68,0),(-.6,.68,1.7),.067,TEAL)
    m.rod((-1.08,.68,1.56),(-.11,.68,1.69),.028,BRASS)
    for k,x in enumerate([-1.05,-.14]):
        z=1.22+k*.12
        for end in [-1,1]:
            m.rod((x,.68,1.56+k*.12),(x+end*.156,.68,z),.009,IRON,5)
        turned(m,x,.68,[(z-.085,.057),(z,.161),(z+.019,.169)],BRASS,10)
    m.finish()


def net_rack():
    m=Assembly("DryingSeine")
    for side in [-1.,1.]:
        x=side*1.54
        turned(m,x,0,[(0,.16),(.13,.16),(.21,.115)],STONE,8)
        m.rod((x,0,.12),(x*1.02,0,2.31),.087,OAK,8,.061)
        m.rod((x,0,1.96),(x,0,2.042),.092,TEAL)
        m.beam((x,.64,.06),(x,0,.94),.093,DARK)
    m.rod((-1.71,0,2.19),(1.71,0,2.19),.061,TEAL)
    def knot(col,row):
        u=(col+(.5 if row%2 else 0))/15
        v=row/9
        return ((u-.5)*2.92,.07*math.sin(u*math.pi*3+v*.7)-.12*math.sin(math.pi*v),
                2.14-(.93+.49*math.sin(math.pi*u))*v-.15*math.sin(math.pi*u))
    for j in range(9):
        for k in range(15):
            for step in ([0,1] if j%2 else [0,-1]):
                if 0<=k+step<15:
                    m.rod(knot(k,j),knot(k+step,j+1),.008,OAK,4)
    for k in range(0,15,2):
        x,y,z=knot(k,0)
        m.rod((x,y,z+.012),(x,0,2.17),.014,DARK,5)
        turned(m,x,y,[(z-.045,.041),(z+.015,.049),(z+.038,.033)],CLOTH,8)
    basket(m,-1.07,-.31,.005,.24)
    m.finish()


def bench():
    m=Assembly("HarborSeat")
    for x in [-.71,.71]:
        m.box((x,0,.053),(.27,.66,.106),STONE)
        for y in [-.205,.205]:
            m.beam((x,y,0.08),(x,y*.83,.40),.11,TEAL)
        m.box((x,0,.384),(.16,.53,.09),OAK)
        m.beam((x,.197,.36),(x,.295,.897),.095,TEAL)
    m.box((0,.035,.257),(1.54,.075,.085),TEAL)
    for j in range(4):
        m.box((0,-.191+j*.127,.446),(1.90,.119,.063),OAK,.018)
    for z,y in [(.648,.257),(.807,.282)]:
        m.box((0,y,z),(1.94,.072,.131),MINT)
        for x in [-.71,.71]:
            m.rod((x,y-.031,z),(x,y-.047,z),.020,BRASS)
    m.finish()


def sea_holly():
    m=Assembly("SeaHolly")
    turned(m,0,0,[(0,.225),(.068,.249),(.105,.27),(.43,.352),(.50,.32),(.54,.325)],RED,14)
    turned(m,0,0,[(.43,.349),(.473,.351)],IVORY,14)
    turned(m,0,0,[(.539,.305),(.544,.305)],DARK,14)
    rng=random.Random(311)
    for j in range(21):
        a=j*2.4
        c,s=math.cos(a),math.sin(a)
        r=rng.uniform(.19,.45)
        h=rng.uniform(.27,.59)
        m.prism([(c*.04,s*.04,.54),(c*r*.67-s*.042,s*r*.67+c*.042,.54+h*.7),
                 (c*r,s*r,.54+h),(c*r*.67+s*.042,s*r*.67-c*.042,.54+h*.7)],(0,0,-.013),
                SAGE if j%3 else LEAF)
        if j%2:
            x,y=c*r*.72,s*r*.72
            top=.55+h+.105
            m.rod((x*.4,y*.4,.56),(x,y,top),.011,LEAF,5,.008)
            mat=CLOTH if j%3==0 else RUST
            turned(m,x,y,[(top-.034,.012),(top-.007,.055),(top+.031,.041),(top+.047,.015)],mat,8)
    m.finish()


def well():
    m=Assembly("PilotsSpring")
    # A staggered, hollow lime-mortar curb. Glazed capstones drain into the well.
    for row in range(3):
        for i in range(11):
            lo,hi=(i+.5*(row%2)+.017)*math.tau/11,(i+1+.5*(row%2)-.017)*math.tau/11
            outer,inner=[(.73,.47),(.70,.48),(.76,.46)][row]
            ring=[(r*math.cos(a),r*math.sin(a),.01+row*.235)
                  for r,a in [(outer,lo),(outer,hi),(inner,hi),(inner,lo)]]
            m.prism(ring,(0,0,.233),STONE if row<2 else "MAT_Stone_Sandstone")
    turned(m,0,0,[(.20,.468),(.206,.468)],"MAT_Water_Lagoon",16)
    for x in [-.84,.84]:
        turned(m,x,0,[(0,.18),(.09,.18),(.18,.135)],STONE,8)
        m.box((x,0,1.29),(.126,.17,2.27),TEAL)
        m.box((x,0,.34),(.165,.197,.10),BRASS)
        m.beam((x,0,1.88),(x,.36,2.28),.069,OAK)
        m.beam((x,0,1.88),(x,-.36,2.28),.069,OAK)
    for side in [-1,1]:
        for col in range(7):
            x0=-1.22+2.44*col/7
            x1=x0+2.44/7-.004
            for j in range(3):
                y0,y1=j*.252,(j+1)*.252+.018
                def pt(x,y):
                    return (x,side*y,2.73-.57*y-.06*math.sin(y/.77*math.pi))
                m.prism([pt(x0,y0),pt(x1,y0),pt(x1,y1),pt(x0,y1)],(0,0,-.059),
                        "MAT_Roof_Slate" if (col*5+j)%5 else TEAL)
        m.box((0,side*.76,2.24),(2.5,.08,.09),IVORY)
        for end in [-1,1]:
            m.beam((end*1.22,0,2.71),(end*1.22,side*.78,2.235),.097,OAK)
    m.rod((-1.265,0,2.74),(1.265,0,2.74),.062,BRASS,8)
    m.rod((-.939,0,1.50),(1.01,0,1.50),.077,IRON,8)
    m.rod((-.35,0,1.50),(.35,0,1.50),.128,OAK,12)
    coil=[(-.23+i*.008,.129*math.cos(i*.52),1.5+.129*math.sin(i*.52)) for i in range(58)]
    tube(m,coil,.013,DARK)
    m.rod((.232,0,1.46),(.22,0,.38),.015,DARK,6)
    m.beam((1.0,0,1.50),(1.0,-.19,1.26),.053,BRASS)
    m.rod((1.0,-.19,1.26),(1.19,-.19,1.26),.040,OAK)
    turned(m,-.68,-.67,[(0,.12),(.08,.181),(.25,.214),(.38,.135),(.435,.093),(.469,.114)],RED,11)
    turned(m,-.68,-.67,[(.470,.09),(.472,.092)],DARK,11)
    m.finish()


def build(asset):
    {"ENV_Well_PilotSpring_01":well,"ENV_Market_AuctionSail_01":auction,"ENV_Rack_NetLoft_01":net_rack,
     "ENV_Bench_HarborSeat_01":bench,"ENV_Planter_SeaHolly_01":sea_holly}[asset]()
