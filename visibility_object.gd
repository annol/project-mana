extends Node3D
class_name VisibilityObject

@export var observer: CharacterBody3D
@export var eye_height: float = 1.5
@export var visibility_height: float = 0.0

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(observer):
		return

	visible = has_line_of_sight()

func has_line_of_sight() -> bool:
	var eye_position = observer.global_position
	eye_position.y += eye_height

	var target_position = global_position
	target_position.y += visibility_height

	var query = PhysicsRayQueryParameters3D.create(
		eye_position,
		target_position
	)

	query.exclude = [observer.get_rid()]

	var space_state = get_world_3d().direct_space_state
	var result = space_state.intersect_ray(query)

	return result.is_empty()
