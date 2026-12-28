extends Node

## Developer-only tool for simulating structured attacks
## without requiring a specific spell or combat ability.


@export_group("Participants")

@export var victim: Node
@export var instigator: Node


@export_group("Damage")

@export var damage: int = 25

@export var damage_type: DamageInfo.DamageType = (
	DamageInfo.DamageType.ARCANE
)

@export var allow_self_damage: bool = false

@export var enabled: bool = false


## Runs the configured test after scene initialisation.
func _ready() -> void:
	if not OS.is_debug_build() or not enabled:
		return

	execute_test.call_deferred()


## Delivers a simulated attack and reports actual damage.
func execute_test() -> void:
	if not is_instance_valid(victim):
		push_warning("Combat test: No victim assigned.")
		return

	if not victim.has_method("receive_damage"):
		push_warning("Combat test: Victim cannot receive damage.")
		return

	var info = DamageInfo.new(damage, damage_type)

	info.source = self
	info.instigator = instigator
	info.ability_id = &"debug_damage"
	info.allow_self_damage = allow_self_damage

	var relationship = FactionComponent.relationship_between(
		instigator,
		victim
	)

	print(
		"Combat test relationship: ",
		FactionDefinition.Relationship.keys()[relationship]
	)

	var health_component = victim.get_node_or_null(
		"HealthComponent"
	) as HealthComponent

	if is_instance_valid(health_component):
		health_component.damage_resolved.connect(
			_on_test_damage_resolved,
			CONNECT_ONE_SHOT
		)

	var actual_damage: int = victim.call(
		"receive_damage",
		info
	)

	print(
		"Combat test | Requested: ", damage,
		" | Actual: ", actual_damage,
		" | Self-damage allowed: ", allow_self_damage
	)

	# Disconnect if the attempted attack did not produce an event.
	if is_instance_valid(health_component):
		if health_component.damage_resolved.is_connected(
			_on_test_damage_resolved
		):
			health_component.damage_resolved.disconnect(
				_on_test_damage_resolved
			)

## Reports faction attribution from the actual resolved event.
func _on_test_damage_resolved(event: DamageEvent) -> void:
	print(
		"Instigator faction: ", event.instigator_faction_id,
		" | Victim faction: ", event.victim_faction_id
	)

	print(
		"Instigator relationship: ",
		FactionDefinition.Relationship.keys()[
			event.instigator_relationship
		]
	)

	print(
		"Victim relationship: ",
		FactionDefinition.Relationship.keys()[
			event.victim_relationship
		]
	)

	print(
		"Friendly fire: ", event.is_friendly_fire,
		" | Neutral attack: ", event.is_neutral_attack,
		" | Self-damage: ", event.is_self_damage,
		" | Actual damage: ", event.actual_damage
	)
