extends SceneTree

## Regression tests for item definitions,
## inventory configuration and readable content.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the item definition regression suite.
func _initialize() -> void:
	print("\n=== Item Definition Regression ===\n")

	test_base_item()
	test_readable_item()
	test_scroll_resource()

	print("\n=== Results ===")
	print("Passed: ", passed)
	print("Failed: ", failed)

	quit(0 if failed == 0 else 1)


# ============================================================
# BASE ITEM TESTS
# ============================================================

## Verifies identity and inventory configuration.
func test_base_item() -> void:
	var item := ItemDefinition.new()

	check(
		not item.is_configuration_valid(),
		"Empty item rejected"
	)

	item.item_id = &"test_item"
	item.display_name = "Test Item"

	check(
		item.is_configuration_valid(),
		"Valid item accepted"
	)

	check(
		not item.is_stackable(),
		"Items are non-stackable by default"
	)

	item.maximum_stack_size = 20

	check(
		item.is_stackable(),
		"Stackable item recognised"
	)

	item.maximum_stack_size = 0

	check(
		not item.is_configuration_valid(),
		"Invalid stack size rejected"
	)

	item.maximum_stack_size = 1
	item.item_id = &""

	check(
		not item.is_configuration_valid(),
		"Missing item ID rejected"
	)

	item.item_id = &"test_item"
	item.display_name = ""

	check(
		not item.is_configuration_valid(),
		"Missing display name rejected"
	)


# ============================================================
# READABLE ITEM TESTS
# ============================================================

## Verifies specialised readable item configuration.
func test_readable_item() -> void:
	var item := ReadableItemDefinition.new()

	item.item_id = &"test_book"
	item.display_name = "Test Book"
	item.item_type = ItemDefinition.ItemType.READABLE

	check(
		not item.is_configuration_valid(),
		"Empty readable content rejected"
	)

	item.reading_title = "Magical Knowledge"
	item.reading_text = "Example readable content."

	check(
		item.is_configuration_valid(),
		"Valid readable item accepted"
	)

	item.item_type = ItemDefinition.ItemType.CONSUMABLE

	check(
		not item.is_configuration_valid(),
		"Incorrect readable category rejected"
	)

	item.item_type = ItemDefinition.ItemType.READABLE
	item.reading_text = "   "

	check(
		not item.is_configuration_valid(),
		"Whitespace-only content rejected"
	)


# ============================================================
# RESOURCE TESTS
# ============================================================

## Verifies the initial Arcane Bolt scroll resource.
func test_scroll_resource() -> void:
	var scroll := load(
		"res://items/readables/scrolls/arcane_bolt_scroll.tres"
	) as ReadableItemDefinition

	check(
		is_instance_valid(scroll),
		"Arcane Bolt scroll resource loaded"
	)

	if not is_instance_valid(scroll):
		return

	check(
		scroll.is_configuration_valid(),
		"Arcane Bolt scroll configuration valid"
	)

	check(
		scroll.item_id == &"arcane_bolt_scroll",
		"Scroll identifier correct"
	)

	check(
		scroll.reading_title == "Sagitta Vis",
		"Scroll reading title correct"
	)

	check(
		not scroll.is_stackable(),
		"Ancient scroll is non-stackable"
	)

	check(
		scroll is ItemDefinition,
		"Readable item inherits base item definition"
	)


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
