extends SceneTree
## Godot 4.x GL Compatibility thumbnail capture. Pass an output directory and GLB res:// paths.
var output: String
var camera: Camera3D
var stage: Node3D

func _initialize() -> void:
	call_deferred("_render_all")

func _render_all() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Pass an absolute output directory followed by GLB paths")
		quit(2)
		return
	output = args[0]
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(400, 340)
	root.msaa_3d = Viewport.MSAA_2X
	stage = Node3D.new()
	root.add_child(stage)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#c8d4d0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#e6e8df")
	env.ambient_light_energy = 0.85
	stage.add_child(world)
	var key := DirectionalLight3D.new()
	stage.add_child(key)
	key.rotation_degrees = Vector3(-48, -31, 0)
	key.light_color = Color("#fff2d6")
	key.light_energy = 0.93
	camera = Camera3D.new()
	stage.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.001
	camera.far = 10000
	camera.make_current()
	for i in range(1, args.size()):
		var path := args[i]
		var packed := load(path) as PackedScene
		if packed == null:
			printerr("Missing " + path)
			quit(1)
			return
		var model := packed.instantiate() as Node3D
		stage.add_child(model)
		var all_meshes := model.find_children("*", "MeshInstance3D", true, false)
		if model is MeshInstance3D:
			all_meshes.append(model)
		var bounds := AABB()
		var has_bounds := false
		for m: MeshInstance3D in all_meshes:
			if m.mesh:
				var box := m.global_transform * m.get_aabb()
				bounds = bounds.merge(box) if has_bounds else box
				has_bounds = true
		var focus := bounds.get_center()
		var facing := -1.0 if "/cast/" in path else 1.0
		var look := Vector3(0.64, 0.46, facing).normalized()
		camera.position = focus + look * (bounds.size.length() * 2.0 + 2.0)
		camera.look_at(focus)
		var half_size := 0.0
		var aspect := float(root.size.x) / root.size.y
		for j in 8:
			var relative := bounds.get_endpoint(j) - focus
			half_size = maxf(half_size, absf(relative.dot(camera.basis.x)) / aspect)
			half_size = maxf(half_size, absf(relative.dot(camera.basis.y)))
		camera.size = maxf(half_size * 2.16, 0.01)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null or image.save_png(output.path_join(path.get_file().get_basename() + ".png")) != OK:
			printerr("Could not capture " + path)
			quit(1)
			return
		model.free()
	quit()
