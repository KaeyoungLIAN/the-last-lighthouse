"""Greybay paint box. sRGB pigment chips, surface response and tileable brush grounds."""
import math
import os
import struct
import tempfile
import zlib
from pathlib import Path

import bpy
import numpy as np

ROOT = Path(__file__).resolve().parents[3]
MATERIAL_DIR = ROOT / "game/assets/environment/materials"
# Name, sRGB chip, roughness, metalness, brush plate.
PALETTE = {
    "MAT_Wood_Warm": ("aa7753", .84, 0, "Grain"),
    "MAT_Wood_Oak": ("c19669", .80, 0, "Grain"),
    "MAT_Wood_Shadow": ("644b43", .84, 0, "Grain"),
    "MAT_Wood_Teal": ("497c79", .80, 0, "Grain"),
    "MAT_Wood_Seafoam": ("98b9a6", .82, 0, "Grain"),
    "MAT_Plaster_Cream": ("e4cca7", .95, 0, "Lime"),
    "MAT_Plaster_Ivory": ("f1dfbb", .94, 0, "Lime"),
    "MAT_Roof_Terracotta": ("ac6455", .84, 0, "Slip"),
    "MAT_Roof_Sunbaked": ("c48268", .84, 0, "Slip"),
    "MAT_Roof_Oxblood": ("894e49", .87, 0, "Slip"),
    "MAT_Roof_Slate": ("607783", .82, 0, "Slip"),
    "MAT_Stone_Coastal": ("969d96", .94, 0, "Mineral"),
    "MAT_Stone_Sandstone": ("c3ae8d", .93, 0, "Mineral"),
    "MAT_Metal_Iron": ("505a5d", .66, .35, None),
    "MAT_Metal_Brass": ("cd9e61", .52, .42, None),
    "MAT_Glass_Honey": ("efc887", .37, .08, None),
    "MAT_Grass_Meadow": ("82a170", .93, 0, "Fleck"),
    "MAT_Leaves_Sage": ("8fa584", .91, 0, "Fleck"),
    "MAT_Leaves_Laurel": ("577e72", .90, 0, "Fleck"),
    "MAT_Flower_Coral": ("d8806d", .89, 0, None),
    "MAT_Flower_Linen": ("eadaad", .89, 0, None),
    "MAT_Sand_Dune": ("d9c7a4", .97, 0, "Mineral"),
    "MAT_Water_Lagoon": ("58999b", .31, .09, "Ripple"),
    "MAT_Pigment_Vertex": ("ffffff", .88, 0, None),
}


def write_changed(path, data):
    """Atomic per file, also safe when artists build separate assets concurrently."""
    if path.exists() and path.read_bytes() == data:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, suffix=".tmp", delete=False) as tmp:
        tmp.write(data)
    try:
        os.replace(tmp.name, path)
    finally:
        Path(tmp.name).unlink(missing_ok=True)


def brush_png(ground, size=256):
    """A tileable grey wash. Grain follows U, lime blooms, sediment bands and leaf flecks."""
    y, x = np.mgrid[:size, :size] * (math.tau / size)
    sin, cos = np.sin, np.cos
    bloom = (cos(x + 2*y + .8*sin(3*y)) + .52*cos(3*x - y) + .3*sin(5*x + 7*y))/1.82
    if ground == "Grain":
        drift = 2.6 * sin(x + .45*sin(2*y)) + sin(3*x + y)
        wash = 244 + 5*bloom - 14*((cos(10*y + drift)+1)/2)**10 - 8*((cos(23*y + drift)+1)/2)**6
    elif ground == "Lime":
        wash = 243 + 7*bloom + 3*cos(13*x + 15*y + sin(5*x)) + 2*sin(19*x-14*y)
    elif ground == "Slip":
        wash = 244 + 7*bloom + 3*sin(15*x + 2*y + cos(4*y))
    elif ground == "Mineral":
        wash = 244 + 6*bloom - 10*((cos(3*y - 2*x + 2*sin(x+y))+1)/2)**9
    elif ground == "Fleck":
        wash = 245 + 5*bloom - 12*((cos(16*x+y+sin(4*y))*sin(11*y+2*x)+1)/2)**8
    elif ground == "Ripple":
        wash = 243 + 4*bloom + 8*((cos(7*y+1.6*sin(x)+sin(3*x+y))+1)/2)**7
    else:
        raise KeyError(ground)
    channels = np.clip(wash + 1.4*sin(49*x+29*y)*cos(39*y-35*x), 0, 255).astype("uint8")
    def chunk(kind, payload):
        return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload))
    scanlines = b"".join(b"\x00" + row.tobytes() for row in channels)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">2I5B", size, size, 8, 0, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(scanlines, 9)) + chunk(b"IEND", b""))


def rgb(hex_color):
    return tuple(int(hex_color[i:i+2], 16) / 255 for i in (0, 2, 4))


def linear(channel):
    return channel / 12.92 if channel <= .04045 else ((channel + .055) / 1.055)**2.4


def publish_palette():
    for brush in sorted({row[3] for row in PALETTE.values() if row[3]}):
        write_changed(MATERIAL_DIR / "brushes" / f"{brush}.png", brush_png(brush))
    for name, (chip, rough, metal, brush) in PALETTE.items():
        if name == "MAT_Pigment_Vertex":
            # glTF stores linear RGB. The Compatibility renderer shades in sRGB.
            resource = ('[gd_resource type="ShaderMaterial" format=3]\n\n'
                        '[ext_resource type="Shader" path="res://assets/environment/materials/pigment.gdshader" id="1"]\n\n'
                        '[resource]\nresource_name = "MAT_Pigment_Vertex"\nshader = ExtResource("1")\n')
            write_changed(MATERIAL_DIR / f"{name}.tres", resource.encode())
            continue
        resource = ['[gd_resource type="StandardMaterial3D" format=3]', ""]
        if brush:
            resource.extend([f'[ext_resource type="Texture2D" path="res://assets/environment/materials/brushes/{brush}.png" id="1"]', ""])
        color = ", ".join(f"{v:.6f}" for v in rgb(chip))
        resource.extend(["[resource]", f'resource_name = "{name}"',
                         "vertex_color_use_as_albedo = true",
                         f"albedo_color = Color({color}, 1)",
                         f"roughness = {rough}", f"metallic = {metal}"])
        if brush:
            resource.append('albedo_texture = ExtResource("1")')
        write_changed(MATERIAL_DIR / f"{name}.tres", ("\n".join(resource) + "\n").encode())


def material(name):
    chip, rough, metal, brush = PALETTE[name]
    existing = bpy.data.materials.get(name)
    if existing:
        return existing
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    tree = mat.node_tree
    shader = tree.nodes.get("Principled BSDF")
    rgba = tuple(linear(c) for c in rgb(chip)) + (1.0,)
    mat.diffuse_color = rgba
    shader.inputs["Base Color"].default_value = rgba
    shader.inputs["Roughness"].default_value = rough
    shader.inputs["Metallic"].default_value = metal
    if brush:
        path = MATERIAL_DIR / "brushes" / f"{brush}.png"
        tex = tree.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(str(path), check_existing=True)
        if not tex.image.packed_file:
            tex.image.pack()
        tex.location = (-550, 300)
        tint = tree.nodes.new("ShaderNodeMix")
        tint.data_type = "RGBA"
        tint.blend_type = "MULTIPLY"
        tint.location = (-300, 300)
        tint.inputs[0].default_value = 1
        tint.inputs[7].default_value = rgba
        tree.links.new(tex.outputs["Color"], tint.inputs[6])
        tree.links.new(tint.outputs[2], shader.inputs["Base Color"])
    if name == "MAT_Pigment_Vertex":
        pigment = tree.nodes.new("ShaderNodeVertexColor")
        tree.links.new(pigment.outputs["Color"], shader.inputs["Base Color"])
    return mat
