extends RefCounted
## Place the six authored landscape anchors on the playable terrain.
const Geo = preload("expedition_geography.gd")
const ICE = preload("res://assets/environment/nature/rocks/ENV_Ridge_Glassfall_01.glb")
const ARCH = preload("res://assets/environment/nature/rocks/ENV_Arch_SurfGate_01.glb")
const BASALT = preload("res://assets/environment/nature/rocks/ENV_Crater_CinderOrgan_01.glb")
const MESA = preload("res://assets/environment/nature/rocks/ENV_Mesa_WindSail_01.glb")
const CAUSEWAY = preload("res://assets/environment/architecture/small_structures/ENV_Ruin_BellCauseway_01.glb")
const FIG = preload("res://assets/environment/nature/trees/ENV_Tree_CathedralFig_01.glb")

var world

func build(owner_world) -> void:
	world = owner_world
	for patch: Array in [[Vector2(-239,-285), -.8, 1.0], [Vector2(-244,-308), -.36, .82],
			[Vector2(-192,-236), -.92, .68]]:
		var ridge := _place(ICE, world._point(patch[0].x,patch[0].y), patch[1], patch[2])
		for x: float in [-2.65, 0.0, 2.65]:
			_obstacle(ridge,Vector3(x,0,-.45),1.05,4.0)
	var arch := _place(ARCH,world._point(-299,-1),-1.27,1.18)
	for x: float in [-6.4,6.25]:
		_obstacle(arch,Vector3.RIGHT*x,1.36,3.3)
	for p: Vector2 in [Vector2(-214,280),Vector2(-187,297),Vector2(-163,237)]:
		var pipes := _place(BASALT,world._point(p.x,p.y),p.x*.19,.86 if p.x > -180 else 1.0)
		_obstacle(pipes,Vector3.ZERO,2.60,4.4)
	for p: Vector2 in [Vector2(342,281),Vector2(353,258),Vector2(298,228)]:
		var fin := _place(MESA,world._point(p.x,p.y),-.45+p.x*.011,.76 if p.y < 240 else 1.0)
		_obstacle(fin,Vector3(-1.0,0,0),1.37,4.7)
	var bridge := _place(CAUSEWAY,Vector3(411.25,Geo.LAKE_LEVEL-.18,11.5),-.91,1.0)
	for x: float in [-5.8,0,5.8]:
		_obstacle(bridge,Vector3.RIGHT*x,1.02,2.1)
	for p: Vector2 in [Vector2(296,-242),Vector2(295,-259),Vector2(313,-264),
			Vector2(277,-225),Vector2(258,-208),Vector2(235,-215)]:
		if world._road_distance(p)>4.55:
			var fig := _place(FIG,world._point(p.x,p.y),p.x*.77,1.0+.12*cos(p.y))
			_obstacle(fig,Vector3.ZERO,.87,6.0)
	_steam()

func _place(asset: PackedScene, at: Vector3, yaw: float, size: float) -> Node3D:
	var instance := asset.instantiate() as Node3D
	world.add_child(instance)
	instance.position = at
	instance.rotation.y = yaw
	instance.scale = Vector3.ONE*size
	return instance

func _obstacle(instance: Node3D, local: Vector3, radius: float, height: float) -> void:
	var p := instance.transform*local
	if world._road_distance(Vector2(p.x,p.z)) > radius*instance.scale.x+1.0:
		world.block_disc(p,radius*instance.scale.x,height*instance.scale.y)

func _steam() -> void:
	var veil := ShaderMaterial.new()
	veil.shader = preload("expedition_steam.gdshader")
	for vent: Vector2 in [Vector2(-214,280),Vector2(-187,297),Vector2(-163,237)]:
		var plane := QuadMesh.new()
		plane.size = Vector2(3.6,7.8)
		var plume := MeshInstance3D.new()
		plume.mesh = plane
		plume.material_override = veil
		plume.position = world._point(vent.x,vent.y)+Vector3.UP*8.5
		plume.set_instance_shader_parameter("phase",fposmod(vent.x*.275,1.0))
		plume.extra_cull_margin = 3.0
		plume.visibility_range_end = 96
		plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(plume)
