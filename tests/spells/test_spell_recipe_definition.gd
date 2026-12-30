extends SceneTree

## Regression tests for spell recipe composition,
## command ordering and spell definition integration.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the spell recipe regression suite.
func _initialize() -> void:
	print("\n=== Spell Recipe Regression ===\n")

	var sagitta := load(
		"res://combat/spells/commands/forms/sagitta.tres"
	) as CommandDefinition

	var vis := load(
		"res://combat/spells/commands/effects/vis.tres"
	) as CommandDefinition

	var ignis := load(
		"res://combat/spells/commands/effects/ignis.tres"
	) as CommandDefinition

	var arcane_bolt := load(
		"res://combat/spells/arcane_bolt/arcane_bolt.tres"
	) as SpellDefinition

	check(
		sagitta != null and vis != null and ignis != null,
		"Required command resources loaded"
	)

	check(
		arcane_bolt != null,
		"Arcane Bolt definition loaded"
	)

	if failed > 0:
		quit(1)
		return

	test_recipe_validation(sagitta, vis)
	test_command_requirements(sagitta, vis, ignis)
	test_spell_integration(arcane_bolt)

	print("\n=== Results ===")
	print("Passed: ", passed)
	print("Failed: ", failed)

	quit(0 if failed == 0 else 1)


# ============================================================
# RECIPE VALIDATION
# ============================================================

## Verifies that recipes contain valid commands,
## including at least one form and one effect.
func test_recipe_validation(
	sagitta: CommandDefinition,
	vis: CommandDefinition
) -> void:
	var recipe := SpellRecipeDefinition.new()

	check(
		not recipe.is_configuration_valid(),
		"Empty recipe rejected"
	)

	check(
		recipe.get_display_sequence() == "",
		"Invalid recipe has no display sequence"
	)

	check(
		recipe.get_required_attunement() == -1,
		"Invalid recipe has no valid attunement requirement"
	)

	recipe.commands.assign([sagitta])

	check(
		not recipe.is_configuration_valid(),
		"Recipe without effect rejected"
	)

	recipe.commands.assign([vis])

	check(
		not recipe.is_configuration_valid(),
		"Recipe without form rejected"
	)

	recipe.commands.assign([sagitta, vis, null])

	check(
		not recipe.is_configuration_valid(),
		"Missing command resource rejected"
	)

	recipe.commands.assign([
		sagitta,
		vis,
		CommandDefinition.new()
	])

	check(
		not recipe.is_configuration_valid(),
		"Invalid command definition rejected"
	)

	recipe.commands.assign([sagitta, vis])

	check(
		recipe.is_configuration_valid(),
		"Valid recipe accepted"
	)


# ============================================================
# COMMAND REQUIREMENTS
# ============================================================

## Verifies command ordering and minimum attunement.
func test_command_requirements(
	sagitta: CommandDefinition,
	vis: CommandDefinition,
	ignis: CommandDefinition
) -> void:
	var recipe := SpellRecipeDefinition.new()

	recipe.commands.assign([sagitta, vis])

	check(
		recipe.get_display_sequence() == "Sagitta Vis",
		"Arcane Bolt sequence correct"
	)

	check(
		recipe.get_required_attunement() == 0,
		"Arcane Bolt attunement requirement correct"
	)

	recipe.commands.assign([sagitta, ignis])

	check(
		recipe.is_configuration_valid(),
		"Fire Bolt recipe structurally valid"
	)

	check(
		recipe.get_display_sequence() == "Sagitta Ignis",
		"Fire Bolt sequence correct"
	)

	check(
		recipe.get_required_attunement() == 15,
		"Highest command attunement requirement retained"
	)

	recipe.commands.assign([ignis, sagitta])

	check(
		recipe.get_display_sequence() == "Ignis Sagitta",
		"Alternative command ordering preserved"
	)

	check(
		recipe.is_configuration_valid(),
		"Alternative ordering structurally accepted"
	)


# ============================================================
# SPELL INTEGRATION
# ============================================================

## Verifies recipe integration without changing the
## original shared spell resource.
func test_spell_integration(
	arcane_bolt: SpellDefinition
) -> void:
	check(
		arcane_bolt.recipe != null,
		"Arcane Bolt has assigned recipe"
	)

	check(
		arcane_bolt.recipe != null
		and arcane_bolt.recipe.get_display_sequence() == "Sagitta Vis",
		"Arcane Bolt recipe sequence correct"
	)

	check(
		arcane_bolt.is_configuration_valid(),
		"Arcane Bolt definition remains valid"
	)

	var temporary_spell := arcane_bolt.duplicate() as SpellDefinition

	temporary_spell.recipe = null

	check(
		temporary_spell.is_configuration_valid(),
		"Legacy recipe-free spell remains valid"
	)

	temporary_spell.recipe = SpellRecipeDefinition.new()

	check(
		not temporary_spell.is_configuration_valid(),
		"Spell with invalid recipe rejected"
	)

	temporary_spell.recipe = arcane_bolt.recipe

	check(
		temporary_spell.is_configuration_valid(),
		"Spell with valid recipe accepted"
	)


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
