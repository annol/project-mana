extends RefCounted
class_name ComponentValidator

## Validates the required components of gameplay entities.
##
## Prevents missing or incorrectly configured component
## nodes from being silently replaced at runtime.


# ============================================================
# CONFIGURATION VALIDATION
# ============================================================

## Checks all required component references and reports
## any missing or incorrectly scripted components.
static func validate(
	entity: Node,
	required_components: Dictionary
) -> bool:
	var valid: bool = true

	for component_name in required_components:
		var component = required_components[component_name]

		if is_instance_valid(component):
			continue

		push_error(
			"%s: Missing or incorrectly configured %s."
			% [entity.get_path(), component_name]
		)

		valid = false

	return valid
