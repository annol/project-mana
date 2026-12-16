extends CanvasLayer

@export var player: CharacterBody3D

@onready var restart_button: Button = $CenterContainer/VBoxContainer/RestartButton

func _ready() -> void:
	hide()

	restart_button.pressed.connect(_on_restart_pressed)

	if is_instance_valid(player):
		player.died.connect(_on_player_died)

func _on_player_died() -> void:
	show()
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()
