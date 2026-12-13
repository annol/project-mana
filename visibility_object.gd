extends Node3D
class_name VisibilityObject

enum VisibilityType { DYNAMIC, STATIC }

@export var visibility_type: VisibilityType = VisibilityType.DYNAMIC
@export var observer: CharacterBody3D
@export var target_body: CollisionObject3D
@export var visibility_height: float = 0.0

var visibility_manager: VisibilityManager
var discovered: bool = false
var currently_visible: bool = false

func _ready() -> void:
	visibility_manager = get_tree().get_first_node_in_group(
		"visibility_manager"
	) as VisibilityManager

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
			visible = discovered

func has_line_of_sight() -> bool:
	var target_position = global_position
	target_position.y += visibility_height

	return visibility_manager.is_position_visible(
		target_position,
		target_body
	)
