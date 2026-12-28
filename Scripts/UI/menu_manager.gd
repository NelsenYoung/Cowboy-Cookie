class_name MenuManager
extends Node
## Opens and closes menus. Guarantees that at most one is open and that nothing can be
## clicked during a transition.

signal opening(menu: GameMenu)
signal closed(menu: GameMenu)

const SLIDE_SECONDS := 0.35
const FADE_SECONDS := 0.25

var current: GameMenu = null
var is_transitioning := false

var _blocker: ColorRect

## `blocker` is a full-screen black ColorRect above all menus.
func setup(blocker: ColorRect) -> void:
	_blocker = blocker
	_blocker.modulate.a = 0.0
	_blocker.visible = false

func register(menu: GameMenu) -> void:
	add_child(menu)
	menu.panel.visible = false
	menu.close_requested.connect(close)

func is_idle() -> bool:
	return current == null and not is_transitioning

func open(menu: GameMenu, context: Variant = null) -> void:
	if not is_idle():
		return
	current = menu
	opening.emit(menu)
	_begin()
	await _show_menu(menu, context)
	_end()

func close() -> void:
	if current == null or is_transitioning:
		return
	var menu := current
	_begin()
	await _hide_menu(menu)
	current = null
	_end()
	closed.emit(menu)

## Goes straight from the open menu to another, without returning to the room between.
func switch_to(menu: GameMenu, context: Variant = null) -> void:
	if current == null or is_transitioning:
		return
	var previous := current
	_begin()
	await _hide_menu(previous)
	current = menu
	await _show_menu(menu, context)
	_end()

func _show_menu(menu: GameMenu, context: Variant) -> void:
	if menu.transition == GameMenu.Transition.FADE:
		await _fade(1.0)
	menu.on_open(context)
	menu.panel.position.y = 0
	menu.panel.visible = true
	match menu.transition:
		GameMenu.Transition.FADE:
			await _fade(0.0)
		GameMenu.Transition.SLIDE:
			await _slide(menu.panel, _screen_height(), 0.0)

func _hide_menu(menu: GameMenu) -> void:
	match menu.transition:
		GameMenu.Transition.FADE:
			await _fade(1.0)
		GameMenu.Transition.SLIDE:
			await _slide(menu.panel, 0.0, _screen_height())
	menu.panel.visible = false
	menu.on_close()
	if menu.transition == GameMenu.Transition.FADE:
		await _fade(0.0)

func _begin() -> void:
	is_transitioning = true
	_blocker.visible = true

func _end() -> void:
	is_transitioning = false
	_blocker.visible = false

func _fade(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_blocker, "modulate:a", alpha, FADE_SECONDS)
	await tween.finished

func _slide(panel: Control, from: float, to: float) -> void:
	panel.position.y = from
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "position:y", to, SLIDE_SECONDS)
	await tween.finished

func _screen_height() -> float:
	return _blocker.get_viewport_rect().size.y
