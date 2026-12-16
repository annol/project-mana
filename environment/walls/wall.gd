@tool
extends StaticBody3D

## Configurable box wall that keeps its mesh and collision shape aligned.
## Geometry updates in the editor; exploration visibility is set up at runtime.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Dimensions")

## Wall length in metres along local X.
@export_range(0.1, 100.0, 0.1, "or_greater")
var length: float = 5.0:
	set(value):
		length = value
		update_geometry()

## Wall height in metres above its base.
@export_range(0.1, 20.0, 0.1, "or_greater")
var height: float = 3.0:
	set(value):
		height = value
		update_geometry()

## Wall thickness in metres along local Z.
@export_range(0.1, 20.0, 0.1, "or_greater")
var thickness: float = 0.4:
	set(value):
		thickness = value
		update_geometry()

@export_group("Visibility")

## Enables static discovery and dimming for this wall in gameplay.
@export var exploration_visibility: bool = false
## Brightness multiplier when the wall has been explored but is not visible.
@export_range(0.0, 1.0, 0.05) var explored_brightness: float = 0.35
## Target spacing in metres used to calculate the number of vision samples.
@export_range(0.5, 5.0, 0.1) var visibility_sample_spacing: float = 1.5
## Time in seconds between wall visibility checks.
@export_range(0.01, 1.0, 0.01) var visibility_update_interval: float = 0.1


# ============================================================
# INITIALISATION
# ============================================================

## Updates geometry, then configures or disables runtime wall visibility.
func _ready() -> void:
	update_geometry()

	if Engine.is_editor_hint():
		return

	if exploration_visibility:
		setup_visibility()
	else:
		$MeshInstance3D.set_physics_process(false)
		$MeshInstance3D.visible = true


# ============================================================
# GEOMETRY GENERATION
# ============================================================

## Rebuilds box geometry and collision dimensions while preserving the mesh
## material and keeping the bottom of the wall at its local origin.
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


# ============================================================
# ENVIRONMENTAL VISIBILITY
# ============================================================

## Configures the existing VisibilityObject child with the wall body,
## brightness and sample count based on wall dimensions.
func setup_visibility() -> void:
	var mesh_instance: Node3D = $MeshInstance3D
	var visibility_object := mesh_instance as VisibilityObject

	if visibility_object == null:
		push_error("Wall visibility script is missing: " + name)
		return

	visibility_object.target_body = self
	visibility_object.explored_brightness = explored_brightness

	visibility_object.visibility_samples = clampi(
		ceili(length / visibility_sample_spacing) + 1,
		3,
		21
	)

	visibility_object.sample_width = maxf(length - 0.2, 0.0)
	visibility_object.visibility_update_interval = visibility_update_interval
