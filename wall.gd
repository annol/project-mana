@tool
extends StaticBody3D

@export_range(0.1, 100.0, 0.1, "or_greater")
var length: float = 5.0:
	set(value):
		length = value
		update_geometry()

@export_range(0.1, 20.0, 0.1, "or_greater")
var height: float = 3.0:
	set(value):
		height = value
		update_geometry()

@export_range(0.1, 20.0, 0.1, "or_greater")
var thickness: float = 0.4:
	set(value):
		thickness = value
		update_geometry()


func _ready() -> void:
	update_geometry()


func update_geometry() -> void:
	if not is_node_ready():
		return

	var mesh_instance = $MeshInstance3D as MeshInstance3D
	var collision_shape = $CollisionShape3D as CollisionShape3D

	var dimensions = Vector3(length, height, thickness)

	var box_mesh = BoxMesh.new()
	box_mesh.size = dimensions

	if mesh_instance.mesh is BoxMesh:
		box_mesh.material = mesh_instance.mesh.material

	mesh_instance.mesh = box_mesh
	mesh_instance.position = Vector3(0.0, height / 2.0, 0.0)

	var box_shape = BoxShape3D.new()
	box_shape.size = dimensions

	collision_shape.shape = box_shape
	collision_shape.position = Vector3(0.0, height / 2.0, 0.0)
