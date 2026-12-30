class_name GameMenu
extends Node
## Base for full-screen menus. MenuManager decides when these hooks run.

enum Transition { SLIDE, FADE, NONE }

signal close_requested

var game: GameController
var panel: Control
var transition := Transition.SLIDE

func _init(p_game: GameController, p_panel: Control) -> void:
	game = p_game
	panel = p_panel

## Fill the menu. `context` is whatever was passed to MenuManager.open().
func on_open(_context: Variant) -> void:
	pass

## Discard whatever on_open() created. Runs once the menu is off-screen.
func on_close() -> void:
	pass
