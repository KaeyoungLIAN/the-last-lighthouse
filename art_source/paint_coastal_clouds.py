"""Bake a seamless cloud study for the Greybay skydome. Uses NumPy and Pillow."""
from pathlib import Path
import numpy as np
from PIL import Image


WIDTH, HEIGHT = 2048, 512
rng = np.random.default_rng(23791)
az, el = np.meshgrid(np.arange(WIDTH, dtype="f") * 360 / WIDTH,
                     np.arange(HEIGHT, dtype="f") * 90 / (HEIGHT - 1))


def pigment(columns, rows, bend=0):
    """Periodic brush grain, including the last-to-first panorama seam."""
    grid = rng.uniform(-1, 1, (rows + 1, columns)).astype("f")
    x = az * columns / 360
    y = np.clip(el + bend, 0, 90) * (rows - 1) / 90
    ix, iy = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - ix, y - iy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a = grid[iy, ix] * (1-fx) + grid[iy, (ix+1) % columns] * fx
    b = grid[iy+1, ix] * (1-fx) + grid[iy+1, (ix+1) % columns] * fx
    return (a * (1-fy) + b * fy).astype("f")


def clamp(x):
    return np.clip(x, 0, 1)


def bearing(from_angle, to_angle):
    return (from_angle - to_angle + 180) % 360 - 180


wash = pigment(49, 49)
grain = pigment(196, 104)
azimuth = az + 1.1 * wash + .32 * grain
elevation = el + 1.0 * wash + .38 * grain + .19 * pigment(416, 218)
coverage = np.zeros_like(az)
relief = np.zeros_like(az)

# Each bank has a calm, fairly level condensation base. Nested brush shapes
# grow upward from that shelf; the smaller lobes catch light on their shoulders.
def bank(longitude, base, spread, height, count=24):
    floor = base + .9 * wash + .35 * grain
    inner = clamp((elevation - floor) / max(1.8, height * .28))
    for i in range(count):
        along = rng.uniform(-1, 1)
        profile = (1 - abs(along) ** 1.8) * (.75 + .25 * np.cos(4 * along))
        ry = height * rng.uniform(.28, .75) * (.37 + .63 * profile)
        rx = ry * rng.uniform(1.35, 2.45)
        center_x = longitude + along * spread
        center_y = base + height * profile * rng.uniform(.22, .48)
        dx = bearing(azimuth, center_x) / rx
        dy = (elevation - center_y) / ry
        sphere = 1 - dx*dx - dy*dy
        alpha = clamp(sphere * 2.5) * inner
        depth = np.sqrt(clamp(sphere))
        curl = grain*.055 + wash*.093
        exposed = clamp(.42 + .43*dy - .17*dx + .17*depth + curl)
        relief[:] = relief * (1-alpha) + alpha * exposed
        coverage[:] = coverage * (1-alpha) + alpha


# A rising bank to windward and broad negative space over the harbour mouth.
for args in [(346, 3.4, 35, 8), (27, 10.5, 19, 15), (51, 12, 13, 22),
             (91, 3.2, 34, 7), (138, 5, 22, 13), (198, 2.4, 36, 8),
             (229, 11, 29, 19), (245, 14, 13, 23), (294, 5, 17, 9)]:
    bank(*args)

# Small wind-torn fragments sit below the cloud streets over the two headlands.
for args in [(14, 7.4, 11, 2.4), (48, 9, 9, 3.5), (127, 4.1, 7, 2.1),
             (170, 15.4, 13, 4), (225, 8.2, 15, 4.7), (274, 5.8, 13, 3.7),
             (309, 19, 10, 4), (337, 9.2, 6, 2.7)]:
    bank(*args, count=9)

# Sparse strokes of cirrus are painted on a separate, higher sheet.
wind_shear = 3.2 * np.sin(np.deg2rad(az*4 + .6*el)) + 1.3*pigment(13, 9)
streak = pigment(19, 137, wind_shear)
cirrus = clamp((.36 * pigment(10, 10) + .36*streak + .12*grain + .06) * 1.8)
cirrus *= clamp((el-4) / 14) * clamp((87-el)/15)
for longitude, level, width in [(32, 32, 35), (106, 20, 27), (211, 43, 42), (296, 27, 31)]:
    dx = bearing(azimuth, longitude)/width
    dy = elevation-level-6*dx-3.1*dx*dx-1.2*wash
    # Fine ice streaks taper into a hooked upwind end.
    comb = .5 + .5*np.sin(dy*2.0 + dx*5.1 + .7*grain)
    brush = np.exp(-2.7*dx*dx - dy*dy/(5.2+2.7*clamp(dx+1)))
    cirrus = clamp(cirrus + brush*(.24+.47*comb)*clamp(1.05+.36*wash))
channels = np.stack([coverage, relief, cirrus], axis=2)
destination = Path(__file__).resolve().parents[1] / "game/art/atmosphere/cloud_study.png"
destination.parent.mkdir(parents=True, exist_ok=True)
Image.fromarray(np.uint8(clamp(channels)*255 + .5)).save(destination, optimize=True)
