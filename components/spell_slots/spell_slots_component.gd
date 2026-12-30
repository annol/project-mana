extends Node
class_name SpellSlotsComponent

## Manages a character's active spell set and selected slot.
##
## Slot assignments reference learned spell identifiers
## rather than owning spell definitions or mastery data.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when spell slot assignments change.
signal slots_changed

## Emitted when a different slot is selected.
signal selected_slot_changed(slot_index: int)


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Spell Slots")

## Maximum number of active spell slots.
@export_range(1, 10, 1)
var slot_count: int = 5

## Initial assignments, indexed by slot.
@export var starting_spell_ids: Array[StringName] = []


# ============================================================
# COMPONENT REFERENCES
# ============================================================

var _spellbook: SpellbookComponent


# ============================================================
# RUNTIME STATE
# ============================================================

## Empty identifiers represent unassigned slots.
var _slots: Array[StringName] = []

## Currently selected slot, using zero-based indexing.
var _selected_slot_index: int = 0


# ============================================================
# INITIALISATION
# ============================================================

## Creates the active spell set using the character's
## learned spells and configured starting assignments.
func initialise(spellbook: SpellbookComponent) -> void:
	_spellbook = spellbook

	_slots.clear()
	_slots.resize(clampi(slot_count, 1, 10))
	_slots.fill(&"")

	_selected_slot_index = 0

	for index in range(
		mini(starting_spell_ids.size(), _slots.size())
	):
		var spell_id = starting_spell_ids[index]

		if spell_id != &"":
			assign_spell(index, spell_id)

	slots_changed.emit()
	selected_slot_changed.emit(_selected_slot_index)


# ============================================================
# SLOT VALIDATION
# ============================================================

## Determines whether a slot index is within the active set.
func is_valid_slot(slot_index: int) -> bool:
	return slot_index >= 0 and slot_index < _slots.size()


# ============================================================
# SPELL ASSIGNMENT
# ============================================================

## Assigns a learned spell to the requested slot.
##
## Moving a spell clears any previous assignment
## to prevent duplicate entries within the active set.
func assign_spell(
	slot_index: int,
	spell_id: StringName
) -> bool:
	if not is_valid_slot(slot_index):
		return false

	if not is_instance_valid(_spellbook):
		return false

	if not _spellbook.knows_spell(spell_id):
		return false

	# Already assigned to the requested slot.
	if _slots[slot_index] == spell_id:
		return true

	# Remove the spell from its previous slot.
	var previous_slot = _slots.find(spell_id)

	if previous_slot >= 0:
		_slots[previous_slot] = &""

	_slots[slot_index] = spell_id

	slots_changed.emit()

	return true


## Removes the assignment from a slot without forgetting
## the spell or resetting its progression.
func clear_slot(slot_index: int) -> bool:
	if not is_valid_slot(slot_index):
		return false

	if _slots[slot_index] == &"":
		return true

	_slots[slot_index] = &""

	slots_changed.emit()

	return true


# ============================================================
# SLOT SELECTION
# ============================================================

## Selects a slot without executing its assigned spell.
func select_slot(slot_index: int) -> bool:
	if not is_valid_slot(slot_index):
		return false

	if _selected_slot_index == slot_index:
		return true

	_selected_slot_index = slot_index

	selected_slot_changed.emit(slot_index)

	return true


## Returns the currently selected slot index.
func get_selected_slot_index() -> int:
	return _selected_slot_index


# ============================================================
# SPELL SLOT QUERIES
# ============================================================

## Returns the number of available slots.
func get_slot_count() -> int:
	return _slots.size()


## Returns the spell identifier assigned to a slot.
func get_spell_id(slot_index: int) -> StringName:
	if not is_valid_slot(slot_index):
		return &""

	return _slots[slot_index]


## Returns the learned spell definition assigned to a slot.
func get_spell(slot_index: int) -> SpellDefinition:
	if not is_valid_slot(slot_index):
		return null

	if not is_instance_valid(_spellbook):
		return null

	return _spellbook.get_spell_definition(
		_slots[slot_index]
	)


## Returns the spell assigned to the selected slot.
func get_selected_spell() -> SpellDefinition:
	return get_spell(_selected_slot_index)
