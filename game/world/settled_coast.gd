extends RefCounted
## The east road crosses cultivated, surveyed and tidal ground. Sites use the island
## height query and retain the established lane widths and interaction approaches.
const Paint = preload("res://actors/painted_surface.gd")
const PIGMENT := preload("res://assets/environment/materials/MAT_Pigment_Vertex.tres")
const ACCENTS = {
	"Flax": Color("#8aa8a4"), "Heather": Color("#ab8799"),
	"Thrift": Color("#d08e99"), "Oats": Color("#c8ad73"),
}
const TIMBER := Color("#886c52")
const ASH := Color("#ad9876")
const ROPE := Color("#bfa37e")
const BRINE := Color("#70a49d")
const CANVAS := Color("#dbcfaa")
# Centers, half extents and row directions. Shared with the old island scatter so a
# planted strip cannot also acquire a mature tree or meadow stones on a rebuild.
const PARCELS := [
	[Vector2(136,-61),Vector2(9.6,5.6),-.30,"Oats"],
	[Vector2(148,-72),Vector2(10.4,5.6),-.30,"Oats"],
	[Vector2(169,-53),Vector2(10.6,6.2),-.18,"Oats"],
	[Vector2(123,-43),Vector2(10.3,4.9),-.30,"Flax"]]
static func cultivated(p: Vector2) -> bool:
	if p.x < 108 or p.x > 183 or p.y < -86 or p.y > -32:
		return false
	for field: Array in PARCELS:
		var delta: Vector2 = (p - Vector2(field[0])).rotated(-float(field[2])).abs() - Vector2(field[1])
		if maxf(delta.x,delta.y)<1.25:
			return true
	return false

var world
var rng := RandomNumberGenerator.new()
var cluster_meshes := {}
var cluster_poses := {}
var work := Paint.new()
var section := ""

func build(island) -> void:
	world = island
	rng.seed = 19920416
	for key: String in ACCENTS:
		cluster_meshes[key] = _plant_mesh(key)
	_start("WindwardFields")
	_farmland()
	_start("HighmoorSheepWalk")
	_moor()
	_start("SurveyTerraces")
	_survey()
	_start("SaltmakersRow")
	_salt()
	_start("EasternRopewalk")
	_port()
	_start("BellCapeDowns")
	_cape()
	_start("WestTideLine")
	_west_strand()
	_start("OuterBridleways")
	_verges()
	_finish()
	preload("coast_workyards.gd").new().build(world)
	preload("coast_hedgerows.gd").new().build(world)


func _start(label: String) -> void:
	if not section.is_empty():
		_finish()
	section = label
	work = Paint.new()
	cluster_poses.clear()


func _finish() -> void:
	var parent := Node3D.new()
	parent.name = section
	world.add_child(parent)
	var geometry := work.brush.commit()
	if geometry.get_surface_count()>0:
		var kit := MeshInstance3D.new()
		kit.name = "BuiltWorks"
		kit.mesh = geometry
		kit.mesh.surface_set_material(0,PIGMENT)
		parent.add_child(kit)
	for tile: String in cluster_poses:
		var key := tile.get_slice("|",0)
		var placements: Array = cluster_poses[tile]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = cluster_meshes[key]
		batch.instance_count = placements.size()
		for i in placements.size():
			batch.set_instance_transform(i,placements[i])
		var node := MultiMeshInstance3D.new()
		node.name = key
		node.multimesh = batch
		node.visibility_range_end = 104.0 if key=="Oats" else 76.0
		node.visibility_range_end_margin = 9.0
		parent.add_child(node)


func _ground(p: Vector2) -> Vector3:
	return world._point(p.x,p.y)


func _free_verge(p: Vector2, setback := 2.75) -> bool:
	return world._road_distance(p)>setback and world.is_walkable(p.x,p.y)


func _plant_mesh(key: String) -> ArrayMesh:
	var form := Paint.new()
	var tall := key in ["Oats","Flax"]
	var tip: Color = ACCENTS[key]
	for i in (8 if tall else 9):
		var theta := i*2.399963
		var d := Vector3(cos(theta),0,sin(theta))
		var side := d.cross(Vector3.UP)
		var h := rng.randf_range(.52,.92) if tall else rng.randf_range(.24,.47)
		var root := d*rng.randf_range(.035,.14)
		var head := root+Vector3.UP*h+d*(.16 if tall else .22)
		var middle := root+Vector3.UP*h*.53+d*.029
		var w := .019 if tall else .039
		var leaf := Color("#b49c63") if tall else Color("#83966f")
		form.face(root,middle+side*w,head,leaf)
		form.face(head,middle+side*w,root,leaf)
		form.face(root,head,middle-side*w,leaf.darkened(.13))
		form.face(middle-side*w,head,root,leaf.darkened(.13))
		var length := .15 if tall else .083
		var belly := head+d*.046+Vector3.UP*length*.45
		var peak := head+d*.093+Vector3.UP*length
		# A closed six-face seed head keeps distant rows legible at a low vertex cost.
		var radius := .034 if tall else .052
		var across := side.cross((peak-head).normalized())
		var ring := PackedVector3Array()
		for j in 3:
			var angle := j*TAU/3.0
			ring.append(belly+(side*cos(angle)+across*sin(angle))*radius)
		for j in 3:
			var next := (j+1)%3
			form.face(head,ring[next],ring[j],tip.darkened(.11))
			form.face(peak,ring[j],ring[next],tip.lightened(.085))
	var mesh := form.brush.commit()
	mesh.surface_set_material(0,PIGMENT)
	return mesh


func _plant(key: String, p: Vector2, size: float, yaw: float) -> void:
	var tile := key
	# Roadside colonies span the whole island; cull each stretch around its own center.
	if section=="OuterBridleways":
		tile += "|%d,%d" % [floori(p.x/48.0),floori(p.y/48.0)]
	if not cluster_poses.has(tile):
		cluster_poses[tile]=[]
	var base := _ground(p)
	base.y -= .025
	cluster_poses[tile].append(Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),base))


func _drift(key: String, center: Vector2, radius: Vector2, yaw: float, count: int) -> void:
	for i in count:
		var arc := rng.randf()*TAU
		var r := sqrt(rng.randf())
		var p := center+(Vector2.from_angle(arc)*radius*r).rotated(yaw)
		if _free_verge(p,2.5):
			_plant(key,p,rng.randf_range(.74,1.32),rng.randf()*TAU)


func _stone(p: Vector2, extent: Vector3, yaw: float, shade := "#e7e7db") -> void:
	world.model("ShoreStone",_ground(p)-Vector3.UP*.04,extent,shade,yaw)


func _wall(a: Vector2, b: Vector2, height: float) -> void:
	var span := b-a
	var bays := maxi(2,ceili(span.length()/1.15))
	var side := span.normalized().orthogonal()
	for i in bays:
		var t := (i+.5)/bays
		var p := a+span*t+side*(.20*sin(t*6.0)+rng.randf_range(-.075,.075))
		if not _free_verge(p,2.75):
			continue
		var h := height*rng.randf_range(.85,1.15)
		var heading := -span.angle()+rng.randf_range(-.11,.11)
		_stone(p,Vector3(.78,h,.49),heading)
		if i%3!=1:
			world.model("ShoreStone",_ground(p)+Vector3.UP*(h*.70),Vector3(.52,h*.48,.38),
				"#deddc4",heading+.23)


func _shelter(center: Vector2, yaw: float, size: Vector2, canvas: Color) -> void:
	# Open working shelter. The high edge faces the yard; scalloped cloth is laced
	# to a dipping ridge, leaving the sky legible between the poles.
	var u:=Vector2.from_angle(yaw)
	var v:=u.orthogonal()
	var corners: Array[Vector3]=[]
	for j in 2:
		for i in 2:
			var p:=center+(float(i)-.5)*u*size.x+(float(j)-.5)*v*size.y
			var foot:=_ground(p)
			var top:=foot+Vector3.UP*(2.08+.58*j)
			work.cord(foot-Vector3.UP*.09,top+Vector3.UP*.15,.082,ASH)
			world.block_disc(foot,.12,1.95)
			corners.append(top)
	for j in 2:
		work.cord(corners[j*2],corners[j*2+1],.052,TIMBER)
	for i in 7:
		var l:=float(i)/7
		var r:=float(i+1)/7
		var lo:=corners[0].lerp(corners[1],l)-Vector3.UP*(.15*sin(l*PI))
		var ro:=corners[0].lerp(corners[1],r)-Vector3.UP*(.15*sin(r*PI))
		var hi:=corners[2].lerp(corners[3],l)-Vector3.UP*(.09*sin(l*PI))
		var ri:=corners[2].lerp(corners[3],r)-Vector3.UP*(.09*sin(r*PI))
		var dye:=canvas.lerp(CANVAS,.20 if i%3==0 else .025*i)
		work.face(lo,hi,ri,dye)
		work.face(lo,ri,ro,dye)
		work.face(lo,ri,hi,dye)
		work.face(lo,ro,ri,dye)
		var fringe:=lo.lerp(ro,.48)-Vector3.UP*(.16+.033*sin(i))
		work.face(lo,fringe,ro,dye.darkened(.09))
		work.face(ro,fringe,lo,dye.darkened(.09))


func _crop(center: Vector2, half_size: Vector2, yaw: float, kind: String) -> void:
	var row := -half_size.y
	while row<=half_size.y:
		var x := -half_size.x+rng.randf_range(.10,.50)
		while x < half_size.x:
			var bend := .20*sin(x*.21+row*.05)
			var p := center+Vector2(x,row+bend+rng.randf_range(-.08,.08)).rotated(yaw)
			if _free_verge(p,2.75):
				_plant(kind,p,rng.randf_range(.74,1.18),yaw+rng.randf_range(-.55,.55))
			x += rng.randf_range(.58,.84)
		row += .78


func _stook(p: Vector2, yaw: float) -> void:
	if not _free_verge(p,3.25):
		return
	var base:=_ground(p)
	for i in 7:
		var a:=i*TAU/7+yaw
		var d:=Vector3(cos(a),0,sin(a))
		work.sweep([base+d*.55,base+d*.30+Vector3.UP*.67,base+d*.16+Vector3.UP*.93,
				base+d*.32+Vector3.UP*1.24],
			[Vector2(.23,.15),Vector2(.19,.13),Vector2(.12,.077),Vector2(.145,.095)],
			[Color("#c2a467"),ROPE,Color("#d8bd78")],5)
	world.block_disc(base,.38,.94)


func _farmland() -> void:
	for field: Array in PARCELS:
		_crop(field[0],field[1],field[2],field[3])
	_wall(Vector2(125,-64),Vector2(144,-71),.49)
	_wall(Vector2(159,-44),Vector2(181,-49),.45)
	_shelter(Vector2(163,-74),-.32,Vector2(5.2,3.0),Color("#b7835c"))
	for p: Vector2 in [Vector2(147,-61),Vector2(147,-58),Vector2(150,-60),Vector2(156,-76),Vector2(160,-70)]:
		_stook(p,rng.randf()*TAU)


func _moor() -> void:
	# Shelter edges alternate with open sightlines to the triangulation mast.
	for j in 9:
		var p:=Vector2(-29.0+j*6.1,-99.0+sin(j*.84)*8.2)
		_drift("Heather",p,Vector2(7.5,3.0),-.43,52)
		_drift("Heather",p+Vector2(2.3,-8.2),Vector2(4,2.6),.61,21)
	_wall(Vector2(-29,-89),Vector2(-14,-98),.56)
	_wall(Vector2(-17,-104),Vector2(-4,-111),.66)
	_wall(Vector2(-3,-111),Vector2(6,-105),.45)
	# Narrow timber gates hang between split boulders on the old fold.
	var a:=_ground(Vector2(-17.9,-101.8))
	var b:=_ground(Vector2(-15.7,-103.1))
	for foot:Vector3 in [a,b]:
		work.cord(foot,foot+Vector3.UP*1.17,.078,ASH)
	for h:float in [.38,.83]:
		work.cord(a+Vector3.UP*h,b+Vector3.UP*h,.045,TIMBER)
	work.cord(a+Vector3.UP*.37,b+Vector3.UP*.84,.037,ASH)


func _survey() -> void:
	var center:=Vector2(77,-122)
	for j in 3:
		var axis:=Vector2.from_angle(.36+j*TAU/3)
		var bench:=center+axis*(6.6+j*.79)
		var drift:=axis.orthogonal()
		_wall(bench-drift*4.6,bench+drift*3.1,.46)
		var foot:=_ground(bench)
		work.sweep([foot,foot+Vector3.UP*.15,foot+Vector3.UP*.87,foot+Vector3.UP*1.03],
			[Vector2(.38,.32),Vector2(.35,.31),Vector2(.18,.15),Vector2(.20,.18)],
			[Color("#958f83"),Color("#bab4a2"),ROPE],7)
		for k in 6:
			var p:=bench+axis*(k+1)*1.19
			if _free_verge(p):
				_stone(p,Vector3(.46,.21,.64),drift.angle())
	for j in 7:
		var p:=Vector2(60+j*5.4,-121+sin(j*1.15)*6.2)
		_drift("Thrift",p,Vector2(5.9,2.0),-.63,38)


func _rack(center: Vector2, yaw: float, net: bool) -> void:
	var direction:=Vector2.from_angle(yaw)
	var a:=_ground(center-direction*2.10)
	var b:=_ground(center+direction*2.10)
	var top_a:=a+Vector3.UP*2.23
	var top_b:=b+Vector3.UP*2.15
	for foot:Vector3 in [a,b]:
		work.cord(foot,foot+Vector3.UP*2.40,.082,ASH)
		world.block_disc(foot,.10,2.1)
	work.cord(top_a,top_b,.061,TIMBER)
	# Nets hang in scallops; reed drying screens are braced near the feet.
	if net:
		for i in 14:
			var t:=float(i)/13
			var s:=clampf(t+.25,0,1)
			var bottom:=a.lerp(b,t)+Vector3.UP*(.73+.29*cos(TAU*t))
			var high:=top_a.lerp(top_b,s)-Vector3.UP*(.12*sin(PI*s))
			work.cord(bottom,high,.012,BRINE)
			s=clampf(t-.25,0,1)
			work.cord(bottom,top_a.lerp(top_b,s)-Vector3.UP*(.12*sin(PI*s)),.012,ROPE)
			if i%2==0:
				work.sweep([high-Vector3.UP*.08,high-Vector3.UP*.047,high+Vector3.UP*.041,high+Vector3.UP*.077],
					[Vector2(.033,.029),Vector2(.047,.047),Vector2(.045,.04),Vector2(.026,.028)],
					[TIMBER,CANVAS,ROPE],6)
	else:
		var left:=a+Vector3.UP*1.31
		var right:=b+Vector3.UP*1.31
		work.cord(left,right,.059,ASH)
		for i in 13:
			var p:=left.lerp(right,(i+.5)/13)
			var lean:=Vector3(direction.y,0,-direction.x)*.34
			work.cord(p-lean-Vector3.UP*.33,p+lean+Vector3.UP*.12,.053,ROPE)


func _salt() -> void:
	# Transport baskets and settling screens stand on the shoulder below the first pan.
	for j in 3:
		var basket := _ground(Vector2(107.1+j*1.02,89+.32*sin(j)))
		work.sweep([basket,basket+Vector3.UP*.07,basket+Vector3.UP*.46,basket+Vector3.UP*.55,basket+Vector3.UP*.57],
			[Vector2(.29,.27),Vector2(.31,.29),Vector2(.34,.315),Vector2(.35,.33),Vector2(.29,.28)],
			[TIMBER,Color("#bd9a62"),ASH,CANVAS],11)
		work.sweep([basket+Vector3.UP*.55,basket+Vector3(.07,.74,-.04)],
			[Vector2(.295,.27),Vector2(.056,.069)],[Color("#e5ddbd")],9)
	_shelter(Vector2(110.2,102.7),.02,Vector2(5.4,3.2),BRINE)
	_rack(Vector2(118.1,102.5),.03,false)
	_rack(Vector2(123.2,102.3),-.06,false)
	_wall(Vector2(99,99),Vector2(109,99),.40)
	for j in 8:
		var p:=Vector2(101+j*4.7,88.1+1.6*sin(j*.91))
		_drift("Thrift",p,Vector2(2.8,1.25),.08,15)
	for j in 3:
		var p:=Vector2(102+j*1.3,101+(j%2)*.85)
		world.model("OilCask",_ground(p),Vector3.ONE*.94,"#ffffff",j)


func _port() -> void:
	# Ropewalk stretches toward the landing; cargo handling stays on the seaward side.
	# A working slipway with a second hull on trestles at the edge of the approach.
	var slip := Vector2(191.6,25.4)
	var tender := preload("res://assets/environment/harbor/boats/ENV_Boat_LakeTender_01.glb").instantiate() as Node3D
	tender.position = _ground(slip) + Vector3.UP*.54
	tender.rotation = Vector3(.055,1.19,-.11)
	world.add_child(tender)
	for j in 2:
		var stand := _ground(slip+Vector2.from_angle(-.42)*(j*1.72-.86))
		var feet := Vector3(.37,0,.85)
		work.cord(stand-feet*.81,stand+feet*.49+Vector3.UP*.66,.078,TIMBER)
		work.cord(stand+feet*.83,stand-feet*.49+Vector3.UP*.66,.078,ASH)
		world.block_disc(stand,.40,.7)
	var rig := preload("res://assets/environment/harbor/fishing_equipment/ENV_Rack_NetLoft_01.glb").instantiate() as Node3D
	rig.position = _ground(Vector2(194.1,23.3))
	rig.rotation.y = -.10
	world.add_child(rig)
	_rack(Vector2(188.1,37.5),-.23,true)
	_rack(Vector2(190.7,34.9),-.16,true)
	_rack(Vector2(203.4,33.5),-.45,true)
	_shelter(Vector2(211.7,33.4),-.28,Vector2(5.7,3.3),Color("#aa786a"))
	_wall(Vector2(181.4,39.1),Vector2(189.0,42.0),.47)
	for j in 5:
		var p:=Vector2(206.4+j*.87,34.9+.75*sin(j))
		world.model("OilCask",_ground(p),Vector3.ONE*rng.randf_range(.81,1.03),"#ffffff",j*.66)
	for j in 6:
		var p:=Vector2(180+j*3.4,40+sin(j*.83)*3.2)
		_drift("Thrift",p,Vector2(3.2,1.4),-.19,16)


func _cape() -> void:
	# Low walls follow the brow; their gaps lead the eye out past the bell.
	_wall(Vector2(56,104),Vector2(60,115),.55)
	_wall(Vector2(68,114),Vector2(75,118),.49)
	for j in 13:
		var p:=Vector2(50+j*2.2,112+sin(j*.59)*6.2)
		_drift("Thrift",p,Vector2(4.9,2.5),-.72,40)
	# The exposed shoulder near the path keeps a low silhouette from the village side.
	for j in 10:
		var p:=Vector2(51.0+j*1.63,100.9+2.55*sin(j*.58))
		_drift("Thrift",p,Vector2(3.6,1.66),.46,26)
		if j%2==0 and _free_verge(p):
			_stone(p,Vector3(1.14,.42,.82),j*.68,"#e7ddbf")
	var outlook:=Vector2(69.7,121.9)
	var a:=_ground(outlook-Vector2(1.06,.31))
	var b:=_ground(outlook+Vector2(1.06,.31))
	for foot:Vector3 in [a,b]:
		work.cord(foot,foot+Vector3.UP*.43,.117,TIMBER)
		work.cord(foot,foot+Vector3(.02,.89,.10),.07,ASH)
	for z:float in [-.12,.08]:
		work.cord(a+Vector3(0,.43,z),b+Vector3(0,.43,z),.103,ASH)
	work.cord(a+Vector3(0,.76,.11),b+Vector3(0,.76,.11),.098,TIMBER)


func _west_strand() -> void:
	# The tide leaves successive wrack lines around the stranded hull. The trail spine
	# and the salvage points stay open even on the ebb.
	for j in 5:
		var p := Vector2(-67.9-j*.86,-4.2+j*1.75)
		var ground := _ground(p)
		if ground.y < -.87 or world._path_distance(p,world.TIDAL_TRACK)<3.1:
			continue
		var transverse := Vector3(-.4,0,.92)
		var base := ground+Vector3.UP*.06
		work.sweep([base-transverse*1.03,base-transverse*.45+Vector3.UP*.11,base+transverse*.61,base+transverse],
			[Vector2(.024,.037),Vector2(.11,.095),Vector2(.08,.067),Vector2(.032,.027)],
			[ASH,Color("#949381"),ASH],7)
		for k in 7:
			var at := p+Vector2.from_angle(k*.98)*rng.randf_range(.5,2.1)
			if world._path_distance(at,world.TIDAL_TRACK)>3.1:
				_stone(at,Vector3(.53,.19,.40)*rng.randf_range(.6,1.42),k,"#cecab1")
	# Foredunes shelter thick leeward patches of rose thrift and blue-green sea kale.
	for j in 9:
		var p := Vector2(-70+j*1.01,-7.2+sin(j*.48)*2.9)
		_drift("Thrift",p,Vector2(3.61,1.37),.64,22)
		for k in 3:
			var at:=p+Vector2.from_angle(k*TAU/3)*rng.randf_range(1,2.8)
			if _free_verge(at,3.3):
				world.model("SeaKale",_ground(at),Vector3.ONE*rng.randf_range(1.0,1.45),"#ffffff",j*.71+k)


func _verges() -> void:
	# The high road follows an old pack route: a stone windbreak cradles a resting
	# plank, then a line of quarry ledges drops towards the astronomers' road.
	_wall(Vector2(18,-107),Vector2(25,-105),.64)
	_wall(Vector2(25,-105),Vector2(27,-110),.46)
	var bench := _ground(Vector2(22.4,-106.6))
	for offset: float in [-.78,.78]:
		work.cord(bench+Vector3(offset,-.19,0),bench+Vector3(offset,.48,0),.125,TIMBER)
	for z: float in [-.14,.08]:
		work.cord(bench+Vector3(-1.08,.49,z),bench+Vector3(1.08,.49,z),.12,ASH)
	for j in 9:
		var ledge := Vector2(36+j*1.45,-110.5-1.86*sin(j*.55))
		if _free_verge(ledge,3.3):
			_stone(ledge,Vector3(1.64,.44+.31*sin(j*.71),.88),-.27+.20*sin(j),"#e0ddce")
	# A survey staff and mooring rail announce the salt-water crossing before the bridge.
	for j in 2:
		var foot:=_ground(Vector2(179.05+j*.43,12.1+j*2.08))
		work.cord(foot-Vector3.UP*.12,foot+Vector3.UP*2.30,.079,TIMBER)
		for k in 4:
			work.cord(foot+Vector3.UP*(.37+.40*k),foot+Vector3.UP*(.48+.40*k),.086,CANVAS)
	for j in 4:
		var p:=Vector2(179.2+j*.81,22.8+j*.62)
		if _free_verge(p,3.2):
			_stone(p,Vector3(.88,.39,.64),rng.randf_range(-.5,.5))
	for bed: Array in [
		[Vector2(-26,-66),Vector2(4.8,2.6),.32,"Heather"],[Vector2(19,-92),Vector2(7.2,2.7),-.53,"Heather"],
		[Vector2(42,-107),Vector2(5.7,2.2),-.8,"Heather"],[Vector2(102,-88),Vector2(6.3,2.3),.65,"Flax"],
		[Vector2(106,-39),Vector2(6,2),-.37,"Oats"],[Vector2(161,-23),Vector2(5.5,3.1),.86,"Flax"],
		[Vector2(150,61),Vector2(6.1,2.5),-.55,"Thrift"],[Vector2(84,89),Vector2(5.8,2.6),.26,"Thrift"],
		[Vector2(55,79),Vector2(5,2.6),1.01,"Thrift"],[Vector2(76,45),Vector2(4.5,1.9),.21,"Flax"]]:
		_drift(bed[3],bed[0],bed[1],bed[2],47)
	for point:Vector2 in [Vector2(-26,-66),Vector2(47,-105),Vector2(105,-86),Vector2(159,-25),
			Vector2(149,61),Vector2(85,88),Vector2(52,74)]:
		if not _free_verge(point,2.9):
			continue
		var foot:=_ground(point)
		work.sweep([foot,foot+Vector3.UP*.12,foot+Vector3.UP*.69,foot+Vector3.UP*.76],
			[Vector2(.31,.23),Vector2(.29,.23),Vector2(.18,.16),Vector2(.13,.12)],
			[Color("#99988b"),Color("#b6ada0"),CANVAS],6)
