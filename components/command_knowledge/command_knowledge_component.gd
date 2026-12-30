extends Node
class_name CommandKnowledgeComponent

## Manages a character's discovered arcane commands,
## theoretical knowledge and discovery history.
##
## Knowledge is independent of character attunement,
## command proficiency and individual spell mastery.


# ============================================================
# SIGNALS
# ============================================================

## Emitted when a command is encountered for the first time.
signal command_discovered(command_id: StringName)

## Emitted when knowledge of a command increases.
signal command_knowledge_changed(
	command_id: StringName,
	knowledge_level: int
)

## Emitted whenever the command knowledge collection changes.
signal knowledge_changed


# ============================================================
# RUNTIME STATE
# ============================================================

## Character-specific records indexed by stable command IDs.
var _discovered_commands: Dictionary[StringName, DiscoveredCommand] = {}


# ============================================================
# DISCOVERY
# ============================================================
## Records an encountered command without granting
## knowledge or consuming a knowledge source.
##
## Used when a command is encountered within an existing
## spell recipe or introduced through magical lore.
func discover_command(command: CommandDefinition) -> bool:
	if not is_instance_valid(command):
		return false

	if not command.is_configuration_valid():
		return false

	if has_discovered_command(command.command_id):
		return false

	_discovered_commands[command.command_id] = (
		DiscoveredCommand.new(command)
	)

	command_discovered.emit(command.command_id)
	knowledge_changed.emit()

	return true

## Records a command discovery and its associated knowledge.
##
## A source may reveal a command without contributing any
## understanding of it.
##
## Each source can contribute knowledge to a particular
## command only once.
##
## Returns true when a new discovery source is recorded.
func record_discovery(
	command: CommandDefinition,
	source_id: StringName,
	knowledge_gain: int = 0
) -> bool:
	if not is_instance_valid(command):
		return false

	if not command.is_configuration_valid():
		return false

	if String(source_id).strip_edges().is_empty():
		return false

	if knowledge_gain < 0:
		return false

	var command_id := command.command_id
	var newly_discovered := not has_discovered_command(
		command_id
	)

	var record: DiscoveredCommand

	if newly_discovered:
		record = DiscoveredCommand.new(command)
	else:
		record = _discovered_commands[command_id]

	if record.discovery_sources.has(source_id):
		return false

	record.discovery_sources.append(source_id)
	record.knowledge_level += knowledge_gain

	_discovered_commands[command_id] = record

	if newly_discovered:
		command_discovered.emit(command_id)

	if knowledge_gain > 0:
		command_knowledge_changed.emit(
			command_id,
			record.knowledge_level
		)

	knowledge_changed.emit()

	return true


# ============================================================
# COMMAND QUERIES
# ============================================================

## Returns whether the character has encountered a command.
func has_discovered_command(command_id: StringName) -> bool:
	return _discovered_commands.has(command_id)


## Returns whether the character understands a command.
##
## Unknown commands always return false, even if their
## configured minimum knowledge requirement is zero.
func understands_command(command_id: StringName) -> bool:
	var record := get_discovered_command(command_id)

	if not is_instance_valid(record):
		return false

	return record.is_understood()


## Returns the character-specific record of a command.
## Returns null if the command has not been discovered.
## Callers should treat the returned record as read-only.
func get_discovered_command(
	command_id: StringName
) -> DiscoveredCommand:
	return _discovered_commands.get(command_id)


## Returns the current knowledge level of a command.
func get_knowledge_level(command_id: StringName) -> int:
	var record := get_discovered_command(command_id)

	if not is_instance_valid(record):
		return 0

	return record.knowledge_level


## Returns every command encountered by the character.
func get_discovered_commands() -> Array[DiscoveredCommand]:
	var commands: Array[DiscoveredCommand] = []

	for record in _discovered_commands.values():
		commands.append(record)

	return commands


## Returns the number of commands encountered.
func get_discovered_count() -> int:
	return _discovered_commands.size()


## Determines whether a particular source has already
## contributed to the character's knowledge of a command.
func has_discovery_source(
	command_id: StringName,
	source_id: StringName
) -> bool:
	var record := get_discovered_command(command_id)

	if not is_instance_valid(record):
		return false

	return record.discovery_sources.has(source_id)
