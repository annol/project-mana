extends RefCounted
class_name DiscoveredCommand

## Represents an individual character's knowledge of an
## arcane command.
##
## Multiple characters may reference the same command
## definition while maintaining independent progression.


# ============================================================
# COMMAND REFERENCE
# ============================================================

## Shared definition of the discovered command.
var definition: CommandDefinition


# ============================================================
# PROGRESSION
# ============================================================

## Current theoretical understanding of the command.
var knowledge_level: int = 0

## Experience gained through practical use of the command.
## Reserved for the command proficiency system.
var proficiency_xp: int = 0


# ============================================================
# DISCOVERY HISTORY
# ============================================================

## Unique sources that have contributed to this command.
## Prevents repeated discoveries from granting knowledge.
var discovery_sources: Array[StringName] = []


# ============================================================
# INITIALISATION
# ============================================================

## Creates a character-specific record of a command.
func _init(command: CommandDefinition) -> void:
	definition = command


# ============================================================
# KNOWLEDGE
# ============================================================

## Determines whether the character understands the command
## sufficiently to use it, independently of attunement.
func is_understood() -> bool:
	if not is_instance_valid(definition):
		return false

	return knowledge_level >= definition.minimum_knowledge
