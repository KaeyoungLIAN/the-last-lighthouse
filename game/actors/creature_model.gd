extends Node3D

const Art = preload("actor_art.gd")
const Fittings = preload("equipment_art.gd")
const MODELS := {
	"hound": preload("res://assets/cast/wildlife/FAU_DuskHound_01.glb"),
	"crab": preload("res://assets/cast/wildlife/FAU_BasaltCrab_01.glb"),
	"fin": preload("res://assets/cast/wildlife/FAU_ReefShark_01.glb"),
	"lizard": preload("res://assets/cast/wildlife/FAU_EmberDrake_01.glb"),
	"elite": preload("res://assets/cast/wildlife/FAU_SaltGuardian_01.glb"),
	"boss": preload("res://assets/cast/wildlife/FAU_BeaconArchon_01.glb"),
}


var body: Node3D
var limbs: Array[Node3D] = []
var core: MeshInstance3D
var breath: MeshInstance3D
var phase := 0.0
var species := ""

func build(kind: String) -> void:
	species = kind
	body = MODELS.get(kind, MODELS.hound).instantiate()
	add_child(body)
	for joint: Node in body.get_children():
		if joint.name.begins_with("Walk"):
			limbs.append(joint)
	if kind == "lizard":
		breath = Fittings.attach(body,"EmberWake",Vector3(0,.45,-.9))
		breath.hide()
	if kind in ["boss","elite"]:
		core = Fittings.attach(body,"BeaconSigil",Vector3(0,2.34,-.264))
		body.scale = Vector3.ONE*(1.12 if kind == "boss" else .85)

func pose(delta: float, speed: float, windup: float, strike: float, recoil: float, broken: bool) -> void:
	phase += delta*(4.4+speed*1.7)
	var gait := minf(speed*0.29,1.0)
	var step := sin(phase)*gait
	for i in limbs.size():
		limbs[i].rotation.x = step*(0.46 if i%2==0 else -0.46)
	body.position.y = absf(step)*0.065 - windup*0.12 + sin(strike*PI)*0.10
	if species=="fin":
		body.position.y += 0.09+0.07*sin(phase)+0.36*sin(strike*PI)
	body.rotation.x = -0.19*windup + 0.16*sin(strike*PI) - 0.22*recoil
	body.rotation.z = 0.08*step+recoil*0.085
	if breath!=null:
		breath.visible = strike>0.38
	if core!=null:
		core.material_override = Art.surface("ffc76a" if broken else "b6d7d0",true)
