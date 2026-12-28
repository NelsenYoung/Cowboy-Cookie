class_name SlotSpots
extends Node
## The places on the floor where attractions go. Empty ones are a soft shadow; occupied
## ones are invisible but can still be tapped to change the attraction.

signal pressed(slot: int)

var _game: GameController
var _buttons: Array[Button] = []

func _init(game: GameController, container: Control) -> void:
	_game = game
	for button: Button in container.get_children():
		# The scene stretches tiny buttons; use their real size so borders and text are crisp.
		button.size *= button.scale
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
		button.self_modulate = Color.WHITE
		button.pressed.connect(pressed.emit.bind(_buttons.size()))
		_buttons.append(button)

func _ready() -> void:
	_game.state_replaced.connect(_bind_state)
	_bind_state()

func button_at(slot: int) -> Button:
	return _buttons[slot]

func _bind_state() -> void:
	_game.state.attraction_changed.connect(_refresh)
	for slot in _buttons.size():
		_refresh(slot)

func _refresh(slot: int) -> void:
	var button := _buttons[slot]
	if _game.state.attractions[slot] != null:
		UIKit.make_invisible(button)
	else:
		UIKit.style_spot(button)
