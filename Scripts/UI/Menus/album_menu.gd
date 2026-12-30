class_name AlbumMenu
extends GameMenu

const CharacterCardScene = preload("res://Scenes/CharacterDataCard.tscn")

@onready var _pictures: Container = panel.get_node("Control/MarginContainer/HScrollBar/VFlowContainer")

var _open_card: Control = null

func _ready() -> void:
	var close: Control = panel.get_node("TextureButton")
	close.pressed.connect(close_requested.emit)
	SaloonPage.dress(panel, "Characters", close)
	_fit_board(panel.get_node("Control"))

## The scene's board is a square in the middle; stretch it so three rows of pictures fit.
func _fit_board(board: Control) -> void:
	board.custom_minimum_size = Vector2.ZERO
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.offset_left = SaloonPage.BOARD_AREA.left
	board.offset_top = SaloonPage.BOARD_AREA.top
	board.offset_right = -SaloonPage.BOARD_AREA.right
	board.offset_bottom = -SaloonPage.BOARD_AREA.bottom
	board.get_node("Panel").add_theme_stylebox_override("panel", WoodStyle.board())
	var margins := {"left": 48, "top": 36, "right": 48, "bottom": 28}
	for side: String in margins:
		board.get_node("MarginContainer").add_theme_constant_override("margin_" + side, margins[side])
	_pictures.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pictures.add_theme_constant_override("h_separation", 56)
	_pictures.add_theme_constant_override("v_separation", 34)

func on_open(_context: Variant) -> void:
	for character in game.catalog.characters:
		var unlocked := game.state.record_of(character).is_discovered()
		var card := PictureMenuCard.create(game.assets.icon(character), unlocked)
		card.selected.connect(_show_character.bind(character))
		_pictures.add_child(card)

func on_close() -> void:
	UIKit.clear(_pictures)

func _show_character(character: CharacterData) -> void:
	if is_instance_valid(_open_card):
		return
	_open_card = CharacterCardScene.instantiate()
	panel.add_child(_open_card)
	_open_card.setup(character, game.state.record_of(character), game.assets)
