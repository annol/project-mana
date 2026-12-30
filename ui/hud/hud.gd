extends CanvasLayer

@export var player: CharacterBody3D

@onready var health_bar: ProgressBar = $Vitals/HealthBar
@onready var mana_bar: ProgressBar = $Vitals/ManaBar
@onready var controls_panel: PanelContainer = $ControlsPanel
@onready var spell_bar = $SpellBar

func _ready() -> void:
	controls_panel.show()

	spell_bar.player = player

	# Move the controls panel above the spell bar.
	controls_panel.offset_top -= 110.0
	controls_panel.offset_bottom -= 110.0

	$ControlsHint.offset_top -= 110.0
	$ControlsHint.offset_bottom -= 110.0

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	health_bar.max_value = player.max_health
	health_bar.value = player.health

	mana_bar.max_value = player.max_mana
	mana_bar.value = player.mana

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_controls"):
		controls_panel.visible = not controls_panel.visible
		get_viewport().set_input_as_handled()
