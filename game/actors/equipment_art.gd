extends RefCounted
## Small articulated fittings, built in the local coordinate system of the actor's hand.
## The mesh cache is shared by equipped, resting and in-flight instances.

const PIGMENT := preload("res://assets/environment/materials/MAT_Pigment_Vertex.tres")
const BRASS := Color("#d1ac72")
const BRONZE := Color("#917451")
const TEAL := Color("#49877f")
const JADE := Color("#98c6b6")
const OAK := Color("#a57958")
const INDIGO := Color("#4a6276")
const SILVER := Color("#c6dbd6")
const CREAM := Color("#edd6af")
static var meshes := {}
static var lumen := ShaderMaterial.new()

const Paint = preload("painted_surface.gd")


static func attach(parent: Node3D, key: String, at := Vector3.ZERO) -> MeshInstance3D:
	if not meshes.has(key):
		var paint := Paint.new()
		match key:
			"Shoulder": _shoulder(paint)
			"Wick": _wick(paint)
			"Flame": _flame(paint)
			"KeeperBlade": _blade(paint)
			"TideLance": _lance(paint)
			"ReedBow": _bow(paint)
			"ReedArrow": _arrow(paint)
			"EmberWake": _ember_wake(paint)
			"BeaconSigil": _sigil(paint)
			_:
				push_error("Unknown cast fitting " + key)
				return null
		var mesh := paint.brush.commit()
		mesh.resource_name = key
		if key in ["Flame","EmberWake"]:
			lumen.shader = preload("actor_lumen.gdshader")
			mesh.surface_set_material(0,lumen)
		else:
			mesh.surface_set_material(0,PIGMENT)
		meshes[key] = mesh
	var node := MeshInstance3D.new()
	node.name = key
	node.mesh = meshes[key]
	parent.add_child(node)
	node.position = at
	return node


static func _shoulder(p: Paint) -> void:
	# Three overlapping scallops like the shoulders of the keeper's oilskin.
	for i in 3:
		var center := Vector3(.025-i*.012,-.122+i*.064,-.005)
		var r := .135+.016*i
		p.sweep([center,center+Vector3.UP*.023,center+Vector3(-.009,.073,0),center+Vector3(-.015,.091,0)],
			[Vector2(r,.139),Vector2(r+.01,.151),Vector2(r*.78,.115),Vector2(r*.48,.075)],
			[BRASS,TEAL,JADE],10)
	for i in 3:
		var at := Vector3(.16,.013-i*.04,-.02)
		p.cord(at,at+Vector3(.011,0,0),.014,BRASS)


static func _wick(p: Paint) -> void:
	p.sweep([Vector3(0,-.365,0),Vector3(0,-.35,0),Vector3(0,-.33,0),Vector3(.004,-.319,0)],
		[Vector2(.067,.067),Vector2(.076,.076),Vector2(.024,.024),Vector2(.013,.013)],[BRONZE,BRASS,INDIGO])


static func _flame(p: Paint) -> void:
	p.sweep([Vector3(0,-.337,0),Vector3(-.007,-.315,0),Vector3(.003,-.267,0),
			Vector3(.025,-.231,0),Vector3(.014,-.188,0)],
		[Vector2(.013,.016),Vector2(.048,.043),Vector2(.041,.034),Vector2(.018,.020),Vector2(.002,.002)],
		[Color("#ffb960"),Color("#ffd683"),Color("#fff1b0"),Color("#ffcc75")],9)


static func _blade(p: Paint) -> void:
	p.sweep([Vector3(0,0,.125),Vector3(0,0,.094),Vector3(0,0,.071),Vector3(0,0,-.092),Vector3(0,0,-.127)],
		[Vector2(.024,.023),Vector2(.052,.037),Vector2(.033,.031),Vector2(.032,.032),Vector2(.045,.038)],
		[JADE,BRASS,INDIGO,BRONZE])
	p.sweep([Vector3(-.127,0,-.10),Vector3(-.093,0,-.127),Vector3(0,0,-.142),
			Vector3(.086,0,-.152),Vector3(.121,0,-.186)],
		[Vector2(.009,.014),Vector2(.02,.022),Vector2(.031,.024),Vector2(.017,.021),Vector2(.009,.012)],
		[BRASS,BRONZE,BRASS,JADE],7,Vector3.UP)
	p.sweep([Vector3(0,0,-.147),Vector3(-.004,0,-.213),Vector3(.012,0,-.45),
			Vector3(.052,0,-.685),Vector3(.076,0,-.815)],
		[Vector2(.053,.016),Vector2(.067,.016),Vector2(.061,.012),Vector2(.045,.009),Vector2(.002,.002)],
		[BRASS,SILVER,SILVER,JADE],4)


static func _lance(p: Paint) -> void:
	p.sweep([Vector3(0,0,.35),Vector3(0,0,.32),Vector3(0,0,.085),Vector3(0,0,-.13),
			Vector3(0,0,-.72),Vector3(0,0,-.81),Vector3(0,0,-.89)],
		[Vector2(.016,.016),Vector2(.036,.031),Vector2(.032,.029),Vector2(.034,.029),
			Vector2(.024,.024),Vector2(.042,.035),Vector2(.032,.03)],
		[BRASS,OAK,INDIGO,OAK,TEAL,BRASS])
	p.sweep([Vector3(0,0,-.87),Vector3(.006,0,-.95),Vector3(.005,0,-1.04),Vector3(0,0,-1.213)],
		[Vector2(.032,.02),Vector2(.073,.02),Vector2(.06,.014),Vector2(.003,.002)],[JADE,SILVER,JADE],4)
	p.sweep([Vector3(-.019,0,-.91),Vector3(-.075,0,-.92),Vector3(-.114,0,-.865),Vector3(-.123,0,-.815)],
		[Vector2(.024,.016),Vector2(.026,.016),Vector2(.016,.011),Vector2(.003,.003)],[BRASS,TEAL,JADE],6,Vector3.UP)


static func _bow(p: Paint) -> void:
	for sign_y: float in [-1.0,1.0]:
		p.sweep([Vector3.ZERO,Vector3(0,.091*sign_y,-.01),Vector3(.013,.22*sign_y,-.077),
				Vector3(.018,.36*sign_y,-.103),Vector3(.022,.47*sign_y,-.044),
				Vector3(.023,.535*sign_y,.063),Vector3(.022,.565*sign_y,.097)],
			[Vector2(.043,.036),Vector2(.042,.031),Vector2(.034,.026),Vector2(.03,.023),
				Vector2(.024,.019),Vector2(.014,.012),Vector2(.011,.013)],
			[INDIGO,BRASS,OAK,OAK,TEAL,BRASS])
		p.cord(Vector3(.022,.551*sign_y,.082),Vector3(.022,0,.146),.006,CREAM)


static func _arrow(p: Paint) -> void:
	p.sweep([Vector3(0,0,.428),Vector3(0,0,.392),Vector3(0,0,-.111),Vector3(0,0,-.154),
			Vector3(0,0,-.174),Vector3(0,0,-.278)],
		[Vector2(.014,.014),Vector2(.02,.02),Vector2(.017,.017),Vector2(.023,.023),Vector2(.051,.021),
			Vector2(.002,.002)],[BRASS,OAK,TEAL,JADE,SILVER],6)
	for i in 3:
		var fin := Vector3.RIGHT.rotated(Vector3.FORWARD,i*TAU/3.0)
		var tangent := fin.cross(Vector3.FORWARD)*.007
		var root := Vector3(0,0,.225)
		var shoulder := fin*.069+Vector3(0,0,.34)
		var tail := fin*.06+Vector3(0,0,.406)
		var end := Vector3(0,0,.383)
		p.face(root,shoulder+tangent,tail,CREAM)
		p.face(root,tail,end,TEAL)
		p.face(root,tail,shoulder-tangent,CREAM)
		p.face(root,end,tail,TEAL)


static func _ember_wake(p: Paint) -> void:
	for i in 3:
		var offset := float(i-1)
		p.sweep([Vector3(0,.01,0),Vector3(offset*.07,.02,-.58),
				Vector3(offset*.18,.08,-1.32),Vector3(offset*.22,.02,-2.01),
				Vector3(offset*.30,.12,-2.72),Vector3(offset*.38,.19,-3.45+absf(offset)*.36)],
			[Vector2(.034,.036),Vector2(.065,.055),Vector2(.115,.088),Vector2(.121,.106),
				Vector2(.083,.072),Vector2(.008,.01)],
			[Color("#fff1ae"),Color("#ffce7b"),Color("#f3b363"),Color("#eb965e"),Color("#dda16c")],7)


static func _sigil(p: Paint) -> void:
	var tip := Vector3(.195,0,0)
	p.sweep([-tip,-tip*.56,Vector3.ZERO,tip*.56,tip],
		[Vector2(.003,.003),Vector2(.029,.028),Vector2(.063,.04),Vector2(.029,.028),Vector2(.003,.003)],
		[JADE,SILVER,JADE,BRASS],4,Vector3.UP)
