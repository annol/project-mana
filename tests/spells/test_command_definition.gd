extends SceneTree

## Regression tests for arcane command definitions
## and their initial resource configurations.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0

var registered_ids: Array[StringName] = []


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the command definition regression suite.
func _initialize() -> void:
	print("\n=== Command Definition Regression ===\n")

	test_validation()
	test_extended_requirements()

	test_resource(
		"res://combat/spells/commands/forms/sagitta.tres",
		&"sagitta",
		CommandDefinition.CommandType.FORM,
		1,
		0
	)

	test_resource(
		"res://combat/spells/commands/forms/ego.tres",
		&"ego",
		CommandDefinition.CommandType.FORM,
		1,
		0
	)

	test_resource(
		"res://combat/spells/commands/effects/vis.tres",
		&"vis",
		CommandDefinition.CommandType.EFFECT,
		1,
		0
	)

	test_resource(
		"res://combat/spells/commands/effects/sano.tres",
		&"sano",
		CommandDefinition.CommandType.EFFECT,
		3,
		0
	)

	test_resource(
		"res://combat/spells/commands/effects/ignis.tres",
		&"ignis",
		CommandDefinition.CommandType.EFFECT,
		5,
		15
	)

	print("\n=== Results ===")
	print("Passed: ", passed)
	print("Failed: ", failed)

	quit(0 if failed == 0 else 1)


# ============================================================
# VALIDATION TESTS
# ============================================================

## Verifies that incomplete or invalid definitions are rejected.
func test_validation() -> void:
	var command := CommandDefinition.new()

	check(
		not command.is_configuration_valid(),
		"Empty command rejected"
	)

	command.command_id = &"test"
	command.display_name = "Test"

	check(
		command.is_configuration_valid(),
		"Valid command accepted"
	)

	command.minimum_knowledge = -1

	check(
		not command.is_configuration_valid(),
		"Negative knowledge requirement rejected"
	)

	command.minimum_knowledge = 1
	command.minimum_attunement = -1

	check(
		not command.is_configuration_valid(),
		"Negative attunement requirement rejected"
	)

	command.minimum_attunement = 0
	command.command_id = &""

	check(
		not command.is_configuration_valid(),
		"Missing command ID rejected"
	)

	command.command_id = &"test"
	command.display_name = ""

	check(
		not command.is_configuration_valid(),
		"Missing display name rejected"
	)


## Verifies that exceptional magical requirements are supported.
func test_extended_requirements() -> void:
	var command := CommandDefinition.new()

	command.command_id = &"apotheosis_test"
	command.display_name = "Apotheosis Test"
	command.minimum_knowledge = 250
	command.minimum_attunement = 1000

	check(
		command.is_configuration_valid(),
		"Extended requirements accepted"
	)

	check(
		command.minimum_knowledge == 250,
		"Extended knowledge retained"
	)

	check(
		command.minimum_attunement == 1000,
		"Extended attunement retained"
	)


# ============================================================
# RESOURCE TESTS
# ============================================================

## Verifies the identity, type and requirements of a command.
func test_resource(
	path: String,
	expected_id: StringName,
	expected_type: CommandDefinition.CommandType,
	expected_knowledge: int,
	expected_attunement: int
) -> void:
	var command := load(path) as CommandDefinition

	check(
		is_instance_valid(command),
		"%s resource loads" % expected_id
	)

	if not is_instance_valid(command):
		return

	check(
		command.is_configuration_valid(),
		"%s configuration valid" % expected_id
	)

	check(
		command.command_id == expected_id,
		"%s ID correct" % expected_id
	)

	check(
		not registered_ids.has(command.command_id),
		"%s ID unique" % expected_id
	)

	registered_ids.append(command.command_id)

	check(
		command.command_type == expected_type,
		"%s command type correct" % expected_id
	)

	check(
		command.minimum_knowledge == expected_knowledge,
		"%s knowledge requirement correct" % expected_id
	)

	check(
		command.minimum_attunement == expected_attunement,
		"%s attunement requirement correct" % expected_id
	)


# ============================================================
# TEST UTILITIES
# ============================================================

## Records the outcome of an individual test.
func check(condition: bool, description: String) -> void:
	if condition:
		passed += 1
		print("PASS: ", description)
	else:
		failed += 1
		push_error("FAIL: " + description)
