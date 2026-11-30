"""Tileable relief masks at a working scale of six metres per tile.

Red carries fractured ledge heights, green carries loose gravel and blue carries
tuft and leaf silhouettes. Values are data, not display colours.
"""
from math import cos, sin, tau
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw

SIZE = 768
rng = Random(8311)
yy, xx = np.mgrid[0:SIZE, 0:SIZE] / SIZE


def stone():
    # Staggered distorted cell centres give coastal beds a strong bedding axis.
    u = (xx + .023*np.sin(tau*yy) + .006*np.sin(tau*(xx*3+yy*6))) % 1
    v = (yy + .07*np.sin(tau*xx) + .011*np.cos(tau*(xx*5-yy*2))) % 1
    first = np.full_like(xx, np.inf)
    second = first.copy()
    height = np.zeros_like(xx)
    for row in range(7):
        for col in range(4):
            cx = (col + .5*(row % 2) + rng.uniform(-.22, .22))/4
            cy = (row + rng.uniform(-.24, .24))/7
            dx = (u-cx+.5) % 1 - .5
            dy = (v-cy+.5) % 1 - .5
            d = np.hypot(dx*3.5+dy*.8, dy*7.0)
            near = d < first
            second = np.where(near, first, np.minimum(d, second))
            first = np.minimum(first, d)
            ledge = rng.uniform(120, 204) + 55*dy - 29*dx
            height = np.where(near, ledge, height)
    bevel = np.clip((second-first)/.094, 0, 1)
    joint = 45 + 36*np.clip((second-first)/.028, 0, 1)
    beds = np.sin(tau*(xx*3+yy*11)+1.7*np.sin(tau*xx*2))
    face = joint*(1-bevel) + height*bevel + np.maximum(0,beds-.55)*17
    return Image.fromarray(np.uint8(np.clip(face,0,255)))


def brush(draw, x, y, angle, points, value):
    ca, sa = cos(angle), sin(angle)
    verts = [(x+u*ca-v*sa, y+u*sa+v*ca) for u,v in points]
    l,r = min(p[0] for p in verts), max(p[0] for p in verts)
    t,b = min(p[1] for p in verts), max(p[1] for p in verts)
    xs = (0,SIZE) if l<0 else ((0,-SIZE) if r>=SIZE else (0,))
    ys = (0,SIZE) if t<0 else ((0,-SIZE) if b>=SIZE else (0,))
    for ox in xs:
        for oy in ys:
            draw.polygon([(a+ox,b+oy) for a,b in verts],fill=int(value))


def gravel():
    image = Image.new("L",(SIZE,SIZE),114)
    draw = ImageDraw.Draw(image)
    for i in range(104):
        x, y = rng.uniform(0,SIZE), rng.uniform(0,SIZE)
        for j in range(rng.randrange(11,42)):
            px, py = x+rng.gauss(0,25), y+rng.gauss(0,16)
            px, py = px % SIZE, py % SIZE
            size = rng.uniform(2.4,10.2)
            wide = rng.uniform(.44,.82)*size
            yaw = rng.uniform(-.8,.9)
            pts = [(-size,-.2*wide),(-.42*size,-wide),(.62*size,-.68*wide),
                   (size,.11*wide),(.28*size,wide),(-.70*size,.77*wide)]
            brush(draw,px+1.5,py+1.6,yaw,pts,rng.randrange(64,102))
            brush(draw,px,py,yaw,pts,rng.randrange(133,191))
            brush(draw,px-.65,py-1,yaw,pts[:3]+[(0,0)],rng.randrange(166,215))
    return image


def understory():
    image = Image.new("L",(SIZE,SIZE),119)
    draw = ImageDraw.Draw(image)
    for i in range(165):
        cx, cy = rng.uniform(0,SIZE), rng.uniform(0,SIZE)
        turn = rng.uniform(-1.1,1.1)+.7*sin(cx*tau/SIZE)
        for j in range(rng.randrange(6,23)):
            x, y = (cx+rng.gauss(0,15)) % SIZE, (cy+rng.gauss(0,13)) % SIZE
            length = rng.uniform(7,24)
            width = length*rng.uniform(.09,.23)
            angle = turn + rng.gauss(0,.55)
            pts = [(-length*.56,0),(-length*.14,-width*.7),(length*.5,-width*.34),
                   (length*.24,width*.46),(-length*.09,width)]
            brush(draw,x+1.5,y+2,angle,pts,rng.randrange(69,99))
            brush(draw,x,y,angle,pts,rng.randrange(131,209))
            if j%3==0:
                brush(draw,x,y-.6,angle,pts[:3]+[(0,0)],rng.randrange(175,226))
    return image


if __name__ == "__main__":
    out = Path(__file__).resolve().parents[1]/"game/art/terrain/ground_impressions.png"
    Image.merge("RGB",(stone(),gravel(),understory())).save(out,optimize=True)
