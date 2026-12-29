extends Node
class_name SpellCastingComponent

## Manages reusable spell casting rules, mana consumption,
## magical effectiveness and individual spell cooldowns.
##
## Independent of player input, spellbook ownership
## and specific magical effects.


# ============================================================
# COMPONENT REFERENCES
# ============================================================

var _health_component: HealthComponent
var _mana_component: ManaComponent
var _vitality_component: MagicalVitalityComponent


# ============================================================
# RUNTIME STATE
# ============================================================

## Active cooldowns indexed by stable spell identifiers.
var _cooldowns: Dictionary[StringName, float] = {}


# ============================================================
# INITIALISATION
# ============================================================

## Configures the character components required for casting.
func initialise(
	health: HealthComponent,
	mana: ManaComponent,
	vitality: MagicalVitalityComponent
) -> void:
	_health_component = health
	_mana_component = mana
	_vitality_component = vitality

	_cooldowns.clear()


## Determines whether all required components are available.
func is_initialised() -> bool:
	return (
		is_instance_valid(_health_component)
		and is_instance_valid(_mana_component)
		and is_instance_valid(_vitality_component)
	)


# ============================================================
# CASTING VALIDATION
# ============================================================

## Determines whether the character satisfies the spell's
## health, configuration, mana and cooldown requirements.
func can_cast_spell(spell: SpellDefinition) -> bool:
	if not is_initialised():
		return false

	if _health_component.is_dead:
		return false

	if not is_instance_valid(spell):
		return false

	if not spell.is_configuration_valid():
		return false

	if get_remaining_cooldown(spell.spell_id) > 0.0:
		return false

	if _mana_component.current_mana < spell.minimum_mana:
		return false

	# Innate spells do not require their full mana cost.
	if spell.is_innate:
		return true

	return _mana_component.can_spend(spell.mana_cost)


# ============================================================
# MAGICAL EFFECTIVENESS
# ============================================================

## Calculates current magical strength before mana consumption.
func get_spell_strength() -> float:
	if not is_initialised():
		return 0.0

	return _vitality_component.get_spell_strength(
		_mana_component.get_mana_ratio()
	)


# ============================================================
# CASTING COMMIT
# ============================================================

## Commits the resource cost and cooldown of a validated cast.
##
## Must only be called after targeting and effect execution
## requirements have been validated by the casting workflow.
func commit_cast(spell: SpellDefinition) -> bool:
	if not can_cast_spell(spell):
		return false

	if spell.is_innate:
		# Innate spells consume only the available mana.
		_mana_component.drain_mana(spell.mana_cost)
	else:
		# Restricted spells require the full mana cost.
		if not _mana_component.spend_mana(spell.mana_cost):
			return false

	if spell.cooldown > 0.0:
		_cooldowns[spell.spell_id] = spell.cooldown

	# Casting interrupts natural mana recovery,
	# including innate casting at zero mana.
	_mana_component.restart_regeneration_delay()

	return true

# ============================================================
# SPELL EXECUTION
# ============================================================

## Validates and executes a directional projectile spell.
## Returns true when a projectile has been successfully cast.
func try_cast_spell(
	spell: SpellDefinition,
	cast_direction: Vector3
) -> bool:
	if not can_cast_spell(spell):
		return false

	if spell.target_mode != SpellDefinition.TargetMode.DIRECTIONAL:
		return false

	var caster = get_parent() as CharacterBody3D

	if not is_instance_valid(caster):
		return false

	var effect = spell.effect as ProjectileSpellEffect

	if not is_instance_valid(effect):
		return false

	# Validate the direction before consuming mana.
	var direction = cast_direction
	direction.y = 0.0

	if direction.length() < 0.1:
		return false

	direction = direction.normalized()

	var world = get_tree().current_scene

	if not is_instance_valid(world):
		return false

	# Capture spell strength before spending mana.
	var resolved_damage = maxi(
		0,
		roundi(
			float(effect.base_damage) * get_spell_strength()
		)
	)

	# Prepare the projectile before committing the cast.
	var instance = effect.projectile_scene.instantiate()
	var projectile = instance as Node3D

	if not is_instance_valid(projectile) \
	or not projectile.has_method("configure_spell"):
		instance.free()
		push_warning("Invalid spell projectile configuration.")
		return false

	projectile.configure_spell(
		caster,
		direction,
		resolved_damage,
		effect.damage_type,
		spell.spell_id,
		effect.allow_self_damage
	)

	var spawn_position = (
		caster.global_position
		+ Vector3.UP * effect.cast_height
	)

	# Configure the spawn position before entering the scene.
	var world_3d = world as Node3D

	if is_instance_valid(world_3d):
		projectile.position = world_3d.to_local(spawn_position)
	else:
		projectile.position = spawn_position

	# Commit the mana cost and cooldown only after validation.
	if not commit_cast(spell):
		projectile.free()
		return false

	world.add_child(projectile)

	return true

# ============================================================
# COOLDOWN MANAGEMENT
# ============================================================

## Returns the remaining cooldown for a particular spell.
func get_remaining_cooldown(
	spell_id: StringName
) -> float:
	return _cooldowns.get(spell_id, 0.0)


## Advances active spell cooldowns and removes expired entries.
func update_cooldowns(delta: float) -> void:
	if delta <= 0.0:
		return

	for spell_id in _cooldowns.keys():
		var remaining: float = maxf(
			_cooldowns[spell_id] - delta,
			0.0
		)

		if remaining <= 0.0:
			_cooldowns.erase(spell_id)
		else:
			_cooldowns[spell_id] = remaining
