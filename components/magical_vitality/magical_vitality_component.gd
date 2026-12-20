extends Node
class_name MagicalVitalityComponent

## Calculates magical effectiveness and physical exhaustion
## based on an entity's current mana proportion.
##
## Provides configurable multipliers without directly changing
## mana reserves, movement statistics or spell definitions.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Magical Strength")

## Minimum spell effectiveness when mana is fully depleted.
@export_range(0.0, 1.0, 0.05)
var minimum_spell_strength: float = 0.35


@export_group("Physical Exhaustion")

## Enables movement penalties when mana reserves are low.
@export var exhaustion_enabled: bool = true

## Mana proportion below which physical exhaustion begins.
@export_range(0.0, 1.0, 0.05)
var exhaustion_threshold: float = 0.30

## Minimum movement speed multiplier at complete exhaustion.
@export_range(0.0, 1.0, 0.05)
var minimum_movement_multiplier: float = 0.75


# ============================================================
# MAGICAL STRENGTH
# ============================================================

## Returns a spell effectiveness multiplier that scales
## continuously between minimum strength and full power.
func get_spell_strength(mana_ratio: float) -> float:
	var ratio: float = clampf(mana_ratio, 0.0, 1.0)

	return lerpf(
		minimum_spell_strength,
		1.0,
		ratio
	)


# ============================================================
# PHYSICAL EXHAUSTION
# ============================================================

## Returns a movement speed multiplier based on remaining mana.
## Movement is unaffected until the exhaustion threshold is reached.
func get_movement_multiplier(mana_ratio: float) -> float:
	if not exhaustion_enabled:
		return 1.0

	if exhaustion_threshold <= 0.0:
		return 1.0

	var ratio: float = clampf(mana_ratio, 0.0, 1.0)

	if ratio >= exhaustion_threshold:
		return 1.0

	var recovery_ratio: float = ratio / exhaustion_threshold

	return lerpf(
		minimum_movement_multiplier,
		1.0,
		recovery_ratio
	)
