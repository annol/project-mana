extends RefCounted
class_name InventoryEntry

## Represents an individual item or stack owned by
## a particular inventory.
##
## Runtime state is independent of the shared item
## definition.


# ============================================================
# ITEM IDENTITY
# ============================================================

## Unique entry identifier within the owning inventory.
var entry_id: int

## Shared configuration of the stored item.
var definition: ItemDefinition


# ============================================================
# RUNTIME STATE
# ============================================================

## Number of items contained within this entry.
var quantity: int = 1


# ============================================================
# INITIALISATION
# ============================================================

## Creates an independent inventory entry.
func _init(
	id: int,
	item_definition: ItemDefinition,
	item_quantity: int = 1
) -> void:
	entry_id = id
	definition = item_definition
	quantity = item_quantity


# ============================================================
# INVENTORY QUERIES
# ============================================================

## Returns the remaining capacity of this item stack.
func get_remaining_stack_capacity() -> int:
	if not is_instance_valid(definition):
		return 0

	return maxi(
		definition.maximum_stack_size - quantity,
		0
	)
