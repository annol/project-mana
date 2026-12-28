extends Node
class_name FactionComponent

## Provides faction membership and relationship queries
## for an individual character.


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Faction Membership")

## Faction to which this character belongs.
@export var faction: FactionDefinition


# ============================================================
# MEMBERSHIP QUERIES
# ============================================================

## Returns the character's faction identifier.
## An empty identifier represents no faction membership.
func get_faction_id() -> StringName:
	if not is_instance_valid(faction):
		return &""

	return faction.faction_id


## Returns this character's attitude towards another
## character's faction.
func get_relationship_to(
	other: FactionComponent
) -> FactionDefinition.Relationship:
	if not is_instance_valid(faction):
		return FactionDefinition.Relationship.NEUTRAL

	if not is_instance_valid(other):
		return FactionDefinition.Relationship.NEUTRAL

	return faction.get_relationship_to_id(
		other.get_faction_id()
	)


# ============================================================
# ENTITY QUERIES
# ============================================================

## Resolves an entity's optional faction component.
static func find_on(entity: Node) -> FactionComponent:
	if not is_instance_valid(entity):
		return null

	return entity.get_node_or_null(
		"FactionComponent"
	) as FactionComponent


## Returns the directional relationship between two entities.
static func relationship_between(
	observer: Node,
	target: Node
) -> FactionDefinition.Relationship:
	var observer_faction = find_on(observer)
	var target_faction = find_on(target)

	if not is_instance_valid(observer_faction):
		return FactionDefinition.Relationship.NEUTRAL

	return observer_faction.get_relationship_to(
		target_faction
	)
