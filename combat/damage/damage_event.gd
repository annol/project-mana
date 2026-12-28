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
# FACTION ATTRIBUTION
# ============================================================

## Faction membership captured at the time of the attack.
var instigator_faction_id: StringName = &""
var victim_faction_id: StringName = &""

## Whether the responsible attacker is known.
var has_known_instigator: bool = false

## Attacker's attitude towards the victim.
var instigator_relationship: FactionDefinition.Relationship = (
	FactionDefinition.Relationship.NEUTRAL
)

## Victim's attitude towards the attacker.
var victim_relationship: FactionDefinition.Relationship = (
	FactionDefinition.Relationship.NEUTRAL
)

## Whether the attack was directed towards a friendly target.
var is_friendly_fire: bool = false

## Whether the attack was directed towards a neutral target.
var is_neutral_attack: bool = false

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

	capture_faction_context(info, victim)

# ============================================================
# FACTION CONTEXT
# ============================================================

## Captures faction membership and directional relationships
## before damage or character reactions can alter them.
func capture_faction_context(
	info: DamageInfo,
	victim: Node
) -> void:
	has_known_instigator = is_instance_valid(
		info.instigator
	)

	var attacker_faction: FactionComponent
	var target_faction: FactionComponent

	if has_known_instigator:
		attacker_faction = FactionComponent.find_on(
			info.instigator
		)

	if is_instance_valid(victim):
		target_faction = FactionComponent.find_on(
			victim
		)

	if is_instance_valid(attacker_faction):
		instigator_faction_id = (
			attacker_faction.get_faction_id()
		)

		instigator_relationship = (
			attacker_faction.get_relationship_to(
				target_faction
			)
		)

	if is_instance_valid(target_faction):
		victim_faction_id = (
			target_faction.get_faction_id()
		)

		victim_relationship = (
			target_faction.get_relationship_to(
				attacker_faction
			)
		)

	# Self-damage and unattributed damage are classified
	# separately from interpersonal attacks.
	if not has_known_instigator:
		return

	if victim_id == 0 or is_self_damage:
		return

	is_friendly_fire = (
		instigator_relationship
		== FactionDefinition.Relationship.FRIENDLY
	)

	is_neutral_attack = (
		instigator_relationship
		== FactionDefinition.Relationship.NEUTRAL
	)
