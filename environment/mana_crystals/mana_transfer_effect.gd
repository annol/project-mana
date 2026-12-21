extends MultiMeshInstance3D
class_name ManaTransferEffect

## Renders animated magical energy travelling between
## a mana crystal and its receiving characters.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Appearance")

## Colour of the travelling magical energy.
@export var particle_colour: Color = Color("#80c7ff")

## Radius of each energy particle in metres.
@export var particle_radius: float = 0.045

## Maximum particles per receiving character.
@export_range(2, 32, 1)
var maximum_particles: int = 12

## Maximum height of the curved energy stream.
@export var arc_height: float = 0.35

@export_group("Animation")

## Number of complete stream journeys per second.
@export var travel_speed: float = 1.5


# ============================================================
# RUNTIME STATE
# ============================================================

var animation_phase: float = 0.0


# ============================================================
# INITIALISATION
# ============================================================

## Creates the shared particle mesh and rendering material.
func _ready() -> void:
	var particle_mesh = SphereMesh.new()
	particle_mesh.radius = particle_radius
	particle_mesh.height = particle_radius * 2.0
	particle_mesh.radial_segments = 8
	particle_mesh.rings = 4

	var particle_material = StandardMaterial3D.new()
	particle_material.shading_mode = (
		BaseMaterial3D.SHADING_MODE_UNSHADED
	)
	particle_material.albedo_color = particle_colour

	particle_mesh.material = particle_material

	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = particle_mesh

	cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)


# ============================================================
# STREAM ANIMATION
# ============================================================

## Updates the animated streams towards all eligible targets.
## Each target has an associated normalised recharge strength.
func update_streams(
	source: Vector3,
	targets: Array[Vector3],
	strengths: Array[float],
	delta: float
) -> void:
	animation_phase = fposmod(
		animation_phase + travel_speed * delta,
		1.0
	)

	var required_capacity: int = (
		targets.size() * maximum_particles
	)

	# Only expand the allocation when additional capacity
	# is required.
	if multimesh.instance_count < required_capacity:
		multimesh.instance_count = required_capacity

	var particle_index: int = 0

	for i in range(targets.size()):
		var strength: float = clampf(
			strengths[i], 0.0, 1.0
		)

		if strength <= 0.0:
			continue

		var particle_count: int = maxi(
			1,
			ceili(maximum_particles * strength)
		)

		for j in range(particle_count):
			var progress: float = fposmod(
				animation_phase
				+ float(j) / float(particle_count),
				1.0
			)

			var position: Vector3 = source.lerp(
				targets[i],
				progress
			)

			# Arc the energy upwards during its journey.
			position.y += sin(progress * PI) * arc_height

			var particle_transform = Transform3D(
				Basis.IDENTITY,
				to_local(position)
			)

			multimesh.set_instance_transform(
				particle_index,
				particle_transform
			)

			particle_index += 1

	multimesh.visible_instance_count = particle_index
