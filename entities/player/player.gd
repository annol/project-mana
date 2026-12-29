
extends CharacterBody3D

## Handles player movement, cursor-directed spell casting,
## health, mana regeneration and death notification.


# ============================================================
# SIGNALS
# ============================================================

## Emitted once when the player dies.
signal died


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Movement")

## Player movement speed in metres per second.
@export var move_speed: float = 5.0
## Minimum cursor-target distance required for movement.
@export var stop_distance: float = 0.15

@export_group("Spell Casting")

## Scene instantiated when the player successfully casts a spell.
@export var projectile_scene: PackedScene
## Projectile spawn height above the player in metres.
@export var cast_height: float = 1.2

@export_group("Vitals")

## Maximum player health.
@export var max_health: int = 100
## Maximum player mana.
@export var max_mana: float = 100.0
## Mana restored per second while alive.
@export var mana_regeneration: float = 0.5
## Delay before natural regeneration resumes after mana consumption.
@export var mana_regeneration_delay: float = 3.0

@export_group("Spell Costs")

## Mana normally consumed per successful spell cast.
@export var spell_mana_cost: float = 10.0

## Minimum time in seconds between successful casts.
@export var spell_cooldown: float = 0.35

## Whether the spell can be cast without its full mana cost.
@export var spell_is_innate: bool = true

## Minimum mana reserves required to cast this spell.
@export_range(0.0, 1000.0, 0.1, "or_greater")
var spell_minimum_mana: float = 0.0

# ============================================================
# NODE REFERENCES
# ============================================================

## Reusable health component; an existing scene child takes priority.
@onready var health_component: HealthComponent = get_node_or_null(
	"HealthComponent"
) as HealthComponent

## Reusable mana component.
@onready var mana_component: ManaComponent = get_node_or_null(
	"ManaComponent"
) as ManaComponent

## Calculates spell effectiveness and magical exhaustion.
@onready var magical_vitality_component: MagicalVitalityComponent = (
	get_node_or_null("MagicalVitalityComponent")
	as MagicalVitalityComponent
)
# ============================================================
# RUNTIME STATE
# ============================================================

## Compatibility accessor used by the HUD.
## Mana reserves are owned by the mana component.
var mana: float:
	get:
		if is_instance_valid(mana_component):
			return mana_component.current_mana

		return max_mana

var spell_timer: float = 0.0

## Compatibility accessor used by the HUD.
## Health state is owned by the health component.
var health: int:
	get:
		if is_instance_valid(health_component):
			return health_component.current_health

		return max_health

## Whether the player's death behaviour has been handled.
var is_dead: bool = false

## Whether all required character components are valid.
var components_ready: bool = false

# ============================================================
# PHYSICS AND MOVEMENT
# ============================================================

## Regenerates mana, advances cooldowns and handles movement and casting
## input while the player is alive.
func _physics_process(delta: float) -> void:
	# Ignore movement and casting input after death.
	if is_dead:
		return

	mana_component.update_regeneration(delta)
	spell_timer = maxf(spell_timer - delta, 0.0)

	# Apply gravity while airborne.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Reset horizontal movement.
	velocity.x = 0.0
	velocity.z = 0.0

	if Input.is_action_pressed("move"):
		var camera = get_viewport().get_camera_3d()
		var mouse = get_viewport().get_mouse_position()

		# Project the mouse cursor into the 3D world.
		var origin = camera.project_ray_origin(mouse)
		var direction = camera.project_ray_normal(mouse)

		var ground = Plane(Vector3.UP, global_position.y)
		var target = ground.intersects_ray(origin, direction)

		if target != null:
			var offset: Vector3 = target - global_position
			offset.y = 0.0

			if offset.length() > stop_distance:
				var movement = offset.normalized()

				# Calculate movement speed based on magical vitality.
				var movement_multiplier: float = (
					magical_vitality_component.get_movement_multiplier(
						mana_component.get_mana_ratio()
					)
				)

				var effective_move_speed: float = (
					move_speed * movement_multiplier
				)

				velocity.x = movement.x * effective_move_speed
				velocity.z = movement.z * effective_move_speed

				# Turn the character towards movement.
				look_at(global_position + movement, Vector3.UP)
	if Input.is_action_just_pressed("cast_spell"):
		cast_spell()
	move_and_slide()


# ============================================================
# SPELL CASTING
# ============================================================

## Determines whether the player has sufficient mana
## to cast the configured spell.
## Innate spells do not require their full mana cost.
func can_cast_spell() -> bool:
	if not components_ready or is_dead:
		return false

	if mana_component.current_mana < spell_minimum_mana:
		return false

	if spell_is_innate:
		return true

	return mana_component.can_spend(spell_mana_cost)

## Validates resources and aim, spawns the projectile and consumes mana.
func cast_spell() -> void:
	if is_dead:
		return

	if projectile_scene == null:
		return

	if not can_cast_spell():
		return

	if spell_timer > 0.0:
		return

	var camera = get_viewport().get_camera_3d()
	var mouse = get_viewport().get_mouse_position()

	var origin = camera.project_ray_origin(mouse)
	var ray_direction = camera.project_ray_normal(mouse)

	var spawn_position = global_position + Vector3.UP * cast_height
	var plane = Plane(Vector3.UP, spawn_position.y)

	var target = plane.intersects_ray(origin, ray_direction)

	if target == null:
		return

	var direction: Vector3 = target - spawn_position
	direction.y = 0.0

	if direction.length() < 0.1:
		return

	direction = direction.normalized()

	# Capture magical vitality before consuming mana.
	var spell_strength: float = (
		magical_vitality_component.get_spell_strength(
			mana_component.get_mana_ratio()
		)
	)

	# Consume mana only after validating the casting direction.
	if spell_is_innate:
		# Innate spells consume whatever mana is available.
		mana_component.drain_mana(spell_mana_cost)
	else:
		# Restricted spells require their full mana cost.
		if not mana_component.spend_mana(spell_mana_cost):
			return

	var projectile = projectile_scene.instantiate()

	projectile.direction = direction
	projectile.caster = self
	
	# Scale projectile damage according to magical vitality.
	projectile.damage = maxi(
		0,
		roundi(float(projectile.damage) * spell_strength)
	)

	get_tree().current_scene.add_child(projectile)
	projectile.global_position = spawn_position

	look_at(global_position + direction, Vector3.UP)

	spell_timer = spell_cooldown

	# Successful spell casting interrupts natural mana recovery,
	# even when an innate spell consumes no mana.
	mana_component.restart_regeneration_delay()

# ============================================================
# INITIALISATION
# ============================================================

## Initialises the health component and mana to their
## configured maximums.
## Initialises the player's health and mana components
## using their configured Inspector values.
## Validates and initialises the player's required components.
func _ready() -> void:
	components_ready = ComponentValidator.validate(
		self,
		{
			"HealthComponent": health_component,
			"ManaComponent": mana_component,
			"MagicalVitalityComponent": magical_vitality_component
		}
	)

	if not components_ready:
		set_physics_process(false)
		return

	# Register this character for AI target acquisition.
	add_to_group("combatants")

	# Initialise health management.
	health_component.initialise(max_health)

	health_component.health_changed.connect(
		_on_health_changed
	)

	health_component.died.connect(
		_on_health_component_died
	)

	# Initialise mana management.
	mana_component.initialise(
		max_mana,
		mana_regeneration,
		mana_regeneration_delay
	)

# ============================================================
# HEALTH AND DEATH
# ============================================================

## Receives and applies structured incoming damage.
## Returns the actual amount of health lost.
func receive_damage(info: DamageInfo) -> int:
	if not components_ready or is_dead:
		return 0

	if is_instance_valid(info):
		print(
			"Damage type: ", info.damage_type,
			" | Ability: ", info.ability_id
		)

	return health_component.apply_damage_info(info)


## Compatibility interface for legacy damage callers.
func take_damage(amount: int) -> void:
	receive_damage(DamageInfo.new(amount))


## Logs the current health after a component health change.
func _on_health_changed(current: int, _maximum: int) -> void:
	print("Player health: ", current)


## Explicitly kills the player through the health component.
func die() -> void:
	if not components_ready or is_dead:
		return

	health_component.apply_damage(
		health_component.current_health
	)


## Stops movement and emits the player-specific death signal once.
func _on_health_component_died() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector3.ZERO

	print("Player has died")

	died.emit()
