extends RefCounted
## Profile each run of ground before planting it. Colonies have a windward bed,
## a lee fringe and a scatter of smaller material carried downslope.
const Geo := preload("expedition_geography.gd")
const PAIRS := {
	"snow":preload("res://assets/environment/nature/rocks/ENV_Moraine_JuniperBench_01.glb"),
	"tide":preload("res://assets/environment/nature/coastal_plants/ENV_Reef_WrackPool_01.glb"),
	"volcano":preload("res://assets/environment/nature/rocks/ENV_Vein_SulphurBasalt_01.glb"),
	"desert":preload("res://assets/environment/nature/bushes/ENV_Bank_ArroyoBloom_01.glb"),
	"lake":preload("res://assets/environment/nature/coastal_plants/ENV_Bank_IrisWillow_01.glb"),
	"forest":preload("res://assets/environment/nature/bushes/ENV_Log_FernNursery_01.glb"),
}
# Bed length, gap, wind orientation and vertical scale of the midground specimens.
const GROWTH := {
	"snow":Vector4(9.8,6.9,-.48,.85), "tide":Vector4(13.6,8.8,.39,.68),
	"volcano":Vector4(8.5,8.7,1.14,.95), "desert":Vector4(11.4,9.5,.48,.95),
	"lake":Vector4(8.8,5.6,-.74,1.25), "forest":Vector4(7.6,4.8,1.53,1.25)
}
const MID_FORM := {
	"snow":"SnowFir","tide":"ShoreStone","volcano":"LavaStone",
	"desert":"DunePear","lake":"BayPine","forest":"Cedar"
}
const FRINGE_FORM := {
	"snow":"SnowStone","tide":"SeaKale","volcano":"LavaStone",
	"desert":"DunePear","lake":"SeaBent","forest":"SeaThrift"
}

var world
var plants
var small: Dictionary
var pairs: Dictionary
var middle: Dictionary
var fringe_forms: Dictionary
var rng := RandomNumberGenerator.new()
var occupied: Dictionary

func build(terrain,cover,species:Dictionary) -> void:
	world=terrain
	plants=cover
	small=species
	rng.seed=527419
	for id:String in PAIRS:
		var pair:Node3D=PAIRS[id].instantiate()
		pairs[id]=[plants.add_static(pair.get_node("Bed").mesh),plants.add_static(pair.get_node("Edge").mesh)]
		middle[id]=plants.add_static(world.landscape_mesh(MID_FORM[id]))
		fringe_forms[id]=plants.add_static(world.landscape_mesh(FRINGE_FORM[id]))
		pair.free()
		var route:Array=Geo.ROUTES[id]
		_shoulders(id,route.slice(maxi(0,route.find(Geo.ENTRANCES[id])-1)))
		_site_margins(id)
		_hinterland(id)
	_shoreline()
	_shoulders("forest",Geo.FOREST_BRANCH)
	_shoulders("tide",Geo.TIDAL_SPIT)

func _shoulders(id:String,route:Array) -> void:
	var profile:Vector4=GROWTH[id]
	var station:=rng.randf_range(0.7,4.0)
	for i in range(1,route.size()):
		var a:Vector2=route[i-1]
		var b:Vector2=route[i]
		var run:=a.direction_to(b)
		var side:=run.orthogonal()
		while station<a.distance_to(b):
			var along:=a+run*station
			var width:=rng.randf_range(4.1,5.9)
			var uphill:=1.0 if _y(along+side*width)>_y(along-side*width) else -1.0
			var bank:=uphill if rng.randf()<.61 else -uphill
			_colony(id,along+side*bank*width,run,1.0,true)
			if rng.randf()<.68:
				_colony(id,along-side*bank*rng.randf_range(6.7,10.6)+run*3.1,run,.71,true)
			if rng.randf()<.42:
				_colony(id,along+side*bank*rng.randf_range(14.0,23.0),run,1.29,false)
			station+=rng.randf_range(.88,1.48)*profile.y
		station-=a.distance_to(b)

func _site_margins(id:String) -> void:
	# Open crescents around the occupied space leave the camp entrance and the
	# approach from the hunt unobstructed. Close material breaks up broad arenas.
	for record:Array in [[Geo.ENTRANCES[id],8.0,8],[Geo.CAMPS[id],11.8,11],
			[Geo.HUNTS[id],11.2,11],[Geo.ARENAS[id],18.3,13]]:
		var center:Vector2=record[0]
		var radius:float=record[1]
		var count:int=record[2]
		var opening:=rng.randf()*TAU
		for j in count:
			var angle:=opening+.44+(TAU-.9)*(j+.2*rng.randf())/count
			var outward:=Vector2.from_angle(angle)
			var at:=center+outward*(radius+rng.randf_range(-1.3,2.4))
			_colony(id,at,outward.orthogonal(),rng.randf_range(.82,1.22),j%3!=0)
		for j in 4:
			var dir:=Vector2.from_angle(opening+.52+j*.82)
			_colony(id,center+dir*(radius+11+j*.69),dir.orthogonal(),1.32,false)

func _hinterland(id:String) -> void:
	# Long, broken bands occupy the valleys between settlements. Some align to
	# the slope contour; the others follow wind direction or the shore tangent.
	var center:Vector2=Geo.CENTERS[id]
	var radius:Vector2=Geo.RADII[id]
	var profile:Vector4=GROWTH[id]
	for row in range(9):
		for column in range(10):
			var uv:=(Vector2(column+rng.randf(),row+rng.randf())/Vector2(10,9)-Vector2(.5,.5))*2.0
			if uv.length_squared()>1.0: continue
			var p:=center+uv*radius*.96
			if Geo.mainland_distance(p)<3.3 or float(Geo.region_mix(p).get(id,0))<.45: continue
			var grade:=_grade(p)
			var tangent:=Vector2.from_angle(profile.z+.42*sin(p.x*.049+p.y*.023))
			if grade.length()>.09: tangent=tangent.slerp(grade.orthogonal().normalized(),.54).normalized()
			var count:=rng.randi_range(3,6)
			for j in count:
				var q:=p+tangent*(j-count*.5)*profile.x+tangent.orthogonal()*sin(j*.89+p.x)*2.05
				_colony(id,q,tangent,rng.randf_range(.85,1.46),j%3!=0)

func _shoreline() -> void:
	# Track actual waterlines so the reed shelves and tide beds follow the lip.
	for i in range(74):
		var a:float=TAU*i/74
		var lake:=Geo.LAKE_CENTER+Vector2.from_angle(a)*Geo.LAKE_RADII
		var ray:Vector2=Geo.LAKE_CENTER.direction_to(lake)
		for k in range(13):
			var p:=lake+ray*(k-5)*1.2
			if absf(Geo.lake_distance(p))<1.5 and _y(p)>Geo.LAKE_LEVEL-.26:
				_colony("lake",p,ray.orthogonal(),1.05,true)
				break
	for i in range(33):
		var a:=TAU*i/33
		var p:=Vector2(-248,9)+Vector2(cos(a)*33.7,sin(a)*15.5)
		_colony("tide",p,Vector2(-sin(a),cos(a)),.95,true)

func _y(p:Vector2) -> float:
	return world.ground_height(p.x,p.y)

func _grade(p:Vector2) -> Vector2:
	return Vector2(_y(p+Vector2.RIGHT)-_y(p-Vector2.RIGHT),_y(p+Vector2.DOWN)-_y(p-Vector2.DOWN))*.5

func _allowed(id:String,p:Vector2,clearance:float) -> bool:
	if clearance>=3.75 and (p.distance_squared_to(Geo.CAMPS[id])<36.0 or
			p.distance_squared_to(Geo.HUNTS[id])<31.0 or p.distance_squared_to(Geo.ARENAS[id])<100.0):
		return false
	if world._road_distance(p)<clearance or world.blocked(p) or Geo.mainland_distance(p)<1.4:
		return false
	var y:=_y(p)
	if id=="lake":
		if y<Geo.LAKE_LEVEL-.28: return false
	elif y<(-.38 if id=="tide" else .08): return false
	if id=="volcano" and Geo.path_distance(p,Geo.LAVA_CREEK)<3.55:return false
	if id=="forest":
		for span:Array in Geo.FOREST_BRIDGES:
			if Geo.path_distance(p,span)<2.70:return false
	return true

func _at(kind:int,p:Vector2,along:Vector2,size:Vector3,grade:Vector2,sink:float) -> void:
	# Mesh local X follows the bank; its vertical axis stays upright while the foot
	# conforms to the local grade. A little embed depth seals irregular contacts.
	var yaw:=atan2(-along.y,along.x)
	var basis:=Basis(Vector3.UP,yaw).scaled_local(size)
	var slope:=Basis(Vector3(1,grade.x,0),Vector3.UP,Vector3(0,grade.y,1))
	plants.place(kind,Transform3D(slope*basis,Vector3(p.x,_y(p)-sink,p.y)))

func _colony(id:String,p:Vector2,along:Vector2,size:float,fringe:bool) -> void:
	if not _allowed(id,p,3.75):return
	var grid:=Vector2i((p/3.7).floor())
	if occupied.has(grid): return
	var grade:=_grade(p)
	if grade.length_squared()>1.85:return
	occupied[grid]=true
	var profile:Vector4=GROWTH[id]
	var left:=along.orthogonal()
	var forms:Array=pairs[id]
	var species:Array=small[id]
	# Tidepool water stays horizontal. Dry shell banks take the slope instead.
	var large:bool=id!="tide" or (_y(p)<2.4 and grade.length_squared()<.018)
	var bed_size:=Vector3(size*rng.randf_range(.76,1.24),size*profile.w,size*rng.randf_range(.75,1.12))
	var bed_grade:=Vector2.ZERO if id=="tide" and large else grade
	var bed:int=forms[0] if large else forms[1]
	if id=="tide" and not large and rng.randf()<.68:
		bed=middle[id]
		bed_size*=Vector3(1.78,.92,1.18)
	_at(bed,p,along,bed_size,bed_grade,.046)
	var span:float=profile.x*rng.randf_range(.47,.76)*size
	for j in rng.randi_range(2,5):
		var next:=p+along*rng.randf_range(-span,span)+left*rng.randf_range(-1.65,1.40)
		if not _allowed(id,next,2.55):continue
		var s:=size*rng.randf_range(.57,1.28)
		var alternate:=rng.randf()<(.78 if id=="tide" else .40)
		var item:int=fringe_forms[id] if alternate else forms[1]
		var silhouette:=Vector3.ONE*s
		if alternate and id in ["snow","volcano"]:silhouette*=Vector3(.52,.36,.45)
		if alternate and id=="desert":silhouette*=.68
		_at(item,next,along.rotated(rng.randf_range(-1.42,1.42)),silhouette,_grade(next),.028)
	var companion_count:=rng.randi_range(6,13)
	for j in companion_count:
		var next:=p+along*rng.randfn(0,span*.54)+left*rng.randfn(.85,1.27)
		if not _allowed(id,next,1.62):continue
		var s:=size*rng.randf_range(.66,1.50)
		var kind:int=species[1 if j%3==0 else 0]
		plants.plant(kind,Vector3(next.x,_y(next)+.015,next.y),s,rng.randf()*TAU)
	# Physical cores for the raised outcrops. The low broken fringe remains walkable.
	if id in ["snow","volcano","desert"] and bed_size.y>.91:
		for signum:float in [-1.0,1.0]:
			var core:=p+along*bed_size.x*.54*signum
			world.block_disc(Vector3(core.x,_y(core),core.y),.42*bed_size.z,.73*bed_size.y)
	if not fringe:
		var at:=p+left*rng.randf_range(3.5,5.5)
		if not _allowed(id,at,5.9):return
		var h:=size*rng.randf_range(.59,.92)
		var scale3:=Vector3.ONE*h
		if id=="tide" or id=="volcano":scale3*=Vector3(1.84,.95,1.32)
		_at(middle[id],at,along,scale3,Vector2.ZERO,.055)
		if id in ["forest","lake","snow"]:
			world.block_disc(Vector3(at.x,_y(at),at.y),h*.32,h*2.8)
