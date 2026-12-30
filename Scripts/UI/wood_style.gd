class_name WoodStyle
extends StyleBox
## A hand-drawn shape in one flat Palette colour, with a wavering black outline and a faint
## wood grain. Every UI surface is one of the presets at the bottom.

const PLANKS = preload("res://Assets/UI/Saloon/Planks.png")
## Average colour of the texture. Dividing by it lets the grain vary around the flat colour.
const PLANKS_AVERAGE := Color8(192, 152, 100)
## How visible the grain is: 0 is a flat colour, 1 is the full texture.
const GRAIN_STRENGTH := 0.12
const SHADOW := Color(0, 0, 0, 0.35)

static var _next_seed := 0

# Exported so that duplicate() copies them.
@export var color := Palette.FLOOR
@export var line_color := Palette.LINE
@export var line_width := 7.0
@export var radius := 24.0
@export var bow := 4.0          ## How far the sides curve outwards.
@export var wobble := 1.6       ## How unsteady the edge is.
@export var shadow := 0.0       ## How far the shadow drops below the shape.
@export var grain := true
@export var oval := false
@export var shape_seed := 0     ## Different seeds give differently drawn shapes.

func _init() -> void:
	shape_seed = _next_seed
	_next_seed += 1

func _draw(canvas: RID, rect: Rect2) -> void:
	var area := rect.grow(-line_width / 2.0)
	if not area.grow(-bow - wobble).has_area():
		return
	var shape := HandDrawn.oval(area, wobble, shape_seed) if oval else HandDrawn.box(area, radius, bow, wobble, shape_seed)
	if shadow > 0.0:
		HandDrawn.fill(canvas, Transform2D(0.0, Vector2(shadow * 0.4, shadow)) * shape, SHADOW)
	if color.a > 0.0:
		HandDrawn.fill(canvas, shape, color)
		if grain:
			HandDrawn.fill_texture(canvas, shape, PLANKS, rect.position, rect.size, grain_tint(color))
	if line_width > 0.0:
		HandDrawn.stroke(canvas, shape, line_width, line_color, shape_seed)

static func grain_tint(base: Color) -> Color:
	return Color(base.r / PLANKS_AVERAGE.r, base.g / PLANKS_AVERAGE.g, base.b / PLANKS_AVERAGE.b, GRAIN_STRENGTH)

## Fills the screen behind a menu.
static func wall() -> StyleBox:
	return WallStyle.new()

## Panel that holds a menu's contents, or a dialog.
static func board() -> WoodStyle:
	var style := WoodStyle.new()
	style.radius = 38.0
	style.bow = 7.0
	style.wobble = 2.4
	style.line_width = 8.0
	style.shadow = 12.0
	style.set_content_margin_all(40)
	return style

## Something that can be picked from a board.
static func card() -> WoodStyle:
	var style := WoodStyle.new()
	style.color = Palette.BAR_PANEL
	style.radius = 30.0
	style.bow = 5.0
	style.set_content_margin_all(20)
	return style

## A single plank: buttons, signs and tags.
static func plaque(p_color := Palette.BAR_PANEL) -> WoodStyle:
	var style := WoodStyle.new()
	style.color = p_color
	style.set_content_margin_all(14)
	style.content_margin_left = 28
	style.content_margin_right = 28
	return style

## Pale backing for portraits and writing.
static func paper() -> WoodStyle:
	var style := WoodStyle.new()
	style.color = Palette.LIGHT_WOOD
	style.line_width = 6.0
	style.radius = 20.0
	style.bow = 3.0
	return style

## Small shape without an outline: prices, ribbons and scroll bars.
static func tag(p_color := Palette.DARK_WOOD, margin := 16.0) -> WoodStyle:
	var style := WoodStyle.new()
	style.color = p_color
	style.line_width = 0.0
	style.grain = false
	style.radius = 16.0
	style.bow = 1.5
	style.wobble = 1.0
	style.content_margin_left = margin
	style.content_margin_right = margin
	return style

## Soft shadow on the floor, like the ones under the furniture.
static func spot(strength: float) -> WoodStyle:
	var style := tag(Color(0, 0, 0, strength))
	style.oval = true
	style.wobble = 3.0
	return style

## Outline only, for pointing something out.
static func ring() -> WoodStyle:
	var style := WoodStyle.new()
	style.color = Color.TRANSPARENT
	style.line_color = Palette.TEXT
	return style
