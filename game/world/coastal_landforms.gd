extends RefCounted
## Surveyed landforms sculpt the terrain mesh itself. Each row gives a ridge centre,
## its half-length and half-width, crest height and bearing in the XZ plane.
enum Profile { HEADLAND, CIRQUE, REEF, BASALT, MESA, MORAINE, WOODLAND }
const FORMS := {
	Profile.HEADLAND: [
		[-54,43,18,8,3.2,-23], [-47,54,21,10,4.1,15], [-14,52,14,7,2.8,-27],
		[19,42,18,8,3.8,-22], [52,42,16,7,3.4,35], [-13,-48,26,11,4.4,35],
		[14,-84,33,11,5.1,-24], [44,-96,24,9,4.6,25], [104,-68,31,11,5.5,18],
		[130,-32,23,10,3.4,-30], [205,54,26,9,4.8,-52], [83,79,26,9,3.5,-38],
		[79,119,29,10,4.8,-26], [-63,-80,32,13,6.7,-61], [236,-75,41,18,8.7,31]],
	Profile.CIRQUE: [
		[-179,-263,23,10,7.2,42], [-209,-237,30,12,10.5,22], [-240,-282,26,11,13.2,58],
		[-209,-307,29,10,8.5,55], [-152,-294,38,15,19,-38], [-285,-267,42,16,20,24],
		[-85,-212,37,13,9.5,24], [-193,-179,34,14,10,58]],
	Profile.REEF: [
		[-222,-43,25,9,4.8,21], [-252,-48,24,10,7.5,-14], [-288,-28,20,7,5.0,44],
		[-304,14,33,11,5.8,3], [-322,5,20,7,4.1,-15], [-192,28,30,12,5.3,34],
		[-274,55,45,13,9.0,2], [-351,-10,41,14,10.2,22]],
	Profile.BASALT: [
		[-162,266,22,10,7.8,-41], [-185,274,18,7,6.9,52], [-218,265,19,10,10,83],
		[-234,239,36,13,12.5,-28], [-183,311,27,11,13.4,-55], [-260,276,36,12,17.0,32],
		[-121,297,40,12,14.2,-14], [-211,190,30,10,10.3,70]],
	Profile.MESA: [
		[300,267,19,8,5.2,49], [322,246,23,10,8.5,33], [341,283,16,7,6.8,56],
		[360,270,23,10,10.5,22], [308,298,34,11,14,-22], [379,309,29,11,17,-14],
		[268,273,34,12,9.7,42], [386,233,36,17,11.5,8]],
	Profile.MORAINE: [
		[352,32,19,7,3.2,-20], [382,76,25,8,6.0,-22], [410,89,22,10,5.5,8],
		[470,88,33,11,9.7,16], [377,-28,26,10,7.6,-43], [520,-46,37,13,13.2,31],
		[363,-84,27,11,7.2,-62], [314,90,34,12,7.3,4]],
	Profile.WOODLAND: [
		[251,-234,26,9,5.0,55], [299,-222,20,8,5.8,-39], [303,-268,24,10,7.2,32],
		[333,-255,25,10,9.6,4], [317,-292,26,9,6.8,-53], [247,-282,35,12,12.3,36],
		[214,-247,25,11,7.6,28], [355,-221,32,13,11.0,47]],
}
const CELL := 32.0
var cells := {}

func _init() -> void:
	for profile: int in FORMS:
		for row: Array in FORMS[profile]:
			var center := Vector2(row[0],row[1])
			var axes := Vector2(row[2],row[3])
			var along := Vector2.from_angle(deg_to_rad(row[5]))
			var across := along.orthogonal()
			var bound := (along.abs()*axes.x+across.abs()*axes.y)*1.25
			var low := Vector2i(((center-bound)/CELL).floor())
			var high := Vector2i(((center+bound)/CELL).floor())
			var form := [center,along/axes.x,across/axes.y,float(row[4]),profile]
			for z in range(low.y,high.y+1):
				for x in range(low.x,high.x+1):
					var cell := Vector2i(x,z)
					if not cells.has(cell): cells[cell]=[]
					cells[cell].append(form)

## X = rise, Y = exposure of the bedrock. Breaks in strike connect consecutive benches.
func surface(p: Vector2) -> Vector2:
	var result := Vector2.ZERO
	for form: Array in cells.get(Vector2i((p/CELL).floor()),[]):
		var q: Vector2 = p-form[0]
		var u := q.dot(form[1])
		var v := q.dot(form[2])
		if absf(u)>1.2 or absf(v)>1.2: continue
		v += .15*sin(u*4.2)+.09*u
		var r := maxf(absf(u)*.94+.17*absf(v),absf(v)*.88+.28*absf(u))
		var g := 1.0-r
		if g<=0: continue
		var height: float
		var exposed := smoothstep(.015,.29,g)
		match int(form[4]):
			Profile.CIRQUE:
				height = pow(g,.86)*(.73+.27*smoothstep(-.4,.38,v))
			Profile.BASALT:
				height = .32*smoothstep(0,.20,g)+.39*smoothstep(.24,.34,g)+.29*smoothstep(.51,.66,g)
			Profile.MESA:
				height = .34*smoothstep(0,.36,g)+.52*smoothstep(.27,.39,g)+.14*smoothstep(.62,.72,g)
			Profile.REEF:
				height = (.48*smoothstep(0,.31,g)+.52*smoothstep(.32,.48,g))*(.93-.16*v)
			Profile.WOODLAND:
				height = smoothstep(0,.78,g)*(.85+.15*cos(u*4))
				exposed *= .66
			_:
				height = .52*smoothstep(0,.58,g)+.48*smoothstep(.30,.61,g)
				exposed *= .82
		result.x=maxf(result.x,height*float(form[3]))
		result.y=maxf(result.y,exposed)
	return result
