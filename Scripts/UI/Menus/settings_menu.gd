class_name SettingsMenu
extends GameMenu
## Tutorial replay for everyone; reset and time skip in debug builds only.

signal tutorial_requested

const HOUR := 3600.0

func _ready() -> void:
	var close: Control = panel.get_node("CloseWindowButton")
	close.pressed.connect(close_requested.emit)
	SaloonPage.dress(panel, "Settings", close)
	# The scene's grid holds one unlabelled icon button; these labelled ones replace it.
	panel.get_node("VBoxContainer").visible = false
	var column := UIKit.board_column(panel)
	_add_button(column, "How to play", tutorial_requested.emit)
	if OS.is_debug_build():
		column.add_child(UIKit.heading("Debug", 34))
		_add_button(column, "Skip 1 hour", game.debug_skip_time.bind(HOUR))
		_add_button(column, "Skip 8 hours", game.debug_skip_time.bind(8 * HOUR))
		_add_button(column, "Reset save", _on_reset_pressed)

func _add_button(column: Container, text: String, action: Callable) -> void:
	var button := UIKit.button(text, 48)
	button.custom_minimum_size = Vector2(440, 90)
	button.pressed.connect(func() -> void: action.call())
	column.add_child(button)

func _on_reset_pressed() -> void:
	if await AttractionPurchaseCheckMenu.ask(panel, "Erase everything?"):
		game.reset()
		close_requested.emit()
