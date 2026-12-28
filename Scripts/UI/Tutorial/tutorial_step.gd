class_name TutorialStep
extends RefCounted
## One tutorial pop-up.

var text: String
## The control to highlight, or null for a plain pop-up.
var target: Control
## Menu that should be open during this step, or null for the saloon.
var menu: GameMenu
var menu_context: Variant

func _init(p_text: String, p_target: Control = null, p_menu: GameMenu = null, p_context: Variant = null) -> void:
	text = p_text
	target = p_target
	menu = p_menu
	menu_context = p_context
