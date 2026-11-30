"""Greybay's working cast: rain capes, salt boots, knitted collars and trade dress."""
import math
from pigment_mesh import Piece

# Waxed coat, lining, skin, hair and headwear.
LIVERY = {
    "keeper": ("385570","d98455","c98f70","4a3737","sou'wester"),
    "cartographer": ("566a7d","d1ac69","ab735a","4e4240","beret"),
    "postwoman": ("a45448","f1c472","a97558","45373b","peaked"),
    "herbalist": ("74856a","deb3a3","d09b77","68514b","kerchief"),
    "ranger": ("44716c","cc8956","986b53","443b38","ranger"),
    "fisherman": ("557f92","d7ba70","bb866c","b3aca1","knit"),
}
INK, BOOT, BRASS, LINEN = "333742","664839","d9ad68","e7d6ac"


def boots(part, x):
    part.loft([(x,.045,.015,.101,.157),(x,.043,.052,.108,.16),
               (x,.030,.126,.092,.141),(x,-.012,.20,.076,.083),
               (x,-.012,.32,.097,.095)],BOOT,10)
    part.loft([(x,-.012,.285,.10,.096),(x,-.012,.331,.102,.098)],"8b6650",10)
    part.stroke([(x,0,.31),(x,-.018,.50),(x,0,.735)],[.082,.108,.111],INK,10)


def sleeve(part, x, z, coat, skin, side):
    part.stroke([(x,0,z),(x+side*.055,.006,z-.13),(x+side*.076,.016,z-.27),
                 (x+side*.05,.061,z-.37)],[.108,.121,.097,.075],coat,10)
    part.stroke([(x+side*.051,.059,z-.335),(x+side*.05,.067,z-.386)],[.078,.074],BOOT)
    part.egg((x+side*.048,.071,z-.422),(.064,.061,.086),skin,10)


def face(part, role, neck, skin, hair, coat, lining, hat):
    z=neck
    part.loft([(0,.016,z-.054,.080,.076),(0,.018,z+.004,.107,.103),
               (0,.018,z+.062,.139,.120),(0,.001,z+.150,.154,.13),
               (0,-.006,z+.225,.148,.123),(0,-.016,z+.265,.103,.094)],skin,14)
    for s in [-1,1]:
        part.egg((s*.141,-.004,z+.097),(.028,.035,.042),skin,8)
        part.egg((s*.061,.121,z+.12),(.025,.010,.014),INK,8)
        part.stroke([(s*.032,.122,z+.149),(s*.066,.120,z+.156),(s*.091,.105,z+.146)],
                    [.009,.012,.004],hair,6)
        part.egg((s*.132,-.026,z+.145),(.032,.085,.095),hair,9)
    part.egg((0,.132,z+.075),(.031,.036,.041),skin,10)
    part.stroke([(-.039,.116,z+.032),(0,.124,z+.027),(.035,.117,z+.035)],
                [.004,.006,.003],"895e53",6)
    part.egg((0,-.067,z+.161),(.139,.090,.130),hair)
    colors = {"sou'wester":lining,"knit":"b55e48","beret":coat,
              "kerchief":lining,"ranger":"846c48","peaked":coat}
    pigment=colors[hat]
    if hat=="kerchief":
        part.egg((0,-.005,z+.225),(.158,.14,.080),pigment)
        for side in [-1,1]:
            part.stroke([(0,-.13,z+.17),(side*.07,-.17,z+.10),(side*.11,-.166,z+.014)],
                        [.05,.039,.006],pigment)
    else:
        brim=.154 if hat=="knit" else .225 if hat in ["ranger","sou'wester"] else .18
        rise=.12 if hat!="beret" else .075
        part.loft([(0,-.016,z+.177,brim,.95*brim),(.007,-.012,z+.201,brim*1.025,.95*brim),
                   (0,-.005,z+.216,.15,.13),(-.019,-.021,z+.218+rise*.62,.148,.125),
                   (-.034,-.028,z+.218+rise,.075,.073)],pigment,16)
        part.loft([(0,-.006,z+.2,.155,.138),(0,-.005,z+.224,.154,.135)],lining if hat!="sou'wester" else BOOT)
    if role=="cartographer":
        for s in (-1,1):
            circle=[(s*.061+.043*math.cos(i*math.tau/12),.138,z+.116+.034*math.sin(i*math.tau/12))
                    for i in range(13)]
            part.stroke(circle,[.006]*len(circle),BRASS,6)
    if role=="fisherman":
        part.loft([(0,.039,z-.065,.045,.052),(0,.054,z-.012,.10,.085),
                   (0,.056,z+.051,.119,.075)],hair,12)


def build(role):
    keeper = role=="keeper"
    coat,lining,skin,hair,cap = LIVERY[role]
    chest=Piece("KeeperBody" if keeper else "Chest")
    neck=1.59 if keeper else 1.52
    shoulder=1.43 if keeper else 1.26
    hip=.72 if keeper else .65
    chest.loft([(0,-.018,hip-.08,.238,.171),(0,-.015,hip+.035,.255,.184),
                (0,0,.98,.187,.138),(0,0,shoulder-.10,.244,.174),
                (0,0,shoulder,.276,.157),(0,0,shoulder+.058,.125,.11)],coat,14)
    chest.loft([(0,-.018,hip-.081,.241,.173),(0,-.016,hip-.053,.249,.18)],lining,14)
    chest.loft([(0,0,.93,.206,.156),(0,0,.982,.197,.149)],BOOT)
    chest.stroke([(-.194,.092,shoulder+.035),(-.075,.165,1.22),(.14,.146,.99),
                  (.203,.08,.89)],[.037,.031,.033,.034],BOOT,6)
    for z in (1.02,1.13,1.24):
        chest.egg((.044,.161,z),(.014,.009,.014),BRASS,8)
    chest.egg((.208,.038,.882),(.102,.127,.126),coat if role=="herbalist" else BOOT)
    chest.egg((.222,.052,.923),(.102,.13,.043),lining)
    # An overlapping shoulder cape shifts the silhouette toward the working hand.
    chest.loft([(0,-.02,shoulder-.109,.31,.211),(0,-.012,shoulder+.006,.269,.180),
                (0,0,neck-.066,.129,.104)],coat if keeper else lining,14)
    chest.loft([(0,0,neck-.110,.137,.121),(0,.006,neck-.057,.142,.122),
                (0,.008,neck-.026,.112,.103)],lining)
    for side in [-1,1]:
        x=side*(.16 if keeper else .111)
        leg=Piece("LeftBoot" if side<0 else "RightBoot",(x,0,.73)) if keeper else chest
        boots(leg,x)
        if keeper: leg.finish()
        z=1.43 if keeper else 1.16
        x=side*(.326 if keeper else .247)
        moving=keeper or side>0
        arm=Piece(("LeftSleeve" if side<0 else "RightSleeve") if keeper else "GreetingArm",
                  (x,0,z)) if moving else chest
        sleeve(arm,x,z,coat,skin,side)
        if moving: arm.finish()
    head=chest if keeper else Piece("Head",(0,0,neck))
    face(head,role,neck,skin,hair,coat,lining,cap)
    if not keeper: head.finish()
    chest.finish()
    if keeper:
        scarf=Piece("ScarfTail",(.135,-.125,1.52))
        scarf.stroke([(.135,-.125,1.52),(.14,-.23,1.41),(.19,-.28,1.27),(.184,-.31,1.21)],
                     [.054,.063,.047,.016],lining,5)
        scarf.finish()
        lamp=Piece("LampCage")
        # Cage geometry is local to the hand. Gameplay supplies its animated flame.
        lamp.loft([(0,0,-.415,.107,.107),(0,0,-.387,.144,.144),(0,0,-.36,.118,.118)],BOOT,8)
        lamp.loft([(0,0,-.17,.129,.129),(0,0,-.147,.151,.151),(0,0,-.10,.072,.072)],BRASS,8)
        for j in range(6):
            x,y=math.cos(j*math.tau/6),math.sin(j*math.tau/6)
            lamp.stroke([(x*.113,y*.113,-.37),(x*.136,y*.136,-.27),(x*.112,y*.112,-.167)],
                        [.012,.010,.012],BRASS,6)
        lamp.stroke([(-.072,0,-.11),(-.082,0,-.042),(0,0,.01),(.082,0,-.042),(.072,0,-.11)],
                    [.012]*5,BOOT)
        cage=lamp.finish()
        cage.location=(-.356,.09,.99)
