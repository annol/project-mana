extends Node3D
class_name ManaCrystal

## Environmental source of magical energy.
## Restores mana to nearby living characters based on
## their distance from the crystal.
##
## Mana-blocking materials interrupt energy transfer
## independently of physical collision and visibility.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Mana Restoration")

## Maximum distance at which the crystal can restore mana.
@export_range(0.1, 20.0, 0.1, "or_greater")
var recharge_radius: float = 3.0

## Distance within which the crystal operates at full strength.
@export_range(0.0, 20.0, 0.05)
var full_strength_radius: float = 0.75

## Maximum mana restored per second to each eligible character.
@export_range(0.0, 100.0, 0.5, "or_greater")
var maximum_recharge_rate: float = 20.0


@export_group("Magical Obstruction")

## Physics layers capable of blocking magical energy transfer.
## Defaults to Layer 3: ManaBlocker.
@export_flags_3d_physics var mana_blocker_mask: int = 4

## Height above the crystal origin used for obstruction checks.
@export var source_height: float = 0.75

## Height above the receiving character's origin.
@export var target_height: float = 1.0


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var recharge_area: Area3D = $RechargeArea

@onready var recharge_shape: CollisionShape3D = (
	$RechargeArea/CollisionShape3D
)

## Exploration visibility controller for the crystal.
@onready var crystal_visibility: VisibilityObject = (
	$MeshInstance3D
)

## Ambient magical energy particles.
@onready var ambient_particles: GPUParticles3D = (
	$MeshInstance3D/AmbientParticles
)

## Animated magical energy transfer effect.
@onready var transfer_particles: ManaTransferEffect = (
	$TransferParticles
)

# ============================================================
# RUNTIME STATE
# ============================================================

## Visible recipients of successful mana restoration.
var transfer_targets: Array[Vector3] = []

## Normalised recharge strengths for each visible recipient.
var transfer_strengths: Array[float] = []

# ============================================================
# INITIALISATION
# ============================================================

## Creates an independent collision shape using the
## configured recharge radius.
## Creates an independent collision shape using the
## configured recharge radius.
func _ready() -> void:
	var shape = CylinderShape3D.new()

	shape.radius = recharge_radius
	shape.height = 2.5

	recharge_shape.shape = shape


# ============================================================
# MANA RESTORATION
# ============================================================

## Updates crystal visuals, mana restoration and
## visible magical energy transfer.
func _physics_process(delta: float) -> void:
	update_ambient_visuals()

	transfer_targets.clear()
	transfer_strengths.clear()

	for body in recharge_area.get_overlapping_bodies():
		if not body is CharacterBody3D:
			continue

		restore_character_mana(body, delta)

	transfer_particles.update_streams(
		global_position + Vector3.UP * source_height,
		transfer_targets,
		transfer_strengths,
		delta
	)


## Validates a character and restores mana according to
## distance from the crystal.
## Validates a character and restores mana according to
## distance from the crystal.
func restore_character_mana(
	body: CharacterBody3D,
	delta: float
) -> void:
	var mana_component = body.get_node_or_null(
		"ManaComponent"
	) as ManaComponent

	if not is_instance_valid(mana_component):
		return

	var health_component = body.get_node_or_null(
		"HealthComponent"
	) as HealthComponent

	if is_instance_valid(health_component):
		if health_component.is_dead:
			return

	if mana_component.current_mana >= mana_component.max_mana:
		return

	var offset: Vector3 = body.global_position - global_position
	offset.y = 0.0

	var distance: float = offset.length()
	var recharge_rate: float = get_recharge_rate(distance)

	if recharge_rate <= 0.0:
		return

	if is_mana_transfer_blocked(body):
		return

	var restored: float = mana_component.absorb_mana(
		recharge_rate * delta
	)

	if restored > 0.0:
		register_visible_transfer(body, recharge_rate)


## Calculates the recharge rate using linear distance falloff.
## Characters within the inner radius receive full restoration.
## Restoration decreases to zero at the outer radius.
func get_recharge_rate(distance: float) -> float:
	if distance >= recharge_radius:
		return 0.0

	var inner_radius: float = clampf(
		full_strength_radius,
		0.0,
		maxf(recharge_radius - 0.01, 0.0)
	)

	if distance <= inner_radius:
		return maximum_recharge_rate

	var strength: float = 1.0 - (
		(distance - inner_radius)
		/ (recharge_radius - inner_radius)
	)

	return maximum_recharge_rate * clampf(
		strength,
		0.0,
		1.0
	)


# ============================================================
# MAGICAL OBSTRUCTION
# ============================================================

## Checks whether a mana-blocking material obstructs energy
## transfer between the crystal and the receiving character.
func is_mana_transfer_blocked(
	body: CharacterBody3D
) -> bool:
	var origin: Vector3 = (
		global_position + Vector3.UP * source_height
	)

	var target: Vector3 = (
		body.global_position + Vector3.UP * target_height
	)

	if origin.is_equal_approx(target):
		return false

	var query = PhysicsRayQueryParameters3D.create(
		origin,
		target
	)

	query.collision_mask = mana_blocker_mask
	query.exclude = [body.get_rid()]
	query.hit_from_inside = true

	var result = get_world_3d().direct_space_state.intersect_ray(
		query
	)

	return not result.is_empty()

# ============================================================
# VISUAL EFFECTS
# ============================================================

## Displays ambient magical energy only while the crystal
## is within the player's current line of sight.
func update_ambient_visuals() -> void:
	var should_emit: bool = (
		crystal_visibility.currently_visible
	)

	ambient_particles.emitting = should_emit
	ambient_particles.visible = should_emit

## Registers a successful transfer for rendering only
## when the crystal, recipient and direct transfer path
## are visually unobstructed.
func register_visible_transfer(
	body: CharacterBody3D,
	recharge_rate: float
) -> void:
	if not crystal_visibility.currently_visible:
		return

	var manager = crystal_visibility.visibility_manager

	if not is_instance_valid(manager):
		return

	var source: Vector3 = (
		global_position + Vector3.UP * source_height
	)

	var target: Vector3 = (
		body.global_position + Vector3.UP * target_height
	)

	if not manager.is_position_visible(target, body):
		return

	# Visual obstruction is independent of magical obstruction.
	if not source.is_equal_approx(target):
		var query = PhysicsRayQueryParameters3D.create(
			source,
			target
		)

		query.collision_mask = manager.vision_mask
		query.exclude = [body.get_rid()]

		var result = (
			get_world_3d().direct_space_state.intersect_ray(
				query
			)
		)

		if not result.is_empty():
			return

	transfer_targets.append(target)

	transfer_strengths.append(
		clampf(
			recharge_rate / maximum_recharge_rate,
			0.0,
			1.0
		)
	)
