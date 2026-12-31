extends PanelContainer
class_name ReadingWindow

## Displays readable documents and visually highlights
## arcane commands contained within their magical content.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when the player finishes viewing the document.
signal back_requested


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var reading_title: RichTextLabel = $Margin/Content/ReadingTitle
@onready var reading_body: RichTextLabel = $Margin/Content/ReadingBody
@onready var back_button: Button = $Margin/Content/BackButton
@onready var reading_status: Label = $Margin/Content/ReadingStatus

# ============================================================
# INITIALISATION
# ============================================================

## Configures the document viewer.
func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	hide()


# ============================================================
# DOCUMENT DISPLAY
# ============================================================

## Displays the document and highlights its arcane vocabulary.
func display_document(document: ReadableItemDefinition) -> void:
	var command_names := get_document_commands(document)

	reading_title.text = format_command_text(
		document.reading_title,
		command_names
	)

	reading_body.text = format_command_text(
		document.reading_text,
		command_names
	)

	reading_body.scroll_to_line(0)

	reading_status.visible = document.consume_on_read

	if document.consume_on_read:
		if not document.knowledge_rewards.is_empty() \
		or not document.discovered_spells.is_empty():
			reading_status.text = (
				"Grimoire updated — Scroll consumed"
			)
		else:
			reading_status.text = "Document consumed"

	show()


# ============================================================
# COMMAND HIGHLIGHTING
# ============================================================

## Collects command names associated with the document's
## explicit knowledge rewards and discovered spells.
func get_document_commands(
	document: ReadableItemDefinition
) -> Array[String]:
	var command_names: Array[String] = []

	for reward in document.knowledge_rewards:
		var command_name := reward.command.display_name.to_lower()

		if not command_names.has(command_name):
			command_names.append(command_name)

	for spell in document.discovered_spells:
		for command in spell.recipe.commands:
			var command_name := command.display_name.to_lower()

			if not command_names.has(command_name):
				command_names.append(command_name)

	return command_names


## Applies animated highlighting to complete command words
## while preserving ordinary document content.
func format_command_text(
	source_text: String,
	command_names: Array[String]
) -> String:
	var regex := RegEx.new()
	regex.compile("\\b[A-Za-z]+\\b")

	var formatted: String = ""
	var cursor: int = 0

	for word_match in regex.search_all(source_text):
		var start := word_match.get_start()
		var word := word_match.get_string()

		formatted += source_text.substr(
			cursor,
			start - cursor
		).replace("[", "[lb]")

		if command_names.has(word.to_lower()):
			formatted += (
				"[color=#f6d38b]"
				+ "[pulse freq=0.8 color=#ffffffb0]"
				+ word
				+ "[/pulse][/color]"
			)
		else:
			formatted += word

		cursor = word_match.get_end()

	formatted += source_text.substr(
		cursor
	).replace("[", "[lb]")

	return formatted


# ============================================================
# WINDOW CONTROLS
# ============================================================

## Requests a return to the inventory interface.
func _on_back_pressed() -> void:
	back_requested.emit()
