extends SceneTree
## Inspect the actual Godot import using --script this_file.gd -- res://path/to/asset.glb.
## The JSON line reports dimensions in Godot order (width, height, depth), in metres.

const MATERIALS := "res://assets/environment/materials/"
var problems: Array[String] = []


func _initialize() -> void:
	call_deferred("_inspect_requested")


func _inspect_requested() -> void:
	var paths := OS.get_cmdline_user_args()
	if paths.is_empty():
		printerr("Pass at least one res:// model path after --")
		quit(2)
		return
	for path in paths:
		inspect(path)
	for problem in problems:
		printerr(problem)
	quit(0 if problems.is_empty() else 1)


func inspect(path: String) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		problems.append("Could not load " + path)
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	if instance is MeshInstance3D:
		meshes.append(instance)
	var materials := {}
	var bounds := AABB()
	var count := 0
	var surfaces := 0
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null:
			continue
		var current := mi.global_transform * mi.get_aabb()
		bounds = current if count == 0 else bounds.merge(current)
		count += 1
		for surface in mi.mesh.get_surface_count():
			surfaces += 1
			var mat := mi.get_active_material(surface)
			var where := path + " / " + str(mi.name) + " / " + str(surface)
			if mat == null:
				problems.append(where + " has no material")
				continue
			var expected := MATERIALS + mat.resource_name + ".tres"
			if ResourceLoader.exists(expected) and mat.resource_path != expected:
				problems.append(where + " does not use " + expected)
			materials[mat.resource_name] = true
			var arrays := mi.mesh.surface_get_arrays(surface)
			if arrays.is_empty() or arrays[Mesh.ARRAY_NORMAL] == null or arrays[Mesh.ARRAY_VERTEX] == null:
				problems.append(where + " lacks geometry or normals")
				continue
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			if vertices.is_empty() or normals.size() != vertices.size():
				problems.append(where + " lacks geometry or normals")
				continue
			for i in vertices.size():
				if not vertices[i].is_finite() or not normals[i].is_finite() or normals[i].length_squared() < 0.5:
					problems.append(where + " contains an invalid vertex or normal")
					break
			if mat is StandardMaterial3D and mat.albedo_texture:
				if arrays[Mesh.ARRAY_TEX_UV] == null or arrays[Mesh.ARRAY_TEX_UV].size() != vertices.size():
					problems.append(where + " has a texture and missing UVs")
	if count == 0 or not bounds.position.is_finite() or not bounds.size.is_finite():
		problems.append(path + " has no finite mesh bounds")
	print(JSON.stringify({"path": path, "mesh_instances": count, "surfaces": surfaces,
		"materials": materials.keys(), "min_xyz": [bounds.position.x, bounds.position.y, bounds.position.z],
		"size_xyz": [bounds.size.x, bounds.size.y, bounds.size.z]}))
	instance.free()
