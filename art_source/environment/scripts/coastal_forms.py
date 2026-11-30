"""Mesh forms for built structures, shipwright's joinery and coastal planting."""
import math
import random
import bmesh
import bpy
from mathutils import Vector
from palette import material

WOOD = "MAT_Wood_Warm"
OAK = "MAT_Wood_Oak"
DARK = "MAT_Wood_Shadow"
TEAL = "MAT_Wood_Teal"
MINT = "MAT_Wood_Seafoam"
WALL = "MAT_Plaster_Cream"
WHITE = "MAT_Plaster_Ivory"
TILE = "MAT_Roof_Terracotta"
RUST = "MAT_Roof_Oxblood"
SLATE = "MAT_Roof_Slate"
STONE = "MAT_Stone_Coastal"
SAND = "MAT_Stone_Sandstone"
IRON = "MAT_Metal_Iron"
GOLD = "MAT_Metal_Brass"
GLASS = "MAT_Glass_Honey"
LEAF = "MAT_Leaves_Laurel"
SAGE = "MAT_Leaves_Sage"
RED = "MAT_Flower_Coral"
CLOTH = "MAT_Flower_Linen"
WATER = "MAT_Water_Lagoon"
TAU = math.tau

class Form:
    def __init__(self, seed=19, pigment=False):
        self.verts, self.faces, self.paints = [], [], []
        self.random = random.Random(seed)
        self.pigment = pigment

    def piece(self, verts, faces, paint):
        base = len(self.verts)
        self.verts.extend(tuple(p) for p in verts)
        for f in faces:
            self.faces.append(tuple(base + i for i in f))
            self.paints.append(paint)

    def rings(self, rings, paint):
        sides = len(rings[0])
        faces = [tuple(reversed(range(sides)))]
        for row in range(len(rings)-1):
            for i in range(sides):
                a, b = row*sides + i, row*sides + (i+1)%sides
                faces.append((a,b,b+sides,a+sides))
        faces.append(tuple((len(rings)-1)*sides+i for i in range(sides)))
        self.piece([v for ring in rings for v in ring], faces, paint)

    def turn(self, x, y, profile, paint, n=12, yscale=1, phase=0):
        self.rings([[(x+r*math.cos(i*TAU/n+phase), y+yscale*r*math.sin(i*TAU/n+phase), z)
                     for i in range(n)] for z,r in profile], paint)

    def box(self, center, dims, paint, yaw=0):
        x,y,z = center
        w,d,h = (v*.5 for v in dims)
        self.rings([[(x+a*math.cos(yaw)-b*math.sin(yaw),y+a*math.sin(yaw)+b*math.cos(yaw),z+level)
                     for a,b in [(-w,-d),(w,-d),(w,d),(-w,d)]] for level in [-h,h]],paint)

    def rod(self, a, b, r, paint, top=None, n=7):
        a,b=Vector(a),Vector(b)
        direction=(b-a).normalized()
        base=direction.cross(Vector((0,0,1)) if abs(direction.z)<.9 else Vector((0,1,0))).normalized()
        across=direction.cross(base)
        self.rings([[center+radius*(base*math.cos(i*TAU/n)+across*math.sin(i*TAU/n)) for i in range(n)]
                     for center,radius in [(a,r),(b,top if top is not None else r)]],paint)

    def hoop(self, center, rx, ry, width, paint, plane='xy', n=20):
        x,y,z=center
        def point(i):
            a,b=rx*math.cos(i*TAU/n),ry*math.sin(i*TAU/n)
            return (x+a,y+b,z) if plane=='xy' else (x+a,y,z+b)
        for i in range(n):
            self.rod(point(i),point(i+1),width,paint,n=5)

    def slab(self, rim, offset, paint):
        v=Vector(offset)
        self.rings([rim,[Vector(p)+v for p in rim]],paint)

    def finish(self, name, pivot=(0,0,0)):
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata([Vector(v)-Vector(pivot) for v in self.verts],[],self.faces)
        mats = {p:material(p) for p in dict.fromkeys(self.paints)}
        slots = list(mats)
        if self.pigment:
            mesh.materials.append(material("MAT_Pigment_Vertex"))
        else:
            for m in mats.values():
                mesh.materials.append(m)
        mesh.color_attributes.new(name="Pigment",type='FLOAT_COLOR',domain='CORNER')
        mesh.uv_layers.new(name="Brush")
        colors=mesh.color_attributes["Pigment"]
        uv=mesh.uv_layers["Brush"]
        for face, paint in zip(mesh.polygons,self.paints):
            shade=self.random.uniform(.90,1.)
            base=mats[paint].diffuse_color if self.pigment else (1,1,1,1)
            face.material_index=0 if self.pigment else slots.index(paint)
            axes=sorted(range(3),key=lambda i: abs(face.normal[i]))[:2]
            axes.sort()
            for loop in face.loop_indices:
                p=mesh.vertices[mesh.loops[loop].vertex_index].co
                colors.data[loop].color=(*[min(1,max(0,c*shade)) for c in base[:3]],1)
                uv.data[loop].uv=(p[axes[0]]*.58,p[axes[1]]*.58)
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
        bm.to_mesh(mesh)
        bm.free()
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.location=pivot
        return obj
