"""Regenerate the environment inventory from the GLBs using standard Python 3."""
import argparse
import hashlib
import itertools
import json
import os
from pathlib import Path
import re
import struct

ROOT = Path(__file__).resolve().parents[3]
LIB = ROOT / "game/assets/environment"
SOURCE = ROOT / "art_source/environment"
LEDGER = SOURCE / "visual_reviews.json"
CATALOG = LIB / "ASSET_CATALOG.md"
GROUPS = {"architecture": "建筑", "harbor": "港口", "interiors": "室内构件",
          "nature": "自然环境", "props": "道具"}
IDENTITY = [float(i % 5 == 0) for i in range(16)]


def node_matrix(node):
    if "matrix" in node:
        return node["matrix"]
    x, y, z, w = node.get("rotation", (0, 0, 0, 1))
    sx, sy, sz = node.get("scale", (1, 1, 1))
    return [
        sx*(1-2*y*y-2*z*z), sx*(2*x*y+2*w*z), sx*(2*x*z-2*w*y), 0,
        sy*(2*x*y-2*w*z), sy*(1-2*x*x-2*z*z), sy*(2*y*z+2*w*x), 0,
        sz*(2*x*z+2*w*y), sz*(2*y*z-2*w*x), sz*(1-2*x*x-2*y*y), 0,
        *node.get("translation", (0, 0, 0)), 1]


def dimensions(doc):
    points = []
    def visit(index, parent):
        node = doc["nodes"][index]
        local = node_matrix(node)
        matrix = [sum(parent[k*4+r]*local[c*4+k] for k in range(4))
                  for c in range(4) for r in range(4)]
        if "mesh" in node:
            for prim in doc["meshes"][node["mesh"]]["primitives"]:
                bounds = doc["accessors"][prim["attributes"]["POSITION"]]
                for xyz in itertools.product(*zip(bounds["min"], bounds["max"])):
                    points.append([matrix[12+r] + sum(matrix[4*c+r]*xyz[c] for c in range(3))
                                   for r in range(3)])
        for child in node.get("children", []):
            visit(child, matrix)
    for root in doc["scenes"][doc.get("scene", 0)]["nodes"]:
        visit(root, IDENTITY)
    return [max(axis)-min(axis) for axis in zip(*points)]


def describe(path):
    raw = path.read_bytes()
    magic, version, size, chunk, kind = struct.unpack_from("<4sIII4s", raw)
    if (magic, version, size, kind) != (b"glTF", 2, len(raw), b"JSON"):
        raise ValueError(f"Invalid binary glTF {path}")
    doc = json.loads(raw[20:20+chunk])
    mats = sorted(mat["name"] for mat in doc.get("materials", []))
    fingerprint = hashlib.sha256(raw)
    files = set()
    for mat in mats:
        tres = LIB / "materials" / (mat + ".tres")
        if tres.is_file():
            files.add(tres)
            files.update(ROOT / "game" / uri for uri in
                         re.findall(r'path="res://([^"]+)"', tres.read_text(encoding="utf8")))
    for f in sorted(files):
        fingerprint.update(f.relative_to(LIB).as_posix().encode())
        fingerprint.update(f.read_bytes())
    return mats, dimensions(doc), fingerprint.hexdigest()


def link(path):
    return os.path.relpath(path, LIB).replace("\\", "/")


def display_name(stem):
    words = stem.split("_")[1:-1]
    if len(words) == 1:
        return re.sub(r"(?<=[a-z])(?=[A-Z])", " ", words[0])
    variant = re.sub(r"(?<=[a-z])(?=[A-Z])", " ", words[-1])
    return f"{variant} {words[0]}" if words[0].lower() not in variant.lower() else variant


def generate(reviews):
    lines = ["# 环境资产清单", "",
             "表中列出当前环境目录下可重建的 GLB。尺寸取自默认姿势的场景包围盒，按 Godot 的宽 X、高 Y、深 Z 记为米。公共材质名省略 `MAT_` 前缀，材料色板与画笔底纹见 [materials](materials)。",
             "", "状态 `Validated` 表示已在 Godot 中导入、检查网格和材质并实际查看图像；`Exported` 表示当前版本已导出，等待视觉复核。复核记录绑定模型、材质和画笔文件内容。分类图板拍摄于统一灯光下。", "",
             "分类按用途扩展。建筑包含住宅、商铺、仓库、公共建筑、小型设施和组件；自然环境包含树、灌木、花、草、岩石、海岸植物和野生动物；港口包含船、码头、渔具和作业物件；室内构件包含永久性装配，如阅读室的拱肋；道具包含家具、容器、照明、工具和装饰。新分类随首件资产建立。", "",
             "在仓库根目录运行 `python art_source/environment/scripts/catalog.py` 更新此表。", ""]
    assets = sorted(LIB.rglob("*.glb"))
    names = set()
    for group in sorted({p.relative_to(LIB).parts[0] for p in assets}):
        section = [p for p in assets if p.relative_to(LIB).parts[0] == group]
        lines.extend([f"## {GROUPS.get(group, group)}（{len(section)}）", ""])
        sheet = ROOT / "docs/figures" / f"library-{group}.webp"
        if sheet.is_file():
            lines.extend([f"[查看 Godot 分类图板]({link(sheet)})", ""])
        lines.extend(["| Asset ID | 名称 | 分类 | Blender 源文件 | GLB | 共享材质 | 宽 × 高 × 深（m） | 状态 | 备注 |",
                      "|---|---|---|---|---|---|---|---|---|"])
        for path in section:
            asset = path.stem
            if asset in names:
                raise ValueError(f"Duplicate ID {asset}")
            names.add(asset)
            relative = path.relative_to(LIB)
            blend = SOURCE / relative.with_suffix(".blend")
            if not blend.is_file():
                raise FileNotFoundError(blend)
            materials, size, digest = describe(path)
            mat_names = ", ".join(m.removeprefix("MAT_") for m in materials)
            dimensions_m = " × ".join(f"{n:.2f}" for n in size)
            passed = reviews.get(asset) == digest
            status = "Validated" if passed else "Exported"
            note = "Godot 分类图板" if passed else "待查看当前版本"
            if passed and asset == "ENV_House_Coastal_01":
                note = "独立住宅质量样板；门廊朝 +Z"
            lines.append(f"| `{asset}` | {display_name(asset)} | {relative.parent.as_posix()} | "
                         f"[.blend]({link(blend)}) | [.glb]({relative.as_posix()}) | {mat_names} | "
                         f"{dimensions_m} | {status} | {note} |")
        lines.append("")
    CATALOG.write_text("\n".join(lines).rstrip() + "\n", encoding="utf8")
    print(f"{len(assets)} environment assets -> {CATALOG}")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--record-viewed", nargs="+", metavar="ASSET_ID",
                     help="Record the current versions only after import, mesh inspection and viewing in Godot")
    args = cli.parse_args()
    ledger = json.loads(LEDGER.read_text(encoding="utf8")) if LEDGER.exists() else {}
    if args.record_viewed:
        lookup = {p.stem: p for p in LIB.rglob("*.glb")}
        for asset in args.record_viewed:
            ledger[asset] = describe(lookup[asset])[2]
        LEDGER.write_text(json.dumps(ledger, indent=2, sort_keys=True) + "\n", encoding="utf8")
    generate(ledger)
