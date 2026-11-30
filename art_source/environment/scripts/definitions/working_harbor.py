"""Working objects seen at the quay, salt flats, reading room and chart desk."""
from coastal_forms import *

ASSETS = {
    "ENV_Boat_Lugsail_01":"harbor/boats",
    "ENV_Boat_LakeTender_01":"harbor/boats",
    "ENV_Boat_StormWreck_01":"harbor/boats",
    "ENV_Crane_TideDavit_01":"harbor/harbor_props",
    "ENV_Saltbed_Sluice_01":"harbor/harbor_props",
    "ENV_Salt_Barrow_01":"harbor/harbor_props",
    "ENV_Net_Dip_01":"harbor/fishing_equipment",
    "ENV_Desk_Chartmakers_01":"props/furniture",
    "ENV_Desk_Ledger_01":"props/furniture",
}
REGIONS=["snow","tide","volcano","desert","lake","forest"]
ENAMELS=[WHITE,TEAL,RUST,SAND,SLATE,SAGE]

def boat(f,mode):
    # Swept clinker planks, each thick enough to reveal an inner edge.
    stations=[(-1.98,.025,.78),(-1.69,.32,.55),(-1.11,.57,.46),(-.32,.69,.43),
              (.5,.64,.43),(1.25,.48,.51),(1.76,.20,.64),(1.88,.065,.72)]
    for side in [-1,1]:
        for row in range(5):
            def point(i,t):
                y,w,z=stations[i]
                return (side*w*(.17+.83*t**.76),y*(.96+.04*t),-.17+(.17+z)*t)
            for i in range(len(stations)-1):
                if mode=="wreck" and side==1 and i in [2,3] and row>i-2: continue
                rim=[point(i,row/5),point(i+1,row/5),point(i+1,(row+1)/5),point(i,(row+1)/5)]
                paint=[DARK,WOOD,TEAL,MINT,OAK][row] if mode!="wreck" else [DARK,WOOD,OAK,DARK,WOOD][row]
                f.slab(rim,(-side*.034,0,0),paint)
                if row==4: f.rod(rim[2],rim[3],.041,OAK)
    for i in range(5):
        y=-1.12+i*.54
        w=.80+.32*math.cos(y)
        if mode!="wreck" or i%2==0:
            f.box((0,y,.20 if i%2==0 else .10),(w,.17,.074),OAK)
    if mode=="sail":
        f.rod((0,.33,.09),(0,.38,2.98),.064,WOOD,.033)
        for side in [-1,1]:
            f.rod((side*.55,.18,.48),(0,.38,2.88),.014,DARK)
        f.rod((0,-1.15,2.33),(0,.87,2.98),.038,OAK)
        for i in range(6):
            t=i/6
            u=(i+1)/6
            def edge(k,up):
                return (.17*math.sin(k*math.pi),(-1.15+2.02*k) if up else -1.05+1.54*k,
                        2.33+.65*k if up else .87+.16*k)
            f.slab([edge(t,0),edge(u,0),edge(u,1),edge(t,1)],(.016,0,.003),TILE if i not in [0,5] else CLOTH)
        f.rod((0,-1.85,.75),(0,-1.15,2.33),.013,DARK)
    if mode=="wreck":
        f.rod((0,.45,-.10),(.32,.72,1.58),.10,DARK,.06)
        for i in range(4):
            y=-1.5+i*.43
            f.rod((.04,y,-.16),(.45,y+.08,.48-(i%2)*.14),.045,OAK)

def davit(f):
    f.turn(0,0,[(0,.87),(.28,.90),(.44,.67),(.53,.69)],STONE,12)
    f.turn(0,0,[(.48,.30),(4.19,.22),(4.40,.28)],OAK,8)
    for z in [.68,1.52,3.83,4.1]:
        f.turn(0,0,[(z,.33 if z<2 else .26),(z+.12,.33 if z<2 else .26)],IRON,8)
    f.rod((0,0,1.35),(3.38,0,4.46),.17,WOOD,.11,n=4)
    f.rod((-.65,0,4.08),(3.5,0,4.52),.17,OAK,.13,n=4)
    f.rod((3.37,0,4.48),(3.37,0,1.42),.035,DARK)
    f.hoop((3.37,0,1.34),.115,.145,.033,GOLD,'xz')
    f.hoop((0,-.36,1.17),.47,.47,.054,IRON,'xz')
    for i in range(5):
        a=TAU*i/5
        f.rod((0,-.36,1.17),(.45*math.cos(a),-.36,1.17+.45*math.sin(a)),.043,OAK)

def saltbed(f):
    f.box((0,0,.11),(5.35,4.35,.22),WATER)
    for y in [-2.17,2.17]:
        f.box((0,y,.17),(5.57,.20,.36),STONE)
    for x in [-2.69,2.69]:
        f.box((x,0,.17),(.22,4.55,.36),SAND)
    for i in range(7):
        y=-1.81+i*.59
        for x in [-1.55,-.3,1.33]:
            f.box((x+.15*math.sin(i+x),y,.226),(.48+.25*math.cos(i+x),.033,.015),WHITE)
    for x in [1.65,2.29]:
        f.rod((x,2.23,0),(x,2.23,1.0),.061,OAK)
    f.box((1.97,2.23,.72),(.87,.17,.12),WOOD)

def saltbarrow(f):
    f.turn(0,0,[(0,.91),(.15,.98),(.32,.84)],WOOD,12,.86)
    for i in range(9):
        a=TAU*i/9
        r=.42 if i else 0
        h=.78 if i else 1.06
        f.turn(r*math.cos(a),r*math.sin(a),[(.24,.35),(.49,.33),(h,.06)],WHITE if i%3 else CLOTH,6)
    f.rod((.56,0,.27),(1.0,.27,1.33),.038,OAK)

def net(f):
    # Net's reach extends along +Y in Blender; the wrist is at the origin.
    f.rod((0,-.08,0),(0,.62,-.01),.025,OAK,.016)
    f.hoop((0,.71,-.015),.19,.17,.014,WOOD,n=20)
    rings=[]
    for step in range(5):
        t=step/4
        ring=[]
        for j in range(14):
            a=TAU*(j+(step%2)*.5)/14
            ring.append((.19*(1-.84*t)*math.cos(a),.71+.17*(1-.84*t)*math.sin(a),-.02-.29*t))
        rings.append(ring)
    for i in range(4):
        for j in range(14):
            for k in [j,(j+(1 if i%2 else -1))%14]:
                f.rod(rings[i][j],rings[i+1][k],.0038,CLOTH,n=4)
    for j in range(4):
        f.rod((0,-.05+j*.028,0),(0,-.029+j*.028,0),.031,TEAL)

def desk(f,chart):
    w=1.83 if chart else 2.42
    for x in [-w*.40,w*.40]:
        for y in [-.35,.35]:
            f.rod((x*1.1,y*1.2,0),(x,y,.97),.072,OAK,.062,n=4)
        f.box((x,0,.45),(.12,.84,.10),TEAL)
    f.box((0,0,.44),(w*.83,.13,.10),WOOD)
    f.box((0,0,.93),(w,.99,.15),OAK)
    for j in range(7):
        f.box((0,(j-3)*.145,1.019),(w+.06,.141,.042),WOOD)
    if not chart:
        for x in [-.31,.31]:
            f.box((x,0,1.068),(.65,.67,.050),RUST)
            f.box((x,.012,1.115),(.59,.62,.055),CLOTH)
            for j in range(7):
                f.box((x,(j-3)*.071,1.148),(.34+.095*math.sin(j),.009,.004),DARK)
        f.turn(.89,.29,[(1.04,.072),(1.15,.082),(1.19,.045)],TEAL)
        f.rod((.89,.29,1.16),(.99,.34,1.48),.011,GOLD)
        return
    f.box((0,0,1.058),(1.57,.84,.032),CLOTH)
    # Inked coast islands and compass rose, readable without baking a unique atlas.
    for i in range(6):
        ang=i*TAU/6+.27
        x=.53*math.cos(ang)
        y=.25*math.sin(ang)
        f.turn(x,y,[(1.076,.097),(1.081,.087)],MINT,7,.68,i)
        f.rod((0,0,1.080),(x,y,1.080),.006,GOLD,n=5)
        m=Form()
        m.turn(x,y,[(1.083,.045),(1.13,.053),(1.18,.016)],ENAMELS[i],6)
        m.finish("ChartToken_"+REGIONS[i])
        x=(i-2.5)*.28
        flag=Form()
        flag.slab([(x-.096,.42,1.72),(x+.096,.42,1.72),(x+.052,.40,1.51),(x-.065,.42,1.56)],(0,.016,0),ENAMELS[i])
        flag.finish("CatchPennant_"+REGIONS[i])
    for x in [-.84,.84]:
        f.rod((x,.42,1.01),(x,.42,1.81),.042,TEAL)
    f.rod((-.85,.42,1.74),(.85,.42,1.74),.023,GOLD)

def build(asset_id):
    f=Form()
    index=list(ASSETS).index(asset_id)
    if index<3: boat(f,["sail","row","wreck"][index])
    elif index==3: davit(f)
    elif index==4: saltbed(f)
    elif index==5: saltbarrow(f)
    elif index==6: net(f)
    else: desk(f,index==7)
    f.finish("Joinery" if index==7 else asset_id)
