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

	var actual_damage: int = victim.call(
		"receive_damage",
		info
	)

	print(
		"Combat test | Requested: ", damage,
		" | Actual: ", actual_damage,
		" | Self-damage allowed: ", allow_self_damage
	)
