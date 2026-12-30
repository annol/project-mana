extends SceneTree

## Standalone regression tests for active spell assignments.


var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	var book = SpellbookComponent.new()
	var slots = SpellSlotsComponent.new()

	var spell = load(
		"res://combat/spells/arcane_bolt/arcane_bolt.tres"
	) as SpellDefinition

	book.learn_spell(spell)

	slots.starting_spell_ids.append(spell.spell_id)
	slots.initialise(book)

	_check(
		slots.get_slot_count() == 5,
		"Default slot count"
	)

	_check(
		slots.get_selected_slot_index() == 0,
		"First slot selected by default"
	)

	_check(
		slots.get_spell_id(0) == spell.spell_id,
		"Starting spell assigned"
	)

	_check(
		slots.get_selected_spell() == spell,
		"Selected spell resolved"
	)

	_check(
		slots.get_spell(1) == null,
		"Unassigned slot remains empty"
	)

	_check(
		not slots.assign_spell(1, &"unknown_spell"),
		"Unlearned spell rejected"
	)

	_check(
		not slots.assign_spell(-1, spell.spell_id),
		"Negative slot index rejected"
	)

	_check(
		not slots.assign_spell(5, spell.spell_id),
		"Out-of-range assignment rejected"
	)

	_check(
		slots.assign_spell(2, spell.spell_id),
		"Spell moved to another slot"
	)

	_check(
		slots.get_spell(0) == null,
		"Previous assignment cleared"
	)

	_check(
		slots.get_spell(2) == spell,
		"New assignment resolved"
	)

	_check(
		slots.select_slot(2)
		and slots.get_selected_spell() == spell,
		"Slot selection works"
	)

	_check(
		not slots.select_slot(10),
		"Invalid selection rejected"
	)

	var learned = book.get_learned_spell(spell.spell_id)
	learned.level = 3
	learned.usage_xp = 50

	_check(
		slots.clear_slot(2),
		"Assigned slot cleared"
	)

	_check(
		book.knows_spell(spell.spell_id),
		"Clearing a slot does not forget the spell"
	)

	_check(
		learned.level == 3 and learned.usage_xp == 50,
		"Clearing a slot preserves mastery"
	)

	_check(
		slots.get_selected_spell() == null,
		"Empty selected slot returns null"
	)

	var second_spell = spell.duplicate() as SpellDefinition
	second_spell.spell_id = &"test_second_spell"

	book.learn_spell(second_spell)

	slots.assign_spell(0, spell.spell_id)
	slots.assign_spell(1, second_spell.spell_id)

	_check(
		slots.get_spell(0) == spell
		and slots.get_spell(1) == second_spell,
		"Multiple spell assignments supported"
	)

	slots.free()
	book.free()

	print(
		"Spell slots component regression: ",
		_passed, " passed, ",
		_failed, " failed."
	)

	quit(1 if _failed > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS: ", description)
	else:
		_failed += 1
		push_error("FAIL: " + description)
