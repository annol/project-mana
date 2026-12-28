extends SceneTree

## Standalone regression checks for the health component.
## Run from the project directory:
## godot --headless --path . --script res://tests/components/test_health_component.gd

const Health = preload("res://components/health/health_component.gd")

var _passed: int = 0
var _failed: int = 0


## Runs the component checks and exits non-zero on failure.
func _initialize() -> void:
	var component = Health.new()
	var other = Health.new()
	var events: Array[Vector2i] = []
	var deaths: Array[int] = []

	component.health_changed.connect(
		func(current: int, maximum: int) -> void:
			events.append(Vector2i(current, maximum))
	)
	component.died.connect(func() -> void: deaths.append(1))

	component.initialise(80)
	_check(component.max_health == 80 and component.current_health == 80, "Initial health")
	_check(not component.is_dead and is_equal_approx(component.get_health_ratio(), 1.0), "Alive and full ratio")
	_check(events == [Vector2i(80, 80)], "Initialisation signal")

	_check(component.apply_damage(25) == 25 and component.current_health == 55, "Damage")
	_check(events.back() == Vector2i(55, 80), "Damage signal values")
	_check(is_equal_approx(component.get_health_ratio(), 55.0 / 80.0), "Damage ratio")
	_check(other.current_health == 100, "Independent entity health")

	var previous_count: int = events.size()
	_check(component.apply_damage(0) == 0 and component.apply_damage(-5) == 0 and events.size() == previous_count, "Ignore invalid damage")

	_check(component.heal(10) == 10 and component.current_health == 65, "Healing")
	_check(component.heal(200) == 15 and component.current_health == 80, "Healing cap")

	previous_count = events.size()
	_check(component.heal(5) == 0 and component.heal(-10) == 0 and events.size() == previous_count, "Ignore invalid and redundant healing")

	_check(component.apply_damage(200) == 80 and component.current_health == 0, "Lethal damage and overkill")
	_check(component.is_dead and deaths.size() == 1 and events.back() == Vector2i(0, 80), "Death signal and health signal")

	previous_count = events.size()
	_check(component.apply_damage(10) == 0 and component.heal(10) == 0 and events.size() == previous_count and deaths.size() == 1, "No repeated death or implicit revival")

	component.initialise(0)
	_check(component.max_health == 1 and component.current_health == 1 and not component.is_dead, "Explicit reset and positive maximum")
	component.apply_damage(1)
	_check(deaths.size() == 2, "Death after explicit reset")

	# Structured damage information.
	component.initialise(100)

	var info = DamageInfo.new(
		25,
		DamageInfo.DamageType.ARCANE
	)

	_check(
		info.amount == 25
		and info.damage_type == DamageInfo.DamageType.ARCANE,
		"Structured damage initialisation"
	)

	info.source = other
	info.instigator = other
	info.ability_id = &"arcane_bolt"
	info.attack_origin = Vector3(5.0, 0.0, 3.0)
	info.has_attack_origin = true

	_check(
		info.source == other
		and info.instigator == other
		and info.ability_id == &"arcane_bolt"
		and info.has_attack_origin
		and info.attack_origin == Vector3(5.0, 0.0, 3.0),
		"Structured damage attribution"
	)

	_check(
		component.apply_damage_info(info) == 25
		and component.current_health == 75
		and events.back() == Vector2i(75, 100),
		"Apply structured damage"
	)

	_check(
		component.apply_damage_info(null) == 0
		and component.current_health == 75,
		"Reject missing damage information"
	)

	_check(
		component.apply_damage_info(DamageInfo.new(-10)) == 0
		and component.apply_damage_info(DamageInfo.new(0)) == 0
		and component.current_health == 75,
		"Reject invalid structured damage"
	)

	info.amount = 200

	_check(
		component.apply_damage_info(info) == 75
		and component.is_dead,
		"Structured lethal damage and overkill"
	)

	var death_count: int = deaths.size()

	_check(
		component.apply_damage_info(info) == 0
		and deaths.size() == death_count,
		"No repeated structured death"
	)

	component.initialise(100)

	_check(
		component.apply_damage(10) == 10
		and component.current_health == 90,
		"Legacy damage compatibility"
	)

	# Damage resistance profiles.
	component.initialise(100)

	var profile = DamageProfile.new()
	component.damage_profile = profile

	var elemental_damage = DamageInfo.new(
		20,
		DamageInfo.DamageType.ARCANE
	)

	_check(
		component.apply_damage_info(elemental_damage) == 20
		and component.current_health == 80,
		"Neutral resistance profile"
	)

	profile.arcane_resistance = 50.0

	_check(
		component.apply_damage_info(elemental_damage) == 10
		and component.current_health == 70,
		"Arcane damage resistance"
	)

	profile.frost_resistance = -50.0
	elemental_damage.damage_type = DamageInfo.DamageType.FROST

	_check(
		component.apply_damage_info(elemental_damage) == 30
		and component.current_health == 40,
		"Frost damage vulnerability"
	)

	profile.fire_resistance = 100.0
	elemental_damage.damage_type = DamageInfo.DamageType.FIRE

	previous_count = events.size()

	_check(
		component.apply_damage_info(elemental_damage) == 0
		and component.current_health == 40
		and events.size() == previous_count,
		"Fire damage immunity"
	)

	profile.arcane_resistance = 99.0
	elemental_damage.damage_type = DamageInfo.DamageType.ARCANE
	elemental_damage.amount = 1

	_check(
		component.apply_damage_info(elemental_damage) == 1
		and component.current_health == 39,
		"Minimum non-immune damage"
	)

	_check(
		elemental_damage.amount == 1,
		"Original damage event remains unchanged"
	)

	elemental_damage.damage_type = DamageInfo.DamageType.FROST
	elemental_damage.amount = 100

	_check(
		component.apply_damage_info(elemental_damage) == 39
		and component.is_dead,
		"Mitigated lethal damage clamps to health"
	)

	component.initialise(100)
	profile.untyped_resistance = 100.0

	_check(
		component.apply_damage_info(DamageInfo.new(10)) == 0
		and component.apply_damage(10) == 10
		and component.current_health == 90,
		"Direct health damage bypasses mitigation"
	)

	_check(
		component.heal(10) == 10
		and component.current_health == 100,
		"Healing unaffected by resistance"
	)

	# Combat event attribution and outcomes.
	component.initialise(100)
	component.damage_profile = null

	var combat_events: Array[DamageEvent] = []

	component.damage_resolved.connect(
		func(event: DamageEvent) -> void:
			combat_events.append(event)
	)

	var victim = Node.new()
	victim.name = "TestVictim"
	victim.add_child(component)

	var source_node = Node.new()
	source_node.name = "TestProjectile"

	var instigator_node = Node.new()
	instigator_node.name = "TestCaster"

	var attack = DamageInfo.new(
		25,
		DamageInfo.DamageType.ARCANE
	)

	attack.source = source_node
	attack.instigator = instigator_node
	attack.ability_id = &"arcane_bolt"
	attack.attack_origin = Vector3(1.0, 0.0, 2.0)
	attack.has_attack_origin = true

	component.apply_damage_info(attack)

	_check(
		combat_events.size() == 1,
		"Structured combat event emitted"
	)

	var event = combat_events.back()

	_check(
		event.source_id == source_node.get_instance_id()
		and event.instigator_id == instigator_node.get_instance_id()
		and event.victim_id == victim.get_instance_id(),
		"Combat event attribution"
	)

	_check(
		event.ability_id == &"arcane_bolt"
		and event.damage_type == DamageInfo.DamageType.ARCANE
		and event.has_attack_origin
		and event.attack_origin == Vector3(1.0, 0.0, 2.0),
		"Combat event attack information"
	)

	_check(
		event.requested_damage == 25
		and event.resolved_damage == 25
		and event.actual_damage == 25
		and event.health_before == 100
		and event.health_after == 75
		and not event.lethal,
		"Combat event damage outcome"
	)

	# Immunity still produces a valid combat event.
	var event_profile = DamageProfile.new()
	event_profile.arcane_resistance = 100.0
	component.damage_profile = event_profile

	component.apply_damage_info(attack)

	_check(
		combat_events.size() == 2
		and combat_events.back().actual_damage == 0
		and component.current_health == 75,
		"Immune combat event"
	)

	# Lethal damage excludes overkill.
	component.damage_profile = null
	attack.amount = 200

	component.apply_damage_info(attack)

	_check(
		combat_events.back().requested_damage == 200
		and combat_events.back().actual_damage == 75
		and combat_events.back().lethal
		and combat_events.back().health_after == 0,
		"Lethal combat event"
	)

	var event_count: int = combat_events.size()

	component.apply_damage_info(attack)
	component.apply_damage_info(null)

	_check(
		combat_events.size() == event_count,
		"Reject invalid or post-death combat events"
	)

	# Previously captured attribution survives source removal.
	source_node.free()
	instigator_node.free()

	_check(
		event.source_name == "TestProjectile"
		and event.instigator_name == "TestCaster"
		and event.victim_name == "TestVictim"
		and event.requested_damage == 25,
		"Combat event snapshot remains independent"
	)

	victim.remove_child(component)
	victim.free()

	# Configurable self-damage.
	component.initialise(100)
	component.damage_profile = null

	var self_target = Node.new()
	self_target.name = "SelfDamageTestCharacter"
	self_target.add_child(component)

	var self_attack = DamageInfo.new(
		20,
		DamageInfo.DamageType.ARCANE
	)

	self_attack.instigator = self_target
	self_attack.source = self_target

	previous_count = events.size()

	_check(
		component.apply_damage_info(self_attack) == 0
		and component.current_health == 100
		and events.size() == previous_count,
		"Self-damage blocked by default"
	)

	_check(
		combat_events.back().is_self_damage
		and not combat_events.back().self_damage_allowed
		and combat_events.back().block_reason
			== DamageEvent.BlockReason.SELF_DAMAGE_DISABLED,
		"Blocked self-damage event"
	)

	self_attack.allow_self_damage = true

	_check(
		component.apply_damage_info(self_attack) == 20
		and component.current_health == 80
		and combat_events.back().self_damage_allowed
		and combat_events.back().block_reason
			== DamageEvent.BlockReason.NONE,
		"Explicitly permitted self-damage"
	)

	# Permitted self-damage still respects resistance.
	var self_profile = DamageProfile.new()
	self_profile.arcane_resistance = 50.0
	component.damage_profile = self_profile

	_check(
		component.apply_damage_info(self_attack) == 10
		and component.current_health == 70,
		"Self-damage respects resistance"
	)

	self_profile.arcane_resistance = 100.0

	_check(
		component.apply_damage_info(self_attack) == 0
		and component.current_health == 70
		and combat_events.back().block_reason
			== DamageEvent.BlockReason.DAMAGE_TYPE_IMMUNITY,
		"Self-damage respects immunity"
	)

	# Self-damage rules do not restrict other attackers.
	component.damage_profile = null

	var external_attacker = Node.new()
	external_attacker.name = "ExternalAttacker"

	self_attack.instigator = external_attacker
	self_attack.allow_self_damage = false

	_check(
		component.apply_damage_info(self_attack) == 20
		and component.current_health == 50
		and not combat_events.back().is_self_damage,
		"External attacks remain permitted"
	)

	# Unattributed environmental damage remains valid.
	self_attack.instigator = null
	self_attack.source = null

	_check(
		component.apply_damage_info(self_attack) == 20
		and component.current_health == 30,
		"Unattributed environmental damage"
	)

	var self_event_count: int = combat_events.size()

	_check(
		component.apply_damage(10) == 10
		and component.current_health == 20
		and combat_events.size() == self_event_count,
		"Direct health operation remains independent"
	)

	external_attacker.free()

	self_target.remove_child(component)
	self_target.free()

	component.free()
	other.free()

	print("Health component regression: %d passed, %d failed." % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


## Records a check without terminating the remaining tests.
func _check(condition: bool, description: String) -> void:
	if condition:
		_passed += 1
		print("PASS: ", description)
	else:
		_failed += 1
		push_error("FAIL: " + description)
