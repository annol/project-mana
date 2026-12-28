extends RefCounted
class_name DamageInfo

## Describes a single incoming damage event.
##
## Carries the damage amount, damage classification,
## attack attribution and origin independently of
## the entity receiving the damage.


# ============================================================
# DAMAGE TYPES
# ============================================================

enum DamageType {
	UNTYPED,
	PHYSICAL,
	ARCANE,
	FIRE,
	FROST,
	LIGHTNING,
	POISON
}


# ============================================================
# DAMAGE PROPERTIES
# ============================================================

## Incoming damage before target-specific mitigation.
var amount: int = 0

## Classification of the incoming damage.
var damage_type: DamageType = DamageType.UNTYPED

# ============================================================
# DAMAGE PERMISSIONS
# ============================================================

## Whether this attack is permitted to damage its instigator.
## Self-damage must be explicitly enabled by the attack.
var allow_self_damage: bool = false

# ============================================================
# DAMAGE ATTRIBUTION
# ============================================================

## Immediate object responsible for delivering damage,
## such as a projectile or environmental hazard.
var source: Node

## Character responsible for initiating the attack.
var instigator: Node

## Identifier of the spell, ability or other attack.
var ability_id: StringName = &""


# ============================================================
# SPATIAL INFORMATION
# ============================================================

## Position from which the attack originated.
var attack_origin: Vector3 = Vector3.ZERO

## Whether the attack has a known spatial origin.
var has_attack_origin: bool = false


# ============================================================
# INITIALISATION
# ============================================================

## Creates a damage event with the specified amount and type.
func _init(
	damage_amount: int = 0,
	type: DamageType = DamageType.UNTYPED
) -> void:
	amount = damage_amount
	damage_type = type
