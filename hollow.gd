extends CharacterBody3D

enum State {
	IDLE,
	CHASE,
	ATTACK_WINDUP,
	ATTACK_RECOVERY,
	SEARCH,
	PATROL
}

@export var player: CharacterBody3D
@export var max_health: int = 100
@export var move_speed: float = 3.0
@export var detection_range: float = 8.0
@export var attack_range: float = 1.3
@export var attack_damage: int = 10
@export var attack_windup_duration: float = 0.5
@export var attack_recovery_duration: float = 0.8
@export var damage_number_scene: PackedScene
@export var search_duration: float = 6.0
@export var search_radius: float = 3.0
@export var search_speed: float = 1.8
@export var patrol_route: Node3D
@export var patrol_speed: float = 1.5
@export var patrol_wait_duration: float = 2.0
@export var memory_duration: float = 5.0
@export var windup_colour: Color = Color("#ea5538")
@export var recovery_colour: Color = Color("#777777")

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var visuals: VisibilityObject = $Visuals
@onready var mesh: MeshInstance3D = $Visuals/MeshInstance3D

var last_known_position: Vector3
var memory_timer: float = 0.0
var path_update_timer: float = 0.0
var attack_phase_timer: float = 0.0
var health: int
var current_state: State = State.IDLE
var search_timer: float = 0.0
var search_target: Vector3
var patrol_points: Array[Vector3] = []
var patrol_index: int = 0
var patrol_wait_timer: float = 0.0
var patrol_target_set: bool = false
var enemy_material: StandardMaterial3D
var normal_colour: Color

func _ready() -> void:
	health = max_health

	visuals.observer = player
	visuals.target_body = self
	
	navigation_agent.velocity_computed.connect(_on_velocity_computed)
	
	if patrol_route != null:
		for point in patrol_route.get_children():
			if point is Marker3D:
				patrol_points.append(point.global_position)

	if not patrol_points.is_empty():
		current_state = State.PATROL
		
	var source_material = mesh.get_active_material(0)

	if source_material is StandardMaterial3D:
		enemy_material = source_material.duplicate() as StandardMaterial3D
		mesh.material_override = enemy_material
		normal_colour = enemy_material.albedo_color

func _physics_process(delta: float) -> void:
	search_timer = maxf(search_timer - delta, 0.0)
	memory_timer = maxf(memory_timer - delta, 0.0)
	path_update_timer = maxf(path_update_timer - delta, 0.0)
	attack_phase_timer = maxf(attack_phase_timer - delta, 0.0)
	patrol_wait_timer = maxf(patrol_wait_timer - delta, 0.0)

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
			State.ATTACK_WINDUP:
				attack_windup()
			State.ATTACK_RECOVERY:
				attack_recovery()
			State.SEARCH:
				search_area()
			State.PATROL:
				patrol()

	update_attack_visuals()
	
	if navigation_agent.avoidance_enabled:
		navigation_agent.velocity = Vector3(
			velocity.x,
			0.0,
			velocity.z
		)
	else:
		move_and_slide()


func update_state() -> void:
	if player.is_dead:
		current_state = State.IDLE
		memory_timer = 0.0
		search_timer = 0.0
		attack_phase_timer = 0.0
		return

	if current_state == State.ATTACK_WINDUP \
	or current_state == State.ATTACK_RECOVERY:
		return

	var distance = global_position.distance_to(player.global_position)

	if distance <= detection_range and can_see_player():
		last_known_position = player.global_position
		memory_timer = memory_duration
		search_timer = 0.0
		patrol_target_set = false
		patrol_wait_timer = 0.0

		if distance <= attack_range:
			start_attack()
		else:
			if current_state != State.CHASE:
				path_update_timer = 0.0
			current_state = State.CHASE

		return

	if current_state == State.SEARCH:
		if search_timer <= 0.0:
			resume_patrol()
		return

	if current_state == State.CHASE:
		var distance_to_last_position = global_position.distance_to(
			last_known_position
		)

		if memory_timer <= 0.0 or distance_to_last_position <= 0.5:
			start_search()
		else:
			current_state = State.CHASE
		return

	if not patrol_points.is_empty():
		current_state = State.PATROL
	else:
		current_state = State.IDLE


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
	if NavigationServer3D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return

	if path_update_timer <= 0.0:
		navigation_agent.target_position = last_known_position
		path_update_timer = 0.2

	if navigation_agent.is_navigation_finished():
		return

	var next_position = navigation_agent.get_next_path_position()
	var direction = next_position - global_position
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

func start_attack() -> void:
	current_state = State.ATTACK_WINDUP
	attack_phase_timer = attack_windup_duration

	var direction = player.global_position - global_position
	direction.y = 0.0

	if direction.length() > 0.01:
		look_at(global_position + direction, Vector3.UP)


func attack_windup() -> void:
	if attack_phase_timer > 0.0:
		return

	if is_instance_valid(player) and not player.is_dead:
		var distance = global_position.distance_to(player.global_position)

		if distance <= attack_range and can_see_player():
			player.take_damage(attack_damage)

	current_state = State.ATTACK_RECOVERY
	attack_phase_timer = attack_recovery_duration


func attack_recovery() -> void:
	if attack_phase_timer > 0.0:
		return

	current_state = State.CHASE
	path_update_timer = 0.0


func show_damage_number(amount: int) -> void:
	if not visuals.is_visible_in_tree():
		return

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

func start_search() -> void:
	current_state = State.SEARCH
	search_timer = search_duration
	memory_timer = 0.0

	pick_search_target()


func pick_search_target() -> void:
	var random_offset = Vector3(
		randf_range(-search_radius, search_radius),
		0.0,
		randf_range(-search_radius, search_radius)
	)

	var candidate = last_known_position + random_offset

	search_target = NavigationServer3D.map_get_closest_point(
		navigation_agent.get_navigation_map(),
		candidate
	)

	navigation_agent.target_position = search_target


func search_area() -> void:
	if NavigationServer3D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return

	var next_position = navigation_agent.get_next_path_position()

	if navigation_agent.is_navigation_finished():
		pick_search_target()
		return

	var direction = next_position - global_position
	direction.y = 0.0

	if direction.length() < 0.01:
		return

	direction = direction.normalized()

	velocity.x = direction.x * search_speed
	velocity.z = direction.z * search_speed

	look_at(global_position + direction, Vector3.UP)
	
func patrol() -> void:
	if patrol_points.is_empty():
		return

	if NavigationServer3D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return

	if patrol_wait_timer > 0.0:
		return

	if not patrol_target_set:
		navigation_agent.target_position = patrol_points[patrol_index]
		patrol_target_set = true

	var next_position = navigation_agent.get_next_path_position()

	if navigation_agent.is_navigation_finished():
		patrol_wait_timer = patrol_wait_duration
		patrol_index = (patrol_index + 1) % patrol_points.size()
		patrol_target_set = false
		return

	var direction = next_position - global_position
	direction.y = 0.0

	if direction.length() < 0.01:
		return

	direction = direction.normalized()

	velocity.x = direction.x * patrol_speed
	velocity.z = direction.z * patrol_speed

	look_at(global_position + direction, Vector3.UP)

func resume_patrol() -> void:
	memory_timer = 0.0
	search_timer = 0.0
	patrol_target_set = false
	patrol_wait_timer = 0.0

	if patrol_points.is_empty():
		current_state = State.IDLE
	else:
		current_state = State.PATROL

func _on_velocity_computed(safe_velocity: Vector3) -> void:
	if not navigation_agent.avoidance_enabled:
		return

	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z

	move_and_slide()

func update_attack_visuals() -> void:
	if not is_instance_valid(enemy_material):
		return

	match current_state:
		State.ATTACK_WINDUP:
			enemy_material.albedo_color = windup_colour

		State.ATTACK_RECOVERY:
			enemy_material.albedo_color = recovery_colour

		_:
			enemy_material.albedo_color = normal_colour
