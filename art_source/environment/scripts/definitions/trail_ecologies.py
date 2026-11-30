"""Six separately placeable habitat pieces per region, from trail markers to loose seeds.

Contour pieces are open, irregular runs of material along an erosion line. The
ecology dresser conforms their independent ground pivots to the local grade.
"""
import math
from mathutils import Vector
from pigment_mesh import Piece, TAU

ASSETS = {
    "ENV_Trail_SnowSurvey_01": "nature/rocks",
    "ENV_Trail_OysterBank_01": "nature/coastal_plants",
    "ENV_Trail_ProspectorSeam_01": "nature/rocks",
    "ENV_Trail_CaravanWash_01": "nature/bushes",
    "ENV_Trail_ReedFishery_01": "nature/coastal_plants",
    "ENV_Trail_ResinGrove_01": "nature/bushes",
}

def gem(m, pos, w, d, h, paint, angle=0, n=5):
    x,y,z=pos
    m.loft([(x,y,z-.06*h,w*.72,d*.74),
            (x,y,z+.32*h,w,d),
            (x+.11*w,y-.07*d,z+h,w*.34,d*.29)],paint,n,angle)

def stick(m,a,b,r1,r2,col,n=5):
    m.stroke([a,b],[r1,r2],col,n)

def strip(m,root,end,width,col,side=None,fold=.16):
    p,q=Vector(root),Vector(end)
    delta=q-p
    s=Vector(side) if side else Vector((-delta.y,delta.x,0)).normalized()
    ridge=p.lerp(q,.56)+Vector((0,0,fold*width))
    rim=[p,ridge-s*width,q,ridge+s*width]
    m.skin([rim,[v-Vector((0,0,.008)) for v in rim]],col)

def board(m,a,b,width,thick,col):
    a,b=Vector(a),Vector(b)
    d=b-a
    side=Vector((-d.y,d.x,0)).normalized()*width*.5
    rim=[a-side,b-side,b+side,a+side]
    m.skin([rim,[p+Vector((0,0,thick)) for p in rim]],col)

def ledge(m,x,y,z,w,d,h,lower,upper,angle=0):
    # Split raw faces, half buried at the foot; offset top makes an undercut.
    ring=[]
    for j in range(6):
        a=angle+j*TAU/6
        e=1+.14*math.cos(j*2.2+x)
        ring.append(Vector((w*e*math.cos(a),d*e*math.sin(a),0)))
    p=Vector((x,y,z))
    low=[p+v*.88-Vector((0,0,.11)) for v in ring]
    mid=[p+v+Vector((0,0,h*(.48+.13*math.sin(k)))) for k,v in enumerate(ring)]
    top=[p+v*.81+Vector((w*.12,d*.05,h*(.86+.14*math.sin(k)))) for k,v in enumerate(ring)]
    m.skin([low,mid],lower)
    m.skin([mid,top],upper)

def snow(story,bed,plant,small):
    # Slate survey cairn, split stave and a short oxidized pennant; irregular seat.
    for j in range(5):
        ledge(story,.09*math.sin(j),.11*math.cos(j),.24*j,.87-.12*j,.63-.078*j,.31,
              "5c727b","9aaca9" if j!=4 else "dedfd1",j*.54)
    stick(story,(.57,.26,-.14),(.68,.17,2.35),.082,.052,"7d6d58",6)
    for z in [1.66,1.77,1.95]:
        stick(story,(.64,.19,z),(.65,.19,z+.045),.075,.075,"b9a68b")
    story.skin([[(.65,.18,1.83),(.67,.18,2.14),(1.24,.29,1.98),(1.49,.22,1.85)],
                [(.65,.19,1.83),(.67,.19,2.14),(1.24,.30,1.98),(1.49,.23,1.85)]],"b36851")
    # Pebble polygons alternate with lichen on a low frost-heaved ridge.
    for j in range(6):
        x=-2.1+j*.79
        ledge(bed,x,.23*math.sin(j*2),-.06,.45+.16*math.cos(j),.31,.20+.16*(j%3),
              "687f88",["8c9b97","adc0bd","b9c5be"][j%3],j*.31)
    for j in range(6):
        a=2.4*j
        p=(.08*math.cos(a),.04*math.sin(a),0)
        tip=(.48*math.cos(a),.37*math.sin(a),.16+.13*math.cos(a))
        stick(plant,p,tip,.025,.009,"776b57",4)
        gem(plant,tip,.20,.15,.11,["728f7b","8a9d7e","a9b19a"][j%3],a)
    for j in range(3):
        a=j*2.4
        gem(small,(.13*math.cos(a),.11*math.sin(a),.009),.10,.078,.055,
            ["9da7a5","657c80","aca88f"][j],a,4)

def tide(story,bed,plant,small):
    # A low wattle fish weir. Two distinct working bays and an open spill gap.
    for j in range(6):
        x=-1.62+j*.64
        stick(story,(x,.19*math.sin(j),-.30),(x+.11,.23*math.sin(j)+.09,.74+.28*math.cos(j)),.057,.046,"826f53")
    for k in range(5):
        z=.07+k*.128
        line=[(-1.62+j*.32,.19*math.sin(j*.5)+.07*(-1)**j,z+.07*math.cos(j*.86)) for j in range(11)]
        story.stroke(line,[.032]*len(line),["948668","776b50"][k%2],4)
    for j in range(8):
        x=-2.06+j*.60
        ledge(bed,x,.29*math.sin(j*1.7),-.042,.36+.08*math.cos(j),.30,.12,
              "586e6b","8a947e",j*.29)
        for k in range(2):
            gem(bed,(x+.09*k,.29*math.sin(j*1.7)+.08*k,.105),.14,.065,.071,
                ["958979","b9aa8f"][(k+j)%2],j*1.7+k,5)
    for j in range(6):
        a=j*2.4
        p=(.17*math.cos(a),.14*math.sin(a),0)
        mid=(.35*math.cos(a),.24*math.sin(a),.20+.15*math.cos(a*.9))
        fin=(.60*math.cos(a+.24),.49*math.sin(a+.24),.07)
        strip(plant,p,mid,.068,["778555","8d905b"][j%2])
        strip(plant,mid,fin,.070,"a19a66")
    # A murex shell plus a chipped mussel half. Raised cusps read in glancing light.
    gem(small,(-.05,0,.015),.17,.087,.097,"b7a187",.30)
    gem(small,(.12,.043,.016),.10,.059,.052,"6d7482",.86)
    for k in range(3):
        gem(small,(-.11+.056*k,.018,.063),.031,.025,.051,"c8b59b",k,4)

def volcano(story,bed,plant,small):
    # Half-buried sled runner, broken mineral-sorting tray, and exposed bronze hoop.
    for y in [-.55,.55]:
        story.stroke([(-1.64,y,.21),(-.80,y,.12),(.91,y,.12),(1.46,y,.37)],
                     [.092,.10,.09,.067],"6d534a",5)
    for j in range(6):
        x=-1.0+.41*j
        board(story,(x,-.64,.18),(x+.06,.61,.20+.046*math.sin(j)),.32,.078,["8b6950","9a785b"][j%2])
    for x in [-1.20,1.24]:
        board(story,(x,-.55,.24),(x,.58,.28),.13,.27,"655c56")
    for j in range(5):
        a=2.4*j
        gem(story,(.65*math.cos(a),.34*math.sin(a),.31),.20,.16,.19,
            ["7f797b","a98c69","bc9e70"][j%3],a)
    for j in range(7):
        x=-2.15+j*.68
        y=.29*math.sin(j*1.2)
        ledge(bed,x,y,-.045,.46,.29,.15+.22*abs(math.sin(j)), "554e55","786762",j*.71)
        if j%2==0:
            strip(bed,(x-.25,y,.13),(x+.26,y+.07,.25),.034,"b69465")
    for j in range(5):
        a=j*2.4
        x=.34*math.cos(a);y=.29*math.sin(a);h=.19+.18*(j%3)
        plant.loft([(x,y,-.06,.135,.096),(x+.039,y,h*.65,.12,.083),
                    (x+.10,y+.04,h,.037,.036)],["7f6a71","a38b72","8e7f83"][j%3],5,a)
    for j in range(4):
        a=j*2.40
        gem(small,(.14*math.cos(a),.12*math.sin(a),0),.12,.079,.073,
            ["6d5956","947258","6b6673","ac9166"][j],a,4)

def desert(story,bed,plant,small):
    # Stone-lined spring with a small shade frame and a fallen amphora.
    for j in range(8):
        a=j*TAU/8
        ledge(story,.78*math.cos(a),.61*math.sin(a),0,.32,.25,.30,"a47a60","c6a27c",a)
    for x in [-.84,.85]:
        stick(story,(x,.36,-.16),(x+.08,.31,1.47),.074,.047,"876c4e")
    stick(story,(-.9,.32,1.42),(1.04,.31,1.48),.055,.06,"936f50")
    for k in range(7):
        x=-.89+.27*k
        board(story,(x,.35,1.48),(x+.05,-.22,1.29+.09*math.sin(k)),.21,.026,
              ["aa9871","c1a679","9b8e6e"][k%3])
    story.loft([(1.08,-.43,.019,.12,.15),(1.09,-.43,.24,.27,.25),
                (1.11,-.43,.40,.17,.17),(1.12,-.43,.51,.13,.12)],"ba8064",9)
    for j in range(6):
        x=-2.12+j*.83;y=.27*math.sin(j*1.14)
        ledge(bed,x,y,-.048,.54,.32,.18+.19*math.cos(j)**2,"a0775c","c7966e",j*.34)
    for j in range(7):
        a=j*2.40
        end=(.46*math.cos(a),.40*math.sin(a),.27+.17*math.cos(j))
        stick(plant,(0,0,-.03),end,.018,.008,"947657",4)
        for k in range(2):
            b=a+(-1)**k*.7
            leaf=Vector(end)+Vector((.17*math.cos(b),.15*math.sin(b),.049))
            strip(plant,end,leaf,.063,["80977b","a4a386"][(j+k)%2])
        if j%2==0:gem(plant,end,.054,.049,.059,"b48b60",a)
    for k in range(3):
        a=2.4*k
        strip(small,(0,0,.012),(.21*math.cos(a),.20*math.sin(a),.12-.034*k),.054,
              ["a69975","bd9d6b","a38668"][k])

def lake(story,bed,plant,small):
    # Willow eel-pot: woven lozenges over sprung hoops; weighted base faces the water.
    for x,r in [(-.92,.25),(-.56,.47),(0,.50),(.64,.43),(.91,.18)]:
        points=[(x,r*math.cos(j*TAU/10),.39+r*.80*math.sin(j*TAU/10)) for j in range(11)]
        story.stroke(points,[.032]*11,"a79067",4)
    for j in range(9):
        a=j*TAU/9
        line=[]
        for x,r in [(-.93,.25),(-.56,.47),(0,.50),(.64,.43),(.91,.18)]:
            t=a+.19*x
            line.append((x,r*math.cos(t),.39+r*.80*math.sin(t)))
        story.stroke(line,[.022]*5,"8d805c",4)
    stick(story,(1.13,.15,-.20),(1.22,.12,1.48),.056,.037,"7d7862")
    story.stroke([(.73,.14,.53),(1.02,.15,.86),(1.18,.12,1.03)],[.018,.016,.018],"b4a27c",4)
    for j in range(7):
        x=-2.1+j*.66;y=.21*math.cos(j*.91)
        ledge(bed,x,y,-.08,.41,.27,.16+.13*math.sin(j)**2,"6d8174","90a18b",j*.48)
        for k in range(2):
            a=j*.94+k
            strip(bed,(x,y,.01),(x+.33*math.cos(a),y+.25*math.sin(a),.30+.07*k),.045,
                  ["899b70","6d8e73"][k])
    for j in range(5):
        a=j*2.40
        root=(.09*math.cos(a),.08*math.sin(a),-.018)
        tip=(.41*math.cos(a),.35*math.sin(a),.39+.21*math.cos(j))
        strip(plant,root,tip,.074,"739574" if j%2 else "9aa981")
        if j%2==0:
            dot=Vector(tip)
            for k in range(3):
                b=k*TAU/3
                strip(plant,dot,dot+Vector((.13*math.cos(b),.13*math.sin(b),-.045)),.055,
                      ["b99daf","b2a7bb","c0a6b0"][k])
    for j in range(3):
        a=j*2.40
        strip(small,(0,0,.02),(.26*math.cos(a),.25*math.sin(a),.047),.11,["89a27f","a2ac81","738f78"][j])

def forest(story,bed,plant,small):
    # The remaining face of a tapped stump; amber resin gutters into a wood cup.
    story.loft([(0,0,-.34,.72,.52),(.04,.03,.37,.55,.45),
                (-.09,.04,1.59,.37,.32),(-.12,.03,1.81,.24,.20)],"78644f",8,.26)
    for j in range(6):
        a=j*TAU/6
        story.stroke([(.28*math.cos(a),.28*math.sin(a),.53),(.52*math.cos(a),.46*math.sin(a),.20),
                      (1.03*math.cos(a),.79*math.sin(a),-.07)],[.18,.13,.035],"776549",5)
    for j in range(5):
        y=1.37-j*.14
        for s in [-1,1]:
            stick(story,(s*.23,-.32,y+.13),(0,-.395,y),.025,.018,
                  "d3a664" if j%2 else "a78555",4)
    story.loft([(0,-.45,.40,.16,.12),(0,-.44,.66,.21,.17),(0,-.43,.72,.16,.14)],"a58b65",7)
    for j in range(5):
        x=-2.12+j*.86
        line=[(x-.42,.16*math.sin(j),-.04),(x,.11*math.sin(j),.12+.09*(j%2)),
              (x+.52,.20*math.cos(j),.06)]
        bed.stroke(line,[.077,.16,.072],"74644d",6)
        gem(bed,(x,.12*math.sin(j),.17),.25,.13,.079,"83936b",j)
    for j in range(5):
        a=j*2.4
        base=Vector((.08*math.cos(a),.08*math.sin(a),0))
        end=base+Vector((.39*math.cos(a),.37*math.sin(a),.27+.11*math.cos(j)))
        stick(plant,base,end,.016,.008,"8e9065",4)
        for k in range(3):
            stem=base.lerp(end,.38+.19*k)
            for s in [-1,1]:
                side=a+s*.83
                strip(plant,stem,stem+Vector((.19*math.cos(side),.17*math.sin(side),.07)),.052,
                      ["66846b","8a9a70","7b956f"][k])
    for k in range(3):
        a=2.4*k;x=.14*math.cos(a);y=.12*math.sin(a)
        small.loft([(x,y,0,.022,.024),(x+.01,y,.12,.017,.018)],"a99c80",5)
        small.loft([(x+.01,y,.105,.078,.075),(x+.01,y,.153,.089,.081),
                    (x+.01,y,.198,.031,.035)],["bd9273","aa805e","c5a080"][k],6,a)

def shrub(m, branches, length, height, colors, timber, phase, canopy=.26):
    for j in range(branches):
        a=phase+j*2.399
        reach=length*(.58+.42*abs(math.cos(j*.88)))
        root=Vector((.12*math.cos(a),.10*math.sin(a),-.07))
        top=Vector((reach*math.cos(a),reach*.89*math.sin(a),height*(.50+.35*math.cos(j*1.02)**2)))
        bend=root.lerp(top,.54)+Vector((0,0,.08*height))
        m.stroke([root,bend,top],[.060*length+.006,.032*length+.004,.010*length+.003],timber,5)
        for k in range(2):
            b=a+1.16*(-1)**k
            seed=root.lerp(top,.64+.25*k)
            tip=seed+Vector((.16*length*math.cos(b),.16*length*math.sin(b),height*.12))
            stick(m,seed,tip,.018*length,.008*length,timber,4)
            gem(m,tip,.93*canopy,.67*canopy,.94*canopy,colors[(j+k)%len(colors)],a,6)

def extra_forms(id,scrub,rise):
    if id==0:
        # Prostrate bearberry and a wind-pruned, asymmetrical mountain pine.
        shrub(scrub,5,.59,.23,["657767","748574","8a9277"],"6c6756",.50,.12)
        spine=[(-.77,0,-.36),(-.66,.03,.43),(-.18,.12,.99),(.47,.20,1.40),(.94,.32,1.65)]
        rise.stroke(spine,[.17,.15,.12,.072,.028],"786e60",7)
        for j in range(7):
            a=j*2.4
            base=Vector(spine[1+j%3])
            tip=base+Vector((.41+.67*math.cos(a),.70*math.sin(a),.22+.32*math.cos(j)))
            rise.stroke([base,base.lerp(tip,.60)+Vector((0,0,.09)),tip],[.09,.053,.017],"827965",6)
            gem(rise,tip,.64,.47,.37,["637b6d","809384","99a491"][j%3],a,7)
            if j%3==2:gem(rise,tip+Vector((0,0,.22)),.42,.32,.14,"c8d0c3",a)
    elif id==1:
        # Saltwort branches, and a wind-sawn snag left by the spring flood.
        for j in range(7):
            a=j*2.4
            base=Vector((0,0,-.035));tip=Vector((.53*math.cos(a),.40*math.sin(a),.25+.11*math.cos(j)))
            stick(scrub,base,tip,.025,.014,"79785b",4)
            for k in range(2):
                b=a+(-1)**k*.62
                v=base.lerp(tip,.48+k*.24)
                q=v+Vector((.20*math.cos(b),.14*math.sin(b),.09))
                gem(scrub,q,.087,.060,.089,["6f8167","8d9870","a29b72"][(j+k)%3],a)
        rise.stroke([(-1.70,.03,-.13),(-1.21,.09,.17),(-.33,.18,.34),(.52,.16,.40),(1.71,.39,.53)],
                    [.13,.29,.25,.19,.055],"9a8b70",7)
        for root,tip in [((-.53,.12,.22),(-.89,.74,.96)),((.44,.18,.26),(.76,-.39,.64)),((-1.20,.09,.21),(-1.56,-.39,.41))]:
            a,b=Vector(root),Vector(tip)
            rise.stroke([a,a.lerp(b,.64)+Vector((.10,0,.02)),b],[.116,.065,.017],"8b816b",6)
        for j in range(5):
            a=j*2.4
            gem(rise,(-.95+.40*math.cos(a),.11+.64*math.sin(a),-.04),.34,.24,.19,"7d8981",a)
    elif id==2:
        # Spongy maroon cinders, then a broken dyke with a warm fracture plane.
        for j in range(5):
            a=j*2.4
            ledge(scrub,.38*math.cos(a),.32*math.sin(a),-.062,.28,.16,.16+.13*(j%2),
                  "514c4d",["68605d","756662","655b5e"][j%3],a)
        for j,(x,y,h) in enumerate([(-.95,.28,1.12),(-.06,.07,1.64),(.94,-.14,.82)]):
            ledge(rise,x,y,-.16,.81,.57,h,"5e5456",["796a65","8b7469","73646a"][j],j*.69)
            if j!=1:
                strip(rise,(x-.35,y-.39,.13),(x+.26,y-.39,h*.73),.047,"b28e68",(1,0,0))
        gem(rise,(-1.63,-.08,-.04),.43,.28,.37,"796962",.82)
    elif id==3:
        shrub(scrub,5,.53,.34,["7e8a70","9a9b79","93896d"],"896e53",1.4,.14)
        # Wind-cut tafoni fins; three ledges remain in the prevailing stream direction.
        for j,(x,y,h) in enumerate([(-1.21,-.18,.49),(-.43,.07,1.19),(.39,0,1.62),(1.05,.17,.76)]):
            ledge(rise,x,y,-.16,.61,.35,h,"a4775c",["b48867","c19574","c5a27b"][j%3],j*.34)
            gem(rise,(x+.28,y-.25,-.08),.34,.20,.24,["a47f62","bb9875"][j%2],j*.77)
    elif id==4:
        for j in range(7):
            a=j*2.4
            root=(.11*math.cos(a),.12*math.sin(a),-.037)
            fold=(.21*math.cos(a),.22*math.sin(a),.41+.10*math.cos(j))
            tip=(.52*math.cos(a+.20),.43*math.sin(a+.20),.07+.11*math.cos(j)**2)
            strip(scrub,root,fold,.044,["6d886d","7a9176","8d9f7b"][j%3])
            strip(scrub,fold,tip,.041,["749271","829878"][j%2])
        shrub(rise,7,1.22,1.73,["719071","8b9b75","a4aa7b"],"887e64",.88,.38)
    else:
        for i in range(4):
            a=i*2.4
            ledge(scrub,.27*math.cos(a),.25*math.sin(a),-.047,.30,.20,.12+.10*(i%2),"645f50",["778465","899374"][i%2],a)
        # A root plate lifts out of the soil, with radial buttresses and splinters.
        for j in range(8):
            a=j*2.40
            b=Vector((.23*math.cos(a),.22*math.sin(a),.17))
            end=Vector((1.31*math.cos(a),.56*math.sin(a),.57+.67*abs(math.cos(j*.78))))
            rise.stroke([b,b.lerp(end,.61)+Vector((0,-.10,.17)),end],[.16,.088,.021],"76674f",6)
            if j%2==0:
                gem(rise,b.lerp(end,.56),.34,.20,.25,"68785c",a,6)
        rise.stroke([(-.19,.84,-.07),(-.10,.39,.18),(0,0,.32)],[.25,.32,.39],"726147",8)
def build(asset):
    parts=[Piece(name) for name in ["Story","Contour","Colony","Find"]]
    draw=[snow,tide,volcano,desert,lake,forest][list(ASSETS).index(asset)]
    draw(*parts)
    parts.extend([Piece("Scrub"),Piece("Rise")])
    extra_forms(list(ASSETS).index(asset),parts[4],parts[5])
    for part,pos in zip(parts,[(0,0,0),(0,-2.25,0),(1.15,-3.28,0),(-.75,-3.45,0),(-2.0,-3.6,0),(4.2,-.3,0)]):
        part.finish().location=pos