extends RefCounted
## One working trade per site. Large joinery, hand tools and harvested material
## share a few local static meshes. Walking routes remain open between the yards.
const Kit := preload("coastal_joinery.gd")
var world

func build(island) -> void:
	world=island
	_mill()
	_moor()
	_stars()
	_salt()
	_shipyard()
	_bell()
	_strand()
	_bridleway()

func _frame(p: Vector2,yaw: float) -> Kit:
	return Kit.new(world,p,yaw)

func _done(k: Kit, site: String, label: String, reach:=90.) -> void:
	k.flush(world.get_node(site),label,reach)

func _cart(k: Kit, at: Vector3,dye: Color, cargo: bool) -> void:
	for z: float in [-.63,.63]:
		k.beam(at+Vector3(-1.05,.79,z),at+Vector3(1.10,.83,z),.13,.13,k.OAK)
	for sign_x: float in [-1.,1.]:
		var z:=sign_x*.87
		k.wheel(at+Vector3(.10,.70,z),.68,Vector3.BACK,dye)
		for i in 3:
			var x:=(i-1)*.92
			k.beam(at+Vector3(x,.84,z*.83),at+Vector3(x*1.12,1.58,z*.96),.10,.088,k.END)
		for j in 3:
			var y:=.98+j*.20
			k.beam(at+Vector3(-1.19,y,z*.87),at+Vector3(1.19,y+.034,z*.87),.065,.156,dye.lerp(k.END,.18*j))
		k.beam(at+Vector3(.72,.85,z*.65),at+Vector3(3.03,.59,z*.57),.10,.15,k.OAK)
	for i in 10:
		var x:=(i-4.5)*.235
		k.beam(at+Vector3(x,.89,-.67),at+Vector3(x,.89,.67),.214,.09,k.END)
	if cargo:
		for i in 9:
			var x:=(i%3-1)*.58
			var z:=(i/3-1)*.40
			var p:=at+Vector3(x,1.15+.082*sin(i),z)
			k.paint.sweep([p,p+Vector3.UP*.13,p+Vector3.UP*.50,p+Vector3.UP*.62,p+Vector3(.05,.71,-.03)],
				[Vector2(.25,.20),Vector2(.31,.225),Vector2(.285,.195),Vector2(.115,.089),Vector2(.125,.11)],
				[k.PALE,k.IVORY,k.PALE,k.OAK],9)

func _hurdle(k: Kit,x: float,z: float,length: float, h: float) -> void:
	for i in 4:
		var ax:=x+length*i/3
		k.pole(ax,z,h+.12*sin(i*1.7),.075,k.END)
	for i in 6:
		var y:=.20+i*(h-.32)/5
		var last:=Vector3(x,y,z+.06)
		for j in 3:
			var p:=Vector3(x+length*(j+1)/3.,y-.036*sin(i+j),z+.079*cos((i+j)*PI))
			k.rope(last,p,.038,k.OAK.lerp(k.END,(i%3)*.19))
			last=p

func _mill() -> void:
	var k:=_frame(Vector2(143.4,-66.5),-.18)
	_cart(k,Vector3.ZERO,k.JADE,true)
	k.solid(.1,0,.84,1.6)
	# A block, tackle and patched fly above the weigh-in give the field a second silhouette.
	var tops: Array[Vector3]=[]
	for point:Vector2 in [Vector2(-1.8,-1.25),Vector2(2.05,-1.30),Vector2(-1.8,1.31),Vector2(2.05,1.31)]:
		tops.append(k.pole(point.x,point.y,3.23 if point.y<0. else 2.74,.105,k.OAK))
	k.panel(tops[0],tops[1],tops[3],tops[2],k.PALE,k.JADE,12,.19)
	for z:float in [-1.3,1.31]:
		k.beam(Vector3(-1.80,2.46,z),Vector3(-.98,3.07,z),.085,.09,k.END)
	k.rope(tops[1],k.root_at(3.4,-2.0),.032,k.PALE)
	_done(k,"WindwardFields","MillerWeighCart",103)
	k=_frame(Vector2(141.1,-58.7),.31)
	_hurdle(k,-3.6,0,3.4,1.02)
	_hurdle(k,.1,.11,2.8,.91)
	for j in 3:
		var at:=k.root_at(1+j*.82,.66)
		k.crate(at,Vector3(.79,.52,.72),j%2)
	_done(k,"WindwardFields","HedgeAndSeedBins",70)
	k=_frame(Vector2(151.1,-71.6),.41)
	k.table(Vector3.ZERO,Vector2(3.24,1.44),.88,k.JADE)
	for i in 5:
		k.vessel(Vector3(-1.12+i*.54,.94,.12),.24,.44,k.END,k.TAR)
	_hurdle(k,-2.2,-1.7,4.3,1.22)
	_done(k,"WindwardFields","ThreshingBench",72)
	k=_frame(Vector2(139.2,-59.0),-.3)
	for j in 3:
		var x:=(j-1)*1.28
		var base:=k.root_at(x,.53*cos(j*2.1))
		for i in 9:
			var a:=i*TAU/9+.1*j
			var u:=Vector3(cos(a),0,sin(a))
			k.paint.sweep([base+u*.49,base+u*.36+Vector3.UP*.54,base+u*.12+Vector3.UP*1.26,
				base+u*.22+Vector3.UP*(1.52+.07*sin(i))],
				[Vector2(.20,.17),Vector2(.21,.14),Vector2(.082,.067),Vector2(.105,.072)],
				[Color("#B29554"),Color("#C9AD69"),Color("#DDC58A")],5)
		k.hoop(base+Vector3.UP*.91,.34,.34,Vector3.UP,.048,k.OAK)
	_done(k,"WindwardFields","BoundWheatRicks",66)

func _moor() -> void:
	var k:=_frame(Vector2(-15.3,-97.6),.46)
	# Crofter's open lambing shelter, split-board gable and weighted turf roof.
	for x:float in [-2.15,2.15]:
		for z:float in [-1.26,1.26]:
			k.pole(x,z,1.81,.14,k.OAK)
		k.beam(Vector3(x,1.70,-1.47),Vector3(x,2.63,0),.16,.16,k.END)
		k.beam(Vector3(x,2.63,0),Vector3(x,1.70,1.47),.16,.16,k.END)
		for j in 5:
			var z:=(j-2)*.40
			k.beam(Vector3(x,1.78,z),Vector3(x,2.52-absf(z)*.59,z),.33,.069,k.OAK.lerp(k.END,j*.09))
	for sign_z:float in [-1.,1.]:
		var tiles:=[Color("#65735a"),Color("#798064"),Color("#737555"),Color("#887951")]
		for j in 13:
			var x:=(j-6)*.38
			k.beam(Vector3(x,2.65,0),Vector3(x,1.75+.036*sin(j*2.2),1.53*sign_z),.40,.16,tiles[j%4])
		k.beam(Vector3(-2.58,1.68,sign_z*1.51),Vector3(2.58,1.68,sign_z*1.51),.13,.14,k.TAR)
	for i in 3:
		k.rack(Vector3(-2.13,0,-1.24+i*.40),Vector3(2.12,0,-1.24+i*.40),1.45-i*.12,2,k.OAK)
	k.solid(0,0,1.15,2.45)
	_done(k,"HighmoorSheepWalk","ShearingByre",97)
	k=_frame(Vector2(-12.4,-109.9),-.42)
	_hurdle(k,-2.5,0,4.2,1.18)
	k.table(Vector3(0,0,1.1),Vector2(2.4,1.10),.81,k.END)
	for i in 5:
		var p:=Vector3((i-2)*.37,.86,1.13+.05*sin(i))
		k.paint.sweep([p,p+Vector3.UP*.12,p+Vector3.UP*.30,p+Vector3.UP*.37],
			[Vector2(.20,.26),Vector2(.30,.30),Vector2(.25,.27),Vector2(.13,.11)],[k.PALE,k.IVORY,k.IVORY],8)
	_done(k,"HighmoorSheepWalk","RaddleAndFleece",76)

func _stars() -> void:
	var k:=_frame(Vector2(64.9,-118.6),1.13)
	# A graduated quarter-circle on a tripod, with a plumb line and sight tube.
	var pivot:=Vector3(0,1.54,0)
	for i in 3:
		var a:=i*TAU/3+.23
		var foot:=k.root_at(1.10*cos(a),1.10*sin(a))
		k.beam(foot-Vector3.UP*.08,pivot,.15,.13,k.INDIGO)
	k.hoop(pivot,1.47,1.47,Vector3.BACK,.107,k.COPPER,32)
	k.hoop(pivot,1.26,1.26,Vector3.BACK,.058,k.END,32)
	for i in 21:
		var a:=i*PI/20
		var d:=Vector3(cos(a),sin(a),0)
		k.beam(pivot+d*(1.17 if i%5==0 else 1.29)+Vector3.BACK*.045,pivot+d*1.43+Vector3.BACK*.046,.033,.043,k.IVORY)
	for angle: float in [0.,.64,PI*.5,2.3]:
		var d:=Vector3(cos(angle),sin(angle),0)
		k.beam(pivot-d*1.27,pivot+d*1.27,.057,.091,k.OAK)
	k.rope(pivot-Vector3(.95,.58,-.09),pivot+Vector3(1.17,.71,.09),.099,k.INDIGO)
	k.rope(pivot+Vector3(.27,1.20,.10),pivot+Vector3(.27,-.76,.10),.018,k.PALE)
	k.solid(0,0,.8,2.65)
	_done(k,"SurveyTerraces","MeridianCircle",108)
	k=_frame(Vector2(71.4,-129.1),.31)
	k.table(Vector3.ZERO,Vector2(2.90,1.34),1.06,k.INDIGO)
	k.panel(Vector3(-.98,1.12,-.45),Vector3(.84,1.12,-.45),Vector3(.84,1.13,.66),Vector3(-.98,1.12,.66),k.IVORY,k.PALE,6,.025)
	for i in 4:
		k.rope(Vector3(i*.28-.31,1.17,-.4),Vector3(i*.28-.03,1.17,.41),.026,k.COPPER)
	k.crate(k.root_at(2.32,.1),Vector3(1.09,.68,.77),3)
	_done(k,"SurveyTerraces","AlmanacDesk",74)

func _sluice(k: Kit,at: Vector3,length: float) -> void:
	for i in 5:
		var x:=at.x+(i-2)*length*.25
		var h:=at.y+1.65-i*.12
		for z:float in [-.46,.46]:
			k.pole(x,at.z+z,h,.096,k.OAK)
		k.beam(Vector3(x,h-.20,at.z-.62),Vector3(x,h-.20,at.z+.62),.12,.14,k.END)
	for i in 4:
		var x:=at.x+(i-2)*length*.25
		var stop:=x+length*.25-.025
		var y:=at.y+1.61-i*.12
		for j in 4:
			var z:=at.z+(j-1.5)*.21
			k.beam(Vector3(x,y,z),Vector3(stop,y-.12,z),.205,.079,k.JADE.darkened(.06*j))
		for side:float in [-.47,.47]:
			k.beam(Vector3(x,y+.12,at.z+side),Vector3(stop,y,at.z+side),.072,.32,k.END)

func _salt() -> void:
	var k:=_frame(Vector2(121.4,86.2),-.74)
	# Gravity feed: a timber headframe raises brine into a sloping stave trough.
	for x:float in [-1.20,1.20]:
		for z:float in [-.86,.86]:
			k.pole(x,z,4.07,.16,k.TAR)
			k.beam(Vector3(x,2.84,z),Vector3(-x,3.97,z),.108,.15,k.END)
		k.beam(Vector3(x,3.96,-1.11),Vector3(x,3.96,1.11),.19,.19,k.OAK)
	for j in 7:
		var x:=(j-3)*.415
		k.beam(Vector3(x,4.06,-1.11),Vector3(x,4.04,1.11),.4,.13,k.END.lerp(k.OAK,.15*(j%3)))
	k.wheel(Vector3(0,2.23,-1.03),1.05,Vector3.FORWARD,k.JADE)
	k.wheel(Vector3(0,2.23,.66),.77,Vector3.BACK,k.OAK)
	for z:float in [-1.,.99]:
		k.beam(Vector3(-1.3,4.76,z),Vector3(1.3,4.76,z),.085,.088,k.JADE)
		for x:float in [-1.23,0.,1.23]:
			k.beam(Vector3(x,4.04,z),Vector3(x,4.83,z),.08,.09,k.JADE)
	for i in 10:
		var y:=.28+i*.36
		k.beam(Vector3(1.46,y,-.50),Vector3(1.46,y,.20),.073,.064,k.END)
	for z:float in [-.51,.21]:
		k.beam(Vector3(1.71,.03,z),Vector3(1.39,3.87,z),.086,.083,k.OAK)
	k.panel(Vector3(-1.25,5.30,-1.2),Vector3(1.25,5.30,-1.2),Vector3(1.25,5.0,.98),Vector3(-1.25,5.0,.98),k.JADE,k.IVORY,8)
	for x:float in [-1.20,1.20]:
		k.beam(Vector3(x,4.06,-1.04),Vector3(x,5.30,-1.16),.094,.10,k.OAK)
		k.beam(Vector3(x,4.06,.94),Vector3(x,5.,.98),.094,.10,k.OAK)
	k.solid(0,0,.94,4.25)
	_done(k,"SaltmakersRow","BrineHeadframe",113)
	k=_frame(Vector2(128.4,87.3),-.067)
	_sluice(k,Vector3.ZERO,8.9)
	_done(k,"SaltmakersRow","GravityFlume",94)
	k=_frame(Vector2(107.9,94.1),.26)
	for i in 5:
		var p:=k.root_at(-1.8+i*.94,-1.6+.24*sin(i))
		k.crate(p,Vector3(.9,.56,.79),i%3)
		k.paint.sweep([p+Vector3.UP*.53,p+Vector3(.04,.69,-.03),p+Vector3(.11,.87,-.06)],
			[Vector2(.37,.30),Vector2(.29,.25),Vector2(.068,.066)],[k.IVORY,k.PALE],7)
	for j in 2:
		k.table(Vector3(j*2.53,0,-3.9),Vector2(2.32,1.24),.81,k.JADE)
		for i in 12:
			var x:=(i-5.5)*.171+j*2.53
			k.beam(Vector3(x,.92,-4.48),Vector3(x+.13,.92,-3.32),.055,.041,k.END)
	_done(k,"SaltmakersRow","SortingSieves",74)


func _hull_point(x: float,t: float,side: float) -> Vector3:
	var bow:=absf(x)/3.67
	var width:=(1.-pow(bow,2.5))*1.27+.068
	return Vector3(x,.71+.68*pow(bow,2.4)+1.26*t,side*width*(.15+.86*pow(t,.60)))

func _shipyard() -> void:
	var k:=_frame(Vector2(198.4,23.0),1.11)
	# A clinker repair under construction. Planking stops at the turn of the bilge,
	# so the ribs, keel and scarf at the stem remain legible from the landing lane.
	k.beam(Vector3(-3.59,1.05,0),Vector3(3.58,1.05,0),.22,.25,k.TAR)
	for j in 17:
		var x:=(j-8)*.442
		var shade:=k.END.lerp(k.OAK,(j%3)*.21)
		for s:float in [-1.,1.]:
			var spine:=PackedVector3Array()
			for t:float in [.0,.19,.47,.73,1.]:
				spine.append(_hull_point(x,t,s))
			k.paint.sweep(spine,[Vector2(.064,.071),Vector2(.069,.077),Vector2(.069,.072),Vector2(.069,.068),Vector2(.065,.061)],[shade],6)
	for s:float in [-1.,1.]:
		for course:float in [.15,.31,.47,.93]:
			for j in 10:
				var x:=-3.59+j*.718
				var b:=x+.712
				var a0:=_hull_point(x,course,s)
				var a1:=_hull_point(b,course,s)
				var b0:=_hull_point(x,course+.072,s)
				var b1:=_hull_point(b,course+.072,s)
				a0.z+=s*.07;a1.z+=s*.07;b0.z+=s*.07;b1.z+=s*.07
				k.quad(a0,a1,b1,b0,k.JADE.lerp(k.OAK,(j%4)*.15) if course>.90 else k.OAK.lerp(k.END,(j%3)*.13),true)
		for j in 3:
			var x:=(j-1)*2.3
			k.beam(k.root_at(x,s*1.31),Vector3(x,.95,-s*.47),.16,.18,k.TAR)
			k.beam(k.root_at(x,s*1.14),Vector3(x,1.67,s*.85),.11,.14,k.END)
	for i in 5:
		var x:=(i-2)*1.17
		k.beam(_hull_point(x,.64,-1),_hull_point(x,.64,1),.227,.10,k.END)
	k.solid(0,0,1.16,1.9)
	_done(k,"EasternRopewalk","ClinkerFrames",105)
	k=_frame(Vector2(189.9,25.6),-.31)
	# Riggers' sheers loom above the tar kettle. Hand tackle crosses the open A.
	for z:float in [-.94,.94]:
		var crown:=Vector3(0,4.70,z)
		for x:float in [-1.38,1.38]:
			k.beam(k.root_at(x,z)-Vector3.UP*.08,crown+Vector3(x*.07,.31,0),.21,.19,k.OAK)
		k.beam(Vector3(-.83,1.87,z),Vector3(.83,1.87,z),.11,.15,k.END)
	k.rope(Vector3(0,4.75,-1.34),Vector3(0,4.75,1.34),.128,k.TAR)
	var top:=Vector3(0,4.42,.21)
	var low:=Vector3(-.19,2.15,.22)
	k.hoop(top,.24,.30,Vector3.BACK,.09,k.END)
	k.hoop(low,.21,.23,Vector3.BACK,.076,k.END)
	for i in 3:
		var span:=Vector3((i-1)*.092,0,.08*(i%2))
		k.rope(top+span,low+span,.023,k.PALE,.056)
	k.rope(low,Vector3(-1.51,1.15,.7),.039,k.PALE)
	k.vessel(k.root_at(-1.64,.39),.65,.98,k.TAR,k.COPPER)
	k.vessel(k.root_at(-2.30,1.75),.43,.70,k.INDIGO,k.TAR)
	k.solid(0,0,.72,3.3)
	_done(k,"EasternRopewalk","RiggersSheers",108)
	k=_frame(Vector2(195.1,35.2),.27)
	for j in 2:
		for i in 4:
			var p:=k.root_at((i-1.5)*1.12,(j-.5)*.99)
			k.crate(p,Vector3(1.02,.62,.85),(i+j)%4)
			if (i+j)%3==0:
				k.crate(p+Vector3(.055,.635,.027),Vector3(.91,.48,.76),2)
	for i in 3:
		var p:=k.root_at(-2.92,1.65+i*.84)
		k.vessel(p,.40,.76,k.OAK,k.TAR)
	_done(k,"EasternRopewalk","FishAuctionCases",78)
	k=_frame(Vector2(187.0,37.8),.13)
	k.rack(Vector3(-2.3,0,0),Vector3(2.4,0,0),2.35,2,k.JADE)
	for j in 3:
		for i in 11:
			var x:=-2.14+i*.40
			var a:=Vector3(x,1.96-j*.54+.11*cos(x*1.53),.075)
			var b:=a+Vector3(.34,-.46,.085)
			k.rope(a,b,.020,k.INDIGO)
			k.rope(a+Vector3(.35,0,0),b-Vector3(.34,0,0),.021,k.PALE)
			if j==0 and i%2==0:
				k.vessel(a-Vector3.UP*.04,.095,.19,k.WINE,k.PALE)
	_done(k,"EasternRopewalk","MendingLoft",69)

func _bell() -> void:
	var k:=_frame(Vector2(55.8,106.2),-.37)
	# The signal keeper hoists five patterned cloths from a yard, beside the bell.
	var top:=k.pole(-1.75,0,4.24,.13,k.IVORY)
	var next:=k.pole(2.75,0,3.76,.11,k.OAK)
	k.rope(top,next,.027,k.PALE,.31)
	for i in 5:
		var f:=(i+.19)/5.
		var end:=(i+.95)/5.
		var a:=top.lerp(next,f)-Vector3.UP*sin(PI*f)*.31
		var b:=top.lerp(next,end)-Vector3.UP*sin(PI*end)*.31
		var c:Color=[k.WINE,k.IVORY,k.INDIGO,k.WINE,k.JADE][i]
		var low:=Vector3(.14,-.67+.10*(i%2),.14)
		if i%2==0:
			k.panel(a,b,b+low,a+low*1.09,c,k.IVORY if i!=1 else k.INDIGO,5,.035)
		else:
			k.pennant(a,b,.79,c)
	for foot: Vector3 in [k.root_at(-2.90,1.27),k.root_at(-3.01,-1.06)]:
		k.rope(top,foot+Vector3.UP*.17,.032,k.PALE,.15)
	k.table(Vector3(1.20,0,1.07),Vector2(1.83,.88),.78,k.INDIGO)
	k.crate(k.root_at(2.86,.96),Vector3(.87,.64,.78),3)
	_done(k,"BellCapeDowns","SignalFlagGround",104)
	k=_frame(Vector2(66.6,121.6),.19)
	for j in 3:
		k.vessel(k.root_at((j-1)*.98,-1.0),.43,.68,k.TAR,k.COPPER)
	k.rack(Vector3(-2.61,0,-1.9),Vector3(1.59,0,-1.9),.97,2,k.JADE)
	_done(k,"BellCapeDowns","LightkeepersStore",72)

func _pot(k: Kit,at: Vector3,yaw: float,size: float) -> void:
	# Willow creel with an open vaulted mouth, hoop ribs and longitudinal runners.
	var b:=Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size)
	for j in 6:
		var x:=(j-2.5)*.21
		var spine:=PackedVector3Array()
		for i in 7:
			var a:=i*PI/6
			spine.append(at+b*Vector3(x,.07+.66*sin(a),cos(a)*.43))
		k.paint.sweep(spine,[Vector2.ONE*.027,Vector2.ONE*.029,Vector2.ONE*.032,Vector2.ONE*.032,
			Vector2.ONE*.032,Vector2.ONE*.029,Vector2.ONE*.027],[k.END],5,Vector3.RIGHT)
	for i in 9:
		var a:=i*PI/8
		var point:=Vector3(0,.08+.68*sin(a),cos(a)*.45)
		k.rope(at+b*(point-Vector3.RIGHT*.60),at+b*(point+Vector3.RIGHT*.60),.022*size,k.OAK)
	for z:float in [-.43,.43]:
		k.beam(at+b*Vector3(-.66,.07,z),at+b*Vector3(.66,.07,z),.079*size,.083*size,k.TAR)

func _strand() -> void:
	var k:=_frame(Vector2(-66.5,-4.8),.22)
	# Seaweed is hung to dry on stepped spars. Broad, folded kelp blades keep
	# their russet outline against the water, with different hanging lengths.
	for j in 2:
		var z:=(j-.5)*1.38
		k.rack(Vector3(-2.85,0,z),Vector3(2.45,0,z),2.32-j*.38,2,k.OAK)
		for i in 11:
			var x:=-2.51+i*.465
			var y:=2.25-j*.38
			var a:=Vector3(x,y,z+.064)
			var b:=a+Vector3(.046,-.28,.045)
			var tip:=b+Vector3(.12*cos(i),-.63-.33*sin(i*1.15),.15*sin(i))
			var c:=b.lerp(tip,.50)+Vector3(.06,-.01,.07)
			var col:Color=[Color("#836244"),Color("#9a6744"),Color("#797343"),Color("#946449")][i%4]
			k.quad(a-Vector3.RIGHT*.04,a+Vector3.RIGHT*.066,b+Vector3.RIGHT*.12,b-Vector3.RIGHT*.14,col,true)
			k.quad(b-Vector3.RIGHT*.14,b+Vector3.RIGHT*.12,c+Vector3.RIGHT*.16,c-Vector3.RIGHT*.13,col.lightened(.08),true)
			k.quad(c-Vector3.RIGHT*.13,c+Vector3.RIGHT*.16,tip+Vector3.RIGHT*.019,tip-Vector3.RIGHT*.025,col.darkened(.11),true)
	k.solid(0,0,.84,2.03)
	_done(k,"WestTideLine","KelpScaldingYard",86)
	k=_frame(Vector2(-71.1,-2.65),-.31)
	for i in 5:
		var p:=k.root_at((i%3-1)*1.40,(i/3)*1.14)
		_pot(k,p,.32*cos(i),1.08-.076*(i%3))
	k.crate(k.root_at(-2.20,-.82),Vector3(1.11,.63,.82),2)
	_done(k,"WestTideLine","WillowCreels",72)
	k=_frame(Vector2(-75.0,4.6),.30)
	# A low V-shaped fish weir stands in the shallows beyond the salvage trail.
	# Spars follow the sea floor. The crown remains visible on the flood tide.
	var apex:=Vector2(.4,.21)
	var waterline:=.48-k.placement.origin.y
	for wing: Vector2 in [Vector2(2.8,5.3),Vector2(-4.2,4.25)]:
		for j in 11:
			var f:=float(j)/10
			var at:=apex.lerp(wing,f)
			var bottom:=k.root_at(at.x,at.y)
			var high:=Vector3(at.x,waterline+.71+.17*sin(j*.64),at.y)
			k.rope(bottom-Vector3.UP*.12,high,.064 if j%3==0 else .034,k.END if j%3 else k.TAR)
			if j%3==0:
				k.rope(high-Vector3.UP*.21,high+Vector3.UP*.04,.071,k.IVORY)
			if j==10: continue
			var toward:=apex.lerp(wing,f+.098)
			for row in 3:
				var h:=waterline-.10+row*.22
				var a:=Vector3(at.x,h,at.y)
				var b:=Vector3(toward.x,h+.06*cos(j),toward.y)
				k.rope(a,b,.025,k.OAK,.037)
	var mast:=k.pole(apex.x,apex.y,waterline+1.86,.088,k.OAK)
	k.pennant(mast,mast+Vector3(.67,-.08,-.13),.54,k.WINE)
	_done(k,"WestTideLine","IntertidalFishWeir",82)

func _waystation(k: Kit, canvas: Color) -> void:
	var a:=k.pole(-1.50,-.99,2.51,.127,k.OAK)
	var b:=k.pole(1.50,-.99,2.54,.127,k.OAK)
	var c:=k.pole(1.50,1.00,2.06,.102,k.OAK)
	var d:=k.pole(-1.50,1.00,2.07,.102,k.OAK)
	k.panel(a,b,c,d,canvas,k.IVORY,9)
	k.table(Vector3(-.12,0,-.48),Vector2(2.40,.69),.66,k.OAK)
	k.rack(Vector3(-1.47,0,-.90),Vector3(1.49,0,-.90),1.60,3,k.INDIGO)
	k.beam(Vector3(-1.48,1.36,.96),Vector3(-.65,2.14,.96),.092,.105,k.END)
	k.crate(k.root_at(1.98,-.55),Vector3(.84,.59,.76),0)
	k.solid(0,-.38,.64,1.35)

func _bridleway() -> void:
	var k:=_frame(Vector2(60.7,77.8),-.46)
	_waystation(k,k.INDIGO)
	for i in 4:
		var x:=-.94+i*.59
		k.beam(Vector3(x,.74,-.49),Vector3(x+.044,1.11,-.49),.30,.32,k.PALE.lerp(k.JADE,.11*i))
	k.pole(2.12,1.03,2.92,.092,k.OAK)
	k.pennant(Vector3(2.12,2.84,1.03),Vector3(2.88,2.79,1.03),.48,k.WINE)
	_done(k,"OuterBridleways","CouriersHalt",98)
	# Distinct work at each bend links occupations across the home island.
	k=_frame(Vector2(88,-54),.50)
	_hurdle(k,-2.15,-.96,4.05,1.05)
	for i in 4:
		var p:=k.root_at(-1.40+i*.93,.13*cos(i))
		k.crate(p,Vector3(.84,.48,.72),1)
		for j in 4:
			k.vessel(p+Vector3((j%2-.5)*.31,.49,(j/2-.5)*.29),.15,.18,
				Color("#AA775C") if j%3==0 else Color("#9A9A66"),k.END)
	_done(k,"OuterBridleways","OrchardPicking",67)
	k=_frame(Vector2(104,-91),.19)
	k.rack(Vector3(-1.91,0,.66),Vector3(1.84,0,.66),1.15,2,k.END)
	for i in 3:
		k.wheel(Vector3(-1.23+i*1.23,.64,-.09+.20*cos(i)),.63,Vector3(.16,0,.99).normalized(),k.INDIGO)
	k.table(Vector3(2.12,0,-.05),Vector2(1.52,.83),.77,k.OAK)
	_done(k,"OuterBridleways","WheelwrightsLayby",74)
	k=_frame(Vector2(159.1,61.3),-.41)
	k.rack(Vector3(-2.05,0,.97),Vector3(1.96,0,.97),1.27,2,k.OAK)
	for x:float in [-1.19,1.16]:
		for z:float in [-.36,.36]:
			k.beam(k.root_at(x,z)-Vector3.UP*.09,Vector3(x,.38,z),.17,.15,k.TAR)
		k.beam(Vector3(x,.28,-.59),Vector3(x,.28,.59),.18,.12,k.END)
	for z:float in [-.54,.54]:
		k.beam(Vector3(-1.56,.49,z),Vector3(1.55,.49,z),.13,.50,k.JADE)
	for x:float in [-1.54,1.54]:
		k.beam(Vector3(x,.49,-.58),Vector3(x,.49,.58),.13,.48,k.END)
	k.quad(Vector3(-1.45,.55,-.46),Vector3(1.45,.55,-.46),Vector3(1.45,.55,.46),
		Vector3(-1.45,.55,.46),Color("#659C95"),true)
	k.vessel(k.root_at(2.08,-.27),.35,.64,k.END,k.TAR)
	_done(k,"OuterBridleways","CartersWaterTrough",70)
	k=_frame(Vector2(80,47),.22)
	var arm:=k.pole(-1.56,.41,2.46,.13,k.INDIGO)
	k.beam(arm-Vector3(.08,.24,0),arm+Vector3(.99,-.24,0),.12,.15,k.END)
	k.hoop(arm+Vector3(.74,-.53,0),.23,.23,Vector3.BACK,.055,k.COPPER)
	k.table(Vector3(0,0,0),Vector2(2.19,.76),.62,k.END)
	k.crate(k.root_at(1.83,.20),Vector3(.77,.56,.69),2)
	_done(k,"OuterBridleways","RoadWardensStop",74)
	k=_frame(Vector2(-29,-66),-.22)
	k.rack(Vector3(-2.11,0,.87),Vector3(2.03,0,.87),1.36,2,k.OAK)
	for row in 3:
		for i in range(5-row):
			var x:=(i-(4-row)*.5)*.69
			var p:=k.root_at(x,0)+Vector3.UP*(.18+row*.28)
			k.beam(p+Vector3(0,0,-.39),p+Vector3(.03*sin(i),.025,.45),.62,.24,
				Color("#696454").lerp(k.OAK,.12*((i+row)%3)))
	_done(k,"OuterBridleways","CrofterPeatStack",67)
