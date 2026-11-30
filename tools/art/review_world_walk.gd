extends SceneTree
## Photograph the playable ground from fixed survey stations. Run with -- <output directory>.
const Game = preload("res://main.gd")
# Camera location, eye height, sightline target and target height above the ground.
const STATIONS := {
	"harbor": [Vector2(-24,44),3.8,Vector2(-37,31),1.3],
	"quay": [Vector2(-37,36.3),1.8,Vector2(-38,28.5),.85],
	"market": [Vector2(-28.35,29.25),2.07,Vector2(-41.1,30.9),1.45],
	"cape": [Vector2(32.8,28.3),2.9,Vector2(42.7,32.0),1.5],
	"moor": [Vector2(-17,-82),2.85,Vector2(-8,-96),1.1],
	"mill": [Vector2(138,-60),3.4,Vector2(153,-55),1.2],
	"salt": [Vector2(107,82),3.3,Vector2(119.5,93),.7],
	"wharf": [Vector2(188.5,32.8),3.0,Vector2(203,27),1.0],
	"snow": [Vector2(-189,-249),2.9,Vector2(-213,-271),1.1],
	"tide": [Vector2(-266,-23),2.9,Vector2(-282,-3),.7],
	"volcano": [Vector2(-173,252.7),2.9,Vector2(-199,275),1.1],
	"desert": [Vector2(298,248),2.9,Vector2(319,263),1.0],
	"lake": [Vector2(369,52),2.9,Vector2(391,48),.9],
	"forest": [Vector2(270,-227),2.9,Vector2(290,-249),1.1],
	"snow_ground": [Vector2(-110.67,-247.84),1.72,Vector2(-117.58,-256.95),.80],
	"tide_ground": [Vector2(-210.13,12.81),1.72,Vector2(-221.00,9.28),.80],
	"volcano_ground": [Vector2(-166.70,202.82),1.72,Vector2(-176.23,209.13),.80],
	"desert_ground": [Vector2(294.84,205.85),1.72,Vector2(302.27,214.54),.80],
	"lake_ground": [Vector2(383.63,49.98),1.72,Vector2(388.70,37.66),.80],
	"forest_ground": [Vector2(208.17,-224.07),1.72,Vector2(217.97,-229.95),.80],
}

func _initialize() -> void:
	photograph.call_deferred()

func photograph() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 1 or DirAccess.make_dir_recursive_absolute(args[0]) != OK:
		quit(2)
		return
	var game := Game.new()
	game.journal.path = OS.get_temp_dir().path_join("coast-walk-%d.cfg" % OS.get_process_id())
	root.add_child(game)
	game.set_process(false)
	game.hud.hide()
	game.marks.hide()
	game.time_elapsed = 360.0
	game._conditions()
	var camera := Camera3D.new()
	game.world.add_child(camera)
	camera.fov = 55.0
	camera.make_current()
	for station: String in STATIONS:
		if args.size() > 1 and not args.has(station): continue
		var row: Array = STATIONS[station]
		camera.position = game.world._point(row[0].x,row[0].y) + Vector3.UP*float(row[1])
		var aim: Vector3 = game.world._point(row[2].x,row[2].y) + Vector3.UP*float(row[3])
		if station.ends_with("_ground"):
			camera.fov = 64.0
			game.time_elapsed = 520.0
			game._conditions()
			if not game.world.is_walkable(row[0].x,row[0].y):
				push_error("Survey station %s requires walkable footing" % station)
				quit(1)
				return
			aim.y = clampf(aim.y,camera.position.y-1.9,camera.position.y+.65)
		camera.look_at(aim)
		for i in 3: await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0].path_join(station+".png")) != OK:
			quit(1)
			return
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	quit()
