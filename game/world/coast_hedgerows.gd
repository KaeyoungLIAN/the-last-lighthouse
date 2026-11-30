extends RefCounted
## Crown, blade and inflorescence are separate shapes inside a mixed hedge clump.
## A local MultiMesh per bed clips the rows by site instead of drawing the whole island.
const Painter:=preload("res://actors/painted_surface.gd")
const Pigment:=preload("groundcover_pigment.tres")
const SWATCHES:={
	"Field":[Color("#687447"),Color("#A4A05E"),Color("#C87859"),Color("#7290A9")],
	"Moor":[Color("#4D685B"),Color("#78875C"),Color("#A2819A"),Color("#C2A3A6")],
	"Shingle":[Color("#547466"),Color("#879E81"),Color("#B6AE84"),Color("#D5C2AC")],
	"Chalk":[Color("#64784B"),Color("#9A9B69"),Color("#C98882"),Color("#C6AD7D")],
}
var world
var rng:=RandomNumberGenerator.new()
var meshes:={}

func build(island) -> void:
	world=island
	rng.seed=49381
	for species:String in SWATCHES:
		meshes[species]=_mix(species)
	# The margins follow the headlands. Interior crops stay tall and unbroken.
	_ribbon("WindwardFields","Field",Vector2(132.6,-66.7),Vector2(148.7,-67.8),1.1,74)
	_ribbon("WindwardFields","Field",Vector2(135.4,-59.4),Vector2(145.0,-57.4),1.4,55)
	_ribbon("WindwardFields","Field",Vector2(157.3,-49.3),Vector2(177,-54),1.3,78)
	_ribbon("WindwardFields","Chalk",Vector2(116,-43),Vector2(131,-47),1.0,55)
	_ribbon("HighmoorSheepWalk","Moor",Vector2(-23.9,-97.7),Vector2(-13.8,-100.7),1.7,78)
	_ribbon("HighmoorSheepWalk","Moor",Vector2(-20,-105),Vector2(-5,-112),1.55,79)
	_ribbon("SurveyTerraces","Chalk",Vector2(56.1,-117.9),Vector2(69,-121),1.3,79)
	_ribbon("SurveyTerraces","Moor",Vector2(66.5,-108.7),Vector2(78,-108),1.5,54)
	_ribbon("SaltmakersRow","Shingle",Vector2(109.1,89.2),Vector2(104.1,98.7),.87,48)
	_ribbon("SaltmakersRow","Chalk",Vector2(115.2,83.8),Vector2(132.2,83.6),.94,65)
	_ribbon("EasternRopewalk","Shingle",Vector2(183.6,25),Vector2(195.1,21.3),1.20,52)
	_ribbon("EasternRopewalk","Chalk",Vector2(183.1,37.4),Vector2(189,39.8),1.06,43)
	_ribbon("BellCapeDowns","Chalk",Vector2(52.8,101.8),Vector2(55.9,110.5),1.2,58)
	_ribbon("BellCapeDowns","Shingle",Vector2(59.8,102.1),Vector2(71.4,117.1),1.26,85)
	_ribbon("WestTideLine","Shingle",Vector2(-59.7,-7.4),Vector2(-72.4,-6.1),1.38,74)
	_ribbon("OuterBridleways","Moor",Vector2(55.0,68.6),Vector2(62.6,80.2),1.10,60)
	_ribbon("OuterBridleways","Chalk",Vector2(50.6,72.4),Vector2(49.9,82.5),1.32,49)

func _ribbon(site: String,kind: String,a: Vector2,b: Vector2,width: float,count: int) -> void:
	var poses: Array[Transform3D]=[]
	var side:=(b-a).normalized().orthogonal()
	var center:=a.lerp(b,.5)
	var origin:Vector3=world._point(center.x,center.y)
	for i in count:
		var f:=rng.randf()
		var widening:=.5+.5*sin(f*PI)
		var edge:=rng.randf_range(-1,1)
		var p:=a.lerp(b,f)+side*(.46*sin(f*7.5)+edge*width*widening)
		var rd:float=world._road_distance(p)
		if rd<2.46 or not world.is_walkable(p.x,p.y): continue
		# Thin out around work benches / posts, keeping split rails visible from the shoulder.
		if site=="SurveyTerraces" and p.distance_squared_to(Vector2(64.9,-118.6))<1.55: continue
		var size:=(.77+.38*(1.-absf(edge)))*rng.randf_range(.70,1.22)
		var basis:=Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size)
		var position:Vector3=world._point(p.x,p.y)
		poses.append(Transform3D(basis,position-origin-Vector3.UP*.04))
	if poses.is_empty(): return
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=meshes[kind]
	batch.instance_count=poses.size()
	for i in poses.size(): batch.set_instance_transform(i,poses[i])
	var node:=MultiMeshInstance3D.new()
	node.name=kind+"Margin"
	node.multimesh=batch
	node.position=origin
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end=57.
	node.visibility_range_end_margin=6.
	world.get_node(site).add_child(node)

func _mix(kind: String) -> ArrayMesh:
	var paint:=Painter.new()
	var col:Array=SWATCHES[kind]
	var width:=.33 if kind=="Field" else .49
	var height:=.31 if kind=="Field" else .41
	# Three offset shrub crowns share coarse, olive-shadowed undersides.
	for i in 3:
		var a:=i*2.30
		var at:=Vector3(cos(a),0,sin(a))*(.20 if i else .0)
		var tip:=at+Vector3(.07,height*1.08,.05)
		var root:=at+Vector3.UP*.05
		for j in 6:
			var p:=at+Vector3(cos(j*TAU/6+a)*width*.82,height*(.68+.12*sin(j)),sin(j*TAU/6+a)*width*.72)
			var q:=at+Vector3(cos((j+1)*TAU/6+a)*width*.82,height*(.68+.12*sin((j+1)%6)),sin((j+1)*TAU/6+a)*width*.72)
			paint.face(root,q,p,col[0])
			paint.face(tip,p,q,col[0].lerp(col[1],.48+.12*((i+j)%3)))
	for j in 7:
		var a:=j*2.4
		var radial:=Vector3(cos(a),0,sin(a))
		var side:=radial.cross(Vector3.UP)
		var foot:=radial*(.16+sin(j*1.77)*.10)
		var h:=height+rng.randf_range(.12,.44)
		var tip:=foot+Vector3.UP*h+radial*.14
		var knee:=foot+Vector3.UP*(h*.47)+radial*.06
		paint.face(foot-side*.021,knee+side*.033,tip,col[0])
		paint.face(tip,knee+side*.033,foot-side*.021,col[0])
		paint.face(knee,tip+side*.048-Vector3.UP*.11,tip+radial*.11,col[1])
		var blossom:Color=col[2+j%2]
		if kind=="Field" or kind=="Chalk":
			var axis:=tip+Vector3.UP*.026
			for n in 4:
				var d:=Vector3(cos(n*PI*.5+a),.38,sin(n*PI*.5+a))*.083
				var wing:=Vector3(d.z,0,-d.x)*.40
				paint.face(axis,tip+d+wing,tip+d-wing,blossom.lightened(.06*(n%2)))
				paint.face(axis,tip+d-wing,tip+d+wing,blossom)
		else:
			paint.sweep([tip-Vector3.UP*.11,tip,tip+Vector3.UP*(.10+.045*sin(j))],
				[Vector2(.026,.031),Vector2(.073,.062),Vector2(.019,.021)],[blossom.darkened(.16),blossom],4)
	var mesh:=paint.brush.commit()
	mesh.surface_set_material(0,Pigment)
	return mesh
