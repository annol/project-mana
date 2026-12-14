extends Node3D
class_name VisibilityObject

## Controls player-facing visibility of environmental objects
## and dynamic entities using the central VisibilityManager.
##
## Static objects retain discovery memory and transition between
## concealed, dimmed and fully illuminated states.
##
## Dynamic entities fade into view but conceal immediately
## when leaving the player's line of sight.


# ============================================================
# VISIBILITY STATES
# ============================================================

enum VisibilityType { DYNAMIC, STATIC }

enum VisualState {
	UNEXPLORED,
	EXPLORED,
	VISIBLE
}


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Visibility")

## Determines whether the object retains discovery memory.
@export var visibility_type: VisibilityType = VisibilityType.DYNAMIC

## Observer reference retained for compatibility.
@export var observer: CharacterBody3D

## Collision body excluded from the object's visibility raycasts.
@export var target_body: CollisionObject3D

## Vertical offset applied to visibility sample positions.
@export var visibility_height: float = 0.0


@export_group("Exploration")

## Brightness multiplier applied to discovered static objects
## outside the player's current line of sight.
@export_range(0.0, 1.0, 0.05)
var explored_brightness: float = 0.35


@export_group("Visibility Sampling")

## Number of sample points used for visibility detection.
@export_range(1, 21, 2)
var visibility_samples: int = 1

## Total horizontal distance across which samples are distributed.
@export var sample_width: float = 0.0

## Time between visibility checks in seconds.
## Zero performs checks every physics tick.
@export_range(0.0, 1.0, 0.01)
var visibility_update_interval: float = 0.0


@export_group("Visual Transitions")

## Enables animated discovery and brightness transitions.
@export var transitions_enabled: bool = true

## Duration of the first discovery fade for static objects.
@export_range(0.0, 2.0, 0.05)
var discovery_fade_duration: float = 0.25

## Duration of the fade-in transition for dynamic entities.
@export_range(0.0, 2.0, 0.05)
var dynamic_fade_duration: float = 0.15

## Duration of the transition to explored brightness.
@export_range(0.0, 2.0, 0.05)
var dim_duration: float = 0.35

## Duration of the transition to normal brightness.
@export_range(0.0, 2.0, 0.05)
var brighten_duration: float = 0.2


# ============================================================
# RUNTIME STATE
# ============================================================

# Visibility tracking.
var visibility_manager: VisibilityManager
var visibility_update_timer: float = 0.0
var discovered: bool = false
var currently_visible: bool = false

# Visual state.
var last_visual_state: int = -1
var visual_mesh: MeshInstance3D
var visual_material: StandardMaterial3D
var original_color: Color
var original_transparency: float = 0.0

# Active visual transitions.
var opacity_tween: Tween
var brightness_tween: Tween


# ============================================================
# INITIALISATION
# ============================================================

## Resolves the visibility manager and initialises visual
## resources before the first visibility check.
func _ready() -> void:
	visibility_manager = get_tree().get_first_node_in_group(
		"visibility_manager"
	) as VisibilityManager

	initialise_visual_mesh()
	initialise_static_material()

	# Prevent undiscovered objects appearing before their
	# first visibility calculation.
	visible = false


## Resolves the primary visual mesh for either a static
## mesh object or a dynamic entity's visual container.
func initialise_visual_mesh() -> void:
	var node: Node3D = self

	visual_mesh = node as MeshInstance3D

	if visual_mesh == null:
		visual_mesh = get_node_or_null(
			"MeshInstance3D"
		) as MeshInstance3D

	if visual_mesh != null:
		original_transparency = visual_mesh.transparency


## Creates an independent material for static environmental
## objects so brightness changes do not affect other instances.
func initialise_static_material() -> void:
	if visibility_type != VisibilityType.STATIC:
		return

	if visual_mesh == null or visual_mesh.mesh == null:
		return

	var existing_material = visual_mesh.get_active_material(0)

	if existing_material == null:
		visual_material = StandardMaterial3D.new()

	elif existing_material is StandardMaterial3D:
		visual_material = existing_material.duplicate() as StandardMaterial3D

	else:
		return

	original_color = visual_material.albedo_color

	visual_mesh.material_override = visual_material


# ============================================================
# VISIBILITY PROCESSING
# ============================================================

## Evaluates player visibility at the configured update interval
## and applies the appropriate visual state.
func _physics_process(delta: float) -> void:
	if not is_instance_valid(visibility_manager):
		visibility_manager = get_tree().get_first_node_in_group(
			"visibility_manager"
		) as VisibilityManager

	if not is_instance_valid(visibility_manager):
		return

	# Throttle environmental visibility checks when configured.
	if visibility_update_interval > 0.0:
		visibility_update_timer -= delta

		if visibility_update_timer > 0.0:
			return

		visibility_update_timer = visibility_update_interval

	currently_visible = has_line_of_sight()

	if currently_visible:
		discovered = true

	match visibility_type:
		VisibilityType.DYNAMIC:
			update_dynamic_visual()

		VisibilityType.STATIC:
			update_static_visual()


## Determines whether any configured sample point is visible
## from the player's current position.
func has_line_of_sight() -> bool:
	var target_position: Vector3 = global_position
	target_position.y += visibility_height

	if visibility_samples <= 1 or sample_width <= 0.0:
		return visibility_manager.is_position_visible(
			target_position,
			target_body
		)

	# Distribute samples along the object's local X axis.
	for i in range(visibility_samples):
		var fraction: float = float(i) / float(
			visibility_samples - 1
		)

		var offset: float = lerpf(
			-sample_width / 2.0,
			sample_width / 2.0,
			fraction
		)

		var sample_position: Vector3 = target_position + (
			global_basis.x.normalized() * offset
		)

		# Stop checking as soon as a visible sample is found.
		if visibility_manager.is_position_visible(
			sample_position,
			target_body
		):
			return true

	return false


# ============================================================
# STATIC VISIBILITY
# ============================================================

## Applies discovery memory and animated brightness transitions
## to static environmental objects.
func update_static_visual() -> void:
	var visual_state: int

	if currently_visible:
		visual_state = VisualState.VISIBLE

	elif discovered:
		visual_state = VisualState.EXPLORED

	else:
		visual_state = VisualState.UNEXPLORED

	if visual_state == last_visual_state:
		return

	var previous_state: int = last_visual_state
	last_visual_state = visual_state

	if visual_state == VisualState.UNEXPLORED:
		conceal_object()
		return

	var first_discovery: bool = (
		previous_state == VisualState.UNEXPLORED
		or previous_state == -1
	)

	visible = true

	if first_discovery:
		fade_in(discovery_fade_duration)

	# Select the target brightness for the new visual state.
	if visual_state == VisualState.VISIBLE:
		transition_brightness(
			1.0,
			0.0 if first_discovery else brighten_duration
		)

	else:
		transition_brightness(
			explored_brightness,
			0.0 if first_discovery else dim_duration
		)


# ============================================================
# DYNAMIC VISIBILITY
# ============================================================

## Fades dynamic entities into view when discovered.
##
## Concealment remains immediate to prevent revealing enemy
## movement outside the player's current line of sight.
func update_dynamic_visual() -> void:
	var visual_state: int = (
		VisualState.VISIBLE
		if currently_visible
		else VisualState.UNEXPLORED
	)

	if visual_state == last_visual_state:
		return

	last_visual_state = visual_state

	if currently_visible:
		visible = true
		fade_in(dynamic_fade_duration)

	else:
		conceal_object()


# ============================================================
# VISUAL TRANSITIONS
# ============================================================

## Immediately conceals the object and cancels active
## visual transitions.
func conceal_object() -> void:
	if opacity_tween != null and opacity_tween.is_valid():
		opacity_tween.kill()

	if brightness_tween != null and brightness_tween.is_valid():
		brightness_tween.kill()

	visible = false

	if visual_mesh != null:
		visual_mesh.transparency = original_transparency


## Animates the primary mesh from fully transparent to its
## original transparency without altering its material.
func fade_in(duration: float) -> void:
	if visual_mesh == null:
		return

	if opacity_tween != null and opacity_tween.is_valid():
		opacity_tween.kill()

	if not transitions_enabled or duration <= 0.0:
		visual_mesh.transparency = original_transparency
		return

	visual_mesh.transparency = 1.0

	opacity_tween = create_tween()

	opacity_tween.set_trans(Tween.TRANS_SINE)
	opacity_tween.set_ease(Tween.EASE_OUT)

	opacity_tween.tween_property(
		visual_mesh,
		"transparency",
		original_transparency,
		duration
	)


## Animates a static object's material brightness while
## preserving its original colour and alpha.
func transition_brightness(
	brightness: float,
	duration: float
) -> void:
	if visual_material == null:
		return

	if brightness_tween != null and brightness_tween.is_valid():
		brightness_tween.kill()

	var target_color := Color(
		original_color.r * brightness,
		original_color.g * brightness,
		original_color.b * brightness,
		original_color.a
	)

	if not transitions_enabled or duration <= 0.0:
		visual_material.albedo_color = target_color
		return

	brightness_tween = create_tween()

	brightness_tween.set_trans(Tween.TRANS_SINE)
	brightness_tween.set_ease(Tween.EASE_IN_OUT)

	brightness_tween.tween_property(
		visual_material,
		"albedo_color",
		target_color,
		duration
	)
