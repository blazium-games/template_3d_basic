extends Node

# Scripted walkthrough for the preview video and a quick smoke check.
# It moves itself under /root, opens the real main scene, and presses the same
# actions a player would. Open tools/capture/capture.tscn and press F6 to watch it.

const OPENER := "res://scenes/opener.tscn"

# Each step: start second, action, then a note for the overlay.
const SCRIPT_STEPS := [
	[0.6, "press", "stride_east", "WASD walks the Knight across the floor."],
	[1.4, "release", "stride_east", ""],
	[1.6, "press", "leap", "Space leaps."],
	[1.7, "release", "leap", ""],
	[2.4, "press", "stride_west", ""],
	[3.2, "release", "stride_west", ""],
	[3.4, "lamp", 0.0, "Second lamp at zero energy: the door stays shut."],
	[3.6, "press", "stride_north", ""],
	[6.4, "check_shut", null, ""],
	[6.5, "release", "stride_north", ""],
	[6.6, "press", "stride_south", ""],
	[7.4, "release", "stride_south", ""],
	[7.8, "lamp", 1.2, "Second lamp back on: walk to the door again."],
	[8.2, "press", "stride_north", ""],
	[11.0, "release", "stride_north", ""],
	[11.2, "check_open", null, ""],
	[14.5, "finish", null, ""],
]

var clock := 0.0
var step := 0
var started_x := 0.0
var peak_y := -100.0
var failures: PackedStringArray = []
var note: Label
# DEMO_NO_CAPTIONS=1 hides the captions and the HUD for a clean header frame.
var clean := OS.get_environment("DEMO_NO_CAPTIONS") == "1"

func _ready() -> void:
	_setup.call_deferred()

func _setup() -> void:
	var tree := get_tree()
	get_parent().remove_child(self)
	tree.root.add_child(self)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.layer = 10
	note = Label.new()
	note.position = Vector2(24, 152)
	note.add_theme_font_override("font", preload("res://assets/font_m5x7/m5x7.ttf"))
	note.add_theme_font_size_override("font_size", 36)
	note.add_theme_color_override("font_outline_color", Color("#231C37"))
	note.add_theme_constant_override("outline_size", 10)
	note.visible = not clean
	layer.add_child(note)
	# Let BootGuard finish its camera check on HoldEye before the swap.
	await tree.process_frame
	await tree.process_frame
	tree.change_scene_to_file(OPENER)

# Real mouse and keys are dropped so every recording plays the same way.
func _input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventKey:
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	clock += delta
	if clean and get_tree().current_scene != null:
		var hud := get_tree().current_scene.get_node_or_null("Hud")
		if hud != null:
			hud.visible = false
	var walker := _walker()
	if walker != null:
		peak_y = maxf(peak_y, walker.global_position.y)
	elif get_tree().current_scene != null and get_tree().current_scene.name == "Follow":
		note.text = "Annex reached: scenes/annex.tscn"
	while step < SCRIPT_STEPS.size() and clock >= SCRIPT_STEPS[step][0]:
		_run(SCRIPT_STEPS[step])
		step += 1

func _run(entry: Array) -> void:
	var kind: String = entry[1]
	var arg = entry[2]
	if entry[3] != "":
		note.text = entry[3]
	match kind:
		"press":
			if arg == "stride_east" and _walker() != null:
				started_x = _walker().global_position.x
			Input.action_press(arg)
		"release":
			Input.action_release(arg)
			if arg == "stride_east":
				_expect(_walker() != null and _walker().global_position.x > started_x + 1.0, "east stride moved the walker")
		"lamp":
			var scene := get_tree().current_scene
			scene.rules.spare_energy = arg
			print("demo: spare_energy=%s second_lamp=%s" % [arg, scene.rules.second_lamp(arg)])
		"check_shut":
			var gap := _walker().global_position.distance_to(get_tree().current_scene.gate_mark.global_position)
			print("demo: at post gap=%.2f scene=%s" % [gap, get_tree().current_scene.name])
			_expect(gap <= 1.6, "walker reached the post")
			_expect(get_tree().current_scene.name == "Opener", "annex stays shut while the lamp is off")
		"check_open":
			print("demo: scene=%s peak_y=%.2f" % [get_tree().current_scene.name, peak_y])
			_expect(peak_y > 1.4, "leap lifted the walker")
			_expect(get_tree().current_scene.name == "Follow", "annex opened once the lamp was on")
		"finish":
			print("demo: %s" % ("PASS" if failures.is_empty() else "FAIL " + ", ".join(failures)))
			get_tree().quit(0 if failures.is_empty() else 1)

func _walker() -> Node3D:
	var scene := get_tree().current_scene
	if scene == null or scene.name != "Opener":
		return null
	return scene.get_node_or_null("Walker")

func _expect(ok: bool, what: String) -> void:
	print("demo: %s %s" % ["ok" if ok else "FAILED", what])
	if not ok:
		failures.append(what)
