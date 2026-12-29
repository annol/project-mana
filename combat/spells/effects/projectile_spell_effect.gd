extends SpellEffectDefinition
class_name ProjectileSpellEffect

## Defines a spell effect that launches a magical projectile.


# ============================================================
# PROJECTILE CONFIGURATION
# ============================================================

@export_group("Projectile")

## Scene instantiated when the projectile is launched.
@export var projectile_scene: PackedScene

## Height above the caster at which the projectile spawns.
@export_range(0.0, 10.0, 0.1, "or_greater")
var cast_height: float = 1.2


# ============================================================
# DAMAGE CONFIGURATION
# ============================================================

@export_group("Damage")

## Damage before spell mastery and magical vitality modifiers.
@export_range(0, 10000, 1, "or_greater")
var base_damage: int = 25

## Damage classification used by the combat system.
@export var damage_type: DamageInfo.DamageType = (
	DamageInfo.DamageType.ARCANE
)

## Whether this effect is permitted to damage its caster.
@export var allow_self_damage: bool = false


# ============================================================
# VALIDATION
# ============================================================

## Determines whether the projectile effect is configured.
func is_configuration_valid() -> bool:
	return (
		is_instance_valid(projectile_scene)
		and cast_height >= 0.0
		and base_damage >= 0
	)
