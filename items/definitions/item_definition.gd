extends Resource
class_name ItemDefinition

## Defines the shared configuration of an inventory item.
##
## Individual ownership, quantities and item-specific
## runtime state are managed independently.


# ============================================================
# ITEM CATEGORIES
# ============================================================

## General classification used for inventory organisation.
enum ItemType {
	MISCELLANEOUS,
	READABLE,
	CONSUMABLE,
	EQUIPMENT,
	MATERIAL,
	QUEST
}


# ============================================================
# ITEM IDENTITY
# ============================================================

@export_group("Identity")

## Stable identifier used by inventories and item references.
@export var item_id: StringName = &""

## Human-readable item name.
@export var display_name: String = ""

## Description displayed within the inventory.
@export_multiline var description: String = ""

## Optional inventory icon.
@export var icon: Texture2D

## General inventory classification.
@export var item_type: ItemType = ItemType.MISCELLANEOUS


# ============================================================
# INVENTORY CONFIGURATION
# ============================================================

@export_group("Inventory")

## Maximum number of identical items in a single stack.
@export_range(1, 99, 1, "or_greater")
var maximum_stack_size: int = 1


# ============================================================
# ITEM QUERIES
# ============================================================

## Determines whether identical items can be stacked.
func is_stackable() -> bool:
	return maximum_stack_size > 1


# ============================================================
# VALIDATION
# ============================================================

## Validates the shared item configuration.
func is_configuration_valid() -> bool:
	return (
		not String(item_id).strip_edges().is_empty()
		and not display_name.strip_edges().is_empty()
		and maximum_stack_size >= 1
	)
