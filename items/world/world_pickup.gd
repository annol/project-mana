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


# ============================================================
# RUNTIME STATE
# ============================================================

## Prevents duplicate collection before the pickup is removed.
var _collected: bool = false


# ============================================================
# INITIALISATION
# ============================================================

## Registers the pickup for player interaction.
func _ready() -> void:
	add_to_group("world_pickups")

	if not is_instance_valid(item_definition):
		push_warning("WorldPickup has no item definition.")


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
