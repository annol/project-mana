extends Node3D
class_name VisibilityManager

## Centralises player line-of-sight queries, level exploration memory
## and timing metrics shared by the fog renderer and debug panel.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Vision")

## Player used as the origin of visibility queries.
@export var player: CharacterBody3D
## Number of evenly spaced rays used to build the visibility polygon.
@export var ray_count: int = 360
## Maximum horizontal visibility distance in metres.
@export var view_distance: float = 40.0
## Height of the visibility ray origin above the player.
@export var eye_height: float = 1.5
## Physics layers that obstruct player visibility.
@export_flags_3d_physics var vision_mask: int = 2

@export_group("Exploration")

## World-space size of each exploration grid cell in metres.
## Smaller cells improve fog boundary detail at increased cost
## to exploration processing and texture memory.
@export_range(0.1, 2.0, 0.05)
var exploration_cell_size: float = 0.25
## Prints visible and explored cell counts once per second.
@export var debug_exploration: bool = false
## Maximum scheduled exploration updates per second.
@export_range(1.0, 60.0, 1.0) var exploration_update_rate: float = 10.0
## Enables exploration memory; disable for the legacy sandbox.
@export var exploration_enabled: bool = true

## Skips redundant exploration calculations when the player
## remains stationary and vision-blocking geometry is unchanged.
@export var skip_stationary_updates: bool = true

## Minimum movement distance required to refresh exploration.
@export_range(0.0, 0.5, 0.01)
var exploration_movement_threshold: float = 0.05


# ============================================================
# RUNTIME STATE
# ============================================================

var exploration_update_timer: float = 0.0
var explored_cells: Dictionary = {}
var visible_cells: Dictionary = {}
var exploration_debug_timer: float = 0.0

# Exploration update tracking.
var last_exploration_position: Vector3
var has_exploration_sample: bool = false
var exploration_dirty: bool = true

## Revision number identifying the latest exploration update.
## Allows renderers to detect new visibility data efficiently.
var exploration_revision: int = 0


# ============================================================
# PERFORMANCE METRICS
# ============================================================

var polygon_time_ms: float = 0.0
var polygon_peak_ms: float = 0.0

var exploration_time_ms: float = 0.0
var exploration_peak_ms: float = 0.0

var visibility_total_time_ms: float = 0.0
var visibility_total_peak_ms: float = 0.0

var fog_texture_time_ms: float = 0.0
var fog_texture_peak_ms: float = 0.0

## Number of cells filled by the most recent scanline rasterisation.
var evaluated_cell_count: int = 0


# ============================================================
# VISIBILITY STATES
# ============================================================

enum VisibilityState { UNEXPLORED, EXPLORED, VISIBLE }


# ============================================================
# INITIALISATION
# ============================================================

## Registers this scene-local manager for visibility consumers.
func _ready() -> void:
	add_to_group("visibility_manager")


# ============================================================
# VISION QUERIES
# ============================================================

## Returns the world-space eye position of the assigned player.
func get_eye_position() -> Vector3:
	return player.global_position + Vector3.UP * eye_height

## Casts against configured vision blockers, ignoring the player and
## an optional target body. Returns the hit position or requested endpoint.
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

## Generates the player's visibility polygon using radial raycasts.
## Updates exploration memory at the configured update frequency.
## Records polygon and combined exploration processing times.
func get_visibility_polygon() -> PackedVector3Array:
	var points := PackedVector3Array()

	if not is_instance_valid(player):
		visible_cells.clear()
		return points

	var start_time: int = Time.get_ticks_usec()
	var origin: Vector3 = get_eye_position()

	for i in range(ray_count):
		var angle: float = TAU * float(i) / ray_count
		var direction := Vector3(cos(angle), 0, sin(angle))
		var target: Vector3 = origin + direction * view_distance

		points.append(cast_vision_ray(origin, target))

	# Measure polygon generation independently of exploration.
	polygon_time_ms = float(
		Time.get_ticks_usec() - start_time
	) / 1000.0

	polygon_peak_ms = maxf(
		polygon_peak_ms,
		polygon_time_ms
	)

	if exploration_enabled and exploration_update_timer <= 0.0:
		update_exploration(points)
		exploration_update_timer = 1.0 / exploration_update_rate

		# Record the combined cost of polygon generation
		# and exploration grid processing.
		visibility_total_time_ms = float(
			Time.get_ticks_usec() - start_time
		) / 1000.0

		visibility_total_peak_ms = maxf(
			visibility_total_peak_ms,
			visibility_total_time_ms
		)

	return points

## Tests the horizontal range and unobstructed line of sight to a point.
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


# ============================================================
# GRID COORDINATES
# ============================================================

## Converts world X/Z coordinates to a grid cell, including negative coordinates.
func world_to_cell(world_position: Vector3) -> Vector2i:
	return Vector2i(
		floori(world_position.x / exploration_cell_size),
		floori(world_position.z / exploration_cell_size)
	)

## Returns the world-space centre of a cell at ground height.
func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(
		(float(cell.x) + 0.5) * exploration_cell_size,
		0.0,
		(float(cell.y) + 0.5) * exploration_cell_size
	)

## Returns the current or remembered visibility state of a world position.
func get_visibility_state(world_position: Vector3) -> VisibilityState:
	var cell = world_to_cell(world_position)

	if visible_cells.has(cell):
		return VisibilityState.VISIBLE

	if explored_cells.has(cell):
		return VisibilityState.EXPLORED

	return VisibilityState.UNEXPLORED


# ============================================================
# EXPLORATION RASTERISATION
# ============================================================

## Updates exploration memory using scanline polygon rasterisation.
##
## Calculates polygon intersections for each horizontal grid row
## and fills the visible spans directly, avoiding individual
## point-in-polygon tests for every candidate cell.
func update_exploration(points: PackedVector3Array) -> void:
	var start_time: int = Time.get_ticks_usec()

	visible_cells.clear()
	evaluated_cell_count = 0

	if points.size() < 3:
		exploration_time_ms = 0.0
		return

	var polygon := PackedVector2Array()

	# Project the visibility polygon onto the horizontal plane.
	for point in points:
		polygon.append(Vector2(point.x, point.z))

	# Calculate the polygon's bounding rectangle.
	var bounds := Rect2(polygon[0], Vector2.ZERO)

	for point in polygon:
		bounds = bounds.expand(point)

	var min_cell: Vector2i = world_to_cell(
		Vector3(bounds.position.x, 0.0, bounds.position.y)
	)

	var max_cell: Vector2i = world_to_cell(
		Vector3(bounds.end.x, 0.0, bounds.end.y)
	)

	var polygon_size: int = polygon.size()

	# Process horizontal rows through the centres of grid cells.
	for z in range(min_cell.y, max_cell.y + 1):
		var scan_z: float = (
			float(z) + 0.5
		) * exploration_cell_size

		var intersections := PackedFloat64Array()

		# Find intersections between the scanline and polygon edges.
		for i in range(polygon_size):
			var a: Vector2 = polygon[i]
			var b: Vector2 = polygon[(i + 1) % polygon_size]

			# Use a half-open interval to avoid counting shared
			# polygon vertices twice.
			if (a.y > scan_z) == (b.y > scan_z):
				continue

			var fraction: float = (
				(scan_z - a.y) / (b.y - a.y)
			)

			var intersection_x: float = lerpf(
				a.x,
				b.x,
				fraction
			)

			intersections.append(intersection_x)

		intersections.sort()

		# Each pair describes a visible horizontal span.
		for i in range(0, intersections.size() - 1, 2):
			var left: float = intersections[i]
			var right: float = intersections[i + 1]

			# Convert the visible span into cell-centre coordinates.
			var start_x: int = ceili(
				left / exploration_cell_size - 0.5
			)

			var end_x: int = floori(
				right / exploration_cell_size - 0.5
			)

			start_x = maxi(start_x, min_cell.x)
			end_x = mini(end_x, max_cell.x)

			if end_x < start_x:
				continue

			# Fill only cells contained within the visible span.
			evaluated_cell_count += end_x - start_x + 1

			for x in range(start_x, end_x + 1):
				var cell := Vector2i(x, z)

				visible_cells[cell] = true
				explored_cells[cell] = true

	# Record the latest and peak exploration processing times.
	exploration_time_ms = float(
		Time.get_ticks_usec() - start_time
	) / 1000.0

	exploration_peak_ms = maxf(
		exploration_peak_ms,
		exploration_time_ms
	)

	# Notify consumers that fresh exploration data is available.
	exploration_revision += 1


# ============================================================
# EXPLORATION SCHEDULING
# ============================================================

## Schedules exploration updates while avoiding redundant
## calculations when the player and environment remain unchanged.
func _physics_process(delta: float) -> void:
	if not exploration_enabled:
		return

	exploration_update_timer = maxf(
		exploration_update_timer - delta,
		0.0
	)

	if exploration_update_timer <= 0.0:
		if should_update_exploration():
			get_visibility_polygon()

			last_exploration_position = player.global_position
			has_exploration_sample = true
			exploration_dirty = false
		else:
			exploration_update_timer = 1.0 / exploration_update_rate

	if not debug_exploration:
		return

	exploration_debug_timer += delta

	if exploration_debug_timer >= 1.0:
		exploration_debug_timer = 0.0

		print(
			"Visible cells: ", visible_cells.size(),
			" | Explored cells: ", explored_cells.size()
		)

## Determines whether exploration data requires refreshing.
##
## A refresh is required when the player moves sufficiently,
## the visibility environment changes or no previous sample exists.
func should_update_exploration() -> bool:
	if not is_instance_valid(player):
		return false

	if not has_exploration_sample or exploration_dirty:
		return true

	if not skip_stationary_updates:
		return true

	var movement_distance: float = player.global_position.distance_to(
		last_exploration_position
	)

	return movement_distance > exploration_movement_threshold

## Invalidates the current exploration data so that visibility
## is recalculated during the next scheduled update.
##
## Intended for doors, moving obstacles and other geometry
## changes that affect the player's line of sight.
func invalidate_exploration() -> void:
	exploration_dirty = true
