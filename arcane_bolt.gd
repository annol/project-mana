extends Area3D

@export var speed: float = 15.0
@export var lifetime: float = 2.0
@export var damage: int = 25
@export var impact_scene: PackedScene

var direction: Vector3 = Vector3.ZERO
var caster: CharacterBody3D

@onready var shape_cast: ShapeCast3D = $ShapeCast3D

func _ready() -> void:
	if is_instance_valid(caster):
		shape_cast.add_exception(caster)

func _physics_process(delta: float) -> void:
	var movement = direction * speed * delta

	shape_cast.target_position = shape_cast.to_local(
		shape_cast.global_position + movement
	)

	shape_cast.force_shapecast_update()

	if shape_cast.is_colliding():
		var collider = shape_cast.get_collider(0)
		var impact_position = shape_cast.get_collision_point(0)

		if is_instance_valid(collider):
			if collider.has_method("take_damage"):
				collider.take_damage(damage)

		spawn_impact(impact_position)
		finish_projectile()
		return

	global_position += movement

	lifetime -= delta

	if lifetime <= 0.0:
		finish_projectile()

func spawn_impact(impact_position: Vector3) -> void:
	if impact_scene == null:
		return

	var impact = impact_scene.instantiate()

	var world = get_tree().current_scene
	impact.position = world.to_local(impact_position)
	world.add_child(impact)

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
