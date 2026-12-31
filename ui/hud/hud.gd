extends CanvasLayer

@export var player: CharacterBody3D

@onready var health_bar: ProgressBar = $Vitals/HealthBar
@onready var mana_bar: ProgressBar = $Vitals/ManaBar
@onready var controls_panel: PanelContainer = $ControlsPanel
@onready var spell_bar = $SpellBar
@onready var inventory_window: InventoryWindow = $InventoryWindow
@onready var grimoire_window: GrimoireWindow = $GrimoireWindow

func _ready() -> void:
	controls_panel.show()

	spell_bar.player = player

	# Move the controls panel above the spell bar.
	controls_panel.offset_top -= 110.0
	controls_panel.offset_bottom -= 110.0

	$ControlsHint.offset_top -= 110.0
	$ControlsHint.offset_bottom -= 110.0
	inventory_window.close_requested.connect(
		_on_inventory_close_requested
	)

	if is_instance_valid(player):
		inventory_window.configure(
			player.inventory_component
		)

		player.died.connect(_on_inventory_player_died)

	inventory_window.read_requested.connect(
		_on_inventory_read_requested
	)

	grimoire_window.close_requested.connect(
		_on_grimoire_close_requested
	)

	if is_instance_valid(player):
		grimoire_window.configure(
			player.spellbook_component,
			player.command_knowledge_component,
			player.attunement_component
		)

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	health_bar.max_value = player.max_health
	health_bar.value = player.health

	mana_bar.max_value = player.max_mana
	mana_bar.value = player.mana

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_controls"):
		controls_panel.visible = not controls_panel.visible
		get_viewport().set_input_as_handled()

# ============================================================
# INVENTORY INTERFACE
# ============================================================

## Opens or closes the inventory.
func set_inventory_open(open: bool) -> void:
	if not is_instance_valid(player):
		inventory_window.hide()
		return

	if player.is_dead:
		open = false

	if open:
		grimoire_window.hide()

	inventory_window.visible = open

	if open:
		inventory_window.refresh()
	else:
		inventory_window.close_document()

	update_gameplay_input_blocking()


## Handles the inventory window's Close button.
func _on_inventory_close_requested() -> void:
	set_inventory_open(false)


## Closes all interactive menus when the player dies.
func _on_inventory_player_died() -> void:
	set_inventory_open(false)
	set_grimoire_open(false)


## Handles interface shortcuts before focused controls
## consume the keyboard input.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		set_inventory_open(
			not inventory_window.visible
		)

		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("toggle_grimoire"):
		set_grimoire_open(
			not grimoire_window.visible
		)

		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("ui_cancel"):
		if grimoire_window.visible:
			set_grimoire_open(false)
			get_viewport().set_input_as_handled()

		elif inventory_window.visible:
			if inventory_window.is_reading():
				inventory_window.close_document()
			else:
				set_inventory_open(false)

			get_viewport().set_input_as_handled()

## Reads the requested inventory entry and opens
## its document viewer.
func _on_inventory_read_requested(entry_id: int) -> void:
	if not is_instance_valid(player) or player.is_dead:
		return

	if not inventory_window.visible:
		return

	var entry: InventoryEntry = (
		player.inventory_component.get_entry(entry_id)
	)

	if not is_instance_valid(entry):
		return

	var document := entry.definition as ReadableItemDefinition

	if not is_instance_valid(document):
		return

	if player.read_inventory_item(entry_id):
		inventory_window.show_document(document)
		

# ============================================================
# GRIMOIRE INTERFACE
# ============================================================

## Opens or closes the player's Grimoire.
func set_grimoire_open(open: bool) -> void:
	if not is_instance_valid(player):
		grimoire_window.hide()
		return

	if player.is_dead:
		open = false

	if open:
		inventory_window.hide()
		inventory_window.close_document()

	grimoire_window.visible = open

	if open:
		grimoire_window.refresh()

	update_gameplay_input_blocking()


## Handles closure of the Grimoire.
func _on_grimoire_close_requested() -> void:
	set_grimoire_open(false)


## Blocks gameplay whenever an interactive menu is open.
func update_gameplay_input_blocking() -> void:
	if not is_instance_valid(player):
		return

	player.set_gameplay_input_blocked(
		inventory_window.visible
		or grimoire_window.visible
	)
