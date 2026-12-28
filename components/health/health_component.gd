extends Node
class_name HealthComponent

## Owns an entity's health state and applies bounded damage and healing.
## Entity-specific death behaviour remains the responsibility of its owner.


# ============================================================
# SIGNALS
# ============================================================

## Emitted after initialisation or a change to the current health.
signal health_changed(current: int, maximum: int)

## Emitted once when damage reduces health to zero.
signal died

## Emitted after a valid incoming attack has been resolved,
## including attacks that cause no damage due to immunity.
signal damage_resolved(event: DamageEvent)

# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Damage Mitigation")

## Optional resistance profile used when processing
## structured incoming damage.
@export var damage_profile: DamageProfile

# ============================================================
# RUNTIME STATE
# ============================================================

var _max_health: int = 100
var _current_health: int = 100

## Maximum health configured by the owning entity.
var max_health: int:
	get:
		return _max_health

## Current health, bounded between zero and maximum health.
var current_health: int:
	get:
		return _current_health

## True when health is depleted.
var is_dead: bool:
	get:
		return _current_health == 0


# ============================================================
# INITIALISATION
# ============================================================

## Configures maximum health and restores full health.
## Call when spawning or explicitly resetting an entity.
func initialise(maximum_health: int) -> void:
	_max_health = maxi(maximum_health, 1)
	_current_health = _max_health

	health_changed.emit(_current_health, _max_health)


# ============================================================
# DAMAGE AND HEALING
# ============================================================

## Applies positive damage to a living entity.
## Returns the actual damage dealt, excluding overkill.
func apply_damage(amount: int) -> int:
	if is_dead or amount <= 0:
		return 0

	var actual_damage: int = mini(amount, _current_health)
	_current_health -= actual_damage

	var lethal: bool = is_dead

	health_changed.emit(_current_health, _max_health)

	if lethal:
		died.emit()

	return actual_damage

## Resolves incoming damage, enforcing attack permissions
## before applying resistance and publishing combat events.
func apply_damage_info(info: DamageInfo) -> int:
	if not is_instance_valid(info):
		return 0

	if is_dead or info.amount <= 0:
		return 0

	var event = DamageEvent.new(
		info,
		get_parent()
	)

	event.health_before = current_health
	event.health_after = current_health

	# Self-damage requires explicit permission.
	if event.is_self_damage and not info.allow_self_damage:
		event.block_reason = (
			DamageEvent.BlockReason.SELF_DAMAGE_DISABLED
		)

		damage_resolved.emit(event)
		return 0

	# Apply target-specific damage mitigation.
	var resolved_damage: int = info.amount

	if is_instance_valid(damage_profile):
		resolved_damage = damage_profile.calculate_damage(
			info
		)

	event.resolved_damage = resolved_damage

	if resolved_damage <= 0:
		event.block_reason = (
			DamageEvent.BlockReason.DAMAGE_TYPE_IMMUNITY
		)

		damage_resolved.emit(event)
		return 0

	event.actual_damage = apply_damage(
		resolved_damage
	)

	event.health_after = (
		event.health_before - event.actual_damage
	)

	event.lethal = (
		event.health_before > 0
		and event.health_after == 0
	)

	damage_resolved.emit(event)

	return event.actual_damage

## Restores health to a living entity, without exceeding maximum health.
## Returns the actual health restored. Healing does not revive the dead.
func heal(amount: int) -> int:
	if is_dead or amount <= 0:
		return 0

	var actual_healing: int = mini(amount, _max_health - _current_health)

	if actual_healing == 0:
		return 0

	_current_health += actual_healing
	health_changed.emit(_current_health, _max_health)

	return actual_healing


## Returns the current proportion of health between zero and one.
func get_health_ratio() -> float:
	return float(_current_health) / float(_max_health)
