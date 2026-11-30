extends SceneTree
## Fixed walking-height views of the home island's outer routes.
## Run with a graphical renderer and pass an output directory after --.
const World := preload("res://world/world.gd")
const VIEWS := [
	["Windward",Vector2(131,-63),Vector2(156,-64),2.35],
	["Highmoor",Vector2(-23,-92),Vector2(-10,-107),2.40],
	["Salt",Vector2(108,86),Vector2(122,95),2.45],
	["Port",Vector2(181,31),Vector2(209,22),2.60],
	["Cape",Vector2(53,98),Vector2(66,118),2.20],
	["Observatory",Vector2(54,-115),Vector2(77,-122),2.50],
	["Causeway",Vector2(52,67),Vector2(62,81),2.20],
	["West",Vector2(-56,-3),Vector2(-74,2),2.22],
]
const LINKS := [
	["Picking",Vector2(87,-48),Vector2(88,-54),1.85],
	["Wheels",Vector2(106,-94),Vector2(104,-91),1.85],
	["Trough",Vector2(152,61),Vector2(159.1,61.3),1.85],
	["Warden",Vector2(79,42),Vector2(80,47),1.85],
	["Peat",Vector2(-25,-66),Vector2(-29,-66),1.85],
]

func _initialize() -> void:
	call_deferred("_review")

func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()<1 or args.size()>2 or (args.size()==2 and args[1]!="links"):
		printerr("Pass an output directory and optionally the word links after --")
		quit(2)
		return
	var destination := ProjectSettings.globalize_path(args[0])
	if DirAccess.make_dir_recursive_absolute(destination)!=OK:
		printerr("Could not make ",destination)
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1000,580)
	var world := World.new()
	root.add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.fov = 61
	camera.make_current()
	world.set_conditions(.82,.12,false,.31)
	var selections:=LINKS if args.size()==2 else VIEWS
	for study: Array in selections:
		var origin: Vector2 = study[1]
		var target: Vector2 = study[2]
		camera.position = world._point(origin.x,origin.y)+Vector3.UP*float(study[3])
		camera.look_at(world._point(target.x,target.y)+Vector3.UP*(.86 if args.size()==2 else 1.8))
		for frame in 4:
			await process_frame
			await RenderingServer.frame_post_draw
		print("COAST_VIEW ",study[0]," | draws ",
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" | primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		var image := root.get_texture().get_image()
		if image==null or image.save_png(destination.path_join(str(study[0])+".png"))!=OK:
			printerr("Could not capture ",study[0])
			quit(1)
			return
	quit()
