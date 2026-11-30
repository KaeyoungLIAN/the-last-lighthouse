"""Paired near- and middle-ground forms for six expedition habitats (metres, Z up).
The two components have independent ground pivots for contact on sloping terrain.
"""
import math
import random
from mathutils import Vector
from pigment_mesh import Piece, TAU

ASSETS = {
    "ENV_Moraine_JuniperBench_01": "nature/rocks",
    "ENV_Reef_WrackPool_01": "nature/coastal_plants",
    "ENV_Vein_SulphurBasalt_01": "nature/rocks",
    "ENV_Bank_ArroyoBloom_01": "nature/bushes",
    "ENV_Bank_IrisWillow_01": "nature/coastal_plants",
    "ENV_Log_FernNursery_01": "nature/bushes",
}

def shelf(m,x,y,w,d,h,colors,phase=0):
    """Dipping exposed beds that have a common fracture pattern."""
    n=9
    def ring(z,rad,drift):
        out=[]
        for i in range(n):
            a=i*TAU/n+phase
            r=rad*(1+.1*math.cos(3*a+phase)+.08*math.sin(5*a))
            out.append((x+w*(r*math.cos(a)+drift),y+d*r*math.sin(a),
                        h*(z+.09*math.sin(2*a+.23)+.10*math.cos(a))))
        return out
    rows=[ring(-.26,.84,-.08),ring(.14,1.0,-.05),ring(.40,.97,0),ring(.53,.94,.04),
          ring(.78,.91,.08),ring(.90,.67,.13),ring(.96,.24,.17)]
    # Skin bands separately; the adjoining section closes the upper surface.
    for start,end,chip in [(0,2,colors[0]),(2,3,colors[1]),(3,5,colors[2]),(5,6,colors[3])]:
        m.skin(rows[start:end+1],chip)

def ribbon(m,start,bend,tip,width,paint):
    a,b,c=map(Vector,(start,bend,tip))
    forward=c-a
    side=Vector((-forward.y,forward.x,0)).normalized()*width
    ridge=b+Vector((0,0,width*.26))
    # A narrow ridge catches glancing light along the leaf spine.
    for rim in [[a,b-side,c,ridge],[a,ridge,c,b+side]]:
        m.skin([rim,[v-Vector((0,0,.006)) for v in rim]],paint)

def blade_fan(m,x,y,h,spread,colors,angle,n=9):
    for j in range(n):
        a=j*2.40+angle
        r=spread*(.78+.17*math.cos(j*.81))
        height=h*(.50+.43*math.cos(j*2.7)**2)
        ribbon(m,(x,y,-.016),(x+r*.46*math.cos(a),y+r*.46*math.sin(a),height),
               (x+r*math.cos(a),y+r*math.sin(a),height*(.42+.25*math.sin(a))),
               .031+.016*math.cos(j)**2,colors[j%len(colors)])

def fern(m,x,y,size,phase):
    for j in range(5):
        a=phase+j*2.39
        vec=Vector((math.cos(a),math.sin(a),0))
        side=Vector((-vec.y,vec.x,0))
        start=Vector((x,y,0))
        def point(t):
            return start+vec*(size*t*.69)+Vector((0,0,size*(.16*t+.33*math.sin(t*2.34))))
        m.stroke([point(0),point(.47),point(1)],[.009,.010,.005],"a3ae76",4)
        for k in range(4):
            t=.23+.18*k
            p=point(t)
            for direction in [-1,1]:
                end=p+size*(vec*.12+side*direction*(.14-.064*t))+Vector((0,0,.029))
                ribbon(m,p,p.lerp(end,.53)+Vector((0,0,.025)),end,.026*size,
                       ["4c8571","669477","90a56d","a7b17c"][k])

def moraine(m,s,rng):
    for x,y,w,d,h in [(-.83,-.17,1.03,.66,.78),(.55,.18,1.34,.72,.97),(1.76,.41,.64,.45,.55),(-1.61,.02,.48,.43,.43)]:
        shelf(m,x,y,w,d,h,["506b7b","788b96","788c95","e4e4d5"],x*.54)
        m.loft([(x+.14*w,y,h*.83,w*.64,d*.61),(x+.15*w,y,h*.99,w*.47,d*.48),
                (x+.19*w,y,h*1.036,w*.21,d*.25)],"d9dfd6",8)
    for j in range(7):
        x=-1.95+j*.49
        m.egg((x,-.72+.18*rng.random(),.10),(.24,.15,.13),["a4b2ad","85969a","cad2cb"][j%3],6)
    # Horizontal alpine juniper shoots hug the leeward slope.
    for j in range(7):
        a=j*2.399
        root=Vector((-.22,.06,.08)); end=Vector((1.18*math.cos(a),.64*math.sin(a),.38+.13*math.sin(a)))
        s.stroke([root,root.lerp(end,.52),end],[.056,.039,.014],"796653",5)
        for k in range(2):
            p=root.lerp(end,.57+.29*k)
            s.egg(p+Vector((0,0,.065)),(.30,.22,.15),["536f68","809286"][k],7)
        if j%2==0:s.egg(end+Vector((0,0,.06)),(.11,.12,.093),"b9c7bb",6)

def shell(m,x,y,z,size,angle):
    p=Vector((x,y,z))
    for k in range(5):
        a=angle-.74+k*.31
        e=angle-.74+(k+1)*.31
        arc=lambda t:p+Vector((math.cos(t)*size,math.sin(t)*size,.014))
        ridge=p.lerp((arc(a)+arc(e))*.5,.70)+Vector((0,0,size*.20))
        m.skin([[p,arc(e),ridge],[p-Vector((0,0,.012)),arc(e)-Vector((0,0,.012)),ridge-Vector((0,0,.012))]],"e0bf9d")
        m.skin([[p,ridge,arc(a)],[p-Vector((0,0,.012)),ridge-Vector((0,0,.012)),arc(a)-Vector((0,0,.012))]],"bf9e89")

def tide(m,s,rng):
    # A shallow pool with an irregular lip, cut into an old tidal pavement.
    exterior=[]; inner=[]; water=[]
    for j in range(18):
        a=j*TAU/18
        wav=1+.12*math.sin(a*3)+.077*math.cos(a*5)
        exterior.append((1.67*wav*math.cos(a),1.10*wav*math.sin(a),.12+.09*math.cos(2*a)))
        inner.append((1.11*wav*math.cos(a)-.15,.67*wav*math.sin(a),.035+.032*math.sin(3*a)))
        water.append((inner[-1][0],inner[-1][1],.032))
    m.skin([[ (x,y,-.26) for x,y,z in exterior],exterior,inner],"69796c")
    m.skin([[(x,y,-.033) for x,y,z in water],water],"639d94")
    for j in range(8):
        a=j*TAU/8+.18
        x,y=1.37*math.cos(a),.89*math.sin(a)
        shelf(m,x,y,.44,.29,.17+(.093*j)%.24,["4d5e60","79857a","8d9583","a7a38b"],a)
        for k in range(3):
            dx=rng.uniform(-.10,.13);dy=rng.uniform(-.09,.09);r=.040+.022*rng.random()
            m.loft([(x+dx,y+dy,.22,r*1.45,r),(x+dx,y+dy,.29,r*.86,r*.7),(x+dx,y+dy,.30,r*.44,r*.38)],"c8baa0",6)
    s.stroke([(-1.24,-.12,-.04),(-.62,-.04,.14),(.29,.05,.21),(1.08,.34,.26)],
             [.055,.17,.11,.034],"9c856c",7)
    s.stroke([(.30,.04,.17),(.41,-.14,.37),(.63,-.35,.46)],[.083,.047,.017],"b6a083",6)
    for j in range(9):
        a=j*.69
        x=-.7+rng.random()*1.4;y=rng.uniform(-.26,.35)
        ribbon(s,(x,y,.016),(x+.22*math.cos(a),y+.23*math.sin(a),.14),(x+.59*math.cos(a+.53),y+.32*math.sin(a+.53),.019),.052,["677d57","b09b62"][j%2])
        if j%2==1:shell(s,x,y-.22,.012,.14+.033*j,a)

def fumarole(m,s,rng):
    for x,y,w,d,h in [(-1.05,.14,.86,.56,.62),(.20,0,1.05,.62,.96),(1.29,.13,.73,.54,.61)]:
        shelf(m,x,y,w,d,h,["514c57","bc845b","786963","978778"],x)
    for j in range(9):
        a=j*2.39;x=.8*math.cos(a);y=-.45+.25*math.sin(a)
        h=.42+.57*rng.random()
        m.loft([(x,y,0,.15,.14),(x,y,h*.44,.17,.13),
                (x+.20,y+.06,h*.81,.10,.095),(x+.29,y+.1,h,.032,.033)],
               ["817084","a48482","c7a383"][j%3],5,a)
    for j in range(12):
        a=j*2.39;r=.21*math.sqrt(j)
        x=r*math.cos(a)*1.65;y=r*math.sin(a)
        shelf(s,x,y,.14+.14*rng.random(),.14,.16+.13*rng.random(),
              ["635a59","c39a67","978273","b89b6d"],a)
    for j in range(3):
        blade_fan(s,.49*j-.55,.19,.41,.28,["ad825f","b49a71","716b63"],j,5)

def desert(m,s,rng):
    # Laminae turn up into a cutbank; the upstream ridge casts a long thin shadow.
    for x,y,w,d,h in [(-1.16,.13,.96,.46,.46),(.02,0,1.03,.64,1.03),(1.24,-.04,.92,.49,.78),(2.0,.09,.47,.37,.43)]:
        shelf(m,x,y,w,d,h,["ac7862","dec49b","c69572","d7b28b"],x)
    for j in range(4):
        x=.62*j-.98
        blade_fan(m,x,-.48+.13*math.sin(j),.34,.37,["b8a478","ccaf77","a78c65"],j,7)
    for j in range(6):
        a=j*2.399
        trunk=Vector((0,0,0));end=Vector((.62*math.cos(a),.48*math.sin(a),.48+.22*math.cos(a)))
        s.stroke([trunk,end*.58,end],[.037,.023,.011],"947254",5)
        for k in range(4):
            b=a+.90*(-1)**k
            p=end*(.53+k*.13);q=p+Vector((.21*math.cos(b),.18*math.sin(b),.15))
            ribbon(s,p,p.lerp(q,.55)+Vector((0,0,.04)),q,.056,["74968b","91a491"][k%2])
            if k%2==0:
                for t in range(3):
                    d=TAU*t/3
                    s.egg(q+Vector((.041*math.cos(d),.041*math.sin(d),.015)),(.055,.044,.036),"c68166",6)

def lakeshore(m,s,rng):
    for j in range(6):
        a=j*2.39
        x=.77*math.cos(a);y=.42*math.sin(a)
        blade_fan(m,x,y,1.00+.39*math.cos(a),.58,["638d71","82a077","b0b381"],a,8)
        top=Vector((x+.14,y,.86+.22*math.cos(a)))
        m.stroke([(x,y,-.05),(x+.04,y,.49),top],[.015,.014,.010],"829361",5)
        if j%2==0:
            for k in range(4):
                b=k*TAU/4+.42
                tip=top+Vector((.15*math.cos(b),.15*math.sin(b),-.058))
                ribbon(m,top,top.lerp(tip,.49)+Vector((0,0,.07)),tip,.066,"a39ab7")
            m.egg(top,(.047,.048,.037),"d7b777",6)
        else:m.egg(top,(.039,.044,.15),"9b8060",6)
    shelf(s,0,.05,.78,.47,.38,["657b72","8f9580","97a58d","a8ad94"],.3)
    for j in range(5):
        a=j*2.4
        p=Vector((.20*math.cos(a),.13*math.sin(a),.14))
        q=p+Vector((.46*math.cos(a),.53*math.sin(a),.97+.24*math.sin(a)))
        s.stroke([p,p.lerp(q,.47),q],[.024,.016,.007],"867a5c",5)
        for k in range(5):
            leaf=p.lerp(q,.38+k*.12)
            b=a+.97*(-1)**k
            tip=leaf+Vector((.16*math.cos(b),.19*math.sin(b),-.069))
            ribbon(s,leaf,leaf.lerp(tip,.49)+Vector((0,0,.036)),tip,.04,"8fa478" if k%2 else "77997b")

def forest(m,s,rng):
    axis=[(-1.37,-.16,.17),(-.82,-.10,.27),(.24,.05,.31),(1.20,.19,.29),(1.81,.35,.17)]
    m.stroke(axis,[.22,.36,.34,.28,.19],"695a4b",9)
    m.stroke([(-1.40,-.17,.17),(-1.35,-.16,.17)],[.18,.20],"b0946a",9)
    for j in range(4):
        x=-.76+j*.50
        m.stroke([(x,-.05,.43),(x+.13,-.26,.65),(x+.25,-.32,.70)],[.082,.052,.018],"76634d",6)
        m.egg((x,.05+.09*j,.58),(.36,.20,.095),"819567",8)
        m.egg((x+.14,-.23,.37),(.16,.12,.056),"c59b70",7)
    fern(m,.91,-.29,.84,.3)
    for j in range(3):
        a=j*2.4
        fern(s,.36*math.cos(a),.38*math.sin(a),.84+.14*math.sin(a),a)
    for j in range(4):
        x=-.56+j*.17;y=-.43+.16*math.sin(j);h=.19+.05*j
        s.loft([(x,y,0,.032,.037),(x+.017,y,h,.024,.029)],"b6ab91",6)
        s.loft([(x+.017,y,h*.85,.117,.12),(x+.017,y,h*1.06,.14,.14),
                (x+.017,y,h*1.34,.055,.057)],"aa775e" if j%2 else "cb9c6c",8)

def build(asset):
    main,companion=Piece("Bed"),Piece("Edge")
    draw=[moraine,tide,fumarole,desert,lakeshore,forest][list(ASSETS).index(asset)]
    draw(main,companion,random.Random(716))
    main.finish()
    # The library preview groups the pair. The game places each foot independently.
    companion.finish().location.y=-1.36
