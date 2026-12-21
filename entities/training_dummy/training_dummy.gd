extends StaticBody3D

## Provides a stationary, damageable target for combat testing.
## Health management is delegated to a reusable health component.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Vitals")

## Maximum health of the training dummy.
@export var max_health: int = 100


# ============================================================
# NODE REFERENCES
# ============================================================

## Reusable health component.
@onready var health_component: HealthComponent = get_node_or_null(
	"HealthComponent"
) as HealthComponent


# ============================================================
# RUNTIME STATE
# ============================================================

## Compatibility accessor for current health.
var health: int:
	get:
		if is_instance_valid(health_component):
			return health_component.current_health

		return max_health


# ============================================================
# INITIALISATION
# ============================================================

## Validates and initialises the required health component.
func _ready() -> void:
	if not ComponentValidator.validate(
		self,
		{"HealthComponent": health_component}
	):
		return

	health_component.initialise(max_health)

	health_component.died.connect(
		_on_health_component_died
	)


# ============================================================
# HEALTH AND DEATH
# ============================================================

## Receives structured damage and reports remaining health.
func receive_damage(info: DamageInfo) -> int:
	if not is_instance_valid(health_component):
		return 0

	var actual_damage: int = (
		health_component.apply_damage_info(info)
	)

	if actual_damage <= 0:
		return 0

	print("Training dummy health: ", health)

	return actual_damage


## Compatibility interface for legacy damage callers.
func take_damage(amount: int) -> void:
	receive_damage(DamageInfo.new(amount))


## Explicitly destroys the training dummy through its component.
func die() -> void:
	if not is_instance_valid(health_component):
		return

	health_component.apply_damage(
		health_component.current_health
	)


## Removes the training dummy when its health is depleted.
func _on_health_component_died() -> void:
	print("Training dummy destroyed")
	queue_free()
