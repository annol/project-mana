extends RefCounted
class_name ItemReadingService

## Processes the gameplay consequences of reading
## an owned inventory item.
##
## Reading does not consume the physical item.
## Knowledge sources prevent repeated readings from
## granting unlimited magical knowledge.


# ============================================================
# ITEM READING
# ============================================================

## Reads an owned inventory entry and applies its
## configured spell discoveries and knowledge rewards.
##
## Returns true if the item can be read successfully,
## including subsequent readings of a known document.
static func read_item(
	inventory: InventoryComponent,
	entry_id: int,
	knowledge: CommandKnowledgeComponent,
	spellbook: SpellbookComponent
) -> bool:
	if not is_instance_valid(inventory):
		return false

	if not is_instance_valid(knowledge):
		return false

	if not is_instance_valid(spellbook):
		return false

	var entry := inventory.get_entry(entry_id)

	if not is_instance_valid(entry):
		return false

	var readable := entry.definition as ReadableItemDefinition

	if not is_instance_valid(readable):
		return false

	if not readable.is_configuration_valid():
		return false

	# Reject conflicting spell definitions before applying
	# any knowledge rewards.
	for spell in readable.discovered_spells:
		if spellbook.has_discovered_spell(spell.spell_id):
			if spellbook.get_spell_definition(spell.spell_id) != spell:
				return false

	# Discover spells and their constituent commands.
	for spell in readable.discovered_spells:
		spellbook.discover_spell(
			spell,
			knowledge
		)

	# Apply the document's individual knowledge rewards.
	var source_id := readable.get_knowledge_source_id()

	for reward in readable.knowledge_rewards:
		knowledge.record_discovery(
			reward.command,
			source_id,
			reward.knowledge_gain
		)

	return true
