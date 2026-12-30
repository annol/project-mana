extends RefCounted
class_name SpellEligibility

## Evaluates whether a character satisfies the magical
## requirements of a command, recipe or spell.
##
## Eligibility is independent of mana reserves, cooldowns,
## spell discovery and binding compatibility.


# ============================================================
# ELIGIBILITY STATES
# ============================================================

## Describes the outcome of a magical eligibility evaluation.
enum Status {
	ELIGIBLE,
	INVALID_DEFINITION,
	MISSING_RECIPE,
	MISSING_PROGRESSION,
	UNDISCOVERED_COMMAND,
	INSUFFICIENT_KNOWLEDGE,
	INSUFFICIENT_ATTUNEMENT
}


# ============================================================
# COMMAND ELIGIBILITY
# ============================================================

## Evaluates an individual command against a character's
## current knowledge and attunement.
static func evaluate_command(
	command: CommandDefinition,
	knowledge: CommandKnowledgeComponent,
	attunement: AttunementComponent
) -> Status:
	if not is_instance_valid(command):
		return Status.INVALID_DEFINITION

	if not command.is_configuration_valid():
		return Status.INVALID_DEFINITION

	if not is_instance_valid(knowledge) \
	or not is_instance_valid(attunement):
		return Status.MISSING_PROGRESSION

	if not knowledge.has_discovered_command(
		command.command_id
	):
		return Status.UNDISCOVERED_COMMAND

	if knowledge.get_knowledge_level(
		command.command_id
	) < command.minimum_knowledge:
		return Status.INSUFFICIENT_KNOWLEDGE

	if not attunement.meets_command_requirement(command):
		return Status.INSUFFICIENT_ATTUNEMENT

	return Status.ELIGIBLE


# ============================================================
# RECIPE ELIGIBILITY
# ============================================================

## Evaluates every command contained within a spell recipe.
##
## Undiscovered commands take priority over insufficient
## knowledge, which takes priority over attunement.
static func evaluate_recipe(
	recipe: SpellRecipeDefinition,
	knowledge: CommandKnowledgeComponent,
	attunement: AttunementComponent
) -> Status:
	if not is_instance_valid(recipe):
		return Status.MISSING_RECIPE

	if not recipe.is_configuration_valid():
		return Status.INVALID_DEFINITION

	if not is_instance_valid(knowledge) \
	or not is_instance_valid(attunement):
		return Status.MISSING_PROGRESSION

	var insufficient_knowledge: bool = false
	var insufficient_attunement: bool = false

	for command in recipe.commands:
		var status := evaluate_command(
			command,
			knowledge,
			attunement
		)

		match status:
			Status.UNDISCOVERED_COMMAND:
				return Status.UNDISCOVERED_COMMAND

			Status.INSUFFICIENT_KNOWLEDGE:
				insufficient_knowledge = true

			Status.INSUFFICIENT_ATTUNEMENT:
				insufficient_attunement = true

			Status.ELIGIBLE:
				pass

			_:
				return status

	if insufficient_knowledge:
		return Status.INSUFFICIENT_KNOWLEDGE

	if insufficient_attunement:
		return Status.INSUFFICIENT_ATTUNEMENT

	return Status.ELIGIBLE


# ============================================================
# SPELL ELIGIBILITY
# ============================================================

## Evaluates the magical requirements of an existing spell.
static func evaluate_spell(
	spell: SpellDefinition,
	knowledge: CommandKnowledgeComponent,
	attunement: AttunementComponent
) -> Status:
	if not is_instance_valid(spell):
		return Status.INVALID_DEFINITION

	if not spell.is_configuration_valid():
		return Status.INVALID_DEFINITION

	return evaluate_recipe(
		spell.recipe,
		knowledge,
		attunement
	)


## Returns whether all magical requirements are satisfied.
##
## Does not check spell discovery, mana or cooldowns.
static func is_spell_eligible(
	spell: SpellDefinition,
	knowledge: CommandKnowledgeComponent,
	attunement: AttunementComponent
) -> bool:
	return evaluate_spell(
		spell,
		knowledge,
		attunement
	) == Status.ELIGIBLE
