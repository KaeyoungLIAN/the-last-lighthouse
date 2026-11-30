extends "graybay_trade.gd"
## Work corners stay at the bearing of their plots when the harbor survey changes.
const Plan := preload("graybay_plan.gd")
var lot_scale:=1.0

func build(w,district: Node3D) -> void:
	world=w
	_rng.seed=160293
	var workyards:=Node3D.new()
	workyards.name="QuarterWorkyards"
	district.add_child(workyards)
	_area(workyards,"Shipwrights")
	_slipway()
	_flush()
	_area(workyards,"TerraceKitchens")
	_upper_lanes()
	_terrace_stoops()
	_flush()
	_area(workyards,"PublicAlmanac")
	_guild()
	_flush()

func _area(parent: Node3D,label: String) -> void:
	var area:=Node3D.new()
	area.name=label
	parent.add_child(area)
	_begin(area)

func _lot(kind: String,near: Vector2) -> void:
	var nearest: Array
	var distance:=INF
	for plot: Array in Plan.PLOTS:
		if plot[0]!=kind: continue
		var d:=near.distance_squared_to(Vector2(plot[1],plot[2]))
		if d<distance:
			nearest=plot
			distance=d
	_base(nearest[1],nearest[2],nearest[3])
	lot_scale=nearest[4]
	# Same four corner bearings as the raised building plinth.
	var size: Vector2=Plan.BUILDING_SIZES[kind]*lot_scale
	var foundation:=_pin.y
	for x: float in [-.47,.47]:
		for z: float in [-.47,.47]:
			var p:=_pin+_angle*Vector3(x*size.x,0,z*size.y)
			foundation=maxf(foundation,world.ground_height(p.x,p.z))
	_pin.y=foundation-.055

func _stock(id: String,x: float,z: float,yaw: float=0.,size: float=1.,height: float=0.,wall: bool=false) -> void:
	_display(id,x*lot_scale,z*lot_scale,yaw,size*lot_scale,height*lot_scale,wall)

func _slipway() -> void:
	# The open center contains the keel under construction. The loft spar and
	# back wall carry the tools, leaving the entire frontage open to the slip.
	_lot("slip",Vector2(-79,36))
	_stock("Coopers",1.90,-1.56,-4,.88)
	_stock("SailBolts",-1.94,-1.44,6,.80)
	_stock("SailBolts",-2.40,-.89,86,.69)
	_stock("Sheave",2.74,-.55,-4,.83)
	_stock("OilCask",3.53,-.95,-9,.76)
	_stock("NetFloats",-3.42,.09,-92,.85)
	_coil(_ground(Vector2(3.29,.35)),.35,.16)
	_coil(_ground(Vector2(-2.84,1.20)),.26,1.31)
	_lot("loft",Vector2(-67,35))
	_stock("StormLights",2.62,.18,88,.82)
	_stock("Stoneware",2.68,1.38,4,.80)
	_stock("SailBolts",-2.65,-.05,-89,.82)
	_lot("net",Vector2(-61,34))
	_stock("LobsterPot",-2.54,.00,76,.92)
	_stock("HerringCreel",-2.67,1.25,-8,.86)
	_stock("HangingHerring",1.90,2.10,1,.75,1.57,true)
	_lot("net",Vector2(-94,43))
	_stock("NetFloats",-2.51,.28,-91,.88)
	_stock("LobsterPot",-2.73,1.53,73,.82)
	_stock("HerringCreel",1.93,2.30,14,.80)
	# The mooring falls lie flat just inside the pier edges.
	_coil(Vector3(-79.07,Plan.DECK+.025,25.8),.34,.62)
	_coil(Vector3(-74.18,Plan.DECK+.025,18.15),.28,1.83)
	_coil(Vector3(-83.52,Plan.DECK+.025,22.47),.24,-.57)

func _ground(local: Vector2) -> Vector3:
	var point:=_pin+_angle*Vector3(local.x*lot_scale,0,local.y*lot_scale)
	point.y=world.ground_height(point.x,point.z)
	return point

func _stick(a: Vector3,b: Vector3,r: float,color: String) -> void:
	var axis:=b-a
	world.model("7_100",(a+b)*.5,Vector3(r,axis.length(),r),color,atan2(-axis.z,axis.x),false,acos(clampf(axis.normalized().y,-1,1)))

func _coil(o: Vector3,radius: float,phase: float) -> void:
	var prev:=o+Vector3(cos(phase)*radius*.25,.032,sin(phase)*radius*.19)
	for i in range(1,70):
		var t:=float(i)/69
		var a:=phase+TAU*3.35*t
		var r:=radius*(.25+.75*t)
		var next:=o+Vector3(cos(a)*r,.032+.008*sin(2*a),sin(a)*r*.81)
		_stick(prev,next,.046,"#a88861" if i%5 else "#aa906e")
		prev=next
	var end:=prev+Vector3(cos(phase+.71),0,sin(phase+.71))*.21
	_stick(prev,end,.043,"#9c805e")

func _upper_lanes() -> void:
	var beds:=_beds()
	_lot("kitchen",Vector2(-64,41))
	_kitchen_bed(beds,Vector2(-2.98,.05),Vector2(.52,1.42))
	_stock("SaltRose",-2.54,-.43,-90,.94)
	_stock("Hydrangea",-2.38,1.67,-31,.74)
	_stock("Stoneware",1.84,2.10,21,.68)
	_chime(-1.57,1.81,2.83)
	_lot("kitchen",Vector2(-76,41))
	_kitchen_bed(beds,Vector2(2.85,-.35),Vector2(.43,1.39))
	_stock("SaltRose",2.45,-.51,89,.90)
	_stock("Citrus",1.86,1.97,17,.66)
	_stock("Stoneware",2.36,1.08,78,.76)
	_lot("row",Vector2(-75,52))
	_stock("Hydrangea",3.45,-.76,17,.73)
	_stock("SailBolts",3.41,.21,79,.82)
	_chime(-1.6,1.90,3.60)
	_chime(.34,1.99,3.90)
	_lot("kitchen",Vector2(-81,53))
	_kitchen_bed(beds,Vector2(-2.79,-.12),Vector2(.41,1.15))
	_stock("Hydrangea",-2.66,.95,21,.70)
	_lot("row",Vector2(-59,62))
	_chime(2.32,1.99,3.97)
	_stock("Stoneware",3.36,-.66,92,.75)
	_stock("SaltRose",3.39,.32,86,.93)
	_finish_beds(beds)

func _kitchen_bed(bed: Plants,center: Vector2,extent: Vector2) -> void:
	# Two staggered vegetable rows; a low course of hand-sized stones retains the slope edge.
	for row in 2:
		for i in 8:
			var p:=_ground(center+Vector2((float(row)-.5)*extent.x*1.24,extent.y*(-.82+.225*i+.08*row)))
			bed.plant(1 if (row+i)%4 else 0,p,_rng.randf_range(.78,1.07),_rng.randf()*TAU)
	var corners: Array[Vector2]=[center+Vector2(-extent.x,-extent.y),center+Vector2(-extent.x,extent.y),
		center+extent,center+Vector2(extent.x,-extent.y)]
	for i in 4:
		var a: Vector2=corners[i]
		var b: Vector2=corners[(i+1)%4]
		var count:=maxi(2,roundi(a.distance_to(b)/.42))
		var start:=_ground(a)
		var axis:=_ground(b)-start
		var yaw:=atan2(axis.x,axis.z)
		for k in count:
			var stone:=_ground(a.lerp(b,(k+.5)/count))
			var height:=_rng.randf_range(.14,.19)
			world.model("7_84",stone+Vector3.UP*height*.43,Vector3(.26,height,a.distance_to(b)*lot_scale/count*1.11),
				["#9d9b87","#8b8e85","#bdaf96"][(k+i)%3],yaw+_rng.randf_range(-.045,.045))

func _chime(x: float,z: float,height: float) -> void:
	var socket:=_pin+_angle*Vector3(x,height,z)*lot_scale
	var end:=socket+_angle*Vector3(0,0,.47)*lot_scale
	_stick(socket,end,.054,"#716345")
	_stick(socket-Vector3.UP*.21,end,.029,"#ac8859")
	var crown:=end-Vector3.UP*.17
	_stick(end,crown,.021,"#77654d")
	world.model("12_70",crown,Vector3(.34,.060,.34)*lot_scale,"#bd9960")
	for i in 5:
		var angle:=TAU*i/5.
		var rim:=crown+_angle*Vector3(cos(angle)*.126,-.027,sin(angle)*.126)*lot_scale
		var top:=rim-Vector3.UP*(.073+.031*((i*3)%4))*lot_scale
		var bottom:=top-Vector3.UP*(.29+.054*((i*7)%4))*lot_scale
		_stick(rim,top,.014,"#655c4b")
		_stick(top,bottom,.053,"#a99464" if i%2 else "#c9ac72")
	var sail:=crown-Vector3.UP*.67*lot_scale
	_stick(crown,sail,.014,"#756844")
	world.model("4_86",sail,Vector3(.14,.21,.036)*lot_scale,"#6d9c98",_angle.get_euler().y+.52)

func _guild() -> void:
	_lot("hall",Vector2(-26,5))
	# Mariner's public notices use a two-post frame, west of the ceremonial entry.
	var stand:=Vector2(-5.58,1.38)
	var turn:=-69.
	var origin:=_ground(stand)
	var facing:=_angle*Basis(Vector3.UP,deg_to_rad(turn))
	for side: float in [-1.,1.]:
		var foot:=origin+facing*Vector3(side*.94,0,0)
		foot.y=world.ground_height(foot.x,foot.z)
		var top:=Vector3(foot.x,origin.y+2.26,foot.z)
		_stick(foot,top,.10,"#756348")
		world.model("8_86",foot+Vector3.UP*.11,Vector3(.24,.26,.24),"#a59c85")
		world.block_disc(foot,.11,1.95)
	_display("Archipelago",stand.x,stand.y,turn,.68,1.66)
	_stock("Hydrangea",-5.79,2.35,-40,.75)
	_stock("MapPress",3.36,3.12,0,.82)
	_stock("BoundFolios",3.79,3.14,11,.62,1.24)
	_stock("Armillary",3.05,3.12,-11,.56,1.24)
	_stock("BeaconOptic",4.79,2.91,91,.89)
	_lot("net",Vector2(-34,5))
	_stock("SailBolts",-2.46,-.72,83,.77)
	_stock("StormLights",2.52,-.16,84,.76)
func _terrain_floor(p: Vector3) -> float:
	return world._surface_height(p.x,p.z)

func _terrace_stoops() -> void:
	for parcel: Array in Plan.PLOTS:
		var kind: String=parcel[0]
		if not kind in ["row","kitchen"]: continue
		_lot(kind,Vector2(parcel[1],parcel[2]))
		var extents: Vector2=Plan.BUILDING_SIZES[kind]*lot_scale*.5
		# Face every exposed foundation, including the uphill houses with a low front door.
		for turn in 4:
			var side:=Basis(Vector3.UP,turn*PI*.5)
			var half_width:=extents.x if turn%2==0 else extents.y
			var offset:=extents.y if turn%2==0 else extents.x
			_face_plinth(_angle*side,half_width,offset)
		var front:=extents.y+.53*lot_scale
		var first: float=(-.88 if kind=="row" else .856)*lot_scale
		var last: float=2.25*lot_scale if kind=="row" else first
		var threshold:=_pin+_angle*Vector3(first,0,front)
		if _pin.y-_terrain_floor(threshold)>.24:
			_side_stair(front,first,last,-1.0 if kind=="kitchen" and _pin.x< -78.0 else 1.0)

func _face_plinth(direction: Basis,half_width: float,offset: float) -> void:
	var row_height:=.258
	var stone_colors:=["#9d9b8f","#a49e89","#90918a","#b4a38e","#a2a39a"]
	var azimuth:=direction.get_euler().y
	var end:=_pin+direction*Vector3(0,0,offset+.035)
	var max_courses:=0
	for bearing: float in [-1.0,0.0,1.0]:
		var q:=end+direction.x*half_width*bearing
		max_courses=maxi(max_courses,ceili((_pin.y-_terrain_floor(q)+.19)/row_height))
	for row in max_courses:
		var head:=_pin.y-row*row_height+.015
		var cursor:=-half_width
		var stone_index:=0
		while cursor<half_width-.015:
			var width:=minf(half_width-cursor,.34 if row%2 and stone_index==0 else _rng.randf_range(.54,.77))
			var center:=end+direction.x*(cursor+width*.5)
			var ground:=_terrain_floor(center)
			if head>ground-.06:
				var bottom:=maxf(ground-.10,head-row_height+.014)
				if head-bottom>.022:
					center.y=(head+bottom)*.5
					world.model("box",center,Vector3(width-.012,head-bottom,.095),
						stone_colors[(row+stone_index)%stone_colors.size()],azimuth)
			cursor+=width
			stone_index+=1

func _side_stair(front: float,first: float,last: float,side: float) -> void:
	# Both row-house doors share a narrow stoop. Steps run along the facade so the
	# full walking width of the lane below remains available even on a two-metre rise.
	var along:=_angle.x*side
	var edge:=first*side-.68*lot_scale
	var right:=last*side+.30*lot_scale
	var half_depth:=.41*lot_scale
	var top:=_pin.y+.064*lot_scale
	var outer:=_pin+along*edge+_angle.z*front
	var bottom:=_terrain_floor(outer)
	var steps:=maxi(2,ceili((top-bottom)/.18))
	var run:=float(steps)*.285
	var toe:=outer-along*run
	for i in 2:
		bottom=_terrain_floor(toe)+.023
		steps=maxi(2,ceili((top-bottom)/.18))
		run=steps*.285
		toe=outer-along*run
	var angle:=_angle.get_euler().y
	var stone_colors:=["#b4aa97","#b7b09a","#a8a796","#c0b39d"]
	for i in steps:
		var p:=toe+along*(i+.5)*.285
		var tread:=lerpf(bottom,top,(i+1.)/steps)
		var ground:=_terrain_floor(p)
		var rise:=maxf(.079,tread-ground+.08)
		world.model("box",Vector3(p.x,tread-rise*.5-.022,p.z),Vector3(.29,rise,half_depth*2-.045),"#938f7e",angle)
		world.model("box",Vector3(p.x,tread-.035,p.z),Vector3(.302,.070,half_depth*2+.068),
			stone_colors[i%4],angle)
	var a:=outer+along*.012
	var b:=outer+along*(right-edge)
	var count:=ceili((right-edge)/.55)
	for i in count:
		var p:=a.lerp(b,(i+.5)/count)
		var ground:=_terrain_floor(p)
		var thick:=maxf(.13,top-ground+.13)
		var breadth:=(right-edge)/count
		world.model("box",Vector3(p.x,top-thick*.5-.046,p.z),Vector3(breadth+.006,thick,half_depth*2-.07),"#898c80",angle)
		world.model("box",Vector3(p.x,top-.045,p.z),Vector3(breadth-.010,.09,half_depth*2+.048),stone_colors[(i+1)%4],angle)
		# Mortared outer cheek of the stoop; color and joints continue across the facade.
		var face:=p+_angle.z*(half_depth-.018)
		var courses:=ceili(thick/.24)
		for j in courses:
			var high:=top-.075-j*.24
			var low:=maxf(ground-.06,high-.225)
			if high-low>.02:
				world.model("box",Vector3(face.x,(high+low)*.5,face.z),Vector3(breadth-.013,high-low,.067),stone_colors[(j+i)%4],angle)
	world._expedition._register(Vector2(toe.x,toe.z),Vector2(outer.x,outer.z),bottom,top,half_depth)
	world._expedition._register(Vector2(a.x,a.z),Vector2(b.x,b.z),top,top,half_depth)
	if top-bottom<.70: return
	var rail_start:=outer+_angle.z*(half_depth*.94)+along*.12
	var rail_end:=b+_angle.z*(half_depth*.94)
	var posts:=maxi(2,ceili(rail_start.distance_to(rail_end)/.92)+1)
	for i in posts:
		var foot:=rail_start.lerp(rail_end,float(i)/(posts-1))
		foot.y=top
		world.model("box",foot+Vector3.UP*.32,Vector3(.077,.64,.077),"#59817c",angle)
		world.model("8_80",foot+Vector3.UP*.65,Vector3(.095,.074,.095),"#b6a27b",angle)
		world.block_disc(foot,.08,.67)
	for height: float in [.24,.60]:
		rail_start.y=top+height
		rail_end.y=top+height
		_stick(rail_start,rail_end,.067 if height>.4 else .045,"#8b7355")
