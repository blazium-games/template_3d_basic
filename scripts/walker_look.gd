extends Node3D

# The Walker's look: the KayKit Knight, turned toward the way it walks, with
# idle, run, and jump clips from the KayKit Rig_Medium libraries (same skeleton).
# Only looks live here. The capsule in WalkerHit is still what collides.

const MOVES := "res://assets/kaykit_adventurers/Rig_Medium_MovementBasic.glb"
const GENERAL := "res://assets/kaykit_adventurers/Rig_Medium_General.glb"
const LOOPED: PackedStringArray = ["general/Idle_A", "move/Running_A", "move/Jump_Idle"]

var player: AnimationPlayer
var facing := PI

func _ready() -> void:
	var body: Node3D = get_child(0)
	player = AnimationPlayer.new()
	body.add_child(player)
	player.root_node = NodePath("..")
	player.add_animation_library("move", _library(MOVES))
	player.add_animation_library("general", _library(GENERAL))
	for clip in LOOPED:
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.play("general/Idle_A")

func _library(path: String) -> AnimationLibrary:
	# The library .glb files carry a mannequin mesh too; only the clips are kept.
	var holder: Node = load(path).instantiate()
	var source: AnimationPlayer = holder.find_child("AnimationPlayer", true, false)
	var library: AnimationLibrary = source.get_animation_library("")
	source.remove_animation_library("")
	holder.free()
	return library

func pose(velocity: Vector3, grounded: bool, delta: float) -> void:
	var flat := Vector2(velocity.x, velocity.z)
	if flat.length() > 0.1:
		facing = atan2(flat.x, flat.y)
	rotation.y = lerp_angle(rotation.y, facing, minf(1.0, delta * 12.0))
	var clip := "general/Idle_A"
	if not grounded:
		clip = "move/Jump_Idle"
	elif flat.length() > 0.1:
		clip = "move/Running_A"
	if player.current_animation != clip:
		player.play(clip, 0.15)
