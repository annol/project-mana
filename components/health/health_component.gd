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

@export_group("Damage Protection")

## Prevents all incoming health damage.
@export var invulnerable: bool = false

## Prevents health damage from reducing health below one.
@export var essential: bool = false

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

## Applies positive damage while respecting character
## invulnerability and essential health protection.
## Returns actual health lost, excluding overkill.
func apply_damage(amount: int) -> int:
	if is_dead or amount <= 0 or invulnerable:
		return 0

	var minimum_health: int = 0

	if essential:
		minimum_health = 1

	var maximum_damage: int = maxi(
		_current_health - minimum_health,
		0
	)

	var actual_damage: int = mini(
		amount,
		maximum_damage
	)

	if actual_damage <= 0:
		return 0

	_current_health -= actual_damage

	var lethal: bool = is_dead

	health_changed.emit(
		_current_health,
		_max_health
	)

	if lethal:
		died.emit()

	return actual_damage

## Resolves incoming attacks, applying damage permissions,
## target protection and resistance before publishing the
## resulting combat event.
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

	# Validate self-damage permission.
	if event.is_self_damage and not info.allow_self_damage:
		event.block_reason = (
			DamageEvent.BlockReason.SELF_DAMAGE_DISABLED
		)

		damage_resolved.emit(event)
		return 0

	# Invulnerability prevents all incoming health damage.
	if invulnerable:
		event.block_reason = (
			DamageEvent.BlockReason.INVULNERABLE
		)

		damage_resolved.emit(event)
		return 0

	# Apply damage resistance and vulnerability.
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

	# Record whether essential protection prevents death.
	event.lethal_prevented = (
		essential
		and resolved_damage >= current_health
	)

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

	# An essential character already at minimum health
	# cannot receive any further health damage.
	if event.lethal_prevented and event.actual_damage == 0:
		event.block_reason = (
			DamageEvent.BlockReason.ESSENTIAL_PROTECTION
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
