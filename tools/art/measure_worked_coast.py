"""Count connected structural parts around each of the coast review cameras.

Usage: python tools/art/measure_worked_coast.py OLD_TRIANGLE_DIR NEW_TRIANGLE_DIR
Triangle files are written by inspect_worked_coast.gd from the engine's actual
surface meshes. Vertices weld on a 1 mm grid, including across material seams.
"""
from array import array
from collections import defaultdict
from pathlib import Path
import argparse
import math

SITES = {
    "WindwardFields": (131, -63), "HighmoorSheepWalk": (-23, -92),
    "SurveyTerraces": (54, -115), "SaltmakersRow": (108, 86),
    "EasternRopewalk": (181, 31), "BellCapeDowns": (53, 98),
    "WestTideLine": (-56, -3), "OuterBridleways": (52, 67),
}

def parts(path, camera):
    values = array("f")
    values.frombytes(path.read_bytes())
    parent = {}
    def root(vertex):
        parent.setdefault(vertex, vertex)
        while vertex != parent[vertex]:
            parent[vertex] = parent[parent[vertex]]
            vertex = parent[vertex]
        return vertex
    for start in range(0, len(values), 9):
        xyz = values[start:start + 9]
        vertices = [tuple(round(v*1000) for v in xyz[j:j+3]) for j in (0, 3, 6)]
        end = root(vertices[0])
        for vertex in vertices[1:]:
            parent[root(vertex)] = end
    shells = defaultdict(list)
    for vertex in parent:
        shells[root(vertex)].append(vertex)
    count = 0
    for points in shells.values():
        box = [(min(axis)*.001, max(axis)*.001) for axis in zip(*points)]
        if max(hi-lo for lo,hi in box) < .35:
            continue
        x,y,z = [(hi+lo)*.5 for lo,hi in box]
        if math.dist(camera, (x,z)) <= 36:
            count += 1
    return count

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folders", nargs="+", type=Path)
    args = parser.parse_args()
    for site, camera in SITES.items():
        counts = [parts(folder / (site+".f32"), camera) for folder in args.folders]
        ratio = f"{counts[-1]/counts[0]:.2f}x" if counts[0] else "new frontage"
        print(site, *counts, ratio, sep=" | ")
