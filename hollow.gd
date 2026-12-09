extends CharacterBody3D

enum State { IDLE, CHASE, ATTACK }

@export var player: CharacterBody3D
@export var max_health: int = 100
@export var move_speed: float = 3.0
@export var detection_range: float = 8.0
@export var attack_range: float = 1.3
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0
@export var damage_number_scene: PackedScene

var attack_timer: float = 0.0
var health: int
var current_state: State = State.IDLE

func _ready() -> void:
	health = max_health

func _physics_process(delta: float) -> void:
	
	attack_timer = maxf(attack_timer - delta, 0.0)
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	velocity.x = 0.0
	velocity.z = 0.0

	if is_instance_valid(player):
		update_state()

		match current_state:
			State.IDLE:
				pass
			State.CHASE:
				chase_player()
			State.ATTACK:
				attack_player()

	move_and_slide()

func update_state() -> void:
	var distance = global_position.distance_to(
		player.global_position
	)

	if distance > detection_range or not can_see_player():
		current_state = State.IDLE
	elif distance <= attack_range:
		current_state = State.ATTACK
	else:
		current_state = State.CHASE

func can_see_player() -> bool:
	var origin = global_position + Vector3.UP * 1.5
	var target = player.global_position + Vector3.UP * 1.0

	var query = PhysicsRayQueryParameters3D.create(
		origin, target
	)

	query.exclude = [get_rid(), player.get_rid()]

	var result = get_world_3d().direct_space_state.intersect_ray(query)

	return result.is_empty()

func chase_player() -> void:
	var direction = player.global_position - global_position
	direction.y = 0.0

	if direction.length() < 0.01:
		return

	direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	look_at(global_position + direction, Vector3.UP)

func take_damage(amount: int) -> void:
	var actual_damage = mini(amount, health)

	health = maxi(health - amount, 0)

	show_damage_number(actual_damage)

	print("Hollow health: ", health)

	if health <= 0:
		queue_free()

func attack_player() -> void:
	if attack_timer > 0.0:
		return

	if player.is_dead:
		return

	player.take_damage(attack_damage)
	attack_timer = attack_cooldown

func show_damage_number(amount: int) -> void:
	if damage_number_scene == null:
		return

	var damage_number = damage_number_scene.instantiate()

	damage_number.setup(amount)

	damage_number.position = global_position + Vector3(
		randf_range(-0.2, 0.2),
		2.6,
		randf_range(-0.2, 0.2)
	)

	get_tree().current_scene.add_child(damage_number)
