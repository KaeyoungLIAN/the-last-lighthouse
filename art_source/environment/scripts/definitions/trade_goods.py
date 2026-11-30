"""Greybay's walk-up shops. Front points down Blender Y. Each ID builds one batchable mesh."""
import math
import random
from architecture_mesh import Assembly
from definitions.quayside import turned, tube, OAK, DARK, TEAL, IRON, BRASS, IVORY, STONE, CLOTH, RUST, GLASS
from definitions.village_yards import basket, fish

SAGE="MAT_Leaves_Sage"
LEAF="MAT_Leaves_Laurel"
BLUE="MAT_Roof_Slate"
MINT="MAT_Wood_Seafoam"
CLAY="MAT_Roof_Terracotta"
WINE="MAT_Roof_Oxblood"
SUN="MAT_Roof_Sunbaked"
WOOD="MAT_Wood_Warm"
SAND="MAT_Stone_Sandstone"
TAU=math.tau

ASSETS={
    "ENV_Stall_OrchardCart_01":"architecture/shops",
    "ENV_Stand_BakersTrestle_01":"props/furniture",
    "ENV_Basket_HerringCreel_01":"harbor/fishing_equipment",
    "ENV_Crate_Citrus_01":"props/containers",
    "ENV_Trap_LobsterPot_01":"harbor/fishing_equipment",
    "ENV_Rack_NetFloats_01":"harbor/fishing_equipment",
    "ENV_Sign_HangingHerring_01":"props/decorations",
    "ENV_Trellis_SaltRose_01":"architecture/components",
    "ENV_Crate_Stoneware_01":"props/containers",
    "ENV_Shelf_MapPress_01":"props/furniture",
    "ENV_Stand_BeaconOptic_01":"props/tools",
    "ENV_Line_Sailcloth_01":"props/decorations",
    "ENV_Rack_Coopers_01":"props/tools",
    "ENV_Planter_Hydrangea_01":"props/decorations",
    "ENV_Chart_BoundFolios_01":"props/decorations",
    "ENV_Rack_StormLights_01":"props/lighting",
    "ENV_Bundle_SailBolts_01":"harbor/harbor_props",
    "ENV_Awning_ShellValance_01":"architecture/components",
    "ENV_Garland_PilotFlags_01":"props/decorations",
    "ENV_Chart_Archipelago_01":"props/decorations",
    "ENV_Instrument_Armillary_01":"props/tools",
}


def ellipsoid(m,center,radii,paint,n=8):
    x,y,z=center
    rx,ry,rz=radii
    m.rings([[(x+rx*r*math.cos(i*TAU/n+.12*j),y+ry*r*math.sin(i*TAU/n+.12*j),z+h*rz)
              for i in range(n)] for j,(h,r) in enumerate([(-.99,.12),(-.58,.79),(.11,1),(.74,.69),(.99,.13)])],paint)


def loop(m,x,y,z,r,stroke,paint,plane="xz",n=14):
    pts=[]
    for j in range(n+1):
        a=r*math.cos(j*TAU/n)
        b=r*math.sin(j*TAU/n)
        pts.append((x+a,y,z+b) if plane=="xz" else ((x,y+a,z+b) if plane=="yz" else (x+a,y+b,z)))
    tube(m,pts,stroke,paint)


def planked(m,x,y,z,w,d,h):
    # Slat sides leave thin glimpses of the packed goods.
    m.box((x,y,z+.032),(w,d,.064),OAK)
    for sx in [-1,1]:
        for sy in [-1,1]:
            m.box((x+sx*(w*.5-.047),y+sy*(d*.5-.042),z+h*.49),(.074,.071,h*.98),DARK)
    for row in range(2):
        level=z+h*(.30+.47*row)
        for sign in [-1,1]:
            m.box((x,y+sign*d*.5,level),(w,.043,h*.38),OAK)
            m.box((x+sign*w*.5,y,level),(.042,d,h*.38),WOOD)


def citrus(m,x=0,y=0,z=0):
    planked(m,x,y,z,.79,.59,.29)
    for j in range(3):
        for i in range(4):
            a=x-.27+i*.177+.012*math.sin(i+j)
            b=y-.17+j*.169
            h=z+.296+.031*math.sin(i*2+j)
            ellipsoid(m,(a,b,h),(.09,.086,.094),[SUN,RUST,BRASS][(i+2*j)%3])
            if (i+j)%2==0:
                m.rod((a,b,h+.066),(a+.015,b,h+.122),.009,DARK,5)
                m.prism([(a,b,h+.109),(a+.042,b-.017,h+.13),(a+.078,b+.01,h+.124),
                         (a+.044,b+.027,h+.11)],(0,0,-.008),LEAF)


def herring(m):
    basket(m,0,0,.01,.34)
    for i in range(4):
        fish(m,-.135+i*.104,-.01+math.sin(i)*.05,.50,.54,1.42+.15*i)
    # Two bent willow handles.
    for side in [-1,1]:
        pts=[(.14*math.cos(a),side*(.27+.04*math.sin(a)),.435+.12*math.sin(a))
             for a in [j*math.pi/10 for j in range(11)]]
        tube(m,pts,.020,OAK)


def jar(m,x,y,z,r,h,glaze):
    profile=[(0,.55),(.08,.61),(.17,.81),(.43,1),(.63,.94),(.79,.59),(.86,.44),(.94,.44),(.95,.56),(1,.57)]
    turned(m,x,y,[(z+a*h,b*r) for a,b in profile],glaze,12)
    turned(m,x,y,[(z+h*.56,r*.979),(z+h*.60,r*.960)],CLOTH,12)
    turned(m,x,y,[(z+h,r*.40),(z+h+.002,r*.39)],DARK,12)
    for side in [-1,1]:
        tube(m,[(x+side*r*.52,y,z+.85*h),(x+side*r*1.17,y,z+.81*h),
                (x+side*r*1.21,y,z+.68*h),(x+side*r*.94,y,z+.57*h)],r*.09,glaze)


def pottery(m):
    planked(m,0,0,0,.92,.65,.24)
    jar(m,-.21,.05,.068,.189,.518,TEAL)
    jar(m,.17,.082,.066,.161,.432,CLAY)
    jar(m,.02,-.119,.073,.113,.316,MINT)


def wheel(m,x,y,z,r):
    loop(m,x,y,z,r,.038,IRON,"yz",18)
    loop(m,x,y,z,r-.043,.036,OAK,"yz",18)
    m.rod((x-.066,y,z),(x+.066,y,z),.074,BRASS)
    for j in range(9):
        a=j*TAU/9
        m.rod((x,y,z),(x,y+(r-.046)*math.cos(a),z+(r-.046)*math.sin(a)),.023,TEAL,5)


def orchard(m):
    for x in [-.54,.54]:
        wheel(m,x,.08,.473,.457)
    m.rod((-.62,.08,.48),(.62,.08,.48),.056,IRON)
    for x in [-.32,.32]:
        m.beam((x,-.91,.06),(x,-.58,.65),.078,DARK)
        m.beam((x,-1.02,.81),(x,.88,.60),.085,OAK)
    m.box((0,0,.66),(1.02,1.62,.19),TEAL)
    for x in [-.50,.50]:
        m.box((x,0,.768),(.06,1.64,.15),MINT)
    citrus(m,0,-.34,.74)
    citrus(m,0,.34,.74)
    x,y=.16,.38
    m.rod((x,y,.64),(x+.04,y,2.48),.049,WOOD)
    for i in range(10):
        a,b=i*TAU/10,(i+1)*TAU/10
        mid=(a+b)/2
        mat=(RUST,CLOTH,CLAY,CLOTH,CLAY)[i%5]
        def pt(t,r,h): return (x+.04+r*math.cos(t),y+r*math.sin(t),h)
        m.prism([pt(a,.075,2.52),pt(b,.075,2.52),pt(b,.65,2.365),pt(mid,.686,2.363),pt(a,.65,2.365)],(0,0,-.012),mat)
        m.prism([pt(a,.65,2.367),pt(mid,.686,2.365),pt(b,.65,2.367),pt(b,1.00,2.11),
                 pt(mid,1.044,2.087),pt(a,1.00,2.11)],(0,0,-.015),mat)
        m.prism([pt(a,1.,2.11),pt(mid,1.044,2.087),pt(b,1.,2.11),pt(b,1.,2.03),
                 pt(mid,1.05,1.95),pt(a,1.,2.03)],(0,0,-.014),mat)
        m.rod(pt(a,.12,2.48),pt(a,.99,2.09),.012,OAK,5)
    turned(m,x+.04,y,[(2.50,.054),(2.56,.052),(2.60,.016)],BRASS,8)


def bread(m):
    for x in [-.73,.73]:
        for y in [-.26,.26]:
            m.beam((x,y,.02),(x*.90,y*.66,.78),.094,TEAL)
        m.box((x,0,.71),(.14,.65,.13),OAK)
    for j in range(4):
        m.box((0,-.247+j*.165,.81),(1.81,.156,.08),OAK)
    # A blue runner hangs over the counter front, embroidered with one cream line.
    m.box((.24,0,.856),(.66,.69,.018),BLUE)
    m.box((.24,-.342,.716),(.66,.026,.279),BLUE)
    m.box((.24,-.358,.627),(.66,.012,.019),CLOTH)
    for i in range(4):
        for j in range(2):
            x=-.64+.32*i+.045*j
            y=-.13+.23*j
            z=.934
            ellipsoid(m,(x,y,z),(.165,.096,.081),SAND if (i+j)%3 else SUN,9)
            for k in [-1,0,1]:
                m.rod((x+k*.055-.015,y-.025,z+.067),(x+k*.055+.016,y+.024,z+.074),.012,CLOTH,5)
    jar(m,.68,.10,.856,.085,.19,TEAL)


def crabpot(m):
    # Osiers follow the shell of the D-shaped pot; the funnel is left genuinely open.
    for x in [-.52,-.29,0,.28,.52]:
        pts=[(x,.35*math.cos(j*math.pi/12),.055+.43*math.sin(j*math.pi/12)) for j in range(13)]
        tube(m,pts,.023,OAK)
        m.rod((x,-.34,.045),(x,.34,.045),.022,DARK)
    for j in range(13):
        a=j*math.pi/12
        y,z=.35*math.cos(a),.056+.43*math.sin(a)
        m.rod((-.55,y,z),(.55,y,z),.015,WOOD,6)
    for x in [-.51,.51]:
        loop(m,x,0,.205,.128,.019,DARK,"yz",12)
        for i in range(9):
            a=i*TAU/9
            m.rod((x,.129*math.cos(a),.205+.129*math.sin(a)),(x*.62,.077*math.cos(a),.20+.077*math.sin(a)),.011,OAK,5)
            m.rod((x,.13*math.cos(a),.205+.13*math.sin(a)),(x,.327*math.cos(a),.211+.203*math.sin(a)),.011,OAK,5)
    tube(m,[(.23,.24,.35),(.27,.36,.21),(.42,.46,.028),(.55,.51,.031)],.013,DARK)
    ellipsoid(m,(.59,.53,.081),(.112,.079,.076),RUST)


def floats(m):
    for x in [-.99,.99]:
        m.beam((x,0,.025),(x,0,2.21),.10,TEAL)
        m.beam((x,.37,.04),(x,0,.59),.076,DARK)
    m.rod((-1.18,0,2.16),(1.18,0,2.16),.055,OAK)
    for i in range(8):
        x=-.85+.246*i
        top=1.50+.21*math.sin(i*1.73)
        m.rod((x,0,2.16),(x,-.025,top),.014,DARK,6)
        base=top-.47
        turned(m,x,-.025,[(base,.036),(base+.09,.077),(top-.14,.083),(top-.08,.057),(top,.032)],TEAL if i%2 else RUST,9)
        turned(m,x,-.025,[(base+.19,.085),(base+.265,.085)],CLOTH,9)
    m.rod((-.92,-.26,.015),(-.58,0,1.81),.030,OAK)
    m.prism([(-.92,-.29,.035),(-1.003,-.29,.10),(-.99,-.24,.37),(-.88,-.235,.49),(-.82,-.24,.38),(-.855,-.30,.10)],
            (0,.05,0),MINT)


def sign(m):
    # Wall plate at back, rectangular iron arm and two chains.
    m.box((0,.03,.83),(.15,.08,.75),TEAL)
    tube(m,[(0,0,.95),(0,-.23,1.17),(0,-.51,1.24),(0,-.96,1.21)],.032,IRON)
    tube(m,[(0,0,.68),(0,-.25,.85),(0,-.42,1.07),(0,-.47,1.21)],.019,BRASS)
    for y in [-.27,-.79]:
        m.rod((0,y,1.20),(0,y,.914),.014,IRON)
    silhouette=[(-.13,.61),(-.25,.73),(-.42,.85),(-.66,.834),(-.84,.742),(-1.0,.79),(-.97,.64),
                (-1.02,.50),(-.82,.555),(-.66,.48),(-.44,.465),(-.25,.55)]
    m.prism([(-.034,y,z) for y,z in silhouette],(.068,0,0),BRASS)
    for side in [-1,1]:
        ellipsoid(m,(side*.038,-.285,.674),(.012,.024,.024),DARK)
        for y in [-.43,-.53,-.63]:
            tube(m,[(side*.038,y,.745),(side*.044,y-.045,.666),(side*.036,y,.565)],.009,TEAL)


def leaves(m,x,y,z,a,r,paint):
    c,s=math.cos(a),math.sin(a)
    m.prism([(x,y,z),(x+c*r*.53-s*r*.28,y+s*r*.53+c*r*.28,z+r*.19),
             (x+c*r,y+s*r,z+r*.37),(x+c*r*.55+s*r*.27,y+s*r*.55-c*r*.27,z+r*.27)],(0,0,-.01),paint)


def flowers(m,x,y,z,r,paint):
    for j in range(5):
        a=j*TAU/5
        ellipsoid(m,(x+math.cos(a)*r*.47,y+math.sin(a)*r*.47,z+.012),(.047*r/.09,.047*r/.09,.033*r/.09),paint,6)
    ellipsoid(m,(x,y,z+.037),(.024,.024,.021),BRASS,6)


def trellis(m):
    for x in [-.76,.76]:
        m.box((x,0,.99),(.095,.104,1.98),OAK)
    for j in range(4):
        z=.18+j*.42
        m.box((0,0,z),(1.61,.057,.066),TEAL)
    for i in [-1,1]:
        m.beam((i*.75,-.012,.17),(-i*.75,-.012,1.72),.038,MINT)
    rng=random.Random(4275)
    for k in range(4):
        pts=[]
        for j in range(10):
            t=j/9
            x=-.73+k*.45+.20*math.sin(t*5+k)
            z=.02+t*(1.83+.21*math.sin(k))
            y=-.084-.071*math.sin(t*8+k)
            pts.append((x,y,z))
            if j:
                leaves(m,x,y,z,rng.uniform(-math.pi,math.pi),rng.uniform(.14,.24),SAGE if j%4==0 else LEAF)
                leaves(m,x,y,z,-1.2+j*.97,.162,LEAF)
            if j in [4,7,9]:
                flowers(m,x,y-.061,z+.052,.077,RUST if (k+j)%3 else CLOTH)
        tube(m,pts,.019,DARK)


def books(m,x,y,z,h,n=5):
    for i in range(n):
        width=.075+.02*(i%3)
        hh=h*(.76+.22*math.cos(i*2.03))
        mat=[TEAL,CLAY,BLUE,DARK,WINE][i%5]
        m.box((x+i*.10,y,z+hh/2),(width,.23,hh),mat,.007)
        for v in [.17,.76,.85]:
            m.box((x+i*.10,y-.119,z+hh*v),(width*.85,.009,.012),BRASS,.001)


def folios(m):
    for i in range(3):
        m.box((i*.024,0,i*.047+.026),(.46,.35,.04),[BLUE,TEAL,CLAY][i])
        m.box((i*.024+.005,-.172,i*.047+.026),(.42,.012,.023),CLOTH,.001)
    for side in [-1,1]:
        m.prism([(0,-.14,.188),(side*.18,-.13,.18),(side*.18,.14,.170),(0,.14,.187)],(0,0,-.018),IVORY)
        for j in range(4):
            m.beam((side*.026,-.07+j*.041,.189),(side*.142,-.07+j*.041,.181),.006,SAND)
    m.rod((.14,-.205,.045),(.32,-.04,.046),.013,BRASS,6)


def map_press(m):
    for x in [-.66,.66]:
        m.box((x,0,.74),(.116,.45,1.48),TEAL)
    for z in [.15,.69,1.40]:
        m.box((0,0,z),(1.45,.48,.08),OAK)
    m.box((0,.183,.79),(1.32,.075,1.21),DARK)
    books(m,-.51,-.01,.20,.417,7)
    for j in range(4):
        y=-.11+.09*j
        x=.34+.026*(j%2)
        m.rod((x-.185,y,.27+.047*(j%2)),(x+.185,y,.27+.047*(j%2)),.055,CLOTH,9)
    books(m,-.45,.01,.736,.52,4)
    jar(m,.37,-.017,.74,.125,.29,BLUE)
    m.rod((.40,0,1.00),(.46,-.027,1.31),.009,BRASS,5)
    m.box((0,0,1.47),(1.52,.54,.082),MINT)


def optic(m):
    for i in range(3):
        c,s=math.cos(i*TAU/3),math.sin(i*TAU/3)
        m.rod((.398*c,.398*s,.025),(.084*c,.084*s,.92),.036,OAK,7,.047)
        m.rod((.375*c,.375*s,.024),(.382*c,.382*s,.109),.043,BRASS)
    turned(m,0,0,[(.83,.12),(.94,.127),(.994,.075),(1.09,.095)],TEAL)
    for y in [-.099,.099]:
        m.beam((0,y,1.0),(0,y,1.27),.05,BRASS)
    for a,b,ra,rb,mat in [(-.47,-.22,.077,.084,TEAL),(-.22,.29,.097,.120,BRASS),(.29,.42,.142,.142,TEAL),
                           (-.53,-.47,.051,.051,BRASS),(.42,.435,.112,.112,GLASS)]:
        m.rod((a,0,1.24+a*.40),(b,0,1.24+b*.40),ra,mat,12,rb)
    loop(m,0,-.147,1.14,.079,.015,BRASS,"xz",10)


def linen(m):
    for side in [-1,1]:
        m.rod((side*1.79,0,.015),(side*1.84,0,2.25),.069,OAK,8,.045)
        m.rod((side*1.84,0,2.09),(side*1.84,0,2.162),.057,TEAL)
    pts=[(-1.85+j*.185,0,2.22-.18*math.sin(j*math.pi/20)) for j in range(21)]
    tube(m,pts,.015,DARK)
    for i,mat in enumerate([CLOTH,MINT,BLUE,RUST]):
        l=-1.58+i*.79
        width=.578 if i%2 else .71
        drop=.72+.24*(i%2)
        for j in range(4):
            x=l+j*width/4
            u=l+(j+1)*width/4
            def pt(a,t):
                z=2.194-.18*math.sin((a+1.85)/3.70*math.pi)
                return (a,-.052*math.cos(a*13)*t-.14*t,z-drop*t+.045*t*math.sin(a*9))
            for lo,hi,shade in [(0,.82,mat),(.82,.858,OAK if i==0 else CLOTH),(.858,1,mat)]:
                m.prism([pt(x,lo),pt(u,lo),pt(u,hi),pt(x,hi)],(0,.016,0),shade)
        for xx in [l+.046,l+width-.046]:
            m.rod((xx,-.019,pt(xx,0)[2]-.035),(xx,-.019,pt(xx,0)[2]+.05),.013,OAK,5)


def coopers(m):
    for x in [-.76,.76]:
        m.box((x,.09,.854),(.11,.13,1.71),DARK)
    for j in range(4):
        m.box((0,.103,1.07+j*.157),(1.55,.077,.14),OAK)
    m.box((0,-.16,.73),(1.70,.61,.099),TEAL)
    for x in [-.74,.74]:
        m.beam((x,-.37,0),(x,-.35,.69),.10,TEAL)
    for i,r in enumerate([.22,.152]):
        loop(m,-.47+i*.345,-.003,1.28,r,.022,IRON,"xz",18)
    for i in range(3):
        x=.145+i*.163
        m.rod((x,-.035,1.17),(x-.025,-.05,1.46),.023,WOOD,7)
        m.box((x-.025,-.05,1.47),(.146,.086,.094),IRON)
    m.box((-.35,-.14,.81),(.392,.105,.081),DARK)
    m.prism([(-.339,-.20,.833),(-.27,-.20,.93),(-.22,-.20,.932),(-.24,-.20,.826)],(0,.111,0),IRON)


def hydrangea(m):
    basket(m,0,0,.01,.295)
    rng=random.Random(66)
    for i in range(15):
        a=i*2.399
        x,y=math.cos(a)*rng.uniform(.08,.31),math.sin(a)*rng.uniform(.08,.31)
        h=rng.uniform(.56,.97)
        m.rod((x*.25,y*.25,.39),(x,y,h),.013,LEAF,5)
        leaves(m,x*.8,y*.8,h-.09,a,.176,SAGE if i%4 else LEAF)
        if i%2==0:
            for j in range(6):
                aa=j*TAU/6+.2*i
                ellipsoid(m,(x+.062*math.cos(aa),y+.062*math.sin(aa),h),(.060,.056,.052),[MINT,CLOTH,RUST][(i//2)%3],6)
            ellipsoid(m,(x,y,h+.04),(.075,.069,.062),CLOTH if i%4==0 else MINT,7)


def stormlights(m):
    for side in [-1,1]:
        m.box((side*.71,0,.98),(.082,.114,1.96),TEAL)
    m.box((0,0,1.89),(1.59,.121,.118),OAK)
    for j in range(4):
        x=-.515+j*.346
        top=1.71-.061*(j%3)
        loop(m,x,0,top+.076,.080,.012,BRASS,"xz",12)
        m.rod((x,0,top+.15),(x,0,1.85),.012,DARK)
        turned(m,x,0,[(top-.40,.061),(top-.37,.111),(top-.32,.108)],TEAL,8)
        turned(m,x,0,[(top-.33,.096),(top-.13,.117)],GLASS,8)
        turned(m,x,0,[(top-.14,.152),(top-.105,.142),(top-.036,.082),(top-.016,.046)],TEAL if j%2 else CLAY,8)
        for k in range(4):
            a=k*math.pi/2
            m.rod((x+.097*math.cos(a),.097*math.sin(a),top-.33),(x+.117*math.cos(a),.117*math.sin(a),top-.13),.009,BRASS,5)


def sailbolts(m):
    for j,mat in enumerate([CLOTH,MINT,RUST]):
        y=(-.153+j*.294) if j<2 else -.005
        z=.16 if j<2 else .395
        m.rod((-.47,y,z),(.47,y,z),.152,mat,13)
        m.rod((-.49,y,z),(-.471,y,z),.061,OAK,10)
        m.rod((.471,y,z),(.485,y,z),.056,OAK,10)
        for x in [-.27,.27]:
            m.rod((x,y,z),(x+.038,y,z),.158,DARK,13)


def shell_awning(m):
    for i in range(9):
        x0=-1.13+i*.251
        x1=x0+.251
        mat=CLOTH if i%4 in [0,3] else BLUE
        for j in range(4):
            def pt(x,k):
                t=k/4
                return (x,-.02-.73*t,.69-.34*t-.078*math.sin(t*math.pi))
            m.prism([pt(x0,j),pt(x1,j),pt(x1,j+1),pt(x0,j+1)],(0,0,-.018),mat)
        a,b=pt(x0,4),pt(x1,4)
        m.prism([a,b,(x1,-.75,.215),((x0+x1)*.5,-.75,.179),(x0,-.75,.215)],(0,-.016,0),mat)
    for x in [-1.03,1.03]:
        m.rod((x,0,.023),(x,-.74,.326),.031,BRASS)
        m.rod((x,0,.021),(x,0,.66),.033,TEAL)
    m.box((0,-.72,.348),(2.31,.076,.076),OAK)


def pennants(m):
    def rope(t):
        return (t*5-2.5,0,-.345*math.sin(t*math.pi))
    tube(m,[rope(j/18) for j in range(19)],.015,DARK)
    for i in range(9):
        l=.043+i*.105
        a,b=rope(l),rope(l+.077)
        code=[CLOTH,RUST,MINT,BLUE,BRASS][i%5]
        mid=(a[0]+b[0])*.5
        m.prism([a,b,(b[0]+.024,-.08,b[2]-.35),(mid+.027,-.075,a[2]-.27),(a[0]+.01,-.07,a[2]-.40)],(0,.015,0),code)
        if i%2==0:
            m.prism([(a[0]+.086,-.029,a[2]-.074),(a[0]+.244,-.029,a[2]-.083),
                     (a[0]+.249,-.05,a[2]-.159),(a[0]+.089,-.05,a[2]-.148)],(0,-.012,0),CLOTH if code!=CLOTH else RUST)


def archipelago(m):
    # Tapestry hung on two turned rods. A continuous island outline can be read
    # from across the room; soundings, rhumb lines and a compass reveal up close.
    m.box((0,0,0),(2.91,.048,1.81),BLUE)
    m.box((0,-.031,0),(2.76,.023,1.66),TEAL)
    for z in [-.895,.895]:
        m.rod((-1.53,0,z),(1.53,0,z),.048,OAK,10)
        for x in [-1.54,1.54]:
            ellipsoid(m,(x,0,z),(.073,.061,.075),BRASS)
    for j in range(-3,4):
        x=j*.31
        m.beam((x,-.047,-.744),(x,-.047,.75),.008,MINT)
    for j in range(-2,3):
        z=j*.22
        m.beam((-1.30,-.047,z),(1.29,-.047,z),.008,MINT)
    islands=[(-.84,.45,.35,.13),(-.23,.27,.32,.21),(.33,.02,.24,.34),(-.58,-.3,.23,.16),
             (-.09,-.50,.33,.12),(.83,.47,.27,.18),(.95,-.24,.23,.12),(-.92,-.10,.10,.07)]
    rnd=random.Random(40)
    for x,z,w,h in islands:
        outline=[]
        for i in range(17):
            a=TAU*i/17
            scale=rnd.uniform(.68,1.16)
            outline.append((x+math.cos(a)*w*scale,-.053,z+math.sin(a)*h*scale))
        m.prism(outline,(0,-.011,0),CLOTH)
        inner=[(x+(xx-x)*.79,-.066,z+(zz-z)*.72) for xx,y,zz in outline]
        m.prism(inner,(0,-.004,0),SAGE)
        ellipsoid(m,(x,-.080,z),(.027,.010,.026),CLAY,6)
    for (x,z,w,h),(xx,zz,_,__) in zip(islands[:6],islands[1:7]):
        for j in range(0,7,2):
            t=.05+j*.13
            u=t+.065
            m.beam((x+(xx-x)*t,-.082,z+(zz-z)*t),(x+(xx-x)*u,-.082,z+(zz-z)*u),.010,BRASS)
    cx,cz=.91,-.53
    loop(m,cx,-.068,cz,.19,.009,BRASS)
    for j in range(8):
        a=TAU*j/8
        span=.24 if j%2==0 else .134
        x,z=math.sin(a),math.cos(a)
        for sign,mat in [(-1,BRASS),(1,CLOTH)]:
            m.prism([(cx,-.082,cz),(cx+x*span,-.082,cz+z*span),(cx+sign*z*.038,-.082,cz-sign*x*.038)],(0,-.008,0),mat)
    for x in [-1.29,1.29]:
        for z in [-.73,.73]:
            ellipsoid(m,(x,-.069,z),(.024,.012,.024),BRASS,6)


def armillary(m):
    turned(m,0,0,[(.0,.29),(.045,.32),(.095,.30),(.16,.20),(.21,.12),(.36,.083),(.43,.12)],OAK,16)
    turned(m,0,0,[(.08,.29),(.106,.29)],BRASS,16)
    origin=.82
    for tilt,axis,r,mat in [(.0,0,.405,BRASS),(.6,.71,.335,TEAL),(-.81,1.8,.309,BRASS),(.18,1.40,.262,CLOTH)]:
        pts=[]
        for i in range(41):
            a=TAU*i/40
            x=math.sin(a)*r
            y=math.cos(a)*r*math.sin(tilt)
            z=math.cos(a)*r*math.cos(tilt)
            pts.append((x*math.cos(axis)-y*math.sin(axis),x*math.sin(axis)+y*math.cos(axis),origin+z))
        tube(m,pts,.018 if mat==BRASS else .024,mat)
    m.rod((-.185,.015,.510),(.18,-.025,1.137),.014,BRASS)
    ellipsoid(m,(0,0,origin),(.126,.126,.126),MINT,12)
    for z in [.418,1.22]:
        ellipsoid(m,(0,0,z),(.052,.052,.055),BRASS)


BUILDERS={
    "OrchardCart":orchard,"BakersTrestle":bread,"HerringCreel":herring,"Citrus":citrus,
    "LobsterPot":crabpot,"NetFloats":floats,"HangingHerring":sign,"SaltRose":trellis,
    "Stoneware":pottery,"MapPress":map_press,"BeaconOptic":optic,"Sailcloth":linen,
    "Coopers":coopers,"Hydrangea":hydrangea,"BoundFolios":folios,"StormLights":stormlights,
    "SailBolts":sailbolts,"ShellValance":shell_awning,"PilotFlags":pennants,
    "Archipelago":archipelago,"Armillary":armillary,
}


def build(asset):
    subtype=asset.split("_")[2]
    part=Assembly(subtype,sea_glaze=True)
    BUILDERS[subtype](part)
    part.finish()
