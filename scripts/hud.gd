extends CanvasLayer

# On-screen text: a title panel, a lamp status line, a notice line for each
# rule, the pause veil, and a fade for scene changes.
# Colours follow the Blazium Hub: base #231C37, accent #AD41DE.

const FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const BASE := Color("#231C37")
const ACCENT := Color("#AD41DE")

@export var title := "Basic 3D"
@export var hint := "WASD walk  -  Space leap  -  Esc pause"
@export var greeting := ""

var status_line: Label
var notice: Label
var veil: ColorRect
var curtain: ColorRect
var notice_tween: Tween
var panel: ColorRect
var bar: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	_build_panel()
	notice = _label("", 48, Vector2(0, 590))
	notice.size = Vector2(1280, 60)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.modulate.a = 0.0
	var stamp := _label("Made with Blazium", 32, Vector2(1060, 676))
	stamp.modulate = Color(1, 1, 1, 0.7)
	_build_veil()
	curtain = ColorRect.new()
	curtain.color = BASE
	curtain.size = Vector2(1280, 720)
	curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(curtain)
	create_tween().tween_property(curtain, "modulate:a", 0.0, 0.4)
	if greeting != "":
		say(greeting, Color("#F2D9FF"))

func _label(text: String, font_size: int, at: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", BASE)
	label.add_theme_constant_override("outline_size", 10)
	add_child(label)
	return label

func _build_panel() -> void:
	panel = ColorRect.new()
	panel.color = Color(BASE, 0.85)
	panel.position = Vector2(20, 20)
	panel.size = Vector2(470, 84)
	add_child(panel)
	bar = ColorRect.new()
	bar.color = ACCENT
	bar.position = Vector2(20, 20)
	bar.size = Vector2(8, 84)
	add_child(bar)
	_label(title, 48, Vector2(42, 16))
	_label(hint, 32, Vector2(42, 62)).modulate = Color(0.85, 0.8, 0.95)
	status_line = _label("", 32, Vector2(42, 94))

func _build_veil() -> void:
	veil = ColorRect.new()
	veil.color = Color(BASE, 0.7)
	veil.size = Vector2(1280, 720)
	veil.visible = false
	add_child(veil)
	var paused := Label.new()
	paused.text = "Paused\nEsc to resume"
	paused.size = Vector2(1280, 720)
	paused.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paused.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	paused.add_theme_font_override("font", FONT)
	paused.add_theme_font_size_override("font_size", 64)
	veil.add_child(paused)

func _process(_delta: float) -> void:
	veil.visible = get_tree().paused

# The small line under the hint, for state that stays (the lamp).
func status(text: String, tint := Color.WHITE) -> void:
	status_line.text = text
	status_line.modulate = tint
	panel.size.y = 118
	bar.size.y = 118

# Shows one line near the bottom, then fades it out.
func say(text: String, tint := Color.WHITE) -> void:
	notice.text = text
	notice.modulate = Color(tint, 1.0)
	if notice_tween:
		notice_tween.kill()
	notice_tween = create_tween()
	notice_tween.tween_interval(1.8)
	notice_tween.tween_property(notice, "modulate:a", 0.0, 0.5)

# Fades to the base colour; await it before a scene change.
func fade_out(seconds := 0.5) -> void:
	var tween := create_tween()
	tween.tween_property(curtain, "modulate:a", 1.0, seconds)
	await tween.finished
