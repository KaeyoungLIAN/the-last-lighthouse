extends SceneTree
## Walk both residential circuits, public squares and quay decking with the keeper.
const World := preload("res://world/world.gd")
const Keeper := preload("res://actors/player.gd")
const Plan := preload("res://world/graybay_plan.gd")
var world:=World.new()
var hero:=Keeper.new()
var failures:=PackedStringArray()

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.add_child(world)
	hero.world_ref=world
	root.add_child(hero)
	hero.set_physics_process(false)
	await physics_frame
	world.set_conditions(.85,1.0,false)
	var street_metres:=0.
	for i in Plan.LANES.size():
		var lane: Array=Plan.LANES[i]
		for j in range(1,lane.size()): street_metres+=Vector2(lane[j-1]).distance_to(lane[j])
		await walk("street "+str(i),lane)
	var pier_metres:=0.
	for pier: Array in Plan.PILINGS: pier_metres+=Vector2(pier[0]).distance_to(pier[1])
	var entrance: Vector2=Plan.BALCONY[0]
	var overlook: Vector2=Plan.BALCONY[1]
	var deck_height: float=world._surface_height(entrance.x,entrance.y)+.04
	for tide:float in [.0,1.0]:
		world.set_conditions(.85,tide,false)
		for pier:Array in Plan.PILINGS: await walk("pier "+str(tide),[pier[0],pier[1]])
		if absf(world.ground_height(-72,19)-Plan.DECK)>.025: failures.append("pier height")
		await walk("balcony "+str(tide),[Plan.CREST[3],entrance,overlook,entrance],deck_height,2)
	var middle:=entrance.lerp(overlook,.65)
	var top:=Vector3(middle.x,deck_height+.5,middle.y)
	var query:=PhysicsRayQueryParameters3D.create(top,top-Vector3.UP,1,[hero.get_rid()])
	var hit:=world.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or absf(Vector3(hit.position).y-deck_height)>.025: failures.append("balcony collision height")
	if world.is_walkable(-73,15): failures.append("off-deck water walkable")
	for loc:Vector2 in [Vector2(-26.45,4.7),Vector2(-80.7,62.5)]:
		if world.is_walkable(loc.x,loc.y): failures.append("solid building "+str(loc))
	for failure:String in failures: printerr("FAIL ",failure)
	print("Greybay walking survey: %d lanes, %.2f m of centerline; %d piers, %.2f m of span; %.2f m balcony at %.2f m elevation, walked at both tides; failures %d" % [Plan.LANES.size(),street_metres,Plan.PILINGS.size(),pier_metres,entrance.distance_to(overlook),deck_height,failures.size()])
	hero.free()
	world.free()
	quit(1 if failures.size() else 0)

func walk(label:String,route:Array,level:float=NAN,first_level_segment:int=1) -> void:
	var p:Vector2=route[0]
	hero.position=world._point(p.x,p.y)+Vector3.UP*.045
	for i in range(1,route.size()):
		var target:Vector2=route[i]
		var left:=ceili(p.distance_to(target)*18)+70
		while left>0 and p.distance_to(target)>.19:
			var dir:=p.direction_to(target)
			hero.velocity=Vector3(dir.x,0,dir.y)*5.0
			hero._move_on_ground(1./60)
			p=Vector2(hero.position.x,hero.position.z)
			if i>=first_level_segment and not is_nan(level) and absf(hero.position.y-level)>.025:
				failures.append(label+" keeper at "+str(hero.position.y)+" expected deck elevation "+str(level))
				return
			left-=1
			await physics_frame
		if left==0:
			failures.append(label+" from "+str(route[i-1])+" stopped at "+str(p)+" on approach to "+str(target))
			return
