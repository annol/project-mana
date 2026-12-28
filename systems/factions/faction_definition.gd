extends Resource
class_name FactionDefinition

## Defines a faction's identity and default relationships
## towards other factions.
##
## Relationships are directional and do not restrict
## whether damage can be inflicted.


# ============================================================
# RELATIONSHIP TYPES
# ============================================================

enum Relationship {
	NEUTRAL,
	FRIENDLY,
	HOSTILE
}


# ============================================================
# CONFIGURATION
# ============================================================

@export_group("Identity")

## Stable identifier used by gameplay systems.
@export var faction_id: StringName = &""

## Human-readable faction name.
@export var display_name: String = ""


@export_group("Relationships")

## Factions considered friendly by this faction.
@export var friendly_factions: Array[StringName] = []

## Factions considered hostile by this faction.
@export var hostile_factions: Array[StringName] = []


# ============================================================
# RELATIONSHIP QUERIES
# ============================================================

## Returns this faction's attitude towards another faction.
## Unknown or unaffiliated factions are considered neutral.
func get_relationship_to_id(
	other_id: StringName
) -> Relationship:
	if faction_id == &"" or other_id == &"":
		return Relationship.NEUTRAL

	if other_id == faction_id:
		return Relationship.FRIENDLY

	if hostile_factions.has(other_id):
		return Relationship.HOSTILE

	if friendly_factions.has(other_id):
		return Relationship.FRIENDLY

	return Relationship.NEUTRAL
