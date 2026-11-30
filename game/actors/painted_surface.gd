extends RefCounted
## Faceted sweeps with shared glTF-compatible vertex pigments.
var brush := SurfaceTool.new()

func _init() -> void:
	brush.begin(Mesh.PRIMITIVE_TRIANGLES)

func face(a: Vector3, b: Vector3, c: Vector3, pigment: Color) -> void:
	var normal := (c-a).cross(b-a).normalized()
	if normal.length_squared() < .5:
		return
	for vertex: Vector3 in [a,b,c]:
		brush.set_normal(normal)
		brush.set_color(pigment.srgb_to_linear())
		brush.add_vertex(vertex)

## x/y/z are the centers along the spine; each section has an oval brush shape.
func sweep(spine: PackedVector3Array, sizes: PackedVector2Array, bands: Array, sides := 8,
		guide := Vector3.RIGHT) -> void:
	var rings: Array[PackedVector3Array] = []
	for j in spine.size():
		var tangent := (spine[mini(j+1,spine.size()-1)]-spine[maxi(j-1,0)]).normalized()
		var side := (guide-tangent*guide.dot(tangent)).normalized()
		var across := side.cross(tangent)
		var ring := PackedVector3Array()
		for k in sides:
			var angle := TAU*float(k)/sides
			ring.append(spine[j]+side*sizes[j].x*cos(angle)+across*sizes[j].y*sin(angle))
		rings.append(ring)
	for j in range(rings.size()-1):
		for k in sides:
			var next := (k+1)%sides
			var color: Color = bands[mini(j,bands.size()-1)]
			color = color.darkened(.037*(.5+.5*cos(k*1.61)))
			face(rings[j][k],rings[j][next],rings[j+1][next],color)
			face(rings[j][k],rings[j+1][next],rings[j+1][k],color)
	for k in range(1,sides-1):
		face(rings[0][0],rings[0][k+1],rings[0][k],bands[0])
		face(rings[-1][0],rings[-1][k],rings[-1][k+1],bands[-1])

func cord(a: Vector3, b: Vector3, radius: float, color: Color) -> void:
	var guide := Vector3.UP if absf((b-a).normalized().dot(Vector3.RIGHT)) > .8 else Vector3.RIGHT
	sweep([a,b],[Vector2.ONE*radius,Vector2.ONE*radius],[color],6,guide)
