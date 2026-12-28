extends Control
class_name AttractionPurchaseCheckMenu
## Yes/No dialog. Use ask(), or ask_price() for something bought with in-game money.

const Scene = preload("res://Scenes/purchase_check_menu.tscn")

signal answered(accepted: bool)

@onready var question_label: Label = $Panel/Question
@onready var money_box: Control = $Panel/MoneyBox
@onready var money_label: Label = $Panel/MoneyBox/Money
@onready var yes_button: Button = $Panel/Buttons/Yes
@onready var no_button: Button = $Panel/Buttons/No

static func ask(host: Node, question := "Are you sure?") -> bool:
	return await _show(host, question, -1, true)

static func ask_price(host: Node, price: int, can_afford: bool) -> bool:
	return await _show(host, "Are you sure?", price, can_afford)

static func _show(host: Node, question: String, price: int, can_accept: bool) -> bool:
	var menu: AttractionPurchaseCheckMenu = Scene.instantiate()
	host.add_child(menu)
	SaloonStyle.apply(menu)
	menu._lay_out(price >= 0)
	menu.question_label.text = question
	menu.money_box.visible = price >= 0
	menu.money_label.text = "$%d" % price if price > 0 else "Free"
	if not can_accept:
		menu.yes_button.text = "Not Enough"
		menu.yes_button.disabled = true
	menu.yes_button.pressed.connect(menu.answered.emit.bind(true))
	menu.no_button.pressed.connect(menu.answered.emit.bind(false))
	var accepted: bool = await menu.answered
	menu.queue_free()
	return accepted

func _lay_out(with_price: bool) -> void:
	var panel: Panel = $Panel
	panel.add_theme_stylebox_override("panel", WoodStyle.board())
	panel.offset_left = -290
	panel.offset_right = 290
	panel.offset_top = -170 if with_price else -120
	panel.offset_bottom = 170 if with_price else 120
	question_label.add_theme_font_size_override("font_size", 50)
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question_label.offset_top = 48
	money_box.position.y -= 12
	var buttons: HBoxContainer = $Panel/Buttons
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 32)
	buttons.offset_top = -128
	buttons.offset_bottom = -48
	UIKit.style_button(yes_button, 44, Palette.LIGHT_WOOD)
	UIKit.style_button(no_button, 44)
	for button: Button in [yes_button, no_button]:
		button.custom_minimum_size = Vector2(150, 80)
