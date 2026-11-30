extends Node3D

const Art = preload("actor_art.gd")
const Signs = preload("field_sign_art.gd")
const MODELS := {
	"snow": [preload("res://assets/cast/wildlife/FAU_FrostPtarmigan_01.glb"), preload("res://assets/cast/wildlife/FAU_RimeRam_01.glb")],
	"tide": [preload("res://assets/cast/wildlife/FAU_TidalCrab_01.glb"), preload("res://assets/cast/wildlife/FAU_AnchorHermit_01.glb")],
	"volcano": [preload("res://assets/cast/wildlife/FAU_AshLizard_01.glb"), preload("res://assets/cast/wildlife/FAU_Stormhorn_01.glb")],
	"desert": [preload("res://assets/cast/wildlife/FAU_DuneHare_01.glb"), preload("res://assets/cast/wildlife/FAU_SandScorpion_01.glb")],
	"lake": [preload("res://assets/cast/wildlife/FAU_LampTrout_01.glb"), preload("res://assets/cast/wildlife/FAU_EchoRay_01.glb")],
	"forest": [preload("res://assets/cast/wildlife/FAU_SilverSable_01.glb"), preload("res://assets/cast/wildlife/FAU_CrownStag_01.glb")],
}
var legs: Array[Node3D] = []
var region := ""
var champion := false
var pulse := 0.0
var weak: MeshInstance3D
var spine: Node3D

func build(zone: String, big: bool) -> void:
	region = zone
	champion = big
	spine = MODELS[zone][int(big)].instantiate()
	add_child(spine)
	for joint: Node in spine.get_children():
		if joint.name.begins_with("Walk"):
			legs.append(joint)
	if big:
		weak = Signs.attach(spine,"BrightFacet",Vector3(0,1.04,-.46))
		weak.scale = Vector3(.76,.64,.83)
		weak.material_override = Art.surface("f8cc7c",true)
		weak.hide()
	scale = Vector3.ONE * (1.35 if big else .77)

func animate(delta: float,speed: float,charge: float,exposed: bool,impact: float) -> void:
	pulse += delta*(3.0+speed*2.7)
	var stride := sin(pulse)*minf(1.0,speed*.52)
	for i in legs.size():
		legs[i].rotation.x = stride*(.46 if i%3==0 else -.38)
	spine.position.y = .075*absf(stride) - .17*charge
	if region=="lake":
		spine.position.y += .14*sin(pulse)+.12
	if champion and region=="desert":
		spine.position.y -= charge*.65
	spine.rotation.x = -.21*charge+.30*impact
	spine.rotation.z = (.29 if exposed else .035*stride)+.09*impact
	if weak!=null:
		weak.visible = exposed
