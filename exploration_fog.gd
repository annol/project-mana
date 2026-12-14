extends MeshInstance3D

## Renders three-state exploration fog using a reusable visibility texture.
## Refreshes only when a new exploration revision is available.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Fog Rendering")

## Scene-local source of visibility grid data and timing metrics.
@export var visibility_manager: VisibilityManager
## World-space X/Z dimensions covered by the fog plane, in metres.
## Keep these aligned with the PlaneMesh dimensions and grid origin.
@export var fog_size: Vector2 = Vector2(120.0, 120.0)
## Maximum texture refresh frequency in updates per second.
@export_range(1.0, 60.0, 1.0) var update_rate: float = 10.0


# ============================================================
# RUNTIME STATE
# ============================================================

var fog_image: Image
var fog_texture: ImageTexture
var fog_material: ShaderMaterial

var texture_width: int
var texture_height: int
var origin_cell: Vector2i

var update_timer: float = 0.0

## Most recent exploration revision rendered into the fog texture.
var last_rendered_revision: int = -1


# ============================================================
# INITIALISATION
# ============================================================

## Initialises the fog resources when a visibility manager is assigned.
func _ready() -> void:
	if not is_instance_valid(visibility_manager):
		return
	initialise_fog()


## Allocates the single-channel image and reusable texture, then assigns
## a private shader material to this renderer.
func initialise_fog() -> void:
	var cell_size = visibility_manager.exploration_cell_size

	texture_width = ceili(fog_size.x / cell_size)
	texture_height = ceili(fog_size.y / cell_size)

	origin_cell = visibility_manager.world_to_cell(
		global_position - Vector3(
			fog_size.x / 2.0,
			0.0,
			fog_size.y / 2.0
		)
	)

	fog_image = Image.create(
		texture_width,
		texture_height,
		false,
		Image.FORMAT_R8
	)

	fog_image.fill(Color.BLACK)

	fog_texture = ImageTexture.create_from_image(fog_image)

	fog_material = material_override as ShaderMaterial

	if fog_material == null:
		push_error("ExplorationFog requires a ShaderMaterial.")
		return

	fog_material = fog_material.duplicate() as ShaderMaterial
	material_override = fog_material

	fog_material.set_shader_parameter(
		"visibility_texture",
		fog_texture
	)


# ============================================================
# PROCESSING
# ============================================================

## Refreshes the fog texture when new exploration data is available.
##
## Respects the configured update frequency while avoiding
## redundant image processing and texture uploads.
func _physics_process(delta: float) -> void:
	if not is_instance_valid(visibility_manager):
		return

	if fog_texture == null or fog_material == null:
		return

	update_timer = maxf(update_timer - delta, 0.0)

	if update_timer > 0.0:
		return

	# Skip processing when the current exploration revision
	# has already been rendered.
	if last_rendered_revision == visibility_manager.exploration_revision:
		return

	update_timer = 1.0 / update_rate

	update_fog_texture()

	last_rendered_revision = visibility_manager.exploration_revision


# ============================================================
# TEXTURE GENERATION
# ============================================================

## Rebuilds the visibility texture from the exploration grid.
##
## Encodes unexplored, explored and currently visible cells,
## then records the CPU-side texture update time.
func update_fog_texture() -> void:
	var start_time: int = Time.get_ticks_usec()

	fog_image.fill(Color.BLACK)

	# Previously discovered cells use the intermediate value.
	for cell in visibility_manager.explored_cells:
		set_cell_color(cell, Color(0.5, 0.5, 0.5))

	# Currently visible cells override their explored state.
	for cell in visibility_manager.visible_cells:
		set_cell_color(cell, Color.WHITE)

	# Update the existing GPU texture rather than creating a new one.
	fog_texture.update(fog_image)

	visibility_manager.fog_texture_time_ms = float(
		Time.get_ticks_usec() - start_time
	) / 1000.0

	visibility_manager.fog_texture_peak_ms = maxf(
		visibility_manager.fog_texture_peak_ms,
		visibility_manager.fog_texture_time_ms
	)


## Writes an exploration cell to the image if it falls within its bounds.
func set_cell_color(cell: Vector2i, color: Color) -> void:
	var pixel = cell - origin_cell

	if pixel.x < 0 or pixel.x >= texture_width:
		return

	if pixel.y < 0 or pixel.y >= texture_height:
		return

	fog_image.set_pixel(pixel.x, pixel.y, color)
