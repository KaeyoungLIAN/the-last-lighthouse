"""Compare live Godot survey folders and produce the two fixed-camera walk boards.

Run survey_expedition_detail.gd against the old and new project directories first.
A third run of the old project plus only the expedition changes isolates their GPU cost.
"""
import argparse
import csv
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

NAMES = {"snow":"白脊岭", "tide":"回浪湾", "volcano":"赤炉山", "desert":"鸣砂海", "lake":"沉钟湖", "forest":"长青林海"}
CORRIDORS = ["snow_tide","tide_volcano","volcano_desert","desert_lake","lake_forest","forest_snow"]


def load(folder):
    return json.loads((folder / "survey.json").read_text(encoding="utf-8"))


def title(key):
    return " / ".join(NAMES[zone] for zone in key.split("_"))


def board(keys, old, new, output, font_path, rows):
    w,h = 704,396
    label,gutter = 48,7
    sheet = Image.new("RGB", (4*w+3*gutter,3*(h+label)+2*gutter),"#243338")
    pen = ImageDraw.Draw(sheet)
    header = ImageFont.truetype(str(font_path),24)
    count = ImageFont.truetype(str(font_path),20)
    for i,key in enumerate(keys):
        y=(i//2)*(h+label+gutter)
        x=(i%2)*(2*w+2*gutter)
        for j,folder in enumerate([old,new]):
            left=x+(w+gutter)*j
            with Image.open(folder/(key+".png")) as pic:
                sheet.paste(pic.convert("RGB").resize((w,h),Image.Resampling.LANCZOS),(left,y))
            pen.rectangle((left,y+h,left+w-1,y+h+label-1),fill="#1b292b")
            pen.text((left+14,y+h+5),title(key),font=header,fill="#eee6d3")
            version="新版" if j else "上版"
            caption=f"{version}   {rows[key][j]:,}"
            box=pen.textbbox((0,0),caption,font=count)
            pen.text((left+w-16-(box[2]-box[0]),y+h+9),caption,font=count,fill="#c5cbbd")
    sheet.save(output,quality=90,method=6)


def main():
    ap=argparse.ArgumentParser(__doc__)
    ap.add_argument("baseline",type=Path)
    ap.add_argument("current",type=Path)
    ap.add_argument("output",type=Path)
    ap.add_argument("--isolated-performance",type=Path,
                    help="old scene with only the expedition scenery replaced")
    ap.add_argument("--font",type=Path,default=Path("C:/Windows/Fonts/msyh.ttc"))
    args=ap.parse_args()
    old,new=load(args.baseline),load(args.current)
    perf=load(args.isolated_performance) if args.isolated_performance else new
    args.output.mkdir(parents=True,exist_ok=True)
    rows={}
    passed=True
    with (args.output/"expedition-detail-survey.csv").open("w",encoding="utf-8",newline="") as f:
        writer=csv.writer(f)
        writer.writerow(["geography","scope","eye_x_m","eye_z_m","aim_x_m","aim_z_m",
            "old_0.15_to_0.8m","new_0.15_to_0.8m","old_0.8_to_3m","new_0.8_to_3m",
            "old_3_to_18m","new_3_to_18m","old_total","new_total","density_multiple",
            "old_viewport_gpu_median_ms","expedition_only_gpu_median_ms","expedition_only_gpu_p95_ms",
            "old_draw_calls","expedition_only_draw_calls","old_primitives","expedition_only_primitives",
            "integrated_gpu_median_ms","integrated_gpu_p95_ms","integrated_draw_calls","integrated_primitives"])
        for key in [*NAMES,*CORRIDORS]:
            a=old["regions_and_corridors"][key]
            b=new["regions_and_corridors"][key]
            pre,post,whole=(report["frames"][key] for report in [old,perf,new])
            if a==[0,0,0] or not whole["walkable"] or any(n<o*5 for o,n in zip(a,b)):
                passed=False
            rows[key]=(sum(a),sum(b))
            writer.writerow([key,"region" if key in NAMES else "32m_corridor",
                *(round(v,2) for v in (*whole["eye_xz"],*whole["aim_xz"])),
                *[item for pair in zip(a,b) for item in pair],sum(a),sum(b),round(sum(b)/max(1,sum(a)),3),
                round(pre["gpu_ms_median"],3),round(post["gpu_ms_median"],3),round(post["gpu_ms_p95"],3),
                int(pre["draw_calls"]),int(post["draw_calls"]),int(pre["primitives"]),int(post["primitives"]),
                round(whole["gpu_ms_median"],3),round(whole["gpu_ms_p95"],3),int(whole["draw_calls"]),int(whole["primitives"])])
    board(list(NAMES),args.baseline,args.current,args.output/"expedition-regions-comparison.webp",args.font,rows)
    board(CORRIDORS,args.baseline,args.current,args.output/"expedition-trails-comparison.webp",args.font,rows)
    if not passed:
        raise SystemExit("A footing or fivefold size-band check failed. See the census CSV.")


if __name__=="__main__":
    main()