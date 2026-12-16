extends Node3D

@export var hide_when_full: bool = true
@export var target: Node3D

@onready var fill: MeshInstance3D = $Fill

func _ready() -> void:
	if not is_instance_valid(target):
		target = get_parent()

func _process(_delta: float) -> void:
	if not is_instance_valid(target):
		return

	var camera = get_viewport().get_camera_3d()

	if camera == null:
		return

	global_basis = camera.global_basis.orthonormalized()

	var health_ratio = clampf(
		float(target.health) / float(target.max_health),
		0.0,
		1.0
	)

	fill.scale.x = health_ratio
	fill.position.x = (health_ratio - 1.0) / 2.0

	visible = not hide_when_full or health_ratio < 1.0
