extends RefCounted
class_name DamageEvent

## Records the outcome of a resolved damage event.
##
## Attribution is captured using instance identifiers
## and names so the record remains usable after its
## source or victim has been removed from the scene.

# ============================================================
# DAMAGE OUTCOMES
# ============================================================

enum BlockReason {
	NONE,
	SELF_DAMAGE_DISABLED,
	DAMAGE_TYPE_IMMUNITY,
	INVULNERABLE,
	ESSENTIAL_PROTECTION
}

## Reason why an incoming attack caused no damage.
var block_reason: BlockReason = BlockReason.NONE

## Whether the instigator and victim are the same character.
var is_self_damage: bool = false

## Whether the originating attack permits self-damage.
var self_damage_allowed: bool = false

# ============================================================
# ATTRIBUTION
# ============================================================

var source_id: int = 0
var source_name: String = ""

var instigator_id: int = 0
var instigator_name: String = ""

var victim_id: int = 0
var victim_name: String = ""

var ability_id: StringName = &""


# ============================================================
# DAMAGE INFORMATION
# ============================================================

var damage_type: DamageInfo.DamageType = (
	DamageInfo.DamageType.UNTYPED
)

## Incoming damage before target-specific modifiers.
var requested_damage: int = 0

## Damage remaining after mitigation.
var resolved_damage: int = 0

## Actual health lost, excluding overkill.
var actual_damage: int = 0

var health_before: int = 0
var health_after: int = 0

## Whether the attack caused the victim's death.
var lethal: bool = false

## Whether essential character protection prevented
## an otherwise lethal attack from causing death.
var lethal_prevented: bool = false

# ============================================================
# SPATIAL INFORMATION
# ============================================================

var attack_origin: Vector3 = Vector3.ZERO
var has_attack_origin: bool = false


# ============================================================
# INITIALISATION
# ============================================================

## Captures attack attribution before damage is applied.
func _init(
	info: DamageInfo,
	victim: Node
) -> void:
	requested_damage = info.amount
	damage_type = info.damage_type
	ability_id = info.ability_id

	attack_origin = info.attack_origin
	has_attack_origin = info.has_attack_origin

	if is_instance_valid(info.source):
		source_id = info.source.get_instance_id()
		source_name = str(info.source.name)

	if is_instance_valid(info.instigator):
		instigator_id = info.instigator.get_instance_id()
		instigator_name = str(info.instigator.name)

	if is_instance_valid(victim):
		victim_id = victim.get_instance_id()
		victim_name = str(victim.name)

	self_damage_allowed = info.allow_self_damage

	is_self_damage = (
		victim_id != 0
		and instigator_id == victim_id
	)
