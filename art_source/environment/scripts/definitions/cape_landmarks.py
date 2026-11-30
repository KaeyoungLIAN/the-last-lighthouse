"""The beacon station, old coast signals and celestial instruments."""
from coastal_forms import *

ASSETS={
    "ENV_Beacon_CapeLight_01":"architecture/public_buildings",
    "ENV_Gallery_Meridian_01":"architecture/public_buildings",
    "ENV_Altar_CrestDial_01":"props/decorations",
    "ENV_Mill_Windward_01":"architecture/public_buildings",
    "ENV_Signal_CapeBell_01":"architecture/small_structures",
    "ENV_Observatory_Armillary_01":"architecture/public_buildings",
    "ENV_Survey_MoorBeacon_01":"architecture/small_structures",
}
def crown(f,x,y,z,r,h):
    f.turn(x,y,[(z,r),(z+.11*h,r*1.04),(z+.38*h,r*.72),(z+.69*h,r*.43),(z+h,r*.10)],TEAL,12)
    for j in range(12):
        a=TAU*j/12
        pts=[(x+r*s*math.cos(a),y+r*s*math.sin(a),z+e*h) for e,s in [(.11,1.04),(.38,.72),(.69,.43),(1,.1)]]
        for a,b in zip(pts,pts[1:]): f.rod(a,b,.027,GOLD)

def beacon(f):
    f.turn(0,0,[(-.40,3.07),(.31,3.14),(.43,2.98),(.94,2.96),(1.12,2.83)],STONE,16)
    f.turn(0,0,[(.93,2.84),(3.33,2.61),(6.1,2.34),(9.6,2.06),(12.62,1.93)],WHITE,16)
    # Brushy patches of biscuit-colored ashlar left showing through the limewash.
    taper=[(.93,2.84),(3.33,2.61),(6.10,2.34),(9.60,2.06),(12.62,1.93)]
    def radius(z):
        for (low,r),(high,s) in zip(taper,taper[1:]):
            if z<=high:return r+(s-r)*(z-low)/(high-low)
        return taper[-1][1]
    for j in range(16):
        a=j*TAU/16
        e0=Vector((math.cos(a),math.sin(a),0))
        e1=Vector((math.cos(a+TAU/16),math.sin(a+TAU/16),0))
        for row in range(4):
            z=1.36+row*.26+(.07 if j%2 else 0)
            t=.08+.12*((j+row)%3)
            if (j*5+row)%4==1:continue
            def p(u,h):
                v=e0.lerp(e1,u)*(radius(h)+.017)
                return (v.x,v.y,h)
            f.slab([p(t,z),p(t+.37,z+.014),p(t+.39,z+.15),p(t+.019,z+.17)],(*(-.024*e0.lerp(e1,.5))[:2],0),WALL if row>1 else SAND)
    for z,h,r,paint in [(1.1,.19,2.88,SAND),(5.53,.31,2.46,TEAL),(5.84,.56,2.41,MINT),(6.40,.16,2.37,TEAL),
                         (10.46,.17,2.09,SAND),(12.11,.35,2.04,TEAL),(12.45,.32,2.29,STONE)]:
        f.turn(0,0,[(z,r),(z+h,r-.015)],paint,16)
    for j in range(8):
        a=j*TAU/8
        def p(r,z):return (math.cos(a)*r,math.sin(a)*r,z)
        f.rod(p(1.88,11.88),p(2.69,12.81),.17,STONE,.22,5)
    f.turn(0,0,[(12.74,2.67),(12.83,2.81),(13.02,2.81)],STONE,24)
    for j in range(24):
        a=j*TAU/24
        x,y=2.64*math.cos(a),2.64*math.sin(a)
        f.rod((x,y,13.00),(x,y,13.89),.035,TEAL)
    for z,rad in [(13.38,.031),(13.89,.049)]:
        f.hoop((0,0,z),2.64,2.64,rad,GOLD,n=24)
    f.turn(0,0,[(13.02,1.65),(13.37,1.62),(13.45,1.70)],TEAL)
    for j in range(10):
        a=j*TAU/10
        x,y=1.52*math.cos(a),1.52*math.sin(a)
        f.rod((x,y,13.36),(x,y,15.35),.055,GOLD)
    f.turn(0,0,[(15.26,1.70),(15.39,1.93)],TEAL)
    crown(f,0,0,15.39,1.98,1.42)
    f.rod((0,0,16.67),(0,0,17.63),.062,GOLD,.023)
    f.slab([(-.6,0,17.19),(.47,0,17.38),(-.13,0,17.53)],(0,.056,0),GOLD)
    for j in range(7):
        a=-math.pi*.5+j*.84
        z=2.17+j*1.28
        r=2.96-.08*z
        def panel(depth,w,h,paint):
            k=r+depth
            f.box((k*math.cos(a),k*math.sin(a),z),(w,.15,h),paint,a+math.pi/2)
        panel(0,.62,1.13,TEAL)
        panel(.09,.40,.89,GLASS)
        panel(.14,.42,.069,GOLD)
        k=r+.12
        f.box((k*math.cos(a),k*math.sin(a),z-.59),(.74,.35,.12),STONE,a+math.pi/2)
    f.box((0,-2.74,1.29),(1.34,.31,2.58),SAND)
    f.box((0,-2.93,1.19),(.99,.13,2.30),TEAL)
    f.box((0,-3.05,.10),(1.58,.66,.20),STONE)
    optic=Form()
    profile=[(13.51,.33),(13.63,.60)]
    for i in range(9):
        z=13.64+i*.14
        r=.60+.24*math.sin(i*math.pi/8)
        profile.extend([(z,r*.91),(z+.044,r),(z+.115,r*.95)])
    profile.append((14.96,.28))
    optic.turn(0,0,profile,GLASS,24)
    optic.finish("FresnelLens")

def gallery(f):
    for j in range(12):
        a=j*TAU/12
        def pt(rad,z):return (rad*math.cos(a),rad*math.sin(a),z)
        f.rod(pt(15.35,.16),pt(15.35,7.09),.22,TEAL,.18,8)
        f.rod(pt(15.35,7.09),pt(13.80,9.12),.17,SAND)
        f.rod(pt(13.80,9.12),pt(10.06,10.48),.14,GOLD)
    f.hoop((0,0,10.43),10.08,10.08,.13,TEAL,n=36)
    for r in [1.03,2.15,2.34]:
        f.hoop((0,14.56,4.51),r,r,.082,GOLD,'xz',36)
    for i in range(16):
        a=TAU*i/16
        f.rod((.98*math.cos(a),14.54,4.51+.98*math.sin(a)),(2.31*math.cos(a),14.54,4.51+2.31*math.sin(a)),.035,TEAL)
        f.slab([(0,14.60,4.51),(1.97*math.cos(a),14.60,4.51+1.97*math.sin(a)),
                (1.97*math.cos(a+.33),14.60,4.51+1.97*math.sin(a+.33))],(0,.05,0),MINT if i%2 else SLATE)

def crest_dial(f):
    regions=["snow","tide","volcano","desert","lake","forest"]
    for i,name in enumerate(regions):
        x=(i-2.5)*.63
        y=-1.17-.29*math.cos(x)
        f.turn(x,y,[(0,.27),(.17,.33),(.29,.21),(.97,.16),(1.19,.28),(1.31,.28)],TEAL,8)
        jewel=Form()
        jewel.turn(x,y,[(1.32,.19),(1.43,.22),(1.57,.09)],GLASS,6,1,i*.23)
        jewel.finish("Crest_"+name)
        filament=Form()
        filament.rod((x,y,1.56),(x*.57,y*.48,2.13),.024,GOLD)
        filament.rod((x*.57,y*.48,2.13),(0,0,2.64),.023,GOLD)
        filament.finish("Filament_"+name)
    for name,paint in [("LitGlass",GLASS),("DormantGlass",WATER)]:
        lens=Form()
        lens.turn(0,0,[(2.19,.19),(2.43,.46),(2.74,.50),(3.09,.19)],paint,12)
        lens.finish(name)
    f.hoop((0,0,2.64),.59,.59,.037,GOLD,'xz')

def windmill(f):
    f.turn(0,0,[(0,2.41),(.41,2.49),(.54,2.37),(4.85,1.83)],WALL,12)
    f.turn(0,0,[(4.84,1.95),(5.24,2.03),(6.34,2.02)],TEAL,12)
    crown(f,0,0,6.34,2.18,1.43)
    f.turn(0,0,[(.40,2.49),(.60,2.44)],STONE,12)
    f.turn(0,0,[(4.76,2.11),(4.88,2.21),(4.95,2.16)],OAK,12)
    for j in range(12):
        a=(j+.5)*TAU/12
        x,y=1.95*math.cos(a),1.95*math.sin(a)
        f.box((x,y,5.76),(.072,.089,1.06),MINT,a+math.pi/2)
        if j%3==2:
            f.box((x*1.014,y*1.014,5.81),(.59,.082,.58),OAK,a+math.pi/2)
            f.box((x*1.04,y*1.04,5.81),(.46,.042,.42),GLASS,a+math.pi/2)
    for x in [-1.06,1.06]:
        f.box((x,-1.91,2.51),(.66,.16,.91),OAK)
        f.box((x,-2.00,2.51),(.48,.09,.70),GLASS)
    f.box((0,-2.35,1.13),(1.04,.18,2.25),WOOD)
    wheel=Form()
    center=(0,-2.49,5.64)
    wheel.rod((0,-2.11,5.64),center,.23,OAK)
    for i in range(4):
        a=TAU*i/4+.30
        def pp(r,s=0):return(r*math.cos(a)-s*math.sin(a),center[1],center[2]+r*math.sin(a)+s*math.cos(a))
        wheel.rod(pp(.16),pp(4.07),.077,OAK,.052)
        wheel.slab([pp(1.04,.09),pp(4.01,.065),pp(4.01,.81),pp(1.24,.56)],(0,.061,0),CLOTH)
        for s in [1.34,1.94,2.54,3.14,3.74]:
            wheel.rod(pp(s),pp(s,.52+s*.071),.027,OAK)
    wheel.finish("SailWheel",center)

def signal(f):
    for x in [-1.72,1.72]:
        f.turn(x,0,[(0,.53),(.40,.56),(.51,.39)],STONE,8)
        f.rod((x,0,.38),(x*.86,0,4.89),.21,OAK,.16,n=6)
        f.rod((x,0,3.13),(x*.36,0,4.65),.115,WOOD)
    f.box((0,0,4.77),(3.94,.37,.37),TEAL)
    f.rod((0,0,4.76),(0,0,3.94),.095,IRON)
    f.turn(0,0,[(2.68,.73),(2.78,.75),(2.90,.62),(3.31,.45),(3.74,.38),(3.87,.18)],GOLD,18)
    f.rod((0,0,3.15),(0,0,2.50),.068,IRON)
    f.turn(0,0,[(2.39,.075),(2.45,.17),(2.59,.12)],IRON)
    for x in [-1.97,1.97]:
        f.slab([(0,-.81,5.64),(x,-.81,4.89),(x,.81,4.89),(0,.81,5.64)],(0,0,-.13),SLATE)

def survey(f,large):
    r=2.74 if large else 1.49
    f.turn(0,0,[(0,r),(.28,r),(.32,r*.88),(.52,r*.85)],STONE,12)
    for i in range(3):
        a=i*TAU/3
        f.rod((r*.70*math.cos(a),r*.70*math.sin(a),.5),(0,0,3.06),.16,TEAL,.10)
    f.turn(0,0,[(2.80,.49),(3.0,.57),(3.19,.49)],GOLD)
    if large:
        for r in [1.76,1.98]:
            f.hoop((0,0,4.94),r,r,.074,GOLD,'xz',32)
        f.hoop((0,0,4.94),1.98,1.98,.086,TEAL,n=32)
        f.rod((-.88,-1.24,3.98),(.99,1.48,6.02),.17,TEAL,.30,n=12)
        f.rod((.90,1.38,5.96),(1.01,1.52,6.06),.33,GOLD,n=12)
    else:
        f.turn(0,0,[(3.05,.16),(4.61,.12),(4.82,.20),(5.11,.035)],GOLD,8)
        for z,w in [(3.44,1.85),(3.84,1.13)]:
            f.box((0,0,z),(w,.12,.17),TEAL)

def build(asset_id):
    i=list(ASSETS).index(asset_id)
    f=Form()
    if i<5: [beacon,gallery,crest_dial,windmill,signal][i](f)
    else: survey(f,i==5)
    f.finish("Structure" if i in [0,2,3] else asset_id)
