extends Node
class_name InventoryComponent

## Manages a collection of individually owned items
## and item stacks.
##
## Independent of inventory interfaces, world pickups,
## item effects and character-specific behaviour.


# ============================================================
# SIGNALS
# ============================================================

## Emitted whenever the contents of the inventory change.
signal inventory_changed


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Capacity")

## Maximum number of occupied inventory entries.
@export_range(1, 100, 1, "or_greater")
var slot_capacity: int = 24


# ============================================================
# RUNTIME STATE
# ============================================================

## Items and stacks currently stored by this inventory.
var _entries: Array[InventoryEntry] = []

## Identifier allocated to the next inventory entry.
var _next_entry_id: int = 1


# ============================================================
# INVENTORY QUERIES
# ============================================================

## Returns the number of occupied inventory slots.
func get_entry_count() -> int:
	return _entries.size()


## Returns the number of available inventory slots.
func get_free_slot_count() -> int:
	return maxi(
		slot_capacity - _entries.size(),
		0
	)


## Returns the contents of the inventory.
##
## The returned array is independent of the internal
## collection. Entries should be treated as read-only.
func get_entries() -> Array[InventoryEntry]:
	var entries: Array[InventoryEntry] = []

	entries.assign(_entries)

	return entries


## Returns an individual entry using its runtime ID.
func get_entry(entry_id: int) -> InventoryEntry:
	for entry in _entries:
		if entry.entry_id == entry_id:
			return entry

	return null


## Returns the total quantity of a particular item,
## including quantities spread across multiple stacks.
func get_item_quantity(item_id: StringName) -> int:
	var total: int = 0

	for entry in _entries:
		if entry.definition.item_id == item_id:
			total += entry.quantity

	return total


## Determines whether the inventory contains the
## requested quantity of an item.
func has_item(
	item_id: StringName,
	quantity: int = 1
) -> bool:
	if quantity <= 0:
		return false

	return get_item_quantity(item_id) >= quantity


# ============================================================
# CAPACITY VALIDATION
# ============================================================

## Determines whether an entire item quantity can fit
## within the inventory, including existing stacks.
func can_add_item(
	item: ItemDefinition,
	quantity: int = 1
) -> bool:
	if not is_instance_valid(item):
		return false

	if not item.is_configuration_valid():
		return false

	if quantity <= 0:
		return false

	var remaining := quantity

	for entry in _entries:
		if entry.definition.item_id != item.item_id:
			continue

		# Reject conflicting definitions using the same ID.
		if entry.definition != item:
			return false

		remaining -= mini(
			remaining,
			entry.get_remaining_stack_capacity()
		)

	var required_slots := ceili(
		float(remaining) / float(item.maximum_stack_size)
	)

	return required_slots <= get_free_slot_count()


# ============================================================
# ITEM ADDITION
# ============================================================

## Adds the requested item quantity to the inventory.
##
## Existing stacks are filled before creating new entries.
## The entire quantity must fit or nothing is added.
func add_item(
	item: ItemDefinition,
	quantity: int = 1
) -> bool:
	if not can_add_item(item, quantity):
		return false

	var remaining := quantity

	# Fill existing compatible stacks.
	for entry in _entries:
		if remaining <= 0:
			break

		if entry.definition != item:
			continue

		var added_quantity := mini(
			remaining,
			entry.get_remaining_stack_capacity()
		)

		entry.quantity += added_quantity
		remaining -= added_quantity

	# Create additional entries as required.
	while remaining > 0:
		var stack_quantity := mini(
			remaining,
			item.maximum_stack_size
		)

		var entry := InventoryEntry.new(
			_next_entry_id,
			item,
			stack_quantity
		)

		_next_entry_id += 1

		_entries.append(entry)
		remaining -= stack_quantity

	inventory_changed.emit()

	return true


# ============================================================
# ITEM REMOVAL
# ============================================================

## Removes a quantity from a specific inventory entry.
##
## Using entry IDs allows individual items with different
## runtime properties to be removed independently.
func remove_item(
	entry_id: int,
	quantity: int = 1
) -> bool:
	if quantity <= 0:
		return false

	var entry := get_entry(entry_id)

	if not is_instance_valid(entry):
		return false

	if quantity > entry.quantity:
		return false

	entry.quantity -= quantity

	# Remove the entry when its quantity reaches zero.
	if entry.quantity == 0:
		_entries.erase(entry)

	inventory_changed.emit()

	return true
