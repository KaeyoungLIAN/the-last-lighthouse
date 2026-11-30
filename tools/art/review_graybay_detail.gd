extends SceneTree
## Example: godot --path game --resolution 1280x720 --script <absolute path to this file> -- <output folder>
## Run against both checkout directories. Counts come from actual instantiated scene data.
var directory: String
var game
var cam:=Camera3D.new()

func _initialize() -> void:
	_run.call_deferred()

func _instances(node: MultiMeshInstance3D) -> int:
	var count:=node.multimesh.visible_instance_count
	return count if count>=0 else node.multimesh.instance_count

func _inventory() -> void:
	var props:=0
	var plants:=0
	for label in ["GreybayMarketQuarter","BeaconCourt"]:
		var area: Node=game.world.get_node(label)
		for item: Node in area.get_children():
			if item is MultiMeshInstance3D: plants+=_instances(item)
			elif item.scene_file_path.ends_with(".glb"): props+=1
			elif item.name==&"TradeProps":
				for child in item.get_children():
					if child is MultiMeshInstance3D: props+=_instances(child)
					elif child.scene_file_path.ends_with(".glb"): props+=1
			elif item.name==&"GardenBorders":
				for batch in item.find_children("*","MultiMeshInstance3D",true,false): plants+=_instances(batch)
	print("GREYBAY_DRESSED_STREETS props=",props," garden_plants=",plants," total=",props+plants)
	var collection: Node=game.library._room.get_node_or_null("TradeProps")
	var indoor:=0
	if collection:
		for batch in collection.get_children(): indoor+=_instances(batch)
	print("GREYBAY_ADDITIONAL_READING_ROOM props=",indoor)

func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	var shots:=not args.is_empty() and args[0]!="--count-only"
	if shots:
		directory=args[0]
		DirAccess.make_dir_recursive_absolute(directory)
	game=preload("res://main.tscn").instantiate()
	game.journal.path=OS.get_temp_dir().path_join("graybay_review_temporary.cfg")
	root.add_child(game)
	game._show("play")
	game.hud.hide()
	game.set_process(false)
	_inventory()
	if not shots:
		quit()
		return
	root.add_child(cam)
	cam.current=true
	cam.fov=58
	cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.msaa_3d=Viewport.MSAA_4X
	for i in 8: await process_frame
	var views={
		"market":[Vector3(-28.35,2.07,29.25),Vector3(-41.1,1.45,30.9)],
		"house":[Vector3(-23.75,1.92,44.15),Vector3(-30.36,2.03,35.95)],
		"quay":[Vector3(-56.90,2.02,35.10),Vector3(-53.05,1.32,27.34)],
		"cape":[Vector3(35.1,2.10,39.35),Vector3(41.0,2.76,28.5)],
		"library":[Vector3(-32.38,1.89,28.15),Vector3(-29.6,1.9,20.7)],
		"fruit":[Vector3(-37.48,1.73,31.04),Vector3(-33.64,1.35,32.73)],
		"fishfront":[Vector3(-52.47,1.74,24.42),Vector3(-54.18,1.14,28.96)],
		"cottage_garden":[Vector3(-24.23,1.80,41.85),Vector3(-29.77,1.71,35.63)],
		"cooper":[Vector3(-46.18,1.74,30.56),Vector3(-43.48,1.07,27.02)],
		"baker":[Vector3(-36.78,1.65,28.24),Vector3(-35.14,1.07,25.73)],
		"catch":[Vector3(-57.17,1.84,25.32),Vector3(-52.5,1.40,28.62)],
		"beacon":[Vector3(48.90,1.83,34.83),Vector3(40.52,2.35,25.76)],
		"layout":[Vector3(-43,28,47),Vector3(-40,.5,29.5)],
	}
	var w=game.world
	for light in ["day","night"]:
		w.set_conditions(.63 if light=="day" else .12,.20,false)
		for label: String in views:
			if light=="night" and not label in ["fruit","house","library","beacon","catch"]: continue
			var a: Vector3=views[label][0]
			var b: Vector3=views[label][1]
			await _shot("%s_%s" % [light,label],w._point(a.x,a.z)+Vector3.UP*a.y,w._point(b.x,b.z)+Vector3.UP*b.y)
	w.set_conditions(.68,.20,false)
	game.library.enter()
	var o: Vector3=game.library.ROOM
	game.hero.global_position=o+Vector3(.9,.035,-3.59)
	game.hero.reset_physics_interpolation()
	await _shot("reading_room",o+Vector3(2.95,1.77,3.85),o+Vector3(-4.13,1.72,.68))
	await _shot("reading_tools",o+Vector3(2.52,1.63,1.55),o+Vector3(5.25,1.79,2.54))
	quit()

func _shot(label: String,eye: Vector3,towards: Vector3) -> void:
	cam.position=eye
	cam.look_at(towards)
	cam.make_current()
	cam.reset_physics_interpolation()
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join(label+".png"))
