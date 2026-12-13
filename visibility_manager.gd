extends Node3D
class_name VisibilityManager

@export var player: CharacterBody3D
@export var ray_count: int = 360
@export var view_distance: float = 40.0
@export var eye_height: float = 1.5
@export_flags_3d_physics var vision_mask: int = 2
@export_range(0.1, 2.0, 0.1) var exploration_cell_size: float = 0.5
@export var debug_exploration: bool = false
@export_range(1.0, 60.0, 1.0) var exploration_update_rate: float = 10.0
@export var exploration_enabled: bool = true

var exploration_update_timer: float = 0.0
var explored_cells: Dictionary = {}
var visible_cells: Dictionary = {}
var exploration_debug_timer: float = 0.0

enum VisibilityState { UNEXPLORED, EXPLORED, VISIBLE }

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
		visible_cells.clear()
		return points

	var origin = get_eye_position()

	for i in range(ray_count):
		var angle = TAU * float(i) / ray_count
		var direction = Vector3(cos(angle), 0, sin(angle))
		var target = origin + direction * view_distance

		points.append(cast_vision_ray(origin, target))

	if exploration_enabled and exploration_update_timer <= 0.0:
		update_exploration(points)
		exploration_update_timer = 1.0 / exploration_update_rate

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

func world_to_cell(world_position: Vector3) -> Vector2i:
	return Vector2i(
		floori(world_position.x / exploration_cell_size),
		floori(world_position.z / exploration_cell_size)
	)

func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(
		(float(cell.x) + 0.5) * exploration_cell_size,
		0.0,
		(float(cell.y) + 0.5) * exploration_cell_size
	)

func get_visibility_state(world_position: Vector3) -> VisibilityState:
	var cell = world_to_cell(world_position)

	if visible_cells.has(cell):
		return VisibilityState.VISIBLE

	if explored_cells.has(cell):
		return VisibilityState.EXPLORED

	return VisibilityState.UNEXPLORED

func update_exploration(points: PackedVector3Array) -> void:
	visible_cells.clear()

	if points.size() < 3:
		return

	var polygon := PackedVector2Array()

	for point in points:
		polygon.append(Vector2(point.x, point.z))

	var bounds := Rect2(polygon[0], Vector2.ZERO)

	for point in polygon:
		bounds = bounds.expand(point)

	var min_cell = world_to_cell(
		Vector3(bounds.position.x, 0.0, bounds.position.y)
	)

	var max_cell = world_to_cell(
		Vector3(bounds.end.x, 0.0, bounds.end.y)
	)

	for x in range(min_cell.x, max_cell.x + 1):
		for z in range(min_cell.y, max_cell.y + 1):
			var cell = Vector2i(x, z)
			var world_position = cell_to_world(cell)

			var point = Vector2(
				world_position.x,
				world_position.z
			)

			if Geometry2D.is_point_in_polygon(point, polygon):
				visible_cells[cell] = true
				explored_cells[cell] = true

func _physics_process(delta: float) -> void:
	if not exploration_enabled:
		return

	exploration_update_timer = maxf(
		exploration_update_timer - delta,
		0.0
	)

	if exploration_update_timer <= 0.0:
		get_visibility_polygon()

	if not debug_exploration:
		return

	exploration_debug_timer += delta

	if exploration_debug_timer >= 1.0:
		exploration_debug_timer = 0.0

		print(
			"Visible cells: ", visible_cells.size(),
			" | Explored cells: ", explored_cells.size()
		)
