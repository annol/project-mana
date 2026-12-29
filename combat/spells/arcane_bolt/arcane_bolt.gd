extends Area3D

## Magical projectile that travels in a fixed direction,
## detects collisions using a ShapeCast3D and applies damage.
##
## Records its original casting position so intelligent enemies
## can investigate the source of an attack.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Projectile")

## Projectile travel speed in metres per second.
@export var speed: float = 15.0

## Maximum active lifetime of the projectile in seconds.
@export var lifetime: float = 2.0

@export_group("Combat")

## Damage dealt when striking a damageable entity.
@export var damage: int = 25

@export_group("Visual Effects")

## Visual effect spawned at the point of impact.
@export var impact_scene: PackedScene


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var shape_cast: ShapeCast3D = $ShapeCast3D


# ============================================================
# RUNTIME STATE
# ============================================================

var direction: Vector3 = Vector3.ZERO
var caster: CharacterBody3D
var attack_origin: Vector3

## Damage classification supplied by the spell effect.
var damage_type: DamageInfo.DamageType = (
	DamageInfo.DamageType.ARCANE
)

## Spell responsible for creating this projectile.
var ability_id: StringName = &"arcane_bolt"

## Whether the projectile is permitted to damage its caster.
var allow_self_damage: bool = false

# ============================================================
# INITIALISATION
# ============================================================
## Configures the projectile using the casting character
## and the resolved properties of a spell effect.
func configure_spell(
	spell_caster: CharacterBody3D,
	cast_direction: Vector3,
	resolved_damage: int,
	resolved_damage_type: DamageInfo.DamageType,
	spell_id: StringName,
	self_damage_allowed: bool
) -> void:
	caster = spell_caster
	direction = cast_direction
	damage = resolved_damage
	damage_type = resolved_damage_type
	ability_id = spell_id
	allow_self_damage = self_damage_allowed

## Records the original casting position and configures
## whether the projectile can collide with its caster.
func _ready() -> void:
	if is_instance_valid(caster):
		attack_origin = caster.global_position

		if not allow_self_damage:
			shape_cast.add_exception(caster)
	else:
		attack_origin = global_position


# ============================================================
# PROJECTILE MOVEMENT
# ============================================================

## Advances the projectile and performs swept collision detection
## to prevent it from passing through obstacles at high speeds.
func _physics_process(delta: float) -> void:
	var movement = direction * speed * delta

	shape_cast.target_position = shape_cast.to_local(
		shape_cast.global_position + movement
	)

	shape_cast.force_shapecast_update()

	if shape_cast.is_colliding():
		var collider = shape_cast.get_collider(0)
		var impact_position = shape_cast.get_collision_point(0)

		apply_impact_damage(collider)

		spawn_impact(impact_position)
		finish_projectile()
		return

	global_position += movement

	lifetime -= delta

	if lifetime <= 0.0:
		finish_projectile()


# ============================================================
# COMBAT
# ============================================================

## Creates a structured arcane damage event containing
## the projectile, its caster and original casting position.
func apply_impact_damage(collider: Object) -> void:
	if not is_instance_valid(collider):
		return

	var info = DamageInfo.new(
		damage,
		damage_type
	)

	info.source = self

	if is_instance_valid(caster):
		info.instigator = caster

	info.ability_id = ability_id
	info.allow_self_damage = allow_self_damage
	info.attack_origin = attack_origin
	info.has_attack_origin = true

	# Prefer the structured damage interface.
	if collider.has_method("receive_damage"):
		collider.receive_damage(info)

	# Retain compatibility with legacy damageable entities.
	elif collider.has_method("receive_attack"):
		collider.receive_attack(
			info.amount,
			info.attack_origin
		)

	elif collider.has_method("take_damage"):
		collider.take_damage(info.amount)


# ============================================================
# VISUAL EFFECTS
# ============================================================

## Instantiates the configured impact effect at the collision point.
func spawn_impact(impact_position: Vector3) -> void:
	if impact_scene == null:
		return

	var impact = impact_scene.instantiate()

	var world = get_tree().current_scene
	impact.position = world.to_local(impact_position)
	world.add_child(impact)


## Stops projectile movement, collision and light emission,
## allowing existing trail particles to fade before removal.
func finish_projectile() -> void:
	set_physics_process(false)

	$MeshInstance3D.hide()
	$MagicLight.hide()
	$ShapeCast3D.enabled = false
	$MagicTrail.emitting = false

	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	await get_tree().create_timer(
		$MagicTrail.lifetime + 0.3
	).timeout

	queue_free()
