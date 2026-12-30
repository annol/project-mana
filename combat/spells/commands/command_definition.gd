extends Resource
class_name CommandDefinition

## Defines the shared configuration of an arcane command.
##
## Character-specific discovery, knowledge, proficiency and
## progression are managed separately from this resource.


# ============================================================
# ENUMERATIONS
# ============================================================

## Determines the functional role of a command within a spell.
enum CommandType {
	FORM,
	EFFECT,
	MODIFIER
}

## Describes the classification of magical knowledge.
## Classification does not determine casting eligibility.
enum Classification {
	COMMON,
	UNCOMMON,
	RARE,
	LEGENDARY,
	FORBIDDEN,
	DIVINE
}


# ============================================================
# IDENTITY
# ============================================================

@export_group("Identity")

## Stable identifier used by spell recipes and progression.
@export var command_id: StringName = &""

## Arcane word displayed in the Grimoire.
@export var display_name: String = ""

## Short translation or interpretation of the command.
@export var gloss: String = ""

## Description of the command and its magical function.
@export_multiline var description: String = ""

## Optional symbol representing the command.
@export var icon: Texture2D


# ============================================================
# CLASSIFICATION
# ============================================================

@export_group("Classification")

## Functional role of the command within a spell recipe.
@export var command_type: CommandType = CommandType.EFFECT

## Magical discipline associated with this command.
@export var discipline: StringName = &""

## Classification of the magical knowledge.
@export var classification: Classification = Classification.COMMON


# ============================================================
# REQUIREMENTS
# ============================================================

@export_group("Requirements")

## Minimum command knowledge required to understand and use
## this command.
@export_range(0, 100, 1, "or_greater")
var minimum_knowledge: int = 1

## Minimum character attunement required to wield this command.
@export_range(0, 100, 1, "or_greater")
var minimum_attunement: int = 0


# ============================================================
# VALIDATION
# ============================================================

## Determines whether the command has a valid configuration.
##
## This validates the resource itself, not whether a specific
## character satisfies its knowledge or attunement requirements.
func is_configuration_valid() -> bool:
	return (
		not String(command_id).strip_edges().is_empty()
		and not display_name.strip_edges().is_empty()
		and minimum_knowledge >= 0
		and minimum_attunement >= 0
	)
