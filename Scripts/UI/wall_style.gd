class_name WallStyle
extends StyleBox
## Edge-to-edge dark wood behind a full-screen menu.

func _draw(canvas: RID, rect: Rect2) -> void:
	RenderingServer.canvas_item_add_rect(canvas, rect, Palette.DARK_WOOD)
	WoodStyle.PLANKS.draw_rect(canvas, rect, false, WoodStyle.grain_tint(Palette.DARK_WOOD))
