extends RefCounted
## Plan in world metres. The guild stands above the old market. Two terraced
## streets climb from a working quay to a pilot's belvedere above the roofs.
const QUAY := [Vector2(-57.9,27.8),Vector2(-63,29.2),Vector2(-73,29.8),Vector2(-80,30.8),Vector2(-86.6,34.9),Vector2(-92,37.4)]
const RISE := [Vector2(-92,37.4),Vector2(-89.9,43),Vector2(-84,46),Vector2(-81,48.1),Vector2(-70,47),Vector2(-62,45.8),Vector2(-56,45.3),Vector2(-52,41.7),Vector2(-49.1,37.6)]
const CREST := [Vector2(-84,46),Vector2(-85.5,52.5),Vector2(-79,57),Vector2(-72,57.9),Vector2(-63,57.3),Vector2(-55.6,55.5),Vector2(-49.6,51.8),Vector2(-47.8,46.2),Vector2(-46,38.45)]
const STAIRS := [Vector2(-70.4,29.65),Vector2(-72.9,34.9),Vector2(-70.9,39.6),Vector2(-67.9,42),Vector2(-67.9,46.7)]
const CHIMES := [Vector2(-67.9,46.7),Vector2(-68.1,51.0),Vector2(-66.7,54.8),Vector2(-65.8,57.5)]
const GUILD := [Vector2(-36.8,19.15),Vector2(-35.8,15.7),Vector2(-32.0,13.1),Vector2(-28.5,11.0),Vector2(-22.2,12.5),Vector2(-17.9,16.7),Vector2(-18.4,24.5)]
const FOUNTAIN := [Vector2(-36.8,19.15),Vector2(-39.1,16.7),Vector2(-38.6,12.1),Vector2(-36,9.7),Vector2(-32.7,8.5),Vector2(-28.5,11)]
const LANES := [QUAY,RISE,CREST,STAIRS,CHIMES,GUILD,FOUNTAIN]
const WIDTHS := [3.5,2.68,2.32,2.12,1.72,2.95,2.16]
const PILINGS := [[Vector2(-80.1,31.1),Vector2(-80.1,19.0),1.49],[Vector2(-80.1,19.0),Vector2(-65.4,19.0),1.19],[Vector2(-67.0,19.0),Vector2(-67.0,29.55),1.16],[Vector2(-80.1,21.8),Vector2(-89.6,21.8),1.08]]
const DECK := 1.64
const BALCONY := [Vector2(-69.9,57.7),Vector2(-69.9,53.0)]
# Façades face local +Z in Godot. Distances and orientation belong to these plots.
const PLOTS := [
	["net",-60.9,33.6,167,.93],["loft",-67.1,34.6,184,.91],["slip",-78.7,35.9,177,.94],
	["loft",-87.6,39.5,148,.82],["net",-94.2,43.3,149,.86],
	["row",-58.4,40.1,8,.84],["kitchen",-63.9,41.1,7,.87],["kitchen",-76.1,41.1,-13,.94],
	["row",-84.5,40.9,3,.80],["row",-60.8,50.9,181,.91],["kitchen",-55.0,49.2,162,.79],
	["row",-75.3,52.1,183,.92],["kitchen",-79.7,51.65,176,.82],
	["kitchen",-49.9,56.2,-118,.88],["row",-59.3,61.7,-161,.91],
	["row",-71.8,62.3,177,.88],["pilot",-80.7,62.5,166,1.0],
	["hall",-26.45,4.7,10,1.0],["kitchen",-17.3,10.7,-53,.77],["loft",-12.8,18.1,-57,.86],
	["net",-33.6,5.4,-14,.68]
]
const BUILDING_SIZES := {"net":Vector2(4.55,3.95),"loft":Vector2(4.75,3.55),"slip":Vector2(6.64,4.62),"row":Vector2(6.30,3.66),"kitchen":Vector2(4.28,3.53),"pilot":Vector2(4.2,4.35),"hall":Vector2(9.4,5.5)}
const QUARTERS := {"渔栈码头":Vector2(-77.5,28),"风铃坡":Vector2(-70,51),"海员公所":Vector2(-26.45,4.7)}

static func in_dock(p: Vector2) -> bool:
	if not Rect2(-91,17.7,28,15.5).has_point(p): return false
	for reach: Array in PILINGS:
		var axis: Vector2=reach[1]-reach[0]
		var t: float=(p-reach[0]).dot(axis)/axis.length_squared()
		if t>=0 and t<=1 and p.distance_squared_to(reach[0]+axis*t)<=float(reach[2])*float(reach[2]): return true
	return false

static func harbor_height(p: Vector2,original: float) -> float:
	if p.x> -8 or p.x< -101 or p.y< -2 or p.y>90: return original
	if p.y>=25.0 and p.x< -43:
		var ends:=smoothstep(-100,-90,p.x)*(1.0-smoothstep(-53,-44,p.x))
		var bank:=smoothstep(25.8,29.7,p.y)*(1.0-smoothstep(63.9,90.0,p.y))
		if p.y>53.0:
			var geo:=preload("expedition_geography.gd")
			var trail_distance:float=geo.path_distance(p,geo.ROUTES.volcano)
			bank*=lerpf(1.0,smoothstep(3.8,18.0,trail_distance),smoothstep(53,63,p.y))
		var course:=1.55+2.50*smoothstep(35.3,44.5,p.y)+4.85*smoothstep(48.7,58.8,p.y)
		return lerpf(original,course,ends*bank)
	var parish:=smoothstep(-43,-34,p.x)*(1.0-smoothstep(-19,-8,p.x))
	parish*=smoothstep(-2,3.2,p.y)*(1.0-smoothstep(14.0,21.7,p.y))
	return lerpf(original,2.9+.24*sin(.20*p.x),parish)
