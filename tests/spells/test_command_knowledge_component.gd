extends SceneTree

## Regression tests for character-specific command discovery
## and theoretical knowledge progression.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the command knowledge regression suite.
func _initialize() -> void:
	print("\n=== Command Knowledge Regression ===\n")

	var ignis := load(
		"res://combat/spells/commands/effects/ignis.tres"
	) as CommandDefinition

	var ego := load(
		"res://combat/spells/commands/forms/ego.tres"
	) as CommandDefinition

	var player := CommandKnowledgeComponent.new()
	var mage := CommandKnowledgeComponent.new()

	check(
		player.get_discovered_count() == 0,
		"Character begins without discovered commands"
	)

	check(
		not player.has_discovered_command(&"ignis"),
		"Ignis initially undiscovered"
	)

	check(
		not player.understands_command(&"ignis"),
		"Unknown command cannot be understood"
	)

	check(
		player.get_knowledge_level(&"ignis") == 0,
		"Unknown command has zero knowledge"
	)

	check(
		player.record_discovery(ignis, &"ancient_reference"),
		"Discovery without knowledge accepted"
	)

	check(
		player.has_discovered_command(&"ignis"),
		"Ignis recorded as discovered"
	)

	check(
		player.get_knowledge_level(&"ignis") == 0,
		"Discovery does not automatically grant knowledge"
	)

	check(
		not player.understands_command(&"ignis"),
		"Discovered command remains misunderstood"
	)

	check(
		player.record_discovery(ignis, &"fire_lore", 1),
		"Knowledge source accepted"
	)

	check(
		player.get_knowledge_level(&"ignis") == 1,
		"Knowledge increased correctly"
	)

	check(
		not player.record_discovery(ignis, &"fire_lore", 1),
		"Duplicate knowledge source rejected"
	)

	check(
		player.get_knowledge_level(&"ignis") == 1,
		"Duplicate discovery grants no knowledge"
	)

	check(
		player.record_discovery(ignis, &"elemental_study", 4),
		"Additional knowledge source accepted"
	)

	check(
		player.get_knowledge_level(&"ignis") == 5,
		"Knowledge accumulates across sources"
	)

	check(
		player.understands_command(&"ignis"),
		"Command understood at minimum knowledge"
	)

	check(
		player.has_discovery_source(&"ignis", &"fire_lore"),
		"Discovery source history retained"
	)

	check(
		not mage.has_discovered_command(&"ignis"),
		"Other character discovery remains independent"
	)

	check(
		mage.record_discovery(ignis, &"mage_training", 8),
		"Other character learns independently"
	)

	check(
		mage.get_knowledge_level(&"ignis") == 8,
		"Other character has independent knowledge"
	)

	check(
		player.get_knowledge_level(&"ignis") == 5,
		"Player knowledge is unaffected"
	)

	check(
		player.record_discovery(ego, &"fire_lore", 1),
		"Same source may teach a different command"
	)

	check(
		player.get_discovered_count() == 2,
		"Multiple discovered commands retained"
	)

	check(
		not player.record_discovery(ignis, &"invalid", -5),
		"Negative knowledge gain rejected"
	)

	check(
		not player.record_discovery(ignis, &"", 5),
		"Empty source ID rejected"
	)

	check(
		not player.record_discovery(null, &"invalid", 5),
		"Missing command definition rejected"
	)

	check(
		player.get_knowledge_level(&"ignis") == 5,
		"Invalid discoveries do not alter knowledge"
	)

	player.free()
	mage.free()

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
