"""Street façades of Greybay. Front doors face -Y in Blender (+Z in Godot)."""
from coastal_forms import *

ASSETS = {
    "ENV_Hall_MarinersGuild_01":"architecture/public_buildings",
    "ENV_House_CoppersmithRow_01":"architecture/houses",
    "ENV_House_TerraceKitchen_01":"architecture/houses",
    "ENV_Loft_Cordwainer_01":"architecture/warehouses",
    "ENV_Shed_NetMenders_01":"architecture/shops",
    "ENV_Shed_KeelSlip_01":"architecture/warehouses",
    "ENV_Tower_PilotsBelvedere_01":"architecture/public_buildings",
    "ENV_Boat_EstuaryKetch_01":"harbor/boats",
    "ENV_Crane_DocksideTreadwheel_01":"harbor/docks",
}
LIME="MAT_Plaster_Ivory"
PINK="MAT_Roof_Sunbaked"
OLIVE="MAT_Grass_Meadow"


def beam(f,a,b,r=.055,paint=DARK):
    f.rod(a,b,r,paint,n=5)


def masonry(f,x,y,w,d,top):
    f.box((x,y,(top-.55)*.5),(w,d,top+.55),STONE)
    for j in range(2):
        for i in range(max(2,int(w/.58))):
            px=x-w*.5+.35+i*.57+.18*(j%2)
            if px>x+w*.5-.17: continue
            f.box((px,y-d*.5-.015,top-.10-j*.24),(.48,.07,.183),SAND if (i+j)%4==0 else STONE)
    f.box((x,y,top),(w+.13,d+.13,.12),SAND)


def roof(f,x,y,w,d,z,rise,tiles=TILE,across=False):
    # Local u crosses the ridge and v follows it. Every slate has a chipped lower edge.
    def p(u,v,h):
        return (x+v,y+u,h) if across else (x+u,y+v,h)
    f.slab([p(-w/2,-d/2,z-.17),p(w/2,-d/2,z-.17),p(0,-d/2,z+rise)],
           (d,0,0) if across else (0,d,0),WALL)
    reach=w*.5+.28
    length=d+.60
    rows=max(4,int(reach/.42))
    columns=max(6,int(length/.46))
    for side in (-1,1):
        def face(t,v,lift=0):
            return p(side*reach*t,v,z+rise+.10-(rise+.16)*t+lift)
        f.slab([face(0,-length*.5),face(1,-length*.5),face(1,length*.5),face(0,length*.5)],(0,0,-.12),DARK)
        tile_set=([TILE,PINK,TILE,RUST,TILE] if tiles==TILE else [SLATE,SLATE,TEAL,SLATE])
        for row in range(rows):
            for j in range(columns+1):
                a=max(-.5,-.5+(j-.45*(row%2))/columns)*length
                b=min(.5,-.5+(j+1-.45*(row%2))/columns)*length
                if b-a<.10: continue
                t,edge=row/rows,(row+1)/rows
                rim=[face(t,a,.040),face(t,b-.018,.040),face(edge-.018,b-.018,.090),
                     face(edge,b-.075,.090),face(edge,a+.035,.090),face(edge-.011,a,.090)]
                f.slab(rim,(0,0,-.041),f.random.choice(tile_set))
        beam(f,face(1,-length/2),face(1,length/2),.088,OAK)
        for end in [-length/2,length/2]:
            beam(f,face(0,end),face(1,end),.093,OAK)
    beam(f,p(0,-length/2-.055,z+rise+.14),p(0,length/2+.055,z+rise+.14),.100,tiles)


def window(f,x,y,z,w=.76,h=.94,shutters=True):
    f.box((x,y-.045,z),(w+.21,.14,h+.22),DARK)
    f.box((x,y-.13,z),(w,.066,h),GLASS)
    f.box((x,y-.18,z),(.047,.051,h+.035),OAK)
    f.box((x,y-.18,z+.10*h),(w,.052,.045),OAK)
    f.box((x,y-.12,z-h/2-.13),(w+.34,.34,.13),SAND)
    if shutters:
        for side in (-1,1):
            sx=x+side*(w*.75+.10)
            f.box((sx,y-.095,z),(w*.42,.08,h+.095),TEAL)
            for slat in range(5):
                f.box((sx,y-.147,z-h*.37+slat*h*.18),(w*.36,.045,.057),MINT)


def entry(f,x,y,z=0,paint=TEAL):
    w,h=.91,1.81
    f.box((x,y-.045,z+h*.5),(w+.26,.19,h+.17),DARK)
    for i in range(5):
        f.box((x-w*.4+w*.2*i,y-.15,z+h*.5),(w*.194,.09,h),paint)
    f.box((x,y-.19,z+1.4),(.51,.06,.42),GLASS)
    f.box((x+.31,y-.24,z+.82),(.064,.058,.13),GOLD)
    for i in range(2):
        f.box((x,y-.25-.22*i,z+.085-.07*i),(w+.43+.12*i,.48,.17),SAND)


def chimney(f,x,y,z):
    f.box((x,y,z+.63),(.61,.59,1.38),SAND)
    for i in range(6):
        f.box((x+(.10 if i%2 else -.11),y-.31,z+.13+i*.19),(.28,.046,.12),TILE)
    f.box((x,y,z+1.34),(.76,.68,.13),STONE)
    for dx in (-.14,.13):
        f.turn(x+dx,y,[(z+1.34,.113),(z+1.63,.114),(z+1.65,.155),(z+1.75,.155)],RUST,n=8)


def balcony(f,x,y,z,w,depth,paint=TEAL):
    for i in range(max(4,int(w/.23))):
        n=max(4,int(w/.23))
        f.box((x+w*((i+.5)/n-.5),y-depth*.5,z),(w/n-.012,depth,.12),OAK)
    for i in range(max(3,int(w/.24))):
        n=max(3,int(w/.24))
        f.box((x+w*(i/(n-1)-.5),y-depth,z+.35),(.046,.057,.70),paint)
    f.box((x,y-depth,z+.73),(w+.13,.113,.086),OAK)
    for side in [-1,1]:
        dx=x+w*.42*side
        beam(f,(dx,y,z-.85),(dx,y-depth*.89,z-.06),.088,DARK)


def projecting_sign(f,x,y,z,kind):
    beam(f,(x,y,z),(x,y-.87,z),.052,DARK)
    beam(f,(x,y,z-.39),(x,y-.72,z),.034,OAK)
    f.box((x,y-.59,z-.36),(.11,.57,.51),TEAL)
    for side in [-1,1]:
        f.turn(x+side*.058,y-.58,[(z-.42,.105),(z-.35,.11)],GOLD,7)
    for pin in [-.20,.20]:
        beam(f,(x,y-.56+pin,z),(x,y-.56+pin,z-.15),.014,IRON)


def flowerbox(f,x,y,z,w):
    f.box((x,y,z),(w,.33,.23),OAK)
    for i in range(12):
        px=x+w*f.random.uniform(-.45,.45)
        py=y+f.random.uniform(-.11,.11)
        h=f.random.uniform(.08,.25)
        for k in range(3):
            a=k*2.09+i*.4
            f.slab([(px-.038,py,z+.10),(px+.037,py,z+.10),
                    (px+.13*math.cos(a),py+.13*math.sin(a),z+h+.11)],(0,.008,0),LEAF)
        f.turn(px,py,[(z+h+.07,.04),(z+h+.12,.062),(z+h+.15,.022)],RED if i%2 else CLOTH,5)


def sash_side(f,x,y,z,side):
    f.box((x,y,z),(.12,1.03,1.12),DARK)
    f.box((x+.074*side,y,z),(.08,.84,.92),GLASS)
    f.box((x+.12*side,y,z),(.04,.047,.91),TEAL)
    f.box((x+.12*side,y,z+.04),(.04,.84,.047),TEAL)


def back_sash(f,x,y,z,w=.78,h=.96):
    f.box((x,y+.045,z),(w+.20,.12,h+.20),TEAL)
    f.box((x,y+.115,z),(w,.054,h),GLASS)
    f.box((x,y+.16,z),(.046,.064,h),OAK)
    f.box((x,y+.16,z+h*.11),(w,.06,.054),OAK)
    f.box((x,y+.12,z-h*.5-.12),(w+.31,.32,.14),SAND)


def cottage(f,x,y,w,d,h,paint,tiles,variant):
    masonry(f,x,y,w+.13,d+.11,.36)
    f.box((x,y,(h+.35)/2),(w,d,h-.35),paint)
    for side in (-1,1):
        f.box((x+side*(w*.5-.065),y-d*.5-.05,h*.5),(.14,.16,h),DARK)
        sash_side(f,x+side*w*.5,y,h*.58,side)
    front=y-d*.5
    for level in (.40,h*.53,h-.12):
        f.box((x,front-.06,level),(w+.13,.16,.13),OAK)
    roof(f,x,y,w,d,h,1.48+.12*variant,tiles)
    entry(f,x+w*.20,front)
    window(f,x-w*.25,front,1.46,w*.23,.79,False)
    window(f,x,front,h-.67,.81,.88)
    flowerbox(f,x,front-.30,h-1.27,1.02)
    window(f,x,front-.02,h+.51,.53,.48,False)
    chimney(f,x+w*.33,y+d*.27,h+.72)
    back_sash(f,x-w*.19,y+d/2,1.39)
    back_sash(f,x+w*.19,y+d/2,h-.67,.74,.83)
    flowerbox(f,x+w*.19,y+d/2+.24,h-1.22,1.06)
    for side in (-1,1):
        beam(f,(x+side*w*.45,front-.10,h*.56),(x+side*w*.20,front-.10,h-.17),.054,TEAL)


def row(f):
    cottage(f,-1.51,0,3.16,3.66,3.92,LIME,TILE,1)
    cottage(f,1.64,.14,3.04,3.66,4.43,SAND,SLATE,2)
    balcony(f,1.56,-1.71,2.57,2.20,.60)
    projecting_sign(f,-2.63,-1.84,2.48,"lantern")


def kitchen(f):
    cottage(f,0,0,4.28,3.53,3.28,WALL,TILE,1)
    balcony(f,-.56,-1.75,2.16,1.30,.60)
    flowerbox(f,-1.30,-2.02,.50,.98)
    projecting_sign(f,1.72,-1.77,2.08,"kettle")


def loft(f,net=False):
    w,d=(4.55,3.95) if net else (4.75,3.55)
    h=3.52 if net else 4.67
    front=-d/2
    for x in [-w*.46,0,w*.46]:
        for y in [front+.15,d*.46]:
            f.box((x,y,1.03),(.24,.25,2.24),DARK)
            f.box((x,y,.30),(.42,.43,.78),STONE)
    f.box((0,.16,1.01),(w*.74,d*.77,2.10),DARK)
    f.box((0,0,(h+1.58)/2),(w,d,h-1.58),TEAL if net else OAK)
    for j in range(9):
        z=1.69+(h-1.62)*j/9
        f.box((0,front-.03,z),(w-.1,.10,.083),TEAL if net else WOOD)
    for x in [-w*.46,-w*.11,w*.46]:
        f.box((x,front-.08,(h+1.58)/2),(.16,.21,h-1.58),DARK)
    balcony(f,0,front,1.69,w*.88,.81,OAK)
    for x in [-.97,1.06]:
        window(f,x,front,2.68,.77,.77,False)
    roof(f,0,0,w,d,h,1.28 if net else 1.79,SLATE if net else TILE)
    if net:
        # Knotted seine dries from a projecting spar under the north eave.
        beam(f,(-1.89,front-.91,2.67),(1.7,front-.91,2.67),.047,OAK)
        for j in range(13):
            x=-1.8+j*.27
            for sign in [-1,1]:
                end=max(-1.83,min(1.67,x+sign*.78))
                beam(f,(x,front-.92,2.57),(end,front-.90,2.57-abs(end-x)*1.22),.014,SAGE)
    else:
        beam(f,(0,front,h+1.22),(0,front-1.34,h+.99),.095,DARK)
        beam(f,(0,front-1.18,h+1.01),(0,front-1.18,h-.05),.019,WOOD)
        f.hoop((0,front-1.18,h+.82),.17,.17,.035,GOLD,'xz',10)
    for side in [-1,1]: sash_side(f,side*w*.5,.62,2.69,side)
    for x in [-.94,.94]: back_sash(f,x,d*.50,2.65,.74,.71)


def slip(f):
    w,d=6.64,4.62
    for x in [-3.12,0,3.12]:
        for y in [-2.18,2.18]:
            f.box((x,y,1.37),(.24,.29,2.82),DARK)
            beam(f,(x,y,1.85),(x+.44*(1 if x<1 else -1),y,2.67),.074,OAK)
    for j in range(7):
        f.box((0,2.20,.40+j*.34),(6.42,.13,.28),WOOD if j%3 else OAK)
    roof(f,0,0,d,w,2.80,1.45,SLATE,across=True)
    # The hull being planked is visible through the open arcade.
    for j in range(9):
        x=-2.56+j*.64
        width=.76*(1-(abs(x)/3.0)**1.9)
        beam(f,(x,0,.50),(x,-width,1.07),.064,OAK)
        beam(f,(x,0,.50),(x,width,1.07),.064,OAK)
    for side in (-1,1):
        for j in range(8):
            x=-2.56+j*.64
            def plank(k):
                return (k,side*.65*(1-(abs(k)/3.0)**1.9),.91+.11*(abs(k)/3.0)**2)
            beam(f,plank(x),plank(x+.64),.105,WOOD)


def turret(f,x,y,z,r,spire=True):
    f.turn(x,y,[(z,r*1.13),(z+.19,r*1.13),(z+.25,r),(z+1.59,r)],WALL,8,phase=math.pi/8)
    for j in range(8):
        a=(j+.5)*TAU/8
        f.box((x+r*math.cos(a),y+r*math.sin(a),z+.97),(.13,.13,1.6),DARK)
    f.turn(x,y,[(z+1.58,r*1.17),(z+1.77,r*1.15),(z+2.12,r*.68),(z+2.52,r*.53),
                (z+2.91,r*.20),(z+3.02,.085)],TEAL,8,phase=math.pi/8)
    if spire:
        beam(f,(x,y,z+2.86),(x,y,z+3.78),.040,GOLD)
        f.slab([(x,y,z+3.61),(x+.77,y,z+3.51),(x+.40,y,z+3.35),(x,y,z+3.35)],(0,.033,0),RUST)


def hall(f):
    w,d=9.40,5.5
    masonry(f,0,0,w+.16,d+.17,.46)
    f.box((0,0,2.22),(w,d,3.62),LIME)
    for x in [-4.47,-2.32,0,2.32,4.47]:
        f.box((x,-2.78,2.12),(.24,.27,3.40),SAND)
        f.box((x,-2.88,3.76),(.43,.41,.23),OAK)
    for x in [-3.32,-1.32,1.32,3.32]: window(f,x,-2.75,2.39,.91,1.21,False)
    for side in [-1,1]:
        sash_side(f,side*4.71,-.90,2.18,side)
        sash_side(f,side*4.71,1.00,2.18,side)
    roof(f,0,0,d,w,4.05,2.15,SLATE,across=True)
    # Gabled entrance porch with freestanding columns, upper clock and bronze needle.
    entry(f,0,-2.75,.17)
    for x in [-1.10,1.10]:
        f.turn(x,-3.72,[(0,.23),(.23,.23),(.28,.15),(2.38,.14),(2.48,.23)],SAND,8)
    roof(f,0,-3.06,2.67,1.57,2.55,.83,TILE)
    f.box((0,-.04,6.28),(2.06,1.95,1.48),SAND)
    f.hoop((0,-1.04,6.30),.66,.66,.091,TEAL,'xz',24)
    beam(f,(0,-1.12,6.30),(.14,-1.12,6.83),.046,DARK)
    beam(f,(0,-1.13,6.30),(-.35,-1.13,6.16),.043,DARK)
    for j in range(12):
        a=j*TAU/12
        f.box((.52*math.cos(a),-1.105,6.30+.52*math.sin(a)),(.056,.055,.071),GOLD)
    turret(f,0,0,6.98,1.16)


def pilot(f):
    masonry(f,0,0,4.18,4.32,.55)
    f.turn(0,0,[(.48,2.04),(1.02,2.05),(5.40,1.51),(5.62,1.72)],SAND,8,phase=math.pi/8)
    entry(f,0,-1.83,.20,TEAL)
    for j in range(8):
        a=j*TAU/8+math.pi/8
        x,y=1.68*math.cos(a),1.68*math.sin(a)
        f.box((x,y,6.45),(.13,.13,1.77),DARK)
        b=a+TAU/8
        beam(f,(x,y,6.07),(1.68*math.cos(b),1.68*math.sin(b),6.07),.056,OAK)
    f.turn(0,0,[(7.32,2.02),(7.46,2.01),(8.52,.61),(8.81,.34),(8.96,.092)],TEAL,8,phase=math.pi/8)
    beam(f,(0,0,8.89),(0,0,9.74),.043,GOLD)
    f.slab([(0,0,9.63),(.99,0,9.51),(.65,0,9.39),(0,0,9.37)],(0,.033,0),RUST)
    for j in range(5):
        angle=-1.57+j*.85
        f.box((1.72*math.cos(angle),1.72*math.sin(angle),1.89+j*.64),(.20,.16,.45),DARK)


def sail(f,foot,head,width,lean,cloth,edge):
    rows,cols=10,7
    def point(s,t):
        span=width*(1-.61*t)
        return (foot[0]+s*span+lean*t,foot[1]+.45*math.sin(math.pi*s)*math.sin(math.pi*t)+.16*s,
                foot[2]+(head-foot[2])*t+.45*s*(1-t))
    for j in range(rows):
        for i in range(cols):
            s,t=i/cols,j/rows
            rim=[point(s,t),point((i+1)/cols,t),point((i+1)/cols,(j+1)/rows),point(s,(j+1)/rows)]
            f.slab(rim,(0,.012,0),edge if j in (2,3) or i==cols-1 else cloth)
    for i in [0,cols]:
        beam(f,point(i/cols,0),point(i/cols,1),.026,OAK)
    beam(f,point(0,1),point(1,1),.054,WOOD)


def ketch(f):
    # Off-centre rig with a high-peaked lug and a small mizzen. She rides at z=0.
    sections=[(-4.55,.10,.97),(-3.83,.93,.73),(-2.55,1.29,.64),
              (-.70,1.34,.57),(1.31,1.29,.59),(3.29,.83,.77),(4.62,.05,1.19)]
    for side in [-1,1]:
        for i in range(len(sections)-1):
            a,b=sections[i:i+2]
            strakes=[(.11,-.68,DARK),(.52,-.42,DARK),(.95,.17,TEAL),(1.,.47,MINT),(1.,.56,TILE),(.97,.68,OAK)]
            for (span,z,paint),(upper,lip,_) in zip(strakes,strakes[1:]):
                def end(row,w,lift):
                    return (row[0],side*row[1]*w,lift+(row[2]-.57)*.76)
                f.slab([end(a,span,z),end(b,span,z),end(b,upper,lip),end(a,upper,lip)],(0,-side*.043,0),paint)
            beam(f,(a[0],side*a[1],a[2]+.11),(b[0],side*b[1],b[2]+.11),.065,OAK)
    for i in range(26):
        x=-3.86+i*.306
        width=1.20*max(.06,1-(abs(x)/4.56)**3.1)
        f.box((x,0,.49+.17*(abs(x)/4.3)**2),(.29,2*width,.10),WOOD if i%4 else OAK)
    for x,height in [(-1.8,6.72),(2.05,4.45)]:
        f.rod((x,0,.42),(x+.22,0,height),.09,WOOD,.038,n=8)
        for side in [-1,1]:
            beam(f,(x-.43,side*1.11,.69),(x+.20,0,height-.17),.017,DARK)
    sail(f,(-2.32,.06,1.66),6.47,3.70,.52,PINK,CLOTH)
    sail(f,(1.74,.07,1.53),4.23,1.81,.24,CLOTH,TEAL)
    for x in [-3.27,.68,2.79]:
        f.box((x,0,.77),(.41,1.67,.18),OAK)
    f.box((.30,.05,.97),(.95,1.23,.50),TEAL)
    f.box((.30,.05,1.24),(1.03,1.32,.09),SAND)
    for k in range(5):
        f.hoop((.14,-.20,1.30+.021*k),.28-.022*k,.18-.011*k,.021,OAK,n=15)


def crane(f):
    f.turn(0,0,[(0,.74),(.23,.76),(.32,.63),(.44,.60)],STONE,12)
    f.rod((0,0,.34),(0,0,3.28),.22,DARK,.15,n=8)
    for side in [-1,1]:
        beam(f,(0,side*.40,.44),(1.93,side*.13,3.63),.122,OAK)
        beam(f,(0,side*.42,2.92),(2.37,side*.14,3.82),.136,WOOD)
    f.hoop((-.22,-.43,1.77),.81,.81,.082,WOOD,"xz",22)
    f.hoop((-.22,-.77,1.77),.81,.81,.082,OAK,"xz",22)
    for i in range(16):
        a=i*TAU/16
        x,z=-.22+.80*math.cos(a),1.77+.80*math.sin(a)
        beam(f,(x,-.43,z),(x,-.77,z),.044,OAK)
        if i%2==0: beam(f,(-.22,-.77,1.77),(x,-.77,z),.048,DARK)
    beam(f,(-.22,-.93,1.77),(-.22,.56,1.77),.11,IRON)
    for h in [1.81,2.04]:
        beam(f,(0,0,h),(2.34,0,3.86),.027,DARK)
    f.hoop((2.37,0,3.78),.18,.18,.044,GOLD,"xz",12)
    beam(f,(2.38,0,3.74),(2.38,0,1.03),.030,OAK)
    f.hoop((2.38,0,.96),.095,.12,.032,IRON,"xz",10)


def build(asset_id):
    index=list(ASSETS).index(asset_id)
    f=Form(seed=3219+index,pigment=True)
    [hall,row,kitchen,lambda m:loft(m),lambda m:loft(m,True),slip,pilot,ketch,crane][index](f)
    obj=f.finish(asset_id.split("_")[2])
    # Keep the pigments and the night window glass on separate, batchable surfaces.
    if GLASS in f.paints:
        obj.data.materials.append(material(GLASS))
        for face,paint in zip(obj.data.polygons,f.paints):
            if paint==GLASS: face.material_index=1
