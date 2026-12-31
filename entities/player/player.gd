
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

@export_group("Vitals")

## Maximum player health.
@export var max_health: int = 100
## Maximum player mana.
@export var max_mana: float = 100.0
## Mana restored per second while alive.
@export var mana_regeneration: float = 0.5
## Delay before natural regeneration resumes after mana consumption.
@export var mana_regeneration_delay: float = 3.0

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

## Reusable spell casting and cooldown management component.
@onready var spell_casting_component: SpellCastingComponent = (
	get_node_or_null("SpellCastingComponent")
	as SpellCastingComponent
)

## Character-specific collection of learned spells.
@onready var spellbook_component: SpellbookComponent = (
	get_node_or_null("SpellbookComponent")
	as SpellbookComponent
)

## Manages the player's active spell assignments.
@onready var spell_slots_component: SpellSlotsComponent = (
	get_node_or_null("SpellSlotsComponent")
	as SpellSlotsComponent
)

## Manages the player's discovered arcane commands,
## theoretical knowledge and command progression.
@onready var command_knowledge_component: CommandKnowledgeComponent = (
	get_node_or_null("CommandKnowledgeComponent")
	as CommandKnowledgeComponent
)

## Manages the player's capacity to wield advanced magic.
@onready var attunement_component: AttunementComponent = (
	get_node_or_null("AttunementComponent")
	as AttunementComponent
)

## Manages the player's owned items and inventory capacity.
@onready var inventory_component: InventoryComponent = (
	get_node_or_null("InventoryComponent")
	as InventoryComponent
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

## Returns the spell assigned to the currently selected slot.
var active_spell: SpellDefinition:
	get:
		if not is_instance_valid(spell_slots_component):
			return null

		return spell_slots_component.get_selected_spell()

## Whether gameplay controls are blocked by an open interface.
var gameplay_input_blocked: bool = false

## Prevents mouse input from reaching gameplay immediately
## after an interface has been closed.
var _waiting_for_mouse_release: bool = false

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
	spell_casting_component.update_cooldowns(delta)

	# Apply gravity while airborne.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Reset horizontal movement.
	velocity.x = 0.0
	velocity.z = 0.0

	# Continue physics while blocking gameplay controls.
	if gameplay_input_blocked:
		move_and_slide()
		return

	# Prevent closing a UI window from triggering a spell.
	if _waiting_for_mouse_release:
		if not Input.is_action_pressed("cast_spell") \
		and not Input.is_action_pressed("move"):
			_waiting_for_mouse_release = false

		move_and_slide()
		return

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

	handle_interaction_input()
	handle_spell_input()
	move_and_slide()

# ============================================================
# INTERFACE INPUT
# ============================================================

## Enables or disables gameplay input while an
## interactive interface is displayed.
func set_gameplay_input_blocked(blocked: bool) -> void:
	if gameplay_input_blocked and not blocked:
		_waiting_for_mouse_release = true

	gameplay_input_blocked = blocked

# ============================================================
# WORLD INTERACTION
# ============================================================

## Handles interaction with nearby collectible objects.
func handle_interaction_input() -> void:
	if not components_ready or is_dead:
		return

	if not Input.is_action_just_pressed("interact"):
		return

	var pickup := find_nearest_pickup()

	if is_instance_valid(pickup):
		pickup.try_collect(self)


## Finds the closest reachable pickup.
func find_nearest_pickup() -> WorldPickup:
	var nearest_pickup: WorldPickup = null
	var nearest_distance: float = INF

	for node in get_tree().get_nodes_in_group("world_pickups"):
		var pickup := node as WorldPickup

		if not is_instance_valid(pickup):
			continue

		if not pickup.is_in_reach(self):
			continue

		var distance := global_position.distance_squared_to(
			pickup.global_position
		)

		if distance < nearest_distance:
			nearest_pickup = pickup
			nearest_distance = distance

	return nearest_pickup

## Temporarily displays the player's inventory contents
## in the Output panel for development testing.
func print_inventory() -> void:
	print("\n=== Player Inventory ===")

	print(
		"Occupied slots: ",
		inventory_component.get_entry_count(),
		"/",
		inventory_component.slot_capacity
	)

	for entry in inventory_component.get_entries():
		print(
			"[", entry.entry_id, "] ",
			entry.definition.display_name,
			" x", entry.quantity
		)

	print("========================\n")

## Reads an owned inventory item and applies its
## configured magical knowledge rewards.
func read_inventory_item(entry_id: int) -> bool:
	if not components_ready or is_dead:
		return false

	return ItemReadingService.read_item(
		inventory_component,
		entry_id,
		command_knowledge_component,
		spellbook_component
	)

# ============================================================
# MAGICAL PROGRESSION
# ============================================================

## Evaluates whether the player satisfies the magical
## requirements of a particular spell.
##
## This does not evaluate mana, cooldowns or whether
## the spell has been discovered by the player.
func get_magical_eligibility(
	spell: SpellDefinition
) -> SpellEligibility.Status:
	return SpellEligibility.evaluate_spell(
		spell,
		command_knowledge_component,
		attunement_component
	)

# ============================================================
# SPELL CASTING
# ============================================================

## Determines whether the selected spell has been learned
## and satisfies the casting component's requirements.
func can_cast_spell() -> bool:
	if not components_ready or is_dead:
		return false

	if not is_instance_valid(active_spell):
		return false

	# The active spell must correspond to a learned definition.
	if spellbook_component.get_spell_definition(
		active_spell.spell_id
	) != active_spell:
		return false

	return spell_casting_component.can_cast_spell(active_spell)

## Casts the spell assigned to the currently selected slot.
func cast_spell() -> void:
	cast_spell_definition(active_spell)


## Resolves cursor-directed aiming and casts a specified
## learned spell without changing the selected slot.
func cast_spell_definition(spell: SpellDefinition) -> void:
	if not components_ready or is_dead:
		return

	if not is_instance_valid(spell):
		return

	# Ensure the spell belongs to the character's spellbook.
	if spellbook_component.get_spell_definition(
		spell.spell_id
	) != spell:
		return

	if not spell_casting_component.can_cast_spell(spell):
		return

	var effect = spell.effect as ProjectileSpellEffect

	if not is_instance_valid(effect):
		return

	var camera = get_viewport().get_camera_3d()

	if not is_instance_valid(camera):
		return

	var mouse = get_viewport().get_mouse_position()

	var origin = camera.project_ray_origin(mouse)
	var ray_direction = camera.project_ray_normal(mouse)

	var spawn_position = (
		global_position + Vector3.UP * effect.cast_height
	)

	var plane = Plane(Vector3.UP, spawn_position.y)
	var target = plane.intersects_ray(origin, ray_direction)

	if target == null:
		return

	var direction: Vector3 = target - spawn_position
	direction.y = 0.0

	if direction.length() < 0.1:
		return

	direction = direction.normalized()

	if spell_casting_component.try_cast_spell(
		spell,
		direction
	):
		look_at(global_position + direction, Vector3.UP)

## Handles spell selection and immediate quick casting.
## Quick casting does not change the selected spell slot.
func handle_spell_input() -> void:
	if not components_ready or is_dead:
		return

	# Process quick casting before normal slot selection.
	for slot_index in range(
		spell_slots_component.get_slot_count()
	):
		var action = StringName(
			"quick_cast_%d" % (slot_index + 1)
		)

		if not InputMap.has_action(action):
			continue

		if Input.is_action_just_pressed(action, true):
			var spell = spell_slots_component.get_spell(
				slot_index
			)

			if is_instance_valid(spell):
				cast_spell_definition(spell)

			return

	# Select a slot without casting it.
	for slot_index in range(
		spell_slots_component.get_slot_count()
	):
		var action = StringName(
			"select_spell_%d" % (slot_index + 1)
		)

		if not InputMap.has_action(action):
			continue

		if Input.is_action_just_pressed(action, true):
			spell_slots_component.select_slot(slot_index)
			break

	# Cast the currently selected spell.
	if Input.is_action_just_pressed("cast_spell"):
		cast_spell()
		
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
			"MagicalVitalityComponent": magical_vitality_component,
			"SpellCastingComponent": spell_casting_component,
			"SpellbookComponent": spellbook_component,
			"SpellSlotsComponent": spell_slots_component,
			"CommandKnowledgeComponent": command_knowledge_component,
			"AttunementComponent": attunement_component,
			"InventoryComponent": inventory_component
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

	# Initialise reusable spell casting.
	spell_casting_component.initialise(
		health_component,
		mana_component,
		magical_vitality_component
	)

	# Teach the player's starting spells.
	spellbook_component.initialise()

	# Configure slots after learning the starting spells.
	spell_slots_component.initialise(spellbook_component)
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
