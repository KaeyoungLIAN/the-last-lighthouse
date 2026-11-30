extends Node3D
## Static island dressing is instanced by silhouette and uses per-instance palette colors.

var _building_room := false
var _room_art: Array[Node3D] = []
var _batches: Dictionary = {}
var _geometry: Dictionary = {}
var _art_material := StandardMaterial3D.new()
var _gold_material := StandardMaterial3D.new()
var _solid := StaticBody3D.new()
var _blocked_circles := {}
var _blocked_boxes: Array[Rect2] = []
var _rotated_boxes := {}

const LANDSCAPE_PARTS := {
	"BayPine": preload("res://assets/environment/nature/trees/ENV_Tree_BayPine_01.glb"),
	"CapePine": preload("res://assets/environment/nature/trees/ENV_Tree_CapePine_01.glb"),
	"Cedar": preload("res://assets/environment/nature/trees/ENV_Tree_Cedar_01.glb"),
	"SilverFir": preload("res://assets/environment/nature/trees/ENV_Tree_SilverFir_01.glb"),
	"SnowFir": preload("res://assets/environment/nature/trees/ENV_Tree_SnowFir_01.glb"),
	"DunePear": preload("res://assets/environment/nature/coastal_plants/ENV_Plant_DunePear_01.glb"),
	"ShoreStone": preload("res://assets/environment/nature/rocks/ENV_Rock_ShoreStone_01.glb"),
	"SnowStone": preload("res://assets/environment/nature/rocks/ENV_Rock_SnowStone_01.glb"),
	"LavaStone": preload("res://assets/environment/nature/rocks/ENV_Rock_LavaStone_01.glb"),
	"DuneStone": preload("res://assets/environment/nature/rocks/ENV_Rock_DuneStone_01.glb"),
	"SeaBent": preload("res://assets/environment/nature/grass/ENV_Grass_SeaBent_01.glb"),
	"Marram": preload("res://assets/environment/nature/grass/ENV_Grass_Marram_01.glb"),
	"SeaThrift": preload("res://assets/environment/nature/flowers/ENV_Flower_SeaThrift_01.glb"),
	"SeaKale": preload("res://assets/environment/nature/coastal_plants/ENV_Plant_SeaKale_01.glb"),
	"HerringGull": preload("res://assets/environment/nature/wildlife/ENV_Bird_HerringGull_01.glb"),
	"SnowCamp": preload("res://assets/environment/architecture/small_structures/ENV_Camp_SnowCamp_01.glb"),
	"TideCamp": preload("res://assets/environment/architecture/small_structures/ENV_Camp_TideCamp_01.glb"),
	"VolcanoCamp": preload("res://assets/environment/architecture/small_structures/ENV_Camp_VolcanoCamp_01.glb"),
	"DesertCamp": preload("res://assets/environment/architecture/small_structures/ENV_Camp_DesertCamp_01.glb"),
	"LakeCamp": preload("res://assets/environment/architecture/small_structures/ENV_Camp_LakeCamp_01.glb"),
	"ForestCamp": preload("res://assets/environment/architecture/small_structures/ENV_Camp_ForestCamp_01.glb"),
	"OilCask": preload("res://assets/environment/props/containers/ENV_Barrel_OilCask_01.glb"),
	"CoastKiln": preload("res://assets/environment/architecture/small_structures/ENV_Kiln_CoastKiln_01.glb"),
	"PumpWorks": preload("res://assets/environment/props/tools/ENV_Pump_PumpWorks_01.glb"),
	"Heliostat": preload("res://assets/environment/props/tools/ENV_Mirror_Heliostat_01.glb"),
	"BeaconBurner": preload("res://assets/environment/props/lighting/ENV_Lamp_BeaconBurner_01.glb"),
	"LanternWindow": preload("res://assets/environment/architecture/components/ENV_Window_LanternWindow_01.glb"),
	"CompassInlay": preload("res://assets/environment/architecture/components/ENV_Inlay_CompassInlay_01.glb"),
	"WreckWinch": preload("res://assets/environment/harbor/harbor_props/ENV_Winch_WreckWinch_01.glb"),
	"BypassBody": preload("res://assets/environment/props/tools/ENV_Valve_BypassBody_01.glb"),
	"WinchWheel": preload("res://assets/environment/harbor/harbor_props/ENV_Wheel_WinchWheel_01.glb"),
	"BypassWheel": preload("res://assets/environment/props/tools/ENV_Wheel_BypassWheel_01.glb"),
	"CampHearth": preload("res://assets/environment/props/lighting/ENV_Hearth_CampHearth_01.glb"),
	"HearthFlame": preload("res://assets/environment/props/lighting/ENV_Flame_HearthFlame_01.glb"),
	"PilotLantern": preload("res://assets/environment/props/lighting/ENV_Lamp_PilotLantern_01.glb"),
}

func prepare_art() -> void:
	for form: String in LANDSCAPE_PARTS:
		var scene: Node3D = LANDSCAPE_PARTS[form].instantiate()
		var part := scene.get_node(form) as MeshInstance3D
		_geometry[form] = part.mesh
		scene.free()
	_art_material.vertex_color_use_as_albedo = true
	_art_material.roughness = 0.93
	_gold_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_gold_material.vertex_color_use_as_albedo = true
	_solid.name = "IslandObstacles"
	add_child(_solid)

func landscape_mesh(model_name: String) -> Mesh:
	return _geometry[model_name]

func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var points := [a, b, c]
	if normal.dot(outward) < 0.0:
		normal = -normal
		points = [a, c, b]
	for point: Vector3 in points:
		st.set_normal(normal)
		st.add_vertex(point)

# A four-sided section gives a squared timber, wider sections dress stone or metal.
# Narrow bevels catch raking light without changing callers' metre-scale envelopes.
func _chamfered_section(sides: int, top: float, radius: float = 1.0, phase: float = 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile := [Vector2(-.5,.96), Vector2(-.477,.999),
			Vector2(.465,lerpf(1.0,top,.965)), Vector2(.5,top*.96)]
	for i in sides:
		var a := TAU * i / sides + phase
		var b := TAU * (i+1) / sides + phase
		var left := Vector3(cos(a),0,sin(a))*radius
		var right := Vector3(cos(b),0,sin(b))*radius
		for band in range(profile.size()-1):
			var low: Vector2 = profile[band]
			var high: Vector2 = profile[band+1]
			var p := left*low.y + Vector3.UP*low.x
			var q := right*low.y + Vector3.UP*low.x
			var r := right*high.y + Vector3.UP*high.x
			var t := left*high.y + Vector3.UP*high.x
			var dye := .94 + .034*cos(a*3.0+.5) if band==1 else .99
			st.set_color(Color(dye,dye*.994,dye*.983))
			_triangle(st,p,q,r,left+right)
			if high.y > 0:
				_triangle(st,p,r,t,left+right)
		st.set_color(Color(.89,.89,.88))
		_triangle(st,Vector3.DOWN*.5,left*.96+Vector3.DOWN*.5,right*.96+Vector3.DOWN*.5,Vector3.DOWN)
		if top>0:
			st.set_color(Color.WHITE)
			_triangle(st,Vector3.UP*.5,left*top*.96+Vector3.UP*.5,right*top*.96+Vector3.UP*.5,Vector3.UP)
	return st.commit()

func model(form: String, pos: Vector3, dims: Vector3, html: String, yaw: float = 0.0, glow: bool = false, tilt: float = 0.0) -> void:
	if not _geometry.has(form):
		if form == "box":
			_geometry[form] = _chamfered_section(4,1.0,sqrt(.5),PI/4)
		else:
			var parts := form.split("_")
			_geometry[form] = _chamfered_section(int(parts[0]),float(parts[1])/100.0)
	var key := "%s%s|%d,%d" % [form,("*" if glow else ""),floori(pos.x/64.0),floori(pos.z/64.0)]
	if _building_room:
		key += "|room"
	if not _batches.has(key):
		_batches[key] = []
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, tilt) * Basis.from_scale(dims)
	var color := Color(html)
	if not glow:
		color = color.srgb_to_linear().lerp(color,.27)
	_batches[key].append([Transform3D(basis,pos), color])

func finish_art() -> void:
	for key: String in _batches:
		var group: Array = _batches[key]
		var form := key.get_slice("|",0)
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = _geometry[form.trim_suffix("*")]
		multimesh.instance_count = group.size()
		for i in group.size():
			multimesh.set_instance_transform(i,group[i][0])
			multimesh.set_instance_color(i,group[i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = multimesh
		node.name = "IslandDressing" 
		if form.ends_with("*"):
			node.material_override = _gold_material
		elif LANDSCAPE_PARTS.has(form):
			var asset: PackedScene = LANDSCAPE_PARTS[form]
			if asset.resource_path.contains("/nature/"):
				node.material_override = preload("groundcover_pigment.tres")
			else:
				node.material_override = preload("res://assets/environment/materials/MAT_Pigment_Vertex.tres")
		else:
			node.material_override = _art_material
		add_child(node)
		if key.ends_with("|room"):
			node.hide()
			_room_art.append(node)
	_batches.clear()

func block_disc(loc: Vector3, radius: float, height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = loc + Vector3.UP * height * 0.5
	_solid.add_child(col)
	var circle := Vector3(loc.x,loc.z,radius)
	for z in range(floori((loc.z-radius)/16),floori((loc.z+radius)/16)+1):
		for x in range(floori((loc.x-radius)/16),floori((loc.x+radius)/16)+1):
			var cell := Vector2i(x,z)
			if not _blocked_circles.has(cell):
				_blocked_circles[cell] = []
			_blocked_circles[cell].append(circle)

func block_box(loc: Vector3, width: float, depth: float, height: float) -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(width,height,depth)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = loc + Vector3.UP * height * 0.5
	_solid.add_child(col)
	_blocked_boxes.append(Rect2(Vector2(loc.x - width * 0.5, loc.z - depth * 0.5),Vector2(width,depth)))

func block_rotated_box(loc: Vector3, size: Vector3, yaw: float) -> void:
	var shape := BoxShape3D.new()
	shape.size=size
	var col := CollisionShape3D.new()
	col.shape=shape
	col.rotation.y=yaw
	col.position=loc+Vector3.UP*size.y*.5
	_solid.add_child(col)
	var center:=Vector2(loc.x,loc.z)
	var half:=Vector2(size.x,size.z)*.5
	var extent:=Vector2.ONE*half.length()
	var low:=Vector2i(((center-extent)/16.0).floor())
	var high:=Vector2i(((center+extent)/16.0).floor())
	var footprint:=[center,half,yaw]
	for z in range(low.y,high.y+1):
		for x in range(low.x,high.x+1):
			var key:=Vector2i(x,z)
			if not _rotated_boxes.has(key): _rotated_boxes[key]=[]
			_rotated_boxes[key].append(footprint)

func blocked(p: Vector2) -> bool:
	for plot: Array in _rotated_boxes.get(Vector2i((p/16.0).floor()),[]):
		var q: Vector2=(p-plot[0]).rotated(plot[2]).abs()
		if q.x<plot[1].x and q.y<plot[1].y: return true
	for box in _blocked_boxes:
		if box.has_point(p):
			return true
	for disc: Vector3 in _blocked_circles.get(Vector2i((p/16.0).floor()),[]):
		if p.distance_squared_to(Vector2(disc.x,disc.y)) < disc.z * disc.z:
			return true
	return false
