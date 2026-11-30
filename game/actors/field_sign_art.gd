extends RefCounted
## Expedition clues and the starwatch trial's working light share the keeper's paint and metalwork.
const Paint = preload("painted_surface.gd")
const PIGMENT := preload("res://assets/environment/materials/MAT_Pigment_Vertex.tres")
const BRASS := Color("#c8a36a")
const BRONZE := Color("#82705a")
const TEAL := Color("#548783")
const CHALK := Color("#d6c6a4")
static var meshes := {}


static func attach(parent: Node3D, key: String, at := Vector3.ZERO) -> MeshInstance3D:
	if not meshes.has(key):
		var paint := Paint.new()
		match key:
			"DialFoot": _dial_foot(paint)
			"Quadrant": _quadrant(paint)
			"TrialLens", "BrightFacet": _lens(paint)
			"StormFlash": _bolt(paint)
			"Ringwave": _rings(paint)
			"WaterMark": _ripple(paint)
			"ShedBud": _seed(paint)
			"Track": _track(paint)
			"SplinteredStump": _stump(paint)
			_:
				push_error("Unknown expedition sign " + key)
				return null
		var mesh := paint.brush.commit()
		mesh.resource_name = key
		mesh.surface_set_material(0,PIGMENT)
		meshes[key] = mesh
	var node := MeshInstance3D.new()
	node.name = key
	node.mesh = meshes[key]
	parent.add_child(node)
	node.position = at
	return node


static func _dial_foot(p: Paint) -> void:
	p.sweep([Vector3.ZERO,Vector3.UP*.10,Vector3.UP*.22,Vector3.UP*.28,Vector3.UP*.66,
			Vector3.UP*.84,Vector3.UP*.909,Vector3.UP*.98],
		[Vector2(.54,.44),Vector2(.63,.51),Vector2(.58,.48),Vector2(.38,.34),Vector2(.25,.21),
			Vector2(.30,.26),Vector2(.43,.35),Vector2(.39,.32)],
		[BRONZE,CHALK,BRASS,TEAL,TEAL,BRONZE,BRASS],10)
	for side: float in [-1,1]:
		p.sweep([Vector3(.23*side,.89,0),Vector3(.44*side,1.13,0),Vector3(.51*side,1.44,0),
				Vector3(.52*side,1.53,0)],
			[Vector2(.073,.075),Vector2(.06,.07),Vector2(.047,.056),Vector2(.022,.035)],
			[BRONZE,TEAL,BRASS])


static func _quadrant(p: Paint) -> void:
	for tilt: float in [-.60,.45]:
		var points := PackedVector3Array()
		var sizes := PackedVector2Array()
		for j in 37:
			var angle := float(j)/36.0*TAU
			points.append(Vector3(cos(angle)*.50,sin(angle)*.50,0).rotated(Vector3.UP,tilt))
			sizes.append(Vector2(.022 if j%3 else .033,.024))
		p.sweep(points,sizes,[BRASS if tilt<0 else TEAL],5,Vector3.BACK)
	for j in 8:
		var r := Vector3.RIGHT.rotated(Vector3.BACK,float(j)*TAU/8).rotated(Vector3.UP,-.6)
		p.cord(r*.43,r*.52,.009,CHALK)


static func _lens(p: Paint) -> void:
	p.sweep([Vector3(0,0,-.23),Vector3(0,0,-.11),Vector3.ZERO,Vector3(0,0,.09),Vector3(0,0,.20)],
		[Vector2(.036,.037),Vector2(.193,.145),Vector2(.232,.18),Vector2(.192,.15),Vector2(.035,.032)],
		[TEAL,CHALK,TEAL,BRASS],8)


static func _bolt(p: Paint) -> void:
	p.sweep([Vector3.UP*7,Vector3(.45,5,.18),Vector3(-.32,3.3,-.14),Vector3(.28,2.2,.13),Vector3.ZERO],
		[Vector2(.012,.014),Vector2(.064,.049),Vector2(.073,.057),Vector2(.048,.042),Vector2(.008,.007)],
		[CHALK],4)
	p.sweep([Vector3(-.32,3.3,-.14),Vector3(-.73,2.76,0),Vector3(-.67,2.54,.1),Vector3(-.99,2.1,.11)],
		[Vector2(.034,.022),Vector2(.031,.016),Vector2(.018,.012),Vector2(.002,.003)],[CHALK],4)


static func _arc(p: Paint, start: float, end: float, r: float, width: float, tilt: float) -> void:
	var path := PackedVector3Array()
	var sizes := PackedVector2Array()
	for i in 13:
		var t := i/12.0
		var a := lerpf(start,end,t)
		path.append(Vector3(cos(a)*r,.03*sin(2*a+tilt),sin(a)*r))
		sizes.append(Vector2(width*(.15+.85*sin(t*PI)),width*.36))
	p.sweep(path,sizes,[TEAL],5,Vector3.UP)


static func _rings(p: Paint) -> void:
	for i in 4:
		var angle := i*PI*.5
		_arc(p,angle,angle+1.54,.965,.043,0)
		_arc(p,angle+.18,angle+1.30,.85,.023,.5)


static func _ripple(p: Paint) -> void:
	_arc(p,.42,3.37,.14,.012,.5)
	_arc(p,3.44,6.2,.126,.012,-.3)
	_arc(p,-.5,1.8,.083,.009,0)


static func _seed(p: Paint) -> void:
	p.sweep([Vector3.ZERO,Vector3(-.01,.031,.012),Vector3(.012,.085,.025),Vector3(.023,.119,.028)],
		[Vector2(.024,.02),Vector2(.066,.036),Vector2(.053,.03),Vector2(.009,.007)],
		[BRONZE,Color("#b98664"),CHALK],6)
	p.cord(Vector3(.011,.086,.018),Vector3(.064,.139,.044),.007,BRONZE)


static func _track(p: Paint) -> void:
	for i in 3:
		var toe := float(i-1)
		var center := Vector3(toe*.046,0,absf(toe)*.012)
		p.sweep([center,center+Vector3(toe*.014,.008,-.06),center+Vector3(toe*.03,0,-.14)],
			[Vector2(.015,.006),Vector2(.026,.01),Vector2(.004,.005)],[BRONZE,CHALK],6)


static func _stump(p: Paint) -> void:
	p.sweep([Vector3.ZERO,Vector3(-.03,.16,0),Vector3(.04,.48,.034),Vector3(.11,.97,0),
			Vector3(.15,1.39,-.04),Vector3(.19,1.53,-.06)],
		[Vector2(.49,.37),Vector2(.39,.34),Vector2(.27,.26),Vector2(.25,.23),Vector2(.18,.17),Vector2(.082,.12)],
		[BRONZE,Color("#795b48"),Color("#8c7358"),Color("#907457"),CHALK],9)
	p.sweep([Vector3(.11,.91,0),Vector3(.37,1.14,-.12),Vector3(.51,1.44,-.19),Vector3(.61,1.72,-.21)],
		[Vector2(.156,.12),Vector2(.13,.10),Vector2(.087,.07),Vector2(.018,.036)],[BRONZE,BRONZE,CHALK],7)
	for j in 4:
		var r := Vector3.RIGHT.rotated(Vector3.UP,float(j)*TAU/4+.4)
		p.sweep([r*.15+Vector3.UP*.49,r*.39+Vector3.UP*.12,r*.62],
			[Vector2(.11,.12),Vector2(.13,.083),Vector2(.028,.04)],[BRONZE,BRONZE],6,Vector3.UP)
