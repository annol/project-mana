extends Resource
class_name CommandKnowledgeReward

## Defines a command knowledge contribution granted
## by a source of magical information.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Knowledge Reward")

## Arcane command affected by this knowledge source.
@export var command: CommandDefinition

## Amount of knowledge granted.
##
## Zero reveals the command without teaching the
## character how to use it.
@export_range(0, 100, 1, "or_greater")
var knowledge_gain: int = 0


# ============================================================
# VALIDATION
# ============================================================

## Validates the command and its knowledge contribution.
func is_configuration_valid() -> bool:
	return (
		is_instance_valid(command)
		and command.is_configuration_valid()
		and knowledge_gain >= 0
	)
