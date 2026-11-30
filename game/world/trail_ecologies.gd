extends RefCounted
## Rule sets reflect the transport of material. Frost forces parallel ridges,
## wrack follows the strandline and forest colonies spread from decaying wood.
const Geo := preload("expedition_geography.gd")
const KITS := {
	"snow":preload("res://assets/environment/nature/rocks/ENV_Trail_SnowSurvey_01.glb"),
	"tide":preload("res://assets/environment/nature/coastal_plants/ENV_Trail_OysterBank_01.glb"),
	"volcano":preload("res://assets/environment/nature/rocks/ENV_Trail_ProspectorSeam_01.glb"),
	"desert":preload("res://assets/environment/nature/bushes/ENV_Trail_CaravanWash_01.glb"),
	"lake":preload("res://assets/environment/nature/coastal_plants/ENV_Trail_ReedFishery_01.glb"),
	"forest":preload("res://assets/environment/nature/bushes/ENV_Trail_ResinGrove_01.glb")
}
# Longitudinal drift, width and height of the living margin, wind bearing.
const PROFILE := {
	"snow":Vector4(1.21,.81,.76,-.52), "tide":Vector4(1.42,.77,.65,.36),
	"volcano":Vector4(1.07,.89,.95,1.14), "desert":Vector4(1.31,.85,.75,.45),
	"lake":Vector4(.92,1.13,1.17,-.74), "forest":Vector4(.88,1.22,1.24,1.53)
}
enum { STORY, CONTOUR, COLONY, FIND, SCRUB, RISE, CANOPY, LEDGE }
const BACKGROUND := {
	"snow":["SnowFir","SnowStone"],"tide":["CapePine","ShoreStone"],
	"volcano":["LavaStone","LavaStone"],"desert":["DunePear","DuneStone"],
	"lake":["BayPine","ShoreStone"],"forest":["Cedar","ShoreStone"]
}
const PARTS := ["Story","Contour","Colony","Find","Scrub","Rise","Canopy","Ledge"]
const DISTANCES := [124.,81.,53.,34.,55.,113.,168.,138.]
const WORK_SITES := {
	"snow":[Vector2(-182,-252),Vector2(-244,-304)], "tide":[Vector2(-218,11),Vector2(-279,-11)],
	"volcano":[Vector2(-198,259),Vector2(-207,294)], "desert":[Vector2(311,266),Vector2(334,279)],
	"lake":[Vector2(389,40),Vector2(467,65)], "forest":[Vector2(271,-236),Vector2(302,-249)]
}
var world
var rng:=RandomNumberGenerator.new()
var meshes:Dictionary
var lava_bounds:Rect2
var bridge_bounds:Rect2
var kind_offset:Dictionary
var zone_ids:Array
var buckets:Dictionary
var occupied:Dictionary
var reserved:Dictionary
var ground:=preload("groundcover_pigment.tres")

func build(terrain,parent:Node3D)->void:
	world=terrain
	lava_bounds=Rect2(Geo.LAVA_CREEK[0],Vector2.ZERO)
	for point:Vector2 in Geo.LAVA_CREEK:lava_bounds=lava_bounds.expand(point)
	lava_bounds=lava_bounds.grow(3.81)
	bridge_bounds=Rect2(Geo.FOREST_BRIDGES[0][0],Vector2.ZERO)
	for bridge:Array in Geo.FOREST_BRIDGES:
		for point:Vector2 in bridge:bridge_bounds=bridge_bounds.expand(point)
	bridge_bounds=bridge_bounds.grow(2.91)
	zone_ids=Geo.ZONES.keys()
	rng.seed=9468712
	for id:String in KITS:
		var kit:Node3D=KITS[id].instantiate()
		kind_offset[id]=meshes.size()*PARTS.size()
		meshes[id]=[]
		for part:String in PARTS.slice(0,CANOPY):meshes[id].append(kit.get_node(part).mesh)
		for part:String in BACKGROUND[id]:meshes[id].append(world.landscape_mesh(part))
		kit.free()
		for place:Vector2 in WORK_SITES[id]:
			for i in range(12):
				var d:=Vector2.from_angle(i*2.399)
				if _waystation(id,place+d*sqrt(i)*1.3,d.orthogonal()):break
		var approach:Array=Geo.ROUTES[id]
		_trail(id,approach.slice(maxi(1,approach.find(Geo.ENTRANCES[id])-2)),false)
	for id:String in Geo.OUTER_ROUTES:
		_trail(id,Geo.OUTER_ROUTES[id],true)
	_trail("lake",Geo.LAKE_SHORE_ROAD,false)
	_trail("tide",Geo.TIDAL_SPIT,false)
	_trail("forest",Geo.FOREST_BRANCH,false)
	_wilds()
	# Intermittent groups frame the meadows and scree routes outside the clear shoulder.
	rng.seed=710340
	for id:String in Geo.OUTER_ROUTES:_frames(Geo.OUTER_ROUTES[id])
	for id:String in Geo.ROUTES:
		var path:Array=Geo.ROUTES[id]
		_frames(path.slice(maxi(1,path.find(Geo.ENTRANCES[id])-1)))
	_windthrow_and_frost_lines()
	_flush(parent)

func _trail(key:String,path:Array,transition:bool)->void:
	var mileage:=0.0
	var cursor:=rng.randf_range(1.0,3.8)
	var story_at:=rng.randf_range(14,36)
	for i in range(1,path.size()):
		var a:Vector2=path[i-1]
		var b:Vector2=path[i]
		var forward:=a.direction_to(b)
		var side:=forward.orthogonal()
		var length:=a.distance_to(b)
		while cursor<length:
			var center:=a+forward*cursor
			var id:=Geo.zone_at(center) if transition else key
			if not KITS.has(id):id=key.get_slice("_",0)
			var shoulder:=side*(1.0 if sin((mileage+cursor)*.072+forward.x*3.2)>-.11 else -1.0)
			var width:=rng.randf_range(4.35,7.2)
			_patch(id,center+shoulder*width,forward,1.06,true)
			var lee_width:=rng.randf_range(7.3,13.2)
			if sin((mileage+cursor)*.035+forward.y*3.9)>.22:lee_width+=5.3
			_patch(id,center-shoulder*lee_width+forward*2.4,forward,.93,true)
			if rng.randf()<.76:
				_patch(id,center+shoulder*rng.randf_range(12.5,23.5),forward,1.12,false)
			if mileage+cursor>story_at:
				_waystation(id,center+shoulder*rng.randf_range(5.4,8.8),forward)
				story_at+=rng.randf_range(79.,141.)
			cursor+=rng.randf_range(3.8,7.9)
		cursor-=length
		mileage+=length

func _frames(route:Array)->void:
	var cursor:=rng.randf_range(9.,24.)
	for i in range(1,route.size()):
		var a:Vector2=route[i-1]
		var b:Vector2=route[i]
		var axis:=a.direction_to(b)
		var side:=axis.orthogonal()*(1.0 if rng.randf()>.46 else -1.0)
		var length:=a.distance_to(b)
		while cursor<length:
			var p:=a+axis*cursor+side*rng.randf_range(10.5,16.8)
			cursor+=rng.randf_range(22.,43.)
			var id:=Geo.zone_at(p)
			if not KITS.has(id) or not _safe(id,p,5.8) or Geo.sheltered(p):continue
			var lush:=id in ["snow","lake","forest"]
			var native_tree:bool=lush or (id=="tide" and world.ground_height(p.x,p.y)>2.35)
			var mountain:=id in ["snow","volcano","desert"]
			var height:=rng.randf_range(1.96,3.16) if mountain else rng.randf_range(1.18,2.48)
			# A low shoulder points into the central standing mass; offshoots form
			# gaps between them, with the largest faces several metres away.
			for k in rng.randi_range(3,6):
				var q:=p+axis*(k-1.2)*2.05+side*rng.randf_range(.08,4.15)
				if not _safe(id,q,5.45):continue
				var tier:=height*rng.randf_range(.58,1.29)
				var grade:=_slope(q)
				if grade.length_squared()>.91:continue
				var scale3:=Vector3(tier*rng.randf_range(1.08,1.74),tier*rng.randf_range(.64,1.23),tier)
				_put(id,LEDGE,q,axis.rotated(.25*rng.randfn(0,1.)),scale3,grade*.74,.21)
				# Retain a generous cross-country margin on both flanks.
				if world._road_distance(q)>5.9:
					world.block_disc(Vector3(q.x,world.ground_height(q.x,q.y),q.y),.41*tier,.78*tier)
			if native_tree:
				for k in rng.randi_range(2,4):
					var q:=p+side*rng.randf_range(0.9,4.6)+axis*rng.randf_range(-4.7,5.1)
					if not _safe(id,q,5.8) or _slope(q).length_squared()>.85:continue
					var s:=rng.randf_range(.52,1.04)
					if id=="tide":s*=.88
					_put(id,CANOPY,q,axis.rotated(rng.randf_range(-PI,PI)),Vector3.ONE*s,Vector2.ZERO,.13)
					world.block_disc(Vector3(q.x,world.ground_height(q.x,q.y),q.y),.25*s,2.8*s)
		cursor-=length
func _wilds()->void:
	# Offset seed points in irregular 12.8m lots. Correlated omissions leave
	# continuous clear snow patches and sandy washes, rather than uniform noise.
	for z in range(-39,38):
		for x in range(-36,47):
			var p:=(Vector2(x,z)+Vector2(rng.randf_range(.08,.92),rng.randf_range(.08,.92)))*12.8
			var id:=Geo.zone_at(p)
			if not KITS.has(id) or Geo.mainland_distance(p)<2.8:continue
			var opening:=sin(p.x*.039+p.y*.020)*.46+cos(p.y*.051-p.x*.016)*.32
			if opening<-.51 and rng.randf()<.69:continue
			var bearing:float=PROFILE[id].w+.33*sin(p.x*.026+p.y*.012)
			var axis:=Vector2.from_angle(bearing)
			if id=="lake" and absf(Geo.lake_distance(p))<17.0:
				axis=Geo.LAKE_CENTER.direction_to(p).orthogonal()
			if id=="tide" and p.distance_to(Vector2(-248,9))<63:
				axis=Vector2(-248,9).direction_to(p).orthogonal()
			_patch(id,p,axis,rng.randf_range(.75,1.27),false)
			if opening>.05:
				_patch(id,p+axis*rng.randf_range(4.5,7.2)+axis.orthogonal()*rng.randf_range(-3.,3.),axis,.81,false)

func _windthrow_and_frost_lines()->void:
	# The frozen north and the cedar woods retain broad fallen material after
	# winter storms. Cross-grain lines and root plates lie apart from live shrubs.
	rng.seed=18673
	for iz in range(-49,-7):
		for ix in range(-45,58):
			var p:=(Vector2(ix,iz)+Vector2(rng.randf_range(.1,.9),rng.randf_range(.1,.9)))*10.8
			var id:=Geo.zone_at(p)
			if id!="snow" and id!="forest":continue
			if sin(p.x*.051+.29*cos(p.y*.044))+.53*cos(p.y*.038)<-.61:continue
			var along:=Vector2.from_angle(PROFILE[id].w+.82+sin(p.x*.021+p.y*.041)*.57)
			var count:=2 if rng.randf()<.56 else 1
			for j in count:
				var q:=p+along.orthogonal()*j*rng.randf_range(2.1,3.8)+along*j*rng.randf_range(-.8,1.8)
				if not _safe(id,q,4.15):continue
				var slope:=_slope(q)
				if slope.length_squared()>.87:continue
				var s:=rng.randf_range(1.02,1.31)
				var part:=RISE if j>0 and rng.randf()<.58 else CONTOUR
				var dimensions:=Vector3(s*rng.randf_range(1.12,1.51),s*.78,s)
				_put(id,part,q,along.rotated(rng.randf_range(-.49,.49)),dimensions,slope,.083)
func _safe(id:String,p:Vector2,width:float)->bool:
	return _foot(id,p,width)>-INF

func _foot(id:String,p:Vector2,width:float)->float:
	if world._road_distance(p)<width or world.blocked(p):return -INF
	# Only these bounded patches contain lava or wooden footbridges.
	if id=="volcano" and lava_bounds.has_point(p) and Geo.path_distance(p,Geo.LAVA_CREEK)<3.8:return -INF
	if id=="forest" and bridge_bounds.has_point(p):
		for span:Array in Geo.FOREST_BRIDGES:
			if Geo.path_distance(p,span)<2.90:return -INF
	var level:float=world.ground_height(p.x,p.y)
	return level if level>=(.54 if id!="lake" else Geo.LAKE_LEVEL+.01) else -INF

func _slope(p:Vector2)->Vector2:
	return Vector2(world.ground_height(p.x+1,p.y)-world.ground_height(p.x-1,p.y),
		world.ground_height(p.x,p.y+1)-world.ground_height(p.x,p.y-1))*.5

func _waystation(id:String,p:Vector2,axis:Vector2)->bool:
	if not _safe(id,p,4.0) or Geo.sheltered(p):return false
	var tile:=Vector2i((p/36.0).floor())
	if reserved.has(tile):return false
	var slope:=_slope(p)
	if slope.length()>.32:return false
	var scale1:=rng.randf_range(.85,1.08)
	_put(id,STORY,p,axis,Vector3.ONE*scale1,slope*.58,.075)
	# The keeper can walk around or up to each marker, pot and sled.
	world.block_disc(Vector3(p.x,world.ground_height(p.x,p.y),p.y),.65*scale1,1.0)
	reserved[tile]=true
	return true

func _patch(id:String,p:Vector2,axis:Vector2,size:float,roadside:bool)->void:
	var cell:=Vector2i((p/3.0).floor())
	if occupied.has(cell) or not _safe(id,p,2.85):return
	var slope:=_slope(p)
	if slope.length_squared()>1.57:return
	occupied[cell]=true
	var profile:Vector4=PROFILE[id]
	if slope.length()>.11 and not roadside:
		var tangent:=slope.orthogonal().normalized()
		if tangent.dot(axis)<0:tangent=-tangent
		axis=axis.lerp(tangent,.64).normalized()
	var side:=axis.orthogonal()
	if side.dot(slope)>0:side=-side
	var reach:=rng.randf_range(3.6,5.9)*profile.x
	var width:=rng.randf_range(.95,2.60)*profile.y
	# Broken ribs are normally 3–5 m long. Split offsets, branch forks and gaps
	# keep each drift asymmetrical when seen end-on from the path.
	var count:=rng.randi_range(2,4)
	for j in count:
		var q:=p+axis*((float(j)/count-.39)*reach+rng.randf_range(-.68,.68))+side*rng.randf_range(-width,width)
		if not _safe(id,q,3.75):continue
		var s:=size*rng.randf_range(.72,1.18)
		var foot:=_slope(q)
		if foot.length_squared()>1.45:continue
		_put(id,CONTOUR,q,axis.rotated(rng.randf_range(-.55,.55)),Vector3(s*rng.randf_range(.73,1.22),s*rng.randf_range(.75,1.38),s),foot,.085)
	# Distinct second layer: crowded rosettes, woody heather, tidal kelp, stone
	# shards or flowering iris each move downhill from the heavier material.
	var family:=sin(p.x*.14+p.y*.088)+cos(p.y*.10+p.x*.022)
	var frequency:=.68 if family>.52 else (.15 if family<-.45 else .40)
	if id in ["lake","volcano"]:frequency*=.60
	var n:=rng.randi_range(21,31)
	if id=="lake":n+=6
	for j in n:
		var q:=p+axis*rng.randfn(0,reach*.62)+side*rng.randfn(width*.80,width*.72)
		var foot_y:=_foot(id,q,2.28)
		if foot_y==-INF:continue
		var s:=size*rng.randf_range(.88,1.67)
		var aim:=axis.rotated(rng.randf_range(-2.65,2.65))
		var kind:=COLONY if rng.randf()<frequency else SCRUB
		_put(id,kind,q,aim,Vector3(s,s*profile.z,s),slope*.80,.043,foot_y)
	# These taller groups are intermittent, set back across the shoulder or on a crest.
	if family > .23 and rng.randf()<(.43 if roadside else .61):
		var q:=p-side*rng.randf_range(2.,5.8)
		if _safe(id,q,6.2):
			var s:=rng.randf_range(.70,1.39)*size
			_put(id,RISE,q,axis.rotated(rng.randf_range(-1.02,1.24)),Vector3(s,s*rng.randf_range(.67,1.16),s),_slope(q)*.72,.090)
	# Loose shells, tinder fungi, scree chips, seed wings and lily leaves
	# follow the wash beyond the denser stands. Each origin is one authored clump.
	for j in rng.randi_range(13,23):
		var q:=p+axis*rng.randfn(.22,reach*.82)+side*rng.randfn(width*.90,width*.99)
		var foot_y:=_foot(id,q,1.53)
		if foot_y==-INF:continue
		var s:=rng.randf_range(.73,1.49)*size
		_put(id,FIND,q,axis.rotated(rng.randf_range(-2.4,2.4)),Vector3(s,s,s),slope,.018,foot_y)

func _put(id:String,part:int,p:Vector2,direction:Vector2,scale3:Vector3,slope:Vector2,embed:float,foot_y:float=-INF)->void:
	var basis:=Basis(Vector3.UP,atan2(-direction.y,direction.x)).scaled_local(scale3)
	var grade:=Basis(Vector3(1,slope.x,0),Vector3.UP,Vector3(0,slope.y,1))
	if foot_y==-INF:foot_y=world.ground_height(p.x,p.y)
	var pos:=Vector3(p.x,foot_y-embed,p.y)
	var cell:=32.0 if part==FIND else 48.0
	var key:=Vector3i(floori(p.x/cell),int(kind_offset[id])+part,floori(p.y/cell))
	if not buckets.has(key):buckets[key]=[]
	buckets[key].append(Transform3D(grade*basis,pos))

func _flush(parent:Node3D)->void:
	for key:Vector3i in buckets:
		var part:=posmod(key.y,PARTS.size())
		var id:String=zone_ids[floori(float(key.y)/PARTS.size())]
		var transforms:Array=buckets[key]
		var batch:=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=meshes[id][part]
		batch.instance_count=transforms.size()
		for i in transforms.size():batch.set_instance_transform(i,transforms[i])
		var node:=MultiMeshInstance3D.new()
		node.name="Trail_%s_%s_%d_%d"%[id,PARTS[part],key.x,key.z]
		node.multimesh=batch
		node.material_override=ground
		node.visibility_range_end=DISTANCES[part]
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if part in [STORY,CANOPY,LEDGE] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)