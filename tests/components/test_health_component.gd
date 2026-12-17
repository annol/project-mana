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
