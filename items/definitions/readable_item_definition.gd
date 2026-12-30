extends ItemDefinition
class_name ReadableItemDefinition

## Specialised item definition for objects containing
## readable text.
##
## Supports scrolls, books, letters and other documents.
## Reading-related gameplay rewards are handled separately.


# ============================================================
# READING CONTENT
# ============================================================

@export_group("Reading")

## Heading displayed when the player reads the item.
@export var reading_title: String = ""

## Written content presented to the player.
@export_multiline var reading_text: String = ""


# ============================================================
# VALIDATION
# ============================================================

## Validates the item and its readable content.
func is_configuration_valid() -> bool:
	return (
		super.is_configuration_valid()
		and item_type == ItemDefinition.ItemType.READABLE
		and not reading_title.strip_edges().is_empty()
		and not reading_text.strip_edges().is_empty()
	)
