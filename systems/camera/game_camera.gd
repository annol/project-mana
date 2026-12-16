extends Camera3D

@export var target: Node3D
@export var follow_speed: float = 3.0
@export var offset: Vector3 = Vector3(12.0, 12.0, 12.0)

func _ready() -> void:
	if is_instance_valid(target):
		global_position = target.global_position + offset

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return

	var desired_position = target.global_position + offset

	global_position = global_position.lerp(
		desired_position,
		1.0 - exp(-follow_speed * delta)
	)
