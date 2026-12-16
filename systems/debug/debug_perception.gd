extends MeshInstance3D

## Generates development-only visualisations of an enemy's
## directional vision and proximity detection boundaries.
##
## Geometry is generated from the enemy's perception settings
## and does not participate in physics or detection calculations.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Appearance")

## Colour of the directional vision cone outline.
@export var vision_colour: Color = Color("#E5BB54")

## Colour of the proximity detection circle.
@export var proximity_colour: Color = Color("#ED6868")

## Height above the enemy's origin at which outlines are drawn.
## Prevents overlapping with the floor and fog plane.
@export var display_height: float = 0.18

## Number of segments used to approximate curved boundaries.
@export_range(12, 128, 1)
var segment_count: int = 64


# ============================================================
# RUNTIME STATE
# ============================================================

var debug_mesh := ImmediateMesh.new()
var debug_material := StandardMaterial3D.new()


# ============================================================
# INITIALISATION
# ============================================================

## Initialises the reusable mesh and its unshaded material.
func _ready() -> void:
	mesh = debug_mesh

	debug_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	debug_material.vertex_color_use_as_albedo = true

	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ============================================================
# GEOMETRY GENERATION
# ============================================================

## Generates perception outlines using the supplied enemy
## detection distance, field of view and proximity range.
func build_perception(
	detection_range: float,
	field_of_view: float,
	proximity_range: float
) -> void:
	debug_mesh.clear_surfaces()

	debug_mesh.surface_begin(
		Mesh.PRIMITIVE_LINES,
		debug_material
	)

	draw_vision_cone(detection_range, field_of_view)

	draw_proximity_circle(
		minf(proximity_range, detection_range)
	)

	debug_mesh.surface_end()


## Draws the directional vision boundary along the negative
## local Z axis, matching Godot's forward direction.
func draw_vision_cone(
	distance: float,
	field_of_view: float
) -> void:
	var half_angle: float = deg_to_rad(field_of_view / 2.0)

	var origin := Vector3(0.0, display_height, 0.0)

	var previous_point: Vector3 = get_arc_point(
		-half_angle,
		distance
	)

	# Draw the opening edge of the vision cone.
	if field_of_view < 360.0:
		draw_line(origin, previous_point, vision_colour)

	# Draw the curved outer detection boundary.
	for i in range(1, segment_count + 1):
		var fraction: float = float(i) / segment_count

		var angle: float = lerpf(
			-half_angle,
			half_angle,
			fraction
		)

		var next_point: Vector3 = get_arc_point(
			angle,
			distance
		)

		draw_line(previous_point, next_point, vision_colour)

		previous_point = next_point

	# Draw the closing edge of the vision cone.
	if field_of_view < 360.0:
		draw_line(previous_point, origin, vision_colour)


## Draws the circular omnidirectional proximity boundary.
func draw_proximity_circle(radius: float) -> void:
	for i in range(segment_count):
		var start_angle: float = TAU * float(i) / segment_count
		var end_angle: float = TAU * float(i + 1) / segment_count

		draw_line(
			get_arc_point(start_angle, radius),
			get_arc_point(end_angle, radius),
			proximity_colour
		)


## Converts an angle and radius into a local-space position,
## using the negative Z axis as the forward direction.
func get_arc_point(angle: float, radius: float) -> Vector3:
	return Vector3(
		sin(angle) * radius,
		display_height,
		-cos(angle) * radius
	)


## Adds a coloured line segment to the active mesh surface.
func draw_line(
	start: Vector3,
	end: Vector3,
	colour: Color
) -> void:
	debug_mesh.surface_set_color(colour)
	debug_mesh.surface_add_vertex(start)

	debug_mesh.surface_set_color(colour)
	debug_mesh.surface_add_vertex(end)
