extends Node

## Central controller for development-only visualisations.
## Provides a shared debug state throughout the game.


# ============================================================
# SIGNALS
# ============================================================

## Emitted whenever developer debug mode changes.
signal debug_mode_changed(enabled: bool)


# ============================================================
# RUNTIME STATE
# ============================================================

var debug_enabled: bool = false


# ============================================================
# INPUT HANDLING
# ============================================================

## Listens for the configured developer debug toggle.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_debug") and not event.is_echo():
		set_debug_enabled(not debug_enabled)


# ============================================================
# DEBUG STATE
# ============================================================

## Updates developer debug mode and notifies subscribed systems.
func set_debug_enabled(enabled: bool) -> void:
	if debug_enabled == enabled:
		return

	debug_enabled = enabled
	debug_mode_changed.emit(debug_enabled)

	print("Developer debug mode: ", debug_enabled)
