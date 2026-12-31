extends SceneTree

## Regression tests for reading inventory items,
## discovering spells and acquiring command knowledge.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the item reading regression suite.
func _initialize() -> void:
	print("\n=== Item Reading Regression ===\n")

	var inventory := InventoryComponent.new()
	var knowledge := CommandKnowledgeComponent.new()
	var spellbook := SpellbookComponent.new()
	var attunement := AttunementComponent.new()

	var scroll := load(
		"res://items/readables/scrolls/arcane_bolt_scroll.tres"
	) as ReadableItemDefinition

	check(
		scroll != null and scroll.is_configuration_valid(),
		"Configured spell scroll valid"
	)

	if scroll == null or not scroll.is_configuration_valid():
		inventory.free()
		knowledge.free()
		spellbook.free()
		attunement.free()
		quit(1)
		return

	check(
		not ItemReadingService.read_item(
			inventory, 1, knowledge, spellbook
		),
		"Unowned document cannot be read"
	)

	check(
		inventory.add_item(scroll),
		"Scroll added to inventory"
	)

	var entry_id := inventory.get_entries()[0].entry_id

	check(
		spellbook.get_spell_count() == 0,
		"Collection alone does not discover a spell"
	)

	check(
		knowledge.get_discovered_count() == 0,
		"Collection alone does not grant knowledge"
	)

	check(
		ItemReadingService.read_item(
			inventory, entry_id, knowledge, spellbook
		),
		"Owned scroll successfully read"
	)

	check(
		spellbook.has_discovered_spell(&"arcane_bolt"),
		"Arcane Bolt recorded in Grimoire"
	)

	check(
		knowledge.has_discovered_command(&"sagitta"),
		"Sagitta discovered"
	)

	check(
		knowledge.has_discovered_command(&"vis"),
		"Vis discovered"
	)

	check(
		knowledge.get_knowledge_level(&"sagitta") == 1,
		"Sagitta knowledge granted"
	)

	check(
		knowledge.get_knowledge_level(&"vis") == 1,
		"Vis knowledge granted"
	)

	check(
		spellbook.is_spell_eligible(
			&"arcane_bolt", knowledge, attunement
		),
		"Arcane Bolt becomes magically eligible"
	)

	check(
		not inventory.has_item(&"arcane_bolt_scroll"),
		"Reading consumes the scroll"
	)

	check(
		not ItemReadingService.read_item(
			inventory, entry_id, knowledge, spellbook
		),
		"Consumed scroll cannot be reread"
	)

	check(
		knowledge.get_knowledge_level(&"sagitta") == 1
		and knowledge.get_knowledge_level(&"vis") == 1,
		"Attempted rereading grants no additional knowledge"
	)

	check(
		inventory.add_item(scroll),
		"Second physical scroll collected"
	)

	var second_entry_id := inventory.get_entries()[0].entry_id

	check(
		ItemReadingService.read_item(
			inventory, second_entry_id, knowledge, spellbook
		),
		"Second physical scroll can be read"
	)

	check(
		not inventory.has_item(&"arcane_bolt_scroll"),
		"Duplicate physical scroll is also consumed"
	)

	check(
		knowledge.get_knowledge_level(&"sagitta") == 1
		and knowledge.get_knowledge_level(&"vis") == 1,
		"Duplicate physical document grants no extra knowledge"
	)

	check(
		spellbook.get_spell_count() == 1,
		"Duplicate spell discoveries prevented"
	)

	var ordinary_letter := ReadableItemDefinition.new()

	ordinary_letter.item_id = &"test_letter"
	ordinary_letter.display_name = "Test Letter"
	ordinary_letter.item_type = ItemDefinition.ItemType.READABLE
	ordinary_letter.reading_title = "A Letter"
	ordinary_letter.reading_text = "An ordinary letter."

	check(
		inventory.add_item(ordinary_letter),
		"Ordinary readable document accepted"
	)

	var letter_id := inventory.get_entries()[0].entry_id

	check(
		ItemReadingService.read_item(
			inventory, letter_id, knowledge, spellbook
		),
		"Document without magical rewards can be read"
	)

	check(
		spellbook.get_spell_count() == 1
		and knowledge.get_discovered_count() == 2,
		"Ordinary letter grants no magical progression"
	)

	check(
		inventory.has_item(&"test_letter"),
		"Ordinary document retained after reading"
	)

	check(
		ItemReadingService.read_item(
			inventory, letter_id, knowledge, spellbook
		),
		"Non-consumable document can be reread"
	)

	inventory.free()
	knowledge.free()
	spellbook.free()
	attunement.free()

	print("\n=== Results ===")
	print("Passed: ", passed)
	print("Failed: ", failed)

	quit(0 if failed == 0 else 1)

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
