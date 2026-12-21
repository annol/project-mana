extends GPUParticles3D
class_name ManaAbsorptionEffect

## Displays magical energy around a character while
## mana is being absorbed from an external source.
##
## Responds to ManaComponent signals independently
## of the source providing the magical energy.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Mana Absorption")

## Mana component monitored by this visual effect.
@export var mana_component: ManaComponent

## Time before particle emission stops following the
## last successful mana absorption.
@export_range(0.0, 2.0, 0.05)
var absorption_hold_time: float = 0.15


# ============================================================
# RUNTIME STATE
# ============================================================

var absorption_timer: float = 0.0


# ============================================================
# INITIALISATION
# ============================================================

## Connects the absorption effect to its mana component.
func _ready() -> void:
	emitting = false

	if not is_instance_valid(mana_component):
		push_warning(
			"ManaAbsorptionEffect has no ManaComponent assigned."
		)
		set_process(false)
		return

	mana_component.mana_absorbed.connect(
		_on_mana_absorbed
	)


# ============================================================
# EFFECT PROCESSING
# ============================================================

## Stops emission shortly after mana absorption ends.
## Existing particles naturally dissipate.
func _process(delta: float) -> void:
	if not emitting:
		return

	absorption_timer = maxf(
		absorption_timer - delta,
		0.0
	)

	if absorption_timer <= 0.0:
		emitting = false


# ============================================================
# SIGNAL HANDLERS
# ============================================================

## Activates or refreshes the magical absorption effect.
func _on_mana_absorbed(amount: float) -> void:
	if amount <= 0.0:
		return

	absorption_timer = absorption_hold_time
	emitting = true
