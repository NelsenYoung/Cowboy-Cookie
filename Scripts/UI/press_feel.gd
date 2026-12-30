class_name PressFeel
extends RefCounted
## Makes something shrink slightly while its button is held, so taps feel physical.

const HELD := Vector2(0.95, 0.95)

static func attach(button: BaseButton, target: Control = button) -> void:
	if button.has_meta("press_feel"):
		return
	button.set_meta("press_feel", true)
	button.button_down.connect(_scale_to.bind(target, HELD, 0.05))
	button.button_up.connect(_scale_to.bind(target, Vector2.ONE, 0.12))

static func _scale_to(target: Control, amount: Vector2, seconds: float) -> void:
	if target.is_inside_tree():
		target.pivot_offset = target.size / 2.0
		target.create_tween().tween_property(target, "scale", amount, seconds)
