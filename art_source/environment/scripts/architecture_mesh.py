"""Lightweight shell builder for joined architectural details. Local measures are metres."""
import math
import random

import bmesh
import bpy
from mathutils import Vector

from palette import material


class Assembly:
    def __init__(self, name, sea_glaze=False):
        self.name = name
        self.sea_glaze = sea_glaze
        self.vertices = []
        self.faces = []
        self.pigments = []
        self.slots = {}
        self.rng = random.Random(name)

    def face(self, indices, paint, value):
        self.faces.append(indices)
        if paint not in self.slots:
            self.slots[paint] = len(self.slots)
        self.pigments.append((self.slots[paint], value))

    def rings(self, rings, paint):
        """Skin a sequence of equal-length closed contours and cap both ends."""
        n = len(rings[0])
        start = len(self.vertices)
        value = self.rng.uniform(.88, 1.0)
        for ring in rings:
            self.vertices.extend(tuple(point) for point in ring)
        self.face(list(reversed(range(start, start+n))), paint, value)
        for j in range(len(rings)-1):
            for i in range(n):
                a = start + j*n+i
                b = start + j*n+(i+1)%n
                self.face((a,b,b+n,a+n), paint, value)
        end = start+(len(rings)-1)*n
        self.face(list(range(end,end+n)), paint, value)

    def prism(self, contour, vector, paint):
        self.rings([contour,[Vector(v)+Vector(vector) for v in contour]], paint)

    def box(self, center, sizes, paint, bevel=.018):
        x,y,z = center
        w,d,h = [v/2 for v in sizes]
        b = min(bevel, w*.44, d*.44, h*.44)
        outline = [(-w+b,-d),(w-b,-d),(w,-d+b),(w,d-b),
                   (w-b,d),(-w+b,d),(-w,d-b),(-w,-d+b)]
        self.rings([[(x+i*scale_x,y+j*scale_y,z+level) for i,j in outline]
                    for level,scale_x,scale_y in
                    [(-h,1-b/w,1-b/d),(-h+b,1,1),(h-b,1,1),(h,1-b/w,1-b/d)]],paint)

    def rod(self, a, b, r, paint, sides=8, tip=None, phase=0):
        vec = (Vector(b)-Vector(a)).normalized()
        guide = Vector((0,1,0)) if abs(vec.y)<.9 else Vector((1,0,0))
        u = vec.cross(guide).normalized()
        v = vec.cross(u)
        circle = [u*math.cos(phase+math.tau*i/sides)+v*math.sin(phase+math.tau*i/sides)
                  for i in range(sides)]
        self.rings([[Vector(a)+q*r for q in circle],
                    [Vector(b)+q*(r if tip is None else tip) for q in circle]],paint)

    def beam(self, a, b, width, paint):
        self.rod(a,b,width/math.sqrt(2),paint,4,phase=math.pi/4)

    def finish(self):
        mesh = bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.vertices,[],self.faces)
        for name in self.slots:
            mesh.materials.append(material(name))
        for face, (slot,_) in zip(mesh.polygons, self.pigments):
            face.material_index = slot
        # Preserve meaningful planar brush coordinates on each face. Long horizontal
        # boards and slopes read from left to right, vertical faces from foot to head.
        mesh.update()
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bm.to_mesh(mesh)
        bm.free()
        mesh.uv_layers.new(name="BrushUV")
        mesh.color_attributes.new(name="Pigment", type='BYTE_COLOR', domain='CORNER')
        uv = mesh.uv_layers["BrushUV"]
        color = mesh.color_attributes["Pigment"]
        for face, (_,value) in zip(mesh.polygons,self.pigments):
            vertical = abs(face.normal.z)<.64
            from_x = abs(face.normal.y)>=abs(face.normal.x)
            glass = self.sea_glaze and vertical and mesh.materials[face.material_index].name == "MAT_Glass_Honey"
            if glass:
                heights = [mesh.vertices[i].co.z for i in face.vertices]
                sill, rise = min(heights), max(heights)-min(heights)
            for index in face.loop_indices:
                x,y,z = mesh.vertices[mesh.loops[index].vertex_index].co
                if vertical:
                    u,v = (x if from_x else y),z
                else:
                    u,v = x,y
                uv.data[index].uv = (u*.71,v*.71)
                wash = value * (.97+.025*math.sin(x*2.1+y*1.4+z*.8))
                if glass:
                    # Sea air cools the upper panes, amber light collects near the sill.
                    t = (z-sill) / max(.001, rise)
                    color.data[index].color = (wash*(.98-.58*t), wash*(.84-.15*t), wash*(.68+.31*t), 1)
                else:
                    color.data[index].color = (wash, wash*.992, wash*.976, 1)
        obj = bpy.data.objects.new(self.name,mesh)
        bpy.context.collection.objects.link(obj)
        return obj
