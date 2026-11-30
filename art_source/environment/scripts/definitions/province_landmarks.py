"""Six silhouettes drawn specifically for the approaches to the expedition sites."""
import math
import random
from pigment_mesh import Piece

ASSETS = {
    "ENV_Ridge_Glassfall_01": "nature/rocks",
    "ENV_Arch_SurfGate_01": "nature/rocks",
    "ENV_Crater_CinderOrgan_01": "nature/rocks",
    "ENV_Mesa_WindSail_01": "nature/rocks",
    "ENV_Ruin_BellCauseway_01": "architecture/small_structures",
    "ENV_Tree_CathedralFig_01": "nature/trees",
}
TAU = math.tau


def beds(mesh,x,y,levels,swatches,sides=12,phase=0):
    """A continuous geological section. Jagged strata share their seam vertices."""
    rings=[]
    for height,width,depth,lean in levels:
        rim=[]
        for i in range(sides):
            a=TAU*i/sides+phase
            r=1+.11*math.sin(3*a+.5)+.075*math.cos(5*a)
            rim.append((x+lean+width*r*math.cos(a),y+depth*r*math.sin(a),
                        height+.09*depth*math.sin(2*a+.4)))
        rings.append(rim)
    # One closed shell, coloured by exposure and by bed.
    start=len(mesh.colors)
    mesh.skin(rings,swatches[0])
    from pigment_mesh import linear
    for k in range(len(levels)-1):
        color=swatches[k % len(swatches)]
        dye=[linear(int(color[j:j+2],16)) for j in (0,2,4)]
        for i in range(sides):
            weight=.92+.077*(.5+.5*math.cos(TAU*i/sides+phase))
            mesh.colors[start+1+k*sides+i]=tuple(c*weight for c in dye)+(1,)
    mesh.colors[-1]=mesh.colors[-2]


def glassfall(mesh,rng):
    for i,(x,y,h,w) in enumerate([(-3.6,.4,3.8,1.7),(-2.1,.6,6.5,1.65),
             (-.2,1.3,8.15,1.70),(1.6,1.2,7.1,1.4),(2.95,.22,4.2,1.48),
             (.5,-.76,3.38,1.5),(-1.35,-1.32,2.4,1.38)]):
        beds(mesh,x,y,[(-.4,w,w*.8,0),(.26*h,w*.92,w*.86,.18),
             (.52*h,w*.78,w*.66,.53),(.78*h,w*.62,w*.50,.95),
             (.86*h,w*.63,w*.56,1.1),(h,w*.13,w*.17,1.34)],
             ["6e889a","6da7ae","91c5c4","c7ddd5","ecede1"],7,i*.32)
        for j in range(4):
            a=TAU*j/4
            p=(x+.96+w*.53*math.cos(a),y+w*.48*math.sin(a),h*.83)
            mesh.stroke([p,(p[0]+.05,p[1],p[2]-.35),(p[0]+.16,p[1],p[2]-.65-rng.random())],
                        [.15,.12,.012],"b8d6d5",6)


def surf_gate(mesh,rng):
    # Continuous asymmetric sandstone arch, with surf-polished feet and a turf crest.
    n=23
    rings=[]
    for i in range(n):
        t=i/(n-1); a=math.pi*t
        x=-6.35*math.cos(a); z=4.7*math.sin(a)-.68
        weight=.65+.64*(abs(2*t-1)**1.7)+.28*math.sin(a*3.4)**2
        ring=[]
        for j in range(10):
            b=TAU*j/10
            radial=weight*(1+.10*math.sin(3*b+a))
            ring.append((x-math.cos(a)*radial*math.cos(b),
                         1.5*math.sin(b)*radial+.55*math.sin(a*2),
                         z+math.sin(a)*1.45*radial*math.cos(b)))
        rings.append(ring)
    mesh.skin(rings,"aaa694")
    for x,y,h in [(-6.5,.5,2.9),(4.9,-.7,1.45),(6.55,.6,3.8),(-4.8,1.1,1.8)]:
        beds(mesh,x,y,[(-1,2,1.65,0),(.1,1.9,1.45,-.09),(.48*h,1.51,1.1,.13),
             (.82*h,1.31,1.2,.29),(h,1.02,.97,.42)],["576e76","849a98","b4aa92","9ba582"],9)
    for i in range(12):
        x=-3.6+i*.58
        z=4.7*math.sqrt(1-(x/6.35)**2)-.68
        mesh.egg((x,.13*math.sin(x),z+1.06),(.46,.53,.20),"8b9b7e",8)


def organ(mesh,rng):
    for i in range(30):
        a=i*2.39996
        r=.79*math.sqrt(i)
        x,y=r*math.cos(a),r*math.sin(a)
        h=1.2+5.5*math.exp(-r*r*.092)+.84*math.cos(a)
        w=.54+rng.random()*.19
        beds(mesh,x,y,[(-.65,w*1.35,w*1.20,0),(.24*h,w*1.06,w,.06),
             (.34*h,w,w*.96,.11),(.81*h,w*.92,w*.86,.17),
             (.85*h,w*.95,w*.89,.19),(h,w*.73,w*.74,.28)],
             ["514b5d","a17b70","676072","a58678","857b86"],6,a)


def wind_sail(mesh,rng):
    # Dip and flare the beds separately on two leeward fins.
    for x,y,h,s in [(-1.4,0,7.4,1),(2.2,.5,4.3,.68),(-3.8,-1.3,1.8,.50)]:
        beds(mesh,x,y,[(-.6,3.5*s,1.5*s,0),(.14*h,3.10*s,1.38*s,.15),
             (.39*h,1.98*s,.91*s,.69),(.51*h,1.16*s,.68*s,1.12),
             (.60*h,1.92*s,.98*s,1.33),(.66*h,2.04*s,.99*s,1.46),
             (.83*h,1.44*s,.86*s,1.86),(h,.50*s,.46*s,2.4)],
             ["ad7967","bd8e70","cd9d79","a87262","d2a579","e2b984","d8a579"],15,x*.12)


def causeway(mesh,rng):
    stone=["8c9e98","a0aaa0","acb3a2","91a39f"]
    for x in (-5.8,0,5.8):
        beds(mesh,x,0,[(-2,1.42,1.35,0),(.39,1.24,1.13,.06),
             (1.80,1.07,1.03,.09),(2.02,1.18,1.15,.09)],stone,8,.36)
    for mid in (-2.9,2.9):
        for j in range(13):
            if mid>0 and j in (5,6,7): continue
            a,b=(j+.025)*math.pi/13,(j+.975)*math.pi/13
            outer=3.30 if j==6 else 3.13
            loop=[(mid+math.cos(t)*r,-.82,1.35+math.sin(t)*r)
                  for r,t in [(2.40,a),(2.40,b),(outer,b),(outer,a)]]
            mesh.skin([loop,[(x,-y,z) for x,y,z in loop]],stone[(j+1)%4])
    for x in (-5.83,.03):
        mesh.loft([(x,0,1.96,.61,.62),(x,0,2.20,.63,.64),(x,0,3.65,.41,.44),
                   (x,0,3.91,.58,.54),(x,0,4.10,.43,.39)],"95a79e",8)
        mesh.egg((x,0,4.22),(.28,.27,.37),"9f9477",10)


def fig(mesh,rng):
    bark="776754"
    mesh.stroke([(0,0,-.35),(-.23,.22,1.82),(.14,.33,4.25),(.82,.24,6.96),(1.26,.12,9.3)],
                [1.17,.96,.79,.63,.19],bark,13)
    for j in range(11):
        a=j*TAU/11+.23
        dx,dy=math.cos(a),math.sin(a)
        mesh.stroke([(.51*dx,.51*dy,2.65),(dx,dy,.84),(2.24*dx,2.24*dy,.20),
                     (3.17*dx,3.17*dy,-.02)],[.39,.44,.25,.055],bark,8)
        radial=2.2+rng.random()*1.51
        tip=(dx*radial+.7,dy*radial,8.9+1.2*math.sin(2*a))
        mesh.stroke([(.27,.18,4.85+1.15*math.cos(a)),
                     (1.34*dx+.55,1.34*dy,6.49+.95*math.sin(2*a)),tip],
                    [.46,.34,.098],bark,9)
        mesh.egg(tip,(1.74,1.36,1.04),["6e9379","789b7c","648872"][j%3],11)
        mesh.egg((tip[0]+.31,tip[1]-.14,tip[2]+.61),(1.47,1.13,.57),"91ac82",11)
        if j%2:
            mesh.stroke([tip,(tip[0]-.26,tip[1]+.10,tip[2]-1.5),
                         (tip[0]-.4,tip[1]+.18,tip[2]-3.04)],[.086,.055,.014],"8f9773",6)


def build(asset):
    recipes=dict(zip(ASSETS,[glassfall,surf_gate,organ,wind_sail,causeway,fig]))
    mesh=Piece(asset.removeprefix("ENV_"))
    recipes[asset](mesh,random.Random(23031))
    mesh.finish()
