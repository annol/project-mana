extends RefCounted
class_name LearnedSpell

## Represents an individual character's knowledge
## and mastery of a particular spell.
##
## Progression is independent of the shared spell definition.


# ============================================================
# SPELL MEMBERSHIP
# ============================================================

## Shared definition of the learned spell.
var definition: SpellDefinition


# ============================================================
# PROGRESSION STATE
# ============================================================

## Current spell mastery level.
var level: int = 1

## Experience earned through spell usage.
var usage_xp: int = 0

## Number of upgrades allocated to this spell.
var allocated_upgrades: int = 0


# ============================================================
# INITIALISATION
# ============================================================

## Creates an independent instance of a learned spell.
func _init(spell_definition: SpellDefinition) -> void:
	definition = spell_definition
