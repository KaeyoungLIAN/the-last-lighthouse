"""Coastal plant and stone species. Keep one vertex-painted surface per MultiMesh."""
from coastal_forms import *
from maritime_trees import maritime_pine, silver_fir

ASSETS={
    "ENV_Tree_BayPine_01":"nature/trees",
    "ENV_Tree_CapePine_01":"nature/trees",
    "ENV_Tree_Cedar_01":"nature/trees",
    "ENV_Tree_SilverFir_01":"nature/trees",
    "ENV_Tree_SnowFir_01":"nature/trees",
    "ENV_Plant_DunePear_01":"nature/coastal_plants",
    "ENV_Rock_ShoreStone_01":"nature/rocks",
    "ENV_Rock_SnowStone_01":"nature/rocks",
    "ENV_Rock_LavaStone_01":"nature/rocks",
    "ENV_Rock_DuneStone_01":"nature/rocks",
    "ENV_Grass_SeaBent_01":"nature/grass",
    "ENV_Grass_Marram_01":"nature/grass",
    "ENV_Flower_SeaThrift_01":"nature/flowers",
    "ENV_Plant_SeaKale_01":"nature/coastal_plants",
    "ENV_Bird_HerringGull_01":"nature/wildlife",
}

def lens(f,center,radii,paint,rough=0.13,n=8):
    x,y,z=center
    rx,ry,rz=radii
    rings=[]
    phase=f.random.random()
    for h,r,drift in [(-.91,.23,0),(-.45,.89,.23),(.05,1,0),(.66,.73,.25),(.97,.22,0)]:
        ring=[]
        for i in range(n):
            a=i*TAU/n+phase+drift
            q=r*f.random.uniform(1-rough,1+rough)
            ring.append((x+rx*q*math.cos(a),y+ry*q*math.sin(a),z+rz*(h+.075*math.cos(2*a))))
        rings.append(ring)
    f.rings(rings,paint)

def tree(f,kind):
    if kind<3:
        maritime_pine(f,kind)
    elif kind in (3,4):
        silver_fir(f,kind==4)
    else:
        lens(f,(0,0,.50),(.27,.12,.54),LEAF)
        for i in range(5):
            a=i*2.4
            stem=Vector((math.cos(a)*.25,math.sin(a)*.20,.54+i*.11))
            lens(f,stem,(.23,.13,.34),SAGE)
            tip=stem+Vector((.08,0,.28))
            lens(f,tip,(.088,.068,.10),RED,n=6)

def outcrop(f,kind):
    palette=[(STONE,SAND),(SLATE,WHITE),(IRON,RUST),(SAND,WALL)][kind]
    angle=.36*kind
    for j,(x,y,s,h) in enumerate([(-.26,.04,.77,1.0),(.42,-.13,.55,.64),(.15,.48,.40,.49)]):
        n=7+j
        layers=[]
        for z,r,dx in [(-.17,.77,0),(.12,1,0),(.58,.85,.10),(.86,.57,.26),(.98,.32,.30)]:
            layers.append([(x+s*(r*math.cos(a*TAU/n+angle)+dx),y+s*r*.88*math.sin(a*TAU/n+angle),
                             h*z+.065*math.sin(a*2.39+kind)) for a in range(n)])
        f.rings(layers[:4],palette[0])
        f.rings(layers[3:],palette[1] if kind==1 or j==1 else palette[0])

def blade(f,x,y,a,h,reach,width,paint):
    side=Vector((-math.sin(a),math.cos(a),0))
    forward=Vector((math.cos(a),math.sin(a),0))
    root=Vector((x,y,.002))
    rim=[root-side*width*.15,root+side*width*.15,
         root+forward*reach*.46+side*width+Vector((0,0,h*.68)),
         root+forward*reach+Vector((0,0,h)),
         root+forward*reach*.46-side*width+Vector((0,0,h*.68))]
    f.slab(rim,forward*.007,paint)

def groundcover(f,kind):
    for i in range([11,16,13,10][kind]):
        a=i*2.399
        r=.12*f.random.random()
        h=f.random.uniform(.25,.64)*[1.0,1.48,.83,.72][kind]
        x,y=r*math.cos(a),r*math.sin(a)
        blade(f,x,y,a,h,f.random.uniform(.19,.38),[.021,.014,.032,.109][kind],LEAF if i%3 else SAGE)
        if kind==2 and i%2==0:
            top=(x+.21*math.cos(a),y+.21*math.sin(a),h+.17)
            f.rod((x,y,0),top,.008,SAGE,.005,n=4)
            lens(f,top,(.068,.067,.05),RED if i%4 else CLOTH,n=6)

def gull(f):
    lens(f,(0,.01,.01),(.12,.30,.10),WHITE,n=7)
    lens(f,(0,.24,.08),(.087,.10,.079),WHITE,n=6)
    f.rod((0,.30,.08),(0,.44,.07),.038,GOLD,.005)
    for side in [-1,1]:
        f.slab([(side*.04,.10,.02),(side*.48,.24,.22),(side*.88,.11,.25),
                (side*.51,.03,.12),(side*.18,-.19,.015)],(0,0,-.022),WHITE)
        f.slab([(side*.68,.19,.23),(side*.89,.11,.25),(side*1.10,-.12,.15),
                (side*.78,.005,.18)],(0,0,-.018),SLATE)

def build(asset_id):
    i=list(ASSETS).index(asset_id)
    f=Form(seed=229+i,pigment=True)
    if i<6: tree(f,i)
    elif i<10: outcrop(f,i-6)
    elif i<14: groundcover(f,i-10)
    else: gull(f)
    obj=f.finish(asset_id.split('_')[2])
    if 10<=i<14:
        mesh=obj.data
        # glTF flips V on export. The Godot meadow shader needs 0 at the root.
        for loop in mesh.loops:
            p=mesh.vertices[loop.vertex_index].co
            mesh.uv_layers.active.data[loop.index].uv=(p.x,1-min(1,max(0,p.z*1.35)))
