extends CenterContainer

## Displays the character's active spell set using reusable
## spell slot scenes.


# ============================================================
# CONFIGURATION
# ============================================================

@export var spell_slot_scene: PackedScene


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var slots_container: HBoxContainer = $Slots

var player: CharacterBody3D


# ============================================================
# INITIALISATION
# ============================================================

## Positions the spell bar along the bottom of the viewport.
func _ready() -> void:
	set_anchors_and_offsets_preset(
		Control.PRESET_BOTTOM_WIDE
	)

	offset_top = -115.0
	offset_bottom = -16.0


# ============================================================
# DISPLAY UPDATES
# ============================================================

## Updates assignments, selection and casting availability.
func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var slots = player.get_node_or_null(
		"SpellSlotsComponent"
	) as SpellSlotsComponent

	var casting = player.get_node_or_null(
		"SpellCastingComponent"
	) as SpellCastingComponent

	if not is_instance_valid(slots):
		return

	if not is_instance_valid(casting):
		return

	if not is_instance_valid(spell_slot_scene):
		return

	var count = slots.get_slot_count()

	if slots_container.get_child_count() != count:
		rebuild_slots(count)

	for index in range(count):
		var display = slots_container.get_child(
			index
		) as SpellSlotDisplay

		if not is_instance_valid(display):
			continue

		var spell = slots.get_spell(index)

		var remaining_cooldown: float = 0.0
		var castable: bool = false

		if is_instance_valid(spell):
			remaining_cooldown = (
				casting.get_remaining_cooldown(
					spell.spell_id
				)
			)

			castable = casting.can_cast_spell(spell)

		display.update_display(
			index,
			spell,
			index == slots.get_selected_slot_index(),
			remaining_cooldown,
			castable
		)


## Rebuilds the visual spell slots when their count changes.
func rebuild_slots(count: int) -> void:
	for child in slots_container.get_children():
		slots_container.remove_child(child)
		child.queue_free()

	for index in range(count):
		var slot = spell_slot_scene.instantiate()
		slots_container.add_child(slot)
