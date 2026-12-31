extends CenterContainer
class_name InventoryWindow

## Displays the contents of a character's inventory
## and allows individual entries to be selected.
##
## Item ownership and quantities remain controlled by
## the InventoryComponent.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when the player requests to close the inventory.
signal close_requested

## Emitted when the player requests to read an owned item.
signal read_requested(entry_id: int)

# ============================================================
# NODE REFERENCES
# ============================================================

@onready var close_button: Button = $Panel/Margin/Content/Header/CloseButton
@onready var capacity_label: Label = $Panel/Margin/Content/CapacityLabel
@onready var item_list: ItemList = $Panel/Margin/Content/ItemList
@onready var description: Label = $Panel/Margin/Content/Description
@onready var read_button: Button = $Panel/Margin/Content/ReadButton
@onready var reading_window: ReadingWindow = $ReadingWindow
@onready var inventory_panel: PanelContainer = $Panel

# ============================================================
# RUNTIME STATE
# ============================================================

## Inventory currently displayed by the window.
var inventory: InventoryComponent

## Runtime identifier of the currently selected item.
var selected_entry_id: int = -1


# ============================================================
# INITIALISATION
# ============================================================

## Configures the window layout and connects UI signals.
func _ready() -> void:
	set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	close_button.pressed.connect(_on_close_pressed)
	item_list.item_selected.connect(_on_item_selected)

	read_button.pressed.connect(_on_read_pressed)

	reading_window.back_requested.connect(
		close_document
	)

	read_button.disabled = true

	hide()


## Connects an inventory to the interface.
func configure(
	target_inventory: InventoryComponent
) -> void:
	if is_instance_valid(inventory):
		if inventory.inventory_changed.is_connected(refresh):
			inventory.inventory_changed.disconnect(refresh)

	inventory = target_inventory
	selected_entry_id = -1

	if is_instance_valid(inventory):
		inventory.inventory_changed.connect(refresh)

	refresh()


# ============================================================
# INVENTORY DISPLAY
# ============================================================

## Refreshes the displayed entries and capacity.
##
## Preserves the selected runtime entry where possible.
func refresh() -> void:
	item_list.clear()

	read_button.disabled = true

	if not is_instance_valid(inventory):
		capacity_label.text = "Inventory unavailable"
		description.text = ""
		return

	capacity_label.text = "Occupied slots: %d/%d" % [
		inventory.get_entry_count(),
		inventory.slot_capacity
	]

	var selected_index: int = -1

	for entry in inventory.get_entries():
		var index := item_list.item_count

		var item_text := "%s x%d" % [
			entry.definition.display_name,
			entry.quantity
		]

		item_list.add_item(
			item_text,
			entry.definition.icon
		)

		# Associate the UI entry with its runtime ID.
		item_list.set_item_metadata(
			index,
			entry.entry_id
		)

		if entry.entry_id == selected_entry_id:
			selected_index = index

	if item_list.item_count == 0:
		selected_entry_id = -1
		description.text = "Your inventory is empty."
		return

	if selected_index < 0:
		selected_index = 0

	item_list.select(selected_index)
	_on_item_selected(selected_index)


# ============================================================
# ITEM SELECTION
# ============================================================

## Resolves the selected entry and displays its description.
func _on_item_selected(index: int) -> void:
	read_button.disabled = true
	if not is_instance_valid(inventory):
		return

	selected_entry_id = int(
		item_list.get_item_metadata(index)
	)

	var entry := inventory.get_entry(selected_entry_id)

	if not is_instance_valid(entry):
		description.text = ""
		return

	description.text = "%s\n\n%s" % [
		entry.definition.display_name,
		entry.definition.description
	]

	read_button.disabled = not (
		entry.definition is ReadableItemDefinition
	)

# ============================================================
# WINDOW CONTROLS
# ============================================================

## Requests closure through the parent HUD.
func _on_close_pressed() -> void:
	close_requested.emit()

# ============================================================
# DOCUMENT READING
# ============================================================

## Requests reading of the currently selected item.
func _on_read_pressed() -> void:
	if not read_button.disabled:
		read_requested.emit(selected_entry_id)

## Displays a readable document instead of the inventory list.
func show_document(document: ReadableItemDefinition) -> void:
	inventory_panel.hide()
	reading_window.display_document(document)

## Returns from the document to the inventory list.
func close_document() -> void:
	reading_window.hide()
	inventory_panel.show()

## Determines whether the document viewer is currently open.
func is_reading() -> bool:
	return reading_window.visible
