extends SceneTree
## A 0.375 m distance survey keeps narrow trails visible between terrain vertices.
## Run with godot --headless --path game --script ../art_source/bake_road_survey.gd.
const Geo := preload("res://world/expedition_geography.gd")
const Land := preload("res://world/world.gd")
const ORIGIN := Vector2(-500,-526)
const SIZE := Vector2i(3072,2816)
const STEP := .375
const REACH := 6.0

func _initialize() -> void:
	var pixels := PackedByteArray()
	pixels.resize(SIZE.x*SIZE.y)
	pixels.fill(255)
	var tracks := Land.ROADS + Land.Village.LANES + Geo.ROUTES.values() + Geo.OUTER_ROUTES.values()
	tracks += [Geo.LAKE_SHORE_ROAD, Geo.FOREST_BRANCH, Geo.MOSS_PATH, Geo.TIDAL_SPIT, Land.TIDAL_TRACK]
	for track: Array in tracks:
		for i in range(1,track.size()):
			paint(pixels,track[i-1],track[i])
	var survey := Image.create_from_data(SIZE.x,SIZE.y,false,Image.FORMAT_L8,pixels)
	var args := OS.get_cmdline_user_args()
	var path := args[0] if args.size() else "res://art/terrain/road_survey.png"
	quit(survey.save_png(path))

func paint(pixels: PackedByteArray,a: Vector2,b: Vector2) -> void:
	var first := Vector2i(((a.min(b)-Vector2.ONE*REACH-ORIGIN)/STEP).floor()).max(Vector2i.ZERO)
	var last := Vector2i(((a.max(b)+Vector2.ONE*REACH-ORIGIN)/STEP).ceil()).min(SIZE-Vector2i.ONE)
	for z in range(first.y,last.y+1):
		for x in range(first.x,last.x+1):
			var p := ORIGIN+(Vector2(x,z)+Vector2(.5,.5))*STEP
			var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
			var k := z*SIZE.x+x
			pixels[k]=mini(pixels[k],roundi(255.0*minf(d/REACH,1.0)))
