"""Compose verified Godot asset captures into one sheet per delivered library category.

python tools/art/compose_asset_sheets.py path/to/thumbnails
"""
from argparse import ArgumentParser
from math import ceil
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
LIB = ROOT / "game/assets"
DEST = ROOT / "docs/figures"
WIDTH, HEIGHT = 278, 255

def font(size, bold=False):
    candidates = ["segoeuib.ttf", "DejaVuSans-Bold.ttf"] if bold else ["segoeui.ttf", "DejaVuSans.ttf"]
    for path in candidates:
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default()

def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("thumbnails", type=Path)
    args = parser.parse_args()
    dirs = [p for p in (LIB/"environment").iterdir() if p.is_dir()] + [LIB/"cast"]
    for folder in sorted(dirs):
        paths = sorted(folder.rglob("*.glb"))
        if not paths:
            continue
        cols = min(5, len(paths))
        page = Image.new("RGB", (cols * WIDTH, ceil(len(paths)/cols) * HEIGHT + 48), "#f2f0e4")
        draw = ImageDraw.Draw(page)
        heading = folder.name.upper() if cols == 1 else "THE LAST LIGHTHOUSE   /   " + folder.name.upper()
        draw.text((15, 8), heading, font=font(21,True), fill="#2c514e")
        labels = font(14)
        for i, asset in enumerate(paths):
            x, y = i % cols * WIDTH, i // cols * HEIGHT + 42
            with Image.open(args.thumbnails / (asset.stem+".png")) as opened:
                tile = opened.convert("RGB").resize((WIDTH-8, HEIGHT-30),Image.Resampling.LANCZOS)
            page.paste(tile,(x+4,y))
            draw.text((x+7,y+HEIGHT-27),asset.stem,font=labels,fill="#2c514e")
        page.save(DEST / ("library-"+folder.name+".webp"),"WEBP",quality=84,method=6)
        print(folder.name,len(paths))

if __name__ == "__main__":
    main()
