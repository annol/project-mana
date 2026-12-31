extends ItemDefinition
class_name ReadableItemDefinition

## Specialised item definition for objects containing
## readable text.
##
## Supports scrolls, books, letters and other documents.
## Reading-related gameplay rewards are handled separately.


# ============================================================
# READING CONTENT
# ============================================================

@export_group("Reading")

## Heading displayed when the player reads the item.
@export var reading_title: String = ""

## Written content presented to the player.
@export_multiline var reading_text: String = ""

## Whether the physical document is consumed after
## its contents have been successfully recorded.
@export var consume_on_read: bool = false

# ============================================================
# MAGICAL KNOWLEDGE
# ============================================================

@export_group("Magical Knowledge")

## Individual command knowledge contributions provided
## when the item is read.
@export var knowledge_rewards: Array[CommandKnowledgeReward] = []

## Existing spells revealed by this document.
@export var discovered_spells: Array[SpellDefinition] = []


# ============================================================
# KNOWLEDGE SOURCE
# ============================================================

## Returns a stable identifier for this document's knowledge.
##
## Multiple physical copies of the same document provide
## the same knowledge source.
func get_knowledge_source_id() -> StringName:
	return StringName("readable:" + String(item_id))

# ============================================================
# VALIDATION
# ============================================================
## Validates the readable item and all configured
## magical knowledge rewards.
func is_configuration_valid() -> bool:
	if not super.is_configuration_valid():
		return false

	if item_type != ItemDefinition.ItemType.READABLE:
		return false

	if reading_title.strip_edges().is_empty():
		return false

	if reading_text.strip_edges().is_empty():
		return false

	var command_ids: Array[StringName] = []

	for reward in knowledge_rewards:
		if not is_instance_valid(reward):
			return false

		if not reward.is_configuration_valid():
			return false

		if command_ids.has(reward.command.command_id):
			return false

		command_ids.append(reward.command.command_id)

	var spell_ids: Array[StringName] = []

	for spell in discovered_spells:
		if not is_instance_valid(spell):
			return false

		if not spell.is_configuration_valid():
			return false

		if not is_instance_valid(spell.recipe):
			return false

		if spell_ids.has(spell.spell_id):
			return false

		spell_ids.append(spell.spell_id)

	return true
