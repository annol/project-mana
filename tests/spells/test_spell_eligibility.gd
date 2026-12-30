extends SceneTree

## Regression tests for combined command knowledge,
## attunement and spell recipe eligibility.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the magical eligibility regression suite.
func _initialize() -> void:
	print("\n=== Spell Eligibility Regression ===\n")

	var arcane_bolt := load(
		"res://combat/spells/arcane_bolt/arcane_bolt.tres"
	) as SpellDefinition

	var sagitta := load(
		"res://combat/spells/commands/forms/sagitta.tres"
	) as CommandDefinition

	var vis := load(
		"res://combat/spells/commands/effects/vis.tres"
	) as CommandDefinition

	var ignis := load(
		"res://combat/spells/commands/effects/ignis.tres"
	) as CommandDefinition

	var knowledge := CommandKnowledgeComponent.new()
	var attunement := AttunementComponent.new()

	var fire_recipe := SpellRecipeDefinition.new()
	fire_recipe.commands.assign([sagitta, ignis])

	check(
		SpellEligibility.evaluate_spell(
			null, knowledge, attunement
		) == SpellEligibility.Status.INVALID_DEFINITION,
		"Missing spell rejected"
	)

	check(
		SpellEligibility.evaluate_recipe(
			SpellRecipeDefinition.new(),
			knowledge,
			attunement
		) == SpellEligibility.Status.INVALID_DEFINITION,
		"Invalid recipe rejected"
	)

	check(
		SpellEligibility.evaluate_spell(
			arcane_bolt, null, attunement
		) == SpellEligibility.Status.MISSING_PROGRESSION,
		"Missing knowledge component rejected"
	)

	check(
		SpellEligibility.evaluate_spell(
			arcane_bolt, knowledge, null
		) == SpellEligibility.Status.MISSING_PROGRESSION,
		"Missing attunement component rejected"
	)

	check(
		SpellEligibility.evaluate_spell(
			arcane_bolt, knowledge, attunement
		) == SpellEligibility.Status.UNDISCOVERED_COMMAND,
		"Unknown commands prevent spell eligibility"
	)

	attunement.set_attunement(1000)

	check(
		not SpellEligibility.is_spell_eligible(
			arcane_bolt, knowledge, attunement
		),
		"High attunement cannot bypass discovery"
	)

	knowledge.record_discovery(sagitta, &"bolt_scroll", 1)

	check(
		not SpellEligibility.is_spell_eligible(
			arcane_bolt, knowledge, attunement
		),
		"Partial recipe knowledge remains insufficient"
	)

	knowledge.record_discovery(vis, &"force_reference", 0)

	check(
		SpellEligibility.evaluate_spell(
			arcane_bolt, knowledge, attunement
		) == SpellEligibility.Status.INSUFFICIENT_KNOWLEDGE,
		"Discovery without understanding blocks eligibility"
	)

	knowledge.record_discovery(vis, &"bolt_scroll", 1)
	attunement.set_attunement(0)

	check(
		SpellEligibility.is_spell_eligible(
			arcane_bolt, knowledge, attunement
		),
		"Arcane Bolt eligible at zero attunement"
	)

	check(
		SpellEligibility.evaluate_recipe(
			fire_recipe, knowledge, attunement
		) == SpellEligibility.Status.UNDISCOVERED_COMMAND,
		"Fire Bolt requires discovery of Ignis"
	)

	knowledge.record_discovery(ignis, &"fire_reference", 2)
	attunement.set_attunement(1000)

	check(
		SpellEligibility.evaluate_recipe(
			fire_recipe, knowledge, attunement
		) == SpellEligibility.Status.INSUFFICIENT_KNOWLEDGE,
		"Exceptional attunement cannot bypass knowledge"
	)

	knowledge.record_discovery(ignis, &"fire_study", 3)
	attunement.set_attunement(14)

	check(
		SpellEligibility.evaluate_recipe(
			fire_recipe, knowledge, attunement
		) == SpellEligibility.Status.INSUFFICIENT_ATTUNEMENT,
		"Under-attuned recipe remains locked"
	)

	check(
		SpellEligibility.evaluate_command(
			ignis, knowledge, attunement
		) == SpellEligibility.Status.INSUFFICIENT_ATTUNEMENT,
		"Individual command attunement restriction correct"
	)

	attunement.increase_attunement(1)

	check(
		SpellEligibility.evaluate_recipe(
			fire_recipe, knowledge, attunement
		) == SpellEligibility.Status.ELIGIBLE,
		"Fire Bolt eligible when all requirements met"
	)

	attunement.set_attunement(0)

	check(
		SpellEligibility.evaluate_recipe(
			fire_recipe, knowledge, attunement
		) == SpellEligibility.Status.INSUFFICIENT_ATTUNEMENT,
		"Reduced attunement locks recipe again"
	)

	check(
		SpellEligibility.is_spell_eligible(
			arcane_bolt, knowledge, attunement
		),
		"Basic spell remains eligible"
	)

	var temporary_spell := arcane_bolt.duplicate() as SpellDefinition
	temporary_spell.recipe = null

	check(
		SpellEligibility.evaluate_spell(
			temporary_spell, knowledge, attunement
		) == SpellEligibility.Status.MISSING_RECIPE,
		"Recipe-free spell fails magical eligibility"
	)

	var other_character := CommandKnowledgeComponent.new()

	check(
		not SpellEligibility.is_spell_eligible(
			arcane_bolt, other_character, attunement
		),
		"Eligibility remains character-specific"
	)

	var basic_command := CommandDefinition.new()
	basic_command.command_id = &"basic_test"
	basic_command.display_name = "Basic Test"
	basic_command.minimum_knowledge = 0
	basic_command.minimum_attunement = 0

	check(
		SpellEligibility.evaluate_command(
			basic_command, knowledge, attunement
		) == SpellEligibility.Status.UNDISCOVERED_COMMAND,
		"Zero requirements still require discovery"
	)

	knowledge.record_discovery(
		basic_command, &"basic_discovery"
	)

	check(
		SpellEligibility.evaluate_command(
			basic_command, knowledge, attunement
		) == SpellEligibility.Status.ELIGIBLE,
		"Discovered command with zero requirements eligible"
	)

	knowledge.free()
	attunement.free()
	other_character.free()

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
