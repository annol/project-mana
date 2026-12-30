extends SceneTree

## Verifies the integration of command knowledge,
## attunement and magical eligibility with the Player scene.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Defers execution until the scene tree is initialised.
func _initialize() -> void:
	call_deferred("run_tests")


## Executes the player magical progression regression suite.
func run_tests() -> void:
	print("\n=== Player Magical Progression Regression ===\n")

	var player_scene := load(
		"res://entities/player/player.tscn"
	) as PackedScene

	check(
		player_scene != null,
		"Player scene loaded"
	)

	if player_scene == null:
		quit(1)
		return

	var player = player_scene.instantiate()
	root.add_child(player)

	player.set_physics_process(false)

	check(
		player.components_ready,
		"Player component validation successful"
	)

	var knowledge := player.get_node_or_null(
		"CommandKnowledgeComponent"
	) as CommandKnowledgeComponent

	var attunement := player.get_node_or_null(
		"AttunementComponent"
	) as AttunementComponent

	check(
		is_instance_valid(knowledge),
		"Command knowledge component attached"
	)

	check(
		is_instance_valid(attunement),
		"Attunement component attached"
	)

	if not is_instance_valid(knowledge) \
	or not is_instance_valid(attunement):
		player.free()
		quit(1)
		return

	check(
		knowledge.get_discovered_count() == 0,
		"Player begins without command knowledge"
	)

	check(
		attunement.current_attunement == 0,
		"Player begins at zero attunement"
	)

	var spell: SpellDefinition = player.active_spell

	check(
		spell != null and spell.spell_id == &"arcane_bolt",
		"Existing starting spell preserved"
	)

	if spell == null:
		player.free()
		quit(1)
		return

	check(
		player.get_magical_eligibility(spell)
		== SpellEligibility.Status.UNDISCOVERED_COMMAND,
		"Arcane Bolt initially lacks command knowledge"
	)

	var sagitta := load(
		"res://combat/spells/commands/forms/sagitta.tres"
	) as CommandDefinition

	var vis := load(
		"res://combat/spells/commands/effects/vis.tres"
	) as CommandDefinition

	# Simulate reading the future Arcane Bolt scroll.
	check(
		knowledge.record_discovery(
			sagitta, &"test_arcane_bolt_scroll", 1
		),
		"Player discovers Sagitta"
	)

	check(
		knowledge.record_discovery(
			vis, &"test_arcane_bolt_scroll", 1
		),
		"Player discovers Vis"
	)

	check(
		player.get_magical_eligibility(spell)
		== SpellEligibility.Status.ELIGIBLE,
		"Arcane Bolt becomes magically eligible"
	)

	check(
		player.active_spell == spell,
		"Existing spell assignment unaffected"
	)

	player.free()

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
