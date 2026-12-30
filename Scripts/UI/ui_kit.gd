class_name UIKit
extends RefCounted
## The game's look: hand-drawn wood in the background's own colours (see Palette). WoodStyle draws the wood,
## SaloonPage lays out full-screen menus and SaloonStyle repaints what comes from scenes.

const FONT = preload("res://Assets/Font/CowboyJunior-GO6Dq.ttf")
const CLOSE_ICON = preload("res://Assets/UI/Close Button.png")

const BUTTON_STATES := ["normal", "hover", "pressed", "hover_pressed", "disabled"]

static func label(text: String, size := 40, wrap := false) -> Label:
	var result := Label.new()
	result.text = text
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	style_text(result, size)
	return result

static func button(text: String, size := 40) -> Button:
	var result := Button.new()
	result.text = text
	style_button(result, size)
	return result

static func heading(text: String, size := 60) -> Label:
	return label(text, size)

static func style_text(control: Control, size: int, color := Palette.TEXT) -> void:
	control.add_theme_font_override("font", FONT)
	control.add_theme_font_size_override("font_size", size)
	control.add_theme_constant_override("outline_size", 8 if color != Palette.LINE else 0)
	control.add_theme_color_override("font_outline_color", Palette.LINE)
	control.add_theme_color_override("font_color", color)
	if control is Button:
		for state in ["hover", "pressed", "hover_pressed", "focus"]:
			control.add_theme_color_override("font_%s_color" % state, color)
		control.add_theme_color_override("font_disabled_color", Color(color, 0.5))

static func style_button(target: Button, size: int, color := Palette.BAR_PANEL) -> void:
	style_text(target, size)
	var normal := WoodStyle.plaque(color)
	_set_states(target, normal, _recolored(normal, Palette.GREY_WOOD))
	target.add_theme_stylebox_override("disabled", _recolored(normal, Palette.GREY_WOOD))
	PressFeel.attach(target)

## Looks like the cards on a board.
static func style_card_button(target: Button, color := Palette.BAR_PANEL) -> void:
	var normal := WoodStyle.card()
	normal.color = color
	_set_states(target, normal, _recolored(normal, Palette.GREY_WOOD))
	PressFeel.attach(target)

static func _set_states(target: Button, normal: StyleBox, pressed: StyleBox) -> void:
	for state: String in BUTTON_STATES:
		target.add_theme_stylebox_override(state, pressed if "pressed" in state else normal)
	target.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func _recolored(style: WoodStyle, color: Color) -> WoodStyle:
	var result: WoodStyle = style.duplicate()
	result.color = color
	return result

## Small dark tag, for prices.
static func style_price(target: Label) -> void:
	target.add_theme_stylebox_override("normal", WoodStyle.tag())

## Keeps a button clickable without drawing it in any state.
static func make_invisible(target: Button) -> void:
	for state in BUTTON_STATES + ["focus"]:
		target.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	target.focus_mode = Control.FOCUS_NONE

## Soft shadow marking an empty place on the floor.
static func style_spot(target: Button) -> void:
	_set_states(target, WoodStyle.spot(0.3), WoodStyle.spot(0.45))

## Picture above a caption, with no frame of its own.
static func icon_button(icon: Texture2D, caption: String, icon_side: float) -> Button:
	var result := Button.new()
	style_card_button(result)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(picture(icon, icon_side))
	column.add_child(label(caption, 32))
	result.add_child(column)
	return result

static func close_button() -> TextureButton:
	var result := TextureButton.new()
	result.texture_normal = CLOSE_ICON
	return result

static func picture(texture: Texture2D, side: float) -> TextureRect:
	var result := TextureRect.new()
	result.texture = texture
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.custom_minimum_size = Vector2(side, side)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result

## Part of an existing texture.
static func crop(texture: Texture2D, region: Rect2) -> Texture2D:
	var result := AtlasTexture.new()
	result.atlas = texture
	result.region = region
	return result

## Full-screen layer that also blocks clicks to everything beneath it.
static func overlay(color := Color.TRANSPARENT) -> ColorRect:
	var result := ColorRect.new()
	result.color = color
	result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return result

static func centered_column(parent: Control, separation := 24) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	_centered(parent).add_child(column)
	return column

## Like centered_column(), but mounted on a board.
static func board_column(parent: Control, separation := 24) -> VBoxContainer:
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", WoodStyle.board())
	_centered(parent).add_child(board)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	board.add_child(column)
	return column

static func _centered(parent: Control) -> CenterContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Don't swallow clicks meant for siblings.
	parent.add_child(center)
	return center

## Empty full-screen menu, hidden until opened. SaloonPage.dress() decorates it.
static func page() -> Panel:
	var result := Panel.new()
	result.visible = false
	result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return result

static func clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
