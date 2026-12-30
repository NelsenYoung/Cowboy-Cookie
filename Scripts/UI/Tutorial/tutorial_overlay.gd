class_name TutorialOverlay
extends Control
## Plays a list of TutorialSteps: dims the screen, highlights a control and explains it.

const DIM := Color(0, 0, 0, 0.45)
const EDGE := 24.0

var _menus: MenuManager
var _shades: Array[ColorRect] = []
var _ring: Panel
var _bubble: PanelContainer
var _text: Label
var _next: Button
var _pulse: Tween

signal _answered(continue_tutorial: bool)

func _init(menus: MenuManager) -> void:
	_menus = menus
	visible = false
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for i in 4:
		var shade := ColorRect.new()
		shade.color = DIM
		shade.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(shade)
		_shades.append(shade)
	_ring = Panel.new()
	_ring.add_theme_stylebox_override("panel", WoodStyle.ring())
	_ring.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_ring)
	_build_bubble()

func play(steps: Array[TutorialStep]) -> void:
	visible = true
	for i in steps.size():
		_bubble.visible = false
		_highlight(Rect2())
		await _show_menu(steps[i].menu, steps[i].menu_context)
		_next.text = "Next" if i < steps.size() - 1 else "Done"
		await _show_step(steps[i])
		if not await _answered:
			break
	_bubble.visible = false
	_highlight(Rect2())
	await _show_menu(null)
	visible = false

func _build_bubble() -> void:
	_bubble = PanelContainer.new()
	_bubble.add_theme_stylebox_override("panel", WoodStyle.board())
	add_child(_bubble)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	_bubble.add_child(column)
	_text = UIKit.label("", 38, true)
	_text.custom_minimum_size.x = 540
	column.add_child(_text)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 40)
	column.add_child(row)
	var skip := UIKit.button("Skip")
	skip.pressed.connect(_answered.emit.bind(false))
	row.add_child(skip)
	_next = UIKit.button("Next")
	_next.pressed.connect(_answered.emit.bind(true))
	row.add_child(_next)

func _show_menu(menu: GameMenu, context: Variant = null) -> void:
	if _menus.current == menu:
		return
	if _menus.current != null:
		await _menus.close()
	if menu != null:
		await _menus.open(menu, context)

func _show_step(step: TutorialStep) -> void:
	var area := Rect2()
	if step.target != null and step.target.is_visible_in_tree():
		area = step.target.get_global_rect().grow(10).intersection(get_viewport_rect().grow(-4))
	_highlight(area)
	_text.text = step.text
	_bubble.modulate.a = 0.0
	_bubble.visible = true
	# Wrapped text needs two layout passes before the bubble knows its height.
	await get_tree().process_frame
	_bubble.reset_size()
	await get_tree().process_frame
	_bubble.position = _bubble_position(area)
	_bubble.modulate.a = 1.0

## Beside the highlighted area, on whichever side has more room.
func _bubble_position(area: Rect2) -> Vector2:
	var screen := get_viewport_rect().size
	var x := (screen.x - _bubble.size.x) / 2.0
	if not area.has_area():
		return Vector2(x, (screen.y - _bubble.size.y) / 2.0)
	var below := screen.y - area.end.y > area.position.y
	var y := area.end.y + EDGE if below else area.position.y - _bubble.size.y - EDGE
	return Vector2(x, clampf(y, EDGE, screen.y - _bubble.size.y - EDGE))

func _highlight(area: Rect2) -> void:
	var screen := get_viewport_rect().size
	_place(_shades[0], Rect2(0, 0, screen.x, area.position.y))
	_place(_shades[1], Rect2(0, area.end.y, screen.x, screen.y - area.end.y))
	_place(_shades[2], Rect2(0, area.position.y, area.position.x, area.size.y))
	_place(_shades[3], Rect2(area.end.x, area.position.y, screen.x - area.end.x, area.size.y))
	if _pulse != null:
		_pulse.kill()
	_ring.visible = area.has_area()
	if _ring.visible:
		_place(_ring, area)
		_ring.pivot_offset = area.size / 2.0
		_ring.scale = Vector2.ONE
		var grown := (area.size + Vector2.ONE * 16) / area.size
		_pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		_pulse.tween_property(_ring, "scale", grown, 0.5)
		_pulse.tween_property(_ring, "scale", Vector2.ONE, 0.5)

func _place(control: Control, area: Rect2) -> void:
	control.position = area.position
	control.size = area.size
