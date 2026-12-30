extends SceneTree

## Standalone regression tests for learned spell ownership
## and independent character progression.


var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	var book = SpellbookComponent.new()
	var other_book = SpellbookComponent.new()

	var spell = load(
		"res://combat/spells/arcane_bolt/arcane_bolt.tres"
	) as SpellDefinition

	_check(
		book.get_spell_count() == 0,
		"New spellbook is empty"
	)

	_check(
		not book.learn_spell(null),
		"Missing spell rejected"
	)

	_check(
		not book.learn_spell(SpellDefinition.new()),
		"Invalid spell rejected"
	)

	_check(
		book.learn_spell(spell),
		"Valid spell learned"
	)

	_check(
		book.knows_spell(spell.spell_id),
		"Learned spell recognised"
	)

	_check(
		book.get_spell_count() == 1,
		"Correct learned spell count"
	)

	_check(
		not book.learn_spell(spell)
		and book.get_spell_count() == 1,
		"Duplicate spell rejected"
	)

	var learned = book.get_learned_spell(spell.spell_id)

	_check(
		learned.definition == spell,
		"Correct shared definition"
	)

	_check(
		learned.level == 1
		and learned.usage_xp == 0
		and learned.allocated_upgrades == 0,
		"Initial progression values"
	)

	_check(
		not other_book.knows_spell(spell.spell_id),
		"Independent spell ownership"
	)

	other_book.learn_spell(spell)

	learned.level = 3
	learned.usage_xp = 50

	var other_learned = other_book.get_learned_spell(
		spell.spell_id
	)

	_check(
		other_learned.level == 1
		and other_learned.usage_xp == 0,
		"Independent spell mastery"
	)

	_check(
		not book.knows_spell(&"unknown_spell"),
		"Unknown spell not recognised"
	)

	_check(
		book.get_learned_spell(&"unknown_spell") == null,
		"Unknown progression record returns null"
	)

	_check(
		book.get_spell_definition(spell.spell_id) == spell,
		"Learned definition lookup"
	)

	var second_spell = spell.duplicate() as SpellDefinition
	second_spell.spell_id = &"test_second_spell"

	book.learn_spell(second_spell)

	_check(
		book.get_spell_count() == 2,
		"Multiple learned spells supported"
	)

	_check(
		book.get_learned_spells().size() == 2,
		"Learned spell enumeration"
	)

	book.starting_spells.append(spell)
	book.initialise()

	_check(
		book.get_learned_spell(spell.spell_id).level == 3,
		"Initialisation preserves existing progression"
	)

	var starting_book = SpellbookComponent.new()

	starting_book.starting_spells.append(spell)
	starting_book.initialise()

	_check(
		starting_book.knows_spell(spell.spell_id),
		"Starting spells learned automatically"
	)

	starting_book.free()
	other_book.free()
	book.free()

	print(
		"Spellbook component regression: ",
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
