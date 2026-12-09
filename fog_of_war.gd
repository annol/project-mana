extends MeshInstance3D

@export var player: CharacterBody3D
@export var ray_count: int = 360
@export var view_distance: float = 12.0
@export var fog_distance: float = 60.0
@export var eye_height: float = 1.5
@export var fog_height: float = 0.12
@export_flags_3d_physics var vision_mask: int = 2

var fog_mesh := ImmediateMesh.new()
var fog_material := StandardMaterial3D.new()

func _ready() -> void:
	mesh = fog_mesh

	fog_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fog_material.albedo_color = Color(0.015, 0.015, 0.02)
	fog_material.cull_mode = BaseMaterial3D.CULL_DISABLED

	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	update_fog()

func update_fog() -> void:
	var space_state = get_world_3d().direct_space_state
	var origin = player.global_position + Vector3.UP * eye_height

	var inner_points: Array[Vector3] = []
	var outer_points: Array[Vector3] = []

	for i in range(ray_count):
		var angle = TAU * float(i) / ray_count
		var direction = Vector3(cos(angle), 0, sin(angle))

		var target = origin + direction * view_distance

		var query = PhysicsRayQueryParameters3D.create(
			origin, target
		)

		query.exclude = [player.get_rid()]

		query.collision_mask = vision_mask
		
		var result = space_state.intersect_ray(query)

		if not result.is_empty():
			target = result["position"]

		target.y = fog_height
		inner_points.append(to_local(target))

		var outer = origin + direction * fog_distance
		outer.y = fog_height
		outer_points.append(to_local(outer))

	fog_mesh.clear_surfaces()
	fog_mesh.surface_begin(
		Mesh.PRIMITIVE_TRIANGLES, fog_material
	)

	for i in range(ray_count):
		var next = (i + 1) % ray_count

		fog_mesh.surface_add_vertex(inner_points[i])
		fog_mesh.surface_add_vertex(outer_points[i])
		fog_mesh.surface_add_vertex(outer_points[next])

		fog_mesh.surface_add_vertex(inner_points[i])
		fog_mesh.surface_add_vertex(outer_points[next])
		fog_mesh.surface_add_vertex(inner_points[next])

	fog_mesh.surface_end()
