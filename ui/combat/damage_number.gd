extends Label3D

@export var duration: float = 0.8
@export var float_height: float = 0.8

func setup(amount: int) -> void:
	text = str(amount)

func _ready() -> void:
	var tween = create_tween()

	tween.set_parallel(true)

	tween.tween_property(
		self,
		"position:y",
		position.y + float_height,
		duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"modulate:a",
		0.0,
		duration
	)

	tween.tween_property(
		self,
		"outline_modulate:a",
		0.0,
		duration
	)

	tween.chain().tween_callback(queue_free)
