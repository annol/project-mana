extends SceneTree

## Standalone regression checks for the health component.
## Run from the project directory:
## godot --headless --path . --script res://tests/components/test_health_component.gd

const Health = preload("res://components/health/health_component.gd")

var _passed: int = 0
var _failed: int = 0


## Runs the component checks and exits non-zero on failure.
func _initialize() -> void:
	var component = Health.new()
	var other = Health.new()
	var events: Array[Vector2i] = []
	var deaths: Array[int] = []

	component.health_changed.connect(
		func(current: int, maximum: int) -> void:
			events.append(Vector2i(current, maximum))
	)
	component.died.connect(func() -> void: deaths.append(1))

	component.initialise(80)
	_check(component.max_health == 80 and component.current_health == 80, "Initial health")
	_check(not component.is_dead and is_equal_approx(component.get_health_ratio(), 1.0), "Alive and full ratio")
	_check(events == [Vector2i(80, 80)], "Initialisation signal")

	_check(component.apply_damage(25) == 25 and component.current_health == 55, "Damage")
	_check(events.back() == Vector2i(55, 80), "Damage signal values")
	_check(is_equal_approx(component.get_health_ratio(), 55.0 / 80.0), "Damage ratio")
	_check(other.current_health == 100, "Independent entity health")

	var previous_count: int = events.size()
	_check(component.apply_damage(0) == 0 and component.apply_damage(-5) == 0 and events.size() == previous_count, "Ignore invalid damage")

	_check(component.heal(10) == 10 and component.current_health == 65, "Healing")
	_check(component.heal(200) == 15 and component.current_health == 80, "Healing cap")

	previous_count = events.size()
	_check(component.heal(5) == 0 and component.heal(-10) == 0 and events.size() == previous_count, "Ignore invalid and redundant healing")

	_check(component.apply_damage(200) == 80 and component.current_health == 0, "Lethal damage and overkill")
	_check(component.is_dead and deaths.size() == 1 and events.back() == Vector2i(0, 80), "Death signal and health signal")

	previous_count = events.size()
	_check(component.apply_damage(10) == 0 and component.heal(10) == 0 and events.size() == previous_count and deaths.size() == 1, "No repeated death or implicit revival")

	component.initialise(0)
	_check(component.max_health == 1 and component.current_health == 1 and not component.is_dead, "Explicit reset and positive maximum")
	component.apply_damage(1)
	_check(deaths.size() == 2, "Death after explicit reset")

	# Structured damage information.
	component.initialise(100)

	var info = DamageInfo.new(
		25,
		DamageInfo.DamageType.ARCANE
	)

	_check(
		info.amount == 25
		and info.damage_type == DamageInfo.DamageType.ARCANE,
		"Structured damage initialisation"
	)

	info.source = other
	info.instigator = other
	info.ability_id = &"arcane_bolt"
	info.attack_origin = Vector3(5.0, 0.0, 3.0)
	info.has_attack_origin = true

	_check(
		info.source == other
		and info.instigator == other
		and info.ability_id == &"arcane_bolt"
		and info.has_attack_origin
		and info.attack_origin == Vector3(5.0, 0.0, 3.0),
		"Structured damage attribution"
	)

	_check(
		component.apply_damage_info(info) == 25
		and component.current_health == 75
		and events.back() == Vector2i(75, 100),
		"Apply structured damage"
	)

	_check(
		component.apply_damage_info(null) == 0
		and component.current_health == 75,
		"Reject missing damage information"
	)

	_check(
		component.apply_damage_info(DamageInfo.new(-10)) == 0
		and component.apply_damage_info(DamageInfo.new(0)) == 0
		and component.current_health == 75,
		"Reject invalid structured damage"
	)

	info.amount = 200

	_check(
		component.apply_damage_info(info) == 75
		and component.is_dead,
		"Structured lethal damage and overkill"
	)

	var death_count: int = deaths.size()

	_check(
		component.apply_damage_info(info) == 0
		and deaths.size() == death_count,
		"No repeated structured death"
	)

	component.initialise(100)

	_check(
		component.apply_damage(10) == 10
		and component.current_health == 90,
		"Legacy damage compatibility"
	)

	# Damage resistance profiles.
	component.initialise(100)

	var profile = DamageProfile.new()
	component.damage_profile = profile

	var elemental_damage = DamageInfo.new(
		20,
		DamageInfo.DamageType.ARCANE
	)

	_check(
		component.apply_damage_info(elemental_damage) == 20
		and component.current_health == 80,
		"Neutral resistance profile"
	)

	profile.arcane_resistance = 50.0

	_check(
		component.apply_damage_info(elemental_damage) == 10
		and component.current_health == 70,
		"Arcane damage resistance"
	)

	profile.frost_resistance = -50.0
	elemental_damage.damage_type = DamageInfo.DamageType.FROST

	_check(
		component.apply_damage_info(elemental_damage) == 30
		and component.current_health == 40,
		"Frost damage vulnerability"
	)

	profile.fire_resistance = 100.0
	elemental_damage.damage_type = DamageInfo.DamageType.FIRE

	previous_count = events.size()

	_check(
		component.apply_damage_info(elemental_damage) == 0
		and component.current_health == 40
		and events.size() == previous_count,
		"Fire damage immunity"
	)

	profile.arcane_resistance = 99.0
	elemental_damage.damage_type = DamageInfo.DamageType.ARCANE
	elemental_damage.amount = 1

	_check(
		component.apply_damage_info(elemental_damage) == 1
		and component.current_health == 39,
		"Minimum non-immune damage"
	)

	_check(
		elemental_damage.amount == 1,
		"Original damage event remains unchanged"
	)

	elemental_damage.damage_type = DamageInfo.DamageType.FROST
	elemental_damage.amount = 100

	_check(
		component.apply_damage_info(elemental_damage) == 39
		and component.is_dead,
		"Mitigated lethal damage clamps to health"
	)

	component.initialise(100)
	profile.untyped_resistance = 100.0

	_check(
		component.apply_damage_info(DamageInfo.new(10)) == 0
		and component.apply_damage(10) == 10
		and component.current_health == 90,
		"Direct health damage bypasses mitigation"
	)

	_check(
		component.heal(10) == 10
		and component.current_health == 100,
		"Healing unaffected by resistance"
	)

	component.free()
	other.free()

	print("Health component regression: %d passed, %d failed." % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


## Records a check without terminating the remaining tests.
func _check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS: ", description)
	else:
		_failed += 1
		push_error("FAIL: " + description)
