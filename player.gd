
extends CharacterBody3D

signal died

@export var move_speed: float = 5.0
@export var stop_distance: float = 0.15
@export var projectile_scene: PackedScene
@export var cast_height: float = 1.2
@export var max_health: int = 100
@export var max_mana: float = 100.0
@export var mana_regeneration: float = 5.0
@export var spell_mana_cost: float = 10.0
@export var spell_cooldown: float = 0.35

var mana: float
var spell_timer: float = 0.0

var health: int
var is_dead: bool = false

func _physics_process(delta: float) -> void:
	# Check the player is alive
	if is_dead:
		return
		
	mana = minf(mana + mana_regeneration * delta, max_mana)
	spell_timer = maxf(spell_timer - delta, 0.0)
	
	# Apply gravity.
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

func _ready() -> void:
	health = max_health
	mana = max_mana

func take_damage(amount: int) -> void:
	if is_dead:
		return

	health = maxi(health - amount, 0)
	print("Player health: ", health)

	if health <= 0:
		die()

func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector3.ZERO

	print("Player has died")

	died.emit()
