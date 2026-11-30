"""The sailmaker's cottage. Blender front = -Y, foundation sole = Z zero."""
import math
import random
from mathutils import Vector

from architecture_mesh import Assembly

CATEGORY = "architecture/houses"
CREAM, IVORY = "MAT_Plaster_Cream", "MAT_Plaster_Ivory"
OAK, WOOD, DARK = "MAT_Wood_Oak", "MAT_Wood_Warm", "MAT_Wood_Shadow"
BLUE, GREEN = "MAT_Wood_Teal", "MAT_Wood_Seafoam"
CLAY, RED, LIGHT = "MAT_Roof_Terracotta", "MAT_Roof_Oxblood", "MAT_Roof_Sunbaked"
STONE, SAND = "MAT_Stone_Coastal", "MAT_Stone_Sandstone"
IRON, BRASS, GLASS = "MAT_Metal_Iron", "MAT_Metal_Brass", "MAT_Glass_Honey"
LEAF, BUD = "MAT_Leaves_Laurel", "MAT_Flower_Coral"


class Wall:
    """Facade coordinates: horizontal span, distance toward the street, height."""
    def __init__(self, mesh, x, y, side):
        self.mesh, self.x, self.y = mesh, x, y
        self.u,self.n = {0:((1,0),(0,-1)),1:((0,1),(1,0)),
                         2:((-1,0),(0,1)),3:((0,-1),(-1,0))}[side]

    def at(self, u,v,z):
        return (self.x+self.u[0]*u+self.n[0]*v,self.y+self.u[1]*u+self.n[1]*v,z)

    def box(self, u,v,z,w,d,h, mat, bevel=.012):
        dims = (w,d,h) if self.u[0] else (d,w,h)
        self.mesh.box(self.at(u,v,z),dims,mat,bevel)

    def panel(self, contour, v, depth, mat):
        self.mesh.prism([self.at(u,v,z) for u,z in contour],
                        (self.n[0]*depth,self.n[1]*depth,0),mat)

    def beam(self,a,b,w,mat):
        self.mesh.beam(self.at(*a),self.at(*b),w,mat)


def roof(mesh, center, span, run, eave, peak, cross=False, courses=7):
    """Wind-swept clay roof with staggered clipped pantiles and hollow ridge caps."""
    rng = random.Random(f"{center}")
    def point(a,b,z):
        x,y = center
        return (x+b,y+a,z) if cross else (x+a,y+b,z)
    def height(a,s):
        return (eave + (peak-eave)*(1-s) - .14*math.sin(math.pi*s)
                + .045*(2*a/span)**2 + .028*math.sin(a*1.25))
    for sign in (-1,1):
        for section in range(4):
            a,b = -span*.5+span*section/4, -span*.5+span*(section+1)/4
            for strip in range(4):
                t, s = strip/4, (strip+1)/4
                mesh.prism([point(a,sign*run*t,height(a,t)-.032),
                            point(b,sign*run*t,height(b,t)-.032),
                            point(b,sign*run*s,height(b,s)-.032),
                            point(a,sign*run*s,height(a,s)-.032)], (0,0,-.095),DARK)
        count = math.ceil(span/.46)
        step = span/count
        for row in range(courses):
            edges = [-span/2]
            edges.extend(-span/2+step*(i+(.5 if row%2 else 1)) for i in range(count)
                         if i+(.5 if row%2 else 1)<count-.01)
            edges.append(span/2)
            for lo,hi in zip(edges,edges[1:]):
                lo+=.006
                hi-=.006
                s0 = max(.006,row/courses-.012)
                s1 = (row+1)/courses+rng.uniform(.008,.020)
                if row==courses-1:
                    s1 = 1+rng.uniform(.005,.021)
                mid = (lo+hi)/2
                lip = .04 if hi-lo>.23 else .02
                top = [(lo,s0),(hi,s0),(hi,s1-.016),(hi-lip,s1),
                       (mid,s1+.009),(lo+lip,s1),(lo,s1-.016)]
                vs = []
                for u,s in top:
                    lift = .023+.032*(s-s0)/(s1-s0)
                    vs.append(point(u,sign*run*s,height(u,s)+lift))
                mat = rng.choices([CLAY,RED,LIGHT],[72,14,14])[0]
                mesh.prism(vs,(0,0,-.029),mat)
        # Timber eaves catch a warm reciprocal edge under the roof.
        for i in range(4):
            a,b = -span*.5+span*i/4,-span*.5+span*(i+1)/4
            mesh.beam(point(a,sign*run,height(a,1)-.07),point(b,sign*run,height(b,1)-.07),.115,OAK)
    for a in (-span/2,span/2):
        for sign in (-1,1):
            for j in range(3):
                t,s = j/3,(j+1)/3
                p,q = point(a,sign*run*t,height(a,t)),point(a,sign*run*s,height(a,s))
                mesh.beam((p[0],p[1],p[2]-.083),(q[0],q[1],q[2]-.083),.155,BLUE)
                mesh.beam(p,q,.074,IVORY)
    count = math.ceil(span/.48)
    for i in range(count):
        a,b = -span/2+i*span/count, -span/2+(i+1)*span/count+.012
        arch = [(math.cos(t*math.pi/8)*r, math.sin(t*math.pi/8)*r*.92)
                for r,ts in ((.14,range(9)),(.10,reversed(range(9)))) for t in ts]
        mesh.rings([[point(u,k,height(u,0)+.022+h) for k,h in arch] for u in (a,b)],LIGHT)


def gabled_shell(mesh):
    mesh.box((0,.12,.26),(5.62,3.96,.52),STONE,.085)
    mesh.box((0,.12,1.82),(5.52,3.86,2.72),CREAM,.028)
    profile = [(-1.81,3.18),(.12,5.15),(2.05,3.18)]
    mesh.prism([(-2.76,y,z) for y,z in profile],(5.52,0,0),CREAM)
    mesh.box((-.99,-1.79,.27),(2.63,1.55,.54),STONE,.065)
    mesh.box((-.99,-1.79,1.80),(2.55,1.48,2.63),IVORY)
    mesh.prism([(-2.265,-2.53,3.115),(-.99,-2.53,4.47),(.285,-2.53,3.115)],
               (0,2.24,0),IVORY)
    roof(mesh,(0,.12),6.23,2.37,2.88,5.31)
    roof(mesh,(-.99,-1.395),2.88,1.52,2.94,4.72,cross=True,courses=5)
    # Inset limestone courses at the plinth, with alternating running bond.
    for side,x,y,width in [(0,-.99,-2.57,2.60),(1,2.82,.12,3.89),
                            (2,0,2.105,5.58),(3,-2.82,.12,3.89),(0,1.54,-1.865,2.52)]:
        face=Wall(mesh,x,y,side)
        for j in range(2):
            left=-width/2
            k=0
            while left<width/2-.02:
                w=min(.84 if (k+j)%3 else .49,width/2-left)
                face.box(left+w*.5,0,.13+.245*j,w-.014,.052,.225,
                         SAND if (k+side+j)%5==0 else STONE,.016)
                left+=w
                k+=1
        face.box(0,.02,.52,width+.04,.115,.095,SAND)


def sash(face,u,z,w,h, shutters=False):
    """Flared lintel and mortised window frame around four honey panes."""
    face.box(u,.035,z,w+.20,.14,h+.19,DARK)
    face.box(u,.108,z,w,.04,h,GLASS)
    # Two quiet flecks of reflected sky break the large uninterrupted upper sash.
    for shift, length, thickness in [(0,.22,.018),(.085,.12,.011)]:
        start = u+w*(-.39+shift)
        bottom = z+h*(.26+shift*.3)
        face.panel([(start,bottom),(start+w*length,bottom+h*length*.51),
                    (start+w*(length-.04),bottom+h*(length*.51+thickness)),
                    (start+w*.025,bottom+h*thickness)],.131,.003,"MAT_Flower_Linen")
    for edge in [-1,1]:
        face.box(u+edge*(w+.066)/2,.146,z,.067,.078,h+.12,IVORY)
        face.box(u,.145,z+edge*(h+.06)/2,w+.08,.08,.063,IVORY)
    face.box(u,.15,z,.046,.06,h,IVORY)
    face.box(u,.15,z+.12*h,w,.065,.047,IVORY)
    face.box(u,.12,z-h*.5-.095,w+.34,.34,.095,OAK)
    face.box(u,.08,z+h*.5+.13,w+.30,.23,.1,BLUE)
    if shutters:
        for side in (-1,1):
            x = u+side*(w*.5+.28)
            face.box(x,.063,z,.31,.105,h+.09,BLUE)
            for i in range(5):
                face.box(x,.135,z-h*.36+i*h*.18,.263,.065,.084,GREEN)


def medallion(face,u,z,r):
    mesh = face.mesh
    for d,rad,mat in [(.10,r+.095,BLUE),(.17,r+.045,IVORY),(.185,r,GLASS)]:
        mesh.rod(face.at(u,0,z),face.at(u,d,z),rad,mat,16,phase=math.pi/16)
    face.beam((u-r,.21,z),(u+r,.21,z),.052,IVORY)
    face.beam((u,.21,z-r),(u,.21,z+r),.052,IVORY)


def arch_door(face,u):
    floor, radius, spring = .38,.565,1.94
    arch = [(u-radius,floor),(u+radius,floor)]
    arch += [(u+radius*math.cos(t*math.pi/20),spring+radius*math.sin(t*math.pi/20)) for t in range(21)]
    face.panel(arch,0,.11,DARK)
    for i in range(7):
        x = -radius+.04+(2*radius-.08)*i/7
        w = (2*radius-.08)/7-.009
        face.panel([(u+x,floor+.03),(u+x+w,floor+.03),(u+x+w,spring+.03),(u+x,spring+.03)],.11,.039,BLUE)
    face.panel([(u+math.cos(t*math.pi/16)*(radius-.045),spring+math.sin(t*math.pi/16)*(radius-.045))
                for t in range(17)],.12,.05,GLASS)
    face.box(u,.17,spring+.012,1.10,.075,.09,GREEN)
    for t in (.23,.50,.77):
        face.beam((u,.19,spring),(u+.49*math.cos(t*math.pi),.19,spring+.49*math.sin(t*math.pi)),.027,IVORY)
    for i in range(11):
        angles = [math.pi*(i+.03)/11,math.pi*(i+.97)/11]
        face.panel([(u+r*math.cos(a),spring+r*math.sin(a))
                    for r,ts in [(radius+.013,angles),(radius+.155,list(reversed(angles)))] for a in ts],
                   .07,.14, SAND if i%3 else IVORY)
    for i in (-1,1):
        face.box(u+i*.65,.12,(spring+floor)*.5,.145,.16,spring-floor,IVORY)
    for z in (.63,1.65):
        face.box(u,.17,z,1.00,.065,.080,GREEN)
    face.mesh.rod(face.at(u+.32,.17,1.14),face.at(u+.32,.245,1.14),.047,BRASS)


def fenestration(mesh):
    bow = Wall(mesh,-.99,-2.53,0)
    sash(bow,0,1.68,1.09,1.14,True)
    medallion(bow,0,3.52,.284)
    bow.box(0,.037,2.84,2.55,.15,.14,BLUE)
    for i in (-1,1):
        bow.beam((i*.99,.06,2.93),(i*.54,.06,3.63),.086,GREEN)
        bow.box(i*1.19,.035,1.68,.12,.14,2.23,BLUE)
    front = Wall(mesh,0,-1.81,0)
    arch_door(front,1.37)
    for side,x in [(1,2.76),(3,-2.76)]:
        face = Wall(mesh,x,.12,side)
        sash(face,-.74,1.65,.74,1.08)
        sash(face,.80,1.68,.73,1.03)
        face.box(0,.061,3.09,3.78,.14,.135,BLUE)
        medallion(face,0,3.78,.34)
        for i in (-1,1):
            face.beam((i*1.19,.07,3.17),(i*.69,.07,3.84),.116,OAK)
    rear = Wall(mesh,0,2.05,2)
    sash(rear,-1.52,1.70,1.0,.99,True)
    sash(rear,1.44,1.74,1.1,1.02,True)
    rear.box(0,.04,2.95,5.52,.16,.16,BLUE)


def canopy_and_steps(mesh):
    """Striped linen canopy secured to two sea-green timber columns."""
    left,right = .42,2.55
    for k in range(9):
        x1,x2=left+(right-left)*k/9,left+(right-left)*(k+1)/9
        mat = IVORY if k%2==0 else GREEN
        top=[(-1.83,2.85),(-2.17,2.66),(-2.52,2.58),(-2.91,2.54)]
        for (a,b),(c,d) in zip(top,top[1:]):
            mesh.prism([(x1,a,b),(x2,a,b),(x2,c,d),(x1,c,d)],(0,0,-.028),mat)
        mesh.prism([(x1,-2.91,2.55),(x2,-2.91,2.55),(x2,-2.91,2.425),
                    ((x1+x2)/2,-2.91,2.387),(x1,-2.91,2.425)],(0,-.029,0),mat)
    mesh.box((1.49,-2.89,2.50),(2.28,.10,.10),OAK)
    for x in (.46,2.51):
        mesh.box((x,-2.84,1.45),(.10,.12,2.13),BLUE)
        mesh.box((x,-2.84,.51),(.17,.18,.23),SAND)
        mesh.beam((x,-2.84,2.10),(x,-2.53,2.53),.08,OAK)
    mesh.box((1.47,-2.37,.195),(2.33,1.20,.39),STONE,.045)
    mesh.box((1.47,-2.37,.382),(2.44,1.29,.072),SAND)
    mesh.box((1.43,-3.12,.092),(1.44,.38,.184),STONE,.033)
    mesh.box((1.43,-3.10,.176),(1.46,.40,.047),SAND)


def chimney(mesh):
    x,y=1.74,.71
    def course(z,w,d,dx=0):
        return [(x+dx+u*w/2,y+v*d/2,z) for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    mesh.rings([course(3.90,.80,.73),course(5.05,.79,.71),course(5.53,.55,.58,-.10),
                course(5.91,.57,.58,-.12)],IVORY)
    for z,w,d,h,mat in [(5.79,.65,.64,.105,SAND),(5.91,.76,.72,.14,STONE)]:
        mesh.box((x-.12,y,z),(w,d,h),mat)
    for i in (-1,1):
        cx=x-.12+i*.166
        for a,b,ra,rb,mat in [(5.96,6.21,.125,.106,CLAY),(6.21,6.27,.135,.141,LIGHT)]:
            mesh.rod((cx,y,a),(cx,y,b),ra,mat,10,tip=rb)
        mesh.rod((cx,y,6.268),(cx,y,6.272),.092,DARK,10)
    for u,z in [(-.20,5.17),(.11,5.29),(-.11,5.62)]:
        mesh.box((x+u-.06,y-.331,z),(.19,.045,.082),SAND)


def sill_garden(mesh):
    # Narrow split-oak window box, fleshy wind-tolerant succulent rosettes and sea thrift.
    mesh.box((-.99,-2.78,.96),(1.37,.32,.26),OAK,.032)
    for x in (-1.46,-.53):
        mesh.box((x,-2.78,.956),(.052,.329,.27),IRON)
        mesh.beam((x,-2.54,.62),(x,-2.83,.84),.065,BLUE)
    rng=random.Random(481)
    for j in range(13):
        x=-1.58+j*.097
        y=-2.79+rng.uniform(-.065,.07)
        for i in range(6):
            angle=i*math.tau/6+rng.uniform(-.3,.3)
            dx,dy=math.cos(angle),math.sin(angle)
            r=rng.uniform(.06,.14)
            h=rng.uniform(.09,.19)
            mesh.prism([(x,y,1.07),(x+dx*r*.58-dy*.031,y+dy*r*.58+dx*.031,1.08+h*.65),
                        (x+dx*r,y+dy*r,1.07+h),(x+dx*r*.58+dy*.031,y+dy*r*.58-dx*.031,1.08+h*.65)],
                       (0,0,-.012),LEAF)
        if j%3!=0:
            height=rng.uniform(.17,.24)
            mesh.rod((x,y,1.07),(x+.035,y,1.07+height),.012,LEAF,5)
            mesh.rod((x+.035,y,1.05+height),(x+.035,y,1.1+height),.048,BUD,7,tip=.030)


def sailmakers_mark(mesh):
    # A brass cutter on the wind vane identifies the cottage from across the road.
    x,y=-.99,-2.64
    mesh.rod((x,y,4.72),(x,y,5.29),.028,IRON)
    mesh.rod((x,y,4.91),(x,y,4.985),.054,BRASS,10,tip=.031)
    face=Wall(mesh,x,y,0)
    face.panel([(-.265,5.135),(.255,5.135),(.155,5.050),(-.16,5.056)],0,.03,BRASS)
    face.beam((-.035,0,5.13),(-.035,0,5.52),.023,IRON)
    face.panel([(-.025,5.48),(.193,5.174),(-.025,5.174)],0,.024,BRASS)
    face.panel([(-.065,5.42),(-.215,5.173),(-.065,5.173)],0,.022,BRASS)
    # Small wall-mounted deck lantern alongside the door.
    face=Wall(mesh,2.27,-1.81,0)
    face.box(0,.05,1.97,.13,.095,.27,IRON)
    face.beam((0,.08,2.04),(0,.31,2.04),.047,IRON)
    base=face.at(0,.30,1.78)
    for z0,z1,r0,r1,mat in [(1.66,1.71,.069,.11,BLUE),(1.71,1.92,.10,.13,GLASS),
                             (1.92,1.96,.155,.105,IRON),(1.96,2.02,.105,.032,BRASS)]:
        mesh.rod((base[0],base[1],z0),(base[0],base[1],z1),r0,mat,6,tip=r1)
    for i in range(6):
        c,s=math.cos(i*math.tau/6),math.sin(i*math.tau/6)
        mesh.rod((base[0]+.097*c,base[1]+.097*s,1.71),
                 (base[0]+.127*c,base[1]+.127*s,1.92),.011,IRON,5)


def build():
    for label,make in [("Cottage_shell_and_pantiles",gabled_shell),("Saltpaint_joinery",fenestration),
                       ("Linen_porch",canopy_and_steps),("Twin_flue",chimney),("Sea_thrift",sill_garden),
                       ("Sailmakers_mark",sailmakers_mark)]:
        part=Assembly(label, sea_glaze=True)
        make(part)
        part.finish()
