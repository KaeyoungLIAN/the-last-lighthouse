extends SceneTree
## Dump the coast dressing's actual mesh triangles for object-space component census.
## Pair with measure_worked_coast.py. Run this same script against both project roots.
const World := preload("res://world/world.gd")
const SECTIONS := ["WindwardFields","HighmoorSheepWalk","SurveyTerraces","SaltmakersRow","EasternRopewalk","BellCapeDowns","WestTideLine","OuterBridleways"]

func _initialize() -> void:
	call_deferred("_review")

func _review() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1:
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(args[0])
	var world := World.new()
	root.add_child(world)
	for key: String in SECTIONS:
		var faces := PackedVector3Array()
		var count := 0
		var patches := 0
		for part in world.get_node(key).get_children():
			if part is MeshInstance3D:
				faces.append_array(part.global_transform*part.mesh.get_faces())
				count+=1
			if part is MultiMeshInstance3D:
				patches+=part.multimesh.instance_count
		var file := FileAccess.open(args[0].path_join(key+".f32"),FileAccess.WRITE)
		file.store_buffer(faces.to_byte_array())
		print("COAST_SECTION ",key," | mesh batches ",count," | triangles ",faces.size()/3," | plant clusters ",patches)
	quit()
