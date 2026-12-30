extends Resource
class_name SpellDefinition

## Defines the shared configuration of a learnable spell.
##
## Runtime cooldowns, mastery, experience and learned spell
## levels are managed separately for each character.


# ============================================================
# TARGETING MODES
# ============================================================

enum TargetMode {
	DIRECTIONAL,
	SELF
}


# ============================================================
# SPELL IDENTITY
# ============================================================

@export_group("Identity")

## Stable identifier used by spellbooks, progression
## and combat attribution.
@export var spell_id: StringName = &""

## Human-readable spell name.
@export var display_name: String = ""

## Description displayed in the spellbook.
@export_multiline var description: String = ""

## Optional icon displayed in spell slots and spellbooks.
@export var icon: Texture2D


# ============================================================
# CASTING CONFIGURATION
# ============================================================

@export_group("Casting")

## Determines how the spell selects its target.
@export var target_mode: TargetMode = TargetMode.DIRECTIONAL

## Base mana consumed when casting this spell.
@export_range(0.0, 1000.0, 0.1, "or_greater")
var mana_cost: float = 10.0

## Minimum mana reserves required to begin casting.
@export_range(0.0, 1000.0, 0.1, "or_greater")
var minimum_mana: float = 0.0

## Whether the spell can be cast without its full mana cost.
@export var is_innate: bool = false

## Base cooldown between successful casts.
@export_range(0.0, 60.0, 0.01, "or_greater")
var cooldown: float = 0.35

# ============================================================
# SPELL RECIPE
# ============================================================

@export_group("Recipe")

## Arcane command sequence used to construct this spell.
@export var recipe: SpellRecipeDefinition

# ============================================================
# SPELL EFFECT
# ============================================================

@export_group("Effect")

## Specialised effect configuration for this spell.
@export var effect: SpellEffectDefinition


# ============================================================
# VALIDATION
# ============================================================

## Validates the spell, its recipe and configured effect.
func is_configuration_valid() -> bool:
	return (
		spell_id != &""
		and not display_name.strip_edges().is_empty()
		and mana_cost >= 0.0
		and minimum_mana >= 0.0
		and cooldown >= 0.0
		and (
			recipe == null
			or recipe.is_configuration_valid()
		)
		and is_instance_valid(effect)
		and effect.is_configuration_valid()
	)
