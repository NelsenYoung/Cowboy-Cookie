class_name SaloonStyle
extends RefCounted
## Repaints controls that come from .tscn files so they match UIKit's saloon look.
## Call apply() on the root of a scene once it exists.

static func apply(root: Node) -> void:
	_restyle(root)
	for child in root.get_children():
		apply(child)

static func _restyle(node: Node) -> void:
	if node is Button:
		if node.text != "":  # Buttons without text are invisible click areas.
			UIKit.style_button(node, node.get_theme_font_size("font_size"))
	elif node is Label:
		UIKit.style_text(node, node.get_theme_font_size("font_size"))
	elif node is RichTextLabel:
		node.add_theme_color_override("default_color", Palette.TEXT)
	elif node is Panel and node.has_theme_stylebox_override("panel"):
		var style := node.get_theme_stylebox("panel") as StyleBoxFlat
		if style != null and style.bg_color.a > 0.0:
			node.add_theme_stylebox_override("panel", WoodStyle.card())
	elif node is ScrollContainer:
		_restyle_scroll_bar(node.get_h_scroll_bar())
		_restyle_scroll_bar(node.get_v_scroll_bar())

static func _restyle_scroll_bar(bar: ScrollBar) -> void:
	var colors := {"scroll": Palette.DARK_WOOD, "grabber": Palette.BAR_PANEL,
		"grabber_highlight": Palette.BAR_PANEL, "grabber_pressed": Palette.TEXT}
	for part: String in colors:
		var style := WoodStyle.tag(colors[part], 6)
		style.content_margin_top = 6
		style.content_margin_bottom = 6
		bar.add_theme_stylebox_override(part, style)
