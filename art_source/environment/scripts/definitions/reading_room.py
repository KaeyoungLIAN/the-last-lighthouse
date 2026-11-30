"""Permanent fittings for the almanac reading room. The chart archive grew out of a boat shed."""
import math
from architecture_mesh import Assembly
from definitions.quayside import turned, tube, OAK, DARK, TEAL, IRON, BRASS, GLASS, CLOTH, RUST
from definitions.trade_goods import ellipsoid, MINT, BLUE, SAND, CLAY, LEAF, SAGE, WOOD, IVORY

ASSETS={
    "ENV_Interior_KeelRibs_01":"interiors/architectural_details",
    "ENV_Window_AtollGlass_01":"architecture/components",
    "ENV_Chair_Almanac_01":"props/furniture",
}
TAU=math.tau


def keel_ribs(m):
    # Side friezes and curved knees sit clear of the book spines, plaques and lamps.
    # At the spring of each arch the grain follows a keelson with a wedged scarf.
    for side in [-1,1]:
        for z,rad,mat in [(3.30,.069,DARK),(3.57,.24,TEAL),(3.81,.071,OAK),(3.87,.026,BRASS)]:
            m.box((side*5.52,0,z),(.19,10.74,rad),mat)
        for j in range(26):
            y=-5.19+j*.406
            x=side*5.416
            m.prism([(x,y-.11,3.56),(x,y-.008,3.63),(x,y+.11,3.56),
                         (x,y+.008,3.49)],(-side*.014,0,0),MINT if j%4 else BRASS)
        for y in [-4.62,-2.53,.0,2.54,4.63]:
            m.box((side*5.56,y,1.31),(.235,.21,2.62),OAK)
            m.box((side*5.52,y,.13),(.30,.33,.25),DARK)
            m.box((side*5.52,y,1.22),(.29,.28,.075),MINT)
            m.box((side*5.48,y,2.92),(.30,.22,.73),OAK)
            m.box((side*5.41,y,2.63),(.38,.34,.145),DARK)
            m.box((side*5.39,y,2.74),(.41,.35,.105),BRASS)
            pts=[]
            for i in range(14):
                t=i/13
                pts.append((side*(5.52-2.37*t),y,2.79+1.40*math.sin(t*math.pi*.50)))
            for i in range(13):
                a,b=pts[i],pts[i+1]
                # The laminated timbers have a deep web in section and contrasting brass plate.
                m.prism([(a[0],y-.115,a[2]),(b[0],y-.115,b[2]),
                         (b[0],y-.115,b[2]+.144),(a[0],y-.115,a[2]+.144)],(0,.23,0),OAK)
                m.prism([(a[0],y-.120,a[2]+.038),(b[0],y-.120,b[2]+.038),
                         (b[0],y-.120,b[2]+.056),(a[0],y-.120,a[2]+.056)],(0,-.009,0),BRASS)
            for j in [2,4,6,8,10]:
                x,_,z=pts[j]
                for sy in [-1,1]:
                    m.rod((x,y+sy*.114,z+.082),(x,y+sy*.138,z+.082),.022,DARK,8)
            m.beam((side*5.30,y,3.71),(side*4.91,y,3.54),.068,DARK)
    # A brass-lined blue coffer over each aisle is painted with eight-point stars.
    for x in [-3.27,0,3.27]:
        for j,(lo,hi) in enumerate([(-5.26,-4.79),(-4.48,-2.70),(-2.39,-.17),(.17,2.39),(2.71,4.48),(4.80,5.26)]):
            w=3.07 if x else 3.17
            y=(lo+hi)*.5
            m.box((x,y,4.286),(w,hi-lo,.063),BLUE)
            for xx in [-w*.46,w*.46]:
                m.box((x+xx,y,4.245),(.036,hi-lo-.13,.030),OAK)
            for yy in [lo+.084,hi-.084]:
                m.box((x,yy,4.245),(w*.925,.037,.029),OAK)
            if hi-lo<1.: continue
            for i in range(8):
                a=TAU*i/8
                c,s=math.cos(a),math.sin(a)
                rr=.27 if i%2==0 else .166
                for sign,mat in [(-1,BRASS),(1,SAND)]:
                    m.prism([(x,y,4.247),(x+c*rr,y+s*rr,4.247),
                             (x-sign*s*.044,y+sign*c*.044,4.247)],(0,0,-.008),mat)
            for k in range(2):
                for n in [-1,1]:
                    xx=x+n*(.84+k*.21)
                    yy=y+(-.44 if k else .32)
                    m.rod((xx,yy,4.25),(xx,yy,4.236),.034 if k else .023,BRASS,6)


def pane(m,coords,depth,paint):
    m.prism([(x,-depth,z) for x,z in coords],(0,-.017,0),paint)


def atoll_window(m):
    # The window depicts glazed islands and a tower
    # silhouetted against a low sun are cut from the same panes as the village roofs.
    edge=1.00
    def arch(rad,bottom,spring):
        ring=[(-rad,bottom),(rad,bottom),(rad,spring)]
        return ring+[(math.cos(j*math.pi/22)*rad,spring+math.sin(j*math.pi/22)*rad) for j in range(1,23)]
    pane(m,arch(edge,-.80,.18),.025,DARK)
    pane(m,arch(.925,-.738,.18),.072,MINT)
    pane(m,arch(.842,-.667,.18),.105,BLUE)
    for band,mat in enumerate([TEAL,MINT,TEAL]):
        lo=-.644+band*.132
        pts=[(-.827,lo),(.827,lo)]+[(.827-i*.1654,lo+.146+.046*math.sin(i*.93+band*1.5)) for i in range(11)]
        pane(m,pts,.14+band*.011,mat)
    pane(m,[(-.826,-.20),(-.71,.08),(-.53,.21),(-.36,.18),(-.22,.30),(-.08,.20),(.17,-.025),
        (.33,-.09),(.49,.03),(.61,-.025),(.82,-.18),(.82,-.32),(-.826,-.31)],.143,SAGE)
    ellipsoid(m,(.32,-.144,.375),(.238,.019,.238),GLASS,18)
    pane(m,[(-.425,-.052),(-.38,.395),(-.272,.395),(-.222,.047)],.177,CLOTH)
    pane(m,[(-.40,.390),(-.39,.51),(-.257,.51),(-.251,.382)],.194,BRASS)
    pane(m,[(-.431,.509),(-.326,.621),(-.215,.509)],.198,CLAY)
    for n in [-.56,0,.56]:
        z=.18+math.sqrt(.83**2-n**2)
        m.rod((n,-.208,-.664),(n,-.208,z),.018,DARK,8)
    for z in [-.21,.13,.60]:
        half=.829 if z<.18 else math.sqrt(.829**2-(z-.18)**2)
        m.rod((-half,-.209,z),(half,-.209,z),.018,DARK,8)
    for r,mat,d in [(.955,OAK,.08),(.896,BRASS,.122),(.843,DARK,.145)]:
        contour=arch(r,-.667-(r-.843),.18)
        tube(m,[(x,-d,z) for x,z in contour+contour[:1]],.026,mat)
    m.box((0,-.122,-.819),(2.09,.32,.115),OAK)
    for x in [-.91,.91]:
        m.beam((x,0,-1.03),(x,-.24,-.844),.08,BRASS)


def almanac_chair(m):
    for x in [-.29,.29]:
        for y in [-.32,.29]:
            m.rod((x*1.14,y*1.13,0),(x,y,.51),.046,OAK,8,.061)
            turned(m,x*1.13,y*1.12,[(0,.055),(.045,.059),(.066,.041)],BRASS,8)
        m.beam((x,-.28,.21),(x,.27,.21),.043,DARK)
    m.box((0,0,.437),(.733,.70,.108),OAK,.049)
    m.box((0,-.032,.524),(.725,.67,.13),TEAL,.052)
    m.box((0,-.340,.524),(.64,.027,.022),MINT)
    for x in [-.34,.34]:
        m.beam((x,.27,.39),(x*1.12,.37,1.15),.086,OAK)
        m.rod((x,-.18,.47),(x*1.06,-.19,.733),.047,OAK,8,.036)
        m.rod((x*1.05,-.26,.74),(x*1.08,.31,.776),.048,OAK,8)
        ellipsoid(m,(x*1.05,-.263,.741),(.059,.055,.051),BRASS)
    outline=[(-.37,.646),(-.39,1.063),(-.325,1.168),(-.19,1.219),(0,1.243),
             (.19,1.219),(.325,1.168),(.39,1.063),(.37,.646)]
    m.prism([(x,.30,z) for x,z in outline],(0,.10,.018),OAK)
    m.prism([(x*.84,.28,.80+(z-.8)*.84) for x,z in outline],(0,-.025,0),TEAL)
    for z in [.82,.99]:
        for x in [-.17,.17]:
            ellipsoid(m,(x,.247,z),(.020,.015,.020),BRASS,7)
    diamond=[(0,1.063),(-.035,1.094),(0,1.139),(.036,1.094)]
    m.prism([(x,.248,z) for x,z in diamond],(0,-.013,0),BRASS)

def build(asset):
    name=asset.split("_")[2]
    m=Assembly(name,sea_glaze=name!="AtollGlass")
    {"KeelRibs":keel_ribs,"AtollGlass":atoll_window,"Almanac":almanac_chair}[name](m)
    m.finish()
