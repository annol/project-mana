extends CharacterBody3D

## Hostile creature responsible for patrolling, detecting,
## pursuing, attacking and searching for the player.
##
## Uses a finite state machine, directional perception,
## navigation pathfinding and collision avoidance.


# ============================================================
# STATES
# ============================================================

enum State {
	IDLE,
	CHASE,
	ATTACK_WINDUP,
	ATTACK_RECOVERY,
	SEARCH,
	PATROL
}


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("General")

## Reference to the player character.
@export var player: CharacterBody3D

## Optional initial combat target.
## Defaults to the player when no override is assigned.
@export var initial_combat_target: CharacterBody3D

## Maximum health of the Hollow.
@export var max_health: int = 100

## Scene used to display floating damage numbers.
@export var damage_number_scene: PackedScene

@export_group("Movement")

## Movement speed while pursuing the player, in metres per second.
@export var move_speed: float = 3.0

@export_group("Perception")

## Maximum distance at which the player can be detected.
@export var detection_range: float = 8.0

## Total horizontal field of view in degrees.
## A value of 120 provides 60 degrees either side of forward.
@export_range(0.0, 360.0, 5.0)
var field_of_view: float = 120.0

## Distance at which the player can be detected from any direction,
## provided physical line of sight is unobstructed.
@export var proximity_detection_range: float = 2.0

## Time in seconds that the Hollow remembers the player's
## last known position after losing sight of them.
@export var memory_duration: float = 5.0

## Determines whether the Hollow investigates the origin
## of an attack when receiving damage.
@export var damage_awareness_enabled: bool = true

@export_group("Combat")

## Maximum distance at which an attack can be performed.
@export var attack_range: float = 1.3

## Amount of damage dealt by a successful attack.
@export var attack_damage: int = 10

## Delay between beginning an attack and dealing damage.
## Provides the player with an opportunity to evade.
@export var attack_windup_duration: float = 0.5

## Recovery time following an attack.
## Prevents the Hollow from attacking continuously.
@export var attack_recovery_duration: float = 0.8

@export_group("Faction Behaviour")

## Allows this character to become personally hostile
## towards the player after receiving damage from them.
@export var retaliate_when_attacked: bool = true

@export_group("Target Acquisition")

## Interval between automatic target acquisition checks.
@export_range(0.1, 2.0, 0.05)
var target_acquisition_interval: float = 0.25

@export_group("Search Behaviour")

## Maximum time spent searching after losing the player,
## including stationary scanning and movement.
@export var search_duration: float = 10.0

## Maximum random offset along each horizontal axis
## when selecting a search destination.
@export var search_radius: float = 3.0

## Movement speed while searching, in metres per second.
@export var search_speed: float = 1.8

## Enables a stationary visual scan before searching nearby terrain.
@export var search_scan_enabled: bool = true

## Maximum rotation to either side of the original facing
## direction while scanning, in degrees.
@export_range(0.0, 180.0, 5.0)
var search_scan_angle: float = 60.0

## Duration of the initial stationary scan in seconds.
@export_range(0.1, 10.0, 0.1)
var search_scan_duration: float = 2.0

## Enables additional stationary scans when the Hollow reaches
## subsequent search destinations.
@export var search_repeat_scan_enabled: bool = true

## Duration of subsequent search scans in seconds.
@export_range(0.1, 10.0, 0.1)
var search_repeat_scan_duration: float = 1.0

@export_group("Patrol Behaviour")

## Node containing Marker3D children defining the patrol route.
@export var patrol_route: Node3D

## Movement speed while patrolling, in metres per second.
@export var patrol_speed: float = 1.5

## Time spent waiting at each patrol waypoint.
@export var patrol_wait_duration: float = 2.0

## Enables stationary visual scanning while waiting
## at patrol waypoints.
@export var patrol_scan_enabled: bool = true

## Probability of performing a scan at a patrol waypoint.
## A value of 1.0 means every waypoint is scanned.
@export_range(0.0, 1.0, 0.05)
var patrol_scan_chance: float = 0.75

## Maximum rotation in degrees to either side of the original
## facing direction during a patrol scan.
@export_range(0.0, 180.0, 5.0)
var patrol_scan_angle: float = 45.0

@export_group("Visual Feedback")

## Colour displayed while preparing an attack.
@export var windup_colour: Color = Color("#ea5538")

## Colour displayed while recovering from an attack.
@export var recovery_colour: Color = Color("#777777")


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var visuals: VisibilityObject = $Visuals
@onready var mesh: MeshInstance3D = $Visuals/MeshInstance3D
@onready var facing_indicator: MeshInstance3D = $Visuals/FacingIndicator
@onready var debug_state_label: Label3D = $Visuals/DebugStateLabel
@onready var debug_perception = $Visuals/DebugPerception
## Reusable health component.
@onready var health_component: HealthComponent = get_node_or_null(
	"HealthComponent"
) as HealthComponent

# ============================================================
# RUNTIME STATE
# ============================================================

# Developer debug visualisations.
var last_debug_state: String = ""

# General state.
## Compatibility accessor used by the enemy health bar.
var health: int:
	get:
		if is_instance_valid(health_component):
			return health_component.current_health

		return max_health

var current_state: State = State.IDLE

# Player awareness and memory.
var last_known_position: Vector3
var memory_timer: float = 0.0

## Whether the player has personally provoked this character.
## Does not modify shared faction relationships.
var provoked_by_player: bool = false

# Navigation and pathfinding.
var path_update_timer: float = 0.0

# Combat timing.
var attack_phase_timer: float = 0.0

# Search state.
var search_timer: float = 0.0
var search_target: Vector3
var is_search_scanning: bool = false
var search_scan_timer: float = 0.0
var search_scan_origin_yaw: float = 0.0

# Patrol state.
var patrol_points: Array[Vector3] = []
var patrol_index: int = 0
var patrol_wait_timer: float = 0.0
var patrol_target_set: bool = false
var is_patrol_scanning: bool = false
var patrol_scan_origin_yaw: float = 0.0

# Visual feedback.
var enemy_material: StandardMaterial3D
var normal_colour: Color

var active_scan_duration: float = 0.0

## Character currently selected for combat.
var combat_target: CharacterBody3D

## Time remaining before the next target acquisition check.
var target_acquisition_timer: float = 0.0

## Whether automatic target acquisition is disabled
## by an explicitly assigned initial combat target.
var manual_targeting: bool = false

# ============================================================
# INITIALISATION
# ============================================================

## Initialises health, visibility references, navigation avoidance,
## patrol waypoints and independent visual materials.
func _ready() -> void:
	# Initialise reusable health management.
	# Validate required health management.
	if not ComponentValidator.validate(
		self,
		{"HealthComponent": health_component}
	):
		set_physics_process(false)
		return

	health_component.initialise(max_health)
	health_component.died.connect(_on_health_component_died)

	# Register this character for AI target acquisition.
	add_to_group("combatants")

	# Configure player-facing visibility independently of enemy AI.
	visuals.observer = player
	visuals.target_body = self

	# Explicit targets retain manual targeting behaviour.
	manual_targeting = is_instance_valid(initial_combat_target)

	if manual_targeting:
		combat_target = initial_combat_target
	else:
		combat_target = null

	# Stagger acquisition checks between characters.
	target_acquisition_timer = randf_range(
		0.0,
		target_acquisition_interval
	)

	# Receive collision-aware velocity from the navigation agent.
	navigation_agent.velocity_computed.connect(
		_on_velocity_computed
	)

	# Collect patrol waypoints in scene-tree order.
	if patrol_route != null:
		for point in patrol_route.get_children():
			if point is Marker3D:
				patrol_points.append(point.global_position)

	# Begin patrolling if a route has been configured.
	if not patrol_points.is_empty():
		current_state = State.PATROL

	# Duplicate the material so attack colours only affect
	# this particular Hollow.
	var source_material = mesh.get_active_material(0)

	if source_material is StandardMaterial3D:
		enemy_material = source_material.duplicate() as StandardMaterial3D
		mesh.material_override = enemy_material
		normal_colour = enemy_material.albedo_color

	# Generate perception geometry from this Hollow's configuration.
	debug_perception.build_perception(
		detection_range,
		field_of_view,
		proximity_detection_range
	)

	# Synchronise developer visualisations with the global debug state.
	DebugManager.debug_mode_changed.connect(update_debug_visibility)

	update_debug_visibility(DebugManager.debug_enabled)


# ============================================================
# PHYSICS AND STATE MACHINE
# ============================================================

## Updates timers, applies gravity, evaluates the current AI state
## and processes movement through navigation avoidance.
func _physics_process(delta: float) -> void:
	# Update behaviour timers without allowing negative values.
	search_timer = maxf(search_timer - delta, 0.0)
	memory_timer = maxf(memory_timer - delta, 0.0)
	path_update_timer = maxf(path_update_timer - delta, 0.0)
	attack_phase_timer = maxf(attack_phase_timer - delta, 0.0)
	patrol_wait_timer = maxf(patrol_wait_timer - delta, 0.0)

	# Apply gravity when the Hollow is not grounded.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Reset horizontal movement before processing the current state.
	velocity.x = 0.0
	velocity.z = 0.0

	update_target_acquisition(delta)
	update_state()

	# Execute the behaviour associated with the active state.
	match current_state:
		State.IDLE:
			pass

		State.CHASE:
			chase_target()

		State.ATTACK_WINDUP:
			attack_windup()

		State.ATTACK_RECOVERY:
			attack_recovery()

		State.SEARCH:
			search_area(delta)

		State.PATROL:
			patrol()

	update_attack_visuals()
	update_debug_state()

	# Submit the desired horizontal velocity to the navigation agent.
	# Actual movement is applied when a safe velocity is returned.
	if navigation_agent.avoidance_enabled:
		navigation_agent.velocity = Vector3(
			velocity.x,
			0.0,
			velocity.z
		)
	else:
		move_and_slide()


## Evaluates awareness of the selected combat target and
## determines which AI state should be active.
func update_state() -> void:
	# Preserve existing behaviour when the player dies.
	if is_instance_valid(player) and combat_target == player:
		if player.is_dead:
			current_state = State.IDLE
			memory_timer = 0.0
			search_timer = 0.0
			attack_phase_timer = 0.0
			is_search_scanning = false
			is_patrol_scanning = false
			return

	# Disengage from invalid, dead or non-hostile targets.
	if not is_hostile_to_combat_target():
		if current_state in [
			State.CHASE,
			State.ATTACK_WINDUP,
			State.ATTACK_RECOVERY,
			State.SEARCH
		]:
			attack_phase_timer = 0.0
			resume_patrol()

		return

	# Allow committed attacks and recovery phases to complete.
	if current_state == State.ATTACK_WINDUP \
	or current_state == State.ATTACK_RECOVERY:
		return

	var distance = global_position.distance_to(
		combat_target.global_position
	)

	# Update awareness when the target is detected.
	if distance <= detection_range \
	and can_see_target(combat_target):
		last_known_position = combat_target.global_position
		memory_timer = memory_duration
		search_timer = 0.0
		is_search_scanning = false
		is_patrol_scanning = false
		patrol_target_set = false
		patrol_wait_timer = 0.0

		if distance <= attack_range:
			start_attack()
		else:
			if current_state != State.CHASE:
				path_update_timer = 0.0

			current_state = State.CHASE

		return

	# Continue searching until the search timer expires.
	if current_state == State.SEARCH:
		if search_timer <= 0.0:
			resume_patrol()
		return

	# Pursue the target's last known position.
	if current_state == State.CHASE:
		var distance_to_last_position = (
			global_position.distance_to(last_known_position)
		)

		if memory_timer <= 0.0 \
		or distance_to_last_position <= 0.5:
			start_search()
		else:
			current_state = State.CHASE

		return

	# Return to normal non-combat behaviour.
	if not patrol_points.is_empty():
		current_state = State.PATROL
	else:
		current_state = State.IDLE

# ============================================================
# FACTION BEHAVIOUR
# ============================================================

## Determines whether this character considers the player
## hostile through faction membership or personal provocation.
func is_hostile_to_player() -> bool:
	if not is_instance_valid(player):
		return false

	if player.is_dead:
		return false

	if provoked_by_player:
		return true

	return FactionComponent.relationship_between(
		self,
		player
	) == FactionDefinition.Relationship.HOSTILE

## Determines whether a character is a living,
## valid combat participant.
func is_valid_combat_target(target_body: Variant) -> bool:
	if not is_instance_valid(target_body):
		return false

	if not target_body is CharacterBody3D:
		return false

	if target_body == self:
		return false

	if target_body.is_queued_for_deletion():
		return false

	if not target_body.has_method("receive_damage"):
		return false

	var target_health = target_body.get_node_or_null(
		"HealthComponent"
	) as HealthComponent

	if not is_instance_valid(target_health):
		return false

	return target_health.current_health > 0

## Determines hostility towards a potential combat target.
## Accepts invalidated references so they can be safely rejected.
func is_hostile_to_target(target_body: Variant) -> bool:
	if not is_valid_combat_target(target_body):
		return false

	if target_body == player and provoked_by_player:
		return true

	return FactionComponent.relationship_between(
		self,
		target_body
	) == FactionDefinition.Relationship.HOSTILE


## Validates the currently selected combat target.
func has_living_combat_target() -> bool:
	return is_valid_combat_target(combat_target)


## Determines hostility towards the current combat target.
func is_hostile_to_combat_target() -> bool:
	return is_hostile_to_target(combat_target)

# ============================================================
# TARGET ACQUISITION
# ============================================================

## Finds the closest detectable hostile character.
func find_combat_target() -> CharacterBody3D:
	var closest_target: CharacterBody3D = null
	var closest_distance: float = INF

	for candidate in get_tree().get_nodes_in_group(
		"combatants"
	):
		var target_body = candidate as CharacterBody3D

		if not is_hostile_to_target(target_body):
			continue

		var distance = global_position.distance_to(
			target_body.global_position
		)

		# Reject distant candidates before performing raycasts.
		if distance > detection_range:
			continue

		if distance >= closest_distance:
			continue

		if not can_see_target(target_body):
			continue

		closest_target = target_body
		closest_distance = distance

	return closest_target


## Maintains the selected target or periodically searches
## for a new hostile character when disengaged.
func update_target_acquisition(delta: float) -> void:
	if manual_targeting:
		return

	target_acquisition_timer = maxf(
		target_acquisition_timer - delta,
		0.0
	)

	var engaged = current_state in [
		State.CHASE,
		State.ATTACK_WINDUP,
		State.ATTACK_RECOVERY,
		State.SEARCH
	]

	# Retain a valid opponent through combat and searching.
	if engaged and is_hostile_to_combat_target():
		return

	# Clear previous combat activity before selecting
	# a different target.
	if engaged:
		attack_phase_timer = 0.0
		resume_patrol()

	combat_target = null

	if target_acquisition_timer > 0.0:
		return

	target_acquisition_timer = target_acquisition_interval

	combat_target = find_combat_target()

# ============================================================
# PERCEPTION
# ============================================================

## Compatibility interface for player-specific perception.
func can_see_player() -> bool:
	return can_see_target(player)


## Determines whether a character is detectable using
## distance, directional vision and proximity awareness.
func can_see_target(target_body: CharacterBody3D) -> bool:
	if not is_instance_valid(target_body):
		return false

	if target_body == self:
		return false

	var direction_to_target = (
		target_body.global_position - global_position
	)

	direction_to_target.y = 0.0

	var distance = direction_to_target.length()

	if distance > detection_range:
		return false

	# Nearby characters bypass directional restrictions.
	if distance > proximity_detection_range:
		var forward = -global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()

		var direction = direction_to_target.normalized()
		var angle = forward.angle_to(direction)
		var half_fov = deg_to_rad(field_of_view / 2.0)

		if angle > half_fov:
			return false

	return has_clear_line_of_sight_to(target_body)


## Compatibility interface for player-specific line of sight.
func has_clear_line_of_sight() -> bool:
	return has_clear_line_of_sight_to(player)


## Determines whether physical obstacles obstruct the
## line of sight between this character and another.
##
## Independent of directional vision and faction membership.
func has_clear_line_of_sight_to(
	target_body: CharacterBody3D
) -> bool:
	if not is_instance_valid(target_body):
		return false

	if target_body == self:
		return false

	var origin = global_position + Vector3.UP * 1.5
	var target = target_body.global_position + Vector3.UP * 1.0

	var query = PhysicsRayQueryParameters3D.create(
		origin,
		target
	)

	# Exclude both participants from the raycast.
	query.exclude = [
		get_rid(),
		target_body.get_rid()
	]

	var result = get_world_3d().direct_space_state.intersect_ray(
		query
	)

	return result.is_empty()

## Alerts the Hollow to the original position of an attack.
##
## The Hollow investigates this location rather than gaining
## immediate knowledge of the player's current position.
func investigate_attack_origin(attack_origin: Vector3) -> void:
	if not is_hostile_to_combat_target():
		return

	# Do not interrupt committed attacks or recovery phases.
	if current_state == State.ATTACK_WINDUP \
	or current_state == State.ATTACK_RECOVERY:
		return

	# Use the target's current position when directly visible.
	# Otherwise, investigate the recorded attack origin.
	if can_see_target(combat_target):
		attack_origin = combat_target.global_position

	is_patrol_scanning = false
	last_known_position = attack_origin
	memory_timer = memory_duration
	search_timer = 0.0
	path_update_timer = 0.0

	patrol_target_set = false
	patrol_wait_timer = 0.0

	# Turn towards the source of the incoming attack.
	var direction = attack_origin - global_position
	direction.y = 0.0

	if direction.length() > 0.01:
		look_at(global_position + direction, Vector3.UP)

	# Reuse existing pursuit behaviour to investigate the source.
	current_state = State.CHASE

	is_search_scanning = false
# ============================================================
# CHASE BEHAVIOUR
# ============================================================

## Pursues the target's last known position using navigation
## pathfinding, periodically refreshing the destination.
func chase_target() -> void:
	# Wait until the navigation map has been synchronised.
	if NavigationServer3D.map_get_iteration_id(
		navigation_agent.get_navigation_map()
	) == 0:
		return

	# Throttle path updates to avoid recalculating every physics tick.
	if path_update_timer <= 0.0:
		navigation_agent.target_position = last_known_position
		path_update_timer = 0.2

	if navigation_agent.is_navigation_finished():
		return

	var next_position = navigation_agent.get_next_path_position()
	var direction = next_position - global_position
	direction.y = 0.0

	# Avoid unstable direction calculations near zero distance.
	if direction.length() < 0.01:
		return

	direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

	# Face the movement direction, rotating the vision cone.
	look_at(global_position + direction, Vector3.UP)


# ============================================================
# COMBAT
# ============================================================

## Applies structured incoming damage and displays
## the actual damage dealt.
##
## Surviving characters may become personally hostile
## towards the player and investigate the attack origin.
func receive_damage(info: DamageInfo) -> int:
	if not is_instance_valid(health_component):
		return 0

	var actual_damage: int = (
		health_component.apply_damage_info(info)
	)

	if actual_damage <= 0:
		return 0

	show_damage_number(actual_damage)

	print("Hollow health: ", health)

	# Only surviving characters can react to an attack.
	if health <= 0:
		return actual_damage

	# Record personal hostility towards the player.
	if is_instance_valid(info.instigator) \
	and is_instance_valid(player) \
	and info.instigator == player:

		if retaliate_when_attacked:
			provoked_by_player = true

	# An attributed hostile attack can establish a target
	# when the character is not already engaged.
	var attacker: CharacterBody3D = null

	if is_instance_valid(info.instigator):
		attacker = info.instigator as CharacterBody3D

	# Prioritise an immediate hostile threat when searching
	# or when no valid combat target is currently selected.
	if not manual_targeting \
	and damage_awareness_enabled \
	and info.has_attack_origin \
	and is_hostile_to_target(attacker):

		var should_reassign = (
			not is_hostile_to_combat_target()
			or current_state == State.SEARCH
		)

		if should_reassign:
			attack_phase_timer = 0.0
			resume_patrol()
			combat_target = attacker

	# Investigate attacks attributed to the selected target.
	if is_instance_valid(info.instigator) \
	and info.instigator == combat_target \
	and is_hostile_to_combat_target() \
	and damage_awareness_enabled \
	and info.has_attack_origin:

		investigate_attack_origin(info.attack_origin)

	return actual_damage

## Compatibility interface for legacy damage callers.
func take_damage(amount: int) -> void:
	receive_damage(DamageInfo.new(amount))


## Removes the Hollow when its health is depleted.
func _on_health_component_died() -> void:
	queue_free()

## Compatibility interface for legacy attacks containing
## an original attack position.
func receive_attack(
	amount: int,
	attack_origin: Vector3
) -> void:
	var info = DamageInfo.new(amount)

	info.attack_origin = attack_origin
	info.has_attack_origin = true

	receive_damage(info)

## Begins an attack windup and faces the selected target.
func start_attack() -> void:
	if not is_hostile_to_combat_target():
		return

	current_state = State.ATTACK_WINDUP
	attack_phase_timer = attack_windup_duration

	var direction = (
		combat_target.global_position - global_position
	)

	direction.y = 0.0

	if direction.length() > 0.01:
		look_at(global_position + direction, Vector3.UP)


## Completes the attack windup and validates whether the
## selected target remains hostile, alive and within range.
func attack_windup() -> void:
	if attack_phase_timer > 0.0:
		return

	if is_hostile_to_combat_target():
		var distance = global_position.distance_to(
			combat_target.global_position
		)

		if distance <= attack_range \
		and has_clear_line_of_sight_to(combat_target):

			var info = DamageInfo.new(
				attack_damage,
				DamageInfo.DamageType.PHYSICAL
			)

			info.source = self
			info.instigator = self
			info.ability_id = &"hollow_melee"
			info.attack_origin = global_position
			info.has_attack_origin = true

			combat_target.receive_damage(info)

	current_state = State.ATTACK_RECOVERY
	attack_phase_timer = attack_recovery_duration

## Prevents additional attacks until the recovery timer expires,
## then returns the Hollow to its chase state.
func attack_recovery() -> void:
	if attack_phase_timer > 0.0:
		return

	current_state = State.CHASE

	# Force an immediate navigation update after recovery.
	path_update_timer = 0.0


# ============================================================
# SEARCH BEHAVIOUR
# ============================================================

## Begins investigating the player's last known position.
## Performs an initial stationary scan when enabled.
func start_search() -> void:
	current_state = State.SEARCH
	search_timer = search_duration
	memory_timer = 0.0
	is_search_scanning = false

	if search_scan_enabled:
		start_search_scan(search_scan_duration)
	else:
		pick_search_target()


## Selects a random destination near the player's last known
## position and projects it onto the navigation mesh.
func pick_search_target() -> void:
	var random_offset = Vector3(
		randf_range(-search_radius, search_radius),
		0.0,
		randf_range(-search_radius, search_radius)
	)

	var candidate = last_known_position + random_offset

	# Project the candidate onto navigable terrain.
	# This avoids directly selecting positions inside obstacles,
	# although the resulting point may not always be reachable.
	search_target = NavigationServer3D.map_get_closest_point(
		navigation_agent.get_navigation_map(),
		candidate
	)

	navigation_agent.target_position = search_target


## Processes the current search phase, alternating between
## stationary visual scans and movement towards search destinations.
func search_area(delta: float) -> void:
	if is_search_scanning:
		update_search_scan(delta)
		return

	if NavigationServer3D.map_get_iteration_id(
		navigation_agent.get_navigation_map()
	) == 0:
		return

	var next_position = navigation_agent.get_next_path_position()

	# Scan the surroundings after completing a search path.
	if navigation_agent.is_navigation_finished():
		if search_scan_enabled and search_repeat_scan_enabled:
			start_search_scan(search_repeat_scan_duration)
		else:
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

## Begins a stationary scan centred on the Hollow's current
## facing direction, using the supplied scan duration.
func start_search_scan(duration: float) -> void:
	is_search_scanning = true
	search_scan_timer = 0.0
	search_scan_origin_yaw = global_rotation.y
	active_scan_duration = maxf(duration, 0.1)


## Rotates the Hollow smoothly from side to side while stationary.
## Normal perception checks remain active throughout the scan.
## Selects a new search destination once the scan is complete.
func update_search_scan(delta: float) -> void:
	search_scan_timer += delta

	var progress = clampf(
		search_scan_timer / active_scan_duration,
		0.0,
		1.0
	)

	var scan_offset = sin(progress * TAU) * deg_to_rad(
		search_scan_angle
	)

	global_rotation.y = search_scan_origin_yaw + scan_offset

	if progress >= 1.0:
		is_search_scanning = false
		pick_search_target()


# ============================================================
# PATROL BEHAVIOUR
# ============================================================

## Follows the configured patrol waypoints in sequence,
## optionally scanning the surroundings while waiting
## at each destination.
func patrol() -> void:
	if patrol_points.is_empty():
		return

	if NavigationServer3D.map_get_iteration_id(
		navigation_agent.get_navigation_map()
	) == 0:
		return

	# Scan the surroundings during the waypoint pause.
	if patrol_wait_timer > 0.0:
		update_patrol_scan()
		return

	# Complete the scan before continuing the patrol.
	if is_patrol_scanning:
		global_rotation.y = patrol_scan_origin_yaw
		is_patrol_scanning = false

	# Assign the next waypoint when required.
	if not patrol_target_set:
		navigation_agent.target_position = patrol_points[patrol_index]
		patrol_target_set = true

	var next_position = navigation_agent.get_next_path_position()

	# Begin the waypoint pause and prepare an optional scan.
	if navigation_agent.is_navigation_finished():
		patrol_wait_timer = patrol_wait_duration

		start_patrol_scan()

		# Wrap back to the first waypoint at the end of the route.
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

## Clears pursuit and search activity and resumes the existing
## patrol route, or enters idle if no route has been assigned.
func resume_patrol() -> void:
	memory_timer = 0.0
	search_timer = 0.0
	patrol_target_set = false
	patrol_wait_timer = 0.0
	is_search_scanning = false
	is_patrol_scanning = false

	if patrol_points.is_empty():
		current_state = State.IDLE
	else:
		current_state = State.PATROL

## Prepares an optional visual scan when the Hollow reaches
## a patrol waypoint.
func start_patrol_scan() -> void:
	is_patrol_scanning = false

	if not patrol_scan_enabled:
		return

	if patrol_wait_duration <= 0.0:
		return

	if randf() >= patrol_scan_chance:
		return

	is_patrol_scanning = true
	patrol_scan_origin_yaw = global_rotation.y


## Smoothly scans the surroundings during the existing
## patrol waiting period without extending its duration.
func update_patrol_scan() -> void:
	if not is_patrol_scanning:
		return

	var progress = clampf(
		1.0 - patrol_wait_timer / maxf(patrol_wait_duration, 0.1),
		0.0,
		1.0
	)

	var scan_offset = sin(progress * TAU) * deg_to_rad(
		patrol_scan_angle
	)

	global_rotation.y = patrol_scan_origin_yaw + scan_offset


# ============================================================
# NAVIGATION AVOIDANCE
# ============================================================

## Receives the collision-aware velocity calculated by the
## navigation agent and applies it to the Hollow's movement.
##
## Vertical velocity is preserved so that gravity remains active.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	if not navigation_agent.avoidance_enabled:
		return

	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z

	move_and_slide()


# ============================================================
# VISUAL FEEDBACK
# ============================================================

## Displays a floating damage number above the Hollow.
##
## Damage numbers are suppressed when the Hollow is concealed
## to avoid revealing enemies through the Fog of War.
func show_damage_number(amount: int) -> void:
	if not visuals.is_visible_in_tree():
		return

	if damage_number_scene == null:
		return

	var damage_number = damage_number_scene.instantiate()

	damage_number.setup(amount)

	# Apply a slight random horizontal offset to reduce
	# overlapping damage numbers.
	damage_number.position = global_position + Vector3(
		randf_range(-0.2, 0.2),
		2.6,
		randf_range(-0.2, 0.2)
	)

	get_tree().current_scene.add_child(damage_number)


## Updates the Hollow's material colour to communicate attack
## windup and recovery phases to the player.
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


# ============================================================
# DEVELOPER DEBUG TOOLS
# ============================================================

## Updates the visibility of development-only enemy indicators.
func update_debug_visibility(enabled: bool) -> void:
	facing_indicator.visible = enabled
	debug_state_label.visible = enabled
	debug_perception.visible = enabled

	if enabled:
		last_debug_state = ""
		update_debug_state()


## Displays the current AI state and active scanning behaviour.
## Only updates the label when its content changes.
func update_debug_state() -> void:
	if not DebugManager.debug_enabled:
		return

	var state_text: String = State.keys()[current_state]

	if current_state == State.SEARCH and is_search_scanning:
		state_text = "SEARCH: SCANNING"

	elif current_state == State.PATROL and is_patrol_scanning:
		state_text = "PATROL: SCANNING"

	elif current_state == State.PATROL and patrol_wait_timer > 0.0:
		state_text = "PATROL: WAITING"

	if state_text == last_debug_state:
		return

	last_debug_state = state_text
	debug_state_label.text = state_text

	match current_state:
		State.IDLE:
			debug_state_label.modulate = Color("#BBBBBB")

		State.PATROL:
			debug_state_label.modulate = Color("#7ED957")

		State.CHASE:
			debug_state_label.modulate = Color("#FF5252")

		State.SEARCH:
			debug_state_label.modulate = Color("#FFCC66")

		State.ATTACK_WINDUP:
			debug_state_label.modulate = Color("#FF8844")

		State.ATTACK_RECOVERY:
			debug_state_label.modulate = Color("#AAAAAA")
