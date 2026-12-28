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

	# Faction-aware combat events.
	var target_health = HealthComponent.new()
	neutral_entity.add_child(target_health)
	target_health.initialise(100)

	var civilian_component = FactionComponent.new()
	civilian_component.name = "FactionComponent"
	civilian_component.faction = civilian_faction
	neutral_entity.add_child(civilian_component)

	var faction_events: Array[DamageEvent] = []

	target_health.damage_resolved.connect(
		func(event: DamageEvent) -> void:
			faction_events.append(event)
	)

	var faction_attack = DamageInfo.new(
		10,
		DamageInfo.DamageType.ARCANE
	)

	faction_attack.instigator = player_entity

	# Player currently considers civilians friendly.
	_check(
		target_health.apply_damage_info(faction_attack) == 10
		and faction_events.back().is_friendly_fire,
		"Friendly fire remains permitted"
	)

	var friendly_event = faction_events.back()

	_check(
		friendly_event.instigator_faction_id == &"player"
		and friendly_event.victim_faction_id == &"civilian",
		"Combat event faction attribution"
	)

	_check(
		friendly_event.instigator_relationship
			== FactionDefinition.Relationship.FRIENDLY
		and friendly_event.victim_relationship
			== FactionDefinition.Relationship.NEUTRAL,
		"Directional combat relationships"
	)

	# Hollows consider civilians neutral.
	faction_attack.instigator = hollow_entity

	_check(
		target_health.apply_damage_info(faction_attack) == 10
		and faction_events.back().is_neutral_attack
		and not faction_events.back().is_friendly_fire,
		"Neutral attacks remain permitted"
	)

	# Environmental damage is not classified as interpersonal.
	faction_attack.instigator = null

	_check(
		target_health.apply_damage_info(faction_attack) == 10
		and not faction_events.back().has_known_instigator
		and not faction_events.back().is_neutral_attack
		and not faction_events.back().is_friendly_fire,
		"Unattributed damage classification"
	)

	# Self-damage must not be classified as friendly fire.
	faction_attack.instigator = neutral_entity
	faction_attack.allow_self_damage = true

	_check(
		target_health.apply_damage_info(faction_attack) == 10
		and faction_events.back().is_self_damage
		and not faction_events.back().is_friendly_fire,
		"Self-damage classified independently"
	)

	# Invulnerability still produces faction-aware events.
	target_health.invulnerable = true
	faction_attack.instigator = player_entity

	_check(
		target_health.apply_damage_info(faction_attack) == 0
		and faction_events.back().is_friendly_fire
		and faction_events.back().block_reason
			== DamageEvent.BlockReason.INVULNERABLE,
		"Blocked friendly attack retains attribution"
	)

	# Previously captured relationships remain unchanged.
	player_faction.friendly_factions.clear()

	_check(
		friendly_event.is_friendly_fire
		and friendly_event.instigator_relationship
			== FactionDefinition.Relationship.FRIENDLY,
		"Combat faction snapshot remains independent"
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
