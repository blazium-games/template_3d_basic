extends Node

# One quiet player per sound. Call play("leap") and so on. No rules live here.

const SOUNDS := {
	"leap": preload("res://assets/pixelboy_ninja_adventure/Jump.wav"),
	"open": preload("res://assets/pixelboy_ninja_adventure/Success1.wav"),
	"reject": preload("res://assets/obsydianx_interface_sfx/error_style_1_001.ogg"),
	"lamp_on": preload("res://assets/obsydianx_interface_sfx/confirm_style_1_001.ogg"),
	"lamp_off": preload("res://assets/obsydianx_interface_sfx/back_style_1_001.ogg"),
}

var players := {}

func _ready() -> void:
	for key in SOUNDS:
		var player := AudioStreamPlayer.new()
		player.stream = SOUNDS[key]
		player.volume_db = -12.0
		add_child(player)
		players[key] = player

func play(key: String) -> void:
	players[key].play()
