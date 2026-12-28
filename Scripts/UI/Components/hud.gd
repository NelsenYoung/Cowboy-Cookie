class_name Hud
extends Node
## What floats over the saloon. Deliberately sparse so the room stays the focus: a menu
## button and waiting gifts on the left, money on the right.

signal menu_pressed
signal gifts_pressed

const MENU_FACE = preload("res://Assets/Characters/Dart Board(Cowboy Cookie).png")
const MENU_FACE_REGION := Rect2(13, 57, 115, 115)

var money_tag: Control
var menu_button: Button
var gifts_button: Button

var _game: GameController
var _money_label: Label
var _gift_count: Label
var _buttons_shown := true

func _init(game: GameController, layer: CanvasLayer) -> void:
	_game = game
	var money_display: Container = layer.get_node("MoneyDisplay")
	var old_gifts: TextureButton = layer.get_node("GiftsButton")

	menu_button = Button.new()
	UIKit.style_card_button(menu_button, Palette.LIGHT_WOOD)
	var face := UIKit.picture(UIKit.crop(MENU_FACE, MENU_FACE_REGION), 0)
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 22)
	menu_button.add_child(face)
	_place_bottom_left(menu_button, money_display, Rect2(20, 20, 136, 136))

	gifts_button = Button.new()
	UIKit.style_button(gifts_button, 44)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.add_child(UIKit.picture(old_gifts.texture_normal, 52))
	_gift_count = UIKit.label("", 44)
	row.add_child(_gift_count)
	gifts_button.add_child(row)
	_place_bottom_left(gifts_button, money_display, Rect2(168, 24, 160, 80))

	money_tag = _build_money_tag(money_display)
	old_gifts.queue_free()
	layer.get_node("SettingsButton").queue_free()

	menu_button.pressed.connect(menu_pressed.emit)
	gifts_button.pressed.connect(gifts_pressed.emit)

func _ready() -> void:
	_game.state_replaced.connect(_bind_state)
	_bind_state()

## Money stays visible inside menus; the buttons do not.
func set_buttons_visible(shown: bool) -> void:
	_buttons_shown = shown
	menu_button.visible = shown
	_show_gifts()

## `area` is measured from the bottom-left corner of the screen.
static func _place_bottom_left(control: Control, sibling: Control, area: Rect2) -> void:
	sibling.add_sibling(control)
	control.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	control.offset_left = area.position.x
	control.offset_right = area.end.x
	control.offset_top = -area.end.y
	control.offset_bottom = -area.position.y

func _build_money_tag(money_display: Container) -> Control:
	var tag := PanelContainer.new()
	tag.add_theme_stylebox_override("panel", WoodStyle.plaque())
	money_display.add_sibling(tag)
	money_display.get_parent().remove_child(money_display)
	# Pinned to the corner; it grows up and to the left as the amount gets longer.
	tag.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	tag.offset_left = -24
	tag.offset_right = -24
	tag.offset_top = -24
	tag.offset_bottom = -24
	tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tag.grow_vertical = Control.GROW_DIRECTION_BEGIN
	money_display.custom_minimum_size = Vector2.ZERO
	money_display.add_theme_constant_override("separation", 8)
	tag.add_child(money_display)
	var icon: TextureRect = money_display.get_node("MoneyIcon")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(48, 48)
	_money_label = money_display.get_node("MoneyLabel")
	UIKit.style_text(_money_label, 44)
	return tag

func _bind_state() -> void:
	_game.state.money_changed.connect(_show_money)
	_game.state.gifts_changed.connect(_show_gifts)
	_show_money(_game.state.money)
	_show_gifts()

func _show_money(money: int) -> void:
	_money_label.text = "$%d " % money

func _show_gifts() -> void:
	var count := _game.state.gifts.size()
	gifts_button.visible = _buttons_shown and count > 0
	_gift_count.text = "x%d" % count
