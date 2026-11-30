"""Species-specific silhouettes with rigid Walk pivots for the gameplay pose driver."""
from math import cos, sin, pi
from pigment_mesh import Piece

DARK="343749"
PEARL="ebd9b1"
GOLD="dcaa65"


def eyes(part, width, y, z, eye="292e38", size=.038):
    for side in (-1,1):
        part.egg((side*width,y,z),(size*.68,size,size),eye,8)
        part.egg((side*(width+.009),y+.008,z+.011),(size*.33,size*.32,size*.34),PEARL,7)


def legs(width, hip, front, back, color, foot, kind):
    for i,(side,y) in enumerate([(1,front),(-1,back),(-1,front),(1,back)]):
        p=Piece(f"Walk{i+1}",(side*width,y,hip))
        knee_y=y+(.09 if y==front else -.18)
        p.stroke([(side*width,y,hip),(side*(width+.03),knee_y,hip*.65),
                  (side*(width+.06),y-.05,hip*.30),(side*(width+.045),y+.01,.09)],
                 [.105 if kind!="stag" else .088,.083,.064,.052],color)
        p.egg((side*(width+.045),y+.06,.065),(.07,.13,.063),foot,9)
        p.finish()


# Height, chest width, body length, neck/head height, hide and underfur.
MAMMALS={
    "ram": (.77,.37,.63,1.25,"b7a494","e8dac5"),
    "stag": (.94,.29,.58,1.57,"987155","d7be91"),
    "hornbeast": (.72,.44,.67,1.12,"675767","bd7c62"),
    "sable": (.32,.17,.50,.52,"635e65","d8c7aa"),
    "hound": (.62,.26,.58,.91,"444259","7f819a"),
    "hare": (.29,.205,.32,.56,"cfa67a","eccea2"),
}


def mammal(kind):
    h,w,l,top,hide,ruff=MAMMALS[kind]
    p=Piece("Hide")
    p.egg((0,-.04,h+.08),(w,l,h*.38+.07),hide)
    p.egg((0,l*.50,h+.17),(w*.92,l*.53,h*.38),ruff)
    p.stroke([(0,l*.53,h+.12),(0,l*.70,(top+h)*.5+.10),(0,l*.84,top)],
             [w*.81,w*.67,w*.51],hide,11)
    hy=l*.87
    p.egg((0,hy,top),(w*.67,.215,.187),hide)
    p.egg((0,hy+.150,top-.063),(w*.49,.158,.092),ruff)
    p.egg((0,hy+.279,top-.042),(w*.37,.044,.048),DARK)
    eyes(p,w*.57,hy+.09,top+.038,size=.035 if kind=="hare" else .042)
    for s in (-1,1):
        ear=.38 if kind=="hare" else .17 if kind in ("hound","stag") else .103
        ear_tip=(s*(w*.62+.055),hy-.06,top+.09+ear)
        p.stroke([(s*w*.42,hy-.045,top+.06),(s*w*.62,hy-.068,top+.16),ear_tip],
                 [.073,.066,.011],hide,8)
        p.stroke([(s*w*.55,hy-.001,top+.14),ear_tip],[.032,.007],"ac8879",7)
        if kind=="ram":
            horn=[(s*(.22+.17*i/12),hy-.028+.23*sin(i*.415),
                   top+.13+.22*cos(i*.415)) for i in range(13)]
            p.stroke(horn,[.12*(1-i/16) for i in range(13)],"a48a69",10)
            for j in (2,4,6,8):
                p.stroke(horn[j:j+2],[.126*(1-j/16),.115*(1-j/16)],PEARL,10)
        if kind=="stag":
            horn=[(s*.12,hy,top+.10),(s*.28,hy-.09,top+.32),
                  (s*.48,hy-.20,top+.54),(s*.62,hy-.35,top+.74)]
            p.stroke(horn,[.073,.064,.044,.008],"b8a17a")
            for j in (1,2):
                x,y,z=horn[j]
                p.stroke([(x,y,z),(x+s*.066,y+.06,z+.15),(x+s*.072,y+.16,z+.29)],
                         [.044,.029,.005],PEARL)
        if kind=="hornbeast":
            p.stroke([(s*.16,hy,top+.07),(s*.35,hy+.10,top+.26),
                      (s*.32,hy+.22,top+.46),(s*.28,hy+.30,top+.61)],
                     [.123,.098,.052,.005],GOLD,7)
            for j in range(4):
                p.egg((s*w*.70,-.34+j*.19,h+.25),(.14,.19,.117),"9a6964",8)
    tail_lengths={"sable":.85,"hound":.59,"stag":.17,"hornbeast":.42,"hare":.13,"ram":.21}
    tail=tail_lengths[kind]
    p.stroke([(0,-l*.82,h+.11),(.03,-l-tail*.31,h+.06),
              (.105,-l-tail*.69,h+.17),(.16,-l-tail,h+.21)],[.113,.121,.091,.014],ruff)
    p.finish()
    legs(w*.64,h,l*.48,-l*.56,hide,DARK,kind)


def crab(kind):
    p=Piece("Carapace")
    big=kind=="hermit"
    shell, foot=("986957","b18d65") if big else ("467d80","b9906c") if kind=="shorecrab" else ("775968","b47865")
    p.egg((0,0,.39),(.43,.35,.24),shell,12)
    if big:
        for j in range(9):
            a=j*.61
            p.egg((.07*cos(a),-.10-.046*j,.64+.06*sin(a)+.027*j),
                  (.40-.031*j,.32-.025*j,.34-.025*j),("a58d78","b8a08a","938472")[j%3],12)
    for s in (-1,1):
        p.stroke([(s*.125,.20,.49),(s*.17,.28,.64)],[.036,.040],foot)
        p.egg((s*.17,.28,.655),(.045,.043,.048),DARK,8)
        for j in range(3):
            x=.31; y=-.22+j*.16
            leg=Piece(f"Walk{'L' if s<0 else 'R'}{j}",(s*x,y,.36))
            leg.stroke([(s*x,y,.36),(s*(.51+j*.024),y-.034,.44),
                        (s*(.68+j*.04),y-.09,.21),(s*(.78+j*.025),y-.12,.025)],
                       [.073,.080,.043,.008],foot)
            leg.finish()
        p.stroke([(s*.28,.15,.39),(s*.48,.28,.39),(s*.56,.47,.50)],
                 [.084,.092,.107],foot)
        p.egg((s*.57,.52,.55),(.145,.163,.115),shell)
        for off in (-1,1):
            p.stroke([(s*.57+off*.087,.56,.57),(s*.57+off*.086,.73,.61),
                      (s*.57+off*.023,.79,.64)],[.073,.049,.008],foot)
    p.finish()


def lizard(kind):
    p=Piece("Scales"); hide,crest=("84786c","cf9a77") if kind=="rocklizard" else ("77627b","dfad79")
    p.egg((0,-.02,.40),(.27,.56,.20),hide)
    p.egg((0,.50,.49),(.22,.265,.145),hide)
    p.egg((0,.655,.432),(.187,.20,.064),PEARL)
    eyes(p,.187,.575,.537)
    p.stroke([(0,-.37,.40),(.06,-.68,.37),(.16,-.93,.25),(.25,-1.21,.19),(.34,-1.47,.22)],
             [.18,.126,.075,.043,.006],hide,10)
    for j in range(9):
        y=-.70+j*.162
        z=.43+.19*sin((j+1)*pi/11)
        p.stroke([(0,y,z),(0,y-.067,z+.095+.061*sin(j*pi/9))],[.078,.006],crest,5)
    p.finish()
    legs(.205,.39,.31,-.37,hide,crest,kind)


def bird():
    p=Piece("Plumage")
    p.egg((0,-.045,.40),(.239,.34,.24),"c5c2b6")
    p.egg((0,.175,.60),(.153,.15,.171),"e9ded0")
    p.stroke([(0,.28,.59),(0,.393,.577)],[.056,.007],"aa947a",6)
    eyes(p,.121,.25,.634,size=.024)
    for i in range(-2,3):
        p.stroke([(i*.035,-.24,.42),(i*.060,-.42,.49),(i*.069,-.52,.56)],
                 [.072,.066,.014],("787983","a49989")[i%2])
    for s in (-1,1):
        p.egg((s*.196,-.044,.439),(.074,.268,.154),"96928c")
        for j in range(4):
            p.stroke([(s*.245,-.025,.477-j*.019),(s*.239,-.23+j*.023,.40-j*.014)],
                     [.018,.008],PEARL,6)
        leg=Piece(f"Walk{s+2}",(s*.097,0,.25))
        leg.stroke([(s*.097,0,.25),(s*.102,.02,.068),(s*.109,.124,.035)],[.033,.024,.012],"947a64")
        leg.finish()
    p.finish()


def fish(kind):
    p=Piece("Mantle")
    ray=kind=="ray"; dorsal=kind=="reefshark"
    w=.39 if ray else .19
    p.egg((0,.02,.49),(w,.60,.131 if ray else .215),"618b90" if not dorsal else "526678")
    p.egg((0,.16,.44),(w*.93,.42,.095),"d7cbaa")
    eyes(p,w*.76,.31,.56)
    p.stroke([(0,-.40,.47),(.02,-.63,.46),(.05,-.86,.50),(.11,-1.04,.55)],
             [.125,.081,.034,.007],"719192")
    for s in (-1,1):
        wing=Piece("WalkWing"+("L" if s<0 else "R"),(s*w*.70,.08,.49))
        if ray:
            wing.skin([[(s*.15,.47,.50),(s*.15,-.44,.46),(s*.15,-.11,.58)],
                       [(s*.60,.16,.54),(s*.60,-.47,.48),(s*.60,-.10,.58)],
                       [(s*.99,-.18,.67),(s*1.03,-.32,.66),(s*.99,-.26,.69)]],"658b91")
        else:
            wing.stroke([(s*.14,.12,.45),(s*.28,.01,.41),(s*.37,-.12,.395)],
                        [.073,.051,.006],"91aca4",5)
        wing.finish()
    for upper in (-1,1):
        p.stroke([(.04,-.62,.47),(.05,-.706,.47+upper*.135),
                  (.064,-.81,.47+upper*.203)],[.075,.063,.007],"83a39f",6)
    if dorsal:
        p.stroke([(0,-.02,.64),(0,-.12,.90),(0,-.20,1.04)],[.128,.072,.007],"526575",5)
    else:
        for j in range(7):
            p.egg((w*.91,-.28+j*.083,.50),(.012,.018,.014),PEARL,7)
    p.finish()


def scorpion():
    p=Piece("AmberShell")
    p.egg((0,.03,.36),(.32,.51,.20),"aa7855")
    tail=[(0,-.30,.37),(.04,-.61,.44),(.09,-.81,.65),(.08,-.85,.90),
          (.044,-.73,1.14),(0,-.51,1.22),(0,-.34,1.13),(0,-.32,.97)]
    p.stroke(tail,[.15,.13,.114,.097,.087,.077,.054,.009],"866257",10)
    for j, point in enumerate(tail[1:6]):
        r=.137-j*.012
        p.egg(point,(r,r,r*1.1),"c19261")
    eyes(p,.147,.433,.432)
    for s in (-1,1):
        p.stroke([(s*.19,.27,.36),(s*.41,.44,.36),(s*.47,.64,.41)],[.09,.103,.123],"b9885d")
        for o in (-1,1):
            p.stroke([(s*.47,.60,.42),(s*.47+o*.088,.78,.45),(s*.47+o*.039,.93,.49)],
                     [.068,.051,.006],"bf966b")
        for j in range(4):
            y=-.30+j*.155
            q=Piece(f"Walk{s+2}_{j}",(s*.23,y,.34))
            q.stroke([(s*.23,y,.34),(s*.46,y-.105,.37),(s*.63,y-.14,.031)],
                     [.055,.051,.009],"967058")
            q.finish()
    p.finish()


def sentinel(kind):
    p=Piece("TideReliquary")
    boss=kind=="archon"
    armor="50697c" if boss else "586e68"
    p.loft([(0,0,.71,.29,.20),(0,0,.86,.34,.22),(0,0,1.12,.27,.19),
            (0,0,1.61,.42,.27),(0,0,1.94,.48,.28),(0,0,2.07,.26,.19)],DARK,10)
    p.loft([(0,0,1.46,.31,.22),(0,.01,1.74,.48,.31),(0,0,1.94,.49,.3),
            (0,-.03,2.06,.33,.24)],armor,10)
    p.egg((0,.01,2.25),(.227,.194,.288),armor)
    p.loft([(0,-.004,2.105,.20,.17),(0,-.004,2.17,.237,.204)],GOLD,10)
    p.egg((0,.183,2.29),(.133,.036,.066),"90bfc1",8)
    for s in (-1,1):
        x=s*.43
        p.egg((x,0,1.94),(.243,.274,.185),armor)
        p.stroke([(x,0,1.93),(s*.57,.02,1.56),(s*.62,.12,1.25)],
                 [.147,.152,.096],DARK)
        p.egg((s*.61,.088,1.43),(.167,.164,.208),armor)
        p.egg((s*.62,.14,1.19),(.103,.124,.128),GOLD)
        if boss:
            p.stroke([(s*.15,0,2.41),(s*.29,-.018,2.62),(s*.33,-.08,2.84)],
                     [.087,.057,.007],GOLD,7)
        q=Piece("Walk"+("L" if s<0 else "R"),(s*.20,0,.88))
        q.stroke([(s*.20,0,.88),(s*.25,.04,.49),(s*.25,0,.16)],[.154,.145,.103],DARK)
        q.egg((s*.25,.016,.41),(.149,.151,.223),armor)
        q.egg((s*.25,.072,.128),(.162,.211,.125),armor)
        q.finish()
    p.finish()


def build(species):
    if species in MAMMALS: mammal(species)
    elif species in ("hermit","shorecrab","reefcrab"): crab(species)
    elif species in ("rocklizard","emberdrake"): lizard(species)
    elif species in ("trout","ray","reefshark"): fish(species)
    elif species in ("guardian","archon"): sentinel(species)
    elif species=="ptarmigan": bird()
    elif species=="scorpion": scorpion()
    else: raise ValueError(species)
