extends SceneTree

## Standalone regression checks for the mana component.
## Verifies consumption, restoration, depletion and regeneration.

const Mana = preload(
	"res://components/mana/mana_component.gd"
)

var _passed: int = 0
var _failed: int = 0


## Runs the component checks and exits non-zero on failure.
func _initialize() -> void:
	var component = Mana.new()
	var other = Mana.new()

	var events: Array[Vector2] = []
	var depletions: Array[int] = []

	component.mana_changed.connect(
		func(current: float, maximum: float) -> void:
			events.append(Vector2(current, maximum))
	)

	component.mana_depleted.connect(
		func() -> void:
			depletions.append(1)
	)

	component.initialise(100.0, 5.0, 3.0)

	# Initialisation.
	_check(
		component.max_mana == 100.0
		and component.current_mana == 100.0,
		"Initial mana"
	)

	_check(
		not component.is_depleted
		and is_equal_approx(component.get_mana_ratio(), 1.0),
		"Full mana ratio"
	)

	_check(
		events.size() == 1
		and events[0] == Vector2(100.0, 100.0),
		"Initialisation signal"
	)

	# Mana consumption.
	_check(
		component.can_spend(50.0)
		and not component.can_spend(-1.0),
		"Mana affordability"
	)

	_check(
		not component.spend_mana(150.0)
		and component.current_mana == 100.0,
		"Reject unaffordable expenditure"
	)

	_check(
		component.spend_mana(25.0)
		and component.current_mana == 75.0
		and events.back() == Vector2(75.0, 100.0),
		"Successful mana expenditure"
	)

	_check(
		component.drain_mana(200.0) == 75.0
		and component.current_mana == 0.0,
		"Mana drain clamps to available reserve"
	)

	_check(
		component.is_depleted
		and depletions.size() == 1,
		"Mana depletion signal"
	)

	_check(
		component.drain_mana(10.0) == 0.0
		and depletions.size() == 1,
		"No repeated depletion signal"
	)

	# Mana restoration.
	_check(
		component.restore_mana(40.0) == 40.0
		and component.current_mana == 40.0
		and not component.is_depleted,
		"Mana restoration after depletion"
	)

	_check(
		component.restore_mana(100.0) == 60.0
		and component.current_mana == 100.0,
		"Restoration capped at maximum mana"
	)

	_check(
		component.restore_mana(-10.0) == 0.0
		and component.current_mana == 100.0,
		"Reject negative restoration"
	)

	var previous_count: int = events.size()

	_check(
		component.spend_mana(0.0)
		and component.current_mana == 100.0
		and events.size() == previous_count,
		"Zero-cost expenditure causes no change"
	)

	# Passive regeneration.
	component.initialise(100.0, 5.0, 3.0)
	component.spend_mana(40.0)
	component.update_regeneration(1.0)

	_check(
		component.current_mana == 60.0,
		"Regeneration delay prevents restoration"
	)

	component.update_regeneration(2.5)

	_check(
		is_equal_approx(component.current_mana, 62.5),
		"Regeneration resumes after delay expires"
	)

	# Regeneration modifiers.
	component.set_regeneration_multiplier(0.0)
	component.update_regeneration(2.0)

	_check(
		is_equal_approx(component.current_mana, 62.5),
		"Regeneration suppression"
	)

	component.set_regeneration_multiplier(2.0)
	component.update_regeneration(1.0)

	_check(
		is_equal_approx(component.current_mana, 72.5),
		"Increased regeneration multiplier"
	)

	component.initialise(100.0, 5.0, 0.0)
	component.spend_mana(50.0)
	component.update_regeneration(2.0)

	_check(
		is_equal_approx(component.current_mana, 60.0),
		"Immediate passive regeneration"
	)

	# Explicit regeneration delay interruption.
	component.initialise(100.0, 0.5, 3.0)
	component.drain_mana(100.0)
	component.update_regeneration(2.0)

	_check(
		component.current_mana == 0.0,
		"Exhausted mana respects regeneration delay"
	)

	component.restart_regeneration_delay()
	component.update_regeneration(2.0)

	_check(
		component.current_mana == 0.0,
		"Regeneration delay can restart at zero mana"
	)

	component.update_regeneration(2.0)

	_check(
		is_equal_approx(component.current_mana, 0.5),
		"Natural regeneration resumes after interruption"
	)

	component.restart_regeneration_delay()
	component.restore_mana(10.0)

	_check(
		is_equal_approx(component.current_mana, 10.5),
		"External restoration bypasses regeneration delay"
	)

	# Independent entity state.
	_check(
		other.current_mana == 100.0,
		"Independent entity mana"
	)

	# Invalid configuration protection.
	component.initialise(0.0, -5.0, -1.0)

	_check(
		component.max_mana == 1.0
		and component.current_mana == 1.0,
		"Positive maximum mana protection"
	)

	component.free()
	other.free()

	print(
		"Mana component regression: %d passed, %d failed."
		% [_passed, _failed]
	)

	quit(0 if _failed == 0 else 1)


## Records a check without terminating the remaining tests.
func _check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS: ", description)
	else:
		_failed += 1
		push_error("FAIL: " + description)
