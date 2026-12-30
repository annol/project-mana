extends SceneTree

## Regression tests for character attunement,
## progression and command requirements.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0

var recorded_levels: Array[int] = []


# ============================================================
# TEST RUNNER
# ============================================================

## Defers execution until the scene tree is initialised.
func _initialize() -> void:
	call_deferred("run_tests")


## Executes the attunement regression suite.
func run_tests() -> void:
	print("\n=== Attunement Regression ===\n")

	var ignis := load(
		"res://combat/spells/commands/effects/ignis.tres"
	) as CommandDefinition

	var player := AttunementComponent.new()
	var mage := AttunementComponent.new()

	mage.starting_attunement = 15

	root.add_child(player)
	root.add_child(mage)

	player.attunement_changed.connect(
		_on_attunement_changed
	)

	check(
		player.current_attunement == 0,
		"Default attunement initialised"
	)

	check(
		mage.current_attunement == 15,
		"Configured attunement initialised"
	)

	check(
		player.meets_requirement(0),
		"Zero requirement satisfied"
	)

	check(
		not player.meets_requirement(1),
		"Insufficient attunement rejected"
	)

	check(
		not player.meets_requirement(-1),
		"Negative requirement rejected"
	)

	check(
		not player.meets_command_requirement(ignis),
		"Player does not meet Ignis requirement"
	)

	check(
		mage.meets_command_requirement(ignis),
		"Mage satisfies Ignis requirement"
	)

	check(
		not player.meets_command_requirement(null),
		"Missing command definition rejected"
	)

	check(
		not player.meets_command_requirement(
			CommandDefinition.new()
		),
		"Invalid command definition rejected"
	)

	check(
		player.set_attunement(14),
		"Attunement changed successfully"
	)

	check(
		player.current_attunement == 14,
		"Current attunement updated"
	)

	check(
		not player.meets_command_requirement(ignis),
		"Attunement below minimum rejected"
	)

	check(
		player.increase_attunement(1),
		"Attunement increase accepted"
	)

	check(
		player.meets_command_requirement(ignis),
		"Exact minimum requirement accepted"
	)

	check(
		not player.increase_attunement(0),
		"Zero increase rejected"
	)

	check(
		not player.increase_attunement(-5),
		"Negative increase rejected"
	)

	check(
		not player.set_attunement(-1),
		"Negative attunement rejected"
	)

	check(
		player.current_attunement == 15,
		"Invalid changes do not alter attunement"
	)

	check(
		not player.set_attunement(15),
		"Unchanged attunement ignored"
	)

	check(
		recorded_levels == [14, 15],
		"Signals emitted only for actual changes"
	)

	check(
		player.set_attunement(1000),
		"Exceptional attunement level accepted"
	)

	check(
		player.meets_requirement(1000),
		"Exceptional requirement satisfied"
	)

	check(
		mage.current_attunement == 15,
		"Character attunement remains independent"
	)

	check(
		player.set_attunement(0),
		"Attunement can be reduced"
	)

	check(
		not player.meets_command_requirement(ignis),
		"Eligibility lost when attunement falls"
	)

	check(
		recorded_levels == [14, 15, 1000, 0],
		"Attunement change history correct"
	)

	player.free()
	mage.free()

	print("\n=== Results ===")
	print("Passed: ", passed)
	print("Failed: ", failed)

	quit(0 if failed == 0 else 1)


# ============================================================
# SIGNAL HANDLERS
# ============================================================

## Records attunement changes for signal regression tests.
func _on_attunement_changed(
	_previous_level: int,
	current_level: int
) -> void:
	recorded_levels.append(current_level)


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
