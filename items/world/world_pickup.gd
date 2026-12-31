extends Area3D
class_name WorldPickup

## Represents an item or item stack that can be
## collected from the game world.
##
## Collection requires proximity, an unobstructed path
## and sufficient capacity in the collector's inventory.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Item")

## Shared definition of the collectible item.
@export var item_definition: ItemDefinition

## Quantity contained within this pickup.
@export_range(1, 100, 1, "or_greater")
var quantity: int = 1

@export_group("Interaction")

## Collision layers that physically obstruct collection.
@export_flags_3d_physics
var obstruction_mask: int = 1

@export_group("Pickup Shimmer")

## Enables an animated visual highlight on the pickup.
@export var shimmer_enabled: bool = true

## Colour of the pickup's emissive highlight.
@export var shimmer_colour: Color = Color("#ffd69b")

## Minimum emission intensity during the shimmer cycle.
@export_range(0.0, 2.0, 0.05, "or_greater")
var shimmer_min_energy: float = 0.05

## Maximum emission intensity during the shimmer cycle.
@export_range(0.0, 2.0, 0.05, "or_greater")
var shimmer_max_energy: float = 0.65

## Duration of one complete shimmer cycle in seconds.
@export_range(0.1, 10.0, 0.1)
var shimmer_period: float = 2.5

# ============================================================
# NODE REFERENCES
# ============================================================

## Visual representation of the collectible item.
@onready var pickup_mesh: MeshInstance3D = $MeshInstance3D

# ============================================================
# RUNTIME STATE
# ============================================================

## Prevents duplicate collection before the pickup is removed.
var _collected: bool = false

## Independent material used by this pickup's shimmer.
var _shimmer_material: StandardMaterial3D

## Current position within the shimmer animation cycle.
var _shimmer_phase: float = 0.0

# ============================================================
# INITIALISATION
# ============================================================

## Registers the pickup for player interaction.
func _ready() -> void:
	add_to_group("world_pickups")

	if not is_instance_valid(item_definition):
		push_warning("WorldPickup has no item definition.")

	initialise_shimmer()

# ============================================================
# PICKUP VISUALS
# ============================================================

## Creates an independent emissive material for this pickup.
##
## The original material is preserved to prevent changes
## affecting other pickups or shared mesh resources.
func initialise_shimmer() -> void:
	set_process(false)

	if not shimmer_enabled:
		return

	if not is_instance_valid(pickup_mesh):
		return

	if pickup_mesh.mesh == null:
		return

	var source_material := pickup_mesh.get_active_material(0)

	if source_material == null:
		_shimmer_material = StandardMaterial3D.new()

	elif source_material is StandardMaterial3D:
		_shimmer_material = (
			source_material.duplicate() as StandardMaterial3D
		)

	else:
		return

	_shimmer_material.emission_enabled = true
	_shimmer_material.emission = shimmer_colour
	_shimmer_material.emission_energy_multiplier = shimmer_min_energy

	pickup_mesh.material_override = _shimmer_material

	# Prevent the emissive material contributing to
	# global illumination.
	pickup_mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

	# Offset individual pickups so they do not pulse
	# in perfect synchronisation.
	_shimmer_phase = randf() * TAU

	pickup_mesh.visibility_changed.connect(
		update_shimmer_processing
	)

	update_shimmer_processing()


## Enables animation only when the pickup mesh is visible.
##
## The existing VisibilityObject controls whether the
## mesh is visible to the player.
func update_shimmer_processing() -> void:
	set_process(
		shimmer_enabled
		and is_instance_valid(_shimmer_material)
		and pickup_mesh.is_visible_in_tree()
	)


## Animates the pickup's emission using a smooth cycle.
func _process(delta: float) -> void:
	if not is_instance_valid(_shimmer_material):
		return

	_shimmer_phase = fposmod(
		_shimmer_phase
		+ delta * TAU / maxf(shimmer_period, 0.1),
		TAU
	)

	var pulse := (sin(_shimmer_phase) + 1.0) * 0.5

	_shimmer_material.emission_energy_multiplier = lerpf(
		shimmer_min_energy,
		shimmer_max_energy,
		pulse
	)

# ============================================================
# INTERACTION VALIDATION
# ============================================================

## Determines whether a character is close enough
## to interact with the pickup.
func is_in_reach(collector: CharacterBody3D) -> bool:
	if _collected or is_queued_for_deletion():
		return false

	if not is_instance_valid(collector):
		return false

	if not overlaps_body(collector):
		return false

	return has_clear_interaction_path(collector)


## Prevents collection through walls or other physical
## obstructions.
func has_clear_interaction_path(
	collector: CharacterBody3D
) -> bool:
	var origin := collector.global_position + Vector3.UP * 0.5
	var target := global_position + Vector3.UP * 0.2

	var query := PhysicsRayQueryParameters3D.create(
		origin,
		target,
		obstruction_mask
	)

	query.exclude = [collector.get_rid()]
	query.collide_with_areas = false

	var result := get_world_3d().direct_space_state.intersect_ray(
		query
	)

	return result.is_empty()


# ============================================================
# COLLECTION
# ============================================================

## Attempts to transfer the entire pickup into the
## collector's inventory.
##
## The world object is removed only after a successful
## inventory addition.
func try_collect(collector: CharacterBody3D) -> bool:
	if not is_in_reach(collector):
		return false

	if not is_instance_valid(item_definition):
		return false

	var inventory := collector.get_node_or_null(
		"InventoryComponent"
	) as InventoryComponent

	if not is_instance_valid(inventory):
		return false

	_collected = true

	if not inventory.add_item(item_definition, quantity):
		_collected = false

		print(
			"Unable to collect: ",
			item_definition.display_name
		)

		return false

	print(
		"Collected: ",
		item_definition.display_name,
		" | Quantity: ",
		quantity
	)

	print(
		"Inventory quantity: ",
		inventory.get_item_quantity(
			item_definition.item_id
		)
	)

	queue_free()

	return true
