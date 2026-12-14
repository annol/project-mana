extends MeshInstance3D

## Legacy two-state fog renderer retained for the original sandbox.
## Generates an opaque mesh between the visible polygon and outer radius.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Legacy Fog")

## Scene-local manager supplying the current visibility polygon.
@export var visibility_manager: VisibilityManager
## Outer radius of the fog mesh in metres.
@export var fog_distance: float = 60.0
## World-space Y coordinate of the fog surface.
@export var fog_height: float = 0.12


# ============================================================
# RUNTIME STATE
# ============================================================

var fog_mesh := ImmediateMesh.new()
var fog_material := StandardMaterial3D.new()


# ============================================================
# INITIALISATION
# ============================================================

## Initialises the runtime mesh and unshaded fog material.
func _ready() -> void:
	mesh = fog_mesh

	fog_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fog_material.albedo_color = Color(0.015, 0.015, 0.02)
	fog_material.cull_mode = BaseMaterial3D.CULL_DISABLED

	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ============================================================
# PROCESSING
# ============================================================

## Refreshes the legacy fog each physics tick when a manager is assigned.
func _physics_process(_delta: float) -> void:
	if not is_instance_valid(visibility_manager):
		return

	update_fog()


# ============================================================
# GEOMETRY GENERATION
# ============================================================

## Builds a ring of triangles between the visibility polygon and outer radius.
func update_fog() -> void:
	var visibility_points = visibility_manager.get_visibility_polygon()
	var point_count = visibility_points.size()

	if point_count < 3:
		return

	var origin = visibility_manager.get_eye_position()

	var inner_points: Array[Vector3] = []
	var outer_points: Array[Vector3] = []

	for i in range(point_count):
		var target = visibility_points[i]
		target.y = fog_height

		inner_points.append(to_local(target))

		var angle = TAU * float(i) / point_count
		var direction = Vector3(cos(angle), 0, sin(angle))

		var outer = origin + direction * fog_distance
		outer.y = fog_height

		outer_points.append(to_local(outer))

	fog_mesh.clear_surfaces()

	fog_mesh.surface_begin(
		Mesh.PRIMITIVE_TRIANGLES, fog_material
	)

	for i in range(point_count):
		var next = (i + 1) % point_count

		fog_mesh.surface_add_vertex(inner_points[i])
		fog_mesh.surface_add_vertex(outer_points[i])
		fog_mesh.surface_add_vertex(outer_points[next])

		fog_mesh.surface_add_vertex(inner_points[i])
		fog_mesh.surface_add_vertex(outer_points[next])
		fog_mesh.surface_add_vertex(inner_points[next])

	fog_mesh.surface_end()
