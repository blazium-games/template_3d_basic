extends Node3D

const Rules = preload("res://scripts/rules.gd")
var rules = Rules.new()

@onready var rig_eye: Camera3D = $RigEye
@onready var deck_mesh: MeshInstance3D = $Deck/DeckMesh
@onready var walker: CharacterBody3D = $Walker
@onready var walker_look: Node3D = $Walker/Look
@onready var gate_mark: Node3D = $GateMark
@onready var lamp_glow: OmniLight3D = $SecondLamp/Glow
@onready var lamp_bulb: MeshInstance3D = $SecondLamp/Bulb
@onready var hud: CanvasLayer = $Hud
@onready var sounds: Node = $Sounds

var start_spot := Vector3.ZERO
var shown_energy := -1.0
var was_near := false
var leaving := false
var shake := 0.0

func _ready() -> void:
	rules.spare_energy = 1.2
	if not rules.second_lamp(rules.spare_energy):
		push_error("Basic 3D second light is off.")
	if not rules.slab_ready(deck_mesh.mesh != null) or not rules.eye_current(rig_eye.current):
		push_error("Basic 3D rig is incomplete.")
	start_spot = walker.global_position

func _physics_process(_delta: float) -> void:
	var wish := Vector2(
		Input.get_action_strength("stride_east") - Input.get_action_strength("stride_west"),
		Input.get_action_strength("stride_south") - Input.get_action_strength("stride_north")
	)
	if leaving:
		wish = Vector2.ZERO
	walker.velocity.x = wish.x * 3.0
	walker.velocity.z = wish.y * 3.0
	if walker.is_on_floor() and Input.is_action_just_pressed("leap") and not leaving:
		walker.velocity.y = 4.5
		sounds.play("leap")
	if not walker.is_on_floor():
		walker.velocity.y -= 12.0 * _delta
	walker.move_and_slide()
	walker_look.pose(walker.get_real_velocity(), walker.is_on_floor(), _delta)
	_catch_fall()
	_show_lamp(_delta)
	var gap := walker.global_position.distance_to(gate_mark.global_position)
	_greet_gate(gap)
	if rules.may_annex(gap):
		_go("res://scenes/annex.tscn")

func _process(delta: float) -> void:
	# A small camera shake; the camera itself never moves.
	shake = move_toward(shake, 0.0, delta * 2.0)
	rig_eye.h_offset = randf_range(-1.0, 1.0) * shake * 0.12
	rig_eye.v_offset = randf_range(-1.0, 1.0) * shake * 0.12

# Walking off the deck puts the Walker back at the start.
func _catch_fall() -> void:
	if walker.global_position.y > -6.0:
		return
	walker.global_position = start_spot
	walker.velocity = Vector3.ZERO
	hud.say("You fell off the deck. Back to the start.", Color("#FFD27A"))
	sounds.play("reject")

# The second lamp's light follows spare_energy, so the rule is visible.
func _show_lamp(delta: float) -> void:
	var energy: float = rules.spare_energy
	lamp_glow.light_energy = move_toward(lamp_glow.light_energy, energy * 2.0, delta * 6.0)
	lamp_bulb.material_override.emission_energy_multiplier = lamp_glow.light_energy * 2.0
	if is_equal_approx(energy, shown_energy):
		return
	var lit: bool = rules.second_lamp(energy)
	if shown_energy >= 0.0:
		hud.say("Second lamp on: the door opens." if lit else "Second lamp off: the door stays shut.", Color("#F2D9FF") if lit else Color("#FFB0B0"))
		sounds.play("lamp_on" if lit else "lamp_off")
		lamp_bulb.scale = Vector3.ONE * 1.8
		create_tween().tween_property(lamp_bulb, "scale", Vector3.ONE, 0.4)
	shown_energy = energy
	hud.status("Second lamp: %s (energy %.1f)" % ["on" if lit else "off", energy], Color("#B8F5B0") if lit else Color("#FFB0B0"))

# Says why the door stays shut, once each time the Walker arrives.
func _greet_gate(gap: float) -> void:
	var near: bool = rules.near_gate(gap)
	if near and not was_near and not rules.second_lamp(rules.spare_energy):
		hud.say("The door stays shut: the second lamp is off.", Color("#FFB0B0"))
		sounds.play("reject")
		shake = 1.0
	was_near = near

func _go(next_path: String) -> void:
	if leaving:
		return
	leaving = true
	hud.say("The door opens.", Color("#F2D9FF"))
	sounds.play("open")
	await hud.fade_out(0.6)
	get_tree().change_scene_to_file(next_path)
