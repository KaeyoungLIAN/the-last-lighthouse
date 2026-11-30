extends RefCounted
## Walk-up trade displays and domestic gardens in the original harbor. One mesh per catalog object.
const Plants := preload("coastal_plants.gd")
const CATALOG := {
	"KeelRibs":preload("res://assets/environment/interiors/architectural_details/ENV_Interior_KeelRibs_01.glb"),
	"AtollGlass":preload("res://assets/environment/architecture/components/ENV_Window_AtollGlass_01.glb"),
	"Almanac":preload("res://assets/environment/props/furniture/ENV_Chair_Almanac_01.glb"),
	"Archipelago":preload("res://assets/environment/props/decorations/ENV_Chart_Archipelago_01.glb"),
	"Armillary":preload("res://assets/environment/props/tools/ENV_Instrument_Armillary_01.glb"),
	"OrchardCart":preload("res://assets/environment/architecture/shops/ENV_Stall_OrchardCart_01.glb"),
	"BakersTrestle":preload("res://assets/environment/props/furniture/ENV_Stand_BakersTrestle_01.glb"),
	"HerringCreel":preload("res://assets/environment/harbor/fishing_equipment/ENV_Basket_HerringCreel_01.glb"),
	"Citrus":preload("res://assets/environment/props/containers/ENV_Crate_Citrus_01.glb"),
	"LobsterPot":preload("res://assets/environment/harbor/fishing_equipment/ENV_Trap_LobsterPot_01.glb"),
	"NetFloats":preload("res://assets/environment/harbor/fishing_equipment/ENV_Rack_NetFloats_01.glb"),
	"HangingHerring":preload("res://assets/environment/props/decorations/ENV_Sign_HangingHerring_01.glb"),
	"SaltRose":preload("res://assets/environment/architecture/components/ENV_Trellis_SaltRose_01.glb"),
	"Stoneware":preload("res://assets/environment/props/containers/ENV_Crate_Stoneware_01.glb"),
	"MapPress":preload("res://assets/environment/props/furniture/ENV_Shelf_MapPress_01.glb"),
	"BeaconOptic":preload("res://assets/environment/props/tools/ENV_Stand_BeaconOptic_01.glb"),
	"Sailcloth":preload("res://assets/environment/props/decorations/ENV_Line_Sailcloth_01.glb"),
	"Coopers":preload("res://assets/environment/props/tools/ENV_Rack_Coopers_01.glb"),
	"Hydrangea":preload("res://assets/environment/props/decorations/ENV_Planter_Hydrangea_01.glb"),
	"BoundFolios":preload("res://assets/environment/props/decorations/ENV_Chart_BoundFolios_01.glb"),
	"StormLights":preload("res://assets/environment/props/lighting/ENV_Rack_StormLights_01.glb"),
	"SailBolts":preload("res://assets/environment/harbor/harbor_props/ENV_Bundle_SailBolts_01.glb"),
	"ShellValance":preload("res://assets/environment/architecture/components/ENV_Awning_ShellValance_01.glb"),
	"PilotFlags":preload("res://assets/environment/props/decorations/ENV_Garland_PilotFlags_01.glb"),
	"OilCask":preload("res://assets/environment/props/containers/ENV_Barrel_OilCask_01.glb"),
	"Sheave":preload("res://assets/environment/harbor/harbor_props/ENV_Salvage_Sheave_01.glb"),
}
# support spacing, radius, obstruction height (in model metres). Long racks use a row of narrow posts.
const OCCUPANCY := {
	"OrchardCart":[Vector2(0,.45),.43,1.2],"BakersTrestle":[Vector2(.56,0),.35,.89],
	"Coopers":[Vector2(.58,0),.27,1.55],"NetFloats":[Vector2(.63,0),.18,1.7],
	"StormLights":[Vector2(.52,0),.18,1.8],"SaltRose":[Vector2(.61,0),.12,1.75],
	"Sailcloth":[Vector2(1.80,0),.10,2.20],"OilCask":[Vector2.ZERO,.38,1.21],
	"HerringCreel":[Vector2.ZERO,.22,.36],"LobsterPot":[Vector2(.17,0),.23,.50],
	"Stoneware":[Vector2(.19,0),.18,.54],"Citrus":[Vector2(.16,0),.18,.41],
	"MapPress":[Vector2(.55,0),.22,1.48],"BeaconOptic":[Vector2.ZERO,.27,1.25],
	"Hydrangea":[Vector2.ZERO,.23,.55],"SailBolts":[Vector2(.26,0),.19,.42],
	"Sheave":[Vector2.ZERO,.32,.60],
}
var world
var _region: Node3D
var _trades: Node3D
var _jobs: Dictionary={}
var _library: bool=false
var _pin:=Vector3.ZERO
var _angle:=Basis.IDENTITY
var _meshes: Dictionary={}
var _rng:=RandomNumberGenerator.new()

func dress_quarters(island) -> void:
	world=island
	_rng.seed=308017
	_begin(world.get_node("GreybayMarketQuarter"))
	_market()
	_homes()
	_working_quay()
	_almanac_front()
	_flush()
	_village_gardens()
	_begin(world.get_node("BeaconCourt"))
	_beacon_yard()
	_flush()
	_beacon_gardens()

func _begin(area: Node3D) -> void:
	_region=area
	_trades=Node3D.new()
	_trades.name="TradeProps"
	_region.add_child(_trades)
	_jobs.clear()

func _base(x: float,z: float,yaw: float=0.0) -> void:
	_pin=Vector3(x,0,z)
	if not _library:
		_pin.y=world.ground_height(x,z)
	_angle=Basis(Vector3.UP,deg_to_rad(yaw))

## x/z and yaw are local to the counter, facade or yard set by _base().
## Ground displays take the actual terrain height; mounted objects share the wall's datum.
func _display(id: String,x: float,z: float,yaw: float=0.,scale_factor: float=1.,height: float=0.,mounted: bool=false) -> void:
	var at:=_pin+_angle*Vector3(x,0,z)
	if not mounted and not _library:
		at.y=world.ground_height(at.x,at.z)
	at.y+=height
	var frame:=Transform3D(_angle*Basis(Vector3.UP,deg_to_rad(yaw))*Basis.from_scale(Vector3.ONE*scale_factor),at)
	if not _jobs.has(id): _jobs[id]=[]
	_jobs[id].append(frame)
	if not _library and not mounted and height==0.0 and OCCUPANCY.has(id):
		var footprint: Array=OCCUPANCY[id]
		var span: Vector2=footprint[0]
		var bearings: Array=[0.0] if span==Vector2.ZERO else [-1.0,0.0,1.0]
		if id=="Sailcloth": bearings=[-1.0,1.0]
		for bearing: float in bearings:
			var support:=frame*Vector3(span.x*bearing,0,span.y*bearing)
			world.block_disc(support,footprint[1]*scale_factor,footprint[2]*scale_factor)

func _mesh_of(id: String) -> Mesh:
	if not _meshes.has(id):
		var sample: Node3D=CATALOG[id].instantiate()
		var parts: Array=sample.find_children("*","MeshInstance3D",true,false)
		if sample is MeshInstance3D: parts.push_front(sample)
		_meshes[id]=parts.front().mesh if parts.size()==1 else null
		sample.free()
	return _meshes[id]

func _flush() -> void:
	for id: String in _jobs:
		var frames: Array=_jobs[id]
		var model:=_mesh_of(id)
		if model==null:
			for frame: Transform3D in frames:
				var complete: Node3D=CATALOG[id].instantiate()
				complete.transform=frame
				_trades.add_child(complete)
			continue
		var mesh:=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.mesh=model
		mesh.instance_count=frames.size()
		var origin:=Vector3.ZERO
		for pose: Transform3D in frames: origin+=pose.origin
		origin/=frames.size()
		for i in frames.size():
			var pose: Transform3D=frames[i]
			pose.origin-=origin
			mesh.set_instance_transform(i,pose)
		var item:=MultiMeshInstance3D.new()
		item.name=id
		item.position=origin
		item.multimesh=mesh
		item.visibility_range_end=105.0
		_trades.add_child(item)
	_jobs.clear()

func _market() -> void:
	# One bright fruit cart addresses the fishmonger across the old market lane.
	_base(-34.92,32.35,110)
	_display("OrchardCart",0,0)
	_display("Citrus",-1.07,-.56,11,.93)
	_display("Citrus",-1.31,.24,-16,.83)
	_display("OilCask",1.04,-.42,7,.74)
	_display("Stoneware",1.15,.32,-5,.65)
	# The baker faces the square from the dry side of the smith's lane.
	_base(-35.25,25.83,8)
	_display("BakersTrestle",0,0)
	_display("Stoneware",1.08,-.06,12,.83)
	_display("Citrus",-1.10,-.22,-7,.71)
	_display("Hydrangea",1.75,-.21,64,.72)
	# Retailed fish, on the otherwise bare strip at the back of the old counter.
	_base(-32.1,31.3)
	_display("HerringCreel",-.68,-.39,-12,.69,1.017,true)
	_display("HerringCreel",.46,-.43,14,.63,1.017,true)
	_display("HangingHerring",1.38,.74,0,.88,1.11,true)
	_display("LobsterPot",1.72,-.29,82,.77)
	_display("HerringCreel",1.84,.46,-30,.91)
	# Only the cooper uses a hoop bench; casks progress from repair to dispatch.
	_base(-43.3,26.7,0)
	_display("Coopers",-1.39,1.42,-22,1.05)
	_display("OilCask",-2.22,1.07,8,.91)
	_display("OilCask",-2.17,.02,-20,.80)
	_display("Sheave",-2.51,1.83,5,.65)
	_display("Stoneware",.62,1.37,-4,.71)
	_display("SailBolts",1.53,1.40,7,.72)

func _homes() -> void:
	# Sailmaker's sunny gable, drying strip and the narrower north-facing workyard.
	_base(-30,36)
	_display("SaltRose",2.85,1.00,90,1.07)
	_display("SaltRose",2.85,-.65,90,.93)
	_display("Hydrangea",2.94,1.99,35,.94)
	_display("Hydrangea",-1.94,2.80,-15,.78)
	_display("Sailcloth",5.37,-.26,77,.91)
	_display("Stoneware",4.99,-1.99,-12,.83)
	_display("SailBolts",5.76,-1.32,92,.66)
	_display("ShellValance",-.94,2.57,0,.79,1.85,true)
	# Baskets and hand-painted pottery follow the curved potter's kiln wall.
	_base(-43,43)
	_display("SaltRose",-1.97,.56,-65,.96)
	_display("Hydrangea",-1.65,1.61,32,.80)
	_display("Stoneware",.13,2.05,-9,1.0)
	_display("Stoneware",.79,2.38,27,.78)
	_display("Citrus",-1.38,2.11,-26,.67)
	_display("ShellValance",-.51,1.85,0,.72,2.1,true)
	# Mark the canvas loft's working face with cut sailcloth and the hanging bolts.
	_base(-35,45)
	_display("Sailcloth",-3.04,-1.93,74,.95)
	_display("SailBolts",-2.99,-.18,72,1.0)
	_display("SailBolts",-2.92,.71,86,.73)
	_display("StormLights",-2.69,1.87,-92,.87)
	_display("PilotFlags",0,2.30,0,.91,2.98,true)

func _working_quay() -> void:
	# Dried nets and freshly landed baskets flank the auction. Keep its sales counter clear.
	_base(-53.30,28.25,-20)
	_display("NetFloats",-.89,-1.60,0,.94)
	_display("LobsterPot",1.51,-1.69,14,.96)
	_display("LobsterPot",1.01,-2.27,-12,.78)
	_display("HerringCreel",1.99,-2.16,-12,1.0)
	_display("HerringCreel",2.01,1.16,-11,.8)
	_display("LobsterPot",-2.42,-.21,92,.88)
	_display("HerringCreel",-2.53,.63,8,.77)
	_display("PilotFlags",0,-1.27,0,.89,3.07,true)
	# Pilot cottage acts as the quay office with its own fare and catch board.
	_base(-49,29)
	_display("ShellValance",.90,1.89,0,.68,2.10,true)
	_display("HangingHerring",-1.52,1.88,0,1.01,1.47,true)
	_display("OilCask",1.78,2.02,7,.73)
	_display("BoundFolios",1.79,2.01,16,.91,.891)
	_display("LobsterPot",-2.32,-.86,101,.76)
	_display("LobsterPot",-2.81,-1.54,46,.69)
	# Materials for the net-loft crew sit in the lee of the warehouse.
	_base(-46,35)
	_display("PilotFlags",0,2.30,0,.92,3.19,true)
	_display("SailBolts",-2.62,-.82,78,.89)
	_display("LobsterPot",-2.73,.46,84,.83)
	_display("HerringCreel",-2.91,1.26,-25,.77)
	_display("NetFloats",2.59,-.20,88,.83)
	_display("Stoneware",2.72,.98,74,.79)
	# A small loading pile, above the tide and behind the net-loft posts.
	_base(-56.53,32.72,25)
	_display("LobsterPot",-1.22,-.84,-9,.94)
	_display("LobsterPot",-.35,-1.06,12,.83)
	_display("HerringCreel",.51,-.81,34,.85)
	_display("Sheave",1.46,-.72,16,.82)

func _almanac_front() -> void:
	_base(-29.6,20.1)
	_display("ShellValance",-2.28,2.85,0,.84,2.37,true)
	_display("ShellValance",2.28,2.85,0,.84,2.37,true)
	_display("MapPress",3.35,2.99,-25,.73)
	_display("BoundFolios",3.30,3.01,-16,.75,1.10)
	_display("Hydrangea",-3.05,3.05,-12,.76)
	_display("Hydrangea",3.84,2.44,22,.83)
	_display("SaltRose",-3.59,1.46,-89,1.0)
	_display("SaltRose",-3.59,-.13,-89,.92)
	_display("Stoneware",-3.88,2.82,-21,.71)

func _beacon_yard() -> void:
	_base(41,27.2)
	_display("BeaconOptic",4.32,4.32,-18,1.17)
	_display("StormLights",5.29,.78,124,.96)
	_display("OilCask",5.84,-.03,11,.86)
	_display("SailBolts",5.62,-.86,86,.79)
	_display("Stoneware",4.78,1.81,83,.72)
	_display("Hydrangea",-2.90,2.20,-4,.94)
	_display("Hydrangea",-2.32,2.77,24,.71)
	_display("MapPress",-4.05,-.26,-92,.91)
	_display("BoundFolios",-4.05,-.39,-102,.78,1.37)
	_display("StormLights",-5.14,10.72,16,.78)
	_display("SailBolts",-6.06,10.45,9,.72)
	_display("Hydrangea",5.23,5.04,6,.84)

func _ribbon(bed: Plants,points: Array,count: int,spread: float,set_id: int) -> void:
	var length_m:=0.0
	var runs:=PackedFloat32Array([0.0])
	for k in range(1,points.size()):
		length_m+=points[k-1].distance_to(points[k])
		runs.append(length_m)
	for k in count:
		var dist:=length_m*(k+.5)/count
		var j:=0
		while j<points.size()-2 and dist>runs[j+1]: j+=1
		var a: Vector2=points[j]
		var b: Vector2=points[j+1]
		var perp:=a.direction_to(b).orthogonal()
		var loc:=a.lerp(b,(dist-runs[j])/(runs[j+1]-runs[j]))+perp*(_rng.randf_range(-.23,.23)+(.53 if k%2 else -.53))*spread
		var species: int=[[0,0,1,0,2,0,1,2],[1,1,2,0,1,2,3,1],[0,1,0,3,0,2,0,1],[2,3,1,2,2,3,0,1]][set_id][k%8]
		var scale_factor:=_rng.randf_range(.73,1.05) if species<2 else _rng.randf_range(.69,.91)
		bed.plant(species,world._point(loc.x,loc.y),scale_factor,_rng.randf()*TAU)

func _beds() -> Plants:
	var bed:=Plants.new()
	for kind in ["SeaThrift","SeaKale","SeaBent","Marram"]: bed.add_static(world.landscape_mesh(kind))
	return bed

func _finish_beds(bed: Plants) -> void:
	var gardens:=Node3D.new()
	gardens.name="GardenBorders"
	_region.add_child(gardens)
	bed.finish(gardens)

func _village_gardens() -> void:
	var bed:=_beds()
	# Perennial ribbons follow walls and the pockets left outside each curb.
	_ribbon(bed,[Vector2(-23.02,38.17),Vector2(-23.81,37.0),Vector2(-24.0,34.18)],26,.51,2)
	_ribbon(bed,[Vector2(-32.70,38.95),Vector2(-33.09,37.42),Vector2(-33.26,33.78)],30,.46,0)
	_ribbon(bed,[Vector2(-26.16,38.27),Vector2(-26.48,37.50),Vector2(-26.53,34.25)],25,.47,2)
	_ribbon(bed,[Vector2(-32.82,25.19),Vector2(-33.28,24.43),Vector2(-33.43,22.23)],20,.44,0)
	_ribbon(bed,[Vector2(-25.81,24.0),Vector2(-25.35,22.89),Vector2(-25.38,20.22)],24,.65,0)
	_ribbon(bed,[Vector2(-33.90,20.65),Vector2(-33.72,19.16),Vector2(-33.51,17.50)],18,.53,1)
	_ribbon(bed,[Vector2(-42.12,38.33),Vector2(-43.73,38.09),Vector2(-45.16,37.76)],20,.49,0)
	_ribbon(bed,[Vector2(-44.75,45.60),Vector2(-45.41,44.72),Vector2(-45.65,42.12)],22,.67,2)
	_ribbon(bed,[Vector2(-38.29,43.22),Vector2(-38.31,45.17),Vector2(-37.84,47.03)],20,.52,1)
	_ribbon(bed,[Vector2(-35.80,24.29),Vector2(-34.94,23.44),Vector2(-34.94,21.83)],16,.58,2)
	_ribbon(bed,[Vector2(-49.88,25.56),Vector2(-51.3,25.76),Vector2(-52.65,25.37)],19,.69,3)
	_ribbon(bed,[Vector2(-56.23,34.62),Vector2(-55.07,34.11),Vector2(-53.13,34.05)],17,.58,3)
	_finish_beds(bed)

func _beacon_gardens() -> void:
	var bed:=_beds()
	_ribbon(bed,[Vector2(38.39,38.12),Vector2(39.83,38.64),Vector2(41.68,38.74)],24,.67,0)
	_ribbon(bed,[Vector2(47.08,32.79),Vector2(48.02,31.17),Vector2(48.13,29.35)],25,.57,1)
	_ribbon(bed,[Vector2(36.91,28.57),Vector2(37.30,27.42),Vector2(37.47,25.21)],24,.48,2)
	_ribbon(bed,[Vector2(42.11,23.59),Vector2(43.79,24.05),Vector2(45.11,25.27)],20,.58,3)
	_finish_beds(bed)

func dress_reading_room(room: Node3D) -> Array[Rect2]:
	_library=true
	_begin(room)
	_base(0,0)
	_display("KeelRibs",0,0)
	_display("AtollGlass",-3.92,-5.03,0,1.04,2.19)
	_display("Almanac",-4.18,3.82,134,1.0)
	_display("Almanac",4.12,3.83,-137,1.0)
	# The wall map and armillary face each other across the original reading aisle.
	_display("Archipelago",-5.41,2.45,90,1.13,2.32)
	_display("MapPress",-5.05,2.34,90,1.13)
	_display("BoundFolios",-5.04,2.69,83,.85,1.71)
	_display("BeaconOptic",-4.28,-4.21,142,1.05)
	_display("Archipelago",3.20,5.25,180,.83,2.16)
	_display("MapPress",5.16,2.67,-90,1.11)
	_display("Armillary",5.12,2.32,-23,.77,1.68)
	_display("BoundFolios",5.06,3.03,-66,.74,1.68)
	_display("BoundFolios",-3.29,1.60,29,.83,1.04)
	_display("Hydrangea",-5.11,3.71,52,.81)
	_display("Stoneware",5.18,3.88,-79,.66)
	_flush()

	# These furnishings leave the aisle between the old ledger desk, shelves and exit clear.
	var occupied: Array[Rect2]=[Rect2(-5.40,1.49,.67,1.74),Rect2(4.80,1.80,.68,1.72),
		Rect2(-4.55,3.44,.75,.76),Rect2(3.76,3.45,.75,.76),Rect2(-4.62,-4.52,.68,.64)]
	var static_fittings:=StaticBody3D.new()
	static_fittings.name="ReadingFurnitureCollision"
	room.add_child(static_fittings)
	for footprint in occupied:
		var box:=BoxShape3D.new()
		box.size=Vector3(footprint.size.x,1.12,footprint.size.y)
		var collider:=CollisionShape3D.new()
		collider.shape=box
		collider.position=Vector3(footprint.get_center().x,.56,footprint.get_center().y)
		static_fittings.add_child(collider)
	return occupied
