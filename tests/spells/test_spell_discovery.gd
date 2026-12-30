extends SceneTree

## Regression tests for spell discovery, automatic command
## registration and dynamic magical eligibility.


# ============================================================
# TEST STATE
# ============================================================

var passed: int = 0
var failed: int = 0


# ============================================================
# TEST RUNNER
# ============================================================

## Executes the spell discovery regression suite.
func _initialize() -> void:
	print("\n=== Spell Discovery Regression ===\n")

	var spellbook := SpellbookComponent.new()
	var knowledge := CommandKnowledgeComponent.new()
	var attunement := AttunementComponent.new()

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

	check(
		not spellbook.has_discovered_spell(&"arcane_bolt"),
		"Arcane Bolt initially undiscovered"
	)

	check(
		spellbook.discover_spell(arcane_bolt, knowledge),
		"Arcane Bolt discovery accepted"
	)

	check(
		spellbook.has_discovered_spell(&"arcane_bolt"),
		"Arcane Bolt recorded in spellbook"
	)

	check(
		knowledge.has_discovered_command(&"sagitta"),
		"Sagitta automatically discovered"
	)

	check(
		knowledge.has_discovered_command(&"vis"),
		"Vis automatically discovered"
	)

	check(
		knowledge.get_knowledge_level(&"sagitta") == 0,
		"Spell discovery grants no automatic knowledge"
	)

	check(
		not spellbook.is_spell_eligible(
			&"arcane_bolt", knowledge, attunement
		),
		"Discovered spell initially locked"
	)

	check(
		not spellbook.discover_spell(arcane_bolt, knowledge),
		"Repeated spell discovery ignored"
	)

	check(
		spellbook.get_spell_count() == 1,
		"Duplicate spell record prevented"
	)

	check(
		knowledge.record_discovery(
			sagitta, &"arcane_bolt_scroll", 1
		),
		"Discovered command can receive source knowledge"
	)

	check(
		knowledge.record_discovery(
			vis, &"arcane_bolt_scroll", 1
		),
		"Same scroll may teach multiple commands"
	)

	check(
		spellbook.is_spell_eligible(
			&"arcane_bolt", knowledge, attunement
		),
		"Spell unlocks automatically when requirements met"
	)

	# Create a temporary Fire Bolt definition for testing.
	# Its effect is not executed.
	var fire_bolt := arcane_bolt.duplicate() as SpellDefinition

	fire_bolt.spell_id = &"fire_bolt_test"
	fire_bolt.display_name = "Fire Bolt Test"
	fire_bolt.recipe = SpellRecipeDefinition.new()
	fire_bolt.recipe.commands.assign([sagitta, ignis])

	check(
		spellbook.discover_spell(fire_bolt, knowledge),
		"Advanced spell discovery accepted"
	)

	check(
		knowledge.has_discovered_command(&"ignis"),
		"Previously unknown Ignis command recorded"
	)

	check(
		knowledge.get_knowledge_level(&"sagitta") == 1,
		"Existing shared command knowledge preserved"
	)

	check(
		spellbook.get_discovered_spells().size() == 2,
		"Locked and eligible spells share the Grimoire"
	)

	check(
		not spellbook.is_spell_eligible(
			&"fire_bolt_test", knowledge, attunement
		),
		"Advanced spell remains locked"
	)

	knowledge.record_discovery(
		ignis, &"elemental_magic_training", 5
	)

	check(
		not spellbook.is_spell_eligible(
			&"fire_bolt_test", knowledge, attunement
		),
		"Knowledge alone cannot bypass attunement"
	)

	attunement.set_attunement(15)

	check(
		spellbook.is_spell_eligible(
			&"fire_bolt_test", knowledge, attunement
		),
		"Advanced spell unlocks at sufficient attunement"
	)

	attunement.set_attunement(0)

	check(
		not spellbook.is_spell_eligible(
			&"fire_bolt_test", knowledge, attunement
		),
		"Reduced attunement locks spell again"
	)

	check(
		spellbook.has_discovered_spell(&"fire_bolt_test"),
		"Locked spell remains recorded in Grimoire"
	)

	check(
		not spellbook.discover_spell(null, knowledge),
		"Invalid spell discovery rejected"
	)

	check(
		not spellbook.discover_spell(arcane_bolt, null),
		"Missing command knowledge component rejected"
	)

	var conflicting_spell := arcane_bolt.duplicate() as SpellDefinition

	check(
		not spellbook.discover_spell(
			conflicting_spell, knowledge
		),
		"Conflicting spell definition rejected"
	)

	check(
		spellbook.get_spell_count() == 2,
		"Invalid discoveries leave spellbook unchanged"
	)

	spellbook.free()
	knowledge.free()
	attunement.free()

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
