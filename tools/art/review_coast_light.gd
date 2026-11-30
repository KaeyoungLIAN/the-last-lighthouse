extends SceneTree
## Five exposures of the same playable harbour from the normal day / tide clock.
const Game = preload("res://main.gd")

func _initialize() -> void:
	call_deferred("review")

func review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		printerr("Pass an output directory after --")
		quit(2)
		return
	var output := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	var game := Game.new()
	game.journal.path = OS.get_temp_dir().path_join("greybay-light-review-%d.cfg" % OS.get_process_id())
	root.add_child(game)
	game.set_process(false)
	game.hud.hide()
	var camera := Camera3D.new()
	game.world.add_child(camera)
	camera.position = Vector3(-22,9.2,48.2)
	camera.look_at(Vector3(-38,5,30.6))
	camera.fov = 56.0
	camera.make_current()
	for study: Array in [["Dawn",1375.0],["Day",375.0],["Sunset",786.0],["Blue",816.0],["Night",1080.0]]:
		game.time_elapsed = study[1]
		game._conditions()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.save_png(output.path_join(study[0]+".png")) != OK:
			printerr("Could not photograph ", study[0])
			quit(1)
			return
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	quit()
