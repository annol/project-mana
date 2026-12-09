extends Node3D
class_name VisibilityObject

@export var observer: CharacterBody3D
@export var target_body: CollisionObject3D
@export var eye_height: float = 1.5
@export var visibility_height: float = 0.0
@export var view_distance: float = 40.0
@export_flags_3d_physics var vision_mask: int = 2

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(observer):
		return

	visible = has_line_of_sight()

func has_line_of_sight() -> bool:
	var eye_position = observer.global_position
	eye_position.y += eye_height

	var target_position = global_position
	target_position.y += visibility_height

	var horizontal_offset = target_position - eye_position
	horizontal_offset.y = 0.0

	if horizontal_offset.length() > view_distance:
		return false

	var query = PhysicsRayQueryParameters3D.create(
		eye_position,
		target_position
	)

	var excluded: Array[RID] = [observer.get_rid()]

	if is_instance_valid(target_body):
		excluded.append(target_body.get_rid())

	query.exclude = excluded
	query.collision_mask = vision_mask

	var space_state = get_world_3d().direct_space_state
	var result = space_state.intersect_ray(query)

	return result.is_empty()
