"""Paint seamless material masks for the Greybay terrain at 1024 px per six metres."""
from math import cos, pi, sin
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw


SIZE = 1024
rng = Random(116711)
noise = np.random.default_rng(91520)
y, x = np.mgrid[0:SIZE, 0:SIZE] / SIZE


def wash(nx, ny):
    grid = noise.uniform(-1, 1, (ny, nx))
    u, v = x * nx, y * ny
    ix, iy = u.astype(int), v.astype(int)
    u, v = u - ix, v - iy
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return ((1-u)*(1-v)*grid[iy,ix] + u*(1-v)*grid[iy,(ix+1)%nx]
            + (1-u)*v*grid[(iy+1)%ny,ix] + u*v*grid[(iy+1)%ny,(ix+1)%nx])


def ground_wash(strength):
    field = 128 + strength*(wash(9, 7) + .48*wash(28, 25) + .3*wash(94, 66))
    return Image.fromarray(np.uint8(np.clip(field, 0, 255)))


def dab(draw, cx, cy, a, shape, value):
    ca, sa = cos(a), sin(a)
    pts = [(cx+u*ca-v*sa, cy+u*sa+v*ca) for u,v in shape]
    # Duplicate marks crossing a tile boundary onto its opposite edge.
    xs, ys = [0], [0]
    if min(px for px,_ in pts) < 0: xs.append(SIZE)
    if max(px for px,_ in pts) >= SIZE: xs.append(-SIZE)
    if min(py for _,py in pts) < 0: ys.append(SIZE)
    if max(py for _,py in pts) >= SIZE: ys.append(-SIZE)
    for dx in xs:
        for dy in ys:
            draw.polygon([(px+dx, py+dy) for px, py in pts], fill=value)


def grass():
    surface = ground_wash(28)
    draw = ImageDraw.Draw(surface)
    for _ in range(1070):
        cx, cy = rng.uniform(0, SIZE), rng.uniform(0, SIZE)
        direction = -.62 + .70*sin(2*pi*cy/SIZE) + .43*sin(4*pi*cx/SIZE) + rng.gauss(0, .36)
        blades = rng.randrange(3, 6)
        for k in range(blades):
            length = rng.uniform(9, 30)
            w = rng.uniform(1.4, 3.7)
            offset = (k/(blades-1)-.5)
            shape = [(0, -w*.3), (.60*length, -w*.8), (length, -w*.95),
                     (.57*length, w*.48), (.13*length, w*.56)]
            angle = direction + offset*rng.uniform(.9, 2.4)
            tone = rng.randint(75, 104) if k%3==0 else rng.randint(147, 188)
            dab(draw, cx+offset*4, cy+offset*2, angle, shape, tone)
    return surface


def dirt():
    surface = ground_wash(30)
    draw = ImageDraw.Draw(surface)
    for _ in range(320):
        cx, cy = rng.uniform(0, SIZE), rng.uniform(0, SIZE)
        for _ in range(rng.randrange(2, 11)):
            px, py = (cx+rng.gauss(0, 21))%SIZE, (cy+rng.gauss(0, 17))%SIZE
            a = rng.uniform(0, 2*pi)
            r = rng.uniform(1.1, 8.5)
            s = r*rng.uniform(.46, .80)
            pebble = [(-r,-.12*s),(-.47*r,-.81*s),(.44*r,-.94*s),(r,-.16*s),
                      (.63*r,.71*s),(-.19*r,s),(-.88*r,.40*s)]
            dab(draw, px+1.1, py+1.4, a, pebble, rng.randint(58, 92))
            dab(draw, px, py, a, pebble, rng.randint(135, 178))
            dab(draw, px, py, a, pebble[:3]+[(.07*r, .02*s)], rng.randint(175, 210))
    return surface


def scree():
    surface = ground_wash(33)
    draw = ImageDraw.Draw(surface)
    for _ in range(1020):
        cx, cy = rng.uniform(0, SIZE), rng.uniform(0, SIZE)
        r = rng.uniform(4, 26)
        s = r*rng.uniform(.20,.58)
        a = .56 + rng.gauss(0, .6)
        shape = [(-r,.05*s),(-.58*r,-.69*s),(.16*r,-s),(.94*r,-.55*s),
                 (r,.16*s),(.40*r,.88*s),(-.50*r,.91*s)]
        dab(draw,cx+1.1,cy+1.9,a,shape,rng.randint(52,80))
        dab(draw,cx,cy,a,shape,rng.randint(101,163))
        dab(draw,cx,cy,a,shape[:4]+[(.14*r,.03*s)],rng.randint(157,198))
    return surface


def paving():
    """R carries the crown and bevel, G the individual stone, B the weathered grain."""
    crown = Image.new("L", (SIZE, SIZE), 0)
    tint = Image.new("L", (SIZE, SIZE), 110)
    crown_draw, tint_draw = ImageDraw.Draw(crown), ImageDraw.Draw(tint)
    # One horizontal pair and one vertical pair in each four-cell diagonal.
    # Adjacent courses lock like a herringbone quay, including across UV seams.
    unit = SIZE / 12
    for row in range(12):
        for col in range(12):
            course = (row + col) % 4
            if course not in (0, 2):
                continue
            long, short = unit - 2.8, unit * .5 - 2.8
            upright = course == 2
            cx = ((col + (.5 if upright else 1)) * unit) % SIZE
            cy = ((row + (1 if upright else .5)) * unit) % SIZE
            angle = (pi * .5 if upright else 0) + rng.uniform(-.015, .015)
            clip = [rng.uniform(3.5, 11.0) for _ in range(8)]
            stone = [(-long+clip[0],-short),(long-clip[1],-short),
                     (long,-short+clip[2]),(long,short-clip[3]),
                     (long-clip[4],short),(-long+clip[5],short),
                     (-long,short-clip[6]),(-long,-short+clip[7])]
            pigment = rng.randrange(62, 199)
            dab(crown_draw,cx,cy,angle,stone,116)
            dab(tint_draw,cx,cy,angle,stone,pigment)
            face = [(u*.976,v*.944) for u,v in stone]
            dab(crown_draw,cx-.9,cy-1.3,angle,face,245)
            # Light mineral beds turn with each stone, independent of the wash.
            for _ in range(rng.randrange(2, 6)):
                start_x = rng.uniform(-long*.88, long*.24)
                start_y = rng.uniform(-short*.7, short*.65)
                length = rng.uniform(9, long*.52)
                mark = [(start_x,start_y),(start_x+.42*length,start_y-1.8),
                        (start_x+length,start_y-.8),(start_x+.51*length,start_y+1.8)]
                dab(tint_draw,cx,cy,angle,mark,min(250,pigment+rng.randrange(9,33)))
    return Image.merge("RGB",(crown,tint,ground_wash(41)))


def main():
    target = Path(__file__).resolve().parents[1]/"game/art/terrain/ground_pigments.png"
    target.parent.mkdir(exist_ok=True,parents=True)
    Image.merge("RGB", (grass(), dirt(), scree())).save(target, optimize=True)
    paving().save(target.with_name("harbor_flagstones.png"), optimize=True)


if __name__ == "__main__":
    main()
