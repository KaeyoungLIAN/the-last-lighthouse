extends RefCounted
## The upper and lower streets meet around the same tidal harbour. Buildings are
## batched by kit and quarter so the far bank reads as a single working settlement.
const Plan := preload("graybay_plan.gd")
const Streets := preload("graybay_streets.gd")
const KIT := {
	"hall":preload("res://assets/environment/architecture/public_buildings/ENV_Hall_MarinersGuild_01.glb"),
	"row":preload("res://assets/environment/architecture/houses/ENV_House_CoppersmithRow_01.glb"),
	"kitchen":preload("res://assets/environment/architecture/houses/ENV_House_TerraceKitchen_01.glb"),
	"loft":preload("res://assets/environment/architecture/warehouses/ENV_Loft_Cordwainer_01.glb"),
	"net":preload("res://assets/environment/architecture/shops/ENV_Shed_NetMenders_01.glb"),
	"slip":preload("res://assets/environment/architecture/warehouses/ENV_Shed_KeelSlip_01.glb"),
	"pilot":preload("res://assets/environment/architecture/public_buildings/ENV_Tower_PilotsBelvedere_01.glb")
}
const SKIFF := preload("res://assets/environment/harbor/boats/ENV_Boat_LakeTender_01.glb")
const KETCH := preload("res://assets/environment/harbor/boats/ENV_Boat_EstuaryKetch_01.glb")
const CRANE := preload("res://assets/environment/harbor/docks/ENV_Crane_DocksideTreadwheel_01.glb")
const SEAT := preload("res://assets/environment/props/furniture/ENV_Bench_HarborSeat_01.glb")
const MESH_PAINT := preload("res://assets/environment/materials/MAT_Pigment_Vertex.tres")
const PANE := preload("res://assets/environment/materials/MAT_Glass_Honey.tres")
var w
var district := Node3D.new()
var facades := ShaderMaterial.new()
var lots := {}
var rng := RandomNumberGenerator.new()
var pennants := SurfaceTool.new()

func build(world) -> void:
	w=world
	rng.seed=411973
	district.name="GreybayQuarters"
	w.add_child(district)
	facades.shader=preload("graybay_facade.gdshader")
	facades.set_shader_parameter("brush",preload("res://assets/environment/materials/brushes/Grain.png"))
	var lanes: Array=[]
	for i in Plan.LANES.size():
		lanes.append([Plan.LANES[i],Plan.WIDTHS[i],i in [0,1,5]])
	Streets.new().build_extension(w,"LowerQuay",lanes.slice(0,1),[[Vector2(-91.8,37.7),1.91,4]],[Color("#899e9c"),Color("#a2aca3"),Color("#879995")])
	Streets.new().build_extension(w,"TerraceLanes",lanes.slice(1,5),[[Vector2(-79,57),2.38,4]],[Color("#b58e73"),Color("#bc9f81"),Color("#ab8c78"),Color("#c5ad90")])
	Streets.new().build_extension(w,"GuildForecourt",lanes.slice(5),[[Vector2(-28.5,11),2.7,5]],[Color("#9aaba2"),Color("#bcbaa6"),Color("#a7b1a7")])
	for i in Plan.PLOTS.size(): _house(Plan.PLOTS[i],i)
	_finish_lots()
	_piers()
	_overlook()
	_slope_gardens()
	preload("graybay_quarter_workyards.gd").new().build(w,district)
	_sign(Vector2(-60.4,30.56),"渔栈码头",60)
	_sign(Vector2(-27.8,8.33),"海员公所",8)
	_sign(Vector2(-79.9,59.46),"风铃坡望台",153)
	for xy: Vector2 in [Vector2(-62.8,31.1),Vector2(-80.2,32.9),Vector2(-88.0,44.6),Vector2(-70.1,48.45),Vector2(-60.5,58.6),Vector2(-36.4,14.2),Vector2(-22.5,14.2)]:
		w._lamp(w._point(xy.x,xy.y),2.55)
	pennants.begin(Mesh.PRIMITIVE_TRIANGLES)
	_line(Vector2(-88.7,47.4),Vector2(-81.7,44.4),3.6,0)
	_line(Vector2(-77.8,49.1),Vector2(-75.0,44.0),3.75,1)
	_line(Vector2(-63.9,48.1),Vector2(-60.8,43.3),3.6,1)
	_line(Vector2(-74.8,60.2),Vector2(-77.1,55.4),3.72,0)
	_line(Vector2(-34.1,10.95),Vector2(-31.5,15.4),3.68,0)
	var fabric:=MeshInstance3D.new()
	fabric.name="LinenAndSignalLines"
	fabric.mesh=pennants.commit()
	var dye:=ShaderMaterial.new()
	dye.shader=preload("harbor_cloth.gdshader")
	fabric.material_override=dye
	district.add_child(fabric)

func _house(plot: Array,index: int) -> void:
	var id:String=plot[0]
	var at:=Vector2(plot[1],plot[2])
	var yaw:=deg_to_rad(plot[3])
	var scale_factor:float=plot[4]
	var size:Vector2=Plan.BUILDING_SIZES[id]*scale_factor
	var high:float=w.ground_height(at.x,at.y)
	var low:=high
	for x:float in [-.47,.47]:
		for z:float in [-.47,.47]:
			var p:=at+Vector2(size.x*x,size.y*z).rotated(-yaw)
			var h:float=w.ground_height(p.x,p.y)
			high=maxf(high,h)
			low=minf(low,h)
	var y:=high-.055
	var pos:=Vector3(at.x,y,at.y)
	if high-low>.16:
		w.model("box",Vector3(at.x,(y+low)*.5-.15,at.y),Vector3(size.x,(y-low)+.32,size.y),"#8c8473",yaw)
	if id=="slip":
		w.block_rotated_box(pos+Basis(Vector3.UP,yaw)*Vector3(0,0,-size.y*.44),Vector3(size.x,.98,.29),yaw)
		w.block_rotated_box(pos,Vector3(size.x*.82,1.10,size.y*.35),yaw)
	else:
		w.block_rotated_box(pos-Vector3.UP*.36,Vector3(size.x,5.4*scale_factor+.36,size.y),yaw)
	var key: String=id+("_Parish" if at.y<22 else ("_Quay" if at.y<40 else "_Heights"))
	if not lots.has(key): lots[key]=[]
	lots[key].append([Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_factor),pos),Color(fmod(index*.618,1.),fmod(index*.793,1.),0,1)])

func _finish_lots() -> void:
	for key:String in lots:
		var source:Node3D=KIT[key.get_slice("_",0)].instantiate()
		var part:MeshInstance3D=source.find_child("*",true,false) as MeshInstance3D
		if not part: part=source.find_children("*","MeshInstance3D",true,false)[0]
		var batch:=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.use_colors=true
		batch.use_custom_data=true
		batch.mesh=part.mesh
		batch.instance_count=lots[key].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i,lots[key][i][0]*part.transform)
			batch.set_instance_color(i,Color.WHITE)
			batch.set_instance_custom_data(i,lots[key][i][1])
		# A duplicated mesh shares Godot's surfaces and LOD index buffers with the
		# imported geometry. Its two material slots are specific to the village.
		var painted:Mesh=part.mesh.duplicate()
		for i in painted.get_surface_count():
			painted.surface_set_material(i,w._quarter_glass if part.mesh.surface_get_material(i)==PANE else facades)
		batch.mesh=painted
		var built:=MultiMeshInstance3D.new()
		built.name=key
		built.multimesh=batch
		district.add_child(built)
		source.free()

func _beam(a:Vector3,b:Vector3,r:float,dye:String) -> void:
	var d:=b-a
	w.model("6_100",(a+b)*.5,Vector3(r,d.length(),r),dye,atan2(-d.z,d.x),false,acos(clampf(d.normalized().y,-1,1)))

func _rope(a:Vector3,b:Vector3,sag:float,dye:String) -> void:
	var prev:=a
	var steps:=maxi(4,ceili(a.distance_to(b)/.48))
	for i in range(1,steps+1):
		var t:=float(i)/steps
		var next:=a.lerp(b,t)-Vector3.UP*(4*t*(1-t)*sag)
		_beam(prev,next,.032,dye)
		prev=next

func _piers() -> void:
	for reach:Array in Plan.PILINGS:
		var a:Vector2=reach[0]
		var b:Vector2=reach[1]
		var half:float=reach[2]
		var dir:=a.direction_to(b)
		var side:=dir.orthogonal()
		var yaw:=atan2(dir.x,dir.y)
		var count:=ceili(a.distance_to(b)/.25)
		w._expedition._register(a,b,Plan.DECK,Plan.DECK,half)
		var mid:=(a+b)*.5
		var collision:=CollisionShape3D.new()
		var box:=BoxShape3D.new()
		box.size=Vector3(half*2,.18,a.distance_to(b)+.05)
		collision.shape=box
		collision.position=Vector3(mid.x,Plan.DECK-.09,mid.y)
		collision.rotation.y=yaw
		w._solid.add_child(collision)
		for i in count:
			var p:=a.lerp(b,(i+.5)/count)
			w.model("box",Vector3(p.x,Plan.DECK-.083,p.y),Vector3(2*half+rng.randf_range(-.045,.045),.165,a.distance_to(b)/count-.012),["#9a7b63","#ab8c70","#9f8974","#947965"][rng.randi_range(0,3)],yaw)
		for i in range(0,count+1,10):
			var p:=a.lerp(b,float(i)/count)
			for signum:float in [-1,1]:
				var q:=p+side*half*signum
				w.model("8_92",Vector3(q.x,-.045,q.y),Vector3(.22,4.3,.22),"#75634c",yaw)
				w.model("8_100",Vector3(q.x,1.95,q.y),Vector3(.24,.16,.24),"#d3c2a0",yaw)
				w.model("8_100",Vector3(q.x,1.78,q.y),Vector3(.245,.10,.245),"#545d5e",yaw)
	var crane:Node3D=CRANE.instantiate()
	crane.position=Vector3(-88.25,Plan.DECK,22.38)
	crane.rotation.y=-.76
	district.add_child(crane)
	w.block_disc(crane.position,.53,2.9)
	for p:Vector2 in [Vector2(-81.45,23.2),Vector2(-68.0,20.0),Vector2(-86.5,22.75)]:
		w._lamp(Vector3(p.x,Plan.DECK,p.y),1.65)
	for item:Array in [[KETCH,Vector2(-72.5,15.6),-.19,1.13],[SKIFF,Vector2(-86.4,24.95),1.38,1.0],[SKIFF,Vector2(-63.6,21.9),-.05,.84]]:
		var boat:Node3D=item[0].instantiate()
		boat.position=Vector3(item[1].x,-.12,item[1].y)
		boat.rotation.y=item[2]
		boat.scale=Vector3.ONE*float(item[3])
		w._water.add_child(boat)
	_rope(Vector3(-74.4,1.85,18.0),Vector3(-74.1,.72,16.1),.27,"#8c7859")

func _overlook() -> void:
	var a:Vector2=Plan.BALCONY[0]
	var b:Vector2=Plan.BALCONY[1]
	var h:float=w._surface_height(a.x,a.y)+.04
	var center:=(a+b)*.5
	var half:=1.45
	w._expedition._register(a,b,h,h,half)
	w.model("box",Vector3(center.x,h-.15,center.y),Vector3(half*2,.30,a.y-b.y),"#8d8a7b")
	var deck:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(half*2,.18,a.y-b.y)
	deck.shape=shape
	deck.position=Vector3(center.x,h-.09,center.y)
	w._solid.add_child(deck)
	for x:float in [-half+.08,half-.08]:
		for i in 4:
			var p:=a.lerp(b,i/3.)
			var s:=Vector3(p.x+x,h,p.y)
			var ground:float=w._surface_height(s.x,s.z)
			w.model("box",Vector3(s.x,(ground+h)*.5-.07,s.z),Vector3(.33,maxf(.23,h-ground+.15),.38),"#9a9788")
			w.model("box",s+Vector3.UP*.34,Vector3(.10,.68,.09),"#6a6659")
		_beam(Vector3(a.x+x,h+.7,a.y),Vector3(b.x+x,h+.7,b.y),.097,"#9e8971")
	_beam(Vector3(b.x-half,h+.65,b.y),Vector3(b.x+half,h+.65,b.y),.085,"#9e8971")

func _slope_gardens() -> void:
	var plants:=preload("coastal_plants.gd").new()
	plants.load_meadow(w)
	for item:Array in [[-66.4,38.3,1.65],[-55.2,44.1,1.19],[-71.4,49.9,1.23],[-62.2,53.5,1.42],[-77.9,60.0,1.34],[-81.4,55.7,1.03],[-23.8,8.5,1.25],[-32.9,16.0,1.45],[-89.5,36.0,1.05]]:
		var p:=Vector2(item[0],item[1])
		var radius:float=item[2]
		for i in 21:
			var q:=p+Vector2.from_angle(i*2.4+rng.randf_range(-.22,.22))*sqrt(float(i)/21)*radius
			if w._road_distance(q)>1.63 and not w.blocked(q):
				plants.plant(2 if i%3 else 3,w._point(q.x,q.y),rng.randf_range(.63,1.09),rng.randf()*TAU)
	plants.finish(district)
	for s:Array in [[-82.15,57.1,72],[-24.4,14.3,-19],[-92.4,35.1,5]]:
		var bench:Node3D=SEAT.instantiate()
		bench.position=w._point(s[0],s[1])
		bench.rotation.y=deg_to_rad(s[2])
		district.add_child(bench)

func _sign(p:Vector2,caption:String,yaw_degrees:float) -> void:
	var base:Vector3=w._point(p.x,p.y)
	var yaw:=deg_to_rad(yaw_degrees)
	var post:=base+Vector3.UP*1.47
	w.model("box",base+Vector3.UP*.89,Vector3(.13,1.78,.13),"#78634a",yaw)
	w.model("box",post,Vector3(1.50,.46,.10),"#365854",yaw)
	var label:=Label3D.new()
	label.text=caption
	label.font_size=49
	label.pixel_size=.0051
	label.position=post+Vector3(sin(yaw)*.061,0,cos(yaw)*.061)
	label.rotation.y=yaw
	label.outline_size=1
	label.modulate=Color("#f7e8c9")
	label.visibility_range_end=18
	district.add_child(label)

func _line(a:Vector2,b:Vector2,height:float,linen:int) -> void:
	var left:Vector3=w._point(a.x,a.y)+Vector3.UP*height
	var right:Vector3=w._point(b.x,b.y)+Vector3.UP*(height+.16)
	for end:Vector3 in [left,right]:
		_beam(end-Vector3.UP*(height+.35),end+Vector3.UP*.09,.085,"#795d46")
	_rope(left,right,.37,"#836e55")
	var zig:=a.direction_to(b)
	var along:=Vector3(zig.x,0,zig.y)
	for i in 7:
		var t:float=(i+.63)/7.4
		var top:=left.lerp(right,t)-Vector3.UP*(4*t*(1-t)*.37)
		var width:=.22 if linen==0 else .32
		var height2:=.44 if linen==0 else .68 if i%2 else .43
		var tint:=Color(["db8463","ecd299","6ba6a5","a8b199"][i%4]) if linen==0 else Color(["eee0ba","a9bbaf","c78778","c4bdab"][i%4])
		var a1:=top-along*width
		var b1:=top+along*width
		var a2:=top-along*width*.84-Vector3.UP*height2
		var b2:=top+along*width*.82-Vector3.UP*(height2*.96)
		if linen==0: a2=top-Vector3.UP*height2
		var points:=[a1,b1,a2] if linen==0 else [a1,b1,b2,a1,b2,a2]
		for pt:Vector3 in points:
			pennants.set_color(tint.srgb_to_linear())
			pennants.set_uv(Vector2(0,1 if pt.y<top.y-.13 else 0))
			pennants.set_normal(Vector3(zig.y,.12,-zig.x).normalized())
			pennants.add_vertex(pt)
