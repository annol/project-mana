extends MeshInstance3D

@export var visibility_manager: VisibilityManager
@export var fog_distance: float = 60.0
@export var fog_height: float = 0.12

var fog_mesh := ImmediateMesh.new()
var fog_material := StandardMaterial3D.new()

func _ready() -> void:
	mesh = fog_mesh

	fog_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fog_material.albedo_color = Color(0.015, 0.015, 0.02)
	fog_material.cull_mode = BaseMaterial3D.CULL_DISABLED

	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(visibility_manager):
		return

	update_fog()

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
