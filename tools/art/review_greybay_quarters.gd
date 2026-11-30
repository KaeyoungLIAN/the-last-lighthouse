extends SceneTree
## Fixed cameras and solar clock shared by the previous and current playable builds.
const Game := preload("res://main.gd")
# XZ, height above ground, XZ target, target height, field of view and game minutes.
const SHOTS := {
	"bay": [Vector2(-75,1.7),4.0,Vector2(-68,43),3.7,53,570],
	"crest": [Vector2(-69.8,54.2),1.85,Vector2(-74.5,22),1.6,60,515],
	"wharf": [Vector2(-68.1,29.6),1.85,Vector2(-87,35.9),2.2,62,570],
	"slip": [Vector2(-80.1,20),2.15,Vector2(-74.4,39),3.2,60,365],
	"lane": [Vector2(-59.5,45.6),1.80,Vector2(-76.5,46.8),1.28,64,580],
	"guild": [Vector2(-34.7,15.25),1.80,Vector2(-26.5,5.5),3.13,64,530],
	"village": [Vector2(-96,8),10.2,Vector2(-54,37),3.8,54,570],
	"night": [Vector2(-72.5,2.15),3.6,Vector2(-66.1,42),3.9,52,811],
	"lake": [Vector2(382.7,49),2.6,Vector2(434,20),1.6,58,530],
}
func _initialize() -> void:
	shoot.call_deferred()

func shoot() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	var game:=Game.new()
	game.journal.path=OS.get_temp_dir().path_join("greybay-district-survey-%d.cfg"%OS.get_process_id())
	root.add_child(game)
	game._show("play")
	# The normal play screen swaps to the keeper's camera when the window loses focus.
	game.screen="art_review"
	game.set_process(false)
	game.hero.process_mode=Node.PROCESS_MODE_DISABLED
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	game.hud.hide()
	game.marks.hide()
	game.hero.hide()
	var camera:=Camera3D.new()
	game.world.add_child(camera)
	camera.make_current()
	var reference:Dictionary={}
	var views:Dictionary={}
	var stats:Dictionary={}
	var filter:Array[String]=[]
	var measure:=args.has("perf")
	for arg:String in args.slice(1):
		if arg.begins_with("match="):
			reference=JSON.parse_string(FileAccess.get_file_as_string(arg.trim_prefix("match=")))
		elif arg!="perf": filter.append(arg)
	var viewport:=root.get_viewport_rid()
	if measure:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		RenderingServer.viewport_set_measure_render_time(viewport,true)
	for name_:String in SHOTS:
		if not filter.is_empty() and not filter.has(name_): continue
		var row:Array=SHOTS[name_]
		camera.position=game.world._point(row[0].x,row[0].y)+Vector3.UP*float(row[1])
		var aim:Vector3=game.world._point(row[2].x,row[2].y)+Vector3.UP*float(row[3])
		if reference.has(name_):
			camera.position.y=reference[name_][0]
			aim.y=reference[name_][1]
		views[name_]=[camera.position.y,aim.y]
		camera.look_at(aim)
		camera.fov=row[4]
		game.time_elapsed=row[5]
		game._conditions()
		for i in 4: await process_frame
		if measure:
			for i in 96:
				await RenderingServer.frame_post_draw
				RenderingServer.force_sync()
			var samples:=PackedFloat32Array()
			for i in 75:
				await RenderingServer.frame_post_draw
				RenderingServer.force_sync()
				samples.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
			samples.sort()
			stats[name_]={"median_ms":samples[37],"p95_ms":samples[71],"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)}
		await RenderingServer.frame_post_draw
		if root.get_camera_3d()!=camera:
			printerr("Lost survey camera at ",name_)
			quit(1)
			return
		var im:=root.get_texture().get_image()
		if im==null or im.save_png(args[0].path_join(name_+".png"))!=OK:
			quit(1)
			return
	var metadata:=FileAccess.open(args[0].path_join("cameras.json"),FileAccess.WRITE)
	metadata.store_string(JSON.stringify(views,"  "))
	if measure:
		var data:=FileAccess.open(args[0].path_join("render.json"),FileAccess.WRITE)
		data.store_string(JSON.stringify({"gpu":RenderingServer.get_video_adapter_name(),"resolution":[root.size.x,root.size.y],"views":stats},"  "))
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	quit()
