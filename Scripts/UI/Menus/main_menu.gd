class_name MainMenu
extends GameMenu
## A board over the room with a picture for each place the player can go.

signal chosen(menu: GameMenu)

const TILE := Vector2(186, 186)
const ICON_SIDE := 104.0

var _grid: GridContainer

func _init(p_game: GameController) -> void:
	super(p_game, UIKit.overlay(Color(0, 0, 0, 0.55)))
	transition = Transition.NONE

func _ready() -> void:
	panel.gui_input.connect(_on_outside_input)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(center)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", -24)  # The sign overlaps the board.
	center.add_child(column)
	var sign_board := SaloonPage.wooden_sign("Cowboy Cookie")
	sign_board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sign_board.z_index = 1
	column.add_child(sign_board)
	var sheet := PanelContainer.new()
	sheet.add_theme_stylebox_override("panel", WoodStyle.board())
	column.add_child(sheet)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	sheet.add_child(_grid)

func add_entry(caption: String, icon: Texture2D, menu: GameMenu) -> Control:
	var tile := _add_tile(caption, icon)
	tile.pressed.connect(func() -> void: chosen.emit(menu))
	return tile

func add_close_entry() -> void:
	_add_tile("Close", UIKit.CLOSE_ICON).pressed.connect(close_requested.emit)

func _add_tile(caption: String, icon: Texture2D) -> Button:
	var tile := UIKit.icon_button(icon, caption, ICON_SIDE)
	tile.custom_minimum_size = TILE
	_grid.add_child(tile)
	return tile

func _on_outside_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		close_requested.emit()
