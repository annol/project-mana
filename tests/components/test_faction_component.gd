extends SceneTree

## Standalone regression tests for faction membership
## and directional faction relationships.

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	var player_faction = FactionDefinition.new()
	player_faction.faction_id = &"player"
	player_faction.hostile_factions.append(&"hollow")

	var hollow_faction = FactionDefinition.new()
	hollow_faction.faction_id = &"hollow"

	var civilian_faction = FactionDefinition.new()
	civilian_faction.faction_id = &"civilian"

	_check(
		player_faction.get_relationship_to_id(&"player")
			== FactionDefinition.Relationship.FRIENDLY,
		"Same faction is friendly"
	)

	_check(
		player_faction.get_relationship_to_id(&"hollow")
			== FactionDefinition.Relationship.HOSTILE,
		"Explicit hostility"
	)

	_check(
		hollow_faction.get_relationship_to_id(&"player")
			== FactionDefinition.Relationship.NEUTRAL,
		"Relationships are directional"
	)

	_check(
		player_faction.get_relationship_to_id(&"civilian")
			== FactionDefinition.Relationship.NEUTRAL,
		"Unconfigured relationship is neutral"
	)

	player_faction.friendly_factions.append(&"civilian")

	_check(
		player_faction.get_relationship_to_id(&"civilian")
			== FactionDefinition.Relationship.FRIENDLY,
		"Explicit friendship"
	)

	_check(
		player_faction.get_relationship_to_id(&"")
			== FactionDefinition.Relationship.NEUTRAL,
		"Unaffiliated faction is neutral"
	)

	var player_entity = Node.new()
	var hollow_entity = Node.new()
	var neutral_entity = Node.new()

	var player_component = FactionComponent.new()
	player_component.name = "FactionComponent"
	player_component.faction = player_faction
	player_entity.add_child(player_component)

	var hollow_component = FactionComponent.new()
	hollow_component.name = "FactionComponent"
	hollow_component.faction = hollow_faction
	hollow_entity.add_child(hollow_component)

	_check(
		FactionComponent.find_on(player_entity)
			== player_component,
		"Entity faction lookup"
	)

	_check(
		player_component.get_faction_id() == &"player",
		"Faction membership"
	)

	_check(
		FactionComponent.relationship_between(
			player_entity,
			hollow_entity
		) == FactionDefinition.Relationship.HOSTILE,
		"Entity relationship lookup"
	)

	_check(
		FactionComponent.relationship_between(
			player_entity,
			neutral_entity
		) == FactionDefinition.Relationship.NEUTRAL,
		"Missing target faction is neutral"
	)

	_check(
		FactionComponent.relationship_between(
			neutral_entity,
			player_entity
		) == FactionDefinition.Relationship.NEUTRAL,
		"Missing observer faction is neutral"
	)

	_check(
		FactionComponent.relationship_between(
			null,
			player_entity
		) == FactionDefinition.Relationship.NEUTRAL,
		"Missing participant is neutral"
	)

	player_entity.free()
	hollow_entity.free()
	neutral_entity.free()

	print(
		"Faction component regression: %d passed, %d failed."
		% [_passed, _failed]
	)

	quit(0 if _failed == 0 else 1)


func _check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS: ", description)
	else:
		_failed += 1
		push_error("FAIL: " + description)
