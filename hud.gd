extends CanvasLayer

@export var player: CharacterBody3D

@onready var health_bar: ProgressBar = $Vitals/HealthBar
@onready var mana_bar: ProgressBar = $Vitals/ManaBar

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	health_bar.max_value = player.max_health
	health_bar.value = player.health

	mana_bar.max_value = player.max_mana
	mana_bar.value = player.mana
