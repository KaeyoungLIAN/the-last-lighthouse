"""Build selected asset definitions with Blender 4.5, or re-export an edited .blend."""
import argparse
import hashlib
import importlib.util
import json
import math
import os
from pathlib import Path, PurePosixPath
import re
import struct
import sys
import tempfile

import bpy
from mathutils import Vector

SCRIPTS = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPTS))
from palette import PALETTE, ROOT, publish_palette

SOURCE = ROOT / "art_source"
GAME = ROOT / "game"


def definitions():
    found = {}
    paths = sorted(SCRIPTS.glob("ENV_*.py")) + sorted((SCRIPTS / "definitions").glob("*.py"))
    for path in paths:
        if path.name.startswith("_"):
            continue
        spec = importlib.util.spec_from_file_location(path.stem, path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        single = not hasattr(module, "ASSETS")
        entries = {path.stem: module.CATEGORY} if single else module.ASSETS
        for asset, category in entries.items():
            if not re.fullmatch(r"[A-Za-z][A-Za-z_0-9]*", asset) or asset in found:
                raise ValueError(f"Invalid or duplicate asset ID {asset!r} in {path}")
            if not re.fullmatch(r"[a-z0-9_]+(?:/[a-z0-9_]+)*", category):
                raise ValueError(f"Invalid category {category!r} for {asset}")
            found[asset] = (module, PurePosixPath(category), single)
    return found


def bounds_and_uv():
    """Check evaluated geometry. Fill missing UVs only for shared painted grounds."""
    bpy.context.view_layer.update()
    deps = bpy.context.evaluated_depsgraph_get()
    seen = set()
    corners = []
    tris = 0
    for obj in bpy.context.scene.objects:
        if obj.type != "MESH":
            continue
        mesh = obj.data
        if mesh not in seen:
            seen.add(mesh)
            if not mesh.polygons or not mesh.materials or any(m is None for m in mesh.materials):
                raise ValueError(f"{obj.name}: empty mesh or material slot")
            textured = any(m.name in PALETTE and PALETTE[m.name][3] for m in mesh.materials)
            if textured and not mesh.uv_layers:
                # Planar mapping along the dominant face axis. One repeat per 1.5 meters.
                uv = mesh.uv_layers.new(name="CoastalPlanar").data
                for poly in mesh.polygons:
                    axes = sorted(range(3), key=lambda i: abs(poly.normal[i]))[:2]
                    axes.sort()
                    for idx in poly.loop_indices:
                        co = mesh.vertices[mesh.loops[idx].vertex_index].co
                        uv[idx].uv = (co[axes[0]] / 1.5, co[axes[1]] / 1.5)
        evaluated = obj.evaluated_get(deps)
        geom = evaluated.to_mesh()
        geom.calc_loop_triangles()
        if not geom.loop_triangles:
            raise ValueError(f"{obj.name}: no triangles after modifiers")
        for v in geom.vertices:
            if not all(math.isfinite(c) for c in v.co):
                raise ValueError(f"{obj.name}: non-finite vertex")
        tris += len(geom.loop_triangles)
        corners.extend(evaluated.matrix_world @ Vector(c) for c in evaluated.bound_box)
        evaluated.to_mesh_clear()
    if not corners or not all(math.isfinite(c) for point in corners for c in point):
        raise ValueError("Asset has no finite geometry bounds")
    lo = [min(p[i] for p in corners) for i in range(3)]
    hi = [max(p[i] for p in corners) for i in range(3)]
    return tris, lo, hi


def inspect_glb(path):
    data = path.read_bytes()
    header, version, length, chunk_size, kind = struct.unpack_from("<4sIII4s", data)
    if (header, version, length, kind) != (b"glTF", 2, len(data), b"JSON"):
        raise ValueError(f"Invalid binary glTF file {path}")
    doc = json.loads(data[20:20 + chunk_size])
    primitives = [p for mesh in doc["meshes"] for p in mesh["primitives"]]
    if not primitives or any(not {"POSITION", "NORMAL"} <= p["attributes"].keys() for p in primitives):
        raise ValueError(f"{path.name}: missing GLB mesh positions or normals")
    if any("uri" in b for b in doc.get("buffers", []) + doc.get("images", [])):
        raise ValueError(f"{path.name}: contains external binary dependencies")
    names = [m["name"] for m in doc.get("materials", [])]
    if len(set(names)) != len(names):
        raise ValueError(f"{path.name}: duplicate exported material names")
    return names, len(primitives)


def import_settings(path, materials):
    """Godot's native Advanced Import > Materials > Use External resource mapping."""
    res = "res://" + path.relative_to(GAME).as_posix()
    digest = hashlib.md5(res.encode()).hexdigest()
    destination = f"res://.godot/imported/{path.name}-{digest}.scn"
    sidecar = Path(str(path) + ".import")
    if sidecar.exists():
        source = sidecar.read_text(encoding="utf-8-sig")
    else:
        source = (f'[remap]\n\nimporter="scene"\nimporter_version=1\ntype="PackedScene"\npath="{destination}"\n'
                  f'\n[deps]\n\nsource_file="{res}"\ndest_files=["{destination}"]\n\n[params]\n\n'
                  'nodes/root_scale=1.0\nmeshes/generate_lods=true\ngltf/naming_version=2\ngltf/embedded_image_handling=3\n')
    materials_dict = {}
    for name in sorted(set(materials).intersection(PALETTE)):
        uri = f"res://assets/environment/materials/{name}.tres"
        materials_dict[name] = {"use_external/enabled": True, "use_external/path": uri,
                                "use_external/fallback_path": uri}
    # Godot preserves custom node/animation settings using Variant syntax (NodePath,
    # Transform3D, typed arrays). Insert missing palette remaps without reserializing it.
    # Anchoring on the native materials key also preserves custom per-material overrides.
    key = "_subresources="
    if key not in source:
        return (source.rstrip() + "\n" + key + json.dumps({"materials": materials_dict}, indent=2) + "\n").encode()
    sub_start = source.index("{", source.index(key) + len(key))
    match = re.search(r'^\s*"materials"\s*:\s*\{', source[sub_start:], flags=re.MULTILINE)
    if match:
        start = sub_start + match.end()
        end = dictionary_end(source, start)
        prior = source[start:end]
        missing = {k: v for k, v in materials_dict.items() if not re.search(
            r'"' + re.escape(k) + r'"\s*:', prior)}
        if not missing:
            return source.encode()
        insert = json.dumps(missing, indent=2)[1:-1] + ("," if prior.strip() else "")
        return (source[:start] + insert + source[start:]).encode()
    if not materials_dict:
        return source.encode()
    start = sub_start + 1
    has_other = bool(source[start:dictionary_end(source, start)].strip())
    insert = json.dumps({"materials": materials_dict}, indent=2)[1:-1] + ("," if has_other else "")
    return (source[:start] + insert + source[start:]).encode()


def dictionary_end(text, start):
    """Find a native Godot dictionary's closing brace, ignoring quoted resource paths."""
    depth = 1
    for token in re.finditer(r'"(?:\\.|[^"\\])*"|[{}]', text[start:]):
        if token[0] == "{":
            depth += 1
        elif token[0] == "}":
            depth -= 1
            if not depth:
                return start + token.start()
    raise ValueError("Unclosed dictionary in Godot import settings")



def publish(files, scratch):
    """Rollback a prior output if a later replacement fails (e.g. an editor file lock)."""
    previous = []
    try:
        for staged, final in files:
            final.parent.mkdir(parents=True, exist_ok=True)
            backup = scratch / (final.name + ".previous")
            if final.exists():
                os.link(final, backup)
            os.replace(staged, final)
            previous.append((final, backup))
    except BaseException:
        for final, backup in reversed(previous):
            if backup.exists():
                os.replace(backup, final)
            else:
                final.unlink(missing_ok=True)
        raise


def build_one(asset, definition, from_blend):
    module, category, single = definition
    group = category if category.parts[0] == "cast" else Path("environment") / category
    blend = SOURCE / group / f"{asset}.blend"
    glb = GAME / "assets" / group / f"{asset}.glb"
    if from_blend:
        bpy.ops.wm.open_mainfile(filepath=str(blend))
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.scene.unit_settings.system = "METRIC"
        bpy.context.scene.unit_settings.scale_length = 1.0
        if single:
            module.build()
        else:
            module.build(asset)
    bpy.context.scene["asset_id"] = asset
    bpy.context.scene["definition"] = Path(module.__file__).relative_to(ROOT).as_posix()
    tris, lo, hi = bounds_and_uv()
    bpy.context.preferences.filepaths.save_version = 0
    with tempfile.TemporaryDirectory(prefix=".building-", dir=SOURCE) as temp:
        stage = Path(temp)
        files = []
        if not from_blend:
            filepath = stage / blend.name
            bpy.ops.file.pack_all()
            # The staging file moves after validation. Base portable image references on
            # the final artist-facing source directory so Blender Reload/Unpack can find them.
            for image in bpy.data.images:
                if image.filepath and image.source == "FILE":
                    image.filepath = bpy.path.relpath(bpy.path.abspath(image.filepath), start=str(blend.parent))
            if "FINISHED" not in bpy.ops.wm.save_as_mainfile(
                    filepath=str(filepath), compress=True, relative_remap=False):
                raise RuntimeError(f"Could not save {blend.name}")
            files.append((filepath, blend))
        exported = stage / glb.name
        result = bpy.ops.export_scene.gltf(filepath=str(exported), export_format="GLB",
            export_yup=True, export_apply=False, export_texcoords=True, export_normals=True,
            export_vertex_color="ACTIVE", export_animations=True, export_cameras=False, export_lights=False)
        if "FINISHED" not in result:
            raise RuntimeError(f"GLB export failed for {asset}")
        mats, surfaces = inspect_glb(exported)
        files.append((exported, glb))
        sidecar = Path(str(glb) + ".import")
        settings = import_settings(glb, mats)
        if not sidecar.exists() or settings != sidecar.read_bytes():
            staged_settings = stage / sidecar.name
            staged_settings.write_bytes(settings)
            files.append((staged_settings, sidecar))
        publish(files, stage)
    print("ASSET", json.dumps(dict(id=asset, triangles=tris, surfaces=surfaces,
        blender_min=lo, blender_max=hi, materials=mats, glb_bytes=glb.stat().st_size)))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("assets", nargs="*")
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--materials", action="store_true", help="Update the shared materials only")
    parser.add_argument("--export-only", action="store_true", help="Preserve and export the current .blend")
    args = parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    if args.materials:
        publish_palette()
        return
    registry = definitions()
    if args.list:
        for asset, (_, category, _) in sorted(registry.items()):
            print(asset, category.as_posix())
        return
    requested = sorted(registry) if args.all else list(dict.fromkeys(args.assets))
    if not requested or set(requested) - registry.keys():
        parser.error("Choose a registered asset ID or --all. Use --list to see available assets.")
    publish_palette()
    for asset in requested:
        build_one(asset, registry[asset], args.export_only)


if __name__ == "__main__":
    main()
