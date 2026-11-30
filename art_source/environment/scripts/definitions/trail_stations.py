"""Expedition shelters and the mechanical fittings operated by the keeper."""
from coastal_forms import *

ASSETS={
    "ENV_Camp_SnowCamp_01":"architecture/small_structures",
    "ENV_Camp_TideCamp_01":"architecture/small_structures",
    "ENV_Camp_VolcanoCamp_01":"architecture/small_structures",
    "ENV_Camp_DesertCamp_01":"architecture/small_structures",
    "ENV_Camp_LakeCamp_01":"architecture/small_structures",
    "ENV_Camp_ForestCamp_01":"architecture/small_structures",
    "ENV_Barrel_OilCask_01":"props/containers",
    "ENV_Kiln_CoastKiln_01":"architecture/small_structures",
    "ENV_Pump_PumpWorks_01":"props/tools",
    "ENV_Mirror_Heliostat_01":"props/tools",
    "ENV_Lamp_BeaconBurner_01":"props/lighting",
    "ENV_Window_LanternWindow_01":"architecture/components",
    "ENV_Inlay_CompassInlay_01":"architecture/components",
    "ENV_Winch_WreckWinch_01":"harbor/harbor_props",
    "ENV_Valve_BypassBody_01":"props/tools",
    "ENV_Wheel_WinchWheel_01":"harbor/harbor_props",
    "ENV_Wheel_BypassWheel_01":"props/tools",
    "ENV_Hearth_CampHearth_01":"props/lighting",
    "ENV_Flame_HearthFlame_01":"props/lighting",
    "ENV_Lamp_PilotLantern_01":"props/lighting",
}

def cabin(f,kind):
    if kind in [0,5]:
        # Alpine A-frame or a raised bark-roofed forest shelter.
        z=.14 if kind==0 else .70
        w=2.36 if kind==0 else 1.94
        top=3.91 if kind==0 else 3.65
        for x in [-1.67,1.67]:
            for y in [-1.34,1.34]:
                f.turn(x,y,[(0,.24),(z+.12,.21)],STONE if kind==0 else OAK,7)
        f.box((0,0,z),(3.90,3.14,.21),WOOD)
        for side in [-1,1]:
            low=z+.18 if kind==0 else 1.78
            f.slab([(side*w,-1.78,low),(0,-1.78,top),(0,1.84,top),(side*w,1.84,low)],
                   (0,0,-.10),WHITE if kind==0 else LEAF)
            for y in [-1.78,0,1.84]:
                f.rod((side*w,y,low),(0,y,top),.094,DARK, .081)
                if kind==5:f.rod((side*w,y,0),(side*w,y,low),.10,WOOD)
        f.box((0,1.40,1.33),(2.57,.12,1.88),TEAL)
        if kind==0:
            f.slab([(-1.8,-1.60,z),(-.48,-1.60,z),(-.49,-1.60,2.40)],(0,.08,0),TEAL)
        else:
            for x in [-1.50,1.50]:
                f.rod((x,-1.83,.1),(x*.85,-1.34,z),.10,OAK)
    elif kind in [1,3]:
        # Reversible open fishing awning; inland tent anchored low against sand.
        desert=kind==3
        high=3.04 if desert else 2.85
        front=1.20 if desert else 2.08
        back=.69 if desert else 2.22
        for x in [-2.31,2.31]:
            for y,z in [(-1.75,front),(.20,high),(1.70,back)]:
                f.rod((x,y,0),(x,y,z+.13),.073,DARK)
            f.rod((x,.20,high),(x*1.35,.22,.03),.022,OAK)
        for i in range(8):
            a=-2.46+i*.615
            for y,z,yy,zz in [(-1.88,front,.20,high),(.20,high,1.81,back)]:
                f.slab([(a,y,z),(a+.615,y,z),(a+.615,yy,zz),(a,yy,zz)],(0,0,-.046),
                       (RUST if desert else TEAL) if i in [1,4,5] else CLOTH)
        if not desert:
            f.box((0,0,.45),(3.54,.66,.13),OAK)
            for x in [-1.31,1.31]:f.box((x,0,.21),(.18,.50,.42),WOOD)
    elif kind==2:
        for x in [-1.62,1.62]:
            f.turn(x,.20,[(0,.64),(1.15,.57),(2.43,.44)],IRON,6)
            f.rod((x,.20,2.22),(x*.60,.20,3.46),.39,SLATE,.34,n=6)
        f.slab([(-2.31,-1.63,2.86),(0,-1.63,3.65),(2.18,-1.63,3.01),
                (2.18,1.63,3.01),(0,1.63,3.65),(-2.31,1.63,2.86)],(0,0,-.18),RUST)
        f.box((0,1.31,1.23),(2.91,.32,2.47),STONE)
        f.turn(1.30,-1,[(0,.48),(.67,.52),(.84,.38)],TILE,10)
    else:
        for x in [-1.73,1.73]:
            for y in [-1.45,1.45]:
                f.rod((x,y,-.12),(x,y,2.88),.12,WOOD)
        for i in range(11): f.box(((i-5)*.37,0,.73),(.36,3.47,.17),OAK)
        f.box((0,1.50,1.74),(3.59,.14,1.92),MINT)
        for side in [-1,1]:
            f.slab([(side*2.16,-1.92,2.65),(0,-1.92,3.68),(0,1.86,3.68),(side*2.16,1.86,2.65)],(0,0,-.12),SLATE)
            f.rod((side*1.75,-1.44,1.51),(side*1.75,1.45,1.51),.06,TEAL)

def cask(f):
    f.turn(0,0,[(0,.36),(.064,.40),(.26,.46),(.67,.49),(1.03,.45),(1.19,.39)],WOOD,14)
    for z,r in [(.10,.42),(.41,.485),(.87,.478),(1.12,.424)]:
        f.turn(0,0,[(z,r),(z+.065,r)],IRON,14)
    f.turn(0,0,[(1.19,.38),(1.22,.375)],OAK,14)
    f.turn(.13,.09,[(1.22,.052),(1.25,.052)],DARK,7)

def fitting(f,i):
    if i==6:
        cask(f)
    elif i==7:
        f.turn(0,0,[(0,1.71),(.35,1.81),(1.62,1.73),(2.04,1.51),(2.75,.72),(3.43,.52)],TILE,14)
        for z,r in [(.14,1.84),(1.5,1.77),(2.10,1.51),(3.33,.58)]: f.turn(0,0,[(z,r),(z+.13,r)],RUST,14)
        f.box((0,-1.68,.83),(1.12,.19,1.29),DARK)
        for x in [-.65,.65]: f.box((x,-1.65,.74),(.20,.31,1.48),STONE)
    elif i in [8,13,14]:
        s=1.72 if i==8 else .83
        f.box((0,0,.12*s),(1.47*s,.97*s,.24*s),STONE)
        f.turn(0,0,[(.21*s,.43*s),(.88*s,.35*s),(1.23*s,.28*s)],TEAL,10)
        f.rod((0,-.36*s,.98*s),(0,.46*s,.98*s),.22*s,IRON,n=12)
        if i==8:
            f.rod((0,0,1.13*s),(.93,0,1.13*s),.15,OAK)
            f.rod((.93,0,1.13*s),(.93,0,1.44),.14,TEAL)
        elif i==13:
            for j in range(8):
                f.rod((0,-.27+j*.065,.82),(0,-.21+j*.065,.82),.24,OAK,n=12)
    elif i in [9,10]:
        f.turn(0,0,[(0,.93),(.17,1.04),(.30,.79),(.39,.57),(1.30,.34),(1.46,.49)],STONE,12)
        if i==9:
            f.hoop((0,0,2.05),1.09,1.09,.11,GOLD,'xz')
            rim=[(.93*math.cos(j*TAU/12),.07+.25*math.sin(j*TAU/12),2.04+.93*math.sin(j*TAU/12)) for j in range(12)]
            f.slab(rim,(0,.07,0),WATER)
        else:
            for j in range(4):
                a=TAU*j/4+.76
                f.rod((.52*math.cos(a),.52*math.sin(a),1.31),(.68*math.cos(a),.68*math.sin(a),3.03),.073,GOLD)
            for z,r in [(1.55,.66),(2.11,.72),(3.05,.74)]:f.turn(0,0,[(z,r),(z+.12,r)],TEAL)
    elif i==11:
        f.box((0,0,1.33),(1.52,.19,2.56),OAK)
        f.box((0,-.12,1.37),(1.25,.09,2.24),GLASS)
        for side in [-1,1]: f.rod((side*.61,-.19,.28),(-side*.61,-.19,2.49),.034,GOLD)
        f.box((0,-.06,.12),(1.87,.38,.21),STONE)
    elif i==12:
        for r in [6.83,7.04,12.64]:
            f.hoop((0,0,.034),r,r,.034,GOLD,n=64)
        for j in range(16):
            a=j*TAU/16
            def p(r,offset):return(r*math.cos(a)-offset*math.sin(a),r*math.sin(a)+offset*math.cos(a),.036)
            f.slab([p(.51,0),p(2.18,-.37),p(6.10 if j%2==0 else 4.50,0)],(0,0,.013),GOLD)
            f.slab([p(.51,0),p(2.18,.37),p(6.10 if j%2==0 else 4.50,0)],(0,0,.013),TEAL)
    elif i in [15,16]:
        r=.46 if i==15 else .40
        paint=WOOD if i==15 else TEAL
        f.hoop((0,0,0),r,r,.047,paint,'xz',20)
        for j in range(5):
            a=j*TAU/5
            f.rod((0,0,0),(r*math.cos(a),0,r*math.sin(a)),.036,GOLD)
        f.rod((0,-.075,0),(0,.09,0),.092,IRON)
    elif i==17:
        for j in range(10):
            a=j*TAU/10
            f.turn(.57*math.cos(a),.57*math.sin(a),[(0,.20),(.12,.23),(.25+.04*math.cos(2*a),.15)],STONE,6,1,a)
        for j in range(3):
            f.box((0,0,.13+j*.066),(.85,.15,.11),DARK,j*1.95)
    elif i==18:
        for j in range(5):
            a=j*TAU/5
            f.turn(.11*math.cos(a),.11*math.sin(a),[(0,.074),(.20,.13),(.57+.09*math.cos(a),.019)],GOLD if j%2 else RED,6)
    else:
        f.turn(0,0,[(0,.35),(.33,.38),(.46,.18),(2.20,.13),(2.31,.29),(2.43,.32)],TEAL,8)
        for j in range(6):
            a=j*TAU/6
            x,y=.25*math.cos(a),.25*math.sin(a)
            f.rod((x,y,2.40),(x,y,3.01),.028,GOLD)
        f.turn(0,0,[(3.0,.33),(3.11,.37),(3.39,.065)],TEAL,8)

def build(asset_id):
    i=list(ASSETS).index(asset_id)
    f=Form(seed=184+i,pigment=True)
    if i<6: cabin(f,i)
    else: fitting(f,i)
    f.finish(asset_id.split('_')[2])
