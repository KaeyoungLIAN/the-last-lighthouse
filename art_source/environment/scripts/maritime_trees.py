"""Sculpt asymmetric, wind-pruned crowns in metres. Local +Z is up in Blender."""
import math
from mathutils import Vector
from coastal_forms import DARK, WOOD, OAK, LEAF, SAGE, WHITE, TAU

UP = Vector((0,0,1))


def spray(f, base, yaw, length, width, depth, snow=False, sunlit=False):
    """A single fan of needles: forked outer tips, raised midrib, dark underside."""
    axis = Vector((math.cos(yaw),math.sin(yaw),0))
    side = Vector((-axis.y,axis.x,0))
    # A branch thickens halfway out, then splits into three flattened sprays.
    outline = [(-.15,-.07),(.10,-.51),(.48,-1.08),(.43,-.67),(.76,-.90),
               (.67,-.51),(1.00,-.52),(.81,-.23),(1.18,-.03),(.85,.14),
               (1.01,.42),(.73,.46),(.83,.83),(.49,.70),(.55,1.02),(.13,.59)]
    rim = []
    for u,v in outline:
        span = width*v*f.random.uniform(.91,1.08)
        rise = depth*(.04 + .22*u - .37*abs(v)) + f.random.uniform(-.055,.055)*length
        rim.append(base+axis*(length*u)+side*span+UP*rise)
    dorsal=base+axis*(length*.34)+UP*(depth*.85)
    belly=base+axis*(length*.26)-UP*(depth*.68)
    n=len(rim)
    faces=[(i,(i+1)%n,n) for i in range(n)] + [((i+1)%n,i,n+1) for i in range(n)]
    f.piece(rim+[dorsal,belly],faces,LEAF)
    highlights=[SAGE if sunlit and i in (1,2,3,11,12) else LEAF for i in range(n)]
    f.paints[-2*n:] = highlights+[LEAF]*n
    if snow:
        # Snow collects in the crotch, leaving a fringe of hanging needles.
        cap=[dorsal+(p-dorsal)*f.random.uniform(.69,.85)+UP*.027 for p in rim]
        f.piece(cap+[dorsal+UP*.047],[(i,(i+1)%n,n) for i in range(n)],WHITE)


def trunk(f,points,radii):
    for a,b,ra,rb in zip(points,points[1:],radii,radii[1:]):
        f.rod(a,b,ra,DARK,rb,n=9)
        # A narrow convex sliver gives the lit side of winding bark a broken edge.
        f.rod(a+Vector((ra*.72,-ra*.37,.03)),b+Vector((rb*.73,-rb*.33,-.04)),
              ra*.20,WOOD,rb*.19,n=4)
    for i in range(5):
        a=i*TAU/5+.23
        side=Vector((math.cos(a),math.sin(a),0))
        f.rod(points[0]+UP*.39,points[0]+side*f.random.uniform(.42,.74)+UP*.045,.12,DARK,.025,n=5)


def maritime_pine(f,kind):
    lean=(.91,-1.03,.32)[kind]
    bend=(.23,.43,-.11)[kind]
    points=[Vector(p) for p in [(0,0,-.075),(-lean*.20,bend*.35,.86),
            (.19*lean,-bend*.44,2.05),(.62*lean,bend*.20,3.22),(lean,bend,4.83)]]
    trunk(f,points,[.26,.225,.173,.117,.047])
    count=(7,6,10)[kind]
    for i in range(count):
        q=i/(count-1)
        z=1.52+q*2.85
        split=2 if z<3.22 else 3
        if z<2.05: split=1
        a,b=points[split],points[split+1]
        root=a.lerp(b,(z-a.z)/(b.z-a.z))
        yaw=i*2.40+kind*.96+f.random.uniform(-.24,.24)
        direction=Vector((math.cos(yaw),math.sin(yaw),0))
        width=1.62-.75*q
        if kind==1: width*=1.12
        elbow=root+direction*(width*.40)+Vector((lean*.19,0,.12-.32*(1-q)))
        fork=root+direction*(width*.82)+Vector((lean*.33,bend*.20,.37))
        f.rod(root,elbow,.116-.041*q,WOOD,.076-.022*q,n=7)
        f.rod(elbow,fork,.076-.022*q,DARK,.032,n=6)
        for j,angle in enumerate((-.70,.13,.88)):
            arm=Vector((math.cos(yaw+angle),math.sin(yaw+angle),0))
            tip=fork+arm*(width*(.28+.12*(j==1)))+UP*(.16+.085*(j==1))
            f.rod(fork,tip,.036,DARK,.012,n=5)
            spray(f,tip-arm*.22,yaw+angle,width*(.78+.12*(j==1)),width*.43,.56-.12*q,
                  sunlit=(i+j)%3!=1)
            if j!=1:
                spray(f,tip+arm*.17+UP*.14,yaw+angle*.69,width*.59,width*.30,.29,sunlit=True)
    for j in range(3):
        spray(f,points[-1]-UP*.16,j*TAU/3+.4,.70,.44,.42,sunlit=True)


def silver_fir(f,snow):
    points=[Vector(p) for p in [(0,0,-.075),(-.07,.03,1.65),(.065,-.04,3.3),(.10,0,4.95)]]
    trunk(f,points,[.185,.134,.084,.016])
    for layer in range(7):
        q=layer/7
        z=1.03+layer*.535
        width=1.39*(1-.8*q)
        count=7 if layer<3 else 5
        for i in range(count):
            yaw=i*TAU/count+layer*.93+f.random.uniform(-.25,.25)
            forward=Vector((math.cos(yaw),math.sin(yaw),0))
            root=Vector((.08*q,0,z+f.random.uniform(-.085,.085)))
            fork=root+forward*(width*.45)-UP*(width*.10)
            f.rod(root,fork,.061*(1-.55*q),DARK,.022,n=5)
            spray(f,root+forward*width*.12,yaw,width,width*.39,width*.52,snow=snow,sunlit=i%3==1)
            if layer<4 and i%2==0:
                spray(f,fork+UP*.065,yaw+.53,width*.62,width*.24,width*.25,snow=snow)
    for j in range(3):
        spray(f,points[-1]-UP*.24,j*TAU/3,.26,.16,.41,snow=snow,sunlit=True)
