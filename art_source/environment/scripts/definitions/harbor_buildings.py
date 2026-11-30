"""Occupied spaces around the harbor. All dimensions are metres, street front at -Y."""
from coastal_forms import *

ASSETS = {
    "ENV_House_KilnCourt_01": "architecture/houses",
    "ENV_Warehouse_SailLoft_01": "architecture/warehouses",
    "ENV_House_Waykeeper_01": "architecture/houses",
    "ENV_Library_TideAlmanac_01": "architecture/public_buildings",
    "ENV_Smithy_ForgeShed_01": "architecture/shops",
    "ENV_Market_Fishmonger_01": "architecture/shops",
    "ENV_House_ChartPilot_01": "architecture/houses",
}

def gable(f,x,y,w,d,base,height,paint,roof):
    # Prism section along Y; ridge terminates at the street-facing gable.
    section=[(-w/2,base),(w/2,base),(0,base+height)]
    rim=[(x+a,y-d/2,z) for a,z in section]
    f.slab(rim,(0,d,0),paint)
    for side in [-1,1]:
        end=x+side*(w/2+.19)
        f.slab([(x,y-d/2-.27,base+height+.08),(end,y-d/2-.27,base-.09),
                (end,y+d/2+.27,base-.09),(x,y+d/2+.27,base+height+.08)],(0,0,-.13),roof)
        for j in range(5):
            t=(j+.4)/5
            px=x+(end-x)*t
            pz=base+height+.09-(height+.17)*t
            f.rod((px,y-d/2-.28,pz),(px,y+d/2+.28,pz),.028,roof,n=5)
        # Half-lapped slate courses turn around the gable. A handful of repaired
        # stones catch a different value across each plane.
        for row in range(5):
            for j in range(8):
                if (row*7+j*3+int(w*10))%6: continue
                t=.10+row*.18
                along=y-d/2-.18+(j+.51*(row%2))*(d+.18)/8
                width=(d+.20)/9
                def tile_point(frac,v):
                    return (x+(end-x)*frac,v,base+height+.114-(height+.17)*frac)
                f.slab([tile_point(t,along),tile_point(t,along+width),tile_point(t+.112,along+width),
                        tile_point(t+.122,along+.03)],(0,0,-.032),RUST if roof==TILE else roof)
        f.rod((end,y-d/2-.31,base-.13),(x,y-d/2-.31,base+height+.04),.091,OAK,n=4)

def window(f,x,y,z,w,h):
    f.box((x,y,z),(w+.21,.15,h+.24),OAK)
    f.box((x,y-.085,z),(w,.08,h),GLASS)
    for dx in [-.22,.22]:
        f.box((x+w*dx,y-.14,z),(.046,.06,h),TEAL)
    f.box((x,y-.14,z+.12*h),(w,.06,.05),TEAL)
    f.box((x,y-.09,z-h/2-.13),(w+.34,.37,.13),STONE)

def door(f,x,y,w,h):
    f.box((x,y,h/2),(w+.23,.21,h+.14),STONE)
    f.box((x,y-.1,h/2),(w,.16,h),TEAL)
    for i in range(5):
        f.box((x+w*((i+.5)/5-.5),y-.2,h*.49),(w*.19,.045,h*.94),MINT if i==3 else TEAL)
    f.box((x,y-.22,h*.72),(w*.56,.04,h*.24),GLASS)
    f.box((x+w*.28,y-.24,h*.46),(.06,.07,.12),GOLD)
    f.box((x,y-.22,.08),(w+.44,.62,.16),SAND)

def return_wall(f,x,y,z,w,h,side):
    """A framed sash on an east or west exterior, including a projecting sill."""
    f.box((x,y,z),(.16,w+.20,h+.23),TEAL)
    f.box((x+.10*side,y,z),(.08,w,h),GLASS)
    f.box((x+.15*side,y,z),(.06,.055,h),OAK)
    f.box((x+.16*side,y,z+.14*h),(.06,w,.05),OAK)
    f.box((x+.09*side,y,z-h/2-.10),(.36,w+.31,.12),STONE)

def kiln(f,x,y,scale=1):
    profile=[(0,1.04),(.21,1.12),(1.28,1.10),(1.92,.77),(2.1,.38),(2.86,.33),(2.9,.42),(3.04,.40)]
    f.turn(x,y,[(h*scale,r*scale) for h,r in profile],TILE,14)
    for z,r in [(.28,1.13),(1.27,1.12),(1.94,.77)]:
        f.turn(x,y,[(z*scale,r*scale),((z+.10)*scale,r*scale)],RUST,14)
    f.box((x,y-1.04*scale,.65*scale),(.86*scale,.15*scale,.75*scale),DARK)

def potter(f):
    f.turn(-.64,.36,[(0,1.94),(.39,1.99),(.40,1.91),(3.35,1.74)],WALL,12)
    f.turn(-.64,.36,[(3.28,1.99),(3.43,2.12),(4.68,.88),(4.83,.76)],TILE,12)
    f.turn(-.64,.36,[(4.74,.69),(5.44,.64),(5.48,.80),(5.66,.17)],TEAL,10)
    f.box((1.55,.43,1.17),(1.72,3.42,2.34),WHITE)
    gable(f,1.55,.43,1.72,3.42,2.34,.69,WALL,SLATE)
    kiln(f,1.58,-1.49,.73)
    # A flat-fronted entrance bay inset into the rounded workshop.
    f.box((-.65,-1.54,1.26),(2.2,.71,2.52),WALL)
    gable(f,-.65,-1.54,2.2,.71,2.52,.62,WALL,SLATE)
    door(f,-.65,-1.93,.97,2.05)
    for i in range(3):
        x=-1.95+i*.29
        f.turn(x,-1.82,[(.06,.09),(.22,.16),(.37,.12),(.43,.08),(.47,.10)],TILE,10)

def loft(f):
    w,d=4.8,4.4
    f.box((0,0,.23),(w+.10,d+.12,.46),STONE)
    f.box((0,0,1.77),(w,d,2.88),WALL)
    f.box((0,0,3.36),(w+.19,d+.19,1.08),TEAL)
    gable(f,0,0,w+.19,d+.19,3.89,1.28,TEAL,SLATE)
    for x in [-2.31,-1.18,0,1.18,2.31]:
        f.box((x,-d/2-.045,1.75),(.12,.10,2.95),OAK)
    for x in [-1.66,1.66]:
        window(f,x,-2.29,1.84,.67,.87)
        window(f,x,-2.34,3.34,.8,.69)
    door(f,0,-2.29,1.42,2.22)
    f.box((0,-2.39,3.47),(1.25,.16,1.19),WOOD)
    f.rod((0,-2.13,4.86),(0,-3.03,4.86),.10,OAK,n=6)
    f.rod((0,-2.96,4.83),(0,-2.96,3.4),.023,GOLD)
    for x in [-2.44,2.44]:
        for y in [-1.43,-.44,.55,1.54]:
            return_wall(f,x,y,1.99,.53,.81,1 if x>0 else -1)
        for y in [-1.82,-.56,.70,1.95]:
            f.box((x*1.012,y,3.37),(.08,.076,1.03),MINT)
    f.box((0,2.25,1.83),(2.16,.18,2.73),OAK)
    for x in [-.51,.51]:
        f.box((x,2.36,1.83),(.96,.12,2.53),TEAL)
        f.rod((x-.40,2.43,.65),(x+.40,2.43,2.96),.056,MINT,n=4)

def waykeeper(f):
    f.box((0,0,.32),(3.70,3.45,.64),STONE)
    f.box((0,.12,1.37),(3.52,3.22,1.64),WOOD)
    gable(f,0,.12,3.52,3.22,2.17,1.93,OAK,RUST)
    door(f,0,-1.56,.94,1.98)
    for x in [-1.20,1.20]:
        window(f,x,-1.55,1.44,.56,.71)
    window(f,0,-1.58,2.85,.59,.59)
    for side in [-1,1]:
        return_wall(f,side*1.78,.19,1.49,.84,.86,side)
    f.turn(1.06,.62,[(1.96,.30),(4.1,.23),(4.16,.31),(4.31,.32)],STONE,8)
    for x in [-1.64,1.64]:
        f.rod((x,-2.19,0),(x,-2.19,1.91),.09,DARK)
    f.slab([(-1.88,-2.39,1.99),(1.88,-2.39,1.99),(1.88,-1.40,2.34),(-1.88,-1.40,2.34)],(0,0,-.1),TEAL)

def library(f):
    f.box((0,0,.31),(7.14,5.61,.62),STONE)
    f.box((0,0,2.24),(6.95,5.45,3.95),WHITE)
    gable(f,0,0,6.95,5.45,4.18,2.43,WALL,SLATE)
    for x in [-2.32,2.32]:
        window(f,x,-2.76,1.96,1.19,1.60)
        for y in [-1.5,0,1.5]:
            f.box((math.copysign(3.51,x),y,2.18),(.15,.84,1.71),OAK)
            f.box((math.copysign(3.60,x),y,2.18),(.055,.72,1.55),GLASS)
    door(f,0,-2.79,1.73,2.78)
    f.hoop((0,-2.79,4.96),.82,.82,.063,TEAL,'xz',24)
    for i in range(8):
        a=i*TAU/8
        tip=(.73*math.cos(a),-2.82,4.96+.73*math.sin(a))
        f.slab([(0,-2.82,4.96),tip,(.17*math.cos(a+.73),-2.82,4.96+.17*math.sin(a+.73))],(0,.033,0),GOLD)
    # The civic roof lantern carries its own copper weather dial.
    f.turn(0,.74,[(5.8,.70),(6.76,.65),(6.85,.85),(7.61,.08)],TEAL,8)
    f.rod((0,.74,7.55),(0,.74,8.02),.043,GOLD)
    for x in [-3.30,3.30]:
        f.box((x,-2.74,2.20),(.22,.23,4.12),OAK)
    for y in [-2.78,2.78]:
        f.box((0,y,4.12),(7.14,.14,.20),TEAL)

def awning(f, width, depth, z):
    for i in range(7):
        x0=width*(i/7-.5)
        x1=x0+width/7
        color=CLOTH if i%2 else TEAL
        stations=[(depth/2,z+.22),(-.12,z+.39),(-depth/2,z),(-depth/2-.04,z-.16)]
        for (y,h),(yy,hh) in zip(stations,stations[1:]):
            f.slab([(x0,y,h),(x1,y,h),(x1,yy,hh),(x0,yy,hh)],(0,0,-.024),color)

def fishmonger(f):
    for x in [-1.38,1.38]:
        for y in [-.73,.73]:
            f.rod((x,y,.02),(x,y,2.33 if y<0 else 2.59),.065,WOOD)
    awning(f,3.08,1.84,2.38)
    f.box((0,0,.69),(2.85,1.41,.50),TEAL)
    for i in range(11):
        f.box(((i-5)*.26,0,.974),(.25,1.45,.08),OAK)
    for i in range(7):
        x=(i-3)*.32
        f.turn(x,-.16,[(1.019,.03),(1.07,.12),(1.15,.08),(1.16,.02)],MINT,8,1.9)
        f.slab([(x,.01,1.07),(x-.105,.22,1.07),(x+.105,.22,1.07)],(0,0,.042),TEAL)

def forge(f):
    kiln(f,-.57,.36,1.17)
    for x in [.45,1.53]:
        for y in [-1.,1.]:
            f.rod((x,y,0),(x,y,2.77-.29*x),.10,DARK)
    f.slab([(-.16,-1.27,2.92),(1.78,-1.27,2.42),(1.78,1.27,2.42),(-.16,1.27,2.92)],(0,0,-.13),SLATE)
    f.box((.98,0,.95),(1.2,1.80,.20),OAK)
    for y in [-.66,.66]:
        f.box((.98,y,.45),(.88,.20,.9),DARK)
    for i in range(4):
        x=.65+i*.19
        f.rod((x,.3,1.07),(x,.3,1.68),.035,IRON)

def pilot(f):
    f.box((0,0,.25),(4.09,3.81,.50),STONE)
    f.box((0,0,1.57),(3.92,3.64,2.40),WALL)
    gable(f,0,0,3.92,3.64,2.76,1.55,WALL,TILE)
    door(f,-.70,-1.85,.94,2.10)
    window(f,.95,-1.86,1.62,.99,.99)
    for side in [-1,1]:
        return_wall(f,side*1.98,-.50,1.63,.78,1.00,side)
    f.box((0,1.84,1.73),(1.30,.15,.97),TEAL)
    f.box((0,1.94,1.73),(1.11,.060,.80),GLASS)
    f.box((0,1.98,1.71),(.075,.06,.81),OAK)
    # Small glazed lookout facing the channel. The high corner breaks the ridgeline.
    f.turn(1.36,.83,[(1.6,.80),(3.62,.79),(3.72,.88),(4.41,.86)],TEAL,8)
    for i in range(8):
        a=(i+.5)*TAU/8
        f.box((1.36+.802*math.cos(a),.83+.802*math.sin(a),4.02),(.48,.07,.47),GLASS,a+math.pi/2)
    f.turn(1.36,.83,[(4.38,1.03),(4.49,.98),(5.11,.13)],SLATE,8)
    f.rod((1.36,.83,4.86),(1.36,.83,5.71),.033,GOLD)
    f.slab([(1.36,.83,5.58),(1.99,.83,5.44),(1.36,.83,5.36)],(0,.025,0),RUST)

def build(asset_id):
    builders = [potter,loft,waykeeper,library,forge,fishmonger,pilot]
    f=Form()
    builders[list(ASSETS).index(asset_id)](f)
    f.finish(asset_id)
