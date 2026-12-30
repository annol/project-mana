extends SceneTree

## Regression tests for inventory ownership, stacking,
## capacity, quantities and individual entry management.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0
var inventory_changes: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the inventory regression suite.
func _initialize() -> void:
	print("\n=== Inventory Regression ===\n")

	var inventory := InventoryComponent.new()
	inventory.slot_capacity = 3

	inventory.inventory_changed.connect(
		_on_inventory_changed
	)

	var potion := ItemDefinition.new()
	potion.item_id = &"test_potion"
	potion.display_name = "Test Potion"
	potion.item_type = ItemDefinition.ItemType.CONSUMABLE
	potion.maximum_stack_size = 5

	var scroll := load(
		"res://items/readables/scrolls/arcane_bolt_scroll.tres"
	) as ItemDefinition

	check(
		inventory.get_entry_count() == 0,
		"Inventory initially empty"
	)

	check(
		inventory.get_free_slot_count() == 3,
		"Configured capacity correct"
	)

	check(
		not inventory.add_item(null),
		"Missing item rejected"
	)

	check(
		not inventory.add_item(potion, 0),
		"Zero quantity rejected"
	)

	check(
		not inventory.add_item(potion, -1),
		"Negative quantity rejected"
	)

	check(
		not inventory.add_item(ItemDefinition.new()),
		"Invalid item definition rejected"
	)

	check(
		not inventory.add_item(potion, 16),
		"Excessive quantity rejected"
	)

	check(
		inventory.add_item(potion, 7),
		"Stackable items added"
	)

	check(
		inventory.get_entry_count() == 2,
		"Quantity split across two stacks"
	)

	check(
		inventory.get_item_quantity(&"test_potion") == 7,
		"Total quantity correct"
	)

	var entries := inventory.get_entries()
	var first_stack := entries[0]

	check(
		first_stack.quantity == 5
		and entries[1].quantity == 2,
		"Stack quantities correct"
	)

	check(
		inventory.add_item(potion, 3),
		"Existing stack filled"
	)

	check(
		inventory.get_entry_count() == 2,
		"Existing stack filled without new slot"
	)

	check(
		inventory.add_item(scroll),
		"Non-stackable scroll added"
	)

	var scroll_entry := inventory.get_entries()[2]
	var original_scroll_id := scroll_entry.entry_id

	check(
		inventory.get_free_slot_count() == 0,
		"Inventory capacity reached"
	)

	check(
		not inventory.add_item(scroll),
		"Full inventory rejects additional scroll"
	)

	check(
		inventory.remove_item(first_stack.entry_id, 2),
		"Partial stack removal accepted"
	)

	check(
		not inventory.add_item(potion, 3),
		"Addition rejected when entire quantity cannot fit"
	)

	check(
		inventory.get_item_quantity(&"test_potion") == 8,
		"Rejected addition leaves quantity unchanged"
	)

	check(
		inventory.add_item(potion, 2),
		"Items added to available stack capacity"
	)

	check(
		not inventory.remove_item(first_stack.entry_id, 6),
		"Excessive removal rejected"
	)

	check(
		not inventory.remove_item(-1),
		"Unknown inventory entry rejected"
	)

	check(
		not inventory.remove_item(first_stack.entry_id, 0),
		"Zero removal rejected"
	)

	check(
		inventory.remove_item(original_scroll_id),
		"Individual scroll removed"
	)

	check(
		inventory.get_entry(original_scroll_id) == null,
		"Empty inventory entry removed"
	)

	check(
		not inventory.add_item(scroll, 2),
		"Insufficient slots for non-stackable items"
	)

	check(
		inventory.add_item(scroll),
		"Freed inventory slot reusable"
	)

	check(
		inventory.get_entries()[2].entry_id != original_scroll_id,
		"Removed entry identifier is not reused"
	)

	var other_inventory := InventoryComponent.new()
	other_inventory.add_item(scroll)

	check(
		other_inventory.has_item(&"arcane_bolt_scroll")
		and inventory.get_item_quantity(&"arcane_bolt_scroll") == 1,
		"Item ownership independent between inventories"
	)

	var copied_entries := inventory.get_entries()
	copied_entries.clear()

	check(
		inventory.get_entry_count() == 3,
		"Returned array cannot clear internal inventory"
	)

	check(
		inventory_changes == 7,
		"Signals emitted only for successful modifications"
	)

	inventory.free()
	other_inventory.free()

	print("\n=== Results ===")
	print("Passed: ", passed)
	print("Failed: ", failed)

	quit(0 if failed == 0 else 1)


# ============================================================
# SIGNAL HANDLERS
# ============================================================

## Records successful inventory modifications.
func _on_inventory_changed() -> void:
	inventory_changes += 1


# ============================================================
# TEST UTILITIES
# ============================================================

## Records the outcome of an individual regression test.
func check(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("PASS: ", description)
	else:
		failed += 1
		push_error("FAIL: " + description)
