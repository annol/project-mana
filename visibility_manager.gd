extends Node3D
class_name VisibilityManager

@export var player: CharacterBody3D
@export var ray_count: int = 360
@export var view_distance: float = 40.0
@export var eye_height: float = 1.5
@export_flags_3d_physics var vision_mask: int = 2

func _ready() -> void:
	add_to_group("visibility_manager")

func get_eye_position() -> Vector3:
	return player.global_position + Vector3.UP * eye_height

func cast_vision_ray(
	origin: Vector3,
	target: Vector3,
	excluded_body: CollisionObject3D = null
) -> Vector3:
	var query = PhysicsRayQueryParameters3D.create(
		origin, target
	)

	var excluded: Array[RID] = [player.get_rid()]

	if is_instance_valid(excluded_body):
		excluded.append(excluded_body.get_rid())

	query.exclude = excluded
	query.collision_mask = vision_mask

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	if not result.is_empty():
		return result["position"]

	return target

func get_visibility_polygon() -> PackedVector3Array:
	var points := PackedVector3Array()

	if not is_instance_valid(player):
		return points

	var origin = get_eye_position()

	for i in range(ray_count):
		var angle = TAU * float(i) / ray_count
		var direction = Vector3(cos(angle), 0, sin(angle))
		var target = origin + direction * view_distance

		points.append(cast_vision_ray(origin, target))

	return points

func is_position_visible(
	target: Vector3,
	excluded_body: CollisionObject3D = null
) -> bool:
	if not is_instance_valid(player):
		return false

	var origin = get_eye_position()
	var offset = target - origin
	offset.y = 0.0

	if offset.length() > view_distance:
		return false

	var hit_position = cast_vision_ray(
		origin, target, excluded_body
	)

	return hit_position.is_equal_approx(target)
