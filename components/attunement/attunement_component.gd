extends Node
class_name AttunementComponent

## Manages a character's magical attunement.
##
## Attunement represents the character's ability to channel
## and wield increasingly advanced forms of magic.
##
## It is independent of mana reserves, command knowledge,
## command proficiency and spell mastery.


# ============================================================
# SIGNALS
# ============================================================

## Emitted whenever the character's attunement changes.
signal attunement_changed(
	previous_level: int,
	current_level: int
)


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Attunement")

## Initial magical attunement of the character.
@export_range(0, 100, 1, "or_greater")
var starting_attunement: int = 0


# ============================================================
# RUNTIME STATE
# ============================================================

## Current attunement owned by the component.
var _current_attunement: int = 0

## Read-only access to the character's current attunement.
var current_attunement: int:
	get:
		return _current_attunement


# ============================================================
# INITIALISATION
# ============================================================

## Initialises the character's configured attunement.
func _ready() -> void:
	set_attunement(starting_attunement)


# ============================================================
# PROGRESSION
# ============================================================

## Sets the character's attunement to a specific level.
##
## Intended for progression systems, character restoration
## and developer tools.
##
## Returns true if the attunement was changed.
func set_attunement(level: int) -> bool:
	if level < 0:
		return false

	if level == _current_attunement:
		return false

	var previous_level := _current_attunement

	_current_attunement = level

	attunement_changed.emit(
		previous_level,
		_current_attunement
	)

	return true


## Increases the character's attunement by a positive amount.
func increase_attunement(amount: int) -> bool:
	if amount <= 0:
		return false

	return set_attunement(
		_current_attunement + amount
	)


# ============================================================
# REQUIREMENT QUERIES
# ============================================================

## Determines whether the character satisfies a specified
## minimum attunement requirement.
func meets_requirement(required_attunement: int) -> bool:
	if required_attunement < 0:
		return false

	return _current_attunement >= required_attunement


## Determines whether the character meets an arcane
## command's minimum attunement requirement.
##
## Does not assess command knowledge, mana availability
## or spell compatibility.
func meets_command_requirement(
	command: CommandDefinition
) -> bool:
	if not is_instance_valid(command):
		return false

	if not command.is_configuration_valid():
		return false

	return meets_requirement(command.minimum_attunement)
