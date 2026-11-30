extends SceneTree
## Orthographic colour and elevation of the three inhabited waterfronts. Run with
## a graphical Godot renderer: --path game --script ../art_source/bake_shore_reflections.gd.
const World := preload("res://world/world.gd")
const SIZE := 384
# Each square stores top-down, north-up colour. All patches share a metre datum.
const PATCHES := [[-115,-9,112],[357,-74,184],[165,-19,88]]

func _initialize() -> void:
	bake.call_deferred()

func bake() -> void:
	var world:=World.new()
	root.add_child(world)
	world.set_conditions(.82,.40,false,500)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(SIZE,SIZE)
	root.msaa_3d=Viewport.MSAA_DISABLED
	var environment=world._environment
	environment.fog_enabled=false
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=Color.BLACK
	environment.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	world._water.layers=0
	for obj:Label3D in world.find_children("*","Label3D",true,false): obj.hide()
	for m:MeshInstance3D in world.find_children("*","MeshInstance3D",true,false):
		if m.material_override is ShaderMaterial and m.material_override.shader and m.material_override.shader.resource_path.ends_with("expedition_lake.gdshader"):
			m.layers=0
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.far=350
	cam.make_current()
	var atlas:=Image.create(SIZE*PATCHES.size(),SIZE,false,Image.FORMAT_RGBA8)
	var elevation:=ShaderMaterial.new()
	var shader:=Shader.new()
	shader.code="shader_type spatial; render_mode unshaded,cull_disabled,fog_disabled; varying float altitude; void vertex(){altitude=(MODEL_MATRIX*vec4(VERTEX,1.0)).y;} void fragment(){float h=clamp((altitude+4.0)/68.0,0.0,1.0);ALBEDO=vec3(h);}"
	elevation.shader=shader
	for step in 2:
		if step==1:
			for instance:GeometryInstance3D in world.find_children("*","GeometryInstance3D",true,false):
				instance.material_override=elevation
		for i in PATCHES.size():
			var plot:Array=PATCHES[i]
			var center:=Vector3(plot[0]+plot[2]*.5,0,plot[1]+plot[2]*.5)
			cam.size=plot[2]
			cam.position=center+Vector3.UP*175.
			cam.look_at(center,Vector3.FORWARD)
			for frame in 3: await process_frame
			await RenderingServer.frame_post_draw
			var stamp:=root.get_texture().get_image()
			stamp.convert(Image.FORMAT_RGBA8)
			if step==0:
				atlas.blit_rect(stamp,Rect2i(0,0,SIZE,SIZE),Vector2i(i*SIZE,0))
			else:
				for j in SIZE:
					for x in SIZE:
						var p:=Vector2i(i*SIZE+x,j)
						var dye:=atlas.get_pixelv(p)
						dye.a=stamp.get_pixel(x,j).r
						atlas.set_pixelv(p,dye)
	var args:=OS.get_cmdline_user_args()
	var path:=args[0] if args.size() else "res://art/terrain/shore_reflections.png"
	var result:=atlas.save_png(path)
	world.queue_free()
	await process_frame
	await create_timer(.35).timeout
	quit(result)
