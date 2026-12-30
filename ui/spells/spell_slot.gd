extends PanelContainer
class_name SpellSlotDisplay

## Displays an active spell assignment, selection state
## and current casting availability.


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var slot_number: Label = $Content/SlotNumber
@onready var spell_name: Label = $Content/SpellName
@onready var status: Label = $Content/Status
@onready var cooldown_bar: ProgressBar = $Content/CooldownBar


# ============================================================
# VISUAL CONFIGURATION
# ============================================================

var _normal_style: StyleBoxFlat
var _selected_style: StyleBoxFlat

var _last_selected: bool = false


# ============================================================
# INITIALISATION
# ============================================================

## Initialises reusable visual styles.
func _ready() -> void:
	_normal_style = create_slot_style(
		Color("#21252b"),
		Color("#454b56")
	)

	_selected_style = create_slot_style(
		Color("#302740"),
		Color("#b49afd")
	)

	add_theme_stylebox_override("panel", _normal_style)


## Creates a background and border for a spell slot.
func create_slot_style(
	background_colour: Color,
	border_colour: Color
) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()

	style.bg_color = background_colour
	style.border_color = border_colour

	style.set_border_width_all(2)
	style.set_corner_radius_all(6)

	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6

	return style


# ============================================================
# DISPLAY UPDATES
# ============================================================

## Updates the slot using the current character state.
func update_display(
	slot_index: int,
	spell: SpellDefinition,
	selected: bool,
	remaining_cooldown: float,
	castable: bool
) -> void:
	slot_number.text = str(slot_index + 1)

	if selected != _last_selected:
		_last_selected = selected

		if selected:
			add_theme_stylebox_override(
				"panel",
				_selected_style
			)
		else:
			add_theme_stylebox_override(
				"panel",
				_normal_style
			)

	if not is_instance_valid(spell):
		spell_name.text = "Empty"
		status.text = ""
		cooldown_bar.value = 0.0
		return

	spell_name.text = spell.display_name

	if spell.cooldown > 0.0:
		cooldown_bar.value = clampf(
			1.0 - remaining_cooldown / spell.cooldown,
			0.0,
			1.0
		)
	else:
		cooldown_bar.value = 1.0

	if remaining_cooldown > 0.0:
		status.text = "%.1fs" % remaining_cooldown

	elif castable:
		status.text = "Ready"

	else:
		status.text = "Unavailable"
