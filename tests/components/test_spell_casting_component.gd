extends SceneTree

## Standalone regression tests for reusable spell casting.


var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	var health = HealthComponent.new()
	var mana = ManaComponent.new()
	var vitality = MagicalVitalityComponent.new()
	var casting = SpellCastingComponent.new()

	var spell = load(
		"res://combat/spells/arcane_bolt/arcane_bolt.tres"
	) as SpellDefinition

	health.initialise(100)
	mana.initialise(100.0, 0.5, 3.0)

	_check(
		not casting.can_cast_spell(spell),
		"Uninitialised component blocks casting"
	)

	casting.initialise(health, mana, vitality)

	_check(
		casting.is_initialised(),
		"Component initialisation"
	)

	_check(
		is_instance_valid(spell)
		and spell.is_configuration_valid(),
		"Valid Arcane Bolt definition"
	)

	_check(
		not casting.can_cast_spell(null),
		"Missing spell rejected"
	)

	_check(
		not casting.can_cast_spell(SpellDefinition.new()),
		"Invalid spell rejected"
	)

	_check(
		casting.can_cast_spell(spell),
		"Innate spell available"
	)

	_check(
		is_equal_approx(casting.get_spell_strength(), 1.0),
		"Full mana provides full spell strength"
	)

	_check(
		casting.commit_cast(spell),
		"Successful casting commit"
	)

	_check(
		is_equal_approx(mana.current_mana, 90.0),
		"Correct mana consumption"
	)

	_check(
		casting.get_remaining_cooldown(spell.spell_id) > 0.0,
		"Cooldown applied"
	)

	_check(
		not casting.commit_cast(spell)
		and is_equal_approx(mana.current_mana, 90.0),
		"Cooldown prevents repeated consumption"
	)

	var second_spell = spell.duplicate() as SpellDefinition
	second_spell.spell_id = &"test_second_spell"

	_check(
		casting.can_cast_spell(second_spell),
		"Independent spell cooldowns"
	)

	casting.update_cooldowns(1.0)

	_check(
		casting.can_cast_spell(spell),
		"Expired cooldown permits casting"
	)

	mana.drain_mana(100.0)

	_check(
		is_equal_approx(casting.get_spell_strength(), 0.35),
		"Minimum spell strength at zero mana"
	)

	_check(
		casting.commit_cast(spell),
		"Innate casting at zero mana"
	)

	_check(
		is_equal_approx(mana.current_mana, 0.0),
		"Mana cannot become negative"
	)

	mana.update_regeneration(1.0)

	_check(
		is_equal_approx(mana.current_mana, 0.0),
		"Casting interrupts regeneration at zero mana"
	)

	var restricted_spell = spell.duplicate() as SpellDefinition
	restricted_spell.spell_id = &"test_restricted_spell"
	restricted_spell.is_innate = false

	_check(
		not casting.can_cast_spell(restricted_spell),
		"Restricted spell requires full mana cost"
	)

	var minimum_spell = spell.duplicate() as SpellDefinition
	minimum_spell.spell_id = &"test_minimum_spell"
	minimum_spell.minimum_mana = 5.0

	_check(
		not casting.can_cast_spell(minimum_spell),
		"Innate spell respects minimum mana"
	)

	mana.restore_mana(10.0)

	_check(
		casting.commit_cast(restricted_spell),
		"Restricted spell casts with sufficient mana"
	)

	health.apply_damage(100)

	_check(
		not casting.can_cast_spell(second_spell),
		"Dead characters cannot cast"
	)

	casting.free()
	vitality.free()
	mana.free()
	health.free()

	print(
		"Spell casting component regression: ",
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
