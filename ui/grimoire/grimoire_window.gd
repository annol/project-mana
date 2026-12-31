extends CenterContainer
class_name GrimoireWindow

## Displays a character's discovered spells, arcane
## commands and magical progression.
##
## Spell and command eligibility are evaluated using
## the character's current knowledge and attunement.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when the player requests to close the Grimoire.
signal close_requested


# ============================================================
# NODE REFERENCES
# ============================================================

@onready var close_button: Button = $Panel/Margin/Content/Header/CloseButton
@onready var attunement_label: Label = $Panel/Margin/Content/AttunementLabel

@onready var spell_list: ItemList = $Panel/Margin/Content/Tabs/Spells/SpellList
@onready var spell_details: RichTextLabel = $Panel/Margin/Content/Tabs/Spells/SpellDetails

@onready var command_list: ItemList = $Panel/Margin/Content/Tabs/Commands/CommandList
@onready var command_details: RichTextLabel = $Panel/Margin/Content/Tabs/Commands/CommandDetails


# ============================================================
# COMPONENT REFERENCES
# ============================================================

var spellbook: SpellbookComponent
var knowledge: CommandKnowledgeComponent
var attunement: AttunementComponent


# ============================================================
# INITIALISATION
# ============================================================

## Configures the interface and connects UI signals.
func _ready() -> void:
	set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	close_button.pressed.connect(_on_close_pressed)
	spell_list.item_selected.connect(_on_spell_selected)
	command_list.item_selected.connect(_on_command_selected)

	hide()


## Connects the character's magical progression components
## to the Grimoire.
func configure(
	target_spellbook: SpellbookComponent,
	target_knowledge: CommandKnowledgeComponent,
	target_attunement: AttunementComponent
) -> void:
	spellbook = target_spellbook
	knowledge = target_knowledge
	attunement = target_attunement

	refresh()


# ============================================================
# GRIMOIRE REFRESH
# ============================================================

## Refreshes the character's magical progression display.
func refresh() -> void:
	if not is_instance_valid(spellbook) \
	or not is_instance_valid(knowledge) \
	or not is_instance_valid(attunement):
		return

	attunement_label.text = "Attunement: %d" % (
		attunement.current_attunement
	)

	refresh_spells()
	refresh_commands()


# ============================================================
# SPELL DISPLAY
# ============================================================

## Displays every discovered spell, including locked spells.
func refresh_spells() -> void:
	spell_list.clear()

	spell_details.text = "No spells discovered."

	for record in spellbook.get_discovered_spells():
		var spell := record.definition

		var status := SpellEligibility.evaluate_spell(
			spell,
			knowledge,
			attunement
		)

		var item_text := spell.display_name

		if status != SpellEligibility.Status.ELIGIBLE:
			item_text += " (Locked)"

		var index := spell_list.item_count

		spell_list.add_item(
			item_text,
			spell.icon
		)

		spell_list.set_item_metadata(
			index,
			spell.spell_id
		)

	if spell_list.item_count > 0:
		spell_list.select(0)
		_on_spell_selected(0)


## Displays the selected spell's definition and progression.
func _on_spell_selected(index: int) -> void:
	var spell_id := StringName(
		spell_list.get_item_metadata(index)
	)

	var record := spellbook.get_learned_spell(spell_id)

	if not is_instance_valid(record):
		return

	var spell := record.definition

	var status := SpellEligibility.evaluate_spell(
		spell,
		knowledge,
		attunement
	)

	var lines := PackedStringArray()

	lines.append(spell.display_name)

	if is_instance_valid(spell.recipe):
		lines.append(
			spell.recipe.get_display_sequence()
		)

	lines.append("")
	lines.append(spell.description)
	lines.append("")

	lines.append(
		"Mastery level: %d" % record.level
	)

	lines.append(
		"Usage XP: %d" % record.usage_xp
	)

	lines.append(
		"Mana cost: %.1f" % spell.mana_cost
	)

	lines.append(
		"Minimum mana: %.1f" % spell.minimum_mana
	)

	lines.append(
		"Cooldown: %.2fs" % spell.cooldown
	)

	lines.append("")
	lines.append(
		"Status: " + get_status_text(status)
	)

	if is_instance_valid(spell.recipe):
		lines.append("")
		lines.append("Command requirements:")

		for command in spell.recipe.commands:
			var command_status := SpellEligibility.evaluate_command(
				command,
				knowledge,
				attunement
			)

			lines.append(
				"%s — %s" % [
					command.display_name,
					get_status_text(command_status)
				]
			)

	spell_details.text = "\n".join(lines)


# ============================================================
# COMMAND DISPLAY
# ============================================================

## Displays only commands encountered by the character.
func refresh_commands() -> void:
	command_list.clear()

	command_details.text = "No arcane commands discovered."

	for record in knowledge.get_discovered_commands():
		var command := record.definition

		var index := command_list.item_count

		command_list.add_item(
			command.display_name,
			command.icon
		)

		command_list.set_item_metadata(
			index,
			command.command_id
		)

	if command_list.item_count > 0:
		command_list.select(0)
		_on_command_selected(0)


## Displays the selected command's requirements and
## the character's current understanding of it.
func _on_command_selected(index: int) -> void:
	var command_id := StringName(
		command_list.get_item_metadata(index)
	)

	var record := knowledge.get_discovered_command(
		command_id
	)

	if not is_instance_valid(record):
		return

	var command := record.definition

	var status := SpellEligibility.evaluate_command(
		command,
		knowledge,
		attunement
	)

	var lines := PackedStringArray()

	lines.append(command.display_name)
	lines.append("")

	if record.is_understood():
		lines.append(command.gloss)
		lines.append(command.description)
	else:
		lines.append(
			"The meaning of this command remains unclear."
		)

	lines.append("")

	lines.append(
		"Knowledge: %d/%d" % [
			record.knowledge_level,
			command.minimum_knowledge
		]
	)

	lines.append(
		"Required attunement: %d" % (
			command.minimum_attunement
		)
	)

	lines.append(
		"Proficiency XP: %d" % record.proficiency_xp
	)

	lines.append("")
	lines.append(
		"Status: " + get_status_text(status)
	)

	command_details.text = "\n".join(lines)


# ============================================================
# ELIGIBILITY DISPLAY
# ============================================================

## Converts magical eligibility states to player-facing text.
func get_status_text(
	status: SpellEligibility.Status
) -> String:
	match status:
		SpellEligibility.Status.ELIGIBLE:
			return "Available"

		SpellEligibility.Status.UNDISCOVERED_COMMAND:
			return "Undiscovered command"

		SpellEligibility.Status.INSUFFICIENT_KNOWLEDGE:
			return "Insufficient knowledge"

		SpellEligibility.Status.INSUFFICIENT_ATTUNEMENT:
			return "Insufficient attunement"

		SpellEligibility.Status.MISSING_RECIPE:
			return "Unknown recipe"

		_:
			return "Unavailable"


# ============================================================
# WINDOW CONTROLS
# ============================================================

## Requests closure through the main HUD.
func _on_close_pressed() -> void:
	close_requested.emit()
