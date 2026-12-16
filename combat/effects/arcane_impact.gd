extends Node3D

@onready var particles: GPUParticles3D = $ImpactParticles
@onready var impact_light: OmniLight3D = $ImpactLight

func _ready() -> void:
	particles.emitting = true

	var tween = create_tween()

	tween.tween_property(
		impact_light,
		"light_energy",
		0.0,
		0.25
	)

	await get_tree().create_timer(0.3).timeout

	queue_free()
