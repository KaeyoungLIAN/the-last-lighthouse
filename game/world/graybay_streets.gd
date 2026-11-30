extends RefCounted
## The street survey is in terrain metres. Kerbs sit outside the clear walking width.
const BENCH := preload("res://assets/environment/props/furniture/ENV_Bench_HarborSeat_01.glb")
const HOLLY := preload("res://assets/environment/props/decorations/ENV_Planter_SeaHolly_01.glb")
const SPRING := preload("res://assets/environment/architecture/small_structures/ENV_Well_PilotSpring_01.glb")
const AUCTION := preload("res://assets/environment/architecture/shops/ENV_Market_AuctionSail_01.glb")
const NET_RACK := preload("res://assets/environment/harbor/fishing_equipment/ENV_Rack_NetLoft_01.glb")
const SKIFF := preload("res://assets/environment/harbor/boats/ENV_Boat_LakeTender_01.glb")
const BARROW := preload("res://assets/environment/harbor/harbor_props/ENV_Salt_Barrow_01.glb")
const PlantBatches := preload("coastal_plants.gd")
const STONE_PAINT := preload("res://world/graybay_masonry.gdshader")
const STONE_BRUSH := preload("res://assets/environment/materials/brushes/Mineral.png")
const SETTS := [Color("#ad9b86"),Color("#bfac91"),Color("#a99d90"),Color("#c0b49c"),Color("#a79d8e")]
const BLUE_SETTS := [Color("#879c98"),Color("#93a6a1"),Color("#a0aca2"),Color("#8f9d9a")]
const COPING := Color("#cabda5")
const MORTAR := Color("#766f66")
const TURQUOISE := Color("#387875")
const BRASS := Color("#bf9b65")
const MARKET := Vector2(-38.6,31.3)
const SPRING_COURT := Vector2(-42.36,34.56)
const LIBRARY := Vector2(-29.6,24.35)
const CAPE := Vector2(41,33.2)
var world
var batch: SurfaceTool
var garden: PlantBatches
var region: Node3D
var random := RandomNumberGenerator.new()
var plazas: Array[Vector3] = []
var level := .021
var paved_cells: Dictionary = {}

func build(island) -> void:
	world = island
	paved_cells=world.get_meta(&"street_paving",{})
	world.set_meta(&"street_paving",paved_cells)
	random.seed = 78124
	_begin("GreybayMarketQuarter")
	_court(MARKET,3.25,7)
	_court(LIBRARY,2.58,5)
	_court(SPRING_COURT,1.68,3)
	_lane([Vector2(-28.9,39.55),Vector2(-32.4,40.02),Vector2(-34.7,39.5),Vector2(-38.15,36.3),MARKET],2.60,true)
	_lane([MARKET,Vector2(-36.5,29.05),Vector2(-32.8,28.26),Vector2(-29.1,28.45),LIBRARY],2.78,true)
	_lane([MARKET,Vector2(-39.9,28.1),Vector2(-37.4,23.6),Vector2(-36.8,19.15)],2.55,false)
	_lane([MARKET,Vector2(-42.3,32.1),Vector2(-47.3,32.2),Vector2(-51.65,32.15),Vector2(-54.6,30.8),Vector2(-57.9,27.8)],3.02,true)
	_lane([Vector2(-47.3,32.1),Vector2(-50.15,34.8),Vector2(-49.1,37.6),Vector2(-46.0,38.45)],1.73,false)
	_lane([Vector2(-27.8,28.3),Vector2(-25.0,26.5),Vector2(-21.4,24.4),Vector2(-18.4,24.5)],2.08,false)
	# Kitchen plots flank the stoop, with a break to either side of the approach.
	_border([Vector2(-33.7,33.35),Vector2(-33.82,36.9),Vector2(-33.4,38.7)],.44)
	_border([Vector2(-22.50,38.55),Vector2(-23.67,37.52),Vector2(-24.01,34.9)],.32)
	_border([Vector2(-33.4,22.55),Vector2(-33.35,24.9),Vector2(-32.65,25.75)],.47)
	_border([Vector2(-27.17,24.7),Vector2(-26.0,24.1),Vector2(-25.88,21.95)],.46)
	_place(BENCH,Vector2(-26.86,25.13),-52)
	_place(BENCH,Vector2(-42.65,37.65),100)
	_place(HOLLY,Vector2(-32.59,37.96),-24)
	_place(HOLLY,Vector2(-27.18,38.1),87)
	_place(HOLLY,Vector2(-32.16,23.53),35)
	_place(HOLLY,Vector2(-27.09,23.13),-12)
	_plant_bed(Vector2(-33.15,35.85),Vector2(.42,1.62),18)
	_plant_bed(Vector2(-23.22,36.30),Vector2(.39,1.08),17)
	_plant_bed(Vector2(-32.81,23.59),Vector2(.28,.83),11)
	_plant_bed(Vector2(-26.53,22.62),Vector2(.36,.77),9)
	# Fish auction hall sits on the dry lip of the working inlet.
	_place(AUCTION,Vector2(-53.30,28.25),-20)
	_place(NET_RACK,Vector2(-56.53,32.72),25)
	_place(BARROW,Vector2(-51.1,31.0),42)
	_place(SPRING,Vector2(-42.36,34.56),-12)
	world.block_disc(_foot(Vector2(-42.36,34.56)),.95,1.25)
	_quay()
	_finish()
	_begin("BeaconCourt")
	_court(CAPE,3.55,8)
	_lane([Vector2(28.4,25.46),Vector2(33.1,27.6),Vector2(36.9,30.25),CAPE],2.35,true)
	_border([Vector2(38.89,37.62),Vector2(39.72,38.06),Vector2(41.06,38.19)],.49)
	_border([Vector2(46.5,32.45),Vector2(47.31,31.23),Vector2(47.56,29.92)],.52)
	_place(BENCH,Vector2(46.56,30.89),-75)
	_place(BENCH,Vector2(40.03,37.41),0)
	_place(HOLLY,Vector2(41.45,38.23),14)
	_place(HOLLY,Vector2(38.57,37.80),11)
	_plant_bed(Vector2(47.66,31.23),Vector2(.37,1.15),14)
	_finish()

	preload("graybay_trade.gd").new().dress_quarters(world)

## Build a linked district with the same curb heights and shared planting exclusions.
## Each lane is [points, clear_width, has_drain]. Each court is [center, radius, bands].
func build_extension(island, label: String, lanes: Array, courts: Array=[], palette: Array=[]) -> void:
	world=island
	paved_cells=world.get_meta(&"street_paving",{})
	world.set_meta(&"street_paving",paved_cells)
	random.seed=78124+absi(label.hash())
	_begin(label)
	for court: Array in courts:
		_court(court[0],court[1],court[2])
	for lane: Array in lanes:
		_lane(lane[0],lane[1],lane[2],palette)
	_finish()

func _begin(label: String) -> void:
	region=Node3D.new()
	region.name=label
	world.add_child(region)
	garden=PlantBatches.new()
	for species in ["SeaThrift","SeaKale","SeaBent"]:
		garden.add_static(world.landscape_mesh(species))
	batch=SurfaceTool.new()
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint:=ShaderMaterial.new()
	paint.shader=STONE_PAINT
	paint.set_shader_parameter("mineral",STONE_BRUSH)
	batch.set_material(paint)
	plazas.clear()
	level=.021

func _finish() -> void:
	garden.finish(region)
	var stones:=MeshInstance3D.new()
	stones.name="MasonryAndInlays"
	batch.index()
	stones.mesh=batch.commit()
	region.add_child(stones)

func _foot(p: Vector2, rise: float=0.0) -> Vector3:
	return Vector3(p.x,world.ground_height(p.x,p.y)+rise,p.y)

func _triangle(a: Vector3,b: Vector3,c: Vector3,color: Color,towards: Vector3) -> void:
	var norm:=(b-a).cross(c-a).normalized()
	if norm.is_zero_approx(): return
	if norm.dot(towards)<0:
		var swap:=b
		b=c
		c=swap
		norm=-norm
	for p: Vector3 in [a,c,b]:
		batch.set_normal(norm)
		batch.set_color(color.srgb_to_linear().darkened(.38))
		batch.set_uv(Vector2(p.x+p.y*.48,p.z+p.y*.24)*.54)
		batch.add_vertex(p)

func _slab(corners: PackedVector2Array, height: float, color: Color, depth: float=.027) -> void:
	var roof:=PackedVector3Array()
	var center:=Vector3.ZERO
	for p in corners:
		var v:=_foot(p,height)
		roof.append(v)
		center+=v
	center/=roof.size()
	for i in roof.size():
		var a:=roof[i]
		var b:=roof[(i+1)%roof.size()]
		_triangle(center,a,b,color,Vector3.UP)
		if depth<=0: continue
		var lower:=Vector3.DOWN*depth
		var outward:=(a+b)*.5-center
		outward.y=0
		var edge:=color.darkened(.16)
		_triangle(a,b,b+lower,edge,outward)
		_triangle(b+lower,a+lower,a,edge,outward)

func _course_quad(a: Vector2,b: Vector2,c: Vector2,d: Vector2,height: float,color: Color,joint: float=.017) -> void:
	# A narrow mortar joint and four chipped corners catch the glancing afternoon light.
	var center:=(a+b+c+d)*.25
	var outer:=PackedVector2Array([a,b,c,d])
	var cut:=PackedVector2Array()
	for i in 4:
		var tip:=outer[i].move_toward(center,joint)
		var radius:=random.randf_range(.018,.041)
		cut.append(tip.move_toward(outer[posmod(i-1,4)],radius))
		cut.append(tip.move_toward(outer[(i+1)%4],radius))
	_slab(cut,height,color)

func _lane(points: Array,width: float,drain: bool,palette: Array=[]) -> void:
	var stones: Array=SETTS if palette.is_empty() else palette
	level+=.003
	var line:=Curve2D.new()
	line.bake_interval=.18
	line.add_point(points.front())
	for i in range(1,points.size()-1):
		var p: Vector2=points[i]
		line.add_point(p.lerp(points[i-1],.22))
		line.add_point(p.lerp(points[i+1],.22),p-p.lerp(points[i+1],.22))
	line.add_point(points.back())
	var length:=line.get_baked_length()
	var count:=ceili(length/.40)
	var blocks:=roundi(width/.55)
	for j in count:
		var d0:=length*j/count
		var d1:=length*(j+1)/count
		var a:=line.sample_baked(d0)
		var b:=line.sample_baked(d1)
		if _in_court((a+b)*.5): continue
		_mark_paving((a+b)*.5,width*.5+.43)
		var left:=(b-a).normalized().orthogonal()
		var end_left:=left
		if j>0:
			left=(left+(a-line.sample_baked(maxf(0,d0-.17))).normalized().orthogonal()).normalized()
		if j<count-1:
			end_left=(end_left+(line.sample_baked(minf(length,d1+.17))-b).normalized().orthogonal()).normalized()
		var lo:=-width*.5
		var hi:=width*.5
		_slab(PackedVector2Array([a+left*(lo-.115),a+left*(hi+.115),b+end_left*(hi+.115),b+end_left*(lo-.115)]),level-.017,MORTAR,0)
		var edge:=lo
		for k in blocks+1:
			var next:=minf(hi,lo+width*(k+(.5 if j%2 else 1.0))/blocks)
			if next-edge<.045: continue
			var stone: Color=stones[random.randi_range(0,stones.size()-1)]
			_course_quad(a+left*edge,a+left*next,b+end_left*next,b+end_left*edge,
				level+random.randf_range(-.003,.004),stone)
			edge=next
		for side in [-1.,1.]:
			var i0:float=side*hi
			var i1:float=i0+side*.12
			var tint:=COPING if (j/3)%4 else BLUE_SETTS[1]
			_course_quad(a+left*i0,a+left*i1,b+end_left*i1,b+end_left*i0,level+.014,tint,.007)
		if drain:
			var inner:=a+left*(lo+.03)
			var outer:=a+left*(lo+.155)
			_slab(PackedVector2Array([inner,outer,b+end_left*(lo+.155),b+end_left*(lo+.03)]),level+.014,Color("#687571"),0)
			if j%15 in [4,5]:
				for k in 3:
					var t:=k/3.0
					var q:=inner.lerp(b+end_left*(lo+.03),t)
					var end:=q+left*.121
					var lip:=(b-a).normalized()*.036
					_slab(PackedVector2Array([q,end,end+lip,q+lip]),level+.021,Color("#414f4f"),0)

func _mark_paving(p: Vector2,radius: float) -> void:
	# Half-metre cells also keep grass tufts beside the joint rather than through it.
	var lo:=Vector2i(((p-Vector2.ONE*radius)*2.0).floor())
	var hi:=Vector2i(((p+Vector2.ONE*radius)*2.0).ceil())
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var cell:=Vector2i(x,y)
			if p.distance_squared_to((Vector2(cell)+Vector2.ONE*.5)*.5)<radius*radius:
				paved_cells[cell]=true

func _in_court(p: Vector2) -> bool:
	for circle: Vector3 in plazas:
		if p.distance_to(Vector2(circle.x,circle.y))<circle.z-.11: return true
	return false

func _court(p: Vector2,radius: float,bands: int) -> void:
	plazas.append(Vector3(p.x,p.y,radius))
	_mark_paving(p,radius+.23)
	for band in range(bands):
		var inner:=radius*band/bands
		var outer:=radius*(band+1)/bands
		var count:=maxi(9,roundi(outer*TAU/.55))
		var offset:=.34*(band%2)
		for i in count:
			var a:=TAU*(i+offset)/count
			var b:=TAU*(i+1+offset)/count
			var aa:=Vector2.from_angle(a)
			var bb:=Vector2.from_angle(b)
			var rim:=PackedVector2Array([p+aa*maxf(.006,inner),p+aa*outer,p+bb*outer,p+bb*maxf(.006,inner)])
			_slab(rim,.021,MORTAR,0)
			var palette:=BLUE_SETTS if band in [bands-1,1] else SETTS
			_course_quad(rim[0],rim[1],rim[2],rim[3],.044,palette[random.randi_range(0,palette.size()-1)],.015)
	if p==SPRING_COURT: return
	var hub:=PackedVector2Array()
	for i in 32: hub.append(p+Vector2.from_angle(TAU*i/32)*.89)
	_slab(hub,.053,TURQUOISE)
	if p==MARKET:
		# The auction seal is a two-colour salt cod set into dark sea glass.
		var shape:=PackedVector2Array()
		for q: Vector2 in [Vector2(-.67,-.29),Vector2(-.36,-.11),Vector2(-.04,-.30),Vector2(.40,-.24),Vector2(.68,-.03),Vector2(.45,.16),Vector2(.02,.31),Vector2(-.36,.09),Vector2(-.68,.27)]:
			shape.append(p+q)
		_slab(shape,.062,COPING,0)
		_slab(PackedVector2Array([p+Vector2(.38,-.12),p+Vector2(.47,-.07),p+Vector2(.38,-.015),p+Vector2(.31,-.07)]),.068,TURQUOISE,0)
	elif p==LIBRARY:
		for k in [-1.,1.]:
			var edge:=Vector2(k,0)
			_slab(PackedVector2Array([p+edge*.04+Vector2(0,-.33),p+edge*.57+Vector2(0,-.48),
				p+edge*.61+Vector2(0,.27),p+edge*.05+Vector2(0,.42)]),.062,COPING,0)
			for j in 3:
				var start:=p+edge*.14+Vector2(0,-.16+j*.14)
				var finish:=start+edge*.34+Vector2(0,-.09)
				_slab(PackedVector2Array([start,finish,finish+Vector2(0,.025),start+Vector2(0,.025)]),.068,BRASS,0)
	else:
		for i in 8:
			var needle:=Vector2.from_angle(PI*i/4)
			var n:=needle.orthogonal()*.125
			var end:=p+needle*(.83 if i%2==0 else .52)
			_slab(PackedVector2Array([p,end,p+n]),.062,COPING,0)
			_slab(PackedVector2Array([p,p-n,end]),.062,BRASS,0)

func _border(points: Array,height: float) -> void:
	for i in range(1,points.size()):
		var a: Vector2=points[i-1]
		var b: Vector2=points[i]
		var forward:=(b-a).normalized()
		var side:=forward.orthogonal()*.225
		var count:=ceili(a.distance_to(b)/.76)
		for k in count:
			var x:=a.lerp(b,float(k)/count)+forward*.012
			var y:=a.lerp(b,float(k+1)/count)-forward*.012
			var top:=height+random.randf_range(-.012,.012)
			_slab(PackedVector2Array([x-side,x+side,y+side,y-side]),top,BLUE_SETTS[k%4],top+.07)
			_course_quad(x-side*1.14,x+side*1.14,y+side*1.14,y-side*1.14,top+.066,COPING,.009)
			world.block_disc(_foot((x+y)*.5),.31,top+.06)

func _place(scene: PackedScene,p: Vector2,yaw: float) -> Node3D:
	var obj:=scene.instantiate() as Node3D
	obj.position=_foot(p)
	obj.rotation.y=deg_to_rad(yaw)
	# Seat a rigid assembly at its lowest bearing. Individual masonry shoes extend
	# into the upslope side rather than hanging above the downhill edge.
	var bearings: Array[Vector2]=[]
	if scene==BENCH: bearings=[Vector2(-.71,0),Vector2(.71,0)]
	elif scene==NET_RACK: bearings=[Vector2(-1.54,0),Vector2(1.54,0)]
	elif scene==SPRING: bearings=[Vector2(-.84,0),Vector2(.84,0),Vector2(0,.74)]
	elif scene==AUCTION: bearings=[Vector2(-2.2,-1.15),Vector2(2.2,-1.15),Vector2(-2.2,1.15),Vector2(2.2,1.15)]
	for bearing: Vector2 in bearings:
		var foot:=obj.transform*Vector3(bearing.x,0,bearing.y)
		obj.position.y=minf(obj.position.y,world.ground_height(foot.x,foot.z))
	region.add_child(obj)
	if scene==HOLLY: world.block_disc(obj.position,.28,.59)
	if scene==BENCH or scene==NET_RACK:
		var span:=.75 if scene==BENCH else 1.31
		for k in range(-2,3):
			var post:=obj.position+obj.basis.x*span*k*.49
			world.block_disc(post,.26,.8 if scene==BENCH else 1.95)
	if scene==AUCTION:
		for x in [-2.2,2.2]:
			for z in [-1.15,1.15]:
				world.block_disc(obj.to_global(Vector3(x,0,z)),.16,2.9)
		world.block_disc(obj.to_global(Vector3(-.85,0,.12)),.62,.98)
	return obj

func _plant_bed(center: Vector2,span: Vector2,count: int) -> void:
	for i in count:
		var loc:=center+Vector2(random.randf_range(-span.x,span.x),random.randf_range(-span.y,span.y))
		var angle:=random.randf_range(0,TAU)
		garden.plant(i%3,_foot(loc),random.randf_range(.78,1.12),angle)

func _quay() -> void:
	# The working edge meets deep water along the inlet's southern shore.
	_border([Vector2(-62.4,26.1),Vector2(-59.6,25.82),Vector2(-56.6,25.44)],.29)
	for entry: Vector3 in [Vector3(-59.0,22.5,-73),Vector3(-63.0,23.0,68)]:
		var hull:=SKIFF.instantiate() as Node3D
		hull.position=Vector3(entry.x,-.08,entry.y)
		hull.rotation.y=deg_to_rad(entry.z)
		world._water.add_child(hull)
