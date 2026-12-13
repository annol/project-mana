extends PanelContainer

## Displays development-only performance statistics,
## rendering metrics and exploration memory information.
##
## Statistics are refreshed at a configurable interval
## to minimise monitoring overhead.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Performance Monitoring")

## Time in seconds between statistics updates.
@export_range(0.1, 5.0, 0.1)
var update_interval: float = 0.25


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var stats_label: Label = $MarginContainer/DebugStats


# ============================================================
# RUNTIME STATE
# ============================================================

var update_timer: float = 0.0
var visibility_manager: VisibilityManager


# ============================================================
# INITIALISATION
# ============================================================

## Connects the performance panel to the global debug state.
func _ready() -> void:
	DebugManager.debug_mode_changed.connect(
		update_debug_visibility
	)

	update_debug_visibility(DebugManager.debug_enabled)


# ============================================================
# PROCESSING
# ============================================================

## Refreshes performance statistics at the configured interval.
func _process(delta: float) -> void:
	update_timer -= delta

	if update_timer > 0.0:
		return

	update_timer = update_interval

	update_statistics()


# ============================================================
# DEBUG VISIBILITY
# ============================================================

## Shows or hides the performance panel and disables processing
## when the monitor is not required.
func update_debug_visibility(enabled: bool) -> void:

	visible = enabled
	set_process(enabled)

	if enabled:
		update_timer = 0.0
		update_statistics()


# ============================================================
# PERFORMANCE STATISTICS
# ============================================================

## Collects engine performance metrics and exploration
## statistics, then displays them in the debug panel.
func update_statistics() -> void:
	var fps: float = Engine.get_frames_per_second()

	var frame_time: float = 1000.0 / maxf(fps, 1.0)

	var process_time: float = Performance.get_monitor(
		Performance.TIME_PROCESS
	) * 1000.0

	var physics_time: float = Performance.get_monitor(
		Performance.TIME_PHYSICS_PROCESS
	) * 1000.0

	var draw_calls: int = int(Performance.get_monitor(
		Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME
	))

	var rendered_objects: int = int(Performance.get_monitor(
		Performance.RENDER_TOTAL_OBJECTS_IN_FRAME
	))

	var output: String = (
		"MANA — DEBUG\n\n"
		+ "FPS: %.0f\n" % fps
		+ "Frame time: %.2f ms\n" % frame_time
		+ "Process time: %.2f ms\n" % process_time
		+ "Physics time: %.2f ms\n" % physics_time
		+ "Draw calls: %d\n" % draw_calls
		+ "Rendered objects: %d\n" % rendered_objects
	)

	# Resolve the scene's visibility manager when available.
	if not is_instance_valid(visibility_manager):
		visibility_manager = get_tree().get_first_node_in_group(
			"visibility_manager"
		) as VisibilityManager

	if is_instance_valid(visibility_manager):
		if visibility_manager.exploration_enabled:
			output += (
				"\nVisible cells: %d\n"
				% visibility_manager.visible_cells.size()
			)

			output += (
				"Explored cells: %d"
				% visibility_manager.explored_cells.size()
			)
		else:
			output += "\nExploration: Disabled"

	stats_label.text = output
