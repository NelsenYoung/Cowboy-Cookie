class_name SaloonPage
extends RefCounted
## Dresses a full-screen menu: dark plank wall with a wooden title sign.

const SIGN_TOP := 60.0
const CLOSE_POSITION := Vector2(32, 80)
## Space around a menu's board: below the sign, above the money tag.
const BOARD_PADDING := 28
const BOARD_AREA := {"left": 28, "top": 188, "right": 28, "bottom": 136}

## `panel` is the menu's background. Plain backgrounds and titles from its scene are hidden.
static func dress(panel: Panel, title: String, close: Control) -> void:
	for child in panel.get_children():
		if child is ColorRect or child.name == "Title":
			child.visible = false
	panel.add_theme_stylebox_override("panel", WoodStyle.wall())
	var title_sign := wooden_sign(title)
	title_sign.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title_sign.grow_horizontal = Control.GROW_DIRECTION_BOTH
	title_sign.offset_top = SIGN_TOP
	panel.add_child(title_sign)  # Added last: anchoring it afterwards would shift it.
	close.position = CLOSE_POSITION
	close.move_to_front()

## Puts a scrolling list on a board that fills the page. `margins` is its parent.
static func mount_board(margins: MarginContainer, scroll: ScrollContainer) -> void:
	for side: String in BOARD_AREA:
		margins.add_theme_constant_override("margin_" + side, BOARD_AREA[side] + BOARD_PADDING)
	# Drawn behind the list rather than as its background, so cards never scroll over its edge.
	var board := WoodStyle.board()
	margins.draw.connect(func() -> void:
		board.draw(margins.get_canvas_item(), scroll.get_rect().grow(BOARD_PADDING)))
	scroll.resized.connect(margins.queue_redraw)
	if scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_SHOW_ALWAYS:
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var content: Control = scroll.get_child(0)
	content.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER

static func wooden_sign(title: String) -> PanelContainer:
	var result := PanelContainer.new()
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_stylebox_override("panel", WoodStyle.plaque())
	result.add_child(UIKit.heading(title))
	return result
