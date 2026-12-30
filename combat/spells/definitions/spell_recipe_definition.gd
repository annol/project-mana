extends Resource
class_name SpellRecipeDefinition

## Defines the ordered collection of arcane commands
## that construct a spell.
##
## Recipes describe magical composition independently
## of spell execution and character progression.


# ============================================================
# RECIPE CONFIGURATION
# ============================================================

@export_group("Composition")

## Ordered sequence of commands forming the spell.
##
## Command ordering is preserved to support future
## modifiers and more complex magical combinations.
@export var commands: Array[CommandDefinition] = []


# ============================================================
# VALIDATION
# ============================================================

## Validates the basic structural composition of the recipe.
##
## Compatibility, stability and advanced magical grammar
## will be evaluated by the future spell binding system.
func is_configuration_valid() -> bool:
	if commands.is_empty():
		return false

	var has_form: bool = false
	var has_effect: bool = false

	for command in commands:
		if not is_instance_valid(command):
			return false

		if not command.is_configuration_valid():
			return false

		match command.command_type:
			CommandDefinition.CommandType.FORM:
				has_form = true

			CommandDefinition.CommandType.EFFECT:
				has_effect = true

	return has_form and has_effect


# ============================================================
# RECIPE QUERIES
# ============================================================

## Returns the ordered command sequence for display
## within the Grimoire.
func get_display_sequence() -> String:
	if not is_configuration_valid():
		return ""

	var command_names := PackedStringArray()

	for command in commands:
		command_names.append(command.display_name)

	return " ".join(command_names)


## Returns the highest attunement requirement among
## all commands contained within the recipe.
##
## Returns -1 when the recipe is invalid.
func get_required_attunement() -> int:
	if not is_configuration_valid():
		return -1

	var required_attunement: int = 0

	for command in commands:
		required_attunement = maxi(
			required_attunement,
			command.minimum_attunement
		)

	return required_attunement
