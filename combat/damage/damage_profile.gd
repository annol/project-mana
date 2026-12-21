extends Resource
class_name DamageProfile

## Defines an entity's resistances, weaknesses and immunities.
##
## Positive values reduce incoming damage.
## Negative values increase incoming damage.
## A resistance of 100 grants complete immunity.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("General Resistance")

## Resistance to unclassified damage.
@export_range(-100.0, 100.0, 1.0)
var untyped_resistance: float = 0.0

## Resistance to weapons and physical attacks.
@export_range(-100.0, 100.0, 1.0)
var physical_resistance: float = 0.0


@export_group("Magical Resistance")

## Resistance to raw magical energy.
@export_range(-100.0, 100.0, 1.0)
var arcane_resistance: float = 0.0

## Resistance to fire and heat.
@export_range(-100.0, 100.0, 1.0)
var fire_resistance: float = 0.0

## Resistance to cold and freezing damage.
@export_range(-100.0, 100.0, 1.0)
var frost_resistance: float = 0.0

## Resistance to electrical damage.
@export_range(-100.0, 100.0, 1.0)
var lightning_resistance: float = 0.0

## Resistance to poison damage.
@export_range(-100.0, 100.0, 1.0)
var poison_resistance: float = 0.0


# ============================================================
# RESISTANCE QUERIES
# ============================================================

## Returns the configured resistance for a damage type.
func get_resistance(
	damage_type: DamageInfo.DamageType
) -> float:
	match damage_type:
		DamageInfo.DamageType.UNTYPED:
			return untyped_resistance

		DamageInfo.DamageType.PHYSICAL:
			return physical_resistance

		DamageInfo.DamageType.ARCANE:
			return arcane_resistance

		DamageInfo.DamageType.FIRE:
			return fire_resistance

		DamageInfo.DamageType.FROST:
			return frost_resistance

		DamageInfo.DamageType.LIGHTNING:
			return lightning_resistance

		DamageInfo.DamageType.POISON:
			return poison_resistance

	return 0.0


## Returns whether the entity is immune to a damage type.
func is_immune(
	damage_type: DamageInfo.DamageType
) -> bool:
	return get_resistance(damage_type) >= 100.0


# ============================================================
# DAMAGE CALCULATION
# ============================================================

## Calculates incoming damage after applying resistance
## or vulnerability without modifying the original event.
func calculate_damage(info: DamageInfo) -> int:
	if not is_instance_valid(info):
		return 0

	if info.amount <= 0:
		return 0

	var resistance: float = clampf(
		get_resistance(info.damage_type),
		-100.0,
		100.0
	)

	if resistance >= 100.0:
		return 0

	var multiplier: float = (
		1.0 - resistance / 100.0
	)

	return maxi(
		1,
		roundi(float(info.amount) * multiplier)
	)
