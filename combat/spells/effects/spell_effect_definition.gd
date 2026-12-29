extends Resource
class_name SpellEffectDefinition

## Base resource for spell-specific effect configuration.
##
## Specialised resources define projectile, restoration,
## environmental and other magical effects.

## Base effects cannot be used directly.
## Specialised effects provide their own validation.
func is_configuration_valid() -> bool:
	return false
