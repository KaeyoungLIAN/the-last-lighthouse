"""Lofted pigment meshes. Each batch produces one independently poseable piece."""
import math
import bpy
import bmesh
from palette import material
from mathutils import Vector

TAU = math.tau


def linear(channel):
    channel /= 255
    return channel / 12.92 if channel < .04045 else ((channel + .055) / 1.055) ** 2.4


class Piece:
    def __init__(self, name, pivot=(0, 0, 0)):
        self.name, self.pivot = name, Vector(pivot)
        self.points, self.faces, self.colors = [], [], []

    def skin(self, rings, pigment):
        start = len(self.points)
        width = len(rings[0])
        self.points.extend(Vector(v) - self.pivot for row in rings for v in row)
        faces = [tuple(reversed(range(start, start + width)))]
        for row in range(len(rings) - 1):
            for j in range(width):
                a = start + row * width + j
                b = start + row * width + (j + 1) % width
                faces.append((a, b, b + width, a + width))
        faces.append(tuple(range(len(self.points) - width, len(self.points))))
        rgb = tuple(linear(int(pigment[i:i+2], 16)) for i in (0, 2, 4))
        for j, face in enumerate(faces):
            self.faces.append(face)
            value = .95 + .047 * math.sin((j + start) * 1.71)
            self.colors.append(tuple(c * value for c in rgb) + (1,))

    def loft(self, rows, pigment, sides=12, angle=0):
        """Rows are center x/y/z and two horizontal radii, ordered bottom up."""
        rings = []
        for x, y, z, rx, ry in rows:
            rings.append([(x+rx*math.cos(angle+j*TAU/sides),
                           y+ry*math.sin(angle+j*TAU/sides),z) for j in range(sides)])
        self.skin(rings, pigment)

    def egg(self, at, radius, pigment, sides=12):
        x,y,z = at
        w,d,h = radius
        self.loft([(x,y,z+h*level,w*scale,d*scale) for level,scale in
                   [(-1,.16),(-.73,.68),(-.28,.98),(.24,1),(.70,.72),(1,.16)]],
                  pigment,sides)

    def stroke(self, coords, widths, pigment, sides=8):
        """Sweep a round section down a curved spine, including tapered ends."""
        spine = [Vector(p) for p in coords]
        axis = spine[-1] - spine[0]
        hint = min([Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1))],
                   key=lambda v: abs(axis.normalized().dot(v)))
        rings = []
        for i, (point, width) in enumerate(zip(spine,widths)):
            direction = (spine[min(i+1,len(spine)-1)] - spine[max(i-1,0)]).normalized()
            side = direction.cross(hint).normalized()
            if side.length < .5:
                side = direction.orthogonal().normalized()
            across = direction.cross(side)
            rings.append([point+width*(side*math.cos(j*TAU/sides)+across*math.sin(j*TAU/sides))
                          for j in range(sides)])
        self.skin(rings,pigment)

    def finish(self):
        mesh = bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.points, [], self.faces)
        mesh.update()
        topology = bmesh.new()
        topology.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(topology, faces=topology.faces)
        topology.to_mesh(mesh)
        topology.free()
        ink = mesh.color_attributes.new(name="Pigment",type="BYTE_COLOR",domain="CORNER")
        for face, color in zip(mesh.polygons,self.colors):
            for idx in face.loop_indices:
                ink.data[idx].color = color
        mesh.materials.append(material("MAT_Pigment_Vertex"))
        obj = bpy.data.objects.new(self.name, mesh)
        bpy.context.collection.objects.link(obj)
        obj.location = self.pivot
        return obj
