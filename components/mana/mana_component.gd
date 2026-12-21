extends Node
class_name ManaComponent

## Owns an entity's mana reserves, consumption, restoration
## and passive regeneration.
##
## Spell availability and magical vitality calculations are
## handled by separate gameplay systems.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when current mana changes or is initialised.
signal mana_changed(current: float, maximum: float)

## Emitted when mana becomes fully depleted.
signal mana_depleted

## Emitted when magical energy is successfully absorbed
## from an external source.
signal mana_absorbed(amount: float)

# ============================================================
# RUNTIME STATE
# ============================================================

var _max_mana: float = 100.0
var _current_mana: float = 100.0
var _regeneration_rate: float = 5.0
var _regeneration_delay: float = 0.0
var _regeneration_timer: float = 0.0
var _regeneration_multiplier: float = 1.0


## Maximum mana capacity.
var max_mana: float:
	get:
		return _max_mana


## Current available mana.
var current_mana: float:
	get:
		return _current_mana


## Whether the entity has exhausted its mana reserves.
var is_depleted: bool:
	get:
		return _current_mana <= 0.0


# ============================================================
# INITIALISATION
# ============================================================

## Configures mana capacity, passive regeneration and the
## regeneration delay following mana consumption.
## Restores mana to its maximum upon initialisation.
func initialise(
	maximum_mana: float,
	regeneration_rate: float = 5.0,
	regeneration_delay: float = 0.0
) -> void:
	_max_mana = maxf(maximum_mana, 1.0)
	_current_mana = _max_mana

	_regeneration_rate = maxf(regeneration_rate, 0.0)
	_regeneration_delay = maxf(regeneration_delay, 0.0)
	_regeneration_timer = 0.0
	_regeneration_multiplier = 1.0

	mana_changed.emit(_current_mana, _max_mana)


# ============================================================
# MANA CONSUMPTION
# ============================================================

## Returns whether the entity can afford the full mana cost.
func can_spend(amount: float) -> bool:
	return amount >= 0.0 and _current_mana >= amount


## Attempts to consume the full requested mana amount.
## Returns false without consuming mana if unaffordable.
func spend_mana(amount: float) -> bool:
	if not can_spend(amount):
		return false

	drain_mana(amount)

	return true


## Removes up to the requested amount of available mana.
## Returns the actual amount consumed.
func drain_mana(amount: float) -> float:
	if amount <= 0.0 or is_depleted:
		return 0.0

	var actual_drain: float = minf(amount, _current_mana)

	_current_mana = maxf(
		_current_mana - actual_drain,
		0.0
	)

	restart_regeneration_delay()

	var depleted: bool = is_depleted

	mana_changed.emit(_current_mana, _max_mana)

	if depleted:
		mana_depleted.emit()

	return actual_drain


# ============================================================
# MANA RESTORATION
# ============================================================

## Restores mana without exceeding maximum capacity.
## Returns the actual amount restored.
func restore_mana(amount: float) -> float:
	if amount <= 0.0:
		return 0.0

	var actual_restoration: float = minf(
		amount,
		_max_mana - _current_mana
	)

	if actual_restoration <= 0.0:
		return 0.0

	_current_mana = minf(
		_current_mana + actual_restoration,
		_max_mana
	)

	mana_changed.emit(_current_mana, _max_mana)

	return actual_restoration

## Absorbs magical energy from an external source.
## Notifies visual systems only when mana is restored.
## Returns the actual amount absorbed.
func absorb_mana(amount: float) -> float:
	var absorbed: float = restore_mana(amount)

	if absorbed > 0.0:
		mana_absorbed.emit(absorbed)

	return absorbed

# ============================================================
# PASSIVE REGENERATION
# ============================================================

## Advances the regeneration delay and restores mana
## according to the configured regeneration rate.
## Called by the owning entity during its update cycle.
func update_regeneration(delta: float) -> void:
	if delta <= 0.0:
		return

	var blocked_time: float = minf(
		_regeneration_timer,
		delta
	)

	_regeneration_timer -= blocked_time

	var regeneration_time: float = delta - blocked_time

	if regeneration_time <= 0.0:
		return

	var restoration: float = (
		_regeneration_rate
		* _regeneration_multiplier
		* regeneration_time
	)

	restore_mana(restoration)


## Adjusts passive regeneration for temporary effects.
## A multiplier of zero suppresses regeneration entirely.
func set_regeneration_multiplier(multiplier: float) -> void:
	_regeneration_multiplier = maxf(multiplier, 0.0)

## Restarts the configured passive regeneration delay.
## Can be called independently of mana consumption,
## including when casting an innate spell at zero mana.
func restart_regeneration_delay() -> void:
	_regeneration_timer = _regeneration_delay

# ============================================================
# MANA QUERIES
# ============================================================

## Returns the current mana proportion between zero and one.
func get_mana_ratio() -> float:
	return _current_mana / _max_mana
