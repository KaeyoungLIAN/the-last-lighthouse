extends SceneTree
## Compare the exact same geographic footprint in two imported game directories.
## godot --path <game> --script <absolute path to this file> -- <report folder> [render]
const Geo = preload("res://world/expedition_geography.gd")
const STATIONS = {
	"snow":[Vector2(-110.67,-247.84),Vector2(-117.58,-256.95)],
	"tide":[Vector2(-210.13,12.81),Vector2(-221.00,9.28)],
	"volcano":[Vector2(-166.70,202.82),Vector2(-176.23,209.13)],
	"desert":[Vector2(294.84,205.85),Vector2(302.27,214.54)],
	"lake":[Vector2(383.63,49.98),Vector2(388.70,37.66)],
	"forest":[Vector2(208.17,-224.07),Vector2(217.97,-229.95)]
}
var areas:Dictionary
var route_cells:Dictionary
var region_cells:Dictionary
var folder:String
var frames:Dictionary

func _initialize()->void:
	run.call_deferred()

func route_index()->void:
	# One 2 m cell classifies every origin on both runs. Corridors extend 16 m
	# either side of a marked route. A connector and a region may overlap.
	for id:String in Geo.OUTER_ROUTES:
		var route:Array=Geo.OUTER_ROUTES[id]
		for i in range(1,route.size()):
			var a:Vector2=route[i-1]
			var b:Vector2=route[i]
			var lo:=Vector2i(((a.min(b)-Vector2.ONE*16)/2).floor())
			var hi:=Vector2i(((a.max(b)+Vector2.ONE*16)/2).ceil())
			for z in range(lo.y,hi.y+1):
				for x in range(lo.x,hi.x+1):
					var cell:=Vector2i(x,z)
					var p:=Vector2(cell)*2+Vector2.ONE
					if Geometry2D.get_closest_point_to_segment(p,a,b).distance_squared_to(p)>256:continue
					if not route_cells.has(cell):route_cells[cell]=[]
					if not id in route_cells[cell]:route_cells[cell].append(id)

func record(at:Vector3,span:float)->void:
	if span<.15 or span>18.0:return
	var cell:=Vector2i((Vector2(at.x,at.z)/2).floor())
	var layer:=0 if span<.8 else (1 if span<3.0 else 2)
	if not region_cells.has(cell):region_cells[cell]=Geo.zone_at(Vector2(cell)*2+Vector2.ONE)
	var biome:String=region_cells[cell]
	if areas.has(biome):areas[biome][layer]+=1
	for id:String in route_cells.get(cell,[]):areas[id][layer]+=1

func count_tree(node:Node)->void:
	if node is Node3D and not node.is_visible_in_tree():return
	if node is MultiMeshInstance3D and node.multimesh and node.multimesh.mesh:
		var multimesh:MultiMesh=node.multimesh
		var size:=multimesh.mesh.get_aabb().size
		var count:=multimesh.instance_count if multimesh.visible_instance_count<0 else multimesh.visible_instance_count
		for i in count:
			var tr:Transform3D=node.global_transform*multimesh.get_instance_transform(i)
			var scaled:=size*tr.basis.get_scale().abs()
			record(tr.origin,maxf(scaled.x,maxf(scaled.y,scaled.z)))
	elif node is MeshInstance3D and node.mesh:
		var size:Vector3=node.mesh.get_aabb().size*node.global_transform.basis.get_scale().abs()
		record(node.global_transform*node.mesh.get_aabb().get_center(),maxf(size.x,maxf(size.y,size.z)))
	for child:Node in node.get_children():count_tree(child)

func run()->void:
	if DisplayServer.get_name()=="headless":
		printerr("This census reads live MultiMesh transforms and requires a graphics device.")
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	if args.size()<1:quit(2);return
	folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var game=load("res://main.gd").new()
	game.journal.path=OS.get_temp_dir().path_join("world-density-%d.cfg"%OS.get_process_id())
	root.add_child(game)
	game.set_process(false)
	game.hud.hide()
	game.marks.hide()
	game.time_elapsed=520
	game._conditions()
	route_index()
	for id:String in Geo.ZONES:areas[id]=[0,0,0]
	for id:String in Geo.OUTER_ROUTES:areas[id]=[0,0,0]
	# Count static scenery, including settlements, ground cover and expedition wetlands.
	# Interactive actors, prompts and the player equipment are outside this art census.
	for source:Node in [game.world,game.get_node("ExpeditionWaysides"),game.wetlands,game.props,game.post_roads,game.voyage]:
		count_tree(source)
	if args.has("render"):
		await photograph(game)
	var result:={"regions_and_corridors":areas,"size_bins_metres":[.15,.8,3,18],"frames":frames}
	var out:=FileAccess.open(folder.path_join("survey.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify(result,"  "))
	out.close()
	print("Survey ",JSON.stringify(areas))
	game.queue_free()
	await process_frame
	await create_timer(.35).timeout
	quit()

func photograph(game)->void:
	root.size=Vector2i(1280,720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var camera:=Camera3D.new()
	camera.fov=64
	game.world.add_child(camera)
	camera.make_current()
	var viewport:=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	var stations:Dictionary=STATIONS.duplicate()
	for id:String in Geo.OUTER_ROUTES:
		var route:Array=Geo.OUTER_ROUTES[id]
		var middle:=floori(route.size()*.5)
		var direction:Vector2=Vector2(route[middle]).direction_to(route[middle+1])
		var p:Vector2=route[middle]
		stations[id]=[p,p+direction*12]
	for id:String in stations:
		var args:=OS.get_cmdline_user_args()
		if args.size()>2 and not args.has(id):continue
		var row:Array=stations[id]
		var p:Vector2=row[0]
		var t:Vector2=row[1]
		camera.position=game.world._point(p.x,p.y)+Vector3.UP*1.72
		var aim:Vector3=game.world._point(t.x,t.y)+Vector3.UP*.80
		aim.y=clampf(aim.y,camera.position.y-1.9,camera.position.y+.65)
		camera.look_at(aim)
		# Give the GPU clock time to ramp on the first view; keep the same
		# warm-up and capture counts on every station in both builds.
		for i in 96:
			await RenderingServer.frame_post_draw
			RenderingServer.force_sync()
		var gpu:=PackedFloat32Array()
		var elapsed:=PackedFloat32Array()
		for i in 75:
			var start:=Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			RenderingServer.force_sync()
			elapsed.append((Time.get_ticks_usec()-start)*.001)
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		gpu.sort()
		elapsed.sort()
		frames[id]={"eye_xz":[p.x,p.y],"aim_xz":[t.x,t.y],"walkable":game.world.is_walkable(p.x,p.y),"gpu_ms_median":gpu[37],"gpu_ms_p95":gpu[71],"sync_frame_ms_median":elapsed[37],"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}
		root.get_texture().get_image().save_png(folder.path_join(id+".png"))