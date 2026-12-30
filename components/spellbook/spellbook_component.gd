extends Node
class_name SpellbookComponent

## Manages a character's learned spells and their
## individual progression records.
##
## Independent of casting input, active spell slots
## and spell acquisition methods.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when the character learns a new spell.
signal spell_learned(spell_id: StringName)

## Emitted when the spellbook's contents change.
signal spellbook_changed


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Starting Spells")

## Spells automatically learned when the character
## is first initialised.
@export var starting_spells: Array[SpellDefinition] = []


# ============================================================
# RUNTIME STATE
# ============================================================

## Learned spells indexed by their stable identifiers.
var _learned_spells: Dictionary[StringName, LearnedSpell] = {}


# ============================================================
# INITIALISATION
# ============================================================

## Teaches the character their configured starting spells.
## Repeated initialisation does not reset existing mastery.
func initialise() -> void:
	for spell in starting_spells:
		learn_spell(spell)


# ============================================================
# SPELL ACQUISITION
# ============================================================

## Teaches a valid spell that the character does not
## already know.
## Returns true when a new spell is learned.
func learn_spell(spell: SpellDefinition) -> bool:
	if not is_instance_valid(spell):
		return false

	if not spell.is_configuration_valid():
		return false

	if knows_spell(spell.spell_id):
		return false

	var learned_spell = LearnedSpell.new(spell)

	_learned_spells[spell.spell_id] = learned_spell

	spell_learned.emit(spell.spell_id)
	spellbook_changed.emit()

	return true


# ============================================================
# SPELLBOOK QUERIES
# ============================================================

## Determines whether the character knows a spell.
func knows_spell(spell_id: StringName) -> bool:
	return _learned_spells.has(spell_id)


## Returns the character-specific progression record
## for a learned spell.
func get_learned_spell(spell_id: StringName) -> LearnedSpell:
	return _learned_spells.get(spell_id)


## Returns the shared definition of a learned spell.
func get_spell_definition(
	spell_id: StringName
) -> SpellDefinition:
	var learned_spell = get_learned_spell(spell_id)

	if learned_spell == null:
		return null

	return learned_spell.definition


## Returns all spells currently known by the character.
func get_learned_spells() -> Array[LearnedSpell]:
	var spells: Array[LearnedSpell] = []

	for learned_spell in _learned_spells.values():
		spells.append(learned_spell)

	return spells


## Returns the total number of learned spells.
func get_spell_count() -> int:
	return _learned_spells.size()
