extends Control
class_name DrinkCard

signal selected

var _data: DrinkData
var _texture: Texture2D

@onready var icon: TextureRect = $IconContainer/Icon
@onready var name_label: Label = $Name
@onready var cost_label: Label = $CostContainer/Cost
@onready var button: Button = $Button

func setup(data: DrinkData, texture: Texture2D) -> void:
	_data = data
	_texture = texture

func _ready() -> void:
	SaloonStyle.apply(self)
	icon.texture = _texture
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	name_label.text = _data.drink_name
	cost_label.text = "$%d" % _data.price if _data.price > 0 else "Free"
	UIKit.style_price(cost_label)
	PressFeel.attach(button, self)
	button.pressed.connect(selected.emit)
