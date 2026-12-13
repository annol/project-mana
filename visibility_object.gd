extends Node3D
class_name VisibilityObject

enum VisibilityType { DYNAMIC, STATIC }

@export var visibility_type: VisibilityType = VisibilityType.DYNAMIC
@export var observer: CharacterBody3D
@export var target_body: CollisionObject3D
@export var visibility_height: float = 0.0
@export_range(0.0, 1.0, 0.05) var explored_brightness: float = 0.35

var visual_material: StandardMaterial3D
var original_color: Color
var last_visual_state: int = -1
var visibility_manager: VisibilityManager
var discovered: bool = false
var currently_visible: bool = false

func _ready() -> void:
	visibility_manager = get_tree().get_first_node_in_group(
		"visibility_manager"
	) as VisibilityManager

	initialise_static_material()

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(visibility_manager):
		visibility_manager = get_tree().get_first_node_in_group(
			"visibility_manager"
		) as VisibilityManager

	if not is_instance_valid(visibility_manager):
		return

	currently_visible = has_line_of_sight()

	if currently_visible:
		discovered = true

	match visibility_type:
		VisibilityType.DYNAMIC:
			visible = currently_visible

		VisibilityType.STATIC:
			update_static_visual()

func has_line_of_sight() -> bool:
	var target_position = global_position
	target_position.y += visibility_height

	return visibility_manager.is_position_visible(
		target_position,
		target_body
	)

func initialise_static_material() -> void:
	if visibility_type != VisibilityType.STATIC:
		return

	var node: Node3D = self
	var mesh_instance := node as MeshInstance3D

	if mesh_instance == null:
		return

	if mesh_instance.mesh == null:
		return

	var existing_material = mesh_instance.get_active_material(0)

	if existing_material == null:
		visual_material = StandardMaterial3D.new()
	elif existing_material is StandardMaterial3D:
		visual_material = existing_material.duplicate() as StandardMaterial3D
	else:
		return

	original_color = visual_material.albedo_color

	mesh_instance.material_override = visual_material

func update_static_visual() -> void:
	var visual_state: int

	if currently_visible:
		visual_state = 2
	elif discovered:
		visual_state = 1
	else:
		visual_state = 0

	if visual_state == last_visual_state:
		return

	last_visual_state = visual_state

	visible = visual_state != 0

	if visual_material == null:
		return

	if visual_state == 2:
		visual_material.albedo_color = original_color

	elif visual_state == 1:
		visual_material.albedo_color = Color(
			original_color.r * explored_brightness,
			original_color.g * explored_brightness,
			original_color.b * explored_brightness,
			original_color.a
		)
