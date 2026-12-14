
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
@export var mana_regeneration: float = 5.0

@export_group("Spell Costs")

## Mana consumed per successful spell cast.
@export var spell_mana_cost: float = 10.0
## Minimum time in seconds between successful casts.
@export var spell_cooldown: float = 0.35


# ============================================================
# RUNTIME STATE
# ============================================================

var mana: float
var spell_timer: float = 0.0

var health: int
var is_dead: bool = false


# ============================================================
# PHYSICS AND MOVEMENT
# ============================================================

## Regenerates mana, advances cooldowns and handles movement and casting
## input while the player is alive.
func _physics_process(delta: float) -> void:
	# Ignore movement and casting input after death.
	if is_dead:
		return

	mana = minf(mana + mana_regeneration * delta, max_mana)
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

				velocity.x = movement.x * move_speed
				velocity.z = movement.z * move_speed

				# Turn the character towards movement.
				look_at(global_position + movement, Vector3.UP)
	if Input.is_action_just_pressed("cast_spell"):
		cast_spell()
	move_and_slide()


# ============================================================
# SPELL CASTING
# ============================================================

## Validates resources and aim, spawns the projectile and consumes mana.
func cast_spell() -> void:
	if is_dead:
		return

	if projectile_scene == null:
		return

	if mana < spell_mana_cost:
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

	var projectile = projectile_scene.instantiate()

	projectile.direction = direction
	projectile.caster = self

	get_tree().current_scene.add_child(projectile)
	projectile.global_position = spawn_position

	look_at(global_position + direction, Vector3.UP)

	mana -= spell_mana_cost
	spell_timer = spell_cooldown


# ============================================================
# INITIALISATION
# ============================================================

## Initialises health and mana to their configured maximums.
func _ready() -> void:
	health = max_health
	mana = max_mana


# ============================================================
# HEALTH AND DEATH
# ============================================================

## Applies incoming damage and triggers death when health reaches zero.
func take_damage(amount: int) -> void:
	if is_dead:
		return

	health = maxi(health - amount, 0)
	print("Player health: ", health)

	if health <= 0:
		die()

## Stops player movement and emits the death signal once.
func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector3.ZERO

	print("Player has died")

	died.emit()
