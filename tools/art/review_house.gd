extends SceneTree
## Capture the imported hero at street, joinery and rear-review distances.
const STAGE = preload("res://scenes/environment/SCN_CoastalHouse_Review.tscn")
var destination: String

func _initialize() -> void:
	call_deferred("review")

func review() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1:
		printerr("Pass an output directory after --")
		quit(2)
		return
	destination = ProjectSettings.globalize_path(arguments[0])
	if DirAccess.make_dir_recursive_absolute(destination) != OK:
		quit(2)
		return
	root.msaa_3d = Viewport.MSAA_4X
	var stage := STAGE.instantiate()
	root.add_child(stage)
	var camera: Camera3D = stage.get_node("StreetCamera")
	await photograph(camera,"CoastalHouse_Front",Vector3(8.2,5.9,15.0),Vector3(0,2.53,0),28.8)
	await photograph(camera,"CoastalHouse_Joinery",Vector3(3.75,2.07,7.3),Vector3(.42,1.62,1.65),38)
	await photograph(camera,"CoastalHouse_Rear",Vector3(-8.3,4.50,-12.7),Vector3(0,2.8,0),32)
	quit()

func photograph(camera: Camera3D, caption: String, eye: Vector3, focus: Vector3, lens: float) -> void:
	camera.position = eye
	camera.look_at(focus)
	camera.fov = lens
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.save_png(destination.path_join(caption+".png")) != OK:
		printerr("Unable to capture ",caption)
		quit(1)
